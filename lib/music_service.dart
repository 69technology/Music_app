// lib/services/music_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'song_model.dart';

class MusicService {
  final String baseUrl = 'https://jsonplaceholder.typicode.com'; // Example API

  // Get sample local tracks
  Future<List<Track>> getLocalTracks() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    return [
      Track(
        id: '1',
        title: 'Helm',
        artist: 'Local Artist',
        album: 'Local Album',
        albumCover: 'assets/images/sample.jpg',
        assetPath: 'assets/audio/helm.mp4',
        duration: 180,
      ),
      Track(
        id: '2',
        title: 'Za',
        artist: 'Ed Sheeran',
        album: 'Perfect Album',
        albumCover: 'assets/images/ed_sheeran.jpg',
        assetPath: 'assets/audio/za.mp4',
        duration: 240,
      ),
      Track(
        id: '3',
        title: 'River',
        artist: 'Coldplay',
        album: 'Paradise',
        albumCover: 'assets/images/coldplay.jpg',
        assetPath: 'assets/audio/river.mp4',
        duration: 200,
      ),
      Track(
        id: '4',
        title: 'El',
        artist: 'Taylor Swift',
        album: 'Popular Songs',
        albumCover: 'assets/images/taylor_swift.png',
        assetPath: 'assets/audio/el.mp4',
        duration: 220,
      ),
      Track(
        id: '5',
        title: 'Pa',
        artist: 'One Direction',
        album: 'Greatest Hits',
        albumCover: 'assets/images/One_Direction_right_now.jpg',
        assetPath: 'assets/audio/pa.mp4',
        duration: 195,
      ),
    ];
  }

  // Get top tracks from online API (mock implementation)
  Future<List<Track>> getTopTracks() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/posts?_limit=10'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((json) => Track(
          id: json['id'].toString(),
          title: json['title'].split(' ').take(3).join(' '), // Use first 3 words as title
          artist: 'Artist ${json['userId']}',
          album: 'Album ${json['id']}',
          albumCover: 'assets/images/sample.jpg',
          audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-${json['id'] % 3 + 1}.mp3',
          duration: 180 + ((json['id'] as int) % 60),
        )).toList();
      } else {
        // Return local tracks as fallback
        return await getLocalTracks();
      }
    } catch (e) {
      print('Error fetching top tracks: $e');
      return await getLocalTracks();
    }
  }

  // Search tracks (mock implementation)
  Future<List<Track>> searchTracks(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/posts?q=$query&_limit=5'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        if (data.isEmpty) {
          // Return filtered local tracks if no online results
          final localTracks = await getLocalTracks();
          return localTracks.where((track) => 
            track.title.toLowerCase().contains(query.toLowerCase()) ||
            track.artist.toLowerCase().contains(query.toLowerCase())
          ).toList();
        }
        
        return data.map((json) => Track(
          id: json['id'].toString(),
          title: json['title'].split(' ').take(3).join(' '),
          artist: 'Artist ${json['userId']}',
          album: 'Album ${json['id']}',
          albumCover: 'assets/images/sample.jpg',
          audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-${json['id'] % 3 + 1}.mp3',
          duration: 180 + ((json['id'] as int) % 60),
        )).toList();
      } else {
        final localTracks = await getLocalTracks();
        return localTracks.where((track) => 
          track.title.toLowerCase().contains(query.toLowerCase()) ||
          track.artist.toLowerCase().contains(query.toLowerCase())
        ).toList();
      }
    } catch (e) {
      print('Error searching tracks: $e');
      final localTracks = await getLocalTracks();
      return localTracks.where((track) => 
        track.title.toLowerCase().contains(query.toLowerCase()) ||
        track.artist.toLowerCase().contains(query.toLowerCase())
      ).toList();
    }
  }

  // Get tracks by artist (mock implementation)
  Future<List<Track>> getTracksByArtist(String artist) async {
    final allTracks = await getLocalTracks();
    return allTracks.where((track) => 
      track.artist.toLowerCase().contains(artist.toLowerCase())
    ).toList();
  }
}