import 'package:flutter/material.dart';

import 'tokens/colors.dart';
import 'tokens/radius.dart';
import 'tokens/spacing.dart';
import 'tokens/typography.dart';

class WmTheme {
  WmTheme._();

  static ThemeData get light => _build(WmColors.light, Brightness.light);
  static ThemeData get dark => _build(WmColors.dark, Brightness.dark);

  static ThemeData _build(WmColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.primary,
      onSecondary: c.onPrimary,
      error: c.error,
      onError: brightness == Brightness.light ? Colors.white : c.background,
      surface: c.surface,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      outline: c.border,
      outlineVariant: c.border.withValues(alpha: 0.4),
    );

    final base = const TextTheme(
      displayMedium: WmType.display,
      titleLarge: WmType.title,
      titleMedium: WmType.heading,
      bodyLarge: WmType.body,
      bodyMedium: WmType.body,
      bodySmall: WmType.caption,
      labelLarge: WmType.button,
      labelMedium: WmType.caption,
    ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(WmRadius.input),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: 'packages/wm_ui/Poppins',
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      textTheme: base.copyWith(
        bodySmall: base.bodySmall?.copyWith(color: c.textSecondary),
      ),
      extensions: [c],
      materialTapTargetSize: MaterialTapTargetSize.padded,
      iconTheme: IconThemeData(size: 24, color: c.textPrimary),
      dividerTheme: DividerThemeData(
        color: c.border.withValues(alpha: 0.35),
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: WmType.heading.copyWith(color: c.textPrimary),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.primary.withValues(alpha: 0.14),
        labelTextStyle: WidgetStatePropertyAll(
          WmType.caption.copyWith(color: c.textPrimary),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected)
                ? c.primary
                : c.textSecondary,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? c.onPrimary : c.border,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? c.success : c.surface,
        ),
        trackOutlineColor: WidgetStatePropertyAll(c.border),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? c.primary : null,
        ),
        checkColor: WidgetStatePropertyAll(c.onPrimary),
        side: BorderSide(color: c.border, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBackgroundColor: c.surface,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(WmRadius.card),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.textPrimary,
        contentTextStyle: WmType.body.copyWith(color: c.background),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(WmRadius.card),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: WmSpacing.lg,
          vertical: WmSpacing.md,
        ),
        border: border(c.border),
        enabledBorder: border(c.border),
        focusedBorder: border(c.primary, 2),
        errorBorder: border(c.error),
        focusedErrorBorder: border(c.error, 2),
        hintStyle: WmType.body.copyWith(color: c.textSecondary),
        errorStyle: WmType.caption.copyWith(color: c.error),
      ),
    );
  }
}

extension WmThemeContext on BuildContext {
  WmColors get wm => Theme.of(this).extension<WmColors>()!;
}
