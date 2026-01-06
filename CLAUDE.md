# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is an Eaticket Kitchen App built with Flutter - a ticket validation system for kitchen operations. The app helps manage meal reservations, stock tracking, and ticket validation in a restaurant/canteen environment.

## Key Commands

### Development
- `flutter run` - Run the app in development mode
- `flutter build apk` - Build Android APK
- `flutter build ios` - Build iOS app
- `flutter clean` - Clean build artifacts
- `flutter pub get` - Install dependencies
- `flutter pub upgrade` - Upgrade dependencies

### Testing & Quality
- `flutter test` - Run unit tests
- `flutter analyze` - Run static analysis (uses flutter_lints rules)
- `flutter doctor` - Check Flutter setup

## Architecture Overview

### State Management
- Uses **Riverpod** for state management
- Main providers located in `lib/provider/`:
  - `active_page_provider.dart` - Manages navigation between screens
  - `service_data_provider.dart` - Manages meal service data and stock information

### Navigation & Layout
- `lib/screen/layout_scaffold.dart` - Main app scaffold with tab navigation
- Two main screens:
  - `ticket_validation_screen.dart` - Primary screen for validating meal tickets
  - `settings_screen.dart` - Configuration and settings management

### Data Layer
- `lib/models/` contains data models:
  - `service_data.dart` - Meal service information (stock, reservations, predictions)
  - `meal.dart` - Meal data structure
  - `response_schema.dart` - API response schemas
- `lib/service/http_service.dart` - HTTP client for API communication using Dio
- Mock data available in `lib/data/` for development/testing

### Configuration
- `lib/app_config.dart` - App configuration with debug flags and server addresses
- Environment configuration through `flutter_config` package
- API endpoint configuration in `main.dart` with fallback logic

### Key Dependencies
- **flutter_riverpod** - State management
- **dio** & **http** - HTTP clients
- **google_fonts** - Typography
- **just_audio** - Sound effects (error.mp3, ok.mp3 in assets/SFX/)
- **data_table_2** - Enhanced data tables
- **file_picker** - File selection capabilities

### Assets
- App logo: `assets/XTC_Logo.png`
- Sound effects: `assets/SFX/error.mp3`, `assets/SFX/ok.mp3`

### Development Notes
- Uses Material Design with custom theming in `lib/theme/`
- Supports multiple platforms (Android, iOS, macOS, Linux, Windows, Web)
- Date formatting uses French locale (`fr_FR`)
- Debug mode controlled via `AppConfig.enableDebug`
- API endpoint switches between local development and production servers