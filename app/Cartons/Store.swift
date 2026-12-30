import Foundation
import Observation
import UserNotifications
#if os(iOS)
import ActivityKit
import BackgroundTasks
import WidgetKit
#endif

struct Parcel: Codable, Identifiable, Hashable {
    var number: String
    var name: String
    var archived: Bool? = nil  // optional so lists saved before archiving still decode
    var id: String { number }
    var isArchived: Bool { archived ?? false }
}

struct Step: Hashable {
    var name: String
    var state: String  // completed, active or inactive
}

struct Status {
    var number: String
    var status: String
    var eta: String?
    var etaDate: Date?
    var delivered: Bool
    var lastLocation: String?
    var service: String?
    var shipTo: String?
    var steps: [Step] = []

    /// Whole days from today to the ETA, nil when UPS gave none.
    var daysLeft: Int? {
        guard let etaDate else { return nil }
        return Shared.days(to: etaDate)
    }
}

@Observable
@MainActor
final class Store {
    var parcels: [Parcel] = []
    var statuses: [String: Status] = [:]
    var errors: [String: String] = [:]
    var checked: [String: Date] = [:]  // last successful read per number

    private let key = "parcels"
    // ponytail: UserDefaults, move to NSUbiquitousKeyValueStore when a second device matters

    private let cloud = NSUbiquitousKeyValueStore.default
    private var syncOn: Bool { UserDefaults.standard.object(forKey: "sync") as? Bool ?? true }

    var active: [Parcel] { parcels.filter { !$0.isArchived } }
    var archived: [Parcel] { parcels.filter(\.isArchived) }

    /// Sample packages for App Store screenshots (-demo, debug builds only). Never saved, never refreshed.
    private(set) var isDemo = false

