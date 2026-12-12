# Decisions

## 2026-12-12
- **Project name and org:** `wiremit_app` with org `com.nicklauschirume`. Used my own namespace rather than `com.wiremit` because this isn't Wiremit's official app.
- **Dead end, first push:** I created the GitHub repo with a README, so the first push was rejected. The remote only had GitHub's auto-generated files, so I force-pushed once to replace them.
- **Separate UI package from the start:** created `packages/wm_ui` before writing any screens, so tokens and components live apart from the app and screens can only use what the package exposes.
- **Fonts bundled, not fetched:** Poppins Regular, Medium and SemiBold bundled as TTFs inside `wm_ui` (with the OFL licence). Not using the `google_fonts` package because the brief bans fetching fonts at runtime.
- **Motion helper:** `WmMotion.of(context)` returns zero duration when the system "reduce motion" setting is on, so every animation respects it from one place instead of checking in each widget.
- **Type styles carry no colour:** the theme applies colour, so the same style works in light and dark without duplicates.
- **Tabular figures on Display only:** amounts and balances need equal-width digits so they don't shift when values change; other text keeps proportional figures.
- **Palette: deep navy.** Wiremit handles people's money, so I wanted calm and bank-like over loud. Primary `#1F3B73` in light; a lighter blue `#8AB4FF` in dark so it still reads on dark surfaces.
- **Added an 11th colour token, `onPrimary`:** the brief's list had nowhere for text on a filled primary button.
- **Warning is dark amber in light mode (`#A15C07`):** standard yellow failed contrast on white.
- **Darker border than usual (`#7C8799`):** input borders need 3:1 against the background for WCAG; the typical light grey was around 1.5:1.
- **Dark mode uses navy-black, not pure black:** softer on the eyes and keeps the brand tone.
- **Contrast checked with the WCAG formula:** every text pair passes 4.5:1 and borders pass 3:1 in both themes (table in README).
- **Theme mapped onto Material's `TextTheme` and `ColorScheme`:** built-in widgets pick up my tokens without per-widget styling; semantic colours also exposed via a `ThemeExtension`.
- **Deleted the default counter test:** it tested the template's `MyApp` and would break CI.
- **Theme follows the system for now;** in-app override and persistence come next with Riverpod.
- **CI added early:** GitHub Actions runs format check, analyze and tests on every push, so every commit from here on is checked.
- **First tests cover theme persistence:** default to system, save and reload, and fall back on an unknown saved value, using the in-memory store, so no plugin or device is needed.
- **Dead end, first CI run:** analyze caught the leftover counter test, unused `dart:ui` imports and an unnecessary library name. Removed them all.