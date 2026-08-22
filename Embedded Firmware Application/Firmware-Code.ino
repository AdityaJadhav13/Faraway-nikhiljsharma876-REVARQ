/*
 ================================================================
 DYNAMIC PV ARRAY TOPOLOGY OPTIMIZER
 FINAL INTEGRATED ESP32 FIRMWARE
 ================================================================

 HARDWARE
 ------------------------------------------------
 ESP32
 6 x PV Panels
 6 x INA219
 1 x TCA9548A
 16 x Relay Modules
 Wi-Fi Dashboard

 ------------------------------------------------
 I2C
 ------------------------------------------------
 ESP32 SDA = GPIO21
 ESP32 SCL = GPIO22

 TCA9548A = 0x70

 PV1 -> CH0 -> INA219 0x40
 PV2 -> CH1 -> INA219 0x40
 PV3 -> CH2 -> INA219 0x40
 PV4 -> CH3 -> INA219 0x40
 PV5 -> CH4 -> INA219 0x40
 PV6 -> CH5 -> INA219 0x40

 ------------------------------------------------
 TOPOLOGIES
 ------------------------------------------------
 OFF / SAFE
 6P
 2S3P
 3S2P
 AUTO

 ------------------------------------------------
 RELAY LOGIC
 ------------------------------------------------
 ACTIVE LOW

 LOW  = ON
 HIGH = OFF

 ================================================================
*/

#include <WiFi.h>
#include <WebServer.h>
#include <Wire.h>
#include <Adafruit_INA219.h>

// ================================================================
// WIFI SETTINGS
// ================================================================

// Credentials live in secrets.h (gitignored). Copy secrets.example.h first.
#include "secrets.h"

const char* ssid = WIFI_SSID;
const char* password = WIFI_PASSWORD;

WebServer server(80);

// ================================================================
// WIFI STATE
// ================================================================

String wifiState = "DISCONNECTED";
String wifiMessage = "WiFi not connected";

unsigned long lastWifiAttemptMs = 0;
unsigned long wifiReconnectCount = 0;

bool manualWifiReconnectRequested = false;

const unsigned long WIFI_RECONNECT_TIMEOUT = 15000;

// ================================================================
// I2C SETTINGS
// ================================================================

#define SDA_PIN 21
#define SCL_PIN 22

#define TCA_ADDRESS 0x70

// ================================================================
// PANEL CONFIGURATION
// ================================================================

const int TOTAL_PANELS = 6;

// TCA channels
const uint8_t TCA_CHANNEL[TOTAL_PANELS] = {
  0, 1, 2, 3, 4, 5
};

// All sensors were detected on their individual
// TCA channels at address 0x40
const uint8_t INA_ADDR[TOTAL_PANELS] = {
  0x40,
  0x40,
  0x40,
  0x40,
  0x40,
  0x40
};

// ================================================================
// INA219 OBJECTS
// ================================================================

Adafruit_INA219 ina1(INA_ADDR[0]);
Adafruit_INA219 ina2(INA_ADDR[1]);
Adafruit_INA219 ina3(INA_ADDR[2]);
Adafruit_INA219 ina4(INA_ADDR[3]);
Adafruit_INA219 ina5(INA_ADDR[4]);
Adafruit_INA219 ina6(INA_ADDR[5]);

Adafruit_INA219* sensors[TOTAL_PANELS] = {
  &ina1,
  &ina2,
  &ina3,
  &ina4,
  &ina5,
  &ina6
};

// ================================================================
// PANEL DATA
// ================================================================

float voltage[TOTAL_PANELS] = {0};
float currentA[TOTAL_PANELS] = {0};
float powerW[TOTAL_PANELS] = {0};

float filteredVoltage[TOTAL_PANELS] = {0};

bool panelFault[TOTAL_PANELS] = {
  false, false, false,
  false, false, false
};

// ================================================================
// PANEL THRESHOLDS
// ================================================================

const float OFF_THRESHOLD = 0.25f;

const float LOW_OUTPUT_THRESHOLD = 2.0f;

const float RECOVERY_THRESHOLD = 2.40f;

// Filtering
const float FILTER_ALPHA = 0.35f;

// ================================================================
// RELAY GPIO MAPPING
// ================================================================

const int TOTAL_RELAYS = 16;

const int relayPins[TOTAL_RELAYS] = {

  16, // K1
  17, // K2
  18, // K3
  19, // K4
  23, // K5

  25, // K6
  26, // K7
  27, // K8
  32, // K9
  33, // K10

  14, // K11
  13, // K12
  4,  // K13
  2,  // K14
  15, // K15
  5   // K16
};

// Relay modules are ACTIVE LOW
const int RELAY_ON = LOW;
const int RELAY_OFF = HIGH;

// ================================================================
// TOPOLOGY
// ================================================================

enum Topology {

