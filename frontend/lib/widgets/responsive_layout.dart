import 'package:material_ui/material_ui.dart';

enum ScreenSizeClass { mobile, tablet, desktop }

abstract final class ResponsiveBreakpoints {
  static const double tablet = 600;
  static const double desktop = 1024;

  static ScreenSizeClass classify(double width) {
    if (width >= desktop) return ScreenSizeClass.desktop;
    if (width >= tablet) return ScreenSizeClass.tablet;
    return ScreenSizeClass.mobile;
  }

  static int gridColumns(double width) {
    if (width >= desktop) return 3;
    if (width >= tablet) return 2;
    return 1;
  }
}

class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sizeClass = ResponsiveBreakpoints.classify(constraints.maxWidth);
        return switch (sizeClass) {
          ScreenSizeClass.desktop => desktop ?? tablet ?? mobile,
          ScreenSizeClass.tablet => tablet ?? mobile,
          ScreenSizeClass.mobile => mobile,
        };
      },
    );
  }
}
