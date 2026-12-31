# Dark Brown Flutter app

Painter rewards app matching the Dark Brown UI prototype, wired to the Naturelite mobile APIs.

## Change the API base URL

Open `lib/config/api_config.dart` and edit the `defaultValue` on this line:

```dart
static const String baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://darkbrown.astack.co/backend/public',
);
```

Examples:

- Production: `https://darkbrown.astack.co/backend/public`
- Local XAMPP: `http://localhost/darkbrown/backend/public`
- Android emulator: `http://10.0.2.2/darkbrown/backend/public`

The site root `https://darkbrown.astack.co/backend/` is not the API root. Mobile routes answer under `/backend/public`.

Do not add a trailing slash. After saving, restart the app.

You can also pass it at run time without editing the file:

```bash
flutter run --dart-define=API_BASE_URL=http://localhost/darkbrown/backend/public
```

## Run

```bash
cd flutter
flutter pub get
flutter run -d chrome
```

The live API does not allow browser CORS. For Chrome, start the local proxy first, then point the app at it:

```bash
php -S 127.0.0.1:8090 tool/cors_proxy.php
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8090
```

If the backend host changes, edit `$target` in `tool/cors_proxy.php` as well, or set `API_TARGET`. Android and iOS call `baseUrl` directly.

## APIs used

Documented collection (`Naturelite-Mobile-APIs.postman_collection.json`):

- `POST /kyc`
- `POST /getDetails`
- `POST /getDistricts`
- `POST /getTaluks`
- `POST /inviteOffer`
- `POST /transactions`
- `POST /getProductById`

Also wired so the screens can work end to end:

- `signup`, `genOtp`, `verifyOtp`, `logout`, `deleteAccount`
- `getCategories`, `getProducts`
- `getOffers`, `offerDetails`, `selectTask`, `myTasks`
- `scanqrcode`, `cashWithdrawal`, `getReferralRewards`

Auth token from OTP login is sent as `Authorization: Bearer <token>`.
# darkbrown
