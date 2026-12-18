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

The app uses `supabase_flutter`. From PowerShell in this repository, the local
runner reads only `NEXT_PUBLIC_SUPABASE_URL` and
`NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` from the neighboring
`spacimore_web\.env.local` file, generates an ignored local Dart-defines file,
and launches Flutter:

```shell
.\tool\run.ps1
```

You can also select **SpaciMore Mobile (Supabase configured)** in VS Code's
Run and Debug panel. A plain `flutter run` command does not inherit Dart defines
from an earlier build; use the local runner or the VS Code launch configuration.
These client-side values are compiled into the app and are not secrets. Never
use a service-role key in the app. Database access must be protected by
Supabase Row Level Security policies. If neither value is provided, the app
continues to run without initializing Supabase; providing only one is a startup
error.

Use the same Supabase project as SpaciMore web. Marketplace customer signup
creates a Supabase Auth user with the shared `account_type: customer` and
`account_role: buyer` metadata, verifies the email with Supabase OTP, and saves
the profile fields in Auth user metadata. Customer and vendor sign-ins use the
same email/password credentials as the web app. Marketplace products, customer
orders and notifications, and approved vendor products and orders use the same
Supabase project as the web app. Mobile checkout calls the web
`/api/mobile/checkout` route, which validates the signed-in buyer and creates
the order and Paystack transaction server-side. Deploy that route with the
web app's existing Supabase and Paystack server configuration.
After paying, return to the app and check payment status from checkout or My
orders. Payment confirmation is verified server-side and does not rely on a
web-browser login. Configure Paystack's webhook as a second confirmation path.

Vendor application/onboarding and verification document uploads use the
existing web workflow, opened in the browser from the mobile app; after signup,
return to the app and sign in. The unconfigured preview uses prototype screens.
Approved vendors can create and edit products, manage up to three JPG/PNG/WebP
images (1.3 MB each), update stock, and submit listings for review. Editing a
live listing hides it until the updated version is approved, matching the web
workflow. Vendor product data, order details, profiles, and notifications use
the shared Supabase project.

The vendor dashboard includes seller metrics, grouped order details, unread
notification counts, seven-day sales analytics, and the editable store and
business contact fields permitted by the web profile workflow. Approval details
and submitted documents remain read-only. Support opens an email to
support@spacimore.com. Merchant Studio and subscriptions open the web app in an
external browser and may require a separate browser sign-in. Password reset
links return to the shared web account recovery flow.
Customers can edit their first and last names in the app; the web account reads
the same profile metadata. Email and phone changes are not yet supported here.

## Android release builds

The Android application ID is `org.spacimore.mobile`. Release builds can be
created with:

```shell
flutter build apk --release --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=<publishable-key> --dart-define=SPACIMORE_API_URL=https://<your-web-domain>
flutter build appbundle --release --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=<publishable-key> --dart-define=SPACIMORE_API_URL=https://<your-web-domain>
```

Without a local `android/key.properties`, Gradle uses the debug signing key so
developers can build and install release variants locally. Before distributing
on Google Play, create a private upload keystore and local
`android/key.properties` with `storeFile`, `storePassword`, `keyAlias`, and
`keyPassword`; do not commit either file.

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
