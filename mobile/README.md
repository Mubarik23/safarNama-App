# SafarNama PK — Flutter Mobile App (`mobile/`)

Android & iOS companion app for **SafarNama PK**, built with Flutter, Riverpod, GoRouter, OpenStreetMap (`flutter_map`), and Supabase.

## Features Implemented (MVP Phases 1–7)

- **Editorial Design System (`lib/core/theme/`)**: Warm Bone Linen (`#F6F4EE`) & Deep Ink (`#191816`) light theme + Warm Charcoal (`#141311`) & Raw Bone (`#EDE8DC`) dark theme with Alpine Pine (`#1B4332` / `#2D6A4F`) accents, Fraunces + Plus Jakarta Sans typography, persisted in `SharedPreferences`.
- **Guest Browsing + Supabase Auth (`lib/features/auth/`)**: Browse all destinations, tours, stays, 4x4 vehicles, and road advisories without mandatory login. Includes Sign In, Create Account, Email Verification resend, Forgot Password, and Profile screen.
- **5-Tab Persistent Shell + Drawer (`lib/core/router/`)**:
  1. **Home**: Live animated NHMP highway ticker, regional filter chips (Hunza, Skardu, Swat, Kumrat, Gwadar, Kashmir), destination spotlights, and featured expeditions.
  2. **Tours**: Search & destination filters + full Tour Detail screen with gallery, trip specs, and expandable day-by-day itinerary.
  3. **Stays**: Nightly PKR budget slider & mountain amenity filters + Stay Detail screen.
  4. **4x4 Fleet**: Chauffeured mountain SUVs, Willys jeeps, Grand Cabins, and Coasters with category filtering.
  5. **Roads**: Live highway & pass clearance statuses (`open`, `restricted`, `closed`) with pull-to-refresh and Supabase Realtime stream subscription.
- **Interactive Spatial Map (`lib/features/map/`)**: OpenStreetMap (`flutter_map`) centered on Pakistan with interactive markers and bottom sheets for valleys, resorts, and road alerts.
- **5-Step Booking Wizard & My Bookings (`lib/features/booking/`)**: Dates & group size, lead traveller info, itemized PKR summary, mock payment selection (JazzCash, Easypaisa, Raast, Cash on Arrival), confirmation receipt (`BK-PK-XXXXX`), and reservation cancellation.

## Quick Start

1. **(Optional) Configure Supabase Cloud**:
   - Run the SQL migrations in [`../supabase/migrations/001_safarnama_schema_and_rls.sql`](../supabase/migrations/001_safarnama_schema_and_rls.sql) and [`../supabase/migrations/002_seed_catalog.sql`](../supabase/migrations/002_seed_catalog.sql) in your Supabase SQL Editor.
   - Copy `.env.example` to `.env` inside `mobile/` and paste your `SUPABASE_URL` and `SUPABASE_ANON_KEY`.
   - *Note*: If `.env` keeps placeholder values, the app runs seamlessly offline using the curated Pakistan catalogue and local persistence.

2. **Generate platform runners (if needed), install packages & run**:
   ```bash
   cd mobile
   flutter create . --org com.safarnama --project-name safarnama_pk
   flutter pub get
   flutter run
   ```

3. **Run static analysis & tests**:
   ```bash
   flutter analyze
   flutter test
   ```
