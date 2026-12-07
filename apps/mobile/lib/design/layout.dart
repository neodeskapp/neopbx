import 'package:material_ui/material_ui.dart';

/// The layout the screen size asks for.
@immutable
class NeoLayout {
  const NeoLayout({required this.isTablet, required this.landscape, required this.size});

  /// From the window's size: a tablet when its shorter side is at least 600.
  factory NeoLayout.of(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return NeoLayout(
      isTablet: size.shortestSide >= tabletShortestSide,
      landscape: size.width > size.height,
      size: size,
    );
  }

  /// The shorter side at which the app turns into two columns.
  static const tabletShortestSide = 600.0;

  /// The width of the dial pad column on a tablet.
  static const dialColumnWidth = 380.0;

  /// Two columns: the dial pad on the start side, the tab on the end side,
  /// in both orientations. Sheets become popovers.
  final bool isTablet;
  final bool landscape;
  final Size size;
}
