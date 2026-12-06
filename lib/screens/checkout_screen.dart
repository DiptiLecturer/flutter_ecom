
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../providers/cart_provider.dart';
import '../providers/checkout_provider.dart';
import '../providers/order_provider.dart';
import 'success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final phoneController = TextEditingController();
  final otpController = TextEditingController();

  bool otpSent = false;

  @override
  void dispose() {
    phoneController.dispose();
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final checkout = context.watch<CheckoutProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              'Order Summary',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Text('Total Items: ${cart.totalQuantity}'),

            const SizedBox(height: 8),

            Text(
              'Total Amount: \$${cart.totalPrice.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 20,
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'Select Payment Method',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),

            DropdownButtonFormField<String>(
              value: checkout.paymentMethod,

              items: const [
                DropdownMenuItem(
                  value: 'bKash',
                  child: Text('bKash'),
                ),
                DropdownMenuItem(
                  value: 'Nagad',
                  child: Text('Nagad'),
                ),
                DropdownMenuItem(
                  value: 'Card',
                  child: Text('Card'),
                ),
              ],

              onChanged: otpSent
                  ? null
                  : (value) {
                if (value != null) {
                  checkout.selectPaymentMethod(value);
                }
              },

              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              enabled: !otpSent,
              decoration: const InputDecoration(
                labelText: 'Mobile / Card Number',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            if (!otpSent)
              SizedBox(
                width: double.infinity,
                height: 50,

                child: ElevatedButton(
                  onPressed: () {
                    if (phoneController.text.trim().length < 5) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Enter a valid number'),
                        ),
                      );
                      return;
                    }

                    setState(() {
                      otpSent = true;
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Demo OTP: 123456',
                        ),
                      ),
                    );
                  },

                  child: const Text('Continue'),
                ),
              ),

            if (otpSent) ...[
              const Text(
                'Enter OTP',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(
                  hintText: 'Enter 123456',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              SizedBox(
                width: double.infinity,
                height: 50,

                child: ElevatedButton(
                  onPressed: () async {
                    try {
                      // 1. Validate OTP
                      final valid = checkout.verifyOTP(
                        otpController.text.trim(),
                      );

                      if (!valid) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Invalid OTP! Try again.'),
                          ),
                        );
                        return;
                      }

                      // 2. Check cart
                      if (cart.items.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Your cart is empty!'),
                          ),
                        );
                        return;
                      }

                      // 3. Create order
                      final order = Order(
                        orderDate: DateTime.now().toString(),
                        totalAmount: cart.totalPrice,
                        totalQuantity: cart.totalQuantity,
                        paymentMethod: checkout.paymentMethod,
                        phone: phoneController.text.trim(),
                        items: cart.items.map((item) {
                          return {
                            'productId': item.product.id,
                            'title': item.product.title,
                            'price': item.product.price,
                            'image': item.product.image,
                            'quantity': item.quantity,
                          };
                        }).toList(),
                      );

                      // 4. Save order to SQLite
                      await context.read<OrderProvider>().addOrder(order);

                      // 5. Clear cart
                      await cart.clearCart();

                      if (!context.mounted) return;

                      // 6. Navigate to success screen
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SuccessScreen(),
                        ),
                            (route) => route.isFirst,
                      );

                    } catch (e) {
                      debugPrint('Payment Error: $e');

                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Payment failed: $e'),
                        ),
                      );
                    }
                  },


                  child: const Text('Confirm Payment'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
