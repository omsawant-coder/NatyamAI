from ultralytics import YOLO
import cv2
from cvzone.HandTrackingModule import HandDetector
import numpy as np
import json
import os
from datetime import datetime
import time
import firebase_admin
from firebase_admin import credentials
from firebase_admin import db

# --- CONFIGURATION ---
# 1. Path to your FINE-TUNED model (best.pt)
# make sure this path is correct!
MODEL_PATH = 'mudra_blur_finetune/weights/best.pt'

# 2. Firebase Configuration
FIREBASE_CRED_PATH = 'firebase-credentials.json'
FIREBASE_DATABASE_URL = 'https://natyam-ai-default-rtdb.firebaseio.com/'

# 3. Settings
CONFIDENCE = 0.10      # LOWERED: Confidence threshold for YOLO detection
PADDING = 130          # HIGH PADDING: Captures context for crossed hands
DETECTION_CON = 0.3    # HIGH SENSITIVITY: Forces detector to find tricky hands
JSON_CONFIDENCE_THRESHOLD = 0.20  # Save detections with >20% confidence to Firebase
PRINT_INTERVAL = 3.0   # Print detection info every 3 seconds
DEBUG_SAVE_CROPS = False  # Disable crop saving

# --- LOAD RESOURCES ---
# Initialize Firebase
print("Initializing Firebase...")
try:
    cred = credentials.Certificate(FIREBASE_CRED_PATH)
    firebase_admin.initialize_app(cred, {
        'databaseURL': FIREBASE_DATABASE_URL
    })
    firebase_ref = db.reference('mudra_detection')
    print("✓ Firebase initialized successfully!")
except Exception as e:
    print(f"❌ Error initializing Firebase: {e}")
    exit()

print("Loading Model...")
try:
    model = YOLO(MODEL_PATH)
    class_names = list(model.names.values())
    print(f"✓ Model loaded! Trained on {len(class_names)} mudra classes:")
    print(f"  Classes: {class_names}")
except Exception as e:
    print(f"❌ Error loading model: {e}")
    print("👉 Check if the path is correct and you are not running out of memory.")
    exit()

# Create debug folder if needed
if DEBUG_SAVE_CROPS:
    os.makedirs("debug_crops", exist_ok=True)
    print("✓ Debug mode enabled - crops will be saved to debug_crops/")

# Initialize Camera (Low Res for Speed)
cap = cv2.VideoCapture(0)
cap.set(3, 640) # Width
cap.set(4, 480) # Height

# Initialize Hand Detector
detector = HandDetector(maxHands=2, detectionCon=DETECTION_CON)

# Initialize timing variables for console printing
last_print_time = time.time()
last_detection = None

print("🚀 Webcam Pipeline Started! Press 'q' to exit.")

