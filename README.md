# SpaciMore Mobile

Flutter application for the SpaciMore marketplace.

## App icon

The Android and iOS launcher icons are generated from
`assets/images/app_icon.png`. After updating that image, regenerate the icons:

```shell
dart run flutter_launcher_icons
```

The icon generator may incorrectly change
`ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS` to `AppIcon` in
`ios/Runner.xcodeproj/project.pbxproj`. If it does, change those values back to
`YES`.

Rebuild and reinstall the app to see launcher icon or app name changes.

## Supabase

The app uses `supabase_flutter`. To initialize it, provide the Supabase project
URL and a client-side publishable key when launching the app:

```shell
flutter run --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=<publishable-key>
```

These values are compiled into the client and are not secrets. Never use a
service-role key in the app. Database access must be protected by Supabase Row
Level Security policies. If neither value is provided, the app continues to run
without initializing Supabase; providing only one is a startup error.

Use the same Supabase project as SpaciMore web. Marketplace customer signup
creates a Supabase Auth user with the shared `account_type: customer` and
`account_role: buyer` metadata, verifies the email with Supabase OTP, and saves
the profile fields in Auth user metadata. Customer and vendor sign-ins use the
same email/password credentials as the web app. Vendor registration and vendor
dashboard data still need the existing web onboarding/API workflow; the mobile
vendor registration screens remain a prototype.

## Project structure

- `lib/main.dart` initializes the app and platform UI.
- `lib/app/` contains the root app widget and theme setup.
- `lib/core/` contains app-wide configuration, backend setup, and design tokens.
- `lib/features/` contains feature-specific screens and models, organized by presentation layer.
- `lib/shared/widgets/` contains UI components reused across features.
- `assets/images/` contains the app's image and illustration assets.

Keep new screens in their feature folder, reusable presentation components in
`shared/widgets/`, and app-wide configuration in `core/`. Add state-management
providers under the relevant feature when that feature needs shared state.
