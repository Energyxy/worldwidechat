import 'package:flutter/material.dart';
import 'Screens/dms_page.dart';
import 'Screens/global_hub_page.dart';
import 'Screens/profile_overlay.dart';
import 'Screens/settings_page.dart';
import 'Theme/app_theme.dart';
import 'Widgets/glass_container.dart';
import 'Widgets/wii_button.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with SingleTickerProviderStateMixin {
  int _idx = 0;
  late AnimationController _profileController;
  late Animation<Offset> _profileSlideAnimation;
  late Animation<double> _mainScaleAnimation;

  final _pages = [
    const GlobalHubPage(),
    const DmsPage(),
    // Profile is now an overlay
    const SettingsPage(),
  ];

  @override
  void initState() {
    super.initState();
    _profileController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    
    _profileSlideAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _profileController,
      curve: Curves.easeOutBack,
    ));

    _mainScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.9,
    ).animate(CurvedAnimation(
      parent: _profileController,
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  void dispose() {
    _profileController.dispose();
    super.dispose();
  }

  void _toggleProfile() {
    if (_profileController.isCompleted) {
      _profileController.reverse();
    } else {
      _profileController.forward();
    }
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    // Swipe left to open profile
    if (details.primaryDelta! < -10) {
      _profileController.forward();
    }
    // Swipe right to close profile
    if (details.primaryDelta! > 10) {
      _profileController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onHorizontalDragUpdate: _onHorizontalDragUpdate,
        child: Stack(
          children: [
            // Background
            Container(
              decoration: const BoxDecoration(
                gradient: AppTheme.backgroundGradient,
              ),
            ),
            
            // Main Content
            ScaleTransition(
              scale: _mainScaleAnimation,
              child: Stack(
                children: [
                  _pages[_idx],
                  
                  // Custom Bottom Navigation
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: GlassContainer(
                        blur: 20,
                        opacity: 0.1,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        borderRadius: BorderRadius.circular(50),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _NavButton(
                              icon: Icons.public,
                              label: 'Hub',
                              isSelected: _idx == 0,
                              onTap: () => setState(() => _idx = 0),
                            ),
                            const SizedBox(width: 8),
                            _NavButton(
                              icon: Icons.chat_bubble_outline,
                              label: 'DMs',
                              isSelected: _idx == 1,
                              onTap: () => setState(() => _idx = 1),
                            ),
                            const SizedBox(width: 8),
                            _NavButton(
                              icon: Icons.settings_outlined,
                              label: 'Settings',
                              isSelected: _idx == 2,
                              onTap: () => setState(() => _idx = 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Profile Overlay
            SlideTransition(
              position: _profileSlideAnimation,
              child: const ProfileOverlay(),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return WiiButton(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(40),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.white70,
              size: 24,
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