    init() {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-demo") { loadDemo(); return }
        #endif
        if let d = UserDefaults.standard.data(forKey: key), let p = try? JSONDecoder().decode([Parcel].self, from: d) { parcels = p }
        // iCloud key-value sync: same list on every device signed into the same Apple Account
        NotificationCenter.default.addObserver(forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification, object: cloud, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.pullFromCloud() }
        }
        cloud.synchronize()
        pullFromCloud()
        let args = ProcessInfo.processInfo.arguments  // QA hook: -add <url or number>
        if let i = args.firstIndex(of: "-add"), i + 1 < args.count { add(args[i + 1]) }
    }

    #if DEBUG
    private func loadDemo() {
        isDemo = true
        let day = { (n: Int) in Calendar.current.date(byAdding: .day, value: n, to: .now)! }
        let steps = { (current: Int) in ["Label Created", "We Have Your Package", "On the Way", "Out for Delivery", "Delivery"].enumerated().map {
            Step(name: $0.element, state: $0.offset < current ? "completed" : $0.offset == current ? "active" : "inactive") } }
        // UPS's published sample number pattern; none of these are real shipments
        let demo: [(String, String, String, Int, Int, String)] = [
            ("1Z999AA10123456784", "Coffee grinder", "Out for Delivery", 0, 3, "Portland, OR"),
            ("1Z999AA10123456785", "Running shoes", "On the Way", 2, 2, "Louisville, KY"),
            ("1Z999AA10123456786", "Book", "On the Way", 7, 2, "Ontario, CA"),
            ("1Z999AA10123456787", "Desk lamp", "We Have Your Package", 9, 1, "Hodgkins, IL"),
        ]
        parcels = demo.map { Parcel(number: $0.0, name: $0.1) } + [Parcel(number: "1Z999AA10123456788", name: "Headphones", archived: true)]
        for d in demo {
            let f = DateFormatter(); f.dateFormat = "EEEE, MMMM d"
            statuses[d.0] = Status(number: d.0, status: d.2, eta: d.3 == 0 ? "Today, by 8:00 P.M." : f.string(from: day(d.3)) + ", 9:00 A.M. - 1:00 P.M.",
                                   etaDate: day(d.3), delivered: false, lastLocation: d.5, service: "UPS® Ground", shipTo: "SEATTLE, WA US", steps: steps(d.4))
        }
        statuses["1Z999AA10123456788"] = Status(number: "1Z999AA10123456788", status: "Delivered", eta: "Monday, 10/12/2026 at 2:14 P.M.",
                                                etaDate: day(-8), delivered: true, lastLocation: "Seattle, WA", service: "UPS® Ground", shipTo: "SEATTLE, WA US", steps: steps(5))
    }
    #endif

    /// A made-up package anyone can add from the empty list to see the countdown. Always three days out, never asks UPS.
    static let sample = "SAMPLE"
    private static var sampleStatus: Status {
        let eta = Calendar.current.date(byAdding: .day, value: 3, to: .now)!
        let steps = [("Label Created", "completed"), ("We Have Your Package", "completed"), ("On the Way", "active"),
                     ("Out for Delivery", "inactive"), ("Delivery", "inactive")].map { Step(name: $0.0, state: $0.1) }
        return Status(number: sample, status: "On the Way", eta: eta.formatted(date: .complete, time: .omitted), etaDate: eta, delivered: false,
                      lastLocation: "Louisville, KY", service: "UPS® Ground", shipTo: "SEATTLE, WA US", steps: steps)
    }

    func addSample() {
        guard !parcels.contains(where: { $0.number == Self.sample }) else { return }
        parcels.insert(Parcel(number: Self.sample, name: String(localized: "Sample package")), at: 0)
        save()
        Task { await refresh(Self.sample) }
    }

    /// Accepts a bare number or a pasted tracking link.
    static func parse(_ text: String) -> String? { Shared.trackingNumber(in: text) }

    @discardableResult
    func add(_ text: String, name: String = "") -> Bool {
        guard let n = Store.parse(text) else { return false }
        if !parcels.contains(where: { $0.number == n }) {
            parcels.insert(Parcel(number: n, name: name), at: 0)
            save()
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }  // asks once, on the first add
        }
        Task { await refresh(n) }
        return true
    }

    func rename(_ p: Parcel, _ name: String) {
        guard let i = parcels.firstIndex(where: { $0.number == p.number }) else { return }
        parcels[i].name = name.trimmingCharacters(in: .whitespaces)
        save()
    }

    func setArchived(_ p: Parcel, _ on: Bool) {
        guard let i = parcels.firstIndex(of: p) else { return }
        parcels[i].archived = on
        save()
    }

    /// Merges the iCloud copy in: union by number, iCloud wins on archive state.
    func pullFromCloud() {
        guard syncOn, let d = cloud.data(forKey: key), let remote = try? JSONDecoder().decode([Parcel].self, from: d) else { return }
        for r in remote {
            if let i = parcels.firstIndex(where: { $0.number == r.number }) { parcels[i].archived = r.archived } else { parcels.append(r) }
        }
        UserDefaults.standard.set(try? JSONEncoder().encode(parcels), forKey: key)
    }

    func remove(_ p: Parcel) {
        parcels.removeAll { $0 == p }
        save()
    }

    func refreshAll() async {
        for p in parcels { await refresh(p.number) }
    }

    func refresh(_ n: String) async {
        guard !isDemo else { return }
        do {
            let s = n == Self.sample ? Self.sampleStatus : try await UPSPage().fetch(n)
            statuses[n] = s
            notifyIfMoved(n, s)
            errors[n] = nil
            checked[n] = .now
            publish()
            updateActivity(n, s)
            // last known delivery day, so Siri can answer without loading UPS's page
            var etas = UserDefaults.standard.dictionary(forKey: "lastETA") as? [String: Date] ?? [:]
            etas[n] = s.delivered ? nil : s.etaDate
            UserDefaults.standard.set(etas, forKey: "lastETA")
        } catch {
            errors[n] = (error as? UPSPage.Failure)?.errorDescription ?? String(localized: "UPS didn't answer. Pull to retry.")
        }
    }

    /// One notification when a package's status changes between checks ("On the Way" to "Out for Delivery").
    private func notifyIfMoved(_ n: String, _ s: Status) {
        var seen = UserDefaults.standard.dictionary(forKey: "lastStatus") as? [String: String] ?? [:]
        let old = seen[n]
        seen[n] = s.status
        UserDefaults.standard.set(seen, forKey: "lastStatus")
        guard let old, old != s.status else { return }
        let c = UNMutableNotificationContent()
        let name = parcels.first { $0.number == n }?.name ?? ""
        c.title = name.isEmpty ? String(localized: "Your package") : name
        c.body = s.delivered ? String(localized: "Delivered. It's here.") : s.status
        c.sound = .default
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: "\(n)-\(s.status)", content: c, trigger: nil))
    }

    #if os(iOS)
    nonisolated static let refreshID = "com.nulljosh.carton.refresh"
    /// iOS picks the actual time; 30 minutes is the earliest we ask for.
    nonisolated static func scheduleRefresh() {
        let r = BGAppRefreshTaskRequest(identifier: refreshID)
        r.earliestBeginDate = .now.addingTimeInterval(30 * 60)
        try? BGTaskScheduler.shared.submit(r)
    }
    #endif

    func save() {
        guard !isDemo else { return }
        let d = try? JSONEncoder().encode(parcels)
        UserDefaults.standard.set(d, forKey: key)
        if syncOn { cloud.set(d, forKey: key) }
        publish()
    }

    /// Writes the active packages where the widgets can read them, then asks them to redraw.
    func publish() {
        #if os(iOS)
        guard !isDemo else { return }
        let etas = UserDefaults.standard.dictionary(forKey: "lastETA") as? [String: Date] ?? [:]
        Shared.saveSnaps(active.map { p in
            let s = statuses[p.number]
            return Snap(number: p.number, name: p.name, status: s?.status ?? "", eta: s?.etaDate ?? etas[p.number], delivered: s?.delivered ?? false)
        })
        WidgetCenter.shared.reloadAllTimelines()
        WatchLink.shared.send(summary: active.count == 1 ? "1 package" : "\(active.count) packages", rows: active.map { p in
            let s = statuses[p.number]
            let eta = s?.etaDate ?? etas[p.number]
            return ["title": p.name.isEmpty ? p.number : p.name, "detail": [s?.status, eta?.formatted(.dateTime.weekday().month().day())].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " \u{00b7} ")]
        })
        #endif
    }

    #if os(iOS)
    // MARK: Live Activity, the countdown on the Lock Screen and in the Dynamic Island

    var canFollow: Bool { ActivityAuthorizationInfo().areActivitiesEnabled }

    func isFollowing(_ n: String) -> Bool {
        Activity<DeliveryAttributes>.activities.contains { $0.attributes.number == n }
    }

    func follow(_ p: Parcel) {
        guard !isFollowing(p.number), let s = statuses[p.number] else { return }
        let state = DeliveryAttributes.ContentState(status: s.status, eta: s.etaDate, delivered: s.delivered)
        _ = try? Activity.request(attributes: DeliveryAttributes(number: p.number, name: p.name), content: .init(state: state, staleDate: nil))
    }

    func unfollow(_ n: String) {
        for a in Activity<DeliveryAttributes>.activities where a.attributes.number == n {
            Task { await a.end(nil, dismissalPolicy: .immediate) }
        }
    }

    /// Keeps a followed package current after each check, and ends it a few hours after delivery.
    private func updateActivity(_ n: String, _ s: Status) {
        let state = DeliveryAttributes.ContentState(status: s.status, eta: s.etaDate, delivered: s.delivered)
        for a in Activity<DeliveryAttributes>.activities where a.attributes.number == n {
            Task {
                if s.delivered {
                    await a.end(.init(state: state, staleDate: nil), dismissalPolicy: .after(.now.addingTimeInterval(4 * 3600)))
                } else {
                    await a.update(.init(state: state, staleDate: nil))
                }
            }
        }
    }
    #else
    private func updateActivity(_ n: String, _ s: Status) {}
    #endif
}
