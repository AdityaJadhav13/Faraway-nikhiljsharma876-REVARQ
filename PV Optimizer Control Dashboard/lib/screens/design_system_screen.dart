import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/status_badge.dart';
import '../widgets/metric_card.dart';

class DesignSystemScreen extends StatelessWidget {
  const DesignSystemScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 768;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _card(
            padding: 32,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Solar Intelligence',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: AppColors.slate900,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Design System v1.0',
                  style: TextStyle(fontSize: 20, color: AppColors.slate700),
                ),
                SizedBox(height: 16),
                Text(
                  'A production-ready design system for industrial solar infrastructure monitoring and control. Built for reliability, clarity, and technical credibility.',
                  style: TextStyle(color: AppColors.slate600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),

          // ===== Color System =====
          const Text(
            'Color System',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 24),

          // Primary Colors
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Primary Colors',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate900,
                  ),
                ),
                const SizedBox(height: 16),
                _gridRow(
                  cols: isWide ? 5 : 2,
                  spacing: 16,
                  children: [
                    _colorSwatch(
                      AppColors.green600,
                      'Solar Green',
                      '#16a34a',
                      'Healthy, Active, Primary CTA',
                    ),
                    _colorSwatch(
                      AppColors.yellow500,
                      'Warning Yellow',
                      '#eab308',
                      'Alerts, Predictions, Risk',
                    ),
                    _colorSwatch(
                      AppColors.red500,
                      'Critical Red',
                      '#ef4444',
                      'Faults, Failures (Sparingly)',
                    ),
                    _colorSwatch(
                      AppColors.blue600,
                      'Info Blue',
                      '#2563eb',
                      'Analytics, Information',
                    ),
                    _colorSwatch(
                      AppColors.purple600,
                      'Predictive Purple',
                      '#9333ea',
                      'AI, Predictive Features',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Neutral Greys
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Neutral Greys',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate900,
                  ),
                ),
                const SizedBox(height: 16),
                _gridRow(
                  cols: isWide ? 6 : 2,
                  spacing: 16,
                  children: [
                    _greyChip(
                      AppColors.slate50,
                      'slate-50',
                      '#f8fafc',
                      'Background',
                    ),
                    _greyChip(
                      AppColors.slate100,
                      'slate-100',
                      '#f1f5f9',
                      'Surface',
                    ),
                    _greyChip(
                      AppColors.slate200,
                      'slate-200',
                      '#e2e8f0',
                      'Border',
                    ),
                    _greyChip(
                      AppColors.slate600,
                      'slate-600',
                      '#475569',
                      'Secondary Text',
                    ),
                    _greyChip(
                      AppColors.slate700,
                      'slate-700',
                      '#334155',
                      'Body Text',
                    ),
                    _greyChip(
                      AppColors.slate900,
                      'slate-900',
                      '#0f172a',
                      'Primary Text',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Semantic Colors
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Semantic Color Application',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate900,
                  ),
                ),
                const SizedBox(height: 16),
                _gridRow(
                  cols: isWide ? 4 : 2,
                  spacing: 16,
                  children: [
                    _semanticColor(
                      Icons.check,
                      AppColors.green600,
                      AppColors.green50,
                      AppColors.green200,
                      'Success / Healthy',
                      'Panel operational, system stable',
                      AppColors.green900,
                      AppColors.green700,
                    ),
                    _semanticColor(
                      Icons.warning_amber_rounded,
                      AppColors.yellow600,
                      AppColors.yellow50,
                      AppColors.yellow200,
                      'Warning / Prediction',
                      'Attention needed, risk detected',
                      AppColors.yellow900,
                      AppColors.yellow700,
                    ),
                    _semanticColor(
                      Icons.cancel_outlined,
                      AppColors.red600,
                      AppColors.red50,
                      AppColors.red200,
                      'Critical / Fault',
                      'System failure, immediate action',
                      AppColors.red900,
                      AppColors.red700,
                    ),
                    _semanticColor(
                      Icons.info_outline,
                      AppColors.blue600,
                      AppColors.blue50,
                      AppColors.blue200,
                      'Informational',
                      'Data insights, analytics',
                      AppColors.blue900,
                      AppColors.blue700,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),

          // ===== Typography System =====
          const Text(
            'Typography System',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 24),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _typRow(
                  'Display / Metric',
                  const Text(
                    '47.8 kW',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: AppColors.slate900,
                    ),
                  ),
                  'text-5xl font-bold',
                  true,
                ),
                _typRow(
                  'Heading 1 / Screen Title',
                  const Text(
                    'Live Solar Array',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: AppColors.slate900,
                    ),
                  ),
                  'text-3xl font-bold',
                  true,
                ),
                _typRow(
                  'Heading 2 / Section',
                  const Text(
                    'System Overview',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.slate900,
                    ),
                  ),
                  'text-2xl font-bold',
                  true,
                ),
                _typRow(
                  'Heading 3 / Card Title',
                  const Text(
                    'Panel Health Status',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slate900,
                    ),
                  ),
                  'text-xl font-semibold',
                  true,
                ),
                _typRow(
                  'Subheading / Panel ID',
                  const Text(
                    'SOLAR-S-784',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.slate900,
                    ),
                  ),
                  'text-base font-semibold',
                  true,
                ),
                _typRow(
                  'Body Text',
                  const Text(
                    'Real-time intelligent topology management system for optimizing solar array performance under varying environmental conditions.',
                    style: TextStyle(color: AppColors.slate700),
                  ),
                  'text-base text-slate-700',
                  true,
                ),
                _typRow(
                  'Secondary Text',
                  const Text(
                    'System status and diagnostic information',
                    style: TextStyle(fontSize: 14, color: AppColors.slate600),
                  ),
                  'text-sm text-slate-600',
                  true,
                ),
                _typRow(
                  'Label / Caption',
                  const Text(
                    'Last updated: 2 minutes ago',
                    style: TextStyle(fontSize: 12, color: AppColors.slate500),
                  ),
                  'text-xs text-slate-500',
                  false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),

          // ===== Spacing System =====
          const Text(
            'Spacing System',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 24),
          _card(
            child: Column(
              children: [
                _spacingRow(
                  '8px',
                  8,
                  'Tight spacing, internal component padding',
                ),
                const SizedBox(height: 16),
                _spacingRow('16px', 16, 'Standard spacing, card padding'),
                const SizedBox(height: 16),
                _spacingRow('24px', 24, 'Large spacing, section gaps'),
                const SizedBox(height: 16),
                _spacingRow('32px', 32, 'Major section separation'),
              ],
            ),
          ),
          const SizedBox(height: 48),

          // ===== Border Radius =====
          const Text(
            'Border Radius',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 24),
          _card(
            child: _gridRow(
              cols: isWide ? 4 : 2,
              spacing: 24,
              children: [
                _radiusDemo(4, '4px / sm', 'Small elements'),
                _radiusDemo(8, '8px / lg', 'Buttons, badges'),
                _radiusDemo(12, '12px / xl', 'Cards, containers'),
                _radiusDemo(999, '9999px / full', 'Pills, status dots'),
              ],
            ),
          ),
          const SizedBox(height: 48),

          // ===== Elevation & Shadows =====
          const Text(
            'Elevation & Shadows',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 24),
          _card(
            child: _gridRow(
              cols: isWide ? 3 : 1,
              spacing: 24,
              children: [
                _elevationDemo(
                  0,
                  'border-slate-200',
                  'Cards, containers',
                  'Level 0: Border Only',
                ),
                _elevationDemo(
                  2,
                  'shadow-sm',
                  'Hover states',
                  'Level 1: Subtle Shadow',
                ),
                _elevationDemo(
                  8,
                  'shadow-lg',
                  'Modals, floating elements',
                  'Level 2: Elevated',
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),

          // ===== Iconography =====
          const Text(
            'Iconography',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 24),
          _card(
            child: Column(
              children: [
                _gridRow(
                  cols: isWide ? 6 : 3,
                  spacing: 24,
                  children: [
                    _iconDemo(
                      Icons.bolt,
                      AppColors.green600,
                      AppColors.green50,
                      'Energy',
                    ),
                    _iconDemo(
                      Icons.grid_3x3,
                      AppColors.blue600,
                      AppColors.blue50,
                      'Array',
                    ),
                    _iconDemo(
                      Icons.monitor_heart_outlined,
                      AppColors.purple600,
                      AppColors.purple50,
                      'Health',
                    ),
                    _iconDemo(
                      Icons.shield_outlined,
                      AppColors.green600,
                      AppColors.green50,
                      'System',
                    ),
                    _iconDemo(
                      Icons.warning_amber_rounded,
                      AppColors.yellow600,
                      AppColors.yellow50,
                      'Warning',
                    ),
                    _iconDemo(
                      Icons.trending_up,
                      AppColors.blue600,
                      AppColors.blue50,
                      'Analytics',
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.slate50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Style: ',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: AppColors.slate700,
                              ),
                            ),
                            TextSpan(
                              text: 'Outline icons from Material Icons',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.slate700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Sizes: ',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: AppColors.slate700,
                              ),
                            ),
                            TextSpan(
                              text: '16px (sm), 20px (base), 24px (lg)',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.slate700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Stroke: ',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: AppColors.slate700,
                              ),
                            ),
                            TextSpan(
                              text: '2px consistent',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.slate700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),

          // ===== Base Components =====
          const Text(
            'Base Components',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 24),

          // Status Badges
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Status Badges',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate900,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: const [
                    StatusBadge(status: BadgeStatus.healthy),
                    StatusBadge(status: BadgeStatus.active),
                    StatusBadge(status: BadgeStatus.optimizing),
                    StatusBadge(status: BadgeStatus.warning),
                    StatusBadge(status: BadgeStatus.fault),
                    StatusBadge(status: BadgeStatus.offline),
                    StatusBadge(status: BadgeStatus.predictive),
                    StatusBadge(status: BadgeStatus.info),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.slate50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    '<StatusBadge status="healthy" />',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 14,
                      color: AppColors.slate700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Metric Cards
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Metric Cards',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate900,
                  ),
                ),
                const SizedBox(height: 16),
                _gridRow(
                  cols: isWide ? 3 : 1,
                  spacing: 16,
                  children: const [
                    MetricCard(
                      icon: Icons.bolt,
                      label: 'Power Output',
                      value: '47.8',
                      unit: 'kW',
                      trend: '+12.3%',
                      trendPositive: true,
                      iconColor: AppColors.green600,
                      iconBg: AppColors.green50,
                    ),
                    MetricCard(
                      icon: Icons.monitor_heart_outlined,
                      label: 'System Health',
                      value: '94',
                      unit: '%',
                      subtitle: 'Target: 92%',
                      iconColor: AppColors.blue600,
                      iconBg: AppColors.blue50,
                    ),
                    MetricCard(
                      icon: Icons.trending_up,
                      label: 'Efficiency Gain',
                      value: '18.4',
                      unit: '%',
                      badge: 'OPTIMIZED',
                      iconColor: AppColors.purple600,
                      iconBg: AppColors.purple50,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Panel Tiles
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Panel Tiles',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate900,
                  ),
                ),
                const SizedBox(height: 16),
                _gridRow(
                  cols: isWide ? 6 : 3,
                  spacing: 12,
                  children: [
                    _panelTile('S-784', 94, 'healthy'),
                    _panelTile('S-785', 88, 'warning'),
                    _panelTile('S-786', 45, 'degraded'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Alert Banners
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Alert Banners',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate900,
                  ),
                ),
                const SizedBox(height: 16),
                _alertBanner(
                  Icons.info_outline,
                  AppColors.blue600,
                  AppColors.blue50,
                  AppColors.blue200,
                  'Informational Alert',
                  'System update available for improved performance.',
                  AppColors.blue900,
                  AppColors.blue700,
                ),
                const SizedBox(height: 12),
                _alertBanner(
                  Icons.warning_amber_rounded,
                  AppColors.yellow600,
                  AppColors.yellow50,
                  AppColors.yellow200,
                  'Warning Alert',
                  'Partial shading predicted in 42 minutes.',
                  AppColors.yellow900,
                  AppColors.yellow700,
                ),
                const SizedBox(height: 12),
                _alertBanner(
                  Icons.cancel_outlined,
                  AppColors.red600,
                  AppColors.red50,
                  AppColors.red200,
                  'Critical Alert',
                  'Panel S-788 requires immediate maintenance.',
                  AppColors.red900,
                  AppColors.red700,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Buttons
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Buttons',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate900,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green600,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      child: const Text('Primary Action'),
                    ),
                    OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.green700,
                        side: const BorderSide(
                          color: AppColors.green600,
                          width: 2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      child: const Text('Secondary Action'),
                    ),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.slate100,
                        foregroundColor: AppColors.slate700,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      child: const Text('Tertiary Action'),
                    ),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.red600,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      child: const Text('Destructive Action'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Toggle Switches
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Toggle Switches',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate900,
                  ),
                ),
                const SizedBox(height: 16),
                _toggleRow(
                  'Auto Optimization',
                  'Enable intelligent topology switching',
                  true,
                ),
                const SizedBox(height: 16),
                _toggleRow(
                  'Predictive Mode',
                  'AI-powered shading prediction',
                  false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),

          // ===== Design Tokens Reference =====
          const Text(
            'Design Tokens Reference',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 24),
          _card(
            child: _gridRow(
              cols: isWide ? 2 : 1,
              spacing: 24,
              children: [
                _tokenSection('Color Tokens', [
                  'color.solar.green = #16a34a',
                  'color.warning.yellow = #eab308',
                  'color.critical.red = #ef4444',
                  'color.info.blue = #2563eb',
                  'color.predictive.purple = #9333ea',
                  'color.neutral.50-900 = slate scale',
                ]),
                _tokenSection('Typography Tokens', [
                  'font.family = Inter / Roboto',
                  'text.display = 48px bold',
                  'text.h1 = 30px bold',
                  'text.h2 = 24px bold',
                  'text.h3 = 20px semibold',
                  'text.body = 16px regular',
                  'text.caption = 12px regular',
                ]),
                _tokenSection('Spacing Tokens', [
                  'space.xs = 8px',
                  'space.sm = 12px',
                  'space.md = 16px',
                  'space.lg = 24px',
                  'space.xl = 32px',
                  'space.2xl = 48px',
                ]),
                _tokenSection('Border & Elevation Tokens', [
                  'radius.sm = 4px',
                  'radius.md = 8px',
                  'radius.lg = 12px',
                  'radius.full = 9999px',
                  'elevation.0 = border only',
                  'elevation.1 = shadow-sm',
                  'elevation.2 = shadow-lg',
                ]),
              ],
            ),
          ),
          const SizedBox(height: 48),

          // ===== Usage Guidelines =====
          const Text(
            'Usage Guidelines',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 24),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _guideSection('Accessibility', [
                  'All color combinations meet WCAG AA contrast requirements (4.5:1)',
                  'Status indicators use color + icon for color-blind accessibility',
                  'Minimum touch target size of 44x44px for mobile interactions',
                ]),
                const SizedBox(height: 24),
                _guideSection('Responsive Behavior', [
                  'Grid layouts adapt from 4 columns (desktop) to 1 column (mobile)',
                  'Typography scales appropriately for different screen sizes',
                  'Navigation collapses to compact icons on mobile devices',
                ]),
                const SizedBox(height: 24),
                _guideSection('Flutter Implementation Notes', [
                  'All spacing uses 8px base unit for consistent Flutter EdgeInsets',
                  'Color tokens map directly to Flutter Color values',
                  'Components designed for Flutter Container, Card, and Material widgets',
                ]),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ---- Helper builders ----

  Widget _colorSwatch(Color color, String name, String hex, String usage) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 96,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.slate200),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          name,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.slate900,
          ),
        ),
        Text(
          hex,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 12,
            color: AppColors.slate600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          usage,
          style: const TextStyle(fontSize: 12, color: AppColors.slate500),
        ),
      ],
    );
  }

  Widget _greyChip(Color color, String name, String hex, String usage) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 80,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.slate200),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.slate900,
          ),
        ),
        Text(
          hex,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 12,
            color: AppColors.slate600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          usage,
          style: const TextStyle(fontSize: 12, color: AppColors.slate500),
        ),
      ],
    );
  }

  Widget _semanticColor(
    IconData icon,
    Color iconColor,
    Color bg,
    Color border,
    String label,
    String desc,
    Color labelColor,
    Color descColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: iconColor),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(fontWeight: FontWeight.w600, color: labelColor),
          ),
          const SizedBox(height: 4),
          Text(desc, style: TextStyle(fontSize: 14, color: descColor)),
        ],
      ),
    );
  }

  Widget _typRow(String label, Widget sample, String code, bool showDivider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 12,
            color: AppColors.slate500,
          ),
        ),
        const SizedBox(height: 8),
        sample,
        const SizedBox(height: 8),
        Text(
          code,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 14,
            color: AppColors.slate600,
          ),
        ),
        if (showDivider) ...[
          const SizedBox(height: 16),
          const Divider(color: AppColors.slate200),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _spacingRow(String label, double width, String desc) {
    return Row(
      children: [
        SizedBox(
          width: 128,
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 14,
                color: AppColors.slate900,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Container(
          height: 32,
          width: width,
          decoration: BoxDecoration(
            color: AppColors.green600,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            desc,
            style: const TextStyle(fontSize: 14, color: AppColors.slate600),
          ),
        ),
      ],
    );
  }

  Widget _radiusDemo(double radius, String label, String desc) {
    return Column(
      children: [
        Container(
          height: 96,
          decoration: BoxDecoration(
            color: AppColors.slate200,
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 14,
            color: AppColors.slate900,
          ),
        ),
        Text(
          desc,
          style: const TextStyle(fontSize: 12, color: AppColors.slate600),
        ),
      ],
    );
  }

  Widget _elevationDemo(
    double elevation,
    String code,
    String desc,
    String label,
  ) {
    return Column(
      children: [
        Container(
          height: 128,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: elevation == 0
                ? Border.all(color: AppColors.slate200)
                : null,
            boxShadow: elevation > 0
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: elevation == 2 ? 0.05 : 0.15,
                      ),
                      blurRadius: elevation == 2 ? 4 : 16,
                      offset: Offset(0, elevation == 2 ? 1 : 4),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: AppColors.slate600),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          code,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 14,
            color: AppColors.slate900,
          ),
        ),
        Text(
          desc,
          style: const TextStyle(fontSize: 12, color: AppColors.slate600),
        ),
      ],
    );
  }

  Widget _iconDemo(IconData icon, Color color, Color bg, String label) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 24, color: color),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.slate600),
        ),
      ],
    );
  }

  Widget _panelTile(String id, int health, String status) {
    Color border, bg, dot;
    if (status == 'healthy') {
      border = AppColors.green200;
      bg = AppColors.green50;
      dot = AppColors.green500;
    } else if (status == 'warning') {
      border = AppColors.yellow200;
      bg = AppColors.yellow50;
      dot = AppColors.yellow500;
    } else {
      border = AppColors.red200;
      bg = AppColors.red50;
      dot = AppColors.red500;
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border, width: 2),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                id,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.slate600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$health%',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slate900,
                ),
              ),
            ],
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
          ),
        ],
      ),
    );
  }

  Widget _alertBanner(
    IconData icon,
    Color iconColor,
    Color bg,
    Color border,
    String title,
    String desc,
    Color titleColor,
    Color descColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(desc, style: TextStyle(fontSize: 14, color: descColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _toggleRow(String title, String subtitle, bool isOn) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.slate50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: AppColors.slate900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 14, color: AppColors.slate600),
              ),
            ],
          ),
          Container(
            width: 48,
            height: 24,
            decoration: BoxDecoration(
              color: isOn ? AppColors.green600 : AppColors.slate300,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Align(
              alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 20,
                height: 20,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tokenSection(String title, List<String> tokens) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.slate900,
          ),
        ),
        const SizedBox(height: 12),
        ...tokens.map(
          (t) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              t,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 14,
                color: AppColors.slate700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _guideSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.slate900,
          ),
        ),
        const SizedBox(height: 8),
        ...items.map(
          (t) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.check, size: 16, color: AppColors.green600),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.slate700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static Widget _card({required Widget child, double padding = 24}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slate200),
      ),
      child: child,
    );
  }

  static Widget _gridRow({
    required int cols,
    required double spacing,
    required List<Widget> children,
  }) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += cols) {
      final rowChildren = <Widget>[];
      for (var j = 0; j < cols && i + j < children.length; j++) {
        if (j > 0) rowChildren.add(SizedBox(width: spacing));
        rowChildren.add(Expanded(child: children[i + j]));
      }
      final remaining = cols - (children.length - i).clamp(0, cols);
      for (var j = 0; j < remaining; j++) {
        rowChildren.add(SizedBox(width: spacing));
        rowChildren.add(const Expanded(child: SizedBox()));
      }
      if (i > 0) rows.add(SizedBox(height: spacing));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rowChildren,
        ),
      );
    }
    return Column(children: rows);
  }
}
