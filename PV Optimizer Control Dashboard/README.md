# PV Optimizer Control Dashboard

### Solar Intelligence Platform — An Autonomous Solar Array Control & Optimization System

> **FAR AWAY 2026 — Track: Agentic & Autonomous Systems**

A cross-platform Flutter application that **autonomously monitors, decides, and acts** on a live solar panel array. It connects to an ESP32 microcontroller over a JSON API for real-time hardware telemetry, runs an on-device decision engine that continuously evaluates the array, and self-heals when hardware drops offline — falling back to a live physics-based simulation so the system never goes dark.

---

## Why this is an Autonomous System

This is **not** a passive dashboard. The platform closes the perceive → decide → act loop on its own:

| Autonomy capability | What the system does without a human |
|---|---|
| **Perceive** | Polls live ESP32 telemetry every 3s — per-panel voltage, current, temperature, efficiency, battery SOC, and topology state. |
| **Decide** | A deterministic, rule-based decision engine (`AiService`) evaluates every panel against engineering thresholds — underperformance, overheating, efficiency drops, low battery, low production — and ranks the resulting insights by severity. |
| **Act (AUTO mode)** | In AUTO mode the system manages the array itself: panels and topology (series / parallel / hybrid / bypass) are reconfigured for current conditions, and manual operator commands are **locked out** to prevent unsafe interference. |
| **Predict** | A predictive shading model forecasts incoming shade events and surfaces pre-emptive optimization actions *before* output drops. |
| **Self-heal** | A polling watchdog detects consecutive failures, backs off automatically, and a seamless simulation fallback keeps the control loop alive when the ESP32 is unreachable. |
| **Stay safe** | The autonomous layer **never blindly fires destructive commands** — emergency shutdown, fault states, and in-flight-command guards gate every action. Insights are surfaced; the operator retains override authority in MANUAL mode. |

**Design principle:** the agent surfaces *traceable* decisions — every insight maps back to a specific sensor reading — so the autonomy is auditable, not a black box.

---

## Features

### Autonomous Monitoring & Control
- **AUTO / MANUAL modes** — in AUTO the system self-manages topology and panel state; MANUAL hands control back to the operator
- **Dynamic Topology Switching** — series, parallel, hybrid, and bypass reconfiguration based on live conditions
- **Master Control Panel** — power on/off, mode switching, emergency shutdown
- **Live Panel Grid** — per-panel voltage, current, temperature, efficiency, and health status
- **Power Flow Visualization** — animated PV → MPPT → Battery → Load energy flow diagram
- **SCADA Overview** — supervisory control overview of the full array state
- **Status Banners & Alerts** — real-time health, fault detection, and event logging

### Decision & Intelligence Engine
- **Rule-Based Insight Engine** — deterministic analysis of live telemetry (underperformance, overheating, low battery, efficiency drops), severity-ranked
- **Predictive Shading Analysis** — forecasts shade events and recommends pre-emptive optimization
- **Power Forecasting** — production forecasting from historical telemetry trends
- **Natural Language Summaries** — AI-generated status reports (local engine + optional LLM integration)
- **Traceable insights** — every recommendation is tied to a specific sensor value

### Analytics & Diagnostics
- **Energy Analytics** — daily/lifetime production tracking and panel health breakdown
- **System Performance Charts** — interactive visualization via `fl_chart`
- **Panel Registry** — full panel inventory with health classification
- **System Reliability Dashboard** — uptime, fault counts, and diagnostic metrics

### Resilience & Architecture
- **ESP32 Hardware Integration** — real-time JSON API with automatic reconnection
- **Self-healing Simulation Fallback** — physics-based simulated array when the ESP32 is unreachable
- **Polling Watchdog** — automatic back-off after consecutive failures
- **Demo Mode** — runtime-swappable mock service for presentations
- **Provider State Management** — single `SystemProvider` as the source of truth
- **Responsive Dark-Theme UI** — adaptive layouts for mobile, tablet, and desktop
- **Zone-guarded Error Recovery** — render-error fallback and automatic polling recovery

---

## System Architecture

```
                ┌──────────────────────────────────────────────┐
                │            ESP32 (6-panel array)              │
                │   sensors → WebServer  GET /api  (JSON)       │
                └───────────────────┬──────────────────────────┘
                                    │  telemetry (3s poll)
                                    ▼
   ┌──────────────────────────────────────────────────────────────────┐
   │                         SolarService layer                        │
   │   EspHtmlService (live)   ◄──auto-fallback──►   MockService (sim)  │
   └───────────────────────────────┬──────────────────────────────────┘
                                    │  SystemModel snapshots
                                    ▼
   ┌──────────────────────────────────────────────────────────────────┐
   │                          SystemProvider                           │
   │   PERCEIVE → state │ watchdog │ command guards │ event log         │
   └───────────────┬──────────────────────────┬───────────────────────┘
                   │                          │
        DECIDE     ▼                          ▼   ACT
   ┌─────────────────────────┐     ┌──────────────────────────────┐
   │        AiService         │     │  Control API (AUTO / MANUAL)  │
   │  rule-based insights     │     │  topology / panel / master   │
   │  shading prediction      │     │  emergency shutdown          │
   │  forecasting             │     │  safety guards               │
   └─────────────────────────┘     └──────────────────────────────┘
                   │                          │
                   └───────────► UI ◄─────────┘
                        13 screens · SCADA · charts · alerts
```

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart SDK `^3.9.2`) |
| State Management | Provider |
| Charts | fl_chart |
| Typography | Google Fonts |
| HTTP | `http` package / `dart:io` HttpClient |
| Hardware | ESP32 (Arduino C++) JSON API over Wi-Fi |
| Platforms | Android, iOS, macOS, Web, Linux, Windows |

