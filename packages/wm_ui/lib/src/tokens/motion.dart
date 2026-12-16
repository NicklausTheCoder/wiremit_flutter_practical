import 'package:flutter/widgets.dart';

class WmMotion {
  WmMotion._();

  static const Duration standard = Duration(milliseconds: 200);
  static const Curve curve = Curves.easeOut;

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration of(BuildContext context) =>
      reduced(context) ? Duration.zero : standard;
}
