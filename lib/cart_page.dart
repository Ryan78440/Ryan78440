import 'package:flutter/material.dart';
import 'package:legaacy_beats_318/contract_service.dart';
import 'package:legaacy_beats_318/models/cart_item.dart';
import 'package:legaacy_beats_318/pdf_viewer_page.dart';
import 'package:legaacy_beats_318/providers/cart_model.dart';
import 'package:legaacy_beats_318/providers/purchased_beats_model.dart';
import 'package:provider/provider.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  Future<void> _showContract(BuildContext context, CartItem item) async {
    final contractService = ContractService();
    final pdfData = await contractService.generateContractPdf(item);

    if (!context.mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PdfViewerPage(
          pdfData: pdfData,
          onFinalize: () => _handleSuccessfulPurchase(context, Provider.of<CartModel>(context, listen: false)),
        ),
      ),
    );
  }

  void _handleSuccessfulPurchase(BuildContext context, CartModel cart) {
    final purchasedBeats = Provider.of<PurchasedBeatsModel>(context, listen: false);
    purchasedBeats.addAll(cart.items);
    cart.clearCart();

    // Close the PDF viewer and the cart page, and show confirmation
    Navigator.of(context).popUntil((route) => route.isFirst);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Achat réussi ! Retrouvez vos prods dans le dashboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartModel>(
      builder: (context, cart, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Panier'),
            centerTitle: true,
            backgroundColor: const Color(0xFF121212),
          ),
          backgroundColor: const Color(0xFF121212),
          body: cart.items.isEmpty
              ? const Center(
                  child: Text('Votre panier est vide.', style: TextStyle(color: Colors.white70, fontSize: 16)),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        itemCount: cart.items.length,
                        itemBuilder: (context, index) {
                          final item = cart.items[index];
                          return ListTile(
                            leading: CircleAvatar(backgroundImage: NetworkImage(item.beat.coverArtUrl)),
                            title: Text(item.beat.title, style: const TextStyle(color: Colors.white)),
                            subtitle: Text(item.leaseOption.title, style: const TextStyle(color: Colors.white70)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('${item.leaseOption.price.toStringAsFixed(2)}€', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
                                IconButton(
                                  icon: Icon(Icons.delete_outline, color: Colors.grey[600]),
                                  onPressed: () {
                                    cart.remove(item);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('${item.beat.title} a été retiré du panier.'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    _buildTotalSection(context, cart),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildTotalSection(BuildContext context, CartModel cart) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        border: const Border(top: BorderSide(color: Colors.white24)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total:', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              Text('${cart.totalPrice.toStringAsFixed(2)}€', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: cart.items.isEmpty ? null : () => _showContract(context, cart.items.first),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              minimumSize: const Size(double.infinity, 50),
            ),
            child: const Text('Voir le Contrat et Payer', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
          ),
        ],
      ),
    );
  }
}
