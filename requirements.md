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

## Welcome splash (web + app parity)
- Green gradient backdrop, car drifts in from the left to the centre with tire-skid sound and smoke, brand text fades in, then the app continues to the home page. Tap / "تخطي" skips.
- Web: shown once per browser session (sessionStorage), ~3.5s, sound guarded so audio failure never breaks the page.

## Persistence note
- Web demo data is stored in localStorage; the cars key was bumped to `am_cars_v3` so returning visitors get the new SYP seed data instead of cached riyal prices.