---

## Project Structure

```
.
├── lib/                              # Flutter application
│   ├── main.dart                     # Entry point, zone-guarded error handling
│   ├── core/
│   │   ├── constants/app_constants.dart   # API URLs, thresholds, modes, topologies
│   │   ├── logger.dart                    # Structured logging
│   │   └── theme/                         # Color system + theme
│   ├── models/                       # SystemModel, PanelModel, InsightModel, SystemEvent
│   ├── providers/
│   │   └── system_provider.dart      # Central state, polling, command API, guards, watchdog
│   ├── services/
│   │   ├── solar_service.dart        # Abstract service interface
│   │   ├── esp_html_service.dart     # ESP32 JSON API + simulation fallback
│   │   ├── mock_service.dart         # Demo/sim data
│   │   ├── ai_service.dart           # Rule-based decision & insight engine
│   │   └── hardware_service.dart     # Hardware abstraction
│   ├── screens/                      # 13 screens (control, monitoring, AI, analytics, SCADA, …)
│   └── widgets/                      # Reusable UI (SCADA overview, power flow, panel cards, …)
├── esp32/
│   └── solar_monitor_6_panel_http/   # ESP32 firmware (Arduino sketch, 6-panel HTTP monitor)
├── scripts/                          # Build/scaffolding helper scripts
├── android/ ios/ macos/ web/ linux/ windows/   # Platform runners
└── pubspec.yaml
```

---

## Hardware

The firmware lives in [esp32/solar_monitor_6_panel_http/](esp32/solar_monitor_6_panel_http/). It runs a Wi-Fi `WebServer` on the ESP32 that samples a 6-panel array and serves telemetry as JSON at `GET /api`:

```json
{
  "master_on": true,
  "mode": "AUTO",
  "topology": "hybrid",
  "panels": [
    {"id": 0, "voltage": 38.2, "current": 9.1, "temperature": 42, "is_on": true}
  ]
}
```

**No hardware on hand?** The app automatically falls back to a physics-based simulation (live, fluctuating virtual panels) the moment the ESP32 is unreachable — so the full autonomous control loop is demonstrable with zero hardware. **Demo Mode** can also be toggled at runtime from the Settings screen.

---

## Getting Started

### Prerequisites
- **Flutter SDK** `^3.9.2` — [Install Flutter](https://docs.flutter.dev/get-started/install)
- Platform tooling for your target (Xcode / Android Studio / Chrome / desktop toolchains)

### Run

```bash
# 1. Clone
git clone https://github.com/AdityaJadhav13/PV-Optimizer-Control-Dashboard.git
cd PV-Optimizer-Control-Dashboard

# 2. Verify your toolchain
flutter doctor

# 3. Install dependencies
flutter pub get

# 4. Launch (no hardware required — simulation kicks in automatically)
flutter run -d macos      # or: -d chrome, -d android, -d ios
flutter devices           # list all available targets
```

### Flash the ESP32 (optional)
Open [esp32/solar_monitor_6_panel_http/solar_monitor_6_panel_http.ino](esp32/solar_monitor_6_panel_http/solar_monitor_6_panel_http.ino) in the Arduino IDE, set your Wi-Fi credentials, and upload. Then point the app at the board's IP.

---

## Configuration

Key settings in [lib/core/constants/app_constants.dart](lib/core/constants/app_constants.dart):

| Constant | Description |
|---|---|
| `apiBaseUrl` | ESP32 IP address (`http://<ESP32_IP>`) |
| `refreshIntervalSeconds` | Telemetry polling interval (default `3`) |
| `httpTimeoutSeconds` | HTTP request timeout |
| `disconnectTimeoutSeconds` | Seconds before marking the device offline |
| `totalPanels` | Expected panel count |

---

## Build for Production

```bash
flutter build apk          # Android APK
flutter build appbundle    # Android App Bundle
flutter build ios          # iOS
flutter build macos        # macOS
flutter build web          # Web
```

---

## Roadmap

- Closed-loop autonomous topology actuation driven directly by the decision engine
- Reinforcement-learning optimizer for topology selection under variable irradiance
- Fleet view — multiple arrays under one supervisory agent
- On-device anomaly detection for early fault prediction

---

## Built for FAR AWAY 2026

**Track:** Agentic & Autonomous Systems — *intelligent systems that can think, decide, and act independently.*

This project builds a real, working autonomous control system for solar energy: it perceives live hardware, decides via a traceable engineering decision engine, acts within hard safety guards, and recovers on its own when the world misbehaves.
