# Wiremit Flutter practical

Three parts of the Wiremit app: a dashboard, adding the Wiremit card to Google Wallet or Apple Wallet, and identity verification with a document photo and a liveness check. Everything is mocked inside the app; there is no backend.

- Decision log: [DECISIONS.md](DECISIONS.md)
- AI disclosure: [AI_USAGE.md](AI_USAGE.md)

## Run it

Requirements: Flutter stable (Dart 3.8 or later), Android SDK. Android is the main target; iOS builds but was not tested (see Assumptions).

```bash
git clone https://github.com/NicklausTheCoder/wiremit_flutter_practical.git
cd wiremit_flutter_practical
flutter pub get
flutter run
```

### Tests

```bash
flutter test                                   # app: unit + widget tests
cd packages/wm_ui && flutter test              # components, including goldens
cd packages/wm_ui && flutter test --update-goldens   # regenerate golden images
```

CI (`.github/workflows/ci.yml`) runs format check, `flutter analyze` and all tests on every push. Golden tests are excluded in CI because font rendering differs between Windows and Linux; they run locally.

### Tested on

> TODO (Nicklaus): list the emulator/phone, Android version and screen size you ran it on.

### Debug switches

Tap the settings icon on the dashboard → **Developer**:

| Switch | What it does |
|---|---|
| Fail dashboard loading | The mock repository throws. Pull to refresh or tap Reload dashboard to see the error state and retry. |
| Card not eligible for wallet | Adding to a wallet goes straight to the "can't be added" screen. |
| Liveness check result: Pass / Fail / Time out | Pass: each pose passes after it is held. Fail: the first check detects the wrong pose. Time out: no pose is ever detected, so the 8 s timeout fires. |

Wallet codes: any 6 digits work except `000000`, which is rejected. Three wrong codes end the flow.

## What's built

| Brief | Where |
|---|---|
| 1 Dashboard | `lib/features/dashboard/` |
| 2 Card details | `lib/features/card/` |
| 3 Add to wallet: confirm | `lib/features/wallet/add_to_wallet_screen.dart` |
| Card added (undrawn) | `lib/features/wallet/wallet_result_screens.dart` |
| 4 Verify identity: document | `lib/features/identity/document_screen.dart` |
| 5 Liveness check | `lib/features/identity/liveness_screen.dart` |
| Liveness failed (undrawn) | `lib/features/identity/liveness_failed_screen.dart` |
| 6 Review and submit | `lib/features/identity/review_screen.dart` |
| Full activity list (1,000 items) | Bottom of the dashboard |

Extra states: dashboard skeleton, error with retry, empty activity; wallet sending/verifying/adding progress, wrong code with attempts left, too many attempts, not eligible; camera permission explainer, denied, permanently denied (opens settings), no camera; identity submitted.

## Architecture

```
packages/wm_ui/        design tokens, theme and components (no app logic)
lib/
  domain/              models, repository interfaces, liveness state machine (pure Dart)
  data/                DTOs, mock repositories, encrypted image store
  core/                formatters, validators, storage, platform channels, preferences
  features/            screens + Riverpod controllers, one folder per feature
```

Patterns, and why:

- **Repository.** Screens and controllers only see interfaces in `domain/repositories.dart`. The mocks in `data/mock/` can be swapped for an API client without touching UI. Tests swap in fakes the same way.
- **DTO → domain mapping.** `DashboardDto` mirrors the JSON; `toDomain()` builds the app's models. Unknown enum values throw `FormatException` at that boundary.
- **Adapter.** `SecureKeyValueStore` adapts `flutter_secure_storage` to a small `KeyValueStore` interface; `LocalDeviceAuthenticator` adapts `local_auth`. Both have in-memory/fake versions for tests.
- **Strategy.** The liveness session takes a `PoseDetector`. `SimulatedPoseDetector` is the mock; a real ML detector would implement the same interface.
- **State machine.** `LivenessSession` is pure Dart, advanced by elapsed time, so pass/timeout/fail are unit tested without widgets or timers.
- **State management: Riverpod** (`Notifier`, `AsyncNotifier`, family/autoDispose for the wallet flow). `AsyncValue` maps directly onto loading/error/data, and provider overrides make dependency injection in tests trivial.
- **Mock backend.** `MockBackend` holds what a server would remember (wallet status, identity status), so pull-to-refresh after a flow still shows the updated state.

Screens hold no business logic: OTP attempts, resend timer, reveal timeout, identity submission and image cleanup all live in controllers.

## Design language and palette

All tokens live in `packages/wm_ui/lib/src/tokens/` and are applied through `WmTheme` plus a `WmColors` theme extension. Changing a token changes the whole app.

Palette: deep navy. Wiremit moves people's money home, so the brief asked for trust; navy reads as calm and bank-like without being cold. Dark mode uses navy-black surfaces (not pure black) and a lighter blue primary so it still reads.

Contrast was checked with the WCAG 2.1 relative-luminance formula for every text/background pair actually used:

| Pair | Light | Dark |
|---|---|---|
| Text primary on background / surface | 16.65 / 17.85 | 15.53 / 13.82 |
| Text secondary on background / surface | 7.01 / 7.51 | 8.37 / 7.45 |
| Primary on background / surface | 10.14 / 10.87 | 8.96 / 7.98 |
| On-primary on primary / pressed | 10.87 / 14.05 | 8.96 / 6.76 |
| Success / warning / error on surface | 5.63 / 5.19 / 6.57 | 9.56 / 9.98 / 6.02 |
| Status chip text on its tinted chip (success / warning / error / neutral) | 4.88 / 4.55 / 5.58 / 6.47 | 7.82 / 8.17 / 5.28 / 6.25 |
| Border on background / surface (UI, needs 3:1) | 3.39 / 3.63 | 3.49 / 3.10 |
| White text on the card tile | 10.87+ | same (card is the same in both themes) |

