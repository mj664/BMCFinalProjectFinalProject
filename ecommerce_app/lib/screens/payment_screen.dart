import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/order_success_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// 1. An enum to represent our different payment methods
//    This is cleaner than using strings like "gcash"
//    Enums provide type safety and make the code more maintainable
enum PaymentMethod { card, gcash, bank }

class PaymentScreen extends StatefulWidget {
  // 2. We need to know the total amount to be paid
  //    This is the VAT-inclusive total from the cart
  final double totalAmount;

  // 3. The constructor will require this amount
  const PaymentScreen({super.key, required this.totalAmount});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  // 4. State variables to track selection and loading
  //    _selectedMethod stores which payment option the user selected
  PaymentMethod _selectedMethod = PaymentMethod.card; // Default to card
  //    _isLoading controls the loading spinner on the "Pay Now" button
  bool _isLoading = false;
  
  // The logic and UI will go here next...

  // This is the main function that runs when the user taps "Pay Now"
  // It simulates a payment process and then places the order
  Future<void> _processPayment() async {
    // 1. Start loading spinner on the button
    //    This disables the button and shows a spinner to indicate processing
    setState(() {
      _isLoading = true;
    });

    try {
      // 2. --- THIS IS OUR MOCK API CALL ---
      //    We just wait for 3 seconds to simulate a network request
      //    to GCash, a bank, or a credit card processor.
      //    In a real app, this would be an actual API call to a payment gateway
      await Future.delayed(const Duration(seconds: 3));
      
      // 3. If the "payment" is "successful" (i.e., the 3 seconds are up),
      //    we get the CartProvider.
      //    (listen: false is critical for calls inside functions)
      final cartProvider = Provider.of<CartProvider>(context, listen: false);

      // 4. Call the functions we built in Module 10
      //    This is the logic we are *moving* from the CartScreen
      //    We place the order and clear the cart after successful payment
      await cartProvider.placeOrder();
      await cartProvider.clearCart();

      // 5. If successful, navigate to success screen
      //    We use pushAndRemoveUntil to clear the cart/payment screens from the navigation stack
      //    This prevents users from going back to the payment screen after completing payment
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const OrderSuccessScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      // 6. Handle any errors from placing the order
      //    If the order fails, show an error message to the user
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to place order: $e')),
      );
    } finally {
      // 7. ALWAYS stop loading, even if an error occurred
      //    This ensures the button is re-enabled and the spinner stops
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. Use the Philippine Peso sign (₱)
    //    We get the totalAmount from 'widget.totalAmount'
    //    Format it to 2 decimal places for currency display
    final String formattedTotal = '₱${widget.totalAmount.toStringAsFixed(2)}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Payment'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 2. Show the total amount
            //    Display the final VAT-inclusive total prominently
            Text(
              'Total Amount:',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              formattedTotal,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.deepPurple),
            ),
            const SizedBox(height: 24),
            const Divider(),
            
            // 3. Payment method selection
            //    Let the user choose how they want to pay
            Text(
              'Select Payment Method:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),

            // 4. RadioListTile for Card
            //    RadioListTile provides a row with a title, icon, and selectable radio button
            RadioListTile<PaymentMethod>(
              title: const Text('Credit/Debit Card'),
              secondary: const Icon(Icons.credit_card),
              value: PaymentMethod.card,
              groupValue: _selectedMethod, // This tells all radio buttons which option is selected
              onChanged: (PaymentMethod? value) {
                // When user taps a new option, update our state
                setState(() {
                  _selectedMethod = value!;
                });
              },
            ),
            
            // 5. RadioListTile for GCash
            //    GCash is a popular mobile wallet in the Philippines
            RadioListTile<PaymentMethod>(
              title: const Text('GCash'),
              // We use a generic icon, but you could add a real logo here
              secondary: const Icon(Icons.phone_android), 
              value: PaymentMethod.gcash,
              groupValue: _selectedMethod,
              onChanged: (PaymentMethod? value) {
                setState(() {
                  _selectedMethod = value!;
                });
              },
            ),
            
            // 6. RadioListTile for Bank Transfer
            //    Allows users to pay via bank transfer
            RadioListTile<PaymentMethod>(
              title: const Text('Bank Transfer'),
              secondary: const Icon(Icons.account_balance),
              value: PaymentMethod.bank,
              groupValue: _selectedMethod,
              onChanged: (PaymentMethod? value) {
                setState(() {
                  _selectedMethod = value!;
                });
              },
            ),
            
            const SizedBox(height: 32),

            // 7. The "Pay Now" button
            //    This triggers the payment process
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              // 8. Disable button when loading
              //    Prevents multiple submissions while processing
              onPressed: _isLoading ? null : _processPayment,
              child: _isLoading
                  ? const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    )
                  : Text('Pay Now ($formattedTotal)'),
            ),
          ],
        ),
      ),
    );
  }
}

