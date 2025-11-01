# 💰 BillSplitr

<div align="center">
  <img src="https://img.shields.io/badge/iOS-17.0+-blue.svg" alt="iOS 17.0+">
  <img src="https://img.shields.io/badge/Swift-5.9-orange.svg" alt="Swift 5.9">
  <img src="https://img.shields.io/badge/SwiftUI-Latest-green.svg" alt="SwiftUI">
  <img src="https://img.shields.io/badge/Supabase-Backend-purple.svg" alt="Supabase">
  <img src="https://img.shields.io/badge/License-MIT-lightgrey.svg" alt="License">
</div>

<br>

**BillSplitr** is a modern iOS expense-splitting application built with SwiftUI and Supabase. The app helps roommates, friends, and families track shared expenses, split bills automatically, and settle debts efficiently with a beautiful, intuitive interface.

## ✨ Features

### 🔐 Authentication & User Management
- Secure email/password authentication via Supabase Auth
- Beautiful onboarding flow with smooth animations
- User profile management with avatar support
- Session management with automatic token refresh

### 🏠 Groups Management
- Create custom groups with icons and colors
- Add/remove group members
- Real-time balance tracking per group
- Group roles (Admin/Member)
- Detailed group statistics

### 💰 Expense Tracking
- Add expenses with categories (Food, Transport, Utilities, etc.)
- Smart expense splitting (Equal, Percentage, Custom)
- OCR receipt scanning using Vision framework
- Multi-currency support (10+ currencies)
- Receipt photo attachments
- Expense history and filtering

### 📊 Smart Balance Calculation
- Automatic debt calculation algorithm
- Optimized settlement transactions
- Visual balance indicators
- Real-time balance updates
- Settlement history tracking

### 📈 Dashboard & Analytics
- Home dashboard with balance overview
- Monthly spending charts
- Category-based expense breakdown
- Activity feed with timeline view
- Spending insights and trends

### 🔔 Notifications
- Payment reminders
- Group invitations
- Expense updates
- Settlement notifications

### 🎨 Beautiful UI/UX
- Modern SwiftUI design
- Dark/Light mode support
- Smooth animations and transitions
- Haptic feedback
- Accessibility support

## 🏗️ Architecture

The app follows **MVVM (Model-View-ViewModel)** architecture pattern:

```
BillSplitr/
├── Models/          # Data models (User, Group, Expense, etc.)
├── ViewModels/      # Business logic and state management
├── Views/           # SwiftUI views and components
├── Services/        # API services (Supabase, OCR, Notifications)
└── Utils/           # Utilities, extensions, and helpers
```

### Technologies

- **SwiftUI**: Modern declarative UI framework
- **Supabase**: Backend as a Service (PostgreSQL, Auth, Storage)
- **Vision Framework**: OCR for receipt scanning
- **Async/Await**: Modern Swift concurrency
- **Combine**: Reactive programming
- **Charts**: Native iOS Charts framework

## 📋 Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+
- Active Supabase account
- CocoaPods or Swift Package Manager

