<p align="center">
  <img src="public/images/logo-icon.png" alt="SafarNama PK" width="96" />
</p>

<h1 align="center">SafarNama PK</h1>

<p align="center">
  <strong>Your Journey, Your Story</strong><br />
  Pakistan's real-time domestic travel ecosystem for guided tours, mountain stays, chauffeured 4x4 fleet rentals, interactive maps, and northern highway clearance — built across <strong>Next.js 15</strong>, <strong>Flutter</strong>, and <strong>Supabase</strong>.
</p>

---

## Overview

Domestic travelers in Pakistan often piece together trips across unverified social media posts, scattered jeep contacts, USD-priced international apps, and unpredictable seasonal passes. **SafarNama PK** brings every stage of domestic journey planning into one unified registry priced natively in **PKR**.

Guests can browse destinations, tours, stays, 4x4 vehicles, and highway statuses freely without a forced login wall, while authenticated travelers sync profiles and reservations with Supabase.

---

## Key Features

- **Destinations & Explore Directory:** Curated coverage across **Gilgit-Baltistan** (Hunza, Skardu, Fairy Meadows), **Khyber Pakhtunkhwa** (Swat, Kalam, Kumrat, Naran/Kaghan, Chitral), **Azad Jammu & Kashmir** (Neelum Valley, Arang Kel), **Balochistan** (Gwadar, Makran Coast), and **Punjab** (Lahore, Cholistan) with region and category filters.
- **Guided Tour Packages:** Expandable day-by-day itineraries, inclusions, seat availability, photo galleries, and transparent per-traveler PKR tariffs.
- **Mountain Stays & Glamping Pods:** Resorts, heritage properties (such as Shigar Fort), lakeside cottages, and eco-pods with nightly PKR budget sliders and mountain amenity filters (heating, power backup, Wi-Fi).
- **4x4 Mountain Fleet & Rentals:** Chauffeured Prado TX 4x4s, local union Willys jeeps, Toyota Hiace Grand Cabins, and Coasters matched to terrain suitability (Deosai, Raikot–Tato, Babusar, Makran).
- **Live Highway & Pass Clearance:** Color-coded advisories (`Open`, `Daylight Only`, `4x4 Jeep Only`, `Closed`) for N-35 KKH, N-15 Babusar Pass, S-1 Jaglot–Skardu Expressway, Raikot–Tato, Deosai, and N-10 Makran Coastal Highway, powered by Supabase Realtime and a live ticker.
- **Interactive Pakistan Spatial Map:** Free OpenStreetMap tiles (`Leaflet` on Web, `flutter_map` on Mobile) plotting valleys, stays, routes, and highway advisories.
- **PKR Travel Budget Calculator & Saved Places:** Interactive trip cost estimator and personal bookmarking for destinations and trip plans.
- **5-Step Booking Wizard & My Bookings:** Dates & group size, lead traveler details (with CNIC support for northern checkpoints), itemized PKR summary, local payment options (**JazzCash, Easypaisa, Raast, Cash on Arrival** — demo/mock checkout for MVP), instant `BK-PK-XXXXX` confirmation receipts, and cancellation support.
- **Supabase Authentication (`/auth`, `/login`, `/signup`):** Email/password sign-in and sign-up, password reset, email verification resend, and editable traveler profiles (`profiles` table).

---

## Architecture & Tech Stack

| Layer | Technology | Location |
|---|---|---|
| **Web App (Primary)** | Next.js 15 (App Router), React 18, ESLint | [`app/`](app), [`components/`](components), [`lib/`](lib) |
| **Mobile App (Android / iOS)** | Flutter, Riverpod, GoRouter, `flutter_map` + `latlong2`, `supabase_flutter` | [`mobile/`](mobile) |
| **Static SPA Prototype** | Vanilla ES6+ Modules, Leaflet, Chart.js Admin Console | [`index.html`](index.html), [`js/`](js), [`css/`](css) |
| **Backend & Database** | Supabase PostgreSQL, PKCE Auth, Realtime (`road_status`), Row-Level Security | [`supabase/migrations/`](supabase/migrations) |
| **Offline / Demo Resilience** | Hybrid repositories fall back to curated local Pakistan datasets when offline | [`lib/data/`](lib/data), [`mobile/lib/shared/data/`](mobile/lib/shared/data) |

