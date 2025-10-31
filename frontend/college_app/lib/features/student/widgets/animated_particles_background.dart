import 'package:flutter/material.dart';
import 'dart:math';
import '../../../core/theme/colors.dart';

class AnimatedParticlesBackground extends StatefulWidget {
  const AnimatedParticlesBackground({super.key});
  @override
  State createState() => _AnimatedParticlesBackgroundState();
}

class _AnimatedParticlesBackgroundState extends State<AnimatedParticlesBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Particle> _particles = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();
    _generateParticles();
    _controller.addListener(() => setState(() {}));
  }

  void _generateParticles() {
    final random = Random();
    for (int i = 0; i < 30; i++) {
      _particles.add(Particle(
        x: random.nextDouble(),
        y: random.nextDouble(),
        size: random.nextDouble() * 4 + 2,
        speed: random.nextDouble() * 0.5 + 0.2,
        color: [AppColors.aqua, AppColors.blue, AppColors.purple, AppColors.collegeRed][random.nextInt(4)].withOpacity(0.3),
      ));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.background, const Color(0xFFE8F5E9)],
        ),
      ),
      child: CustomPaint(
        size: size,
        painter: ParticlePainter(_particles, _controller.value),
      ),
    );
  }
}

class Particle {
  double x, y, size, speed;
  Color color;
  Particle({required this.x, required this.y, required this.size, required this.speed, required this.color});
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double animationValue;
  ParticlePainter(this.particles, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      final newY = (particle.y + (animationValue * particle.speed)) % 1.0;
      final paint = Paint()..color = particle.color;
      canvas.drawCircle(Offset(particle.x * size.width, newY * size.height), particle.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
