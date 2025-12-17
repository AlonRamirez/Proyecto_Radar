#include <Wire.h>
#include <Adafruit_VL53L0X.h>
#include <Servo.h>

Adafruit_VL53L0X lox = Adafruit_VL53L0X();
Servo radarServo;

int servoPin = 9;
int angle = 0;

void setup() {
  Serial.begin(9600);
  radarServo.attach(servoPin);

  if (!lox.begin()) {
    Serial.println("Error VL53L0X");
    while (1);
  }
}

void loop() {
  for (angle = 0; angle <= 180; angle += 2) {
    moveRadar(angle);
  }
  for (angle = 180; angle >= 0; angle -= 2) {
    moveRadar(angle);
  }
}

void moveRadar(int ang) {
  radarServo.write(ang);
  delay(20);

  VL53L0X_RangingMeasurementData_t measure;
  lox.rangingTest(&measure, false);

  Serial.print(ang);
  Serial.print(",");

  if (measure.RangeStatus != 4) {
    int distanceCM = measure.RangeMilliMeter / 10; // mm → cm
    Serial.println(distanceCM);
  } else {
    Serial.println(0);
  }
}