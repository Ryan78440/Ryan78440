import 'package:legaacy_beats_318/models/lease_option.dart';

class Beat {
  final String title;
  final String artist;
  final int bpm;
  final String key;
  final String genre;
  final String publishedDate;
  final String coverArtUrl; // Using a URL for the image
  final List<LeaseOption> leaseOptions;

  Beat({
    required this.title,
    required this.artist,
    required this.bpm,
    required this.key,
    required this.genre,
    required this.publishedDate,
    required this.coverArtUrl,
    required this.leaseOptions,
  });
}
