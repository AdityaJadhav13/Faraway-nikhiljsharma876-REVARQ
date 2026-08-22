import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../widgets/status_badge.dart';

class _PanelData {
  final String id, serialNumber, manufacturer, model, firmwareVersion, installDate;
  final String status;
  final int health;
  _PanelData(this.id, this.serialNumber, this.status, this.health, this.installDate, this.manufacturer, this.model, this.firmwareVersion);
}

class PanelsRegistryScreen extends StatefulWidget {
  const PanelsRegistryScreen({super.key});

  @override
  State<PanelsRegistryScreen> createState() => _PanelsRegistryScreenState();
}

class _PanelsRegistryScreenState extends State<PanelsRegistryScreen> {
  String _searchQuery = '';
  bool _showAddPanel = false;
  bool _newPanelDetected = true;

  final List<_PanelData> _panels = [
    _PanelData('S-784', 'SP-2024-784-A1B2', 'active', 94, '2024-01-15', 'SolarTech Pro', 'ST-400W-M', 'v2.3.1'),
    _PanelData('S-785', 'SP-2024-785-C3D4', 'active', 91, '2024-01-15', 'SolarTech Pro', 'ST-400W-M', 'v2.3.1'),
    _PanelData('S-786', 'SP-2024-786-E5F6', 'active', 88, '2024-01-15', 'SolarTech Pro', 'ST-400W-M', 'v2.3.1'),
    _PanelData('S-796', 'SP-2026-796-X1Y2', 'new', 100, '2026-02-09', 'SolarTech Pro', 'ST-420W-M', 'v2.4.0'),
    _PanelData('S-795', 'SP-2024-795-G7H8', 'offline', 0, '2024-01-15', 'SolarTech Pro', 'ST-400W-M', 'v2.3.1'),
    _PanelData('S-797', 'SP-2026-797-Z3W4', 'calibrating', 98, '2026-02-09', 'SolarTech Pro', 'ST-420W-M', 'v2.4.0'),
  ];

  List<_PanelData> get _filtered => _panels
      .where((p) =>
          p.id.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.serialNumber.toLowerCase().contains(_searchQuery.toLowerCase()))
      .toList();

