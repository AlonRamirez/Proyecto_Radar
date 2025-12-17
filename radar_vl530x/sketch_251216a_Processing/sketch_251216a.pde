import processing.serial.*;

Serial myPort;

// Datos recibidos
int iAngle = 0;
int iDistance = 0;

// Visual
float pixsDistance;
String data = "";

PFont radarFont;

void setup() {
  size(1200, 700);
  smooth();

  // 🔴 CAMBIA EL PUERTO COM SEGÚN TU PC
  myPort = new Serial(this, "COM5", 9600);
  myPort.bufferUntil('\n');

  radarFont = createFont("Arial", 20);
  textFont(radarFont);
}

void draw() {

  // Efecto de barrido (estela)
  noStroke();
  fill(0, 35);
  rect(0, 0, width, height - height * 0.065);

  fill(98, 245, 31);
  drawRadar();
  drawSweepLine();
  drawObject();
  drawText();
}

/* =======================
   LECTURA SERIAL
   ======================= */
void serialEvent(Serial myPort) {
  data = myPort.readStringUntil('\n');

  if (data != null) {
    data = trim(data);
    String[] parts = split(data, ',');

    if (parts.length == 2) {
      int ang = int(parts[0]);
      int dist = int(parts[1]);

      // Validar ángulo
      if (ang >= 0 && ang <= 180) {
        iAngle = ang;
      }

      // ✅ Si no hay objeto o está fuera de rango → distancia = 0
      if (dist > 0 && dist <= 200) {
        iDistance = dist;
      } else {
        iDistance = 0;
      }
    } else {
      // Si el dato llega corrupto
      iDistance = 0;
    }
  }
}

/* =======================
   RADAR BASE
   ======================= */
void drawRadar() {
  pushMatrix();
  translate(width/2, height - height*0.074);
  noFill();
  strokeWeight(2);
  stroke(98, 245, 31);

  // Arcos (50,100,150,200 cm)
  for (int i = 1; i <= 4; i++) {
    arc(0, 0,
        (width - width*0.1*i),
        (width - width*0.1*i),
        PI, TWO_PI);
  }

  // Líneas angulares
  for (int a = 0; a <= 180; a += 30) {
    line(0, 0,
         (width/2)*cos(radians(a)),
        -(width/2)*sin(radians(a)));
  }
  popMatrix();
}

/* =======================
   LÍNEA DE BARRIDO
   ======================= */
void drawSweepLine() {
  pushMatrix();
  translate(width/2, height - height*0.074);
  strokeWeight(3);
  stroke(30, 250, 60);

  line(0, 0,
       (height-height*0.12)*cos(radians(iAngle)),
      -(height-height*0.12)*sin(radians(iAngle)));
  popMatrix();
}

/* =======================
   OBJETO DETECTADO
   ======================= */
void drawObject() {
  pushMatrix();
  translate(width/2, height - height*0.074);
  noStroke();
  fill(255, 0, 0);

  int MAX_DISTANCE = 120;

  if (iDistance > 0 && iDistance <= MAX_DISTANCE) {
    pixsDistance = map(iDistance, 0, MAX_DISTANCE, 0, height-height*0.12);

    float x = pixsDistance * cos(radians(iAngle));
    float y = -pixsDistance * sin(radians(iAngle));

    ellipse(x, y, 10, 10);
  }
  popMatrix();
}

/* =======================
   TEXTO EN PANTALLA
   ======================= */
void drawText() {
  fill(0);
  noStroke();
  rect(0, height-height*0.065, width, height);

  fill(98, 245, 31);
  textSize(25);

  text("Radar VL53L0X", 20, height-height*0.03);

  // Escala
  text("50cm",  width-width*0.37, height-height*0.083);
  text("100cm", width-width*0.27, height-height*0.083);
  text("150cm", width-width*0.17, height-height*0.083);
  text("200cm", width-width*0.07, height-height*0.083);

  textSize(30);
  text("Ángulo: " + iAngle + "°", width-width*0.45, height-height*0.03);
  text("Distancia: " + iDistance + " cm", width-width*0.22, height-height*0.03);
}
