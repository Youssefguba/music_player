import 'package:flutter/material.dart';

void main() => runApp(const SpotifyApp());

class SpotifyApp extends StatelessWidget {
  const SpotifyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Spotify',
      theme: ThemeData.dark(useMaterial3: true),
      home: const MiniPlayer(),
    );
  }
}

class MiniPlayer extends StatefulWidget {
  const MiniPlayer({super.key});
  @override
  State<MiniPlayer> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends State<MiniPlayer> {
  bool _isPlaying = false;
  bool _showLyrics = false;
  bool _showTrackA = true;
  double _progress = 0.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Spotify')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _albumCard(),

            const SizedBox(height: 24),

            _ProgressBar(progress: _progress),

            const SizedBox(height: 16),

            _controllers(),

            const SizedBox(height: 8),

            TextButton.icon(
              onPressed: () => setState(() => _showLyrics = !_showLyrics),
              icon: const Icon(Icons.lyrics_outlined),
              label: const Text('Lyrics / Info'),
            ),

            if (_showLyrics)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF181A1F),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('Sample lyrics…'),
              ),
          ],
        ),
      ),
    );
  }

  Row _controllers() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: () => setState(() => _showTrackA = !_showTrackA),
          icon: const Icon(Icons.skip_previous_rounded),
        ),
        const SizedBox(width: 16),
        ElevatedButton.icon(
          onPressed: () {
            setState(() {
              _isPlaying = !_isPlaying;
              _progress = _isPlaying ? 1.0 : 0.0;
            });
          },
          icon: Icon(_isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
          label: Text(_isPlaying ? 'Pause' : 'Play'),
        ),
        const SizedBox(width: 16),
        IconButton(
          onPressed: () => setState(() => _showTrackA = !_showTrackA),
          icon: const Icon(Icons.skip_next_rounded),
        ),
      ],
    );
  }

  Widget _albumCard() {
    return Container(
      width: double.infinity,
      height: 260,
      decoration: BoxDecoration(
        color: const Color(0xFF2B1E2E),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(18),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: _Disc(size: 120),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child:
                _showTrackA
                    ? const _TrackInfo(title: 'Midnight City', artist: 'M83')
                    : const _TrackInfo(
                      title: 'Everything In Its Right Place',
                      artist: 'Radiohead',
                    ),
          ),
        ],
      ),
    );
  }
}

class _TrackInfo extends StatelessWidget {
  final String title;
  final String artist;
  const _TrackInfo({required this.title, required this.artist});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(artist, style: TextStyle(color: Colors.white.withOpacity(0.7))),
        ],
      ),
    );
  }
}

class _Disc extends StatelessWidget {
  final double size;
  const _Disc({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          stops: [0.0, 0.2, 0.21, 1.0],
          colors: [Colors.black54, Colors.black, Colors.black87, Colors.black],
        ),
        boxShadow: [BoxShadow(blurRadius: 16, spreadRadius: -4)],
      ),
      child: Center(
        child: Container(
          height: size * 0.26,
          width: size * 0.26,
          decoration: const BoxDecoration(
            color: Color(0xFFB0BEC5),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.music_note_outlined, color: Colors.black),
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final double progress; // 0..1
  const _ProgressBar({required this.progress});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: LinearProgressIndicator(value: progress, minHeight: 10),
    );
  }
}
