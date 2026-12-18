import SwiftUI

extension ProPlan {
    static let app = ProPlan(
        name: "Cartons Pro", base: "com.nulljosh.carton.pro", firstVersion: "1.2.0", firstBuild: "5",
        symbol: "shippingbox.fill",
        points: [("Follow as many packages as you like at once", "shippingbox"),
                 ("The countdown on your Lock Screen and in the Dynamic Island", "lock.iphone")],
        alwaysFree: "Three packages at a time, the widgets, notifications, iCloud sync and your archive stay free.",
        privacy: URL(string: "https://cartons.jaybulb.com/privacy")!)
}

extension Store {
    static let freePackages = 3
    private static var askedForShared = false

    /// How many more packages fit on the list. The sample and the archive don't count.
    var room: Int {
        ProStore.shared.isPro ? .max : max(0, Self.freePackages - active.filter { $0.number != Self.sample }.count)
    }

    /// True when another package may be added. Otherwise it opens the plans.
    func hasRoom() async -> Bool {
        if room > 0 { return true }
        return await ProStore.shared.allows()
    }

    /// Adds what Mail or Safari shared. What doesn't fit waits for room, and the plans open once, not every launch of the app.
    func addShared() async {
        if room < Shared.pending.count { await ProStore.shared.refresh() }
        let new = Shared.pending.filter { n in !parcels.contains { $0.number == n } }, fits = min(room, new.count)
        Shared.pending = Array(new.dropFirst(fits))
        for n in new.prefix(fits) { add(n) }
        if !Shared.pending.isEmpty, !Self.askedForShared {
            Self.askedForShared = true
            ProStore.shared.showingPlans = true
        }
    }
}