  TOPOLOGY_OFF,

  TOPOLOGY_6P,

  TOPOLOGY_2S3P,

  TOPOLOGY_3S2P
};

Topology currentTopology = TOPOLOGY_OFF;

// ================================================================
// SYSTEM STATE
// ================================================================

String currentMode = "AUTO";

String switchState = "stable";

String controlSource = "auto";

String decisionReason = "SYSTEM_START";

unsigned long lastSwitchTs = 0;

// ================================================================
// TIMING
// ================================================================

const unsigned long SENSOR_INTERVAL = 2000;

const unsigned long SWITCH_DEAD_TIME = 150;

const unsigned long MIN_TOPOLOGY_HOLD_TIME = 8000;

unsigned long lastSensorRead = 0;

unsigned long lastTopologyChangeMs = 0;

// ================================================================
// AUTO MODE FILTERING
// ================================================================

int lowOutputCounter[TOTAL_PANELS] = {0};

const int LOW_CONFIRM_COUNT = 3;

// ================================================================
// TCA9548A CHANNEL SELECT
// ================================================================

bool selectTCAChannel(uint8_t channel) {

  if (channel > 7) {
    return false;
  }

  Wire.beginTransmission(TCA_ADDRESS);

  Wire.write(1 << channel);

  byte error = Wire.endTransmission();

  delay(4);

  return error == 0;
}

// ================================================================
// TCA ALL CHANNELS OFF
// ================================================================

void disableTCA() {

  Wire.beginTransmission(TCA_ADDRESS);

  Wire.write(0);

  Wire.endTransmission();
}

// ================================================================
// CHECK TCA
// ================================================================

bool checkTCA() {

  Wire.beginTransmission(TCA_ADDRESS);

  return Wire.endTransmission() == 0;
}

// ================================================================
// RELAY FUNCTIONS
// ================================================================

void relayON(int relayNumber) {

  if (
    relayNumber < 1 ||
    relayNumber > TOTAL_RELAYS
  ) {
    return;
  }

  digitalWrite(
    relayPins[relayNumber - 1],
    RELAY_ON
  );
}

// ------------------------------------------------

void relayOFF(int relayNumber) {

  if (
    relayNumber < 1 ||
    relayNumber > TOTAL_RELAYS
  ) {
    return;
  }

  digitalWrite(
    relayPins[relayNumber - 1],
    RELAY_OFF
  );
}

// ------------------------------------------------

bool relayIsOn(int relayNumber) {

  if (
    relayNumber < 1 ||
    relayNumber > TOTAL_RELAYS
  ) {
    return false;
  }

  return (
    digitalRead(
      relayPins[relayNumber - 1]
    ) == RELAY_ON
  );
}

// ================================================================
// ALL RELAYS OFF
// ================================================================

void allRelaysOff() {

  for (
    int i = 0;
    i < TOTAL_RELAYS;
    i++
  ) {

    digitalWrite(
      relayPins[i],
      RELAY_OFF
    );
  }
}

// ================================================================
// RELAY SAFETY VALIDATOR
// ================================================================

bool validateRelayPattern(
  const bool pattern[]
) {

  /*
   Forbidden combinations:

   K1 + K6
   K2 + K7
   K3 + K8
   K4 + K9
   K5 + K10
  */

  for (int i = 0; i < 5; i++) {

    if (
      pattern[i] &&
      pattern[i + 5]
    ) {

      Serial.println();

      Serial.print(
        "SAFETY INTERLOCK: K"
      );

      Serial.print(i + 1);

      Serial.print(
        " and K"
      );

      Serial.print(i + 6);

      Serial.println(
        " cannot be ON together!"
      );

      return false;
    }
  }

  return true;
}

// ================================================================
// TOPOLOGY NAME
// ================================================================

String topologyName(
  Topology topology
) {

  switch (topology) {

    case TOPOLOGY_6P:

      return "6P";

    case TOPOLOGY_2S3P:

      return "2S3P";

    case TOPOLOGY_3S2P:

      return "3S2P";

    default:

      return "OFF";
  }
}

// ================================================================
// APPLY TOPOLOGY
// ================================================================

