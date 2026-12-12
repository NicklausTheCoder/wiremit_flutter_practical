import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';


@immutable
class WmColors extends ThemeExtension<WmColors> {
  const WmColors({
    required this.primary,
    required this.primaryPressed,
    required this.onPrimary,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.success,
    required this.warning,
    required this.error,
  });
final Color primary;
  final Color primaryPressed;
  final Color onPrimary;
  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color success;
  final Color warning;
  final Color error;

    static const light = WmColors(
    primary: Color(0xFF1F3B73),
    primaryPressed: Color(0xFF152A55),
    onPrimary: Color(0xFFFFFFFF),
    background: Color(0xFFF5F7FB),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF4B5567),
    border: Color(0xFF7C8799),
    success: Color(0xFF15803D),
    warning: Color(0xFFA15C07),
    error: Color(0xFFB42318),
  );
  static const dark = WmColors(
    primary: Color(0xFF8AB4FF),
    primaryPressed: Color(0xFF6E9BEE),
    onPrimary: Color(0xFF0B1220),
    background: Color(0xFF0B1220),
    surface: Color(0xFF151E30),
    textPrimary: Color(0xFFE6EAF2),
    textSecondary: Color(0xFFA3AEC2),
    border: Color(0xFF5F6B82),
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
    error: Color(0xFFF87171),
  );
    @override
  WmColors copyWith({
    Color? primary,
    Color? primaryPressed,
    Color? onPrimary,
    Color? background,
    Color? surface,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? success,
    Color? warning,
    Color? error,
  }) {
    return WmColors(
      primary: primary ?? this.primary,
      primaryPressed: primaryPressed ?? this.primaryPressed,
      onPrimary: onPrimary ?? this.onPrimary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
    );
  }
    @override
  WmColors lerp(ThemeExtension<WmColors>? other, double t) {
    if (other is! WmColors) return this;
    return WmColors(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryPressed: Color.lerp(primaryPressed, other.primaryPressed, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
    );
  }
}