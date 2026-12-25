import 'package:flutter/material.dart';

abstract final class Responsive {
  static bool isCompact(BuildContext context) => MediaQuery.sizeOf(context).width < 600;
  static bool isTablet(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= 600 && w < 1024;
  }

  static int gridColumns(BuildContext context, {int compact = 2, int wide = 4}) {
    final w = MediaQuery.sizeOf(context).width;
    if (w < 600) return compact;
    if (w < 1024) return compact + 1;
    return wide;
  }

  static double horizontalPadding(BuildContext context) =>
      isCompact(context) ? 16 : (isTablet(context) ? 28 : 48);

  static double maxContentWidth(BuildContext context) =>
      isCompact(context) ? double.infinity : 960;
}

class ResponsiveCenter extends StatelessWidget {
  final Widget child;

  const ResponsiveCenter({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: Responsive.maxContentWidth(context)),
        child: child,
      ),
    );
  }
}

class FadeSlideRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  FadeSlideRoute({required this.page, RouteSettings? settings})
      : super(
          settings: settings,
          transitionDuration: const Duration(milliseconds: 280),
          reverseTransitionDuration: const Duration(milliseconds: 200),
          pageBuilder: (_, __, ___) => page,
          transitionsBuilder: (context, animation, secondary, child) {
            final fade = CurvedAnimation(parent: animation, curve: Curves.easeOut);
            final slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
                .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
            return FadeTransition(opacity: fade, child: SlideTransition(position: slide, child: child));
          },
        );
}
