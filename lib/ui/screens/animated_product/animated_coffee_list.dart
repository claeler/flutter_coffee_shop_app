import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop_app/entities/coffee.dart';
import 'package:google_fonts/google_fonts.dart';

import '../animated_product/navigation_service.dart';
import '../animated_product/scroll_config.dart';

/// Animated coffee list widget with vertical PageView and Hero animations
/// When tapping on a coffee card, it navigates to the details page with smooth transitions
class AnimatedCoffeeListWidget extends StatefulWidget {
  final List<Coffee> coffees;
  final Function(Coffee) onCoffeeSelected;

  const AnimatedCoffeeListWidget({
    super.key,
    required this.coffees,
    required this.onCoffeeSelected,
  });

  @override
  State<AnimatedCoffeeListWidget> createState() => _AnimatedCoffeeListWidgetState();
}

class _AnimatedCoffeeListWidgetState extends State<AnimatedCoffeeListWidget> {
  late final PageController _coffeeController;
  late final PageController _headingController;
  late double _currentPosition;
  late int _currentHeading;

  void _navigationListener() {
    setState(() {
      _currentPosition = _coffeeController.page!;
      if (_currentPosition.round() != _currentHeading) {
        _currentHeading = _currentPosition.round();
        _headingController.animateToPage(
          _currentHeading,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void initState() {
    super.initState();
    // Start from middle item for infinite scroll effect
    final initialPage = (widget.coffees.length / 2).floor();
    _coffeeController = PageController(
      viewportFraction: 0.4,
      initialPage: initialPage,
    );
    _headingController = PageController(
      viewportFraction: 1,
      initialPage: initialPage,
    );
    _currentPosition = initialPage.toDouble();
    _currentHeading = initialPage;
    _coffeeController.addListener(_navigationListener);
  }

  @override
  void dispose() {
    _coffeeController.removeListener(_navigationListener);
    _coffeeController.dispose();
    _headingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ..._buildBackground(),
        // Vertical PageView for coffee images with 3D transform effects
        Transform.scale(
          alignment: Alignment.bottomCenter,
          scale: 2.3,
          child: PageView.builder(
            controller: _coffeeController,
            itemCount: widget.coffees.length + 1,
            clipBehavior: Clip.none,
            scrollBehavior: ProductScrollBehavior(),
            scrollDirection: Axis.vertical,
            itemBuilder: (context, index) {
              if (index == 0) {
                return const SizedBox.shrink();
              }
              
              final coffeeIndex = index - 1;
              final coffee = widget.coffees[coffeeIndex];
              
              // Calculate distance from current position for scaling effect
              final double distance = (_currentPosition - index + 1).abs();
              final isNotOnScreen = (_currentPosition - index + 1) > 0;
              final double scale = 1 - distance * .345 * (isNotOnScreen ? 1 : -1);
              final double translateY = (1 - scale).abs() * 
                  MediaQuery.of(context).size.height / 1.5 +
                  20 * (distance - 1).clamp(0.0, 1);
              
              return Padding(
                padding: EdgeInsets.only(bottom: MediaQuery.of(context).size.height * .1),
                child: Transform(
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..translate(0.0, !isNotOnScreen ? 0.0 : translateY)
                    ..scale(scale),
                  alignment: Alignment.bottomCenter,
                  child: GestureDetector(
                    onTap: () {
                      widget.onCoffeeSelected(coffee);
                    },
                    child: Hero(
                      flightShuttleBuilder: (
                        BuildContext flightContext,
                        Animation<double> animation,
                        HeroFlightDirection flightDirection,
                        BuildContext fromHeroContext,
                        BuildContext toHeroContext,
                      ) {
                        late Widget hero;
                        if (flightDirection == HeroFlightDirection.push) {
                          hero = fromHeroContext.widget;
                        } else {
                          hero = toHeroContext.widget;
                        }
                        return hero;
                      },
                      tag: "coffee_${coffee.hashCode}",
                      child: Image.network(
                        coffee.imageUrl,
                        fit: BoxFit.fitHeight,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: Colors.grey[900],
                            child: const Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        // Top overlay with gradient
        Container(
          height: 180,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [.6, 1],
              colors: [
                Colors.white,
                Colors.white.withOpacity(0.0),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Horizontal PageView for coffee names with Hero animation
              SizedBox(
                height: 70,
                child: PageView.builder(
                  controller: _headingController,
                  itemCount: widget.coffees.length,
                  scrollBehavior: ProductScrollBehavior(),
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    final coffee = widget.coffees[index];
                    final titleStyle = GoogleFonts.montserrat(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      height: 1,
                      color: const Color(0xFF2C2C2C),
                    );
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 80),
                      child: Center(
                        child: Hero(
                          tag: "coffee_${coffee.hashCode}_name",
                          child: Text(
                            coffee.name,
                            style: titleStyle,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              // Animated price display
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  "\$${widget.coffees[_currentHeading.clamp(0, widget.coffees.length - 1)].price.toStringAsFixed(2)}",
                  style: GoogleFonts.montserrat(
                    fontSize: 28,
                    fontWeight: FontWeight.w500,
                    height: 1,
                    color: const Color(0xFF2C2C2C),
                  ),
                ),
              ),
            ],
          ),
        ),
        ..._buildOverlays(),
      ],
    );
  }

  List<Widget> _buildBackground() {
    return [
      // Main glow effect
      Align(
        alignment: Alignment.bottomCenter + const Alignment(0, .7),
        child: Container(
          width: MediaQuery.of(context).size.width * .5,
          height: MediaQuery.of(context).size.width * .5,
          decoration: const BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Color(0xFF6F4E37),
                blurRadius: 90,
                spreadRadius: 90,
                offset: Offset.zero,
              ),
            ],
            shape: BoxShape.circle,
          ),
        ),
      ),
      // Left side accent
      Align(
        alignment: Alignment.centerLeft + const Alignment(-0.35, -.5),
        child: Container(
          width: 60,
          height: 200,
          decoration: const BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Color(0xFF6F4E37),
                blurRadius: 50,
                spreadRadius: 20,
                offset: Offset(5, 0),
              ),
            ],
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(50),
              bottomRight: Radius.circular(50),
            ),
          ),
        ),
      ),
      // Right side circular accent
      Align(
        alignment: Alignment.bottomRight + const Alignment(5.8, -0.45),
        child: SizedBox(
          width: 350,
          height: 350,
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6F4E37).withOpacity(.4),
                  blurRadius: 60,
                  spreadRadius: 20,
                  offset: const Offset(5, 0),
                ),
              ],
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildOverlays() {
    return [
      // Bottom gradient overlay
      Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: 115,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                const Color(0xFF6F4E37).withRed(170).withOpacity(.6),
                const Color(0xFF6F4E37).withOpacity(0.0),
              ],
            ),
          ),
        ),
      ),
    ];
  }
}