bool applyTopology(
  const bool pattern[],
  Topology requestedTopology
) {

  // ------------------------------------------------
  // Already running this topology
  // ------------------------------------------------

  if (
    requestedTopology ==
    currentTopology
  ) {

    return true;
  }

  // ------------------------------------------------
  // SAFETY VALIDATION
  // ------------------------------------------------

  if (
    !validateRelayPattern(pattern)
  ) {

    Serial.println(
      "TOPOLOGY REJECTED"
    );

    allRelaysOff();

    currentTopology =
      TOPOLOGY_OFF;

    switchState = "stable";

    decisionReason =
      "RELAY_INTERLOCK_ERROR";

    return false;
  }

  Serial.println();

  Serial.println(
    "================================"
  );

  Serial.print(
    "SWITCHING "
  );

  Serial.print(
    topologyName(
      currentTopology
    )
  );

  Serial.print(" -> ");

  Serial.println(
    topologyName(
      requestedTopology
    )
  );

  // ------------------------------------------------
  // BREAK
  // ------------------------------------------------

  switchState = "switching";

  allRelaysOff();

  delay(
    SWITCH_DEAD_TIME
  );

  // ------------------------------------------------
  // BUILD LINKS + RETURNS FIRST
  // K1-K10
  // ------------------------------------------------

  for (
    int i = 0;
    i < 10;
    i++
  ) {

    if (pattern[i]) {

      digitalWrite(
        relayPins[i],
        RELAY_ON
      );
    }
  }

  delay(50);

  // ------------------------------------------------
  // CONNECT OUTPUT BUS LAST
  // K11-K16
  // ------------------------------------------------

  for (
    int i = 10;
    i < 16;
    i++
  ) {

    if (pattern[i]) {

      digitalWrite(
        relayPins[i],
        RELAY_ON
      );
    }
  }

  // ------------------------------------------------
  // FINISHED
  // ------------------------------------------------

  currentTopology =
    requestedTopology;

  switchState =
    "stable";

  lastSwitchTs =
    millis() / 1000UL;

  lastTopologyChangeMs =
    millis();

  Serial.print(
    "TOPOLOGY ACTIVE: "
  );

  Serial.println(
    topologyName(
      currentTopology
    )
  );

  Serial.println(
    "================================"
  );

  return true;
}

// ================================================================
// OFF / SAFE
// ================================================================

void modeOFF() {

  switchState =
    "switching";

  allRelaysOff();

  delay(
    SWITCH_DEAD_TIME
  );

  currentTopology =
    TOPOLOGY_OFF;

  switchState =
    "stable";

  lastSwitchTs =
    millis() / 1000UL;

  lastTopologyChangeMs =
    millis();

  Serial.println(
    "TOPOLOGY = SAFE / OFF"
  );
}

// ================================================================
// 6P
// ================================================================

void mode6P() {

  bool pattern[16] = {

    // K1-K5
    false,
    false,
    false,
    false,
    false,

    // K6-K10
    true,
    true,
    true,
    true,
    true,

    // K11-K16
    true,
    true,
    true,
    true,
    true,
    true
  };

  applyTopology(
    pattern,
    TOPOLOGY_6P
  );
}

// ================================================================
// 2S3P
// ================================================================

void mode2S3P() {

  bool pattern[16] = {

    // K1-K5
    true,
    false,
    true,
    false,
    true,

    // K6-K10
    false,
    true,
    false,
    true,
    false,

    // K11-K16
    false,
    true,
    false,
    true,
    false,
    true
  };

  applyTopology(
    pattern,
    TOPOLOGY_2S3P
  );
}

// ================================================================
// 3S2P
// ================================================================

void mode3S2P() {

  bool pattern[16] = {

    // K1-K5
    true,
    true,
    false,
    true,
    true,

    // K6-K10
    false,
    false,
    true,
    false,
    false,

    // K11-K16
    false,
    false,
    true,
    false,
    false,
    true
  };

  applyTopology(
    pattern,
    TOPOLOGY_3S2P
  );
}

// ================================================================
// INITIALIZE SENSORS
// ================================================================

void initializeSensors() {

  Serial.println();

  Serial.println(
    "Initializing INA219 sensors..."
  );

  for (
    int i = 0;
    i < TOTAL_PANELS;
    i++
  ) {

    selectTCAChannel(
      TCA_CHANNEL[i]
    );

    delay(10);

    if (
      !sensors[i]->begin()
    ) {

      panelFault[i] =
        true;

      Serial.print("PV");
      Serial.print(i + 1);

      Serial.println(
        " INA219 NOT FOUND"
      );
    }

    else {

      panelFault[i] =
        false;

      Serial.print("PV");
      Serial.print(i + 1);

      Serial.print(
        " INA219 FOUND @ 0x"
      );

      Serial.println(
        INA_ADDR[i],
        HEX
      );
    }
  }

  disableTCA();
}

// ================================================================
// READ PANELS
// ================================================================

