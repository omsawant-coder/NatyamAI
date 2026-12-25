import cv2
from cvzone.HandTrackingModule import HandDetector
from ultralytics import YOLO
import os
import time

# --- CONFIGURATION ---
VIDEO_PATH = 'performance.mp4'         # <--- Input Video
OUTPUT_FOLDER = 'Universal_RealTime_Output' # <--- Output   

MODEL_PATH = 'mudra_blur_finetune/weights/best.pt'
PADDING = 130           # Use 130 if the box feels too tight
DETECTION_CON = 0.5    # Confidence for Hand Detector
FRAME_SKIP = 3         # Process every 3rd frame (Set to 1 for every frame)

# --- SETUP ---
if not os.path.exists(OUTPUT_FOLDER):
    os.makedirs(OUTPUT_FOLDER)

print("⏳ Loading YOLO Model... (This happens once)")
model = YOLO(MODEL_PATH)
class_names = list(model.names.values())

# Initialize Detector
detector = HandDetector(maxHands=2, detectionCon=DETECTION_CON)
cap = cv2.VideoCapture(VIDEO_PATH)

# Start Timer
start_time = time.time()
total_frames_processed = 0
saved_count = 0

print(f"🚀 Universal Real-Time Processing Started!...")

current_frame = 0

while cap.isOpened():
    success, img = cap.read()
    if not success: break
    
    # Frame Skipping (Speed Hack)
    if current_frame % FRAME_SKIP != 0:
        current_frame += 1
        continue

    # 1. Detect Hands (draw=False ensures clean crop for AI)
    hands, img = detector.findHands(img, draw=False, flipType=False)

    if hands:
        crop_coords = []
        mode = ""

        # --- DYNAMIC SWITCHING LOGIC ---
        
        # CASE A: SINGLE HAND -> Standard Crop
        if len(hands) == 1:
            hand = hands[0]
            x, y, w, h = hand['bbox']
            crop_coords = [x, y, x+w, y+h]
            mode = "single"

        # CASE B: DOUBLE HAND -> Super-Box Crop
        elif len(hands) == 2:
            hand1 = hands[0]['bbox']
            hand2 = hands[1]['bbox']
            
            # Super-Box Math
            min_x = min(hand1[0], hand2[0])
            min_y = min(hand1[1], hand2[1])
            max_x = max(hand1[0] + hand1[2], hand2[0] + hand2[2])
            max_y = max(hand1[1] + hand1[3], hand2[1] + hand2[3])
            
            crop_coords = [min_x, min_y, max_x, max_y]
            mode = "double"

        # 2. CROP & PREDICT (In Memory)
        if crop_coords:
            x1_raw, y1_raw, x2_raw, y2_raw = crop_coords
            h_img, w_img, _ = img.shape
            
            # Apply Padding
            x1 = max(0, x1_raw - PADDING)
            y1 = max(0, y1_raw - PADDING)
            x2 = min(w_img, x2_raw + PADDING)
            y2 = min(h_img, y2_raw + PADDING)
            
            crop = img[y1:y2, x1:x2]
            
            if crop.size > 0:
                # --- AI PREDICTION (REAL-TIME) ---
                # Pass crop directly to YOLO
                results = model(crop, verbose=False)
                
                if results[0].boxes:
                    box = results[0].boxes[0]
                    cls_id = int(box.cls[0])
                    conf = int(box.conf[0] * 100)
                    name = class_names[cls_id]
                    
                    # --- ANNOTATE & SAVE ---
                    # Draw label on the crop itself before saving
                    cv2.putText(crop, f"{name} {conf}%", (10, 30), 
                               cv2.FONT_HERSHEY_SIMPLEX, 0.8, (0, 255, 0), 2)
                    
                    # Filename: mode_name_conf_frame.jpg
                    filename = f"{mode}{name}{conf}_frame{current_frame}.jpg"
                    save_path = os.path.join(OUTPUT_FOLDER, filename)
                    
                    cv2.imwrite(save_path, crop)
                    saved_count += 1
                    print(f"   ⚡ Processed ({mode}): {filename}")

    current_frame += 1
    total_frames_processed += 1

# End Timer
end_time = time.time()
duration = end_time - start_time

cap.release()
print("-" * 30)
print(f"🎉 DONE!")
print(f"⏱️ Total Time Taken: {round(duration, 2)} seconds")
print(f"🖼️ Frames Analyzed: {total_frames_processed}")
print(f"💾 Images Saved: {saved_count}")
print(f"📂 Output Folder: {OUTPUT_FOLDER}")