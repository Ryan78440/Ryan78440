import 'package:flutter/material.dart';
import 'package:legaacy_beats_318/models/beat.dart';
import 'package:legaacy_beats_318/models/lease_option.dart';
import 'package:legaacy_beats_318/providers/cart_model.dart';
import 'package:provider/provider.dart';

class BeatDetailPage extends StatelessWidget {
  final Beat beat;

  const BeatDetailPage({super.key, required this.beat});

  void _addToCart(BuildContext context, LeaseOption option) {
    // Actually add to cart using the Provider
    Provider.of<CartModel>(context, listen: false).add(beat, option);

    // Show confirmation message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${option.title} a été ajouté au panier.'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFF181818),
      appBar: AppBar(
        backgroundColor: const Color(0xFF181818),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(beat.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCoverArt(),
            const SizedBox(height: 20),
            _buildInfoSection(context, theme),
            const SizedBox(height: 30),
            _buildLeaseOptions(context, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildCoverArt() {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8.0),
          child: Image.network(
            beat.coverArtUrl,
            width: double.infinity, // Take full width
            height: 300, // Adjust height as needed
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: double.infinity,
                height: 300,
                color: Colors.grey.shade800,
                child: const Icon(Icons.music_note, color: Colors.white, size: 80),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Text(beat.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
        Text(beat.artist, style: const TextStyle(color: Colors.white70, fontSize: 16)),
      ],
    );
  }

  Widget _buildInfoSection(BuildContext context, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.play_arrow, color: Colors.black),
          label: const Text('Lancer la lecture', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            minimumSize: const Size(double.infinity, 50),
          ),
        ),
        const SizedBox(height: 20),
        _buildInfoRow('Publié le', beat.publishedDate),
        _buildInfoRow('Genre', beat.genre),
        _buildInfoRow('Disponibilité', 'Achat'), // Placeholder
        _buildInfoRow('BPM', beat.bpm.toString()),
        _buildInfoRow('Écoutes', '128'), // Placeholder
      ],
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70)),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildLeaseOptions(BuildContext context, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Obtenir ce beat', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.8,
          ),
          itemCount: beat.leaseOptions.length,
          itemBuilder: (context, index) {
            final option = beat.leaseOptions[index];
            return InkWell(
              onTap: () => _addToCart(context, option),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(child: Text(option.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
                        if(option.isExclusive) 
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.secondary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text('EXCLU', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                          )
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('${option.price.toStringAsFixed(2)}€', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                    const Text('Cliquer pour voir les détails', style: TextStyle(color: Colors.white54, fontSize: 10)),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
