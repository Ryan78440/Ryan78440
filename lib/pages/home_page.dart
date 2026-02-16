import 'package:flutter/material.dart';
import 'package:legaacy_beats_318/beat_detail_page.dart';
import 'package:legaacy_beats_318/cart_page.dart';
import 'package:legaacy_beats_318/models/beat.dart';
import 'package:legaacy_beats_318/models/lease_option.dart';
import 'package:legaacy_beats_318/search_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Beat> _beats = [
    Beat(
      title: 'L\'ANCIEN',
      artist: 'LeDosBeats',
      bpm: 88,
      key: 'A# min',
      genre: 'Old School',
      publishedDate: '25 janvier 2020',
      coverArtUrl: 'https://picsum.photos/seed/lancien/500/500', // Validated URL
      leaseOptions: [
        LeaseOption(title: 'Leasing MP3', price: 29.99),
        LeaseOption(title: 'Leasing WAV', price: 49.99),
        LeaseOption(title: 'Exclusivité', price: 249.99, isExclusive: true),
      ],
    ),
    // Add more beats here...
  ];
  String _selectedCategory = 'TOUT';

  void _viewBeatDetails(BuildContext context, Beat beat) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => BeatDetailPage(beat: beat)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          const SizedBox(height: 20),
          _buildCategoryFilters(),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: _beats.length,
              itemBuilder: (context, index) {
                return _buildBeatCard(_beats[index], index);
              },
            ),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFF121212),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.search, color: Colors.white, size: 28),
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const SearchPage()));
        },
      ),
      title: Image.asset('assets/images/logo.png', height: 40),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 28),
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const CartPage()));
          },
        ),
      ],
    );
  }

  Widget _buildCategoryFilters() {
    final categories = ['TOUT', 'TRAP', 'DRILL', 'BOOM BAP'];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category == _selectedCategory;
          return ElevatedButton(
            onPressed: () => setState(() => _selectedCategory = category),
            style: ElevatedButton.styleFrom(
              backgroundColor: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey.shade800,
              foregroundColor: isSelected ? Colors.black : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text(category, style: const TextStyle(fontWeight: FontWeight.bold)),
          );
        },
      ),
    );
  }

  Widget _buildBeatCard(Beat beat, int index) {
    return InkWell(
      onTap: () => _viewBeatDetails(context, beat),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(128),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                beat.coverArtUrl,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 50,
                    height: 50,
                    color: Colors.grey.shade800,
                    child: const Icon(Icons.music_note, color: Colors.white),
                  );
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(beat.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(beat.artist, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                ],
              ),
            ),
            Text('${beat.leaseOptions.first.price.toStringAsFixed(2)}€', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
