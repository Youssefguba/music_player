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

class _MiniPlayerState extends State<MiniPlayer> with TickerProviderStateMixin {
  bool _isPlaying = false; // used in later steps
  bool _showLyrics = false; // used in later steps
  bool _showTrackA = true; // used in later steps
  double _progressTarget = 0.0;

  late final AnimationController _spinningController;
  late final AnimationController _bouncingController;
  late final Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();

    _spinningController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 7000),
    )..addStatusListener((status) {
      if (status == AnimationStatus.completed && _isPlaying) {
        _spinningController.repeat();
      }
    });

    _bouncingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _bounceAnimation = Tween<double>(
      begin: 0.5,
      end: 1.2,
    ).chain(CurveTween(curve: Curves.easeOut)).animate(_bouncingController);
  }

  @override
  void dispose() {
    // Memory Leak
    _spinningController.dispose();
    _bouncingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Spotify')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Album card (static for now)
            _albumCard(),

            const SizedBox(height: 24),

            // Progress bar placeholder
            // In Between ( Begin , End )
            TweenAnimationBuilder<double>(
              duration:
                  _isPlaying
                      ? const Duration(seconds: 5)
                      : const Duration(milliseconds: 600),
              tween: Tween(begin: 0.0, end: _progressTarget),
              curve: Curves.linear,
              onEnd: () {
                if (_isPlaying && _progressTarget == 1.0) {
                  setState(() {
                    _showTrackA = !_showTrackA; // next track
                    _progressTarget = 0.0; // reset bar
                  });
                }
              },
              // child: const _ProgressBar(progress: 1.0),
              builder: (context, value, child) {
                return _ProgressBar(progress: value);
                // return child!;
              },
            ),

            const SizedBox(height: 16),

            // Controls (static)
            _controllers(),

            const SizedBox(height: 8),

            // Lyrics (hidden for now)
            TextButton.icon(
              onPressed: () => setState(() => _showLyrics = !_showLyrics),
              icon: const Icon(Icons.lyrics_outlined),
              label: const Text('Lyrics / Info'),
            ),

            AnimatedOpacity(
              opacity: _showLyrics ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              child: IgnorePointer(
                ignoring: !_showLyrics,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF181A1F),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Sample lyrics…\n\nImplicit animations used so far:\n'
                    '- AnimatedContainer (size, radius, color)\n'
                    '- AnimatedCrossFade (metadata)\n'
                    '- AnimatedOpacity (panel)',
                  ),
                ),
              ),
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
        ScaleTransition(
          scale: _bounceAnimation,
          child: ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _isPlaying = !_isPlaying;
                // _progressTarget = _isPlaying ? 1.0 : 0.0;

                if (_isPlaying) {
                  _spinningController.repeat(); // start spinning
                  _progressTarget = 1.0;
                } else {
                  _spinningController.stop(); // stop spinning
                  _progressTarget = 0.0;
                }

                _bouncingController.forward(from: 0);
              });
            },
            icon: Icon(
              _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            ),
            label: Text(_isPlaying ? 'Pause' : 'Play'),
          ),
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
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      width: double.infinity,
      height: _isPlaying ? 300 : 220,
      curve: Curves.linear,
      decoration: BoxDecoration(
        color: _isPlaying ? Colors.deepPurple : const Color(0xFF2B1E2E),
        borderRadius: BorderRadius.circular(_isPlaying ? 28 : 16),
      ),
      padding: const EdgeInsets.all(18),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: RotationTransition(
              turns: Tween<double>(
                begin: 0,
                end: 1,
              ).animate(_spinningController),
              child: _Disc(size: 120),
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: AnimatedCrossFade(
              duration: const Duration(milliseconds: 400),
              firstChild: const _TrackInfo(
                title: 'Midnight City',
                artist: 'M83',
              ),
              secondChild: const _TrackInfo(
                title: 'Everything In Its Right Place',
                artist: 'Radiohead',
              ),
              crossFadeState:
                  _showTrackA
                      ? CrossFadeState.showFirst
                      : CrossFadeState.showSecond,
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
