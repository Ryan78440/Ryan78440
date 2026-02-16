import 'package:flutter/material.dart';
import 'package:legaacy_beats_318/models/beat.dart';
import 'package:legaacy_beats_318/models/lease_option.dart';
import 'package:legaacy_beats_318/beat_detail_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  // In a real app, this data would be fetched from a service or database
  final List<Beat> _allBeats = [
    Beat(
      title: 'L\'ANCIEN',
      artist: 'LeDosBeats',
      bpm: 88,
      key: 'A# min',
      genre: 'Old School',
      publishedDate: '25 janvier 2020',
      coverArtUrl: 'https://i1.sndcdn.com/artworks-000676427339-6j5v9d-t500x500.jpg',
      leaseOptions: [
        LeaseOption(title: 'Leasing MP3', price: 29.99),
        LeaseOption(title: 'Leasing WAV', price: 49.99),
        LeaseOption(title: 'Exclusivité', price: 249.99, isExclusive: true),
      ],
    ),
    Beat(title: 'GOLDEN ERA BEAT', artist: '318 PRODUCTIONS', bpm: 95, key: 'Cmin', genre: 'Hip-Hop', publishedDate: '10 fevrier 2021', coverArtUrl: 'https://picsum.photos/seed/1/200', leaseOptions: [LeaseOption(title: 'Leasing MP3', price: 29.99)]),
    Beat(title: 'GHOST DRILL', artist: '318 PRODUCTIONS', bpm: 142, key: 'Gmin', genre: 'Drill', publishedDate: '05 mars 2022', coverArtUrl: 'https://picsum.photos/seed/2/200', leaseOptions: [LeaseOption(title: 'Leasing MP3', price: 35.00)]),
    Beat(title: 'LEGAACY TRAP', artist: '318 PRODUCTIONS', bpm: 155, key: 'Amin', genre: 'Trap', publishedDate: '12 avril 2023', coverArtUrl: 'https://picsum.photos/seed/3/200', leaseOptions: [LeaseOption(title: 'Leasing MP3', price: 29.99)]),
  ];
  List<Beat> _searchResults = [];

  @override
  void initState() {
    super.initState();
    _searchResults = _allBeats;
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _searchResults = _allBeats.where((beat) {
        return beat.title.toLowerCase().contains(query) ||
               beat.artist.toLowerCase().contains(query) ||
               beat.genre.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        title: TextField(
          controller: _searchController,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Rechercher un beat, un utilisateur...',
            hintStyle: TextStyle(color: Colors.white54),
            border: InputBorder.none,
          ),
        ),
      ),
      body: _searchResults.isEmpty
          ? const Center(
              child: Text(
                'Aucun résultat',
                style: TextStyle(color: Colors.white70),
              ),
            )
          : ListView.builder(
              itemCount: _searchResults.length,
              itemBuilder: (context, index) {
                final beat = _searchResults[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: NetworkImage(beat.coverArtUrl),
                  ),
                  title: Text(beat.title, style: const TextStyle(color: Colors.white)),
                  subtitle: Text(beat.artist, style: const TextStyle(color: Colors.white70)),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => BeatDetailPage(beat: beat)),
                    );
                  },
                );
              },
            ),
    );
  }
}
