// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GetBuilder<SplashController>(
      init: SplashController(),
      builder: (_) {
        return Scaffold(
          body: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.0, -0.3),
                    radius: 1.5,
                    colors: [
                      colorScheme.primary.withOpacity(0.6),
                      colorScheme.primary,
                      colorScheme.background,
                    ],
                    stops: const [0.0, 0.6, 1.0],
                  ),
                ),
              ),
              
              ..._buildBackgroundShapes(context),
              
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 2),
                  _buildLogoSection(context),
                  const SizedBox(height: 24),
                  _buildTitleSection(context),
                  const Spacer(flex: 3),
                  _buildBottomSection(context),
                  const SizedBox(height: 32),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildBackgroundShapes(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return [
      Positioned(
        top: -100,
        left: -100,
        child: Container(
          width: 300,
          height: 300,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                colorScheme.secondary.withOpacity(0.15),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
      
      Positioned(
        top: -50,
        right: -50,
        child: Container(
          width: 250,
          height: 250,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                colorScheme.tertiary.withOpacity(0.1),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
      
      Positioned(
        bottom: -80,
        left: -80,
        child: Container(
          width: 350,
          height: 350,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                colorScheme.primary.withOpacity(0.12),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
      
      Positioned(
        bottom: -30,
        right: -30,
        child: Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                colorScheme.secondary.withOpacity(0.08),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
      
      Positioned(
        top: MediaQuery.of(context).size.height * 0.35,
        right: -80,
        child: Container(
          width: 280,
          height: 280,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                colorScheme.tertiary.withOpacity(0.07),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    ];
  }

  Widget _buildLogoSection(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return TweenAnimationBuilder(
      duration: const Duration(milliseconds: 1400),
      tween: Tween<double>(begin: 0.8, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, double scale, child) {
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  colorScheme.surface.withOpacity(0.25),
                  colorScheme.surface.withOpacity(0.08),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.primary.withOpacity(0.3),
                  blurRadius: 40,
                  spreadRadius: 10,
                  offset: const Offset(0, 10),
                ),
              ],
              border: Border.all(
                color: colorScheme.surface.withOpacity(0.15),
                width: 1.5,
              ),
            ),
            child: ClipOval(
              child: Image.asset(
                "assets/focus_fit_logo.png",
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: colorScheme.primary.withOpacity(0.3),
                    child: Icon(
                      Icons.verified_outlined,
                      color: colorScheme.onPrimary,
                      size: 48,
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTitleSection(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colorScheme.onBackground,
              colorScheme.secondary,
            ],
          ).createShader(bounds),
          child: TweenAnimationBuilder(
            duration: const Duration(milliseconds: 1600),
            tween: Tween<double>(begin: 0.0, end: 1.0),
            curve: Curves.easeOutCubic,
            builder: (context, double opacity, child) {
              return Opacity(
                opacity: opacity,
                child: Transform.translate(
                  offset: Offset(0, 30 * (1 - opacity)),
                  child: Text(
                    "FocusFit",
                    style: GoogleFonts.inter(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                      height: 1.2,
                      color: colorScheme.onBackground,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        
        const SizedBox(height: 8),
        
        // Subtitle
        TweenAnimationBuilder(
          duration: const Duration(milliseconds: 1700),
          tween: Tween<double>(begin: 0.0, end: 1.0),
          curve: Curves.easeOutCubic,
          builder: (context, double opacity, child) {
            return Opacity(
              opacity: opacity,
              child: Transform.translate(
                offset: Offset(0, 20 * (1 - opacity)),
                child: Text(
                  "Smart Desk Companion",
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: colorScheme.onSurface.withOpacity(0.7),
                    letterSpacing: 0.8,
                    height: 1.4,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBottomSection(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return TweenAnimationBuilder(
      duration: const Duration(milliseconds: 1800),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, double opacity, child) {
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - opacity)),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surface.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: colorScheme.surface.withOpacity(0.08),
                      width: 0.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildTagItem(context, "Posture"),
                      _buildSeparator(context),
                      _buildTagItem(context, "Productivity"),
                      _buildSeparator(context),
                      _buildTagItem(context, "Eye Care"),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _buildLoadingIndicator(context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTagItem(BuildContext context, String text) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: colorScheme.onBackground.withOpacity(0.6),
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _buildSeparator(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      width: 3,
      height: 3,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colorScheme.onBackground.withOpacity(0.3),
      ),
    );
  }

  Widget _buildLoadingIndicator(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return SizedBox(
      height: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ...List.generate(3, (index) {
            return TweenAnimationBuilder(
              duration: const Duration(milliseconds: 1200),
              tween: Tween<double>(begin: 0.3, end: 1.0),
              curve: Curves.easeInOut,
              builder: (context, double value, child) {
                return Transform.scale(
                  scale: 0.3 + (value * 0.7),
                  child: Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colorScheme.onBackground.withOpacity(
                        0.4 + (value * 0.4)
                      ),
                    ),
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }
}