void readPanels() {

  for (
    int i = 0;
    i < TOTAL_PANELS;
    i++
  ) {

    // ------------------------------------------------
    // Select sensor
    // ------------------------------------------------

    if (
      !selectTCAChannel(
        TCA_CHANNEL[i]
      )
    ) {

      panelFault[i] =
        true;

      voltage[i] = 0;

      currentA[i] = 0;

      powerW[i] = 0;

      continue;
    }

    delay(5);

    // ------------------------------------------------
    // Check INA219 response
    // ------------------------------------------------

    Wire.beginTransmission(
      INA_ADDR[i]
    );

    if (
      Wire.endTransmission() != 0
    ) {

      panelFault[i] =
        true;

      voltage[i] = 0;

      currentA[i] = 0;

      powerW[i] = 0;

      continue;
    }

    panelFault[i] =
      false;

    // ------------------------------------------------
    // Read INA219
    // ------------------------------------------------

    float busVoltage =
      sensors[i]->
      getBusVoltage_V();

    float shuntVoltage =
      sensors[i]->
      getShuntVoltage_mV();

    float current =
      sensors[i]->
      getCurrent_mA()
      / 1000.0f;

    // ------------------------------------------------
    // Panel-side voltage VIN+
    // ------------------------------------------------

    float panelVoltage =
      busVoltage +
      (
        shuntVoltage /
        1000.0f
      );

    // Current direction may reverse
    // depending on INA219 wiring
    if (current < 0) {

      current = -current;
    }

    voltage[i] =
      panelVoltage;

    currentA[i] =
      current;

    powerW[i] =
      panelVoltage *
      current;

    // ------------------------------------------------
    // FILTER
    // ------------------------------------------------

    if (
      filteredVoltage[i] == 0
    ) {

      filteredVoltage[i] =
        voltage[i];
    }

    else {

      filteredVoltage[i] =
        (
          FILTER_ALPHA *
          voltage[i]
        )
        +
        (
          (1.0f - FILTER_ALPHA) *
          filteredVoltage[i]
        );
    }
  }

  disableTCA();
}

// ================================================================
// PANEL STATUS
// ================================================================

String panelStatus(
  int index
) {

  if (
    panelFault[index]
  ) {

    return "SENSOR_FAULT";
  }

  if (
    voltage[index] <=
    OFF_THRESHOLD
  ) {

    return "OFF";
  }

  if (
    filteredVoltage[index] <
    LOW_OUTPUT_THRESHOLD
  ) {

    return "LOW_OUTPUT";
  }

  return "ACTIVE";
}

// ================================================================
// UPDATE PANEL HEALTH
// ================================================================

void updatePanelHealth() {

  for (
    int i = 0;
    i < TOTAL_PANELS;
    i++
  ) {

    if (
      panelFault[i]
    ) {

      lowOutputCounter[i] =
        LOW_CONFIRM_COUNT;

      continue;
    }

    if (
      filteredVoltage[i] >
      OFF_THRESHOLD
      &&
      filteredVoltage[i] <
      LOW_OUTPUT_THRESHOLD
    ) {

      if (
        lowOutputCounter[i] <
        LOW_CONFIRM_COUNT
      ) {

        lowOutputCounter[i]++;
      }
    }

    else if (
      filteredVoltage[i] >
      RECOVERY_THRESHOLD
    ) {

      lowOutputCounter[i] = 0;
    }
  }
}

// ================================================================
// COUNT HEALTHY PANELS
// ================================================================

int countHealthyPanels() {

  int count = 0;

  for (
    int i = 0;
    i < TOTAL_PANELS;
    i++
  ) {

    if (
      !panelFault[i]
      &&
      filteredVoltage[i] >=
      LOW_OUTPUT_THRESHOLD
    ) {

      count++;
    }
  }

  return count;
}

// ================================================================
// VOLTAGE SPREAD
// ================================================================

float calculateVoltageSpread() {

  float minV = 1000.0f;

  float maxV = 0.0f;

  int valid = 0;

  for (
    int i = 0;
    i < TOTAL_PANELS;
    i++
  ) {

    if (
      !panelFault[i]
      &&
      filteredVoltage[i] >
      OFF_THRESHOLD
    ) {

      if (
        filteredVoltage[i] <
        minV
      ) {

        minV =
          filteredVoltage[i];
      }

      if (
        filteredVoltage[i] >
        maxV
      ) {

        maxV =
          filteredVoltage[i];
      }

      valid++;
    }
  }

  if (
    valid < 2
  ) {

    return 0;
  }

  return (
    maxV - minV
  );
}

// ================================================================
// AUTO OPTIMIZER
// ================================================================

