import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:agricredit/core/theme/app_theme.dart';
import 'package:agricredit/features/home/presentation/home_tab.dart';
import 'package:agricredit/features/farm/presentation/farm_tab.dart';
import 'package:agricredit/features/credit/presentation/credit_tab.dart';
import 'package:agricredit/features/profile/presentation/profile_tab.dart';
import 'package:agricredit/features/agent/presentation/voice_agent_screen.dart';
import 'package:agricredit/core/providers/home_navigation_provider.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> with TickerProviderStateMixin {
  final List<Widget> _tabs = const [
    HomeTab(),
    FarmTab(),
    SizedBox(), // placeholder for center FAB
    CreditTab(),
    ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(homeNavigationProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppTheme.background, // Ensure consistent background
        resizeToAvoidBottomInset: false, // Prevent resizing when keyboard opens (optional, but good for glass UI)
        body: Stack(
          fit: StackFit.expand,
          children: [
            // The main content (Tabs)
            _tabs[currentIndex],

            // Gradient overlay at bottom for better readability
            Positioned(
              left: 0, right: 0, bottom: 0,
              height: 120,
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.1),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Navigation Bar (Background & Icons)
            Positioned(
              left: 0, right: 0, bottom: 0,
              child: _GlassNavBar(
                currentIndex: currentIndex,
                onTabTap: (i) => ref.read(homeNavigationProvider.notifier).setIndex(i),
              ),
            ),

            // Floating 3D Mic Button (Popped Out)
            Positioned(
              bottom: MediaQuery.of(context).viewPadding.bottom + 35, // Adjust this to control how much it pops out
              left: 0, right: 0,
              child: Center(
                child: _CenterButton(
                  onTap: () => Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (_, __, ___) => const VoiceAgentScreen(),
                      transitionsBuilder: (_, a, __, child) => SlideTransition(
                        position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
                        child: child,
                      ),
                      transitionDuration: const Duration(milliseconds: 400),
                    ),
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

class _GlassNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabTap;

  const _GlassNavBar({
    required this.currentIndex,
    required this.onTabTap,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding + 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: 70,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.85), // Higher opacity for "normal" bar feel
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _NavIcon(icon: Icons.home_rounded, isActive: currentIndex == 0, onTap: () => onTabTap(0)),
                _NavIcon(icon: Icons.landscape_rounded, isActive: currentIndex == 1, onTap: () => onTabTap(1)),
                const SizedBox(width: 60), // Space for the popped-out button
                _NavIcon(icon: Icons.credit_score_rounded, isActive: currentIndex == 3, hasNotification: true, onTap: () => onTabTap(3)),
                _NavIcon(icon: Icons.person_rounded, isActive: currentIndex == 4, onTap: () => onTabTap(4)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final bool hasNotification;
  final VoidCallback onTap;

  const _NavIcon({
    required this.icon,
    required this.isActive,
    this.hasNotification = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 52,
        height: 68,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  child: Icon(
                    icon,
                    size: 26,
                    color: isActive
                        ? AppTheme.primaryGreen
                        : const Color(0xFF9E9E9E),
                  ),
                ),
                if (hasNotification)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            // Active dot indicator
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              width: isActive ? 5 : 0,
              height: isActive ? 5 : 0,
              decoration: const BoxDecoration(
                color: AppTheme.primaryGreen,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterButton extends StatefulWidget {
  final VoidCallback onTap;
  const _CenterButton({required this.onTap});

  @override
  State<_CenterButton> createState() => _CenterButtonState();
}

class _CenterButtonState extends State<_CenterButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _breathController;
  late Animation<double> _breathAnim;

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _breathAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
    );
    _breathController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _breathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _breathAnim,
        builder: (context, child) {
          final glow = 0.15 + (_breathAnim.value * 0.15);
          return Container(
            width: 64, // Larger size
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)], // Darker rich green
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                // Deep drop shadow for pop-out effect
                BoxShadow(
                  color: const Color(0xFF1B5E20).withValues(alpha: 0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                  spreadRadius: 2,
                ),
                // Inner highlight (top-left) for 3D bevel
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.2),
                  blurRadius: 2,
                  offset: const Offset(-2, -2),
                  spreadRadius: 0,
                  // properties like inset are not directly supported in standard Flutter BoxShadow, but we standard shading
                ),
              ],
              border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1.5),
            ),
            child: Stack(
              children: [
                // Inner gloss
                Positioned(
                  top: 0, left: 0, right: 0, height: 32,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter, end: Alignment.bottomCenter,
                        colors: [Colors.white.withValues(alpha: 0.15), Colors.transparent],
                      ),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                    ),
                  ),
                ),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [Colors.white.withValues(alpha: 0.2), Colors.transparent],
                        radius: 0.8,
                      ),
                    ),
                    child: const Icon(
                      Icons.mic_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