## 🚀 Getting Started

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/BillSplitr.git
cd BillSplitr
```

### 2. Setup Supabase

1. Create a new project at [Supabase](https://app.supabase.com)
2. Get your project URL and anon key from the project settings
3. Run the SQL scripts from `billsplitr_readme.md` to create the database schema
4. Set up Storage buckets for receipts and avatars

### 3. Configure API Keys

**Option 1: Using Info.plist (Recommended)**

1. Open the project in Xcode
2. Go to your target's Build Settings
3. Add custom build settings:
   - `SUPABASE_URL` = Your Supabase project URL
   - `SUPABASE_ANON_KEY` = Your Supabase anon key
4. In `Constants.swift`, the values will be read from Bundle.main

**Option 2: Direct Configuration**

Edit `BillSplitr/Utils/Constants.swift`:

```swift
struct Supabase {
    static let url = "YOUR_SUPABASE_URL_HERE"
    static let anonKey = "YOUR_SUPABASE_ANON_KEY_HERE"
}
```

⚠️ **Important**: Never commit your actual API keys to the repository. Use environment variables or configuration files that are excluded in `.gitignore`.

### 4. Install Dependencies

The project uses Swift Package Manager. Dependencies will be resolved automatically when you open the project in Xcode:

- Supabase Swift SDK
- SwiftUI Charts (built-in with iOS 16+)

### 5. Run the App

1. Open `BillSplitr.xcodeproj` in Xcode
2. Select your target device or simulator
3. Press `Cmd + R` to build and run

## 📱 Screenshots

<div align="center">
  <img src="docs/screenshots/home.png" width="200" alt="Home Screen">
  <img src="docs/screenshots/groups.png" width="200" alt="Groups">
  <img src="docs/screenshots/expense.png" width="200" alt="Add Expense">
  <img src="docs/screenshots/balance.png" width="200" alt="Balance">
</div>

## 🗄️ Database Schema

The app uses Supabase (PostgreSQL) with the following main tables:

- `users` - User profiles
- `groups` - Expense groups
- `group_members` - Group membership
- `expenses` - Expense records
- `expense_splits` - How expenses are split among members
- `settlements` - Payment records
- `wallets` - User wallet balances
- `transactions` - Transaction history

See `billsplitr_readme.md` for complete SQL schema.

## 🔐 Security

- **Row Level Security (RLS)**: All database tables use RLS policies
- **Authentication**: Secure password hashing via Supabase Auth
- **API Keys**: Stored securely, never committed to repository
- **Data Privacy**: Users can only access their own data and groups
- **Encrypted Storage**: Receipt images stored securely in Supabase Storage

## 🧪 Testing

```bash
# Run unit tests
xcodebuild test -scheme BillSplitr -destination 'platform=iOS Simulator,name=iPhone 15'

# Run UI tests
xcodebuild test -scheme BillSplitr -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:BillSplitrUITests
```

## 📦 Project Structure

```
BillSplitr/
├── App/
│   └── BillSplitrApp.swift
├── Models/
│   ├── User.swift
│   ├── Group.swift
│   ├── Expense.swift
│   └── ...
├── ViewModels/
│   ├── AuthViewModel.swift
│   ├── GroupViewModel.swift
│   └── ...
├── Views/
│   ├── Authentication/
│   ├── Main/
│   ├── Groups/
│   └── Components/
├── Services/
│   ├── SupabaseService.swift
│   ├── OCRService.swift
│   └── ...
└── Utils/
    ├── Constants.swift
    └── Extensions/
```

## 🎨 Design System

### Colors
- **Primary**: `#5B7FFF` (Blue)
- **Secondary**: `#7C3AED` (Purple)
- **Success**: `#10B981` (Green)
- **Warning**: `#F59E0B` (Orange)
- **Error**: `#EF4444` (Red)

### Typography
- **Headings**: SF Pro Display Bold (28-32pt)
- **Body**: SF Pro Text Regular (16-17pt)
- **Captions**: SF Pro Text Regular (14pt)

## 🛠️ Development

### Adding a New Feature

1. Create the model in `Models/`
2. Add service methods in `Services/`
3. Create ViewModel in `ViewModels/`
4. Build UI in `Views/`
5. Test thoroughly

### Code Style

- Follow Swift naming conventions
- Use SwiftUI best practices
- Keep ViewModels thin and focused
- Document public APIs
- Write unit tests for business logic

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📧 Contact

For questions or support, please open an issue on GitHub.

## 🙏 Acknowledgments

- [Supabase](https://supabase.com) for the amazing backend platform
- [SwiftUI](https://developer.apple.com/xcode/swiftui/) for the UI framework
- Apple for Vision framework and OCR capabilities

---

<div align="center">
  Made with ❤️ using SwiftUI and Supabase
</div>

