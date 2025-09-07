import 'package:flutter/material.dart';

class ResponsiveHelper {
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 768;
  }
  
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= 768 && width < 1024;
  }
  
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1024;
  }
  
  static int getGridCrossAxisCount(BuildContext context) {
    if (isMobile(context)) return 1;
    if (isTablet(context)) return 2;
    return 3;
  }
  
  static double getCardAspectRatio(BuildContext context) {
    if (isMobile(context)) return 1.8;
    if (isTablet(context)) return 1.5;
    return 1.2;
  }
  
  static EdgeInsets getScreenPadding(BuildContext context) {
    if (isMobile(context)) {
      return const EdgeInsets.all(16.0);
    } else if (isTablet(context)) {
      return const EdgeInsets.all(24.0);
    } else {
      return const EdgeInsets.all(32.0);
    }
  }
  
  static double getIconSize(BuildContext context, {double? mobile, double? tablet, double? desktop}) {
    if (isMobile(context)) return mobile ?? 24.0;
    if (isTablet(context)) return tablet ?? 28.0;
    return desktop ?? 32.0;
  }
  
  static double getFontSize(BuildContext context, {double? mobile, double? tablet, double? desktop}) {
    if (isMobile(context)) return mobile ?? 14.0;
    if (isTablet(context)) return tablet ?? 16.0;
    return desktop ?? 18.0;
  }
  
  static Widget buildResponsiveGrid({
    required BuildContext context,
    required List<Widget> children,
    double? childAspectRatio,
    double? crossAxisSpacing,
    double? mainAxisSpacing,
  }) {
    final crossAxisCount = getGridCrossAxisCount(context);
    final aspectRatio = childAspectRatio ?? getCardAspectRatio(context);
    
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: crossAxisSpacing ?? 16.0,
        mainAxisSpacing: mainAxisSpacing ?? 16.0,
        childAspectRatio: aspectRatio,
      ),
      itemCount: children.length,
      itemBuilder: (context, index) => children[index],
    );
  }
  
  static Widget buildResponsiveList({
    required BuildContext context,
    required List<Widget> children,
    EdgeInsets? padding,
  }) {
    return ListView.builder(
      padding: padding ?? getScreenPadding(context),
      itemCount: children.length,
      itemBuilder: (context, index) => Padding(
        padding: EdgeInsets.only(
          bottom: isMobile(context) ? 8.0 : 12.0,
        ),
        child: children[index],
      ),
    );
  }
}