---

## Editorial Design System

SafarNama PK follows an **Expedition Gazette & Field Registry** aesthetic with crisp 1px borders and zero heavy shadows or neon gradients:

| Token | Light Mode (Warm Bone Linen) | Dark Mode (Editorial Night) |
|---|---|---|
| **Page Canvas** | `#F6F4EE` | `#141311` |
| **Card Surface** | `#FFFFFF` | `#1A1916` |
| **Elevated Surface** | `#EDE8DC` | `#24221D` |
| **Primary Text** | `#191816` (Deep Ink) | `#EDE8DC` (Warm Bone) |
| **Primary Accent** | `#1B4332` (Alpine Pine) | `#2D6A4F` (Luminous Pine) |
| **Typography** | **Fraunces** (Headings) + **Plus Jakarta Sans** (Body) | **Fraunces** + **Plus Jakarta Sans** |

---

## Project Structure

```text
SafarNama/
├── app/                     # Next.js 15 App Router pages (/auth, /explore, /tours, /hotels, /transport, /road-status, /map, /budget-calculator, /trips, /saved, /ai-planner)
├── components/              # Shared React UI (Header, Footer, InteractiveMap, TravelBudgetCalculator, RoadsTicker)
├── lib/                     # Supabase SSR/browser clients & curated Pakistan data modules
├── mobile/                  # Flutter companion app (Android, iOS, Web)
│   ├── lib/core/            # Editorial theme, GoRouter shell, Supabase client & constants
│   ├── lib/features/        # Feature slices (auth, home, tours, hotels, transport, road_status, map, booking, profile)
│   └── test/app_test.dart   # Unit & widget tests (PKR math, navigation, auth validation, booking wizard)
├── supabase/migrations/     # SQL schema, signup trigger, Realtime setup, RLS policies & seed catalog
├── styles/ & css/           # Design tokens & stylesheets
├── public/images/           # Brand logo & static assets
└── index.html & js/         # Zero-build static SPA & admin prototype
```

---

## Getting Started

### 1. Set Up Supabase (Optional — Offline/Demo Mode Works Out of the Box)
1. Create a project on [Supabase](https://supabase.com) and open **SQL Editor**.
2. Run [`supabase/migrations/001_safarnama_schema_and_rls.sql`](supabase/migrations/001_safarnama_schema_and_rls.sql) to create all 8 tables (`profiles`, `destinations`, `tours`, `hotels`, `vehicles`, `road_status`, `bookings`, `payments`), enable Row-Level Security, and configure Realtime.
3. Run [`supabase/migrations/002_seed_catalog.sql`](supabase/migrations/002_seed_catalog.sql) to seed Pakistani destinations and live road corridors.
4. Copy `.env.example` to `.env.local` in the root folder and set `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY`.
5. Copy `mobile/.env.example` to `mobile/.env` and set `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`.

### 2. Run the Next.js Web App
```bash
npm install
npm run dev
```
Open `http://localhost:3000`.

Useful checks:
```bash
npm run lint
npm run build
```

### 3. Run the Flutter Mobile App
```bash
cd mobile
flutter pub get
flutter run
```
To run automated unit & widget tests:
```bash
flutter analyze
flutter test
```

### 4. Run the Static SPA Prototype
Serve the repository root with any static HTTP server (such as VS Code Live Server or `npx serve .`) and open `index.html`.

---

## Security & Testing Highlights

- **Row-Level Security (RLS) on every table:** Guests and signed-in travelers can read public catalog/road tables; users can only read and write their own `profiles` and `bookings`; catalog mutations require a database-verified `admin` role (`public.is_admin()`).
- **No client-side secrets:** All `.env.local` and `mobile/.env` files are git-ignored. Payment verification in production is designed to run server-side via Supabase Edge Functions rather than trusting client status updates.
- **Verified checks:** Next.js passes `npm run lint` and `npm run build` across all 22 routes; [`mobile/test/app_test.dart`](mobile/test/app_test.dart) covers PKR pricing/formatting, 5-tab navigation, auth validation, and the end-to-end 5-step booking wizard.
