import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/cart_manager.dart';
import '../../entities/coffee.dart';
import '../animated_product/navigation_service.dart';
import '../checkout_screen.dart';

/// Mock dessert/treat item model
class DessertItem {
  final String id;
  final String name;
  final double price;
  final String imageUrl;
  final String calories;
  final String description;

  DessertItem({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.calories,
    required this.description,
  });

  // Sample mock data for desserts
  static List<DessertItem> get mockItems => [
        DessertItem(
          id: 'd1',
          name: 'Chocolate Cake',
          price: 5.99,
          imageUrl: 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=400',
          calories: '350 cal',
          description: 'Rich chocolate layer cake',
        ),
        DessertItem(
          id: 'd2',
          name: 'Cheesecake',
          price: 6.49,
          imageUrl: 'https://images.unsplash.com/photo-1533134242443-d4fd215305ad?w=400',
          calories: '420 cal',
          description: 'Classic New York style',
        ),
        DessertItem(
          id: 'd3',
          name: 'Tiramisu',
          price: 6.99,
          imageUrl: 'https://images.unsplash.com/photo-1571877227200-a0d98ea607e9?w=400',
          calories: '380 cal',
          description: 'Italian coffee-flavored dessert',
        ),
        DessertItem(
          id: 'd4',
          name: 'Croissant',
          price: 3.99,
          imageUrl: 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=400',
          calories: '280 cal',
          description: 'Buttery French pastry',
        ),
        DessertItem(
          id: 'd5',
          name: 'Macarons',
          price: 7.49,
          imageUrl: 'https://images.unsplash.com/photo-1569864358642-9d1684040f43?w=400',
          calories: '220 cal',
          description: 'Assorted French macarons',
        ),
      ];
}

/// Sweet treats selection screen with vertical PageView animation
/// Shows after clicking "Add to cart" on the coffee detail page
class AnimatedSweetTreatsScreen extends StatefulWidget {
  final Coffee coffee;
  final ProductNavigationService navigationService;

  const AnimatedSweetTreatsScreen({
    super.key,
    required this.coffee,
    required this.navigationService,
  });

  @override
  State<AnimatedSweetTreatsScreen> createState() => _AnimatedSweetTreatsScreenState();
}

class _AnimatedSweetTreatsScreenState extends State<AnimatedSweetTreatsScreen> {
  late final PageController _treatsController;
  late final PageController _headingController;
  late double _currentPosition;
  late int _currentHeading;
  final CartManager _cartManager = CartManager();

