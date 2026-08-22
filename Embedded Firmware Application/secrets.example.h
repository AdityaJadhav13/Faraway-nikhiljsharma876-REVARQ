// ============================================================================
//  REVARQ — Wi-Fi credentials
// ----------------------------------------------------------------------------
//  Copy this file to `secrets.h` and fill in the credentials of the network
//  the controller should join. `secrets.h` is gitignored and never committed.
//
//      cp secrets.example.h secrets.h
//
//  Wi-Fi carries telemetry and the SCADA dashboard only. It is NOT on the
//  Round 2 critical control path — see docs, §6 "Modbus RTU over RS485".
// ============================================================================

#pragma once

#define WIFI_SSID     "YOUR_WIFI_SSID"
#define WIFI_PASSWORD "YOUR_WIFI_PASSWORD"
