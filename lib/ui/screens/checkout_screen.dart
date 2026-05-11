import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/cart_manager.dart';

/// Checkout screen with payment method selection and address form
class CheckoutScreen extends StatefulWidget {
  final CartManager cartManager;

  const CheckoutScreen({
    super.key,
    required this.cartManager,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  PaymentMethod _selectedPaymentMethod = PaymentMethod.cashOnDelivery;
  bool _isOrderPlaced = false;

  // Address form fields
  final _formKey = GlobalKey<FormState>();
  final _buyerNameController = TextEditingController();
  final _streetNameController = TextEditingController();
  final _buildingNumberController = TextEditingController();
  final _doorNumberController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _buyerNameController.dispose();
    _streetNameController.dispose();
    _buildingNumberController.dispose();
    _doorNumberController.dispose();
    _landmarkController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1015),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1015),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isOrderPlaced ? 'Order Confirmed' : 'Checkout',
          style: GoogleFonts.montserrat(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      body: _isOrderPlaced ? _buildOrderConfirmation() : _buildCheckoutForm(),
    );
  }

  Widget _buildCheckoutForm() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order Summary
              _buildOrderSummary(),
              const SizedBox(height: 30),

              // Payment Method Selection
              Text(
                'Select Payment Method',
                style: GoogleFonts.montserrat(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 15),
              _buildPaymentOptions(),
              const SizedBox(height: 30),

              // Address Form
              Text(
                'Delivery Address',
                style: GoogleFonts.montserrat(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 15),
              _buildAddressForm(),
              const SizedBox(height: 30),

              // Place Order Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6F4E37),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _validateAndPlaceOrder,
                  child: Text(
                    'Place Order - \$${widget.cartManager.totalAmount.toStringAsFixed(2)}',
                    style: GoogleFonts.questrial(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D24),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Summary',
            style: GoogleFonts.montserrat(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 15),
          ...widget.cartManager.items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${item.coffee.name} (${item.size})${item.dessert != null ? ' + ${item.dessert}' : ''}',
                        style: GoogleFonts.questrial(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                    Text(
                      '\$${item.totalPrice.toStringAsFixed(2)}',
                      style: GoogleFonts.questrial(
                        fontSize: 14,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )),
          const Divider(color: Colors.white24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: GoogleFonts.montserrat(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Text(
                '\$${widget.cartManager.totalAmount.toStringAsFixed(2)}',
                style: GoogleFonts.montserrat(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF6F4E37),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOptions() {
    return Column(
      children: [
        _buildPaymentTile(
          PaymentMethod.cashOnDelivery,
          'Cash on Delivery',
          Icons.money,
          'Pay with cash when you receive your order',
        ),
        const SizedBox(height: 12),
        _buildPaymentTile(
          PaymentMethod.visa,
          'Visa Card',
          Icons.credit_card,
          'Pay securely with your Visa card',
        ),
      ],
    );
  }

  Widget _buildPaymentTile(
    PaymentMethod method,
    String title,
    IconData icon,
    String subtitle,
  ) {
    final isSelected = _selectedPaymentMethod == method;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = method;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF6F4E37).withOpacity(0.2)
              : const Color(0xFF1A1D24),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF6F4E37)
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF6F4E37)
                    : const Color(0xFF1A1D24),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : Colors.white70,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: GoogleFonts.questrial(
                      fontSize: 12,
                      color: Colors.white60,
                    ),
                  ),
                ],
              ),
            ),
            Radio<PaymentMethod>(
              value: method,
              groupValue: _selectedPaymentMethod,
              onChanged: (value) {
                setState(() {
                  _selectedPaymentMethod = value!;
                });
              },
              activeColor: const Color(0xFF6F4E37),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressForm() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D24),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _buildTextField(
            controller: _buyerNameController,
            label: 'Buyer\'s Name',
            hint: 'Enter full name',
            icon: Icons.person,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter buyer\'s name';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _streetNameController,
            label: 'Street Name',
            hint: 'Enter street name',
            icon: Icons.streetview,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter street name';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _buildingNumberController,
                  label: 'Building Number',
                  hint: 'e.g., 123',
                  icon: Icons.business,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Required';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTextField(
                  controller: _doorNumberController,
                  label: 'Door Number',
                  hint: 'e.g., 4B',
                  icon: Icons.door_front_door,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Required';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _landmarkController,
            label: 'Nearest Landmark',
            hint: 'e.g., Near Central Park',
            icon: Icons.place,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter nearest landmark';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _phoneController,
            label: 'Phone Number',
            hint: 'Enter contact number',
            icon: Icons.phone,
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter phone number';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.white30),
            prefixIcon: Icon(icon, color: Colors.white54),
            filled: true,
            fillColor: const Color(0xFF0D1015),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white24),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF6F4E37), width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red),
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }

  void _validateAndPlaceOrder() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isOrderPlaced = true;
      });
    }
  }

  Widget _buildOrderConfirmation() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: const Color(0xFF6F4E37).withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline,
                color: Color(0xFF6F4E37),
                size: 80,
              ),
            ),
            const SizedBox(height: 30),
            Text(
              'Order Received!',
              style: GoogleFonts.montserrat(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              'Thank you for your order. Your ${_selectedPaymentMethod == PaymentMethod.visa ? 'Visa' : 'Cash'} payment will be processed.',
              textAlign: TextAlign.center,
              style: GoogleFonts.questrial(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1D24),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _buildOrderDetail('Buyer', _buyerNameController.text),
                  const Divider(color: Colors.white24, height: 24),
                  _buildOrderDetail(
                    'Address',
                    '${_buildingNumberController.text}/${_doorNumberController.text}, ${_streetNameController.text}',
                  ),
                  const Divider(color: Colors.white24, height: 24),
                  _buildOrderDetail('Landmark', _landmarkController.text),
                  const Divider(color: Colors.white24, height: 24),
                  _buildOrderDetail('Payment', _selectedPaymentMethod.displayName),
                  const Divider(color: Colors.white24, height: 24),
                  _buildOrderDetail(
                    'Total Amount',
                    '\$${widget.cartManager.totalAmount.toStringAsFixed(2)}',
                    isAmount: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6F4E37),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  // Copy order details to clipboard
                  final orderDetails = '''
Order Confirmation
==================
Buyer: ${_buyerNameController.text}
Address: ${_buildingNumberController.text}/${_doorNumberController.text}, ${_streetNameController.text}
Landmark: ${_landmarkController.text}
Payment: ${_selectedPaymentMethod.displayName}
Total: \$${widget.cartManager.totalAmount.toStringAsFixed(2)}
''';
                  Clipboard.setData(ClipboardData(text: orderDetails));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Order details copied to clipboard'),
                      backgroundColor: Color(0xFF6F4E37),
                    ),
                  );
                },
                icon: const Icon(Icons.copy, color: Colors.white),
                label: Text(
                  'Copy Order Details',
                  style: GoogleFonts.questrial(
                    fontSize: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                widget.cartManager.clearCart();
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: Text(
                'Back to Home',
                style: GoogleFonts.questrial(
                  fontSize: 16,
                  color: Colors.white60,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderDetail(String label, String value, {bool isAmount = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.questrial(
            fontSize: 14,
            color: Colors.white60,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.montserrat(
            fontSize: isAmount ? 18 : 14,
            fontWeight: isAmount ? FontWeight.w700 : FontWeight.w500,
            color: isAmount ? const Color(0xFF6F4E37) : Colors.white,
          ),
        ),
      ],
    );
  }
}

enum PaymentMethod {
  cashOnDelivery('Cash on Delivery'),
  visa('Visa Card');

  final String displayName;
  const PaymentMethod(this.displayName);
}
