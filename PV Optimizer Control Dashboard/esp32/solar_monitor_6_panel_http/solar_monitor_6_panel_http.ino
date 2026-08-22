#include <WiFi.h>
#include <WebServer.h>
#include <Wire.h>
#include <Adafruit_INA219.h>

#define TCAADDR 0x70

// ---------- WIFI ----------
// Credentials live in secrets.h (gitignored). Copy secrets.example.h first.
#include "secrets.h"

const char* ssid = WIFI_SSID;
const char* password = WIFI_PASSWORD;

// ---------- RELAY PINS ----------
const int K1 = 16;
const int K2 = 17;
const int K3 = 18;
const int K4 = 19;
const int K5 = 23;
const int K6 = 25;
const int K7 = 26;
const int K8 = 27;
const int K9 = 32;
const int K10 = 33;
const int K11 = 14;
const int K12 = 13;

const int relayPins[12] = {K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12};

// ---------- PANEL DATA ----------
float voltage[6] = {0, 0, 0, 0, 0, 0};
float currentA[6] = {0, 0, 0, 0, 0, 0};
float powerW[6] = {0, 0, 0, 0, 0, 0};
bool panelFault[6] = {false, false, false, false, false, false};

const float SHADE_THRESHOLD = 2.0f;
const float OFF_THRESHOLD = 0.25f;

// ---------- RUNTIME STATE ----------
WebServer server(80);
Adafruit_INA219 ina219;

String currentMode = "AUTO";
String currentTopology = "hybrid";
String switchState = "stable";
String controlSource = "auto";
unsigned long lastSwitchTs = 0;
unsigned long lastReadMs = 0;

// ---------- MULTIPLEXER ----------
void selectChannel(uint8_t channel) {
  Wire.beginTransmission(TCAADDR);
  Wire.write(1 << channel);
  Wire.endTransmission();
}

// ---------- RELAY HELPERS ----------
void markSwitching() {
  switchState = "switching";
  lastSwitchTs = millis() / 1000UL;
}

void markStable() {
  switchState = "stable";
}

void allOff() {
  for (int i = 0; i < 12; i++) {
    digitalWrite(relayPins[i], HIGH); // active LOW relay board
  }
}

void seriesMode() {
  markSwitching();
  allOff();
  delay(120);

  digitalWrite(K1, LOW);
  digitalWrite(K2, LOW);
  digitalWrite(K3, LOW);
  digitalWrite(K4, LOW);
  digitalWrite(K5, LOW);
  digitalWrite(K9, LOW);

  currentTopology = "series";
  markStable();
}

void parallelMode() {
  markSwitching();
  allOff();
  delay(120);

  digitalWrite(K8, LOW);
  digitalWrite(K9, LOW);

  currentTopology = "parallel";
  markStable();
}

void threeSeriesTwoParallel() {
  markSwitching();
  allOff();
  delay(120);

  digitalWrite(K1, LOW);
  digitalWrite(K2, LOW);
  digitalWrite(K4, LOW);
  digitalWrite(K5, LOW);
  digitalWrite(K6, LOW);
  digitalWrite(K7, LOW);
  digitalWrite(K8, LOW);
  digitalWrite(K9, LOW);

  currentTopology = "hybrid";
  markStable();
}

void bypassPanel(int panel) {
  markSwitching();
  // Bypass relays available in your design
  if (panel == 1) digitalWrite(K10, LOW);
  if (panel == 3) digitalWrite(K11, LOW);
  if (panel == 6) digitalWrite(K12, LOW);
  markStable();
}

bool relayIsOn(int idx) {
  if (idx < 0 || idx >= 12) return false;
  return digitalRead(relayPins[idx]) == LOW;
}

// ---------- READ SENSORS ----------
void readPanels() {
  for (int i = 0; i < 6; i++) {
    selectChannel(i);
    delay(35);

    // Re-init on each mux channel for reliability
    if (!ina219.begin()) {
      panelFault[i] = true;
      voltage[i] = 0.0f;
      currentA[i] = 0.0f;
      powerW[i] = 0.0f;
      continue;
    }

    panelFault[i] = false;
    float v = ina219.getBusVoltage_V();
    float c = ina219.getCurrent_mA() / 1000.0f;
    if (c < 0.0f) c = 0.0f;

    voltage[i] = v;
    currentA[i] = c;
    powerW[i] = v * c;
  }

  lastReadMs = millis();
}

const char* panelStatus(int idx) {
  if (panelFault[idx]) return "FAULT";
  if (voltage[idx] <= OFF_THRESHOLD) return "OFF";
  if (voltage[idx] < SHADE_THRESHOLD) return "SHADED";
  return "ACTIVE";
}

// ---------- AUTO LOGIC ----------
void autoOptimize() {
  int shaded = -1;
  for (int i = 0; i < 6; i++) {
    if (!panelFault[i] && voltage[i] > OFF_THRESHOLD && voltage[i] < SHADE_THRESHOLD) {
      shaded = i + 1;
      break;
    }
  }

  // Base topology
  threeSeriesTwoParallel();

  // Optional bypass for known bypass-capable panels
  if (shaded == 1 || shaded == 3 || shaded == 6) {
    bypassPanel(shaded);
  }
}

