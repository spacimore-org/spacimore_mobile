# SpaciMore Mobile

Flutter application for the SpaciMore marketplace.

## Project structure

- `lib/main.dart` initializes the app and platform UI.
- `lib/app/` contains the root app widget and theme setup.
- `lib/core/` contains app-wide configuration and design tokens.
- `lib/features/` contains feature-specific screens and models, organized by presentation layer.
- `lib/shared/widgets/` contains UI components reused across features.
- `assets/images/` contains the app's image and illustration assets.

Keep new screens in their feature folder, reusable presentation components in
`shared/widgets/`, and app-wide configuration in `core/`. Add state-management
providers under the relevant feature when that feature needs shared state.
