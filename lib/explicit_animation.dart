import 'package:flutter/material.dart';

void main() => runApp(const ExplicitAnimationApp());


class ExplicitAnimationApp extends StatelessWidget {
  const ExplicitAnimationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Explicit Animation Demo',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      home: const AnimatedSyncIcon(),
    );
  }
}


class AnimatedSyncIcon extends StatefulWidget {
  const AnimatedSyncIcon({super.key});

  @override
  State<AnimatedSyncIcon> createState() => _AnimatedSyncIconState();
}

class _AnimatedSyncIconState extends State<AnimatedSyncIcon> with TickerProviderStateMixin {
  late final AnimationController controller;
  bool isAnimating = true;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }
  @override
  void dispose() {
    // critical
    // text editing controller / animation controller / stream
    controller.dispose();
    super.dispose();
    // memory leak
  }

  void _toggleAnimation() {
    setState(() {
      isAnimating = !isAnimating;
      if (isAnimating) {
        controller.repeat();
      } else {
        controller.stop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animated Sync Icon'),
        backgroundColor: Colors.teal,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated sync icon
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.teal.withOpacity(0.1),
                borderRadius: BorderRadius.circular(100),
              ),
              child: RotationTransition(
                turns: controller,
                child: const Icon(
                  Icons.refresh,
                  size: 100,
                  color: Colors.teal,
                ),
              ),
            ),
            const SizedBox(height: 50),
            // Toggle button
            ElevatedButton.icon(
              onPressed: _toggleAnimation,
              icon: Icon(isAnimating ? Icons.pause : Icons.play_arrow),
              label: Text(isAnimating ? 'Pause Animation' : 'Start Animation'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                textStyle: const TextStyle(fontSize: 18),
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
