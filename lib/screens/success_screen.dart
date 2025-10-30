import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:animated_text_kit/animated_text_kit.dart';

class SuccessScreen extends StatefulWidget {
  final String userName;
  final int avatarIndex;
  final Map<String, bool> badges;

  const SuccessScreen({super.key, required this.userName, required this.avatarIndex, required this.badges});

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen> {
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 8));
    // small initial burst
    Future.delayed(const Duration(milliseconds: 250), () => _confettiController.play());
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  IconData _avatarIcon(int idx) {
    switch (idx) {
      case 0:
        return Icons.engineering;
      case 1:
        return Icons.face_retouching_natural;
      case 2:
        return Icons.travel_explore;
      case 3:
        return Icons.star;
      default:
        return Icons.local_florist;
    }
  }

  @override
  Widget build(BuildContext context) {
    final avatarIcon = _avatarIcon(widget.avatarIndex);

    return Scaffold(
      backgroundColor: Colors.deepPurple[50],
      body: Stack(
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [Colors.deepPurple, Colors.purple, Colors.blue, Colors.green, Colors.orange],
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(seconds: 1),
                    curve: Curves.elasticOut,
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(color: Colors.deepPurple, shape: BoxShape.circle, boxShadow: [
                      BoxShadow(color: Colors.deepPurple.withOpacity(0.4), blurRadius: 20, spreadRadius: 4)
                    ]),
                    child: CircleAvatar(
                      backgroundColor: Colors.transparent,
                      child: Icon(avatarIcon, color: Colors.white, size: 54),
                    ),
                  ),
                  const SizedBox(height: 30),
                  AnimatedTextKit(
                    animatedTexts: [
                      TypewriterAnimatedText(
                        'Welcome, ${widget.userName}! 🎉',
                        textStyle: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                        speed: const Duration(milliseconds: 80),
                      ),
                    ],
                    totalRepeatCount: 1,
                  ),
                  const SizedBox(height: 12),
                  const Text('Your adventure begins now!', style: TextStyle(fontSize: 16, color: Colors.grey)),
                  const SizedBox(height: 28),

                  // Badges
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: widget.badges.entries.map((e) {
                      final got = e.value;
                      return Chip(
                        avatar: CircleAvatar(
                          backgroundColor: got ? Colors.deepPurple : Colors.grey[300],
                          child: Icon(got ? Icons.check : Icons.close, color: Colors.white, size: 18),
                        ),
                        label: Text(e.key, style: TextStyle(color: got ? Colors.black : Colors.grey[600])),
                        backgroundColor: got ? Colors.amber[100] : Colors.grey[200],
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => _confettiController.play(),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                    child: const Text('More Celebration!', style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                    child: const Text('Return to Welcome'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
