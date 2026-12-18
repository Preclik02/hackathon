// PuckBot v2 - same controls as before, but safer on a weak power supply.
// Wi-Fi: "PuckBot" / 12345678  ->  http://192.168.4.1
//
// Changes vs v1:
//  - Wi-Fi starts FIRST, then the servo is switched on only when needed
//    (attach -> move -> detach), so there is no current spike at boot.
//  - Serial messages + blinking LED so you can see if the board is alive/rebooting.
//  - Optional brownout switch-off for TESTING (BROWNOUT_OFF).

#include <WiFi.h>
#include <WebServer.h>
#include <AccelStepper.h>
#include <ESP32Servo.h>
#include "soc/soc.h"
#include "soc/rtc_cntl_reg.h"

// ---- settings ----
#define BROWNOUT_OFF true       // true = board does NOT reset on voltage dips (testing only)
const char* AP_SSID = "PuckBot";
const char* AP_PASS = "12345678";
const int   AP_CHANNEL = 1;

const int SERVO_PIN = 23;
const int ANGLE_CLOSED = 0;
const int ANGLE_OPEN = 90;
const unsigned long OPEN_TIME_MS = 1500;

const float SPEED = 400.0;                 // steps/s, lower if the motor stalls
const unsigned long CMD_TIMEOUT_MS = 400;  // stops if the phone stops sending
const int LED_PIN = 2;                     // built-in LED on most ESP32 boards

// 28BYJ-48 via ULN2003: IN1=16, IN2=17, IN3=18, IN4=19 (coil order IN1,IN3,IN2,IN4)
AccelStepper stepper(AccelStepper::HALF4WIRE, 16, 18, 17, 19);
Servo gate;
WebServer server(80);

int dir = 0;
unsigned long lastCmd = 0;
unsigned long lastBeat = 0;

const char PAGE[] PROGMEM = R"HTML(
<!DOCTYPE html><html><head><meta name="viewport" content="width=device-width,initial-scale=1">
<style>button{font-size:2em;width:45%;height:3em;margin:2%;touch-action:none}</style></head><body>
<button id="l">&larr;</button><button id="r">&rarr;</button>
<button onclick="fetch('/drop').then(r=>r.text()).then(t=>s.innerText=t)" style="width:94%">DROP ALL</button>
<p id="s"></p>
<script>
let t;
function hold(id, d) {
  const b = document.getElementById(id);
  const go = () => fetch('/go?d=' + d).catch(() => {});
  const stop = () => { clearInterval(t); t = null; fetch('/go?d=0').catch(() => {}); };
  b.onpointerdown = () => { stop(); go(); t = setInterval(go, 150); };
  b.onpointerup = b.onpointerleave = b.onpointercancel = stop;
}
hold('l', -1);
hold('r', 1);
</script></body></html>
)HTML";

void stopStepper() {
  dir = 0;
  stepper.disableOutputs();   // coils off = no heat, no current
}

void setup() {
  if (BROWNOUT_OFF) WRITE_PERI_REG(RTC_CNTL_BROWN_OUT_REG, 0);

  pinMode(LED_PIN, OUTPUT);
  Serial.begin(115200);
  delay(300);
  Serial.println();
  Serial.println("PuckBot v2 booting");

  // --- Wi-Fi first ---
  WiFi.mode(WIFI_AP);
  bool ok = WiFi.softAP(AP_SSID, AP_PASS, AP_CHANNEL);
  delay(500);
  Serial.print("softAP started: ");
  Serial.println(ok ? "YES" : "NO");
  Serial.print("Address: ");
  Serial.println(WiFi.softAPIP());   // should be 192.168.4.1

  // --- stepper (outputs off until we move) ---
  stepper.setMaxSpeed(SPEED);
  stepper.disableOutputs();

  // --- servo timers are reserved but the servo is NOT powered yet ---
  ESP32PWM::allocateTimer(0);
  gate.setPeriodHertz(50);

  server.on("/", []() { server.send_P(200, "text/html", PAGE); });

  server.on("/go", []() {
    int d = server.arg("d").toInt();
    dir = (d > 0) ? 1 : (d < 0 ? -1 : 0);
    lastCmd = millis();
    server.send(200, "text/plain", "ok");
  });

  server.on("/drop", []() {
    stopStepper();
    gate.attach(SERVO_PIN, 500, 2400);   // servo only draws power now
    gate.write(ANGLE_OPEN);
    delay(OPEN_TIME_MS);
    gate.write(ANGLE_CLOSED);
    delay(600);                          // let it get back
    gate.detach();                       // no holding current afterwards
    server.send(200, "text/plain", "Dropped. Gate closed.");
  });

  server.begin();
  Serial.println("Web server ready");
}

void loop() {
  server.handleClient();

  // fail-safe: stop if the phone stopped sending
  if (dir != 0 && (millis() - lastCmd > CMD_TIMEOUT_MS)) stopStepper();

  if (dir != 0) {
    stepper.setSpeed(dir * SPEED);
    stepper.runSpeed();
  }

  // heartbeat: LED blinks once a second, Serial prints every 5 s
  unsigned long now = millis();
  if (now - lastBeat >= 1000) {
    lastBeat = now;
    digitalWrite(LED_PIN, !digitalRead(LED_PIN));
    static int n = 0;
    if (++n % 5 == 0) {
      Serial.print("alive, clients: ");
      Serial.println(WiFi.softAPgetStationNum());
    }
  }
}
