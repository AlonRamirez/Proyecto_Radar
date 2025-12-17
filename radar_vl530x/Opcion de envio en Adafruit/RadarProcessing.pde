import processing.net.*;

// ================= TCP =================
Client client;

// Datos recibidos
int iAngle = 0;
float iDistance = 0;

// Visual
float pixsDistance;

PFont radarFont;

final int MAX_DISTANCE = 200;   // cm

// ================= SETUP =================
void setup() {
  size(1200, 700);
  smooth(4);
  frameRate(30);

  // 🔵 Conexión al servidor Python
  client = new Client(this, "127.0.0.1", 5005);
  println("🟢 Conectando a Python...");

  radarFont = createFont("Arial", 20);
  textFont(radarFont);
}

// ================= DRAW =================
void draw() {

  // Estela (barrido)
  noStroke();
  fill(0, 35);
  rect(0, 0, width, height - height * 0.065);

  readTCP();

  drawRadar();
  drawSweepLine();
  drawObject();
  drawText();
}

// ================= TCP READ =================
void readTCP() {
  while (client.available() > 0) {

    String line = client.readStringUntil('\n');
    if (line == null) return;

    line = trim(line);
    String[] parts = split(line, ',');

    if (parts.length == 2) {

      int ang = int(parts[0]);
      float dist = float(parts[1]);

      // Validación
      iAngle = constrain(ang, 0, 180);
      iDistance = constrain(dist, 0, MAX_DISTANCE);
    }
  }
}

// ================= RADAR BASE =================
void drawRadar() {
  pushMatrix();
  translate(width/2, height - height*0.074);
  noFill();
  strokeWeight(2);
  stroke(98, 245, 31);

  // Arcos
  for (int i = 1; i <= 4; i++) {
    float r = (width/2) * i / 4.0;
    arc(0, 0, r*2, r*2, PI, TWO_PI);
  }

  // Líneas angulares
  for (int a = 0; a <= 180; a += 30) {
    line(0, 0,
         (width/2)*cos(radians(a)),
        -(width/2)*sin(radians(a)));
  }

  popMatrix();
}

// ================= BARRIDO =================
void drawSweepLine() {
  pushMatrix();
  translate(width/2, height - height*0.074);
  strokeWeight(3);
  stroke(30, 250, 60);

  line(0, 0,
       (width/2)*cos(radians(iAngle)),
      -(width/2)*sin(radians(iAngle)));
  popMatrix();
}

// ================= OBJETO =================
void drawObject() {
  pushMatrix();
  translate(width/2, height - height*0.074);
  noStroke();
  fill(255, 0, 0);

  if (iDistance > 0 && iDistance <= MAX_DISTANCE) {

    pixsDistance = map(iDistance, 0, MAX_DISTANCE, 0, width/2);

    float x = pixsDistance * cos(radians(iAngle));
    float y = -pixsDistance * sin(radians(iAngle));

    ellipse(x, y, 10, 10);
  }

  popMatrix();
}

// ================= TEXTO =================
void drawText() {

  fill(0);
  noStroke();
  rect(0, height-height*0.065, width, height);

  fill(98, 245, 31);
  textSize(25);

  text("Radar VL53L0X (Python + TCP)", 20, height-height*0.03);

  // Escala
  textSize(18);
  for (int i = 1; i <= 4; i++) {
    int cm = MAX_DISTANCE * i / 4;
    text(cm + "cm",
         width/2 + (width/2)*i/4 - 30,
         height - height*0.083);
  }

  textSize(28);
  text("Ángulo: " + iAngle + "°", width-width*0.45, height-height*0.03);
  text("Distancia: " + nf(iDistance, 0, 1) + " cm", width-width*0.22, height-height*0.03);
}
