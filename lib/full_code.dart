import 'package:flutter/material.dart';

void main() => runApp(const SpinifyApp());

class SpinifyApp extends StatelessWidget {
  const SpinifyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spinify',
      debugShowCheckedModeBanner: false,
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
  bool _isPlaying = false;
  bool _showLyrics = false;
  bool _showTrackA = true;

  // Explicit: controller + vsync
  late final AnimationController _spinCtrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..addStatusListener((status) {
    // keep it spinning while playing
    if (status == AnimationStatus.completed && _isPlaying) _spinCtrl.repeat();
  });

  // Explicit: bounce for play
  late final AnimationController _bounceCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
  );

  late final Animation<double> _bounce = Tween<double>(
    begin: 1.0,
    end: 1.12,
  ).chain(CurveTween(curve: Curves.easeOut)).animate(_bounceCtrl);

  // Tween progress (0 → 1)
  double _progressTarget = 0.0;

  @override
  void dispose() {
    _spinCtrl.dispose();
    _bounceCtrl.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() {
      _isPlaying = !_isPlaying;

      if (_isPlaying) {
        _spinCtrl.repeat();
        _progressTarget = 1.0; // drive progress tween

        _bounceCtrl
          ..forward(from: 0)
          ..reverse();
      } else {
        _spinCtrl.stop();

        _bounceCtrl
          ..forward(from: 0)
          ..reverse();
      }
    });
  }

  void _nextTrack() {
    setState(() {
      _showTrackA = !_showTrackA; // Implicit crossfade
      _progressTarget = 0.0; // reset progress
    });
  }

  @override
  Widget build(BuildContext context) {
    final trackA = ('Midnight City', 'M83');
    final trackB = ('Everything In Its Right Place', 'Radiohead');
    final current = _showTrackA ? trackA : trackB;

    final cardSize = _isPlaying ? 260.0 : 220.0; // Implicit: size change
    final radius = _isPlaying ? 28.0 : 16.0; // Implicit: radius change
    final color =
        _isPlaying ? const Color(0xFF20263B) : const Color(0xFF2B1E2E);

    return Scaffold(
      appBar: AppBar(title: const Text('Spinify – Mini Player')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
              height: cardSize,
              width: double.infinity,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(radius),
              ),
              padding: const EdgeInsets.all(18),
              child: Stack(
                children: [
                  // Explicit: RotationTransition for spinning “disc”
                  Align(
                    alignment: Alignment.centerLeft,
                    child: RotationTransition(
                      turns: Tween<double>(begin: 0, end: 1).animate(_spinCtrl),
                      child: _Disc(size: _isPlaying ? 140 : 120),
                    ),
                  ),
                  // Implicit: Crossfade track metadata
                  Align(
                    alignment: Alignment.bottomRight,
                    child: AnimatedCrossFade(
                      duration: const Duration(milliseconds: 400),
                      firstChild: _TrackInfo(
                        title: trackA.$1,
                        artist: trackA.$2,
                      ),
                      secondChild: _TrackInfo(
                        title: trackB.$1,
                        artist: trackB.$2,
                      ),
                      crossFadeState:
                          _showTrackA
                              ? CrossFadeState.showFirst
                              : CrossFadeState.showSecond,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // TweenAnimationBuilder for progress
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: _progressTarget),
              duration: _isPlaying
                      ? const Duration(seconds: 30)
                      : const Duration(milliseconds: 600),
              curve: Curves.linear,
              builder: (context, value, _) {
                return _ProgressBar(progress: value);
              },
              onEnd: () {
                if (_isPlaying && _progressTarget == 1.0) _nextTrack();
              },
            ),

            const SizedBox(height: 16),

            // Controls with explicit transitions
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _nextTrack,
                  icon: const Icon(Icons.skip_previous_rounded),
                ),
                const SizedBox(width: 16),
                ScaleTransition(
                  scale: _bounce,
                  child: ElevatedButton.icon(
                    onPressed: _togglePlay,
                    icon: Icon(
                      _isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    label: Text(_isPlaying ? 'Pause' : 'Play'),
                  ),
                ),
                const SizedBox(width: 16),
                IconButton(
                  onPressed: _nextTrack,
                  icon: const Icon(Icons.skip_next_rounded),
                ),
              ],
            ),

            const SizedBox(height: 8),

            TextButton.icon(
              onPressed: () => setState(() => _showLyrics = !_showLyrics),
              icon: const Icon(Icons.lyrics_outlined),
              label: const Text('Lyrics / Info'),
            ),

            // Implicit: AnimatedOpacity for extra panel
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
                    'Sample lyrics…\n\nUsing AnimatedContainer, AnimatedCrossFade, '
                    'AnimatedOpacity for implicit; TweenAnimationBuilder for progress; '
                    'RotationTransition & ScaleTransition driven by AnimationController.',
                  ),
                ),
              ),
            ),
          ],
        ),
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
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          stops: [0.0, 0.2, 0.21, 1.0],
          colors: [Colors.black54, Colors.black, Colors.black87, Colors.black],
        ),
        boxShadow: const [BoxShadow(blurRadius: 16, spreadRadius: -4)],
      ),
      child: Center(
        child: Container(
          height: size * 0.26,
          width: size * 0.26,
          decoration: const BoxDecoration(
            color: Color(0xFFB0BEC5),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.person_2, color: Colors.black),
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
