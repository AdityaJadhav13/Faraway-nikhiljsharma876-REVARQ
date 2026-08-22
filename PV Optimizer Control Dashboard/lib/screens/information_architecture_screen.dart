import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class InformationArchitectureScreen extends StatelessWidget {
  const InformationArchitectureScreen({super.key});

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
                  'Information Architecture',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: AppColors.slate900,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Solar Intelligence Platform v1.0',
                  style: TextStyle(fontSize: 20, color: AppColors.slate700),
                ),
                SizedBox(height: 16),
                Text(
                  'A scalable, role-aware information structure designed for industrial solar operations. This architecture supports 4 to 400+ panels without redesign, ensuring clarity, safety, and operational efficiency.',
                  style: TextStyle(color: AppColors.slate600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),

          // ===== User Roles & Access Model =====
          const Text(
            'User Roles & Access Model',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 24),
          _gridRow(
            cols: isWide ? 3 : 1,
            spacing: 24,
            children: [
              _roleCard(
                Icons.people_outline,
                AppColors.green600,
                AppColors.green100,
                AppColors.green200,
                'Operator (Primary)',
                'Control room and field monitoring',
                AppColors.green600,
                [
                  'View all dashboards',
                  'Monitor performance',
                  'Respond to alerts',
                  'View predictive data',
                ],
              ),
              _roleCard(
                Icons.monitor_heart_outlined,
                AppColors.blue600,
                AppColors.blue100,
                AppColors.blue200,
                'Maintenance / Installer',
                'O&M and field installation',
                AppColors.blue600,
                [
                  'Health & diagnostics',
                  'Add/replace panels',
                  'Calibration tasks',
                  'Maintenance logs',
                ],
              ),
              _roleCard(
                Icons.shield_outlined,
                AppColors.purple600,
                AppColors.purple100,
                AppColors.purple200,
                'System / Admin',
                'Advanced configuration',
                AppColors.purple600,
                [
                  'Reliability metrics',
                  'System parameters',
                  'Event logs',
                  'Manual overrides',
                ],
              ),
            ],
          ),
          const SizedBox(height: 48),

          // ===== Global Navigation Structure =====
          const Text(
            'Global Navigation Structure',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 24),
          _gridRow(
            cols: isWide ? 2 : 1,
            spacing: 24,
            children: [
              // Desktop
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(
                          Icons.desktop_windows_outlined,
                          size: 24,
                          color: AppColors.slate600,
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Desktop / Control Room',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.slate900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Horizontal top navigation with icon + label',
                      style: TextStyle(fontSize: 14, color: AppColors.slate600),
                    ),
                    const SizedBox(height: 16),
                    ..._desktopNavItems().map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.slate50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                item['icon'] as IconData,
                                size: 20,
                                color: AppColors.slate600,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['label'] as String,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.slate900,
                                      ),
                                    ),
                                    Text(
                                      item['sublabel'] as String,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.slate600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.green50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.green200),
                      ),
                      child: const Text(
                        '≤2 clicks to any critical information',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.green900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Mobile
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(
                          Icons.smartphone,
                          size: 24,
                          color: AppColors.slate600,
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Mobile / Field Operator',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.slate900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Bottom navigation with priority screens',
                      style: TextStyle(fontSize: 14, color: AppColors.slate600),
                    ),
                    const SizedBox(height: 16),
                    ..._mobileNavItems().map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.slate50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                item['icon'] as IconData,
                                size: 20,
                                color: AppColors.slate600,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  item['label'] as String,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.slate900,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _priorityBg(
                                    item['priority'] as String,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  item['priority'] as String,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: _priorityColor(
                                      item['priority'] as String,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.blue50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.blue200),
                      ),
                      child: const Text(
                        'Optimized for one-handed use',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.blue900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 48),

          // ===== Primary Navigation Sections =====
          const Text(
            'Primary Navigation Sections',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 24),
          ..._navSections().map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: s['bg'] as Color,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: s['border'] as Color),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.slate200),
                      ),
                      child: Icon(
                        s['icon'] as IconData,
                        size: 24,
                        color: AppColors.slate600,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s['title'] as String,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.slate900,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text.rich(
                            TextSpan(
                              children: [
                                const TextSpan(
                                  text: 'Purpose: ',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                    color: AppColors.slate700,
                                  ),
                                ),
                                TextSpan(
                                  text: s['purpose'] as String,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.slate700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          isWide
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: _questionsCol(
                                        s['questions'] as List<String>,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _metricsCol(
                                        s['metrics'] as List<String>,
                                      ),
                                    ),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _questionsCol(
                                      s['questions'] as List<String>,
                                    ),
                                    const SizedBox(height: 12),
                                    _metricsCol(s['metrics'] as List<String>),
                                  ],
                                ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 48),

          // ===== Screen Hierarchy & Depth =====
          const Text(
            'Screen Hierarchy & Depth',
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
                const Text(
                  'Maximum 2-3 levels deep to avoid confusion',
                  style: TextStyle(fontSize: 14, color: AppColors.slate600),
                ),
                const SizedBox(height: 24),
                ..._hierarchyFlows().map(
                  (flow) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.slate50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: isWide
                          ? Row(
                              children: [
                                Expanded(
                                  child: Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 8,
                                    children: [
                                      Text(
                                        flow['l1']!,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14,
                                          color: AppColors.slate900,
                                        ),
                                      ),
                                      const Icon(
                                        Icons.arrow_forward,
                                        size: 16,
                                        color: AppColors.slate400,
                                      ),
                                      Text(
                                        flow['l2']!,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: AppColors.slate700,
                                        ),
                                      ),
                                      const Icon(
                                        Icons.arrow_forward,
                                        size: 16,
                                        color: AppColors.slate400,
                                      ),
                                      Text(
                                        flow['l3']!,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: AppColors.slate600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  flow['ex']!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.slate500,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 8,
                                  children: [
                                    Text(
                                      flow['l1']!,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                        color: AppColors.slate900,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_forward,
                                      size: 16,
                                      color: AppColors.slate400,
                                    ),
                                    Text(
                                      flow['l2']!,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppColors.slate700,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_forward,
                                      size: 16,
                                      color: AppColors.slate400,
                                    ),
                                    Text(
                                      flow['l3']!,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppColors.slate600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  flow['ex']!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.slate500,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.yellow50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.yellow200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Navigation Rules:',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.yellow900,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '• Clear back navigation on all drill-down screens',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.yellow800,
                        ),
                      ),
                      Text(
                        '• Breadcrumbs on desktop for 3-level depth',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.yellow800,
                        ),
                      ),
                      Text(
                        '• Modal overlays for quick actions (no navigation change)',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.yellow800,
                        ),
                      ),
                      Text(
                        '• Full-screen transitions for major screen changes',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.yellow800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),

          // ===== Responsive Information Priority =====
          const Text(
            'Responsive Information Priority',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 24),
          _gridRow(
            cols: isWide ? 2 : 1,
            spacing: 24,
            children: [
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(
                          Icons.desktop_windows_outlined,
                          size: 24,
                          color: AppColors.slate600,
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Desktop (Control Room)',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.slate900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ...[
                      [
                        'Multi-panel layouts',
                        '4-column grids, side-by-side charts',
                      ],
                      [
                        'Dense data tables',
                        'Show all panel details simultaneously',
                      ],
                      [
                        'Persistent sidebar context',
                        'System status always visible',
                      ],
                      ['Full graph timelines', '24-48 hour views with detail'],
                    ].map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.green50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.visibility_outlined,
                                  size: 20,
                                  color: AppColors.green600,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item[0],
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.slate900,
                                      ),
                                    ),
                                    Text(
                                      item[1],
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.slate600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(
                          Icons.smartphone,
                          size: 24,
                          color: AppColors.slate600,
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Mobile (Field Operator)',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.slate900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ...[
                      [
                        'Priority alerts first',
                        'Critical info at top, scroll for detail',
                      ],
                      [
                        'Tap-to-expand cards',
                        'Summary → full detail on interaction',
                      ],
                      [
                        'Single-column layouts',
                        'Vertical stack, no horizontal scroll',
                      ],
                      ['Simplified graphs', '6-hour window, key trends only'],
                    ].map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.blue50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.bolt,
                                  size: 20,
                                  color: AppColors.blue600,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item[0],
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.slate900,
                                      ),
                                    ),
                                    Text(
                                      item[1],
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.slate600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 48),

          // ===== Safety & Control Zoning =====
          const Text(
            'Safety & Control Zoning',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 24),
          _gridRow(
            cols: isWide ? 3 : 1,
            spacing: 24,
            children: [
              _zoneCard(
                Icons.visibility_outlined,
                AppColors.blue600,
                AppColors.blue50,
                AppColors.blue200,
                'Read-Only Zones',
                'No user actions required',
                [
                  'Live metrics display',
                  'Historical charts',
                  'Predictive forecasts',
                  'Event logs',
                ],
              ),
              _zoneCard(
                Icons.bolt,
                AppColors.yellow600,
                AppColors.yellow50,
                AppColors.yellow300,
                'Action Zones (Guarded)',
                'Require confirmation',
                [
                  'Topology mode toggle',
                  'Add/remove panels',
                  'Schedule maintenance',
                  'Dismiss critical alerts',
                ],
              ),
              _zoneCard(
                Icons.lock_outline,
                AppColors.red600,
                AppColors.red50,
                AppColors.red300,
                'Restricted Zones',
                'Admin-only access',
                [
                  'Manual override controls',
                  'System parameters',
                  'Firmware updates',
                  'Testing modes',
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Confirmation Patterns
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Confirmation Patterns',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate900,
                  ),
                ),
                const SizedBox(height: 16),
                _gridRow(
                  cols: isWide ? 2 : 1,
                  spacing: 16,
                  children: [
                    _confirmPattern(
                      AppColors.slate50,
                      AppColors.slate200,
                      'Low-Risk Actions',
                      'View panel details',
                      '→ Immediate action, no confirmation',
                    ),
                    _confirmPattern(
                      AppColors.yellow50,
                      AppColors.yellow200,
                      'Medium-Risk Actions',
                      'Change topology mode',
                      '→ Modal confirmation with impact preview',
                    ),
                    _confirmPattern(
                      AppColors.orange50,
                      AppColors.orange200,
                      'High-Risk Actions',
                      'Remove active panel',
                      '→ Multi-step confirmation + reason required',
                    ),
                    _confirmPattern(
                      AppColors.red50,
                      AppColors.red200,
                      'Critical Actions',
                      'Manual override',
                      '→ Admin password + audit log entry',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),

          // ===== Cross-Screen Consistency Rules =====
          const Text(
            'Cross-Screen Consistency Rules',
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
                ..._consistencyRules().asMap().entries.map((entry) {
                  final idx = entry.key;
                  final rule = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.slate50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.green100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                '${idx + 1}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.green700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  rule['rule']!,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.slate900,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Location: ${rule['location']}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.slate600,
                                  ),
                                ),
                                Text(
                                  'Example: ${rule['example']}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.slate500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 48),

          // ===== Empty States & Edge Cases =====
          const Text(
            'Empty States & Edge Cases',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 24),
          _gridRow(
            cols: isWide ? 2 : 1,
            spacing: 24,
            children: [
              ..._edgeCases().map(
                (ec) => _card(
                  padding: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ec['state']!,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.slate900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _ecRow('Scenario:', ec['scenario']!, AppColors.slate700),
                      _ecRow('Display:', ec['display']!, AppColors.slate700),
                      _ecRow(
                        'Action:',
                        ec['action']!,
                        AppColors.green700,
                        bold: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 48),

          // ===== Scalability Architecture =====
          const Text(
            'Scalability Architecture',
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
                const Text(
                  'The system is designed to scale from demo (4 panels) to industrial deployment (400+ panels) without redesign.',
                  style: TextStyle(fontSize: 14, color: AppColors.slate600),
                ),
                const SizedBox(height: 24),
                _gridRow(
                  cols: isWide ? 3 : 1,
                  spacing: 24,
                  children:
                      [
                        _scaleCard(
                          AppColors.green50,
                          AppColors.green200,
                          'Small (4-12 panels)',
                          [
                            'All panels visible in grid',
                            'No pagination needed',
                            'Direct panel access',
                            'Full detail view',
                          ],
                        ),
                        _scaleCard(
                          AppColors.blue50,
                          AppColors.blue200,
                          'Medium (12-50 panels)',
                          [
                            'Scrollable grid layout',
                            'Search and filter',
                            'Group by status',
                            'Summary statistics',
                          ],
                        ),
                        _scaleCard(
                          AppColors.purple50,
                          AppColors.purple200,
                          'Large (50+ panels)',
                          [
                            'Virtualized rendering',
                            'Advanced filtering',
                            'Zone/rack grouping',
                            'Aggregate analytics',
                          ],
                        ),
                      ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),

          // ===== Architecture Summary =====
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.green50, AppColors.blue50],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.green200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Architecture Summary',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.slate900,
                  ),
                ),
                const SizedBox(height: 16),
                _gridRow(
                  cols: isWide ? 2 : 1,
                  spacing: 24,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Core Principles',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.slate900,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...[
                          'Clarity over completeness',
                          'Read → Understand → Act',
                          'Safety-first design',
                          'Scales without redesign',
                        ].map(
                          (t) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.check_circle_outline,
                                    size: 16,
                                    color: AppColors.green600,
                                  ),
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
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Implementation Status',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.slate900,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...[
                          '7 primary navigation sections',
                          '3 user role definitions',
                          'Responsive priority system',
                          '6 edge case handlers',
                        ].map(
                          (t) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.check_circle_outline,
                                    size: 16,
                                    color: AppColors.green600,
                                  ),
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
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ---- Data ----

  List<Map<String, dynamic>> _desktopNavItems() => [
    {
      'icon': Icons.home_outlined,
      'label': 'Overview',
      'sublabel': 'System status at a glance',
    },
    {
      'icon': Icons.grid_3x3,
      'label': 'Live Array',
      'sublabel': 'Real-time panel monitoring',
    },
    {
      'icon': Icons.psychology_outlined,
      'label': 'Predictive',
      'sublabel': 'AI-powered forecasting',
    },
    {
      'icon': Icons.monitor_heart_outlined,
      'label': 'Health',
      'sublabel': 'O&M and diagnostics',
    },
    {
      'icon': Icons.shield_outlined,
      'label': 'System',
      'sublabel': 'Reliability & fail-safe',
    },
    {
      'icon': Icons.storage_outlined,
      'label': 'Panels',
      'sublabel': 'Registry & onboarding',
    },
    {
      'icon': Icons.notifications_outlined,
      'label': 'Alerts',
      'sublabel': 'Notifications & logs',
    },
  ];

  List<Map<String, dynamic>> _mobileNavItems() => [
    {'icon': Icons.home_outlined, 'label': 'Overview', 'priority': 'Critical'},
    {'icon': Icons.grid_3x3, 'label': 'Array', 'priority': 'High'},
    {
      'icon': Icons.psychology_outlined,
      'label': 'Predictive',
      'priority': 'High',
    },
    {
      'icon': Icons.monitor_heart_outlined,
      'label': 'Health',
      'priority': 'Medium',
    },
    {
      'icon': Icons.notifications_outlined,
      'label': 'Alerts',
      'priority': 'Critical',
    },
  ];

  List<Map<String, dynamic>> _navSections() => [
    {
      'icon': Icons.home_outlined,
      'title': '1. Overview / Dashboard',
      'purpose': 'First impression & system status at a glance',
      'bg': AppColors.green50,
      'border': AppColors.green200,
      'questions': [
        'Is the system healthy?',
        'Is it optimized?',
        'Is anything wrong?',
      ],
      'metrics': [
        'Total power output',
        'System efficiency',
        'Active alerts',
        'Current topology',
      ],
    },
    {
      'icon': Icons.grid_3x3,
      'title': '2. Live Solar Array',
      'purpose': 'Real-time monitoring & visual topology understanding',
      'bg': AppColors.blue50,
      'border': AppColors.blue200,
      'questions': [
        'Which panels are shaded?',
        'What topology is active?',
        'Is power flowing optimally?',
      ],
      'metrics': [
        'Panel-level health',
        'Individual voltage/current',
        'Topology state',
        'Array output',
      ],
    },
    {
      'icon': Icons.psychology_outlined,
      'title': '3. Predictive Intelligence',
      'purpose': 'Future-aware system behavior & pre-emptive optimization',
      'bg': AppColors.purple50,
      'border': AppColors.purple200,
      'questions': [
        'Will shading occur later?',
        'Is the system preparing?',
        'What is the confidence level?',
      ],
      'metrics': [
        'Shading predictions',
        'Power forecast',
        'Model accuracy',
        'Scheduled reconfigurations',
      ],
    },
    {
      'icon': Icons.monitor_heart_outlined,
      'title': '4. Health & Maintenance',
      'purpose': 'Long-term reliability & O&M intelligence',
      'bg': AppColors.orange50,
      'border': AppColors.orange200,
      'questions': [
        'Which panels are degrading?',
        'What maintenance is required?',
        'When was last service?',
      ],
      'metrics': [
        'Health scores',
        'Degradation rates',
        'Maintenance schedule',
        'Performance trends',
      ],
    },
    {
      'icon': Icons.shield_outlined,
      'title': '5. System & Reliability',
      'purpose': 'Trust, fail-safe visibility & event history',
      'bg': AppColors.green50,
      'border': AppColors.green200,
      'questions': [
        'What happens if something fails?',
        'Is fail-safe ready?',
        'What was the last event?',
      ],
      'metrics': [
        'Controller status',
        'Fail-safe modes',
        'Event timeline',
        'System uptime',
      ],
    },
    {
      'icon': Icons.storage_outlined,
      'title': '6. Panels Registry / Onboarding',
      'purpose': 'Scalability, installation & panel management',
      'bg': AppColors.slate50,
      'border': AppColors.slate200,
      'questions': [
        'Which panels are installed?',
        'Can I add a panel?',
        'What is the serial number?',
      ],
      'metrics': [
        'Total panels',
        'Active/offline count',
        'Installation dates',
        'Firmware versions',
      ],
    },
    {
      'icon': Icons.notifications_outlined,
      'title': '7. Alerts & Logs (Future)',
      'purpose': 'Auditability, compliance & operational history',
      'bg': AppColors.red50,
      'border': AppColors.red200,
      'questions': [
        'What happened?',
        'When did it happen?',
        'What action was taken?',
      ],
      'metrics': [
        'Alert count',
        'Event severity',
        'Action history',
        'Audit trail',
      ],
    },
  ];

  List<Map<String, String>> _hierarchyFlows() => [
    {
      'l1': 'Overview',
      'l2': 'Alert Detail',
      'l3': 'Action History',
      'ex': 'Dashboard → Shading Alert → Reconfiguration Log',
    },
    {
      'l1': 'Live Array',
      'l2': 'Panel Detail',
      'l3': 'Historical Metrics',
      'ex': 'Array View → Panel S-784 → 30-day Power Trend',
    },
    {
      'l1': 'Health',
      'l2': 'Degradation Report',
      'l3': 'Maintenance Form',
      'ex': 'Health Overview → Panel S-788 Degraded → Schedule Service',
    },
    {
      'l1': 'Panels Registry',
      'l2': 'Add Panel Flow',
      'l3': 'Calibration Status',
      'ex': 'Registry → Scan QR Code → Calibrating...',
    },
  ];

  List<Map<String, String>> _consistencyRules() => [
    {
      'rule': 'Global Status Indicator',
      'location': 'Top-right on all screens',
      'example': 'System health badge always visible',
    },
    {
      'rule': 'Critical Alerts Banner',
      'location': 'Below navigation, above content',
      'example': 'Red banner for faults, yellow for warnings',
    },
    {
      'rule': 'Current Power Output',
      'location': 'Top-left metric card on Overview',
      'example': 'Consistent format: "47.8 kW"',
    },
    {
      'rule': 'Panel ID Format',
      'location': 'All panel references',
      'example': 'SOLAR-S-XXX (monospace font)',
    },
    {
      'rule': 'Timestamp Format',
      'location': 'All time-based data',
      'example': '14:23:45 or "2 min ago"',
    },
    {
      'rule': 'Health Score Display',
      'location': 'Panel tiles and detail views',
      'example': 'XX% with color-coded indicator',
    },
  ];

  List<Map<String, String>> _edgeCases() => [
    {
      'state': 'No Data Yet',
      'scenario': 'First-time system setup',
      'display': 'Welcome screen with setup wizard',
      'action': 'Add your first panel',
    },
    {
      'state': 'New Panel Detected',
      'scenario': 'Plug-and-play expansion',
      'display': 'Blue banner: "New panel found"',
      'action': 'Configure or dismiss',
    },
    {
      'state': 'Panel Offline',
      'scenario': 'Communication loss',
      'display': 'Grey tile with "Offline" badge',
      'action': 'View last known status',
    },
    {
      'state': 'All Panels Offline',
      'scenario': 'System-wide failure',
      'display': 'Red alert: "System disconnected"',
      'action': 'Check controller connection',
    },
    {
      'state': 'No Predictions Available',
      'scenario': 'Insufficient historical data',
      'display': 'Info card: "Learning mode"',
      'action': 'Show data collection progress',
    },
    {
      'state': 'Maintenance Mode',
      'scenario': 'Intentional system pause',
      'display': 'Orange banner across all screens',
      'action': 'Resume operations',
    },
  ];

  // ---- Builders ----

  Color _priorityBg(String priority) {
    switch (priority) {
      case 'Critical':
        return AppColors.red100;
      case 'High':
        return AppColors.yellow100;
      default:
        return AppColors.blue100;
    }
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'Critical':
        return AppColors.red700;
      case 'High':
        return AppColors.yellow700;
      default:
        return AppColors.blue700;
    }
  }

  Widget _roleCard(
    IconData icon,
    Color iconColor,
    Color iconBg,
    Color border,
    String title,
    String subtitle,
    Color checkColor,
    List<String> items,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 24, color: iconColor),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 14, color: AppColors.slate600),
          ),
          const SizedBox(height: 12),
          ...items.map(
            (t) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.check_circle_outline,
                      size: 16,
                      color: checkColor,
                    ),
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
      ),
    );
  }

  Widget _questionsCol(List<String> questions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'User Questions Answered:',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.slate600,
          ),
        ),
        const SizedBox(height: 8),
        ...questions.map(
          (q) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '• ',
                  style: TextStyle(color: AppColors.slate400, fontSize: 14),
                ),
                Expanded(
                  child: Text(
                    q,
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

  Widget _metricsCol(List<String> metrics) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Key Metrics:',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.slate600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: metrics
              .map(
                (m) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppColors.slate200),
                  ),
                  child: Text(
                    m,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.slate700,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _zoneCard(
    IconData icon,
    Color iconColor,
    Color bg,
    Color border,
    String title,
    String subtitle,
    List<String> items,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: Colors.white),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 14, color: AppColors.slate600),
          ),
          const SizedBox(height: 12),
          ...items.map(
            (t) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '• $t',
                style: const TextStyle(fontSize: 14, color: AppColors.slate700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _confirmPattern(
    Color bg,
    Color border,
    String title,
    String example,
    String action,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Example: $example',
            style: const TextStyle(fontSize: 12, color: AppColors.slate600),
          ),
          const SizedBox(height: 4),
          Text(
            action,
            style: const TextStyle(fontSize: 12, color: AppColors.slate700),
          ),
        ],
      ),
    );
  }

  Widget _ecRow(
    String label,
    String value,
    Color valueColor, {
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: AppColors.slate500),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: valueColor,
                fontWeight: bold ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _scaleCard(Color bg, Color border, String title, List<String> items) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Column(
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
          ...items.map(
            (t) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '• $t',
                style: const TextStyle(fontSize: 14, color: AppColors.slate700),
              ),
            ),
          ),
        ],
      ),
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
