#include <WiFi.h>
#include <WebServer.h>

#define TRIG_PIN 5
#define ECHO_PIN 18

const char* AP_SSID = "ESP32_Parking";
const char* AP_PASSWORD = "12345678";

const int FLOOR_NUMBER = 1;
const int SLOT_NUMBER = 2;
const int OCCUPIED_DISTANCE_CM = 10;

WebServer server(80);

long duration = 0;
float distanceCm = -1;

float readDistance() {
  digitalWrite(TRIG_PIN, LOW);
  delayMicroseconds(2);

  digitalWrite(TRIG_PIN, HIGH);
  delayMicroseconds(10);

  digitalWrite(TRIG_PIN, LOW);

  long time = pulseIn(ECHO_PIN, HIGH, 30000);

  if (time == 0) {
    return -1;
  }

  return time * 0.0343 / 2.0;
}

void handleStatus() {
  String status;

  if (distanceCm < 0) {
    status = "sensor_error";
  } else if (distanceCm < OCCUPIED_DISTANCE_CM) {
    status = "occupied";
  } else {
    status = "empty";
  }

  String json = "{";
  json += "\"floor\":" + String(FLOOR_NUMBER) + ",";
  json += "\"slot\":" + String(SLOT_NUMBER) + ",";
  json += "\"distance_cm\":" + String(distanceCm, 1) + ",";
  json += "\"status\":\"" + status + "\"";
  json += "}";

  server.sendHeader("Access-Control-Allow-Origin", "*");
  server.send(200, "application/json", json);
}

void setup() {
  Serial.begin(115200);

  pinMode(TRIG_PIN, OUTPUT);
  pinMode(ECHO_PIN, INPUT);

  WiFi.softAP(AP_SSID, AP_PASSWORD);

  Serial.println("Smart Parking System");
  Serial.print("Connect to Wi-Fi: ");
  Serial.println(AP_SSID);

  Serial.print("ESP32 IP: ");
  Serial.println(WiFi.softAPIP());

  server.on("/status", HTTP_GET, handleStatus);

  server.begin();
  Serial.println("HTTP server started");
}

void loop() {
  distanceCm = readDistance();

  Serial.print("Distance: ");

  if (distanceCm < 0) {
    Serial.println("Sensor error");
  } else {
    Serial.print(distanceCm);
    Serial.println(" cm");
  }

  server.handleClient();

  delay(200);
}