void autoOptimize() {

  if (
    currentMode != "AUTO"
  ) {

    return;
  }

  // ------------------------------------------------
  // Minimum hold time
  // ------------------------------------------------

  if (
    currentTopology !=
    TOPOLOGY_OFF
    &&
    millis() -
    lastTopologyChangeMs <
    MIN_TOPOLOGY_HOLD_TIME
  ) {

    return;
  }

  updatePanelHealth();

  int healthy =
    countHealthyPanels();

  int confirmedLow = 0;

  for (
    int i = 0;
    i < TOTAL_PANELS;
    i++
  ) {

    if (
      lowOutputCounter[i] >=
      LOW_CONFIRM_COUNT
    ) {

      confirmedLow++;
    }
  }

  // ------------------------------------------------
  // ALL HEALTHY
  // ------------------------------------------------

  if (
    healthy == 6
    &&
    confirmedLow == 0
  ) {

    decisionReason =
      "ALL_PANELS_HEALTHY";

    if (
      currentTopology !=
      TOPOLOGY_3S2P
    ) {

      mode3S2P();
    }
  }

  // ------------------------------------------------
  // MODERATE MISMATCH
  // ------------------------------------------------

  else if (
    healthy >= 4
    &&
    confirmedLow <= 2
  ) {

    decisionReason =
      "MODERATE_PANEL_MISMATCH";

    if (
      currentTopology !=
      TOPOLOGY_2S3P
    ) {

      mode2S3P();
    }
  }

  // ------------------------------------------------
  // HIGH MISMATCH
  // ------------------------------------------------

  else {

    decisionReason =
      "HIGH_PANEL_MISMATCH";

    if (
      currentTopology !=
      TOPOLOGY_6P
    ) {

      mode6P();
    }
  }
}

// ================================================================
// TOTAL PANEL POWER
// ================================================================

float totalPanelPower() {

  float total = 0;

  for (
    int i = 0;
    i < TOTAL_PANELS;
    i++
  ) {

    if (
      !panelFault[i]
    ) {

      total +=
        powerW[i];
    }
  }

  return total;
}

// ================================================================
// AVERAGE PANEL VOLTAGE
// ================================================================

float averagePanelVoltage() {

  float total = 0;

  int count = 0;

  for (
    int i = 0;
    i < TOTAL_PANELS;
    i++
  ) {

    if (
      !panelFault[i]
    ) {

      total +=
        voltage[i];

      count++;
    }
  }

  if (
    count == 0
  ) {

    return 0;
  }

  return total / count;
}

// ================================================================
// WIFI CONNECTION
// ================================================================

bool connectWifi(
  unsigned long timeoutMs
) {

  if (
    WiFi.status() ==
    WL_CONNECTED
  ) {

    wifiState =
      "CONNECTED";

    wifiMessage =
      "Successfully connected";

    return true;
  }

  wifiState =
    "CONNECTING";

  wifiMessage =
    "Trying to connect...";

  lastWifiAttemptMs =
    millis();

  wifiReconnectCount++;

  Serial.println();

  Serial.println(
    "================================"
  );

  Serial.println(
    "      WIFI CONNECTION"
  );

  Serial.println(
    "================================"
  );

  Serial.print(
    "Connecting to: "
  );

  Serial.println(ssid);

  WiFi.disconnect();

  delay(300);

  WiFi.mode(
    WIFI_STA
  );

  delay(100);

  WiFi.begin(
    ssid,
    password
  );

  unsigned long start =
    millis();

  Serial.print(
    "Connecting"
  );

  while (
    WiFi.status() !=
    WL_CONNECTED
    &&
    millis() - start <
    timeoutMs
  ) {

    delay(500);

    Serial.print(".");
  }

  Serial.println();

  // ------------------------------------------------
  // SUCCESS
  // ------------------------------------------------

  if (
    WiFi.status() ==
    WL_CONNECTED
  ) {

    wifiState =
      "CONNECTED";

    wifiMessage =
      "Successfully connected";

    Serial.println();

    Serial.println(
      "********************************"
    );

    Serial.println(
      " WIFI SUCCESSFULLY CONNECTED"
    );

    Serial.println(
      "********************************"
    );

    Serial.print(
      "SSID: "
    );

    Serial.println(
      WiFi.SSID()
    );

    Serial.print(
      "IP: "
    );

    Serial.println(
      WiFi.localIP()
    );

    Serial.print(
      "RSSI: "
    );

    Serial.print(
      WiFi.RSSI()
    );

    Serial.println(
      " dBm"
    );

    Serial.println(
      "********************************"
    );

    return true;
  }

  // ------------------------------------------------
  // FAILURE
  // ------------------------------------------------

  wifiState =
    "DISCONNECTED";

  wifiMessage =
    "Connection failed";

  Serial.println(
    "WIFI CONNECTION FAILED"
  );

  return false;
}

// ================================================================
// MANUAL WIFI RECONNECT
// ================================================================

bool reconnectWifi() {

  Serial.println();

  Serial.println(
    "================================"
  );

  Serial.println(
    " MANUAL WIFI RECONNECT"
  );

  Serial.println(
    "================================"
  );

  wifiState =
    "CONNECTING";

  wifiMessage =
    "Reconnecting...";

  WiFi.disconnect();

  delay(500);

  bool result =
    connectWifi(
      WIFI_RECONNECT_TIMEOUT
    );

  if (result) {

    Serial.println(
      "MANUAL RECONNECT SUCCESSFUL"
    );
  }

  else {

    Serial.println(
      "MANUAL RECONNECT FAILED"
    );
  }

  return result;
}

