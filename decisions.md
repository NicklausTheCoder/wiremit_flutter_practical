# Decisions

## 2026-12-12
- **Project name and org:** `wiremit_app` with org `com.nicklauschirume`. Used my own namespace rather than `com.wiremit` because this isn't Wiremit's official app.
- **Dead end, first push:** I created the GitHub repo with a README, so the first push was rejected. The remote only had GitHub's auto-generated files, so I force-pushed once to replace them.
- **Separate UI package from the start:** created `packages/wm_ui` before writing any screens, so tokens and components live apart from the app and screens can only use what the package exposes.
- **Fonts bundled, not fetched:** Poppins Regular, Medium and SemiBold bundled as TTFs inside `wm_ui` (with the OFL licence). Not using the `google_fonts` package because the brief bans fetching fonts at runtime.