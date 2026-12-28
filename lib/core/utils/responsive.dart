import 'package:material_ui/material_ui.dart';
import 'package:notes_app/core/config/app_constants.dart';

@immutable
class Responsive {
  final Size size;

  const Responsive._(this.size);

  factory Responsive.of(BuildContext context) {
    return Responsive._(MediaQuery.sizeOf(context));
  }

  double get width => size.width;
  double get height => size.height;
  double get shortestSide => size.shortestSide;

  bool get isMobile => shortestSide < AppConstants.tabletBreakpoint;
  bool get isTablet => shortestSide >= AppConstants.tabletBreakpoint;
  bool get isWideSplit => width >= 760;

  double get gutter => isMobile ? 16.0 : 24.0;

  int get gridColumns {
    if (width >= 1100) return 3;
    if (width >= 600) return 2;
    return 2;
  }
}

class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, Responsive responsive) builder;

  const ResponsiveBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    return builder(context, Responsive.of(context));
  }
}
