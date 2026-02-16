import 'package:flutter/material.dart';
import 'package:legaacy_beats_318/beat_detail_page.dart';
import 'package:legaacy_beats_318/models/beat.dart';
import 'package:legaacy_beats_318/providers/purchased_beats_model.dart';
import 'package:provider/provider.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});
  @override
  Widget build(BuildContext context) {
    // Mock data for demonstration
    final List<Beat> likedBeats = [
       Beat(title: 'GHOST DRILL', artist: '318 PRODUCTIONS', bpm: 142, key: 'Gmin', genre: 'Drill', publishedDate: '05 mars 2022', coverArtUrl: 'https://picsum.photos/seed/2/200', leaseOptions: []),
    ];
    final List<Beat> suggestedBeats = [
      Beat(title: 'LEGAACY TRAP', artist: '318 PRODUCTIONS', bpm: 155, key: 'Amin', genre: 'Trap', publishedDate: '12 avril 2023', coverArtUrl: 'https://picsum.photos/seed/3/200', leaseOptions: []),
    ];

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Dashboard'),
          centerTitle: true,
          backgroundColor: const Color(0xFF121212),
          bottom: const TabBar(
            indicatorColor: Color(0xFFD4AF37),
            tabs: [
              Tab(text: 'Mes Achats'),
              Tab(text: 'Mes Likes'),
              Tab(text: 'Suggestions'),
            ],
          ),
        ),
        backgroundColor: const Color(0xFF121212),
        body: TabBarView(
          children: [
            Consumer<PurchasedBeatsModel>(
              builder: (context, purchasedBeatsModel, child) {
                if (purchasedBeatsModel.items.isEmpty) {
                  return const Center(child: Text('Aucun beat dans cette section.', style: TextStyle(color: Colors.white70)));
                }
                return ListView.builder(
                  itemCount: purchasedBeatsModel.items.length,
                  itemBuilder: (context, index) {
                    final item = purchasedBeatsModel.items[index];
                    return ListTile(
                      leading: CircleAvatar(backgroundImage: NetworkImage(item.beat.coverArtUrl)),
                      title: Text(item.beat.title, style: const TextStyle(color: Colors.white)),
                      subtitle: Text(item.leaseOption.title, style: const TextStyle(color: Colors.white70)),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => BeatDetailPage(beat: item.beat)),
                        );
                      },
                    );
                  },
                );
              },
            ),
            _buildBeatList(context, likedBeats),
            _buildBeatList(context, suggestedBeats),
          ],
        ),
      ),
    );
  }

  Widget _buildBeatList(BuildContext context, List<Beat> beats) {
    if (beats.isEmpty) {
      return const Center(child: Text('Aucun beat dans cette section.', style: TextStyle(color: Colors.white70)));
    }
    return ListView.builder(
      itemCount: beats.length,
      itemBuilder: (context, index) {
        final beat = beats[index];
        return ListTile(
          leading: CircleAvatar(backgroundImage: NetworkImage(beat.coverArtUrl)),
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
    );
  }
}