The light success colour started as `#15803D`, which failed 4.5:1 on its own tinted chip (4.38). It was darkened to `#13773A`.

Other token decisions: an 11th colour, `onPrimary`, for text on filled buttons; Poppins bundled (not fetched); tabular figures on every amount; 200 ms ease-out motion that drops to zero when the system "reduce motion" setting is on (including page transitions, via `wmRoute`).

## Privacy and security

- **Captured images are encrypted before they touch storage.** `EncryptedImageStore` uses AES-256-GCM (`cryptography` package). The key is generated once and kept in Android Keystore-backed secure storage (`flutter_secure_storage`). Files are written as nonce + ciphertext + MAC under the app support directory.
- The camera plugin writes its own temporary JPEG. The app reads it into memory and deletes that file immediately, before encrypting.
- Images are deleted on submit (in a `finally`, so also on failure), when the customer stops verifying, and when a photo is retaken.
- Previews are shown from memory only.
- **Card details**: masked by default. "Show details" requires biometrics or the device passcode (`local_auth`, `biometricOnly: false`) and hides again after 30 seconds. While details are shown, Android `FLAG_SECURE` is set (blank in the app switcher, no screenshots) and a cover is drawn when the app leaves the foreground; leaving the app also hides the details. On a device with no screen lock, debug builds still reveal the details with a warning so the flow can be demoed on an emulator; release builds refuse.
- Card data is never logged.

## Performance

The 1,000 activity items are generated once with a seeded `Random` and cached in the repository. The list uses `ListView.builder` (lazy, with repaint boundaries per item). Rows have no images, shadows or per-row animations.

> TODO (Nicklaus): startup time you measured (`flutter run --profile`, time to first frame), and one thing you observed and improved in DevTools, with a screenshot in `docs/`.

## Packages

| Package | What it does | Why this one | Cost to remove |
|---|---|---|---|
| flutter_riverpod | State management, dependency injection | Allowed by the brief; `AsyncValue` covers loading/error/data; overrides make tests simple | High: every controller and screen uses it |
| flutter_secure_storage | Keystore/Keychain storage for preferences and the image key | Needed for the AES key anyway, so it also stores preferences instead of adding `shared_preferences` | Low: behind `KeyValueStore` |
| local_auth | Biometrics / device passcode before showing card details | Platform-standard, allowed | Low: behind `DeviceAuthenticator` |
| camera | Document and front-camera preview and capture | Official plugin | Medium: isolated in `CameraPane` |
| permission_handler | Just-in-time camera permission, permanently-denied handling, open settings | The camera plugin doesn't expose "permanently denied" | Low: only `CameraPane` |
| file_picker | Upload a JPG, PNG or PDF | Supports PDFs, which `image_picker` does not | Low: one call in `DocumentScreen` |
| path_provider | App support directory for encrypted files | Standard | Low |
| cryptography | AES-256-GCM | Pure Dart, no native setup, authenticated encryption | Low: one class |

No UI kits, codegen, `intl` or `google_fonts`.

## UX rationale

> TODO (Nicklaus): this section has to be in your own words; the brief marks down generic answers. Notes on what the code actually does, to write from:
>
> - **Fitts's law**: primary actions sit at the bottom of the screen in the thumb zone, full width and 52 high; every target is at least 48×48.
> - **Hick's law / progressive disclosure**: dashboard shows 5 recent items, not 1,000; card number stays masked until asked for; terms are one line with "Read the terms" opening a sheet.
> - **Jakob's law**: the wallet buttons use Google/Apple wording and black buttons; the code input autofills from SMS (`AutofillHints.oneTimeCode`); bottom navigation follows Material.
> - **Trust in the wallet flow**: card summary at the top so the customer knows which card; masked phone number; resend timer instead of an always-on resend; attempts left shown in the error; "Nothing was charged" on failure.
> - **Trust in identity**: permission explained before the system prompt; "encrypted on this phone and deleted once submitted" stated on the permission panel and the review screen; Liveness failed blames conditions (light, glasses) rather than the person, and gives specific tips.
> - **Deviation from the wireframes**: e.g. dashboard banner turns into a status chip once identity is in review; the "Liveness failed" tips card; a "Read the terms" button instead of an inline link (bigger target).
> - **Form vs function**: e.g. the light-mode border is darker than most apps use because inputs need 3:1; success green was darkened for chip contrast.
> - **Apps you admire**: your own picks and why.
> - **Wallet button guidelines used**: Google Wallet brand guidelines (developers.google.com/wallet/generic/resources/brand-guidelines) and Apple's "Add to Apple Wallet" guidelines (developer.apple.com/wallet/add-to-apple-wallet-guidelines). The buttons here are drawn with tokens; for production they should be replaced with the official badge artwork.

## Assumptions

- Android first. The Apple Wallet button and wording appear automatically on iOS (`Theme.of(context).platform`), but iOS was not run.
- "Show details" reveals a fake card number (`4000 0012 3456 4417`) and CVV from the mock card repository.
- Identity status goes to "In review" after submission; nothing moves it to "Verified" in the mock.
- Freeze, contactless and online-payment switches are local UI state only.
- Debug switches are not persisted; every launch starts in the happy path.
- The wallet buttons are drawn from tokens, not the official artwork (see above).

## Not finished / next steps

- Component gallery screen and bottom navigation (cut for time).
- Official Google/Apple wallet badge assets.
- Localisation (formatters are hand-written for USD and English).
- Integration test driving flows A and B end to end.
- iOS testing, including Face ID and the iOS app-switcher snapshot.
- Real face detection behind the `PoseDetector` interface.