// ================================================================
// BUILD API JSON
// ================================================================

String buildApiPayload() {

  String payload;

  payload.reserve(3000);

  payload = "{";

  // ------------------------------------------------
  // MODE
  // ------------------------------------------------

  payload +=
    "\"mode\":\"" +
    currentMode +
    "\",";

  payload +=
    "\"topology\":\"" +
    topologyName(
      currentTopology
    ) +
    "\",";

  payload +=
    "\"switch_state\":\"" +
    switchState +
    "\",";

  payload +=
    "\"control_source\":\"" +
    controlSource +
    "\",";

  payload +=
    "\"decision_reason\":\"" +
    decisionReason +
    "\",";

  payload +=
    "\"last_switch_ts\":" +
    String(lastSwitchTs) +
    ",";

  payload +=
    "\"last_read_ms\":" +
    String(lastSensorRead) +
    ",";

  // ------------------------------------------------
  // WIFI
  // ------------------------------------------------

  payload +=
    "\"wifi\":{";

  payload +=
    "\"connected\":" +
    String(
      WiFi.status() ==
      WL_CONNECTED
      ? "true"
      : "false"
    )
    +
    ",";

  payload +=
    "\"state\":\"" +
    wifiState +
    "\",";

  payload +=
    "\"message\":\"" +
    wifiMessage +
    "\",";

  payload +=
    "\"ssid\":\"" +
    String(ssid) +
    "\",";

  if (
    WiFi.status() ==
    WL_CONNECTED
  ) {

    payload +=
      "\"ip\":\"" +
      WiFi.localIP().toString() +
      "\",";

    payload +=
      "\"rssi\":" +
      String(
        WiFi.RSSI()
      )
      +
      ",";
  }

  else {

    payload +=
      "\"ip\":\"\",";

    payload +=
      "\"rssi\":0,";
  }

  payload +=
    "\"reconnect_count\":" +
    String(
      wifiReconnectCount
    );

  payload += "},";

  // ------------------------------------------------
  // ARRAY DATA
  // ------------------------------------------------

  payload +=
    "\"array\":{";

  payload +=
    "\"panel_power_sum\":" +
    String(
      totalPanelPower(),
      3
    )
    +
    ",";

  payload +=
    "\"average_panel_voltage\":" +
    String(
      averagePanelVoltage(),
      2
    )
    +
    ",";

  payload +=
    "\"voltage_spread\":" +
    String(
      calculateVoltageSpread(),
      2
    );

  payload += "},";

  // ------------------------------------------------
  // RELAYS
  // ------------------------------------------------

  payload +=
    "\"relays\":[";

  for (
    int i = 1;
    i <= TOTAL_RELAYS;
    i++
  ) {

    if (
      i > 1
    ) {

      payload += ",";
    }

    payload +=
      relayIsOn(i)
      ? "true"
      : "false";
  }

  payload += "],";

  // ------------------------------------------------
  // PANELS
  // ------------------------------------------------

  payload +=
    "\"panels\":[";

  for (
    int i = 0;
    i < TOTAL_PANELS;
    i++
  ) {

    if (
      i > 0
    ) {

      payload += ",";
    }

    payload += "{";

    payload +=
      "\"id\":" +
      String(i + 1)
      +
      ",";

    payload +=
      "\"voltage\":" +
      String(
        voltage[i],
        2
      )
      +
      ",";

    payload +=
      "\"filtered_voltage\":" +
      String(
        filteredVoltage[i],
        2
      )
      +
      ",";

    payload +=
      "\"current\":" +
      String(
        currentA[i],
        3
      )
      +
      ",";

    payload +=
      "\"power\":" +
      String(
        powerW[i],
        3
      )
      +
      ",";

    payload +=
      "\"status\":\"" +
      panelStatus(i)
      +
      "\",";

    payload +=
      "\"sensor_fault\":" +
      String(
        panelFault[i]
        ? "true"
        : "false"
      );

    payload += "}";
  }

  payload += "],";

  // ------------------------------------------------
  // UPTIME
  // ------------------------------------------------

  payload +=
    "\"uptime_seconds\":" +
    String(
      millis() /
      1000UL
    );

  payload += "}";

  return payload;
}

// ================================================================
// CORS
// ================================================================

void addCorsHeaders() {

  server.sendHeader(
    "Access-Control-Allow-Origin",
    "*"
  );

  server.sendHeader(
    "Access-Control-Allow-Methods",
    "GET, OPTIONS"
  );

  server.sendHeader(
    "Access-Control-Allow-Headers",
    "Accept, Content-Type"
  );
}

// ================================================================
// OPTIONS
// ================================================================

void handleOptions() {

  addCorsHeaders();

  server.send(
    204,
    "text/plain",
    ""
  );
}

// ================================================================
// ROOT
// ================================================================

