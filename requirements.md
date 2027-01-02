# Store Car / متجر السيارات — Requirements

## Product identity
- App and web name: **Store Car / متجر السيارات** (replaces the old "أوتو ماركت / AutoMarket" branding everywhere, including page title, header logo, footer, and metadata).
- Professional car icon (navy/orange) shared between the Flutter app and the web favicon/logo.

## Currency (Syria)
- All prices are shown in the **new Syrian pound (ل.س)** with the USD equivalent next to them.
- Conversion uses the official Central Bank of Syria bulletin buy rate: **134 SYP per 1 USD** (bulletin dated 26 Dec 2026; sell 135). The rate is a fixed constant (`USD_RATE = 134`) and must be updated manually when the bulletin changes.
- Seed car prices were converted from the old Saudi-riyal demo values into new-SYP amounts that keep realistic USD equivalents.
- Price filter range on web was rescaled to new-SYP values (default max 70,000,000 ل.س).

## Cities and seed data
- Cities are Syrian: دمشق، حلب، حمص، اللاذقية، طرطوس، حماة، إدلب، درعا، السويداء، الحسكة، دير الزور، الرقة.
- Seed sellers/phones are Syrian demo numbers (+963 …). Default sell-form city is دمشق.

## Support
- Email: `kenan.awad@gmail.com` (mailto link).
- WhatsApp: `00963957372006` (display) / `https://wa.me/963957372006` (link).
- Shown in the web footer and the profile page support section, matching the Flutter app.

## Listing management
- In «إعلاناتي», the owner can edit or delete any of their own car listings, across published, pending, rejected, and sold statuses.
- Editing opens the existing listing prefilled; saving preserves its status and updates persisted data. Deletion requires explicit confirmation and removes the listing from the user's list and marketplace.
- Flutter uses the authenticated owner identity and Supabase RLS for update/delete authorization; unauthenticated demo mode edits only its local demo-owned listings.
- Web demo management is scoped to listings marked as the current demo user's (`mine`) and persists in that browser's localStorage; it is not server-backed account security.

## Welcome splash (web + app parity)
- Green gradient backdrop, car drifts in from the left to the centre with tire-skid sound and smoke, brand text fades in, then the app continues to the home page. Tap / "تخطي" skips.
- Web: shown once per browser session (sessionStorage), ~3.5s, sound guarded so audio failure never breaks the page.

## Persistence note
- Web demo data is stored in localStorage; the cars key was bumped to `am_cars_v3` so returning visitors get the new SYP seed data instead of cached riyal prices.

## User and administrator management
- User roles are `user`, `dealer`, and `admin`; the authenticated profile and server-side Supabase policies are the source of truth. A role must never be granted by client-side state or local storage.
- A signed-in administrator can search and page through profiles, promote/demote accounts, block/unblock accounts, and verify dealer accounts. User records are disabled rather than deleted so listings and conversations retain their ownership history.
- A protected database function authorizes each administrative change, prevents self-lockout, and prevents demoting or blocking the last active administrator. The first administrator is bootstrapped only through the trusted Supabase SQL Editor.
- Flutter provides email/password sign-in and sign-up, displays the admin entry only after the current profile role is confirmed, and guards the admin screen. Unauthenticated or non-admin users must be denied even if they navigate directly to `/admin`.
- The current web storefront is a localStorage-only demo without account authentication or a server runtime; it must not offer client-only role changes or claim to manage real accounts. Real web administration requires an authenticated server-backed web integration.
