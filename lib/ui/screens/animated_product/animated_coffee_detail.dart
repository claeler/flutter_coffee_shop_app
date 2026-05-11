import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../entities/coffee.dart';
import '../animated_product/animated_sweet_treats.dart';
import '../animated_product/navigation_service.dart';

/// Coffee details page with animated scale effect based on size selection
/// Features Hero animations for smooth transitions from the list view
class AnimatedCoffeeDetailScreen extends StatefulWidget {
  final Coffee coffee;
  final ProductNavigationService navigationService;

  const AnimatedCoffeeDetailScreen({
    super.key,
    required this.coffee,
    required this.navigationService,
  });

  @override
  State<AnimatedCoffeeDetailScreen> createState() => _AnimatedCoffeeDetailScreenState();
}

class _AnimatedCoffeeDetailScreenState extends State<AnimatedCoffeeDetailScreen> {
  late String sizeCoffee;

  @override
  void initState() {
    super.initState();
    sizeCoffee = 'M';
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final TextStyle titleStyle = GoogleFonts.montserrat(
      fontSize: 30,
      fontWeight: FontWeight.w700,
      height: 1,
      color: const Color(0xFF2C2C2C),
    );

    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        _buildBackground(),
        Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.all(25.0),
            child: Column(
              verticalDirection: VerticalDirection.up,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Add to cart button that navigates to sweet treats selection
                Align(
                  alignment: Alignment.center + const Alignment(-.9, -0.0),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 0, bottom: 32),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2C2C2C),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 15,
                          ),
                          alignment: Alignment.centerLeft,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          widget.navigationService.navigateTo(
                            ProductNavigationArguments(
                              coffeeIndex: 0,
                              showSweetTreats: true,
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            Text(
                              'Add to cart',
                              style: GoogleFonts.questrial(
                                fontSize: 18,
                                fontWeight: FontWeight.w400,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Icon(
                              Icons.chevron_right,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 100),
                // Size selector section
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.local_cafe,
                          color: Color(0xFF2C2C2C),
                          size: 30,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          sizeCoffee == 'M'
                              ? "Basic"
                              : sizeCoffee == 'L'
                                  ? "Large"
                                  : "Small",
                          style: GoogleFonts.questrial(
                            fontSize: 18,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF2C2C2C),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Size buttons (S, M, L)
                    Row(
                      children: ['S', 'M', 'L']
                          .map((sizeCoffeeOption) => GestureDetector(
                                onTap: () {
                                  setState(() {
                                    sizeCoffee = sizeCoffeeOption;
                                  });
                                },
                                child: Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 4),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5),
                                    color: sizeCoffee == sizeCoffeeOption
                                        ? const Color(0xFF2C2C2C)
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: sizeCoffee != sizeCoffeeOption
                                          ? const Color(0xFF2C2C2C)
                                          : Colors.transparent,
                                      width: 2,
                                    ),
                                  ),
                                  child: AnimatedDefaultTextStyle(
                                    duration: const Duration(milliseconds: 300),
                                    style: GoogleFonts.questrial(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w400,
                                      color: sizeCoffee != sizeCoffeeOption
                                          ? const Color(0xFF2C2C2C)
                                          : Colors.white,
                                    ),
                                    child: Text(sizeCoffeeOption),
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ],
                ),
                // Dynamic price based on size
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "\$${(widget.coffee.price + (sizeCoffee == "M" ? 0 : (sizeCoffee == "L" ? 1.2 : -0.8))).toStringAsFixed(2)}",
                    style: titleStyle,
                  ),
                ),
                const Spacer(),
                // Coffee description
                Text(
                  widget.coffee.description,
                  textAlign: TextAlign.left,
                  style: GoogleFonts.questrial(
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                    color: const Color(0xFF2C2C2C).withOpacity(0.5),
                  ),
                ),
                const SizedBox(height: 20),
                // Coffee name with Hero animation
                SizedBox(
                  width: size.width * 0.6,
                  child: Hero(
                    tag: "coffee_${widget.coffee.hashCode}_name",
                    child: Text(
                      widget.coffee.name,
                      style: titleStyle,
                      textAlign: TextAlign.left,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Animated coffee image with scale effect based on size
        Positioned(
          left: size.width * 0.38,
          bottom: -size.height * 0.15,
          width: size.width,
          height: size.height * 0.7,
          child: IgnorePointer(
            ignoring: true,
            child: Hero(
              tag: "coffee_${widget.coffee.hashCode}",
              child: AnimatedScale(
                duration: const Duration(milliseconds: 400),
                scale: sizeCoffee == 'M'
                    ? 1.36
                    : sizeCoffee == 'L'
                        ? 1.5
                        : 1.2,
                curve: Curves.easeOutBack,
                alignment: Alignment.center,
                child: Image.network(
                  widget.coffee.imageUrl,
                  fit: BoxFit.contain,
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
                end: Alignment.topRight,
                begin: Alignment.bottomLeft,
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
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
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