void handleRoot() {

  String body;

  body +=
    "Dynamic PV Array Optimizer ONLINE\n\n";

  body +=
    "API:\n";

  body +=
    "/api\n\n";

  body +=
    "Topology:\n";

  body +=
    "/api/topology?mode=auto\n";

  body +=
    "/api/topology?mode=6p\n";

  body +=
    "/api/topology?mode=2s3p\n";

  body +=
    "/api/topology?mode=3s2p\n";

  body +=
    "/api/topology?mode=off\n\n";

  body +=
    "WiFi:\n";

  body +=
    "/api/wifi/reconnect\n";

  addCorsHeaders();

  server.send(
    200,
    "text/plain",
    body
  );
}

// ================================================================
// API HANDLER
// ================================================================

void handleApi() {

  addCorsHeaders();

  server.send(
    200,
    "application/json",
    buildApiPayload()
  );
}

// ================================================================
// TOPOLOGY HANDLER
// ================================================================

void handleTopology() {

  if (
    !server.hasArg("mode")
  ) {

    addCorsHeaders();

    server.send(
      400,
      "application/json",
      "{\"error\":\"mode required\"}"
    );

    return;
  }

  String mode =
    server.arg("mode");

  mode.toLowerCase();

  // ------------------------------------------------
  // AUTO
  // ------------------------------------------------

  if (
    mode == "auto"
  ) {

    currentMode =
      "AUTO";

    controlSource =
      "auto";

    decisionReason =
      "AUTO_MODE_SELECTED";

    autoOptimize();
  }

  // ------------------------------------------------
  // OFF
  // ------------------------------------------------

  else if (
    mode == "off"
    ||
    mode == "safe"
  ) {

    currentMode =
      "MANUAL";

    controlSource =
      "remote";

    decisionReason =
      "MANUAL_SAFE_OFF";

    modeOFF();
  }

  // ------------------------------------------------
  // 6P
  // ------------------------------------------------

  else if (
    mode == "6p"
  ) {

    currentMode =
      "MANUAL";

    controlSource =
      "remote";

    decisionReason =
      "MANUAL_6P";

    mode6P();
  }

  // ------------------------------------------------
  // 2S3P
  // ------------------------------------------------

  else if (
    mode == "2s3p"
  ) {

    currentMode =
      "MANUAL";

    controlSource =
      "remote";

    decisionReason =
      "MANUAL_2S3P";

    mode2S3P();
  }

  // ------------------------------------------------
  // 3S2P
  // ------------------------------------------------

  else if (
    mode == "3s2p"
  ) {

    currentMode =
      "MANUAL";

    controlSource =
      "remote";

    decisionReason =
      "MANUAL_3S2P";

    mode3S2P();
  }

  else {

    addCorsHeaders();

    server.send(
      400,
      "application/json",
      "{\"error\":\"invalid topology\"}"
    );

    return;
  }

  addCorsHeaders();

  server.send(
    200,
    "application/json",
    buildApiPayload()
  );
}

// ================================================================
// WIFI RECONNECT API
// ================================================================

void handleWifiReconnect() {

  Serial.println(
    "Dashboard requested WiFi reconnect"
  );

  /*
   IMPORTANT:
   respond BEFORE disconnecting Wi-Fi.
  */

  addCorsHeaders();

  server.send(
    200,
    "application/json",
    "{\"status\":\"accepted\",\"message\":\"WiFi reconnection started\"}"
  );

  manualWifiReconnectRequested =
    true;
}

// ================================================================
// SERIAL PANEL REPORT
// ================================================================

void printPanelData() {

  Serial.println();

  Serial.println(
    "========================================"
  );

  Serial.println(
    "          PV ARRAY MONITOR"
  );

  Serial.println(
    "========================================"
  );

  for (
    int i = 0;
    i < TOTAL_PANELS;
    i++
  ) {

    Serial.print("PV");
    Serial.print(i + 1);

    Serial.print(": ");

    Serial.print(
      voltage[i],
      2
    );

    Serial.print(" V | ");

    Serial.print(
      currentA[i],
      3
    );

    Serial.print(" A | ");

    Serial.print(
      powerW[i],
      3
    );

    Serial.print(" W | ");

    Serial.println(
      panelStatus(i)
    );
  }

  Serial.println(
    "----------------------------------------"
  );

  Serial.print(
    "MODE: "
  );

  Serial.println(
    currentMode
  );

  Serial.print(
    "TOPOLOGY: "
  );

  Serial.println(
    topologyName(
      currentTopology
    )
  );

  Serial.print(
    "SWITCH STATE: "
  );

  Serial.println(
    switchState
  );

  Serial.print(
    "DECISION: "
  );

  Serial.println(
    decisionReason
  );

  Serial.print(
    "WiFi: "
  );

  Serial.println(
    wifiState
  );

  if (
    WiFi.status() ==
    WL_CONNECTED
  ) {

    Serial.print(
      "IP: "
    );

    Serial.println(
      WiFi.localIP()
    );
  }

  Serial.println(
    "========================================"
  );
}

