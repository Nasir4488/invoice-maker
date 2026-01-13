# Invoice Pro - Professional Invoice Maker

A modern, feature-rich invoice management application built with Flutter. Create, manage, and track professional invoices with ease. Generate PDF invoices, manage clients, and sync your data to the cloud.

![Flutter](https://img.shields.io/badge/Flutter-3.6.0-blue.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)

## ✨ Features

### 📄 Invoice Management
- **Create Professional Invoices**
  - Cash Receipt templates
  - Business Invoice templates
  - Customizable invoice fields
  - Multiple currency support
  - Tax calculation

- **Invoice Tracking**
  - Dashboard with revenue statistics
  - Track invoice status (Draft, Sent, Pending, Paid, Overdue)
  - Payment tracking and history
  - Monthly revenue reports

### 👥 Client Management
- Add and manage client information
- Quick access to client details
- Client-based invoice filtering

### 🔒 Security & Privacy
- App lock with PIN protection
- Secure cloud backup with Firebase
- Data encryption
- Privacy-focused design

### ☁️ Cloud Sync & Backup
- Automatic data synchronization
- Firebase cloud storage
- Backup and restore functionality
- Cross-device access

### 📱 User Experience
- Beautiful, modern UI design
- Dark/Light theme support
- Intuitive navigation
- Smooth animations and transitions
- Responsive design

### 📊 Dashboard Analytics
- Total revenue tracking
- Paid invoices count and amount
- Pending invoices monitoring
- Monthly payment statistics
- Overdue invoice alerts

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.6.0 or higher)
- Dart SDK
- Android Studio / Xcode (for mobile development)
- Firebase account (for cloud features)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/invoice_maker.git
   cd invoice_maker
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   
   The app uses Firebase for authentication and cloud storage. You need to:
   
   - Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
   - Add your Android/iOS apps to the Firebase project
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place them in:
     - `android/app/google-services.json`
     - `ios/Runner/GoogleService-Info.plist`
   - Run FlutterFire CLI to configure:
     ```bash
     flutterfire configure
     ```

4. **Run the app**
   ```bash
   flutter run
   ```

## 📖 Usage Guide

### Creating an Invoice

1. Open the app and navigate to the Dashboard
2. Tap on "Cash Receipt" or "Business Invoice"
3. Fill in the invoice details:
   - Client information
   - Invoice items and quantities
   - Tax rates (if applicable)
   - Payment terms
4. Review and save the invoice
5. Generate PDF or share the invoice

### Managing Clients

1. Go to the "Clients" tab
2. Tap the "+" button to add a new client
3. Fill in client details (name, email, address, etc.)
4. Save and use when creating invoices

### Cloud Backup

1. Go to Settings
2. Enable cloud sync (requires Firebase authentication)
3. Your invoices will automatically sync to the cloud
4. Access your data from any device

### App Lock

1. Go to Settings
2. Enable "App Lock"
3. Set a 4-digit PIN
4. The app will require PIN entry when opened or resumed

## 🏗️ Project Structure

```
lib/
├── controllers/          # State management (GetX)
│   ├── firebase_data_controller.dart
│   ├── theme_controller.dart
│   ├── currency_tax_controller.dart
│   └── ...
├── models/              # Data models
│   ├── invoice_data.dart
│   ├── InvoiceItem.dart
│   └── ...
├── screens/             # UI screens
│   ├── invoice_home_screen.dart
│   ├── invoice.dart
│   ├── clients.dart
│   └── settings/
├── widgets/             # Reusable widgets
│   ├── invoice_card_widget.dart
│   ├── cashReceiptTemplate.dart
│   └── ...
├── utils/               # Utility functions
├── themes/              # App theming
└── main.dart            # App entry point
```

## 🔧 Configuration

### Android Configuration

- **Package Name**: `com.invoiceMaker.invoice_maker`
- **Min SDK**: 21
- **Target SDK**: Latest

### iOS Configuration

- **Bundle ID**: `com.invoiceMaker.invoiceMaker`
- **Minimum iOS Version**: 12.0

## 📦 Dependencies

### Core Dependencies
- `flutter` - UI framework
- `get` - State management and navigation
- `firebase_core` - Firebase integration
- `firebase_auth` - Authentication
- `cloud_firestore` - Database
- `firebase_storage` - File storage

### PDF & Files
- `pdf` - PDF generation
- `path_provider` - File system access
- `open_file` - Open generated files
- `share_plus` - Share invoices
- `file_picker` - File selection

### UI & Design
- `google_fonts` - Custom fonts
- `cupertino_icons` - iOS-style icons

See `pubspec.yaml` for the complete list of dependencies.

## 🧪 Testing

Run tests with:
```bash
flutter test
```

## 📱 Building for Production

### Android

1. **Set up signing**
   - Create a keystore file
   - Configure signing in `android/app/build.gradle`
   - See [Android Signing Guide](https://docs.flutter.dev/deployment/android#signing-the-app)

2. **Build APK**
   ```bash
   flutter build apk --release
   ```

3. **Build App Bundle** (for Play Store)
   ```bash
   flutter build appbundle --release
   ```

### iOS

1. **Configure signing in Xcode**
2. **Build for release**
   ```bash
   flutter build ios --release
   ```

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Firebase for backend services
- All open-source contributors

## 📞 Support

For issues, questions, or suggestions, please open an issue on GitHub.

## 🔄 Version History

See [CHANGELOG.md](CHANGELOG.md) for version history and updates.

---

**Made with ❤️ using Flutter**
# invoice-maker
