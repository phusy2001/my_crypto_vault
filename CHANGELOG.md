# Changelog

All notable changes to MyCryptoVault will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-04-01

### Added

- **Wallet management** — Create a new wallet with BIP-39 mnemonic generation or import an existing wallet via seed phrase or private key.
- **Multi-token dashboard** — Live token prices via Binance REST API and WebSocket with real-time sparkline charts.
- **Favorites & sorting** — Star tokens, filter to favorites view, and sort by name, value, or 24 h price change.
- **Transaction history** — Paginated infinite-scroll list showing send, receive, pending, and failed transaction states.
- **Send transactions** — On-chain gas fee estimation before broadcasting signed transactions.
- **QR support** — Scan a recipient address with the device camera or display your own address as a QR code.
- **Biometric unlock** — Optional Face ID / fingerprint authentication (opt-in).
- **PIN protection** — 6-digit PIN required on every launch with configurable auto-lock on inactivity.
- **Dark / light theme** — Follows system appearance preference.
- **Secure storage** — Private keys and seed phrases stored exclusively in `flutter_secure_storage` (Android Keystore / iOS Keychain); never logged or exposed.
- Clean Architecture with strict layer separation (presentation → domain ← data) using BLoC for state management.