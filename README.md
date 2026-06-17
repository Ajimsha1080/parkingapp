# ParkEase — Flutter App

Smart parking app converted from HTML/JS to Flutter.

## Project Structure

```
lib/
├── main.dart                        # Entry point + root router
├── theme/
│   └── app_theme.dart               # Colors, ThemeData
├── models/
│   ├── models.dart                  # Data models + seed data
│   └── app_state.dart               # ChangeNotifier state
├── widgets/
│   └── widgets.dart                 # Shared UI components
└── screens/
    ├── login_screen.dart            # Login + Create account
    ├── main_shell.dart              # Bottom nav shell (driver)
    ├── home_screen.dart             # Home dashboard
    ├── search_screen.dart           # Find parking + filters
    ├── lot_detail_screen.dart       # Lot detail + slot map + booking flow
    ├── booking_confirmed_screen.dart # Confirmation + QR receipt
    ├── bookings_screen.dart         # My bookings (active/upcoming/history)
    ├── profile_screen.dart          # User profile + settings
    └── admin_dashboard_screen.dart  # Admin panel (dashboard/lots/bookings/settings)
```

## Features Implemented

### Driver
- ✅ Login / Create account
- ✅ Home with nearby lots + active booking banner
- ✅ Search with filter chips (cheapest, nearest, EV, 24h, etc.)
- ✅ Lot detail with Details / Slot Map / Reviews tabs
- ✅ Interactive slot selector (available/occupied/reserved/maintenance)
- ✅ Booking flow: configure → payment method → confirm
- ✅ Booking confirmed screen with QR code + receipt
- ✅ My Bookings: active / upcoming / history tabs
- ✅ Exit & cancel flows
- ✅ Reviews: view + submit
- ✅ Profile: info, vehicles, preferences, wallet
- ✅ Favourites

### Admin
- ✅ Admin dashboard with KPI cards + bar chart
- ✅ Lot occupancy overview
- ✅ Lots management: toggle active, edit rates, delete
- ✅ All bookings view with mark-exit action
- ✅ Settings panel

## Getting Started

```bash
flutter pub get
flutter run
```

## Login Credentials (Demo)

| Role   | Phone/Email      | Password |
|--------|-----------------|----------|
| Driver | any             | any      |
| Admin  | admin           | any      |

## Dependencies

- `provider` — state management
- `google_fonts` — DM Sans font
- `intl` — date formatting

## Design

Colors and design tokens faithfully mapped from the original HTML/CSS:
- Primary blue: `#185FA5`
- Success green: `#3B6D11`
- Warning amber: `#854F0B`
- Danger red: `#A32D2D`
- Background: `#F2F4F8`
