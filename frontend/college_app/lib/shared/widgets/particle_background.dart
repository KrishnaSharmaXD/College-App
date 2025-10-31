import 'dart:math';
import 'package:flutter/material.dart';

class ParticleBackground extends StatefulWidget {
  final int particles;
  const ParticleBackground({super.key, this.particles = 40});
  @override
  State<ParticleBackground> createState() => _ParticleBackgroundState();
}

class _ParticleBackgroundState extends State<ParticleBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_Particle> particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 24))
      ..repeat();
    final rand = Random();
    particles = List.generate(widget.particles, (i) => _Particle(rand));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _ParticlePainter(particles, _controller.value),
          child: Container(),
        );
      },
    );
  }
}

class _Particle {
  late double dx, dy, speed, radius, phase, amp;
  final Color color;

  _Particle(Random rand)
      : dx = rand.nextDouble(),
        dy = rand.nextDouble(),
        speed = 0.8 + rand.nextDouble() * 1.4,
        radius = 2.8 + rand.nextDouble() * 2.5,
        phase = rand.nextDouble() * 100,
        amp = 0.01 + rand.nextDouble() * 0.05,
        color = Colors.white.withOpacity(0.12 + rand.nextDouble() * 0.22);
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double t;
  _ParticlePainter(this.particles, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      // Give a floating, alive effect
      Offset pos = Offset(
        size.width * (p.dx + p.amp * sin(p.phase + t * p.speed * 6)),
        size.height * (p.dy + p.amp * cos(p.phase + t * p.speed * 4)),
      );
      final paint = Paint()..color = p.color;
      canvas.drawCircle(pos, p.radius, paint);
    }
  }
  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
