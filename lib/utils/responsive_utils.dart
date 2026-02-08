import 'package:flutter/material.dart';

/// Responsive design utilities for consistent sizing across different screen sizes
class ResponsiveUtils {
  static const double _mobileBreakpoint = 600;
  static const double _tabletBreakpoint = 1200;

  /// Get screen size category
  static ScreenSize getScreenSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < _mobileBreakpoint) {
      return ScreenSize.mobile;
    } else if (width < _tabletBreakpoint) {
      return ScreenSize.tablet;
    } else {
      return ScreenSize.desktop;
    }
  }

  /// Check if device is mobile
  static bool isMobile(BuildContext context) {
    return getScreenSize(context) == ScreenSize.mobile;
  }

  /// Check if device is tablet
  static bool isTablet(BuildContext context) {
    return getScreenSize(context) == ScreenSize.tablet;
  }

  /// Check if device is desktop
  static bool isDesktop(BuildContext context) {
    return getScreenSize(context) == ScreenSize.desktop;
  }

  /// Get responsive padding based on screen size
  static EdgeInsets getResponsivePadding(BuildContext context, {
    double mobileHorizontal = 16.0,
    double mobileVertical = 8.0,
    double tabletHorizontal = 24.0,
    double tabletVertical = 12.0,
    double desktopHorizontal = 32.0,
    double desktopVertical = 16.0,
  }) {
    final size = getScreenSize(context);
    switch (size) {
      case ScreenSize.mobile:
        return EdgeInsets.symmetric(horizontal: mobileHorizontal, vertical: mobileVertical);
      case ScreenSize.tablet:
        return EdgeInsets.symmetric(horizontal: tabletHorizontal, vertical: tabletVertical);
      case ScreenSize.desktop:
        return EdgeInsets.symmetric(horizontal: desktopHorizontal, vertical: desktopVertical);
    }
  }

  /// Get responsive margin
  static EdgeInsets getResponsiveMargin(BuildContext context, {
    double mobileHorizontal = 8.0,
    double mobileVertical = 4.0,
    double tabletHorizontal = 16.0,
    double tabletVertical = 8.0,
    double desktopHorizontal = 24.0,
    double desktopVertical = 12.0,
  }) {
    final size = getScreenSize(context);
    switch (size) {
      case ScreenSize.mobile:
        return EdgeInsets.symmetric(horizontal: mobileHorizontal, vertical: mobileVertical);
      case ScreenSize.tablet:
        return EdgeInsets.symmetric(horizontal: tabletHorizontal, vertical: tabletVertical);
      case ScreenSize.desktop:
        return EdgeInsets.symmetric(horizontal: desktopHorizontal, vertical: desktopVertical);
    }
  }

  /// Get responsive font size
  static double getResponsiveFontSize(BuildContext context, {
    double mobile = 14.0,
    double tablet = 16.0,
    double desktop = 18.0,
  }) {
    final size = getScreenSize(context);
    switch (size) {
      case ScreenSize.mobile:
        return mobile;
      case ScreenSize.tablet:
        return tablet;
      case ScreenSize.desktop:
        return desktop;
    }
  }

  /// Get responsive icon size
  static double getResponsiveIconSize(BuildContext context, {
    double mobile = 20.0,
    double tablet = 24.0,
    double desktop = 28.0,
  }) {
    final size = getScreenSize(context);
    switch (size) {
      case ScreenSize.mobile:
        return mobile;
      case ScreenSize.tablet:
        return tablet;
      case ScreenSize.desktop:
        return desktop;
    }
  }

  /// Get responsive button padding
  static EdgeInsets getResponsiveButtonPadding(BuildContext context, {
    double mobileHorizontal = 16.0,
    double mobileVertical = 12.0,
    double tabletHorizontal = 24.0,
    double tabletVertical = 16.0,
    double desktopHorizontal = 32.0,
    double desktopVertical = 20.0,
  }) {
    final size = getScreenSize(context);
    switch (size) {
      case ScreenSize.mobile:
        return EdgeInsets.symmetric(horizontal: mobileHorizontal, vertical: mobileVertical);
      case ScreenSize.tablet:
        return EdgeInsets.symmetric(horizontal: tabletHorizontal, vertical: tabletVertical);
      case ScreenSize.desktop:
        return EdgeInsets.symmetric(horizontal: desktopHorizontal, vertical: desktopVertical);
    }
  }

  /// Get responsive card padding
  static EdgeInsets getResponsiveCardPadding(BuildContext context) {
    return getResponsivePadding(context,
      mobileHorizontal: 12.0,
      mobileVertical: 8.0,
      tabletHorizontal: 16.0,
      tabletVertical: 12.0,
      desktopHorizontal: 20.0,
      desktopVertical: 16.0,
    );
  }

  /// Get responsive dialog width
  static double getResponsiveDialogWidth(BuildContext context) {
    final size = getScreenSize(context);
    final screenWidth = MediaQuery.of(context).size.width;

    switch (size) {
      case ScreenSize.mobile:
        return screenWidth * 0.9;
      case ScreenSize.tablet:
        return screenWidth * 0.7;
      case ScreenSize.desktop:
        return screenWidth * 0.5;
    }
  }

  /// Get responsive max width for content containers
  static double getResponsiveMaxWidth(BuildContext context, {
    double mobile = double.infinity,
    double tablet = 800.0,
    double desktop = 1200.0,
  }) {
    final size = getScreenSize(context);
    switch (size) {
      case ScreenSize.mobile:
        return mobile;
      case ScreenSize.tablet:
        return tablet;
      case ScreenSize.desktop:
        return desktop;
    }
  }

  /// Get responsive grid cross axis count
  static int getResponsiveGridCrossAxisCount(BuildContext context, {
    int mobile = 2,
    int tablet = 3,
    int desktop = 4,
  }) {
    final size = getScreenSize(context);
    switch (size) {
      case ScreenSize.mobile:
        return mobile;
      case ScreenSize.tablet:
        return tablet;
      case ScreenSize.desktop:
        return desktop;
    }
  }

  /// Get responsive spacing between items
  static double getResponsiveSpacing(BuildContext context, {
    double mobile = 8.0,
    double tablet = 12.0,
    double desktop = 16.0,
  }) {
    final size = getScreenSize(context);
    switch (size) {
      case ScreenSize.mobile:
        return mobile;
      case ScreenSize.tablet:
        return tablet;
      case ScreenSize.desktop:
        return desktop;
    }
  }

  /// Get responsive border radius
  static double getResponsiveBorderRadius(BuildContext context, {
    double mobile = 8.0,
    double tablet = 12.0,
    double desktop = 16.0,
  }) {
    final size = getScreenSize(context);
    switch (size) {
      case ScreenSize.mobile:
        return mobile;
      case ScreenSize.tablet:
        return tablet;
      case ScreenSize.desktop:
        return desktop;
    }
  }

  /// Get responsive elevation
  static double getResponsiveElevation(BuildContext context, {
    double mobile = 2.0,
    double tablet = 4.0,
    double desktop = 6.0,
  }) {
    final size = getScreenSize(context);
    switch (size) {
      case ScreenSize.mobile:
        return mobile;
      case ScreenSize.tablet:
        return tablet;
      case ScreenSize.desktop:
        return desktop;
    }
  }

  /// Create responsive layout builder
  static Widget responsiveBuilder({
    required Widget mobile,
    required Widget tablet,
    Widget? desktop,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = getScreenSize(context);
        switch (size) {
          case ScreenSize.mobile:
            return mobile;
          case ScreenSize.tablet:
            return tablet;
          case ScreenSize.desktop:
            return desktop ?? tablet; // Fallback to tablet layout
        }
      },
    );
  }
}

/// Screen size categories
enum ScreenSize {
  mobile,
  tablet,
  desktop,
}

/// Extension methods for easier responsive design
extension ResponsiveContext on BuildContext {
  ScreenSize get screenSize => ResponsiveUtils.getScreenSize(this);
  bool get isMobile => ResponsiveUtils.isMobile(this);
  bool get isTablet => ResponsiveUtils.isTablet(this);
  bool get isDesktop => ResponsiveUtils.isDesktop(this);

  EdgeInsets responsivePadding({
    double mobileHorizontal = 16.0,
    double mobileVertical = 8.0,
    double tabletHorizontal = 24.0,
    double tabletVertical = 12.0,
    double desktopHorizontal = 32.0,
    double desktopVertical = 16.0,
  }) {
    return ResponsiveUtils.getResponsivePadding(this,
      mobileHorizontal: mobileHorizontal,
      mobileVertical: mobileVertical,
      tabletHorizontal: tabletHorizontal,
      tabletVertical: tabletVertical,
      desktopHorizontal: desktopHorizontal,
      desktopVertical: desktopVertical,
    );
  }

  double responsiveFontSize({
    double mobile = 14.0,
    double tablet = 16.0,
    double desktop = 18.0,
  }) {
    return ResponsiveUtils.getResponsiveFontSize(this,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
    );
  }

  double responsiveIconSize({
    double mobile = 20.0,
    double tablet = 24.0,
    double desktop = 28.0,
  }) {
    return ResponsiveUtils.getResponsiveIconSize(this,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
    );
  }
}
