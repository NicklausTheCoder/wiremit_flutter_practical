# Decisions

## 2026-12-12
- **Project name and org:** `wiremit_app` with org `com.nicklauschirume`. Used my own namespace rather than `com.wiremit` because this isn't Wiremit's official app.
- **Dead end, first push:** I created the GitHub repo with a README, so the first push was rejected. The remote only had GitHub's auto-generated files, so I force-pushed once to replace them.
- **Separate UI package from the start:** created `packages/wm_ui` before writing any screens, so tokens and components live apart from the app and screens can only use what the package exposes.
- **Fonts bundled, not fetched:** Poppins Regular, Medium and SemiBold bundled as TTFs inside `wm_ui` (with the OFL licence). Not using the `google_fonts` package because the brief bans fetching fonts at runtime.
- **Dead end, font test:** put a `TextStyle` directly in a `Column`'s children. It isn't a widget, so it didn't compile. Moved it to the `style:` of a `Text`.
- **State management: Riverpod.** Less boilerplate than Bloc, and `AsyncValue` covers loading, error and data for the dashboard.
- **Navigation: plain `Navigator`.** The flows are short and linear, and go_router isn't on the allowed package list.
- **Palette: deep navy.** Calm and bank-like for a money app. Added an 11th token, `onPrimary`, because the brief's list has nowhere for text on a filled button. Warning is dark amber in light mode because yellow fails contrast on white. Darker border than usual so inputs pass 3:1.

## 2026-12-15
- **Time ran short; used Claude to generate most of the remaining style colors, fonts, accents** Disclosed in AI_USAGE.md.
- **Renamed `decisions.md` to `DECISIONS.md`** to match the brief.
- **Preferences in secure storage, not `shared_preferences`:** the AES key needs secure storage anyway, so this saves a package. Theme and hide-balance are read before `runApp` so there's no flash of the wrong theme.
- **Mock backend object** shared by the mock repositories, so wallet and identity status survive pull-to-refresh.
- **Liveness is a pure-Dart state machine with a pluggable `PoseDetector`** so pass, timeout and fail are unit tested without widgets.
- **Debug switches in the Profile tab:** dashboard failure, card not eligible, and liveness Pass / Fail / Time out (timeout needed its own mode because the simulated detector otherwise always passes).
- **FLAG_SECURE only while card details are revealed**, through a small method channel, instead of for the whole app, so screenshots and screen recording still work for the demo elsewhere.
- **Debug builds reveal card details on devices with no screen lock** (emulators) with a warning; release builds refuse.
- **`file_picker` over `image_picker`** because uploads must accept PDF.
- **Camera temp file deleted right after reading**, because the camera plugin writes an unencrypted JPEG.
- **Success green darkened from `#15803D` to `#13773A`:** it measured 4.38:1 on its own tinted chip, under AA.
- **Golden tests excluded from CI:** font rendering differs between Windows and Linux runners.
- **`MainActivity` switched to `FlutterFragmentActivity`:** required by `local_auth`.
