from Adafruit_IO import Client, Feed
import serial
import time
import socket

# ================= CONFIG =================
AIO_USERNAME = "APadillaFruit27"
AIO_KEY = "aio_vqLu56HYYQieAPWH7IEZoskiIOxu"

SERIAL_PORT = "COM5"       # Linux: /dev/ttyUSB0
BAUDRATE = 9600

TCP_IP = "127.0.0.1"
TCP_PORT = 5005

MAX_DISTANCE_CM = 200
SEND_INTERVAL = 0.3

# ================= ADAFRUIT IO =================
aio = Client(AIO_USERNAME, AIO_KEY)

def get_feed(name):
    try:
        return aio.feeds(name)
    except:
        return aio.create_feed(Feed(name=name))

angle_feed = get_feed("radar-angle")
distance_feed = get_feed("radar-distance")

# ================= SERIAL =================
ser = serial.Serial(SERIAL_PORT, BAUDRATE, timeout=1)
time.sleep(2)

# ================= TCP SERVER =================
sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
sock.bind((TCP_IP, TCP_PORT))
sock.listen(1)
print("🟢 Esperando Processing...")
conn, addr = sock.accept()
print("🟢 Processing conectado:", addr)

print("📡 Leyendo Arduino...")

last_send = 0

# ================= LOOP =================
while True:
    try:
        line = ser.readline().decode("utf-8").strip()
        if not line:
            continue

        if "," not in line:
            continue

        angle_str, dist_mm_str = line.split(",")

        angle = int(angle_str)
        dist_mm = int(dist_mm_str)

        # ---- Filtro: objeto válido ----
        if dist_mm <= 0:
            continue

        # ---- mm → cm ----
        dist_cm = dist_mm / 10.0

        if dist_cm > MAX_DISTANCE_CM:
            continue

        # ---- Enviar a Processing ----
        msg = f"{angle},{dist_cm}\n"
        conn.sendall(msg.encode())

        print(f"📐 {angle}° | 📏 {dist_cm:.1f} cm")

        # ---- Enviar a Adafruit IO ----
        if time.time() - last_send > SEND_INTERVAL:
            aio.send(angle_feed.key, angle)
            aio.send(distance_feed.key, dist_cm)
            last_send = time.time()

    except KeyboardInterrupt:
        print("\n⛔ Cerrando...")
        ser.close()
        conn.close()
        sock.close()
        break

    except Exception as e:
        print("⚠️ Error:", e)