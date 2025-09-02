// lib/pages/player_page.dart
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'song_model.dart';

class PlayerPage extends StatefulWidget {
  final Track? track;
  const PlayerPage({super.key, this.track});

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    if (widget.track != null) {
      _playTrack(widget.track!);
    }
  }

  Future<void> _playTrack(Track track) async {
    try {
      setState(() => _isInitialized = false);
      
      if (track.audioUrl != null && track.audioUrl!.isNotEmpty) {
        await _audioPlayer.setUrl(track.audioUrl!);
      } else if (track.assetPath != null && track.assetPath!.isNotEmpty) {
        await _audioPlayer.setAsset(track.assetPath!);
      } else {
        // Fallback to a demo URL if no audio source is available
        await _audioPlayer.setUrl('https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3');
      }
      
      setState(() => _isInitialized = true);
      await _audioPlayer.play();
    } catch (e) {
      debugPrint('Error playing track: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error playing track: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.track == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Music Player')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.music_note, size: 100, color: Colors.grey),
              SizedBox(height: 20),
              Text('No track selected', style: TextStyle(fontSize: 18)),
            ],
          ),
        ),
      );
    }

    final track = widget.track!;
    
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: Text(track.title),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Album art
            Expanded(
              flex: 3,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: track.albumCover != null
                      ? (track.albumCover!.startsWith('http')
                          ? Image.network(
                              track.albumCover!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey[800],
                                  child: const Icon(Icons.music_note, size: 100),
                                );
                              },
                            )
                          : Image.asset(
                              track.albumCover!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey[800],
                                  child: const Icon(Icons.music_note, size: 100),
                                );
                              },
                            ))
                      : Container(
                          color: Colors.grey[800],
                          child: const Icon(Icons.music_note, size: 100),
                        ),
                ),
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Track info
            Expanded(
              flex: 1,
              child: Column(
                children: [
                  Text(
                    track.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    track.artist,
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[400],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    track.album,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            
            // Progress bar
            Expanded(
              flex: 1,
              child: Column(
                children: [
                  StreamBuilder<Duration>(
                    stream: _audioPlayer.positionStream,
                    builder: (context, snapshot) {
                      final position = snapshot.data ?? Duration.zero;
                      return StreamBuilder<Duration?>(
                        stream: _audioPlayer.durationStream,
                        builder: (context, durationSnapshot) {
                          final duration = durationSnapshot.data ?? Duration.zero;
                          return Column(
                            children: [
                              SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  thumbColor: Colors.yellow,
                                  activeTrackColor: Colors.yellow,
                                  inactiveTrackColor: Colors.grey[700],
                                  overlayColor: Colors.yellow.withAlpha(32),
                                  thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 8,
                                  ),
                                  trackHeight: 4,
                                ),
                                child: Slider(
                                  value: duration.inMilliseconds > 0
                                      ? position.inMilliseconds / duration.inMilliseconds
                                      : 0.0,
                                  onChanged: _isInitialized
                                      ? (value) {
                                          final newPosition = Duration(
                                            milliseconds: (value * duration.inMilliseconds).round(),
                                          );
                                          _audioPlayer.seek(newPosition);
                                        }
                                      : null,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _formatDuration(position),
                                      style: TextStyle(color: Colors.grey[400]),
                                    ),
                                    Text(
                                      _formatDuration(duration),
                                      style: TextStyle(color: Colors.grey[400]),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            
            // Controls
            Expanded(
              flex: 1,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    iconSize: 48,
                    icon: const Icon(Icons.skip_previous),
                    onPressed: () {
                      // Previous track functionality can be added here
                    },
                  ),
                  
                  StreamBuilder<PlayerState>(
                    stream: _audioPlayer.playerStateStream,
                    builder: (context, snapshot) {
                      final playerState = snapshot.data;
                      final processingState = playerState?.processingState;
                      final playing = playerState?.playing;

                      if (processingState == ProcessingState.loading ||
                          processingState == ProcessingState.buffering) {
                        return Container(
                          margin: const EdgeInsets.all(8.0),
                          width: 64.0,
                          height: 64.0,
                          child: const CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.yellow),
                          ),
                        );
                      } else if (playing != true) {
                        return IconButton(
                          iconSize: 80,
                          icon: const Icon(Icons.play_circle_filled, color: Colors.yellow),
                          onPressed: _isInitialized ? _audioPlayer.play : null,
                        );
                      } else if (processingState != ProcessingState.completed) {
                        return IconButton(
                          iconSize: 80,
                          icon: const Icon(Icons.pause_circle_filled, color: Colors.yellow),
                          onPressed: _audioPlayer.pause,
                        );
                      } else {
                        return IconButton(
                          iconSize: 80,
                          icon: const Icon(Icons.replay, color: Colors.yellow),
                          onPressed: () => _audioPlayer.seek(Duration.zero),
                        );
                      }
                    },
                  ),
                  
                  IconButton(
                    iconSize: 48,
                    icon: const Icon(Icons.skip_next),
                    onPressed: () {
                      // Next track functionality can be added here
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}