// ---------- JSON ----------
String buildApiPayload() {
  String payload = "{";
  payload += "\"mode\":\"" + currentMode + "\",";
  payload += "\"topology\":\"" + currentTopology + "\",";
  payload += "\"switch_state\":\"" + switchState + "\",";
  payload += "\"control_source\":\"" + controlSource + "\",";
  payload += "\"last_switch_ts\":" + String(lastSwitchTs) + ",";
  payload += "\"last_read_ms\":" + String(lastReadMs) + ",";

  payload += "\"relays\":[";
  for (int i = 0; i < 12; i++) {
    if (i > 0) payload += ",";
    payload += relayIsOn(i) ? "true" : "false";
  }
  payload += "],";

  payload += "\"panels\":[";
  for (int i = 0; i < 6; i++) {
    if (i > 0) payload += ",";
    payload += "{";
    payload += "\"id\":" + String(i + 1) + ",";
    payload += "\"voltage\":" + String(voltage[i], 2) + ",";
    payload += "\"current\":" + String(currentA[i], 3) + ",";
    payload += "\"power\":" + String(powerW[i], 3) + ",";
    payload += "\"status\":\"" + String(panelStatus(i)) + "\"";
    payload += "}";
  }
  payload += "],";

  payload += "\"uptime_seconds\":" + String(millis() / 1000UL);
  payload += "}";
  return payload;
}

// ---------- CORS helper ----------
void addCorsHeaders() {
  server.sendHeader("Access-Control-Allow-Origin", "*");
  server.sendHeader("Access-Control-Allow-Methods", "GET, OPTIONS");
  server.sendHeader("Access-Control-Allow-Headers", "Accept, Content-Type");
}

void handleOptions() {
  addCorsHeaders();
  server.send(204);
}

// ---------- HTTP HANDLERS ----------
void handleRoot() {
  String body = "Solar monitor online\n";
  body += "Open /api for JSON output\n";
  body += "Optional control: /api/topology?mode=series|parallel|hybrid|auto\n";
  addCorsHeaders();
  server.send(200, "text/plain", body);
}

void handleApi() {
  String payload = buildApiPayload();
  addCorsHeaders();
  server.send(200, "application/json", payload);
}

void handleTopology() {
  String mode = server.hasArg("mode") ? server.arg("mode") : "";
  controlSource = "remote";

  if (mode == "series") {
    currentMode = "MANUAL";
    seriesMode();
  } else if (mode == "parallel") {
    currentMode = "MANUAL";
    parallelMode();
  } else if (mode == "hybrid") {
    currentMode = "MANUAL";
    threeSeriesTwoParallel();
  } else if (mode == "auto") {
    currentMode = "AUTO";
    controlSource = "auto";
  } else {
    addCorsHeaders();
    server.send(400, "application/json", "{\"error\":\"invalid mode\"}");
    return;
  }

  String payload = buildApiPayload();
  addCorsHeaders();
  server.send(200, "application/json", payload);
}

// ---------- WIFI ----------
bool connectWifi(unsigned long timeoutMs) {
  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid, password);

  Serial.print("Connecting to WiFi");
  const unsigned long start = millis();
  while (WiFi.status() != WL_CONNECTED && millis() - start < timeoutMs) {
    delay(500);
    Serial.print(".");
  }
  Serial.println();

  if (WiFi.status() == WL_CONNECTED) {
    Serial.print("WiFi Connected\nIP Address: ");
    Serial.println(WiFi.localIP());
    return true;
  }

  Serial.println("WiFi connect failed, running AP-less local mode");
  return false;
}

// ---------- SETUP ----------
void setup() {
  Serial.begin(115200);
  Wire.begin(21, 22);

  for (int i = 0; i < 12; i++) {
    pinMode(relayPins[i], OUTPUT);
  }

  allOff();
  readPanels();
  autoOptimize();

  connectWifi(15000);

  server.on("/", HTTP_GET, handleRoot);
  server.on("/api", HTTP_GET, handleApi);
  server.on("/api", HTTP_OPTIONS, handleOptions);
  server.on("/api/topology", HTTP_GET, handleTopology);
  server.on("/api/topology", HTTP_OPTIONS, handleOptions);
  server.begin();
  Serial.println("HTTP Server Started");
}

// ---------- LOOP ----------
void loop() {
  static unsigned long lastSample = 0;

  if (WiFi.status() != WL_CONNECTED) {
    static unsigned long lastRetry = 0;
    if (millis() - lastRetry > 5000) {
      lastRetry = millis();
      connectWifi(6000);
    }
  }

  if (millis() - lastSample >= 2000) {
    lastSample = millis();

    readPanels();
    if (currentMode == "AUTO") {
      controlSource = "auto";
      autoOptimize();
    }

    Serial.println("------ PANEL DATA ------");
    for (int i = 0; i < 6; i++) {
      Serial.print("Panel ");
      Serial.print(i + 1);
      Serial.print(" V=");
      Serial.print(voltage[i], 2);
      Serial.print(" I=");
      Serial.print(currentA[i], 3);
      Serial.print(" P=");
      Serial.print(powerW[i], 3);
      Serial.print(" STATUS=");
      Serial.println(panelStatus(i));
    }
  }

  server.handleClient();
}
