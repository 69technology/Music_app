// lib/models/song_model.dart
class Track {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String? albumCover;
  final String? audioUrl;    // Online URL
  final String? assetPath;   // Local asset
  final int? duration;       // Duration in seconds

  Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    this.albumCover,
    this.audioUrl,
    this.assetPath,
    this.duration,
  });

  factory Track.fromJson(Map<String, dynamic> json) {
    return Track(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      artist: json['artist'] ?? '',
      album: json['album'] ?? '',
      albumCover: json['albumCover'],
      audioUrl: json['audioUrl'],
      assetPath: json['assetPath'],
      duration: json['duration'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'albumCover': albumCover,
      'audioUrl': audioUrl,
      'assetPath': assetPath,
      'duration': duration,
    };
  }
}