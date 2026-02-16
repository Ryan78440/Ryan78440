import 'package:flutter/material.dart';
import 'package:legaacy_beats_318/cart_page.dart';
import 'package:legaacy_beats_318/contract_service.dart';
import 'package:legaacy_beats_318/main.dart';
import 'package:provider/provider.dart';

class ContractPage extends StatelessWidget {
  final CartItem item;

  const ContractPage({super.key, required this.item});

  Future<void> _processPayment(BuildContext context) async {
    // 1. Show processing dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );

    // 2. Simulate payment delay
    await Future.delayed(const Duration(seconds: 3));

    if (!context.mounted) return;

    // 3. Close dialog
    Navigator.pop(context);

    // 4. Clear the cart
    Provider.of<CartModel>(context, listen: false).clearCart();

    // 5. Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Paiement réussi ! Merci pour votre achat.'),
        backgroundColor: Colors.green,
      ),
    );

    // 6. Navigate to home and clear history
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const MainPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final contractService = ContractService();
    final contractText = contractService.generateContract(item);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contrat de Licence'),
        centerTitle: true,
        backgroundColor: const Color(0xFF121212),
      ),
      backgroundColor: const Color(0xFF121212),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                contractText,
                style: const TextStyle(color: Colors.white70, fontFamily: 'monospace'),
              ),
            ),
          ),
          _buildAcceptButton(context),
        ],
      ),
    );
  }

  Widget _buildAcceptButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        border: const Border(top: BorderSide(color: Colors.white24)),
      ),
      child: ElevatedButton(
        onPressed: () => _processPayment(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          minimumSize: const Size(double.infinity, 50),
        ),
        child: const Text('Accepter et Payer', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
      ),
    );
  }
}