// ================================================================
// SETUP
// ================================================================

void setup() {

  Serial.begin(115200);

  delay(1000);

  Serial.println();

  Serial.println(
    "========================================"
  );

  Serial.println(
    " DYNAMIC PV ARRAY TOPOLOGY OPTIMIZER"
  );

  Serial.println(
    " FINAL INTEGRATED CONTROLLER"
  );

  Serial.println(
    "========================================"
  );

  // ==================================================
  // INITIALIZE RELAYS OFF
  // ==================================================

  for (
    int i = 0;
    i < TOTAL_RELAYS;
    i++
  ) {

    digitalWrite(
      relayPins[i],
      RELAY_OFF
    );

    pinMode(
      relayPins[i],
      OUTPUT
    );

    digitalWrite(
      relayPins[i],
      RELAY_OFF
    );
  }

  allRelaysOff();

  currentTopology =
    TOPOLOGY_OFF;

  // ==================================================
  // START I2C
  // ==================================================

  Wire.begin(
    SDA_PIN,
    SCL_PIN,
    100000
  );

  delay(300);

  // ==================================================
  // CHECK TCA9548A
  // ==================================================

  if (
    checkTCA()
  ) {

    Serial.println(
      "TCA9548A FOUND @ 0x70"
    );

    initializeSensors();

    readPanels();
  }

  else {

    Serial.println(
      "!!! TCA9548A NOT FOUND !!!"
    );
  }

  // ==================================================
  // CONNECT WIFI
  // ==================================================

  connectWifi(15000);

  // ==================================================
  // HTTP ROUTES
  // ==================================================

  server.on(
    "/",
    HTTP_GET,
    handleRoot
  );

  server.on(
    "/api",
    HTTP_GET,
    handleApi
  );

  server.on(
    "/api",
    HTTP_OPTIONS,
    handleOptions
  );

  server.on(
    "/api/topology",
    HTTP_GET,
    handleTopology
  );

  server.on(
    "/api/topology",
    HTTP_OPTIONS,
    handleOptions
  );

  // ------------------------------------------------
  // WiFi reconnect
  // ------------------------------------------------

  server.on(
    "/api/wifi/reconnect",
    HTTP_GET,
    handleWifiReconnect
  );

  server.on(
    "/api/wifi/reconnect",
    HTTP_OPTIONS,
    handleOptions
  );

  // ==================================================
  // START HTTP SERVER
  // ==================================================

  server.begin();

  Serial.println();

  Serial.println(
    "HTTP SERVER STARTED"
  );

  if (
    WiFi.status() ==
    WL_CONNECTED
  ) {

    Serial.print(
      "API: http://"
    );

    Serial.print(
      WiFi.localIP()
    );

    Serial.println(
      "/api"
    );
  }

  // ==================================================
  // START SAFE
  // ==================================================

  currentMode =
    "AUTO";

  controlSource =
    "auto";

  decisionReason =
    "STARTUP_SAFE_OFF";

  Serial.println();

  Serial.println(
    "SYSTEM READY"
  );

  Serial.println(
    "STARTING IN SAFE/OFF"
  );
}

// ================================================================
// LOOP
// ================================================================

void loop() {

  // ==================================================
  // HTTP SERVER
  // ==================================================

  server.handleClient();

  // ==================================================
  // MANUAL WIFI RECONNECT
  // ==================================================

  if (
    manualWifiReconnectRequested
  ) {

    manualWifiReconnectRequested =
      false;

    delay(300);

    reconnectWifi();
  }

  // ==================================================
  // AUTO WIFI RECONNECT
  // ==================================================

  static unsigned long
    lastWifiRetry = 0;

  if (
    WiFi.status() !=
    WL_CONNECTED
  ) {

    wifiState =
      "DISCONNECTED";

    if (
      millis() -
      lastWifiRetry >
      10000
    ) {

      lastWifiRetry =
        millis();

      Serial.println(
        "Automatic WiFi reconnect..."
      );

      connectWifi(5000);
    }
  }

  else {

    wifiState =
      "CONNECTED";

    wifiMessage =
      "Successfully connected";
  }

  // ==================================================
  // SENSOR UPDATE
  // ==================================================

  if (
    millis() -
    lastSensorRead >=
    SENSOR_INTERVAL
  ) {

    lastSensorRead =
      millis();

    readPanels();

    updatePanelHealth();

    // =================================================
    // AUTO TOPOLOGY
    // =================================================

    if (
      currentMode ==
      "AUTO"
    ) {

      controlSource =
        "auto";

      autoOptimize();
    }

    // =================================================
    // SERIAL DATA
    // =================================================

    printPanelData();
  }
}