import 'dart:ui';

import 'package:flutter/material.dart';

/// Scroll behavior that enables both touch and mouse drag scrolling
class ProductScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
      };
}
