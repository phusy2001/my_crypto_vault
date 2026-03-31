# MyCryptoVault

A secure, self-custodial multi-chain crypto wallet built with Flutter.

## Preview

![App Preview](assets/preview.png)

## Features

- **Wallet management** — Create a new wallet (BIP-39 mnemonic) or import via seed phrase / private key
- **Multi-token dashboard** — Live prices via Binance REST + WebSocket, with real-time sparklines
- **Favorites & sorting** — Star tokens, filter to favorites, sort by name / value / 24 h change
- **Transaction history** — Paginated infinite-scroll list with send / receive / pending / failed states
- **Send transactions** — Estimate gas fee before broadcasting signed transactions on-chain
- **QR support** — Scan a recipient address with the camera or show your own address as a QR code
- **Biometric unlock** — Optional Face ID / fingerprint authentication (opt-in)
- **PIN protection** — 6-digit PIN required on every launch; auto-locks after configurable inactivity timeout
- **Dark / light theme** — Follows system preference
- **Secure storage** — Private keys and seed phrases stored only in `flutter_secure_storage`; never logged or exposed

## Architecture

```
lib/
├── core/          # Constants, DI (get_it), security services, utilities
├── data/          # Datasources (Hive, Ethereum, Binance), models, repository impls
├── domain/        # Entities, repository interfaces, use cases
└── presentation/  # BLoC state management, pages, widgets, router
```

Follows **Clean Architecture** with a strict layer dependency rule (presentation → domain ← data).

## Tech Stack

| Layer | Library |
|---|---|
| State management | `flutter_bloc` + `bloc_concurrency` |
| Dependency injection | `get_it` |
| Local storage | `hive_flutter` |
| Secure storage | `flutter_secure_storage` |
| Biometrics | `local_auth` |
| Blockchain | `web3dart`, `bip39`, `bip32` |
| Networking | `dio`, `web_socket_channel` |
| Charts | `fl_chart` |
| QR | `qr_flutter`, `mobile_scanner` |

## Getting Started

### Prerequisites

- Flutter ≥ 3.27.0 (Dart SDK `^3.7.0`)
- Android: minSdk 23, compileSdk 35
- iOS: deployment target 12.0

### Run

```bash
flutter pub get
flutter run
```

### Build

```bash
# Android
flutter build apk --release

# iOS
flutter build ipa --release
```

## Security Notes

- Private keys and seed phrases are **never** stored in plain text or logged.
- All sensitive material lives exclusively in `flutter_secure_storage` (Android Keystore / iOS Keychain).
- The debug build seeds 36 fake transactions for UI testing; this code is compiled out in release builds (`kDebugMode` guard).

## License

This project is licensed under the MIT License — see [LICENSE](LICENSE) for details.
