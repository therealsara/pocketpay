# PocketPay

A mobile wallet application built with Flutter, inspired by the user experience of mobile financial services in Bangladesh. Developed as a university project for the Mobile Application Development course.

> All transactions are simulated and stored locally on the device. No real money, bank accounts or payment gateways are involved.

## Features

- Splash, Login and Registration with validation
- Dashboard with balance card (hide/show), service grid and offers
- Send Money, Add Money, Cash Out (1.85% fee), Mobile Recharge
- Merchant Payment and Bill Payment (Electricity, Gas, Water, Internet)
- Simulated QR Payment
- Transaction History with search, filters and details
- Profile, Settings, Change PIN, Help and Support
- PIN confirmation for every transaction
- Local data persistence (balance and history survive restarts)

## Tech Stack

- Flutter and Dart
- Provider (state management)
- SharedPreferences (local storage)
- Intl (BDT currency and date formatting)

## Project Structure

```
lib/
  main.dart
  models/      user and transaction models
  providers/   WalletProvider (state)
  services/    storage and wallet logic
  screens/     all app screens
  widgets/     reusable UI components
  theme/       colors and theme
  utils/       validators, formatters, transaction flow
```

## Run the Project

```
flutter pub get
flutter run
```

## Build the APK

```
flutter build apk --release
```

The APK is created at `build/app/outputs/flutter-apk/app-release.apk`.

## Author

Sara Jamil
ID: 2220294