#include <WiFi.h>
#include <WebServer.h>
#include <AccelStepper.h>
#include <ESP32Servo.h>

const char* AP_SSID = "PuckBot";
const char* AP_PASS = "12345678";

// 28BYJ-48 via ULN2003: IN1=GPIO16, IN2=GPIO17, IN3=GPIO18, IN4=GPIO19
// AccelStepper wants the coil order IN1, IN3, IN2, IN4
AccelStepper stepper(AccelStepper::HALF4WIRE, 16, 18, 17, 19);
Servo gate;
WebServer server(80);

const int SERVO_PIN = 23;
// Gate: 0 deg = closed (disc under the tube), 90 deg = open (disc swung aside, all pucks fall).
// Swap the two values if it opens the wrong way, then fine-tune until the closed disc fully covers the tube.
const int ANGLE_CLOSED = 0;
const int ANGLE_OPEN = 90;
const float SPEED = 450;        // steps/s, lower it if the motor stalls

int dir = 0;
unsigned long lastCmd = 0;

const char PAGE[] PROGMEM = R"HTML(
<!DOCTYPE html><html><head><meta name=viewport content="width=device-width,initial-scale=1">
<style>button{font-size:2em;width:45%;height:3em;margin:2%;touch-action:none}</style></head><body>
<button id=l>&larr;</button><button id=r>&rarr;</button>
<button onclick="fetch('/drop').then(r=>r.text()).then(t=>s.innerText=t)" style="width:94%">DROP ALL</button>
<p id=s></p>
<script>
let t;
function hold(id,d){const b=document.getElementById(id);
 const go=()=>fetch('/go?d='+d);
 b.onpointerdown=()=>{go();t=setInterval(go,150)};
 b.onpointerup=b.onpointerleave=()=>{clearInterval(t);fetch('/go?d=0')};}
hold('l',-1);hold('r',1);
</script></body></html>
)HTML";

void setup() {
  stepper.setMaxSpeed(SPEED);
  gate.attach(SERVO_PIN);
  gate.write(ANGLE_CLOSED);

  WiFi.softAP(AP_SSID, AP_PASS);
  WiFi.setTxPower(WIFI_POWER_11dBm);   // lower Wi-Fi peaks: the 5 V regulator on the L298N is small

  server.on("/", []() { server.send_P(200, "text/html", PAGE); });
  server.on("/go", []() {
    dir = server.arg("d").toInt();
    lastCmd = millis();
    server.send(200, "text/plain", "ok");
  });
  server.on("/drop", []() {
    dir = 0;
    stepper.disableOutputs();
    gate.write(ANGLE_OPEN);     // all 4 pucks fall together
    delay(1500);
    gate.write(ANGLE_CLOSED);   // close again so you can reload
    server.send(200, "text/plain", "Dropped. Gate closed.");
  });
  server.begin();
}

void loop() {
  server.handleClient();
  if (millis() - lastCmd > 400) dir = 0;   // failsafe
  if (dir == 0) {
    stepper.disableOutputs();              // coils off when stopped: keeps the motor and PLA cool
  } else {
    stepper.setSpeed(dir * SPEED);
    stepper.runSpeed();
  }
}
