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
    );

    final text = const TextTheme(
      displayMedium: WmType.display,
      titleLarge: WmType.title,
      titleMedium: WmType.heading,
      bodyLarge: WmType.body,
      bodyMedium: WmType.body,
      bodySmall: WmType.caption,
      labelLarge: WmType.button,
    ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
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
      textTheme: text.copyWith(
        bodySmall: text.bodySmall?.copyWith(color: c.textSecondary),
      ),
      extensions: [c],
      materialTapTargetSize: MaterialTapTargetSize.padded,
      iconTheme: IconThemeData(size: 24, color: c.textPrimary),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: WmType.heading.copyWith(color: c.textPrimary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: WmSpacing.lg,
          vertical: WmSpacing.md,
        ),
        border: inputBorder(c.border),
        enabledBorder: inputBorder(c.border),
        focusedBorder: inputBorder(c.primary, 2),
        errorBorder: inputBorder(c.error),
        focusedErrorBorder: inputBorder(c.error, 2),
        hintStyle: WmType.body.copyWith(color: c.textSecondary),
        errorStyle: WmType.caption.copyWith(color: c.error),
      ),
    );
  }
}
