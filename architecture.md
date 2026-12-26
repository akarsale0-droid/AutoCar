# Store Car / متجر السيارات — Architecture & Design

## Stack
- Web: React + Vite + Tailwind (existing template), wouter routing, localStorage demo store (`client/src/store.tsx`), seed data in `client/src/data.ts`.
- Mobile: Flutter (Riverpod, go_router) in `flutter-app/`. Both share brand, currency constants, support contacts, and splash concept.

## Design (existing, reused)
- **Design Movement:** Modern Arabic automotive marketplace — navy (#0B1D3A) + orange (#FF6B1A) Material-style cards.
- **Core Principles:** Big car imagery, dual-currency price clarity, transparent body-condition diagram, RTL-first Arabic UI.
- **Color Philosophy:** Deep navy conveys trust/officialdom (fits central-bank pricing); orange signals deals and CTAs; green reserved for the welcome splash and success states.
- **Layout Paradigm:** Marketplace grid with sticky header search, centered sell FAB (mobile), filter sidebar on browse.
- **Signature Elements:** Dual price line (ل.س + ≈ $), body-part diagram with 4 states, orange "أضف إعلان" pill.
- **Interaction Philosophy:** Every price is instantly comparable in USD; support is always one tap away (mail/WhatsApp).
- **Animation:** Splash drift (car from left to centre, smoke, fade-in brand), card hover zoom, Hero-like transitions.
- **Typography:** System Arabic stack via Tailwind; black weights for prices/headings.
- **Brand Essence:** "متجر السيارات — سوق سوريا للسيارات بأسعار واضحة بالليرة والدولار." Adjectives: موثوق، شفاف، سريع.
- **Brand Voice:** "شوف السعر بالليرة وبما يقابله بالدولار الرسمي" / "بيع سيارتك اليوم، واستلم تنبيهات فورية عند وصول مشتري جاد."
- **Wordmark & Logo:** Orange rounded square with car glyph + "متجر السيارات" wordmark; matches app icon navy/orange.
- **Signature Brand Color:** Orange `#FF6B1A` on navy `#0B1D3A`.

## Currency constants (single source of truth per platform)
- Web: `USD_RATE = 134`, `LOCAL_SYMBOL = "ل.س"`, `SUPPORT_EMAIL`, `SUPPORT_WHATSAPP_DISPLAY`, `SUPPORT_WHATSAPP_LINK` in `client/src/data.ts`.
- Flutter: `AppConfig.usdToLocalRate = 134` in `flutter-app/lib/core/config/app_config.dart`. Keep both in sync when the CBS bulletin changes.