  void _navigationListener() {
    setState(() {
      _currentPosition = _treatsController.page!;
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
    _treatsController = PageController(viewportFraction: 0.4, initialPage: 2);
    _headingController = PageController(viewportFraction: 1, initialPage: 2);
    _currentPosition = _treatsController.initialPage.toDouble();
    _currentHeading = _headingController.initialPage;
    _treatsController.addListener(_navigationListener);
  }

  @override
  void dispose() {
    _treatsController.removeListener(_navigationListener);
    _treatsController.dispose();
    _headingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _buildBackground(),
        // Vertical PageView for dessert images with 3D transform effects
        Align(
          alignment: Alignment.bottomCenter + const Alignment(0, -1.2),
          child: IntrinsicHeight(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 20),
                    child: Text(
                      "\$${DessertItem.mockItems[_currentHeading.clamp(0, DessertItem.mockItems.length - 1)].price.toStringAsFixed(2)}",
                      style: GoogleFonts.montserrat(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        height: 1,
                        color: const Color(0xFF2C2C2C),
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                // Horizontal PageView for dessert names
                SizedBox(
                  height: 80,
                  child: PageView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    controller: _headingController,
                    itemCount: DessertItem.mockItems.length,
                    scrollBehavior: ProductScrollBehavior(),
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 220, right: 20),
                        child: Text(
                          DessertItem.mockItems[index].name,
                          textAlign: TextAlign.right,
                          style: GoogleFonts.montserrat(
                            fontSize: 24,
                            fontWeight: FontWeight.w500,
                            height: 1,
                            color: const Color(0xFF2C2C2C).withOpacity(.8),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        // Hero animated coffee image on the left
        Positioned(
          left: -size.width * 0.52,
          width: size.width,
          height: size.height * 0.7,
          child: Hero(
            tag: "coffee_${widget.coffee.hashCode}",
            child: Transform.scale(
              scale: 1.36,
              child: Image.network(
                widget.coffee.imageUrl,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    color: Colors.grey[900],
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        // Calories display
        Align(
          alignment: Alignment.bottomRight,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Text(
                DessertItem.mockItems[_currentHeading.clamp(0, DessertItem.mockItems.length - 1)].calories,
                style: GoogleFonts.montserrat(
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                  height: 1,
                  color: const Color(0xFF2C2C2C).withOpacity(.5),
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ),
        ),
        // Vertical PageView for dessert images with scaling animation
        Transform.scale(
          alignment: Alignment.bottomCenter,
          scale: 2.0,
          child: PageView.builder(
            controller: _treatsController,
            scrollDirection: Axis.vertical,
            itemCount: DessertItem.mockItems.length + 1,
            scrollBehavior: ProductScrollBehavior(),
            itemBuilder: (context, index) {
              if (index == 0) {
                return const SizedBox.shrink();
              }
              
              final dessertIndex = index - 1;
              final dessert = DessertItem.mockItems[dessertIndex];
              
              // Calculate distance from current position for scaling effect
              final double distance = (_currentPosition - index + 1).abs();
              final isNotOnScreen = (_currentPosition - index + 1) > 0;
              final double scale = 1 - distance * .38;
              final double translateY = (1 - scale).abs() * 
                  MediaQuery.of(context).size.height / 1.5 +
                  25 * (distance - 1).clamp(0.0, 1);
              
              return Padding(
                padding: EdgeInsets.only(bottom: MediaQuery.of(context).size.height * .1),
                child: Transform(
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..translate(0.0, !isNotOnScreen ? 0.0 : translateY)
                    ..scale(!isNotOnScreen ? 1.0 : scale),
                  alignment: Alignment.bottomRight,
                  child: Hero(
                    tag: "dessert_${dessert.id}",
                    child: Image.network(
                      dessert.imageUrl,
                      fit: BoxFit.fitHeight,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.grey[900],
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        // Add to cart button
        Positioned(
          right: 60,
          bottom: size.height * 0.25,
          child: ElevatedButton(
            onPressed: () {
              // Add items to cart and navigate to checkout
              final selectedDessert = DessertItem.mockItems[_currentHeading.clamp(0, DessertItem.mockItems.length - 1)];
              
              // Calculate price based on size (from previous screen logic)
              double coffeePrice = widget.coffee.price;
              
              _cartManager.addItem(CartItem(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                coffee: widget.coffee,
                dessert: selectedDessert.name,
                size: 'M',
                price: coffeePrice + selectedDessert.price,
                quantity: 1,
              ));
              
              // Navigate to checkout
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CheckoutScreen(cartManager: _cartManager),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              shape: const CircleBorder(),
              elevation: 10,
              backgroundColor: Colors.white,
              padding: const EdgeInsets.all(8),
            ),
            child: const Icon(
              Icons.add,
              color: Color(0xFF2C2C2C),
              size: 32,
            ),
          ),
        ),
        // Skip button
        Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  width: size.width * 0.55,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Hero(
                        tag: "coffee_${widget.coffee.hashCode}_name",
                        child: Text(
                          widget.coffee.name,
                          style: GoogleFonts.montserrat(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            height: 1,
                            color: const Color(0xFF2C2C2C),
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                      const SizedBox(height: 30),
                      Text(
                        "Would you like to add some sweet treats?",
                        textAlign: TextAlign.right,
                        style: GoogleFonts.questrial(
                          fontSize: 18,
                          fontWeight: FontWeight.w100,
                          color: const Color(0xFF2C2C2C).withOpacity(.5),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2C2C2C),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 15,
                            ),
                            alignment: Alignment.centerLeft,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(Radius.circular(10)),
                            ),
                          ),
                          onPressed: () {
                            // Skip desserts and go to checkout with coffee only
                            _cartManager.addItem(CartItem(
                              id: DateTime.now().millisecondsSinceEpoch.toString(),
                              coffee: widget.coffee,
                              dessert: null,
                              size: 'M',
                              price: widget.coffee.price,
                              quantity: 1,
                            ));
                            
                            // Navigate to checkout
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CheckoutScreen(cartManager: _cartManager),
                              ),
                            );
                          },
                          child: Text("No, thanks!",
                              style: GoogleFonts.questrial(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: Colors.white,
                              )),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBackground() {
    return Column(
      children: [
        Expanded(
          flex: 1,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                end: Alignment.topLeft,
                begin: Alignment.bottomRight,
                stops: const [0.0, .50],
                colors: [
                  const Color(0xFF6F4E37).withOpacity(.7),
                  const Color(0xFF6F4E37).withOpacity(0.0),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          flex: 1,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                stops: const [0.0, .4],
                colors: [
                  const Color(0xFF6F4E37).withOpacity(.5),
                  const Color(0xFF6F4E37).withOpacity(0.0),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Re-export scroll behavior for use in this file
class ProductScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
      };
}
