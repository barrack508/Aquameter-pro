# 💧 AquaMeter Pro

A beautiful, modern Flutter PWA for water meter reading and billing.  
Designed for field staff — high-contrast, thumb-friendly, works offline.

---

## ✨ Features

- **4 Complete Screens**: Dashboard → Client Profile → Data Entry → Success
- **Glassmorphism UI**: Deep blue + aqua gradient with frosted glass cards
- **Real-time Billing**: Instant KES calculation as you type
- **Shake on Error**: Red screen + shake animation if reading is invalid
- **Smart FAB**: QR code scanner button on dashboard
- **Usage Charts**: fl_chart bar graphs for 3-month consumption history
- **Animated Entries**: flutter_animate staggered reveal on every screen
- **Offline Ready**: All data flows locally (Supabase integration next)

---

## 🏗️ Project Structure

```
lib/
├── main.dart                       # App entry point
├── theme/
│   └── app_theme.dart              # Colors, gradients, typography
├── models/
│   └── client_model.dart           # ClientModel + mock data
├── widgets/
│   └── glass_card.dart             # GlassCard, AquaButton, StatusBadge
└── screens/
    ├── dashboard_screen.dart        # Home / control center
    ├── client_profile_screen.dart   # Client info + usage chart
    ├── data_entry_screen.dart       # Meter reading input + billing
    └── success_screen.dart          # Confirmation + next action
```

---

## 🚀 Setup

### Prerequisites
- Flutter 3.x with Dart 3.x
- For web/PWA: `flutter config --enable-web`

### Install & Run

```bash
cd aquameter_pro
flutter pub get
flutter run -d chrome         # PWA in browser
flutter run -d android        # Android
flutter run -d ios            # iOS
```

### Build PWA for Production

```bash
flutter build web --release
# Output in build/web/ — deploy to Firebase, Vercel, Netlify, etc.
```

---

## 🎨 Design System

| Token         | Value          | Use                        |
|---------------|----------------|----------------------------|
| `deepBlue`    | `#0D47A1`      | Primary backgrounds        |
| `aqua`        | `#00ACC1`      | Accent, borders            |
| `aquaBright`  | `#00E5FF`      | Highlights, values         |
| `success`     | `#00E676`      | Valid state, confirmations |
| `error`       | `#FF5252`      | Invalid reading state      |

---

## 📦 Dependencies

| Package           | Version  | Purpose                  |
|-------------------|----------|--------------------------|
| `google_fonts`    | ^6.1.0   | Outfit typeface          |
| `fl_chart`        | ^0.68.0  | Usage bar charts         |
| `flutter_animate` | ^4.5.0   | Screen entry animations  |
| `intl`            | ^0.19.0  | Date formatting          |

---

## 🔜 Next Steps (Backend)

- [ ] Connect Supabase for client & reading storage
- [ ] Add authentication (staff login)
- [ ] Real QR scanner integration (`mobile_scanner`)
- [ ] GPS-based next meter suggestion
- [ ] Africa's Talking SMS API for client notifications
- [ ] Offline sync queue with Hive or SQLite
