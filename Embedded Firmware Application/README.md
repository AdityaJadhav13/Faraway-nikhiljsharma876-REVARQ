# REVARQ — ESP32 Controller Firmware

The controller that closes the loop on the physical array. ~2,500 lines of C++ implementing
module-level sensing, health classification, greedy topology optimization, interlock-validated
switching and a JSON telemetry API.

## Hardware map

| Part | Count | Interface |
|---|---|---|
| ESP32 | 1 | — |
| PV modules (10 W, 12 V) | 6 | — |
| INA219 current/voltage sensor | 6 | I²C `0x40`, one per mux channel |
| TCA9548A I²C multiplexer | 1 | `0x70` — SDA `GPIO21`, SCL `GPIO22` |
| Relay modules | 16 | GPIO, **active LOW** (`LOW` = ON) |

`PV1…PV6` map to TCA channels `CH0…CH5`, each carrying an INA219 at `0x40`.

## Topologies

`OFF/SAFE` · `6P` · `2S3P` · `3S2P`, plus an `AUTO` mode that selects among them.

## Safety mechanisms

| Mechanism | Constant / function | Value |
|---|---|---|
| Relay interlock validation | `validateRelayPattern()` | Rejects K1+K6, K2+K7, K3+K8, K4+K9, K5+K10 |
| Break-before-make dead time | `SWITCH_DEAD_TIME` | 150 ms |
| Minimum topology hold | `MIN_TOPOLOGY_HOLD_TIME` | 8 s |
| Shading confirmation | `LOW_CONFIRM_COUNT` | 3 consecutive samples |
| Detection hysteresis | `LOW_OUTPUT_THRESHOLD` → `RECOVERY_THRESHOLD` | 2.0 V → 2.40 V |
| Sensor cadence | `SENSOR_INTERVAL` | 2 s |
| Measurement filter | `FILTER_ALPHA` (EMA) | 0.35 |

A pattern that fails interlock validation does **not** fall through — the array is driven to
`TOPOLOGY_OFF` and the reason is reported as `RELAY_INTERLOCK_ERROR`.

## HTTP API

Served on port 80. All routes also answer `OPTIONS` with CORS headers.

| Route | Method | Purpose |
|---|---|---|
| `/` | GET | Built-in status page |
| `/api` | GET | Full telemetry payload — per-panel V/I/P, health, topology, mode, faults |
| `/api/topology` | GET | Request a topology change |
| `/api/wifi/reconnect` | GET | Force a Wi-Fi reconnection attempt |

Wi-Fi carries telemetry and the dashboard only. It is **not** on the control path — the optimization
loop continues through a network outage.

## Build

```bash
cp secrets.example.h secrets.h    # fill in SSID + password
```

Open `Firmware-Code.ino` in the Arduino IDE, install the **Adafruit INA219** library, select your
ESP32 board, and flash.

`secrets.h` is gitignored and is never committed.
