import 'package:flutter/material.dart';

/// Navigation arguments for passing data between screens
class ProductNavigationArguments {
  final int coffeeIndex;
  final int? treatIndex;
  final bool showSweetTreats;
  final bool showCheckout;

  ProductNavigationArguments({
    required this.coffeeIndex,
    this.treatIndex,
    this.showSweetTreats = false,
    this.showCheckout = false,
  });
}

/// Service to handle navigation with Hero animations
class ProductNavigationService {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  late HeroController heroController;

  ProductNavigationService() {
    // Custom Hero controller with arc tween for smooth animations
    heroController = HeroController(
      createRectTween: _createRectTween,
    );
  }

  void navigateTo(ProductNavigationArguments args) {
    navigatorKey.currentState!.pushNamed('', arguments: args);
  }

  RectTween _createRectTween(Rect? begin, Rect? end) {
    return MaterialRectArcTween(begin: begin, end: end);
  }
}