  @override
  Widget build(BuildContext context) {
    final isWide =
        MediaQuery.of(context).size.width >= AppConstants.mobileBreakpoint;

    return Stack(
      children: [
        SingleChildScrollView(
          child: Column(
            children: [
              // Header
              _card(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(spacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: const [
                            Text('Panels Registry', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.slate900)),
                            StatusBadge(status: BadgeStatus.active),
                          ]),
                          const SizedBox(height: 4),
                          const Text('Manage and monitor all solar panels in your system', style: TextStyle(color: AppColors.slate600)),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => setState(() => _showAddPanel = true),
                      icon: const Icon(Icons.add, size: 20),
                      label: const Text('Add Panel'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green600,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // New Panel Detection Alert
              if (_newPanelDetected) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.blue50, Color(0xFFECFEFF)]),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.blue200),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(color: AppColors.blue500, borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.add, size: 24, color: Colors.white),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: const [
                              Text('New Panels Detected', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate900)),
                              StatusBadge(status: BadgeStatus.info, small: true),
                            ]),
                            const SizedBox(height: 8),
                            RichText(
                              text: const TextSpan(
                                style: TextStyle(color: AppColors.slate700, fontSize: 14),
                                children: [
                                  TextSpan(text: '2 new panels have been detected and are ready for onboarding: '),
                                  TextSpan(text: 'S-796', style: TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w600)),
                                  TextSpan(text: ' and '),
                                  TextSpan(text: 'S-797', style: TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.blue600,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  ),
                                  child: const Text('Configure Panels'),
                                ),
                                const SizedBox(width: 12),
                                OutlinedButton(
                                  onPressed: () => setState(() => _newPanelDetected = false),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.blue700,
                                    side: const BorderSide(color: AppColors.blue300),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  ),
                                  child: const Text('Dismiss'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Search
              _card(
                padding: 16,
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search by panel ID or serial number...',
                    hintStyle: const TextStyle(color: AppColors.slate400),
                    prefixIcon: const Icon(Icons.search, color: AppColors.slate400),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.slate300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.slate300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.green500, width: 2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Summary Stats
              _gridRow(cols: isWide ? 4 : 2, spacing: 16, children: [
                _statCard('Total Panels', '${_panels.length}', AppColors.slate900),
                _statCard('Active', '${_panels.where((p) => p.status == 'active').length}', AppColors.green600),
                _statCard('New', '${_panels.where((p) => p.status == 'new').length}', AppColors.blue600),
                _statCard('Offline', '${_panels.where((p) => p.status == 'offline').length}', AppColors.slate600),
              ]),
              const SizedBox(height: 16),

              // Panels Table
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 48),
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(AppColors.slate50),
                      headingTextStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.slate900),
                      dataTextStyle: const TextStyle(fontSize: 14, color: AppColors.slate600),
                      columns: const [
                        DataColumn(label: Text('Panel ID')),
                        DataColumn(label: Text('Serial Number')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Health')),
                        DataColumn(label: Text('Model')),
                        DataColumn(label: Text('Installed')),
                        DataColumn(label: Text('Firmware')),
                      ],
                      rows: _filtered.map((p) {
                        final cfg = _statusConfig(p.status);
                        return DataRow(cells: [
                          DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
                            Container(
                              width: 32, height: 32,
                              decoration: BoxDecoration(color: cfg['bg'] as Color, borderRadius: BorderRadius.circular(8)),
                              child: Icon(cfg['icon'] as IconData, size: 16, color: cfg['color'] as Color),
                            ),
                            const SizedBox(width: 8),
                            Text(p.id, style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w600, color: AppColors.slate900)),
                          ])),
                          DataCell(Text(p.serialNumber, style: const TextStyle(fontFamily: 'monospace', fontSize: 13, color: AppColors.slate600))),
                          DataCell(StatusBadge(status: cfg['badge'] as BadgeStatus, small: true)),
                          DataCell(
                            p.status == 'offline'
                                ? const Text('—', style: TextStyle(color: AppColors.slate400))
                                : Row(mainAxisSize: MainAxisSize.min, children: [
                                    SizedBox(
                                      width: 80,
                                      child: Container(
                                        height: 8,
                                        decoration: BoxDecoration(color: AppColors.slate200, borderRadius: BorderRadius.circular(4)),
                                        child: FractionallySizedBox(
                                          alignment: Alignment.centerLeft,
                                          widthFactor: p.health / 100,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: p.health >= 90 ? AppColors.green600 : p.health >= 70 ? AppColors.yellow600 : AppColors.red600,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text('${p.health}%', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.slate900)),
                                  ]),
                          ),
                          DataCell(Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.model, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.slate900)),
                              Text(p.manufacturer, style: const TextStyle(fontSize: 12, color: AppColors.slate600)),
                            ],
                          )),
                          DataCell(Text(_formatDate(p.installDate), style: const TextStyle(fontSize: 13, color: AppColors.slate600))),
                          DataCell(Text(p.firmwareVersion, style: const TextStyle(fontFamily: 'monospace', fontSize: 13, color: AppColors.slate600))),
                        ]);
                      }).toList(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Plug-and-Play Info
              _card(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(color: AppColors.green50, borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.add, size: 20, color: AppColors.green600),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Plug-and-Play Panel Expansion', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate900)),
                          const SizedBox(height: 8),
                          const Text('New panels are automatically detected when connected. The system will:', style: TextStyle(fontSize: 14, color: AppColors.slate600)),
                          const SizedBox(height: 12),
                          ...['Detect and identify the panel via serial number', 'Run automatic calibration and health check', 'Integrate into topology optimization', 'Begin real-time monitoring within 5 minutes']
                              .map((t) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.only(top: 2),
                                          child: Icon(Icons.check_circle_outline, size: 16, color: AppColors.green600),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(child: Text(t, style: const TextStyle(fontSize: 14, color: AppColors.slate600))),
                                      ],
                                    ),
                                  )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),

        // Add Panel Modal
        if (_showAddPanel)
          GestureDetector(
            onTap: () => setState(() => _showAddPanel = false),
            child: Container(
              color: Colors.black54,
              child: Center(
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    width: 480,
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Add New Panel', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.slate900)),
                        const SizedBox(height: 16),
                        // QR Code scanner zone
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.slate50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.slate300, width: 2, strokeAlign: BorderSide.strokeAlignInside),
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.qr_code, size: 48, color: AppColors.slate400),
                              const SizedBox(height: 12),
                              const Text('Scan QR Code or Serial Number', style: TextStyle(fontWeight: FontWeight.w500, color: AppColors.slate900)),
                              const SizedBox(height: 4),
                              const Text('Use your device camera to scan the panel identifier', style: TextStyle(fontSize: 12, color: AppColors.slate600)),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.green600,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: const Text('Open Scanner'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Divider with "or"
                        Row(
                          children: [
                            const Expanded(child: Divider(color: AppColors.slate300)),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text('or', style: TextStyle(fontSize: 14, color: AppColors.slate600)),
                            ),
                            const Expanded(child: Divider(color: AppColors.slate300)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Manual Entry
                        const Text('Manual Entry', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.slate700)),
                        const SizedBox(height: 8),
                        TextField(
                          decoration: InputDecoration(
                            hintText: 'Enter serial number (e.g., SP-2026-XXX-XXXX)',
                            hintStyle: const TextStyle(color: AppColors.slate400, fontSize: 14),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.slate300)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.slate300)),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.green500, width: 2)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Buttons
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => setState(() => _showAddPanel = false),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.slate700,
                                  backgroundColor: AppColors.slate100,
                                  side: BorderSide.none,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: const Text('Cancel'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.green600,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: const Text('Add Panel'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Map<String, dynamic> _statusConfig(String status) {
    switch (status) {
      case 'active':
        return {'icon': Icons.check_circle_outline, 'color': AppColors.green600, 'bg': AppColors.green50, 'badge': BadgeStatus.healthy};
      case 'new':
        return {'icon': Icons.add, 'color': AppColors.blue600, 'bg': AppColors.blue50, 'badge': BadgeStatus.info};
      case 'offline':
        return {'icon': Icons.cancel_outlined, 'color': AppColors.slate600, 'bg': AppColors.slate50, 'badge': BadgeStatus.offline};
      case 'calibrating':
        return {'icon': Icons.radio, 'color': AppColors.yellow600, 'bg': AppColors.yellow50, 'badge': BadgeStatus.warning};
      default:
        return {'icon': Icons.check_circle_outline, 'color': AppColors.slate600, 'bg': AppColors.slate50, 'badge': BadgeStatus.info};
    }
  }

  String _formatDate(String isoDate) {
    final d = DateTime.parse(isoDate);
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  Widget _statCard(String label, String value, Color valueColor) {
    return _card(
      padding: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: AppColors.slate600)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: valueColor)),
        ],
      ),
    );
  }

  static Widget _card({required Widget child, double padding = 24}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.slate200)),
      child: child,
    );
  }

  static Widget _gridRow({required int cols, required double spacing, required List<Widget> children}) {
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
      rows.add(Row(crossAxisAlignment: CrossAxisAlignment.start, children: rowChildren));
    }
    return Column(children: rows);
  }
}
