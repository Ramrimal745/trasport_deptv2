import 'dart:math';

import 'package:flutter/material.dart';

class AnimatedGreetingCard extends StatefulWidget {
  final String greeting;
  final String userId;
  final Duration duration; // controls speed
  const AnimatedGreetingCard({
    Key? key,
    required this.greeting,
    required this.userId,
    this.duration = const Duration(seconds: 4),
  }) : super(key: key);

  @override
  _AnimatedGreetingCardState createState() => _AnimatedGreetingCardState();
}

class _AnimatedGreetingCardState extends State<AnimatedGreetingCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _animationA;
  late final Animation<Offset> _animationB;

  @override
  void initState() {
    super.initState();

    // controller will drive both animations; repeat(reverse: true) for back-and-forth
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat(reverse: true);

    // greeting moves from left to right and back
    _animationA = Tween<Offset>(
      begin: const Offset(-0.25, 0),
      end: const Offset(0.25, 0),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // userId moves a bit more (gives slight parallax effect)
    _animationB = Tween<Offset>(
      begin: const Offset(-0.45, 0),
      end: const Offset(0.45, 0),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 20,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
          ),
          // ClipRect prevents text from drawing outside the rounded container while animating
          child: ClipRect(
            child: SizedBox(
              width: 260, // adjust width as per your layout
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SlideTransition(
                    position: _animationA,
                    child: Text(
                      "${widget.greeting}, ",
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: SlideTransition(
                      position: _animationB,
                      child: Text(
                        widget.userId.isNotEmpty ? widget.userId : "-",
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.teal,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
class ScoreFlipText extends StatelessWidget {
  final int score;

  const ScoreFlipText({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      transitionBuilder: (child, animation) {
        final flip = Tween(begin: pi, end: 0.0).animate(animation);
        return AnimatedBuilder(
          animation: flip,
          child: child,
          builder: (context, child) {
            final isUnder = (ValueKey(score) != child?.key);
            final tilt = (flip.value > pi / 2) ? pi - flip.value : flip.value;

            return Transform(
              transform: Matrix4.rotationX(tilt),
              alignment: Alignment.center,
              child: child,
            );
          },
        );
      },
      child: Text(
        "$score",
        key: ValueKey(score),
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Colors.teal,
        ),
      ),
    );
  }
}


class IntroRollingNumber extends StatefulWidget {
  final String number;
  final TextStyle textStyle;
  final int ?seconds;// FULL dynamic style

  const IntroRollingNumber({
    super.key,
    required this.number,
    required this.textStyle,
    this.seconds,
  });

  @override
  State<IntroRollingNumber> createState() => _IntroRollingNumberState();
}

class _IntroRollingNumberState extends State<IntroRollingNumber>
    with SingleTickerProviderStateMixin {

  late final AnimationController controller;
  late final Animation<double> animation;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration:   Duration(milliseconds: widget.seconds??1500),
    );

    animation = Tween<double>(begin: -15, end: 0)
        .animate(CurvedAnimation(parent: controller, curve: Curves.easeOut));

    controller.forward(); // run intro animation once
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, animation.value),
          child: child,
        );
      },
      child: Center(
        child: Text(
          widget.number,
          style: widget.textStyle,   // dynamic style applied here
        ),
      ),
    );
  }
}