while True:
    success, img = cap.read()
    if not success: break
    
    # Keep a clean copy for cropping
    img_clean = img.copy()
    
    # 1. Find Hands
    # draw=True draws the skeleton automatically
    hands, img = detector.findHands(img, draw=True, flipType=True)

    if hands:
        crop_coords = []

        # --- LOGIC: SINGLE OR DOUBLE? ---
        if len(hands) == 1:
            # Case A: Single Hand Found
            # We use HUGE padding so if a 2nd hand is hidden nearby, we catch it
            x, y, w, h = hands[0]['bbox']
            crop_coords = [x, y, x+w, y+h]

        elif len(hands) == 2:
            # Case B: Two Hands Found -> Calculate "Super Box"
            hand1 = hands[0]['bbox'] 
            hand2 = hands[1]['bbox']
            
            min_x = min(hand1[0], hand2[0])
            min_y = min(hand1[1], hand2[1])
            max_x = max(hand1[0] + hand1[2], hand2[0] + hand2[2])
            max_y = max(hand1[1] + hand1[3], hand2[1] + hand2[3])
            
            crop_coords = [min_x, min_y, max_x, max_y]

        # --- EXECUTE CROP ---
        if crop_coords:
            x1_raw, y1_raw, x2_raw, y2_raw = crop_coords
            
            # Apply Padding & Safety Clamping
            h_img, w_img, _ = img.shape
            
            x1 = max(0, x1_raw - PADDING)
            y1 = max(0, y1_raw - PADDING)
            x2 = min(w_img, x2_raw + PADDING)
            y2 = min(h_img, y2_raw + PADDING)
            
            # Crop the "Context Area"
            crop = img_clean[y1:y2, x1:x2]

            # --- YOLO PREDICTION ---
            if crop.size > 0:
                try:
                    # DEBUG: Save crop every 30 frames
                    if DEBUG_SAVE_CROPS and (int(time.time() * 10) % 30 == 0):
                        crop_filename = f"debug_crops/crop_{int(time.time())}.jpg"
                        cv2.imwrite(crop_filename, crop)

                    # IMPORTANT: Resize crop to 640x640 for YOLO (model was trained on this size)
                    crop_resized = cv2.resize(crop, (640, 640))

                    # Run YOLO on the resized crop
                    results = model(crop_resized, conf=CONFIDENCE, verbose=False)

                    # DEBUG: Print number of detections
                    num_detections = len(results[0].boxes) if results[0].boxes else 0
                    print(f"DEBUG: Crop size: {crop.shape}, Resized: (640, 640), Detections: {num_detections}")
                    if num_detections > 0:
                        print(f"🔍 Found {num_detections} detection(s)")

                    if results[0].boxes:
                        for box in results[0].boxes:
                            cls_id = int(box.cls[0])
                            conf = float(box.conf[0])
                            name = class_names[cls_id]

                            # DEBUG: Print all detections
                            print(f"  → {name}: {conf*100:.1f}%")

                            # --- STORE DETECTION (if confidence > 70%) ---
                            if conf >= JSON_CONFIDENCE_THRESHOLD:
                                current_time = datetime.now()
                                last_detection = {
                                    'detectedMudraName': name,
                                    'confidence': round(conf * 100, 2),
                                    'lastUpdatedAt': current_time.strftime('%Y-%m-%d %H:%M:%S')
                                }

                            # --- VISUALIZATION ---
                            # Calculate coordinates on the MAIN image
                            bx1, by1, bx2, by2 = box.xyxy[0].cpu().numpy().astype(int)

                            final_x1 = x1 + bx1
                            final_y1 = y1 + by1
                            final_x2 = x1 + bx2
                            final_y2 = y1 + by2

                            # Draw Fancy Box
                            cv2.rectangle(img, (final_x1, final_y1), (final_x2, final_y2), (0, 255, 0), 3)

                            # Draw Label
                            cv2.rectangle(img, (final_x1, final_y1 - 35), (final_x1 + 200, final_y1), (0, 255, 0), cv2.FILLED)
                            cv2.putText(img, f"{name} {int(conf*100)}%", (final_x1 + 5, final_y1 - 10),
                                        cv2.FONT_HERSHEY_SIMPLEX, 0.8, (0, 0, 0), 2)
                    else:
                        # DEBUG: No detections
                        print("⚠ No mudra detected in this frame")

                except Exception as e:
                    print(f"❌ YOLO Error: {e}")
                    import traceback
                    traceback.print_exc()

    # --- PRINT TO CONSOLE AND SAVE TO FIREBASE EVERY 3 SECONDS ---
    current_time = time.time()
    if current_time - last_print_time >= PRINT_INTERVAL:
        if last_detection:
            # Print to console
            print(json.dumps(last_detection, indent=2))

            # Save to Firebase (update single item)
            try:
                firebase_ref.set(last_detection)
                print("✓ Data saved to Firebase")
            except Exception as e:
                print(f"⚠ Firebase error: {e}")

        last_print_time = current_time

    # Show result
    cv2.imshow("Mudra Detector", img)

    if cv2.waitKey(1) & 0xFF == ord('q'):
        break

cap.release()
cv2.destroyAllWindows()