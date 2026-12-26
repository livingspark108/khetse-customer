import 'package:flutter/widgets.dart';

/// Material Design Icons used by the app.
///
/// The material_design_icons_flutter package's Dart code no longer compiles
/// (it extends IconData, which is now a final class), so its icons are
/// declared here directly. The font itself is still bundled by that package.
class MdiIcons {
  MdiIcons._();

  static const String _fontFamily = 'Material Design Icons';
  static const String _fontPackage = 'material_design_icons_flutter';

  static const IconData arrowLeft = IconData(0xf004d, fontFamily: _fontFamily, fontPackage: _fontPackage);
  static const IconData barcode = IconData(0xf0071, fontFamily: _fontFamily, fontPackage: _fontPackage);
  static const IconData chatOutline = IconData(0xf0ede, fontFamily: _fontFamily, fontPackage: _fontPackage);
  static const IconData checkDecagram = IconData(0xf0791, fontFamily: _fontFamily, fontPackage: _fontPackage);
  static const IconData clipboardTextOutline = IconData(0xf0a38, fontFamily: _fontFamily, fontPackage: _fontPackage);
  static const IconData creditCard = IconData(0xf0fef, fontFamily: _fontFamily, fontPackage: _fontPackage);
  static const IconData currencyInr = IconData(0xf01af, fontFamily: _fontFamily, fontPackage: _fontPackage);
  static const IconData heart = IconData(0xf02d1, fontFamily: _fontFamily, fontPackage: _fontPackage);
  static const IconData heartOutline = IconData(0xf02d5, fontFamily: _fontFamily, fontPackage: _fontPackage);
  static const IconData minus = IconData(0xf0374, fontFamily: _fontFamily, fontPackage: _fontPackage);
  static const IconData plus = IconData(0xf0415, fontFamily: _fontFamily, fontPackage: _fontPackage);
  static const IconData shoppingOutline = IconData(0xf11d5, fontFamily: _fontFamily, fontPackage: _fontPackage);
  static const IconData wallet = IconData(0xf0584, fontFamily: _fontFamily, fontPackage: _fontPackage);
  static const IconData walletOutline = IconData(0xf0bdd, fontFamily: _fontFamily, fontPackage: _fontPackage);
  static const IconData walletPlus = IconData(0xf0f8e, fontFamily: _fontFamily, fontPackage: _fontPackage);
}
