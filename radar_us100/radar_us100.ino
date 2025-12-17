#include <Wire.h> 
#include <LiquidCrystal_I2C.h>

// Inicialización del LCD I2C
LiquidCrystal_I2C lcd(0x27, 16, 2);

const int pingPin = 5; // Trigger Pin
const int echoPin = 6; // Echo Pin
const int buzzer = 8;

long duration;
long distance;

void setup() {
  pinMode(pingPin, OUTPUT);
  pinMode(echoPin, INPUT);
  digitalWrite(pingPin, LOW);

  Serial.begin(9600);
  
  // Inicializar LCD
  lcd.init();          // Inicializa la pantalla
  lcd.backlight();     // Enciende la luz de fondo
  lcd.clear();
  lcd.setCursor(0, 0);
  lcd.print("Sensor listo");
  delay(1500);
}

void loop() {
  // Enviar pulso de disparo
  digitalWrite(pingPin, LOW);
  delayMicroseconds(2);
  digitalWrite(pingPin, HIGH);
  delayMicroseconds(10);
  digitalWrite(pingPin, LOW);

  // Medir duración del pulso
  duration = pulseIn(echoPin, HIGH);

  // Convertir a distancia (cm)
  distance = duration / 29 / 2;

  // Mostrar en Serial
  Serial.print(distance);
  Serial.println(" cm");

  // Mostrar en LCD
  lcd.clear();
  lcd.setCursor(0, 0);
  lcd.print("Distancia:");
  lcd.setCursor(0, 1);
  lcd.print(distance);
  lcd.print(" cm");

  if(distance>=100){
    noTone(buzzer);
  }else if(distance>=50){
    tone(buzzer, 200);
  }else if(distance>=30){
    tone(buzzer, 400);
  }else if(distance>=10){
    tone(buzzer, 600);
  }else if(distance<10){
    tone(buzzer, 800);
  }

  delay(300);
}
