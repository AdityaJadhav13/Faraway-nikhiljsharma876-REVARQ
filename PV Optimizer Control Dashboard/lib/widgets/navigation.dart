import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AppNavigation extends StatelessWidget {
  final String activeScreen;
  final Function(String) setActiveScreen;

  const AppNavigation({
    super.key,
    required this.activeScreen,
    required this.setActiveScreen,
  });

  @override
  Widget build(BuildContext context) {
    final navItems = [
      _NavItem('home', 'Overview', Icons.home_outlined),
      _NavItem('array', 'Live Array', Icons.grid_3x3),
      _NavItem('predictive', 'Predictive', Icons.psychology_outlined),
      _NavItem('health', 'Health', Icons.monitor_heart_outlined),
      _NavItem('system', 'System', Icons.shield_outlined),
      _NavItem('registry', 'Panels', Icons.storage_outlined),
    ];

    final isWide = MediaQuery.of(context).size.width >= 768;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.slate200)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: isWide ? 24 : 12),
          child: SizedBox(
            height: isWide ? 64 : 52,
            child: Row(
              children: [
                // Logo
                Container(
                  width: isWide ? 32 : 28,
                  height: isWide ? 32 : 28,
                  decoration: BoxDecoration(
                    color: AppColors.green600,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.grid_3x3,
                    size: isWide ? 20 : 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 10),
                // Title - simplified on mobile
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Solar Intelligence',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.slate900,
                          fontSize: isWide ? 15 : 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (isWide)
                        const Text(
                          'Dynamic Topology Control System',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.slate500,
                          ),
                        ),
                    ],
                  ),
                ),
                // Navigation items - only on wide screens, scrollable to prevent overflow
                if (isWide)
                  Flexible(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ...navItems.map((item) {
                            final isActive = activeScreen == item.id;
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              child: InkWell(
                                onTap: () => setActiveScreen(item.id),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? AppColors.green50
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        item.icon,
                                        size: 16,
                                        color: isActive
                                            ? AppColors.green700
                                            : AppColors.slate600,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        item.label,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: isActive
                                              ? AppColors.green700
                                              : AppColors.slate600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                          const SizedBox(width: 8),
                          // Extra buttons
                          InkWell(
                            onTap: () => setActiveScreen('design'),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: activeScreen == 'design'
                                    ? AppColors.purple100
                                    : AppColors.slate100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Design System',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: activeScreen == 'design'
                                      ? AppColors.purple700
                                      : AppColors.slate600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          InkWell(
                            onTap: () => setActiveScreen('ia'),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: activeScreen == 'ia'
                                    ? AppColors.blue100
                                    : AppColors.slate100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Info Arch',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: activeScreen == 'ia'
                                      ? AppColors.blue700
                                      : AppColors.slate600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final String id;
  final String label;
  final IconData icon;
  _NavItem(this.id, this.label, this.icon);
}
