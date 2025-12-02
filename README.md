# Expense Tracker (Flutter)

This Flutter app mirrors the React Native expense tracker in this repo: login/signup with token storage, session refresh, expense fetching, a home dashboard, profile view, and an SMS ingestion hook that forwards incoming messages to the backend.

## Setup

1) From this folder run `flutter pub get` (already run once).  
2) Launch with your API base set:  
`flutter run --dart-define=SERVER_BASE_URL=https://your-api-host.com`  
If omitted, it defaults to `http://localhost:8080`.

## App Flow & API Expectations

- **Auth**  
  - `POST /auth/v1/login` `{ username, password }` → `{ accessToken, token }`  
  - `POST /auth/v1/signup` `{ first_name, last_name, email, phone_number, password, username }`  
  - `GET /auth/v1/ping` (Bearer accessToken) → UUID text  
  - `POST /auth/v1/refreshToken` `{ token: refreshToken }` → `{ accessToken, token }`
- **Expenses**  
  - `GET /expense/v1/getExpense` (Bearer accessToken) → list with `amount`, `merchant`, `currency`, `created_at`.
- **SMS ingestion**  
  - `POST /v1/ds/message` (Bearer accessToken) `{ message }`

## Feature Parity with the RN app

- Login/Signup screens reuse the same endpoints and store tokens via `shared_preferences`.
- Session bootstrap: ping current access token, then attempt refresh before showing Login.
- Home: top nav with profile avatar, circular spend gauge, static insight list, expenses fetched from the API with refresh control.
- Profile: mock user details and settings list styled similarly to the RN mock.
- SMS bridge: `SmsBridge` listens on the MethodChannel `expense_tracker_flutter_app/sms_bridge` for `onSmsReceived` calls and forwards the `messageBody/message/body` field to the API. Wire your native SMS listener to that channel plus `requestSmsPermission` to match the RN DeviceEventEmitter flow.

## Notable Files

- `lib/constants.dart` – base URL + UUID regex.  
- `lib/services/*` – auth, expense fetch, token storage, message forwarding, SMS channel bridge.  
- `lib/screens/*` – Login, Signup, Home, Profile UI.  
- `lib/widgets/*` – shared cards, text fields, insights, expense tile.

## Android specifics

- `android/app/src/main/AndroidManifest.xml` requests `RECEIVE_SMS`, registers `SmsReceiver`, and enables cleartext (`android:usesCleartextTraffic="true"`) so HTTP endpoints work in dev.  
- `SmsReceiver.kt` captures incoming SMS broadcasts and forwards `onSmsReceived` over the MethodChannel to Dart. The Dart side already listens on that channel and forwards messages to `/v1/ds/message`.
