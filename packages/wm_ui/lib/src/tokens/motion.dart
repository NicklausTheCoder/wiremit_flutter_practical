import 'package:flutter/widgets.dart';

class WmMotion {
  WmMotion._();

  static const Duration standard = Duration(milliseconds: 200);
  static const Curve curve = Curves.easeOut;
  static Duration of(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : standard;
}
