import 'package:flutter/painting.dart';

class WmType {
  WmType._();

  static const String _family = 'Poppins';
  static const String _package = 'wm_ui';
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static const TextStyle display = TextStyle(
    fontFamily: _family,
    package: _package,
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w600,
    fontFeatures: _tabular,
  );

  static const TextStyle title = TextStyle(
    fontFamily: _family,
    package: _package,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle heading = TextStyle(
    fontFamily: _family,
    package: _package,
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle body = TextStyle(
    fontFamily: _family,
    package: _package,
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: _family,
    package: _package,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle button = TextStyle(
    fontFamily: _family,
    package: _package,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle amount = TextStyle(
    fontFamily: _family,
    package: _package,
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w600,
    fontFeatures: _tabular,
  );
}
