import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:work/Lp.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with TickerProviderStateMixin {
  bool _isLoading = true;

  late final AnimationController _pulseController;
  late final AnimationController _rotateController;
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
      lowerBound: 0.95,
      upperBound: 1.05,
    )..repeat(reverse: true);

    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _loadDataAndNavigate();
  }

  Future<void> _loadDataAndNavigate() async {
    await fetchData(); // Load data first

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (context) => Lp()), // Navigate when data is ready
      );
    }
  }

  Future<void> fetchData() async {
    await Future.delayed(const Duration(seconds: 4));
    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotateController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color pakistanGreen = const Color.fromARGB(255, 1, 87, 1);
    final Color softGreen = const Color(0xFF0BA360);
    final Color mint = const Color(0xFF2ECC71);

    return Scaffold(
      backgroundColor: const Color.fromARGB(218, 230, 248, 221),
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  mint.withOpacity(0.12),
                  softGreen.withOpacity(0.18),
                  const Color.fromARGB(255, 166, 238, 159),
                ],
              ),
            ),
          ),

          // Soft decorative circles
          Positioned(
            top: -80,
            left: -60,
            child: _blurCircle(180, mint.withOpacity(0.18)),
          ),
          Positioned(
            bottom: -90,
            right: -70,
            child: _blurCircle(220, softGreen.withOpacity(0.16)),
          ),

          // Content
          SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScaleTransition(
                    scale: _pulseController,
                    child: _buildLogo(pakistanGreen, mint),
                  ),
                  const SizedBox(height: 16),
                  _ShimmerTitle(
                    controller: _shimmerController,
                    text: 'Pakistan City Guide',
                    baseColor: pakistanGreen,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Explore • Navigate • Discover',
                    style: TextStyle(
                      color: Colors.black.withOpacity(1.0),
                      fontSize: 14,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (_isLoading)
                    _BouncingDotsLoader(color: pakistanGreen)
                  else
                    const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo(Color primary, Color accent) {
    return SizedBox(
      width: 160,
      height: 160,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer rotating white border ring
          AnimatedBuilder(
            animation: _rotateController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _rotateController.value * 2 * math.pi,
                child: child,
              );
            },
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: const Color.fromARGB(135, 65, 187, 17), width: 6),
              ),
            ),
          ),

          // Middle glow (green aura)
          Container(
            width: 130,
            height: 130,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: accent.withOpacity(0.35),
                  blurRadius: 28,
                  spreadRadius: 6,
                ),
              ],
              gradient: RadialGradient(
                colors: [Colors.white, accent.withOpacity(0.08)],
              ),
            ),
          ),

          // Core badge with Pakistan flag
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: primary.withOpacity(0.35),
                  blurRadius: 18,
                  spreadRadius: 2,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.network(
                "https://i5.walmartimages.com/seo/Round-Pakistani-Flag-Sticker-Decal-Self-Adhesive-Vinyl-Weatherproof-Made-in-USA-pakistan-pak-pk-circle_6d393b6d-b7b2-416b-a211-b40384eeabfe.cbf2e44e2471d1fc751223a9d33a3b6d.jpeg?odnHeight=768&odnWidth=768&odnBg=FFFFFF",
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blurCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: color, blurRadius: 80, spreadRadius: 10),
        ],
      ),
    );
  }
}

class _ShimmerTitle extends StatelessWidget {
  final AnimationController controller;
  final String text;
  final Color baseColor;

  const _ShimmerTitle({
    required this.controller,
    required this.text,
    required this.baseColor,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final double slide = controller.value * 2 - 0.5; // -0.5 .. 1.5
        return ShaderMask(
          shaderCallback: (rect) {
            return LinearGradient(
              begin: Alignment(-1 + slide, 0),
              end: Alignment(slide, 0),
              colors: [
                baseColor.withOpacity(0.4),
                baseColor,
                baseColor.withOpacity(0.4),
              ],
              stops: const [0.25, 0.5, 0.75],
            ).createShader(rect);
          },
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Color.fromARGB(255, 58, 216, 66),
              letterSpacing: 0.8,
            ),
          ),
        );
      },
    );
  }
}

class _BouncingDotsLoader extends StatefulWidget {
  final Color color;
  const _BouncingDotsLoader({required this.color});

  @override
  State<_BouncingDotsLoader> createState() => _BouncingDotsLoaderState();
}

class _BouncingDotsLoaderState extends State<_BouncingDotsLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (index) {
              final double t = (_controller.value + index * 0.15) % 1.0;
              final double dy = math.sin(t * 2 * math.pi);
              return Transform.translate(
                offset: Offset(0, -dy * 6),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: widget.color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: widget.color.withOpacity(0.35),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
