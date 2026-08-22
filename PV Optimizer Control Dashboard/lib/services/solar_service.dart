import '../models/panel_model.dart';
import '../models/system_model.dart';

/// Canonical service abstraction for the Solar Intelligence Platform.
///
/// Both [MockService] (dev/demo) and the future [HttpHardwareService]
/// (ESP32 production) implement this interface.  The [SystemProvider] only
/// depends on [SolarService], so swapping data sources requires zero UI changes.
abstract class SolarService {
  /// Fetch the latest full system snapshot. Throws on unrecoverable error.
  Future<SystemModel> fetchSystemData();

  /// Send a generic control command.
  ///   [command] – e.g. 'master_on', 'set_mode', 'emergency_shutdown'
  ///   [payload] – optional arguments, e.g. {'panel_id': 2, 'state': false}
  /// Returns true if command was acknowledged.
  Future<bool> sendControlCommand(String command, {Map<String, dynamic>? payload});

  /// Ping the hardware controller. Returns true when reachable.
  Future<bool> checkConnection();

  /// Toggle a single panel relay by [id].
  /// Returns the updated [PanelModel], or null if the ID is unknown.
  Future<PanelModel?> togglePanel(int id, {required bool state});
}

/// Backwards-compatible alias — migrate to [SolarService] in new code.
typedef HardwareService = SolarService;
