import 'package:flutter/material.dart';

void main() => runApp(const ImplicitAnimation());

class ImplicitAnimation extends StatelessWidget {
  const ImplicitAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Animated Container Demo',
      theme: ThemeData(
        primarySwatch: Colors.purple,
        useMaterial3: true,
      ),
      home: const AnimatedContainerDemo(),
    );
  }
}

class AnimatedContainerDemo extends StatefulWidget {
  const AnimatedContainerDemo({super.key});

  @override
  State<AnimatedContainerDemo> createState() => _AnimatedContainerDemoState();
}

class _AnimatedContainerDemoState extends State<AnimatedContainerDemo> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animated Container Demo'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // AnimatedContainer — Implicit Animation
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              curve: Curves.decelerate,
              width: _isExpanded ? 300 : 150,
              height: _isExpanded ? 300 : 150,
              decoration: BoxDecoration(
                color: _isExpanded ? Colors.purple : Colors.purple.shade100,
                borderRadius: BorderRadius.circular(_isExpanded ? 50 : 12),
              ),
              child: Center(
                child: Text(
                  _isExpanded ? 'Expanded!' : 'Tap me!',
                  style: TextStyle(
                    fontSize: _isExpanded ? 22 : 16,
                    fontWeight: FontWeight.bold,
                    color: _isExpanded ? Colors.white : Colors.purple,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              child: Text(_isExpanded ? 'Collapse' : 'Expand'),
            ),
          ],
        ),
      ),
    );
  }
}