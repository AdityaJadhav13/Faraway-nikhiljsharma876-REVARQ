import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/logger.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'providers/system_provider.dart';
import 'services/esp_html_service.dart';

// ── New architecture screens ──────────────────────────────────────────────────
import 'screens/splash_screen.dart';
import 'screens/monitoring_screen.dart';
import 'screens/ai_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/settings_screen.dart';

// ── Legacy screens (preserved, no functionality removed) ──────────────────────
import 'screens/home_screen.dart';
import 'screens/live_array_screen.dart';
import 'screens/predictive_intelligence_screen.dart';
import 'screens/health_maintenance_screen.dart';
import 'screens/system_reliability_screen.dart';
import 'screens/panels_registry_screen.dart';
import 'screens/design_system_screen.dart';
import 'screens/information_architecture_screen.dart';

// ── Widgets ───────────────────────────────────────────────────────────────────
import 'widgets/navigation.dart';

void main() {
  // ── Catch Flutter framework errors ─────────────────────────────────────────
  FlutterError.onError = (FlutterErrorDetails details) {
    AppLogger.error(
      'FlutterError',
      details.exceptionAsString(),
      stack: details.stack,
    );
    // Only rethrow in debug — release mode should stay alive.
    if (details.library != 'rendering library') {
      FlutterError.presentError(details);
    }
  };

  // ── Catch all other async errors with a safe Zone ──────────────────────────
  runZonedGuarded(
    () => runApp(
      ChangeNotifierProvider(
        create: (_) => SystemProvider(
          service: EspHtmlService(baseUrl: AppConstants.apiBaseUrl),
        ),
        child: const SolarIntelligenceApp(),
      ),
    ),
    (error, stack) {
      AppLogger.error('ZonedGuard', 'Uncaught error: $error', stack: stack);
      // App remains alive — provider recovers automatically.
    },
  );
}

class SolarIntelligenceApp extends StatelessWidget {
  const SolarIntelligenceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      debugShowCheckedModeBanner: false,
      // Global error widget — shown only if the widget tree itself collapses.
      builder: (ctx, child) {
        ErrorWidget.builder = (FlutterErrorDetails details) =>
            _FatalErrorWidget(message: details.exceptionAsString());
        return child ?? const SizedBox.shrink();
      },
      home: const _Root(),
    );
  }
}

/// Fallback widget rendered when a widget subtree throws a build error.
/// Shows a recoverable banner rather than the default red crash screen.
class _FatalErrorWidget extends StatelessWidget {
  final String message;
  const _FatalErrorWidget({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0A0F1A),
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Color(0xFFF87171)),
          const SizedBox(height: 16),
          const Text(
            'Render Error',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFFCBD5E1),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: () {
              // Force a hot-reload-like recovery by navigating to root.
              Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const _Root()),
                (_) => false,
              );
            },
            child: const Text(
              'Restart UI',
              style: TextStyle(color: Color(0xFF00FF88)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Handles splash → app transition.
class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  bool _showSplash = true;

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return SplashScreen(
        onComplete: () => setState(() => _showSplash = false),
      );
    }
    return const AppShell();
  }
}

// ── App Shell ──────────────────────────────────────────────────────────────────

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  String _activeScreen = 'home';

  void _setActiveScreen(String screen) =>
      setState(() => _activeScreen = screen);

  Widget _buildScreen() {
    switch (_activeScreen) {
      case 'home':
        return HomeScreen(setActiveScreen: _setActiveScreen);
      case 'array':
        return const LiveArrayScreen();
      case 'predictive':
        return const PredictiveIntelligenceScreen();
      case 'health':
        return const HealthMaintenanceScreen();
      case 'system':
        return const SystemReliabilityScreen();
      case 'registry':
        return const PanelsRegistryScreen();
      case 'design':
        return const DesignSystemScreen();
      case 'ia':
        return const InformationArchitectureScreen();
      case 'monitoring':
        return const MonitoringScreen();
      case 'ai':
        return const AiScreen();
      case 'analytics':
        return const AnalyticsScreen();
      case 'settings':
        return const SettingsScreen();
      default:
        return HomeScreen(setActiveScreen: _setActiveScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide =
        MediaQuery.of(context).size.width >= AppConstants.mobileBreakpoint;

    return Scaffold(
      body: Column(
        children: [
          AppNavigation(
            activeScreen: _activeScreen,
            setActiveScreen: _setActiveScreen,
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 24 : 12,
                vertical: isWide ? 16 : 8,
              ),
              child: _buildScreen(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: isWide ? null : _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    final items = [
      _NavItem('home', Icons.home_outlined, 'Home'),
      _NavItem('array', Icons.grid_3x3, 'Array'),
      _NavItem('monitoring', Icons.bolt_outlined, 'Monitor'),
      _NavItem('ai', Icons.psychology_outlined, 'AI'),
      _NavItem('more', Icons.more_horiz, 'More'),
    ];

    const moreScreens = [
      'system',
      'registry',
      'design',
      'ia',
      'analytics',
      'settings',
      'predictive',
      'health',
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.map((item) {
              final isActive =
                  _activeScreen == item.id ||
                  (item.id == 'more' && moreScreens.contains(_activeScreen));
              return Expanded(
                child: InkWell(
                  onTap: () => item.id == 'more'
                      ? _showMoreSheet()
                      : _setActiveScreen(item.id),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        item.icon,
                        size: 22,
                        color: isActive
                            ? const Color(0xFF15803D)
                            : const Color(0xFF64748B),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: isActive
                              ? const Color(0xFF15803D)
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  void _showMoreSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              _moreItem(
                context,
                'system',
                Icons.shield_outlined,
                'System Reliability',
              ),
              _moreItem(
                context,
                'registry',
                Icons.storage_outlined,
                'Panels Registry',
              ),
              _moreItem(
                context,
                'predictive',
                Icons.psychology_outlined,
                'Predictive Intelligence',
              ),
              _moreItem(
                context,
                'health',
                Icons.monitor_heart_outlined,
                'Health & Maintenance',
              ),
              _moreItem(
                context,
                'analytics',
                Icons.bar_chart_outlined,
                'Analytics',
              ),
              _moreItem(
                context,
                'settings',
                Icons.settings_outlined,
                'Settings',
              ),
              const Divider(height: 24),
              _moreItem(
                context,
                'design',
                Icons.palette_outlined,
                'Design System',
              ),
              _moreItem(
                context,
                'ia',
                Icons.account_tree_outlined,
                'Info Architecture',
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _moreItem(BuildContext ctx, String id, IconData icon, String label) {
    final isActive = _activeScreen == id;
    return ListTile(
      leading: Icon(
        icon,
        color: isActive ? const Color(0xFF15803D) : const Color(0xFF64748B),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
          color: isActive ? const Color(0xFF15803D) : const Color(0xFF0F172A),
        ),
      ),
      trailing: isActive
          ? const Icon(Icons.check, color: Color(0xFF15803D))
          : null,
      onTap: () {
        Navigator.pop(ctx);
        _setActiveScreen(id);
      },
    );
  }
}

class _NavItem {
  final String id;
  final IconData icon;
  final String label;
  const _NavItem(this.id, this.icon, this.label);
}
