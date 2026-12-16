# Security

The Cartons app has no server and no account. Tracking numbers stay on the device and in the user's own iCloud key-value store. Its only tracking requests go to ups.com, the same pages a browser would load. The website keeps your list in the browser and sends each tracking number to a Cloudflare Worker, which reads the UPS page and caches the answer for 15 minutes.

Found a problem? Email trommatic@icloud.com. Please don't open a public issue for it.
