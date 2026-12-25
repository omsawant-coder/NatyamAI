from fastapi import FastAPI, File, UploadFile
from fastapi.responses import JSONResponse
from fastapi.middleware.cors import CORSMiddleware
import cv2
import numpy as np
import os
import time
from datetime import datetime
from collections import deque
import firebase_admin
from firebase_admin import credentials, db

MODEL_PATH = 'mudra_blur_finetune/weights/best.pt'
CONFIDENCE = 0.25

PADDING = 60
DETECTION_CON = 0.3

# Firebase Configuration
FIREBASE_CRED_PATH = 'firebase-credentials.json'
FIREBASE_DATABASE_URL = 'https://natyam-ai-default-rtdb.firebaseio.com/'

app = FastAPI(title="Hand Gesture Recognition API")

# Add CORS middleware to allow Flutter app to connect
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, specify your app's domain
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Lazy load - models will be loaded on first request
model = None
detector = None
class_names = None
firebase_ref = None


def initialize_firebase():
    """Initialize Firebase on first use"""
    global firebase_ref
    if firebase_ref is None:
        try:
            # Check if Firebase is already initialized
            if not firebase_admin._apps:
                cred = credentials.Certificate(FIREBASE_CRED_PATH)
                firebase_admin.initialize_app(cred, {
                    'databaseURL': FIREBASE_DATABASE_URL
                })
            firebase_ref = db.reference('mudra_detection')
            print("Firebase initialized!")
        except Exception as e:
            print(f"Firebase initialization error: {e}")
            raise


def load_models():
    """Load models on first use to avoid startup issues"""
    global model, detector, class_names
    if model is None:
        print("Loading YOLO model...")
        from ultralytics import YOLO
        model = YOLO(MODEL_PATH)
        class_names = list(model.names.values())
        print("YOLO model loaded!")
    
    if detector is None:
        print("Loading hand detector...")
        from cvzone.HandTrackingModule import HandDetector
        detector = HandDetector(maxHands=2, detectionCon=DETECTION_CON)
        print("Hand detector loaded!")


def process_image(image_array):
    """Process image and return prediction results"""
    img = image_array.copy()
    img_clean = img.copy()

    # Find Hands
    hands, img = detector.findHands(img, draw=False, flipType=False)

    if not hands:
        return {
            "success": False,
            "message": "No hands detected in the image",
            "prediction": None,
            "confidence": None,
            "hands_detected": 0
        }

    crop_coords = []
    hands_detected = len(hands)

    # --- LOGIC ---
    if len(hands) == 1:
        x, y, w, h = hands[0]['bbox']
        crop_coords = [x, y, x+w, y+h]
    elif len(hands) == 2:
        hand1 = hands[0]['bbox']
        hand2 = hands[1]['bbox']

        # Calculate Super Box
        min_x = min(hand1[0], hand2[0])
        min_y = min(hand1[1], hand2[1])
        max_x = max(hand1[0] + hand1[2], hand2[0] + hand2[2])
        max_y = max(hand1[1] + hand1[3], hand2[1] + hand2[3])

        crop_coords = [min_x, min_y, max_x, max_y]

    # --- EXECUTE CROP ---
    if crop_coords:
        x1_raw, y1_raw, x2_raw, y2_raw = crop_coords

        # Add Padding
        h_img, w_img, _ = img.shape
        x1 = max(0, x1_raw - PADDING)
        y1 = max(0, y1_raw - PADDING)
        x2 = min(w_img, x2_raw + PADDING)
        y2 = min(h_img, y2_raw + PADDING)

        crop = img_clean[y1:y2, x1:x2]

        # --- PREDICT ---
        if crop.size > 0:
            results = model(crop, conf=CONFIDENCE, verbose=False)

            if results[0].boxes:
                # Get best prediction
                box = results[0].boxes[0]
                cls_id = int(box.cls[0])
                conf = float(box.conf[0])
                name = class_names[cls_id]

                return {
                    "success": True,
                    "message": "Prediction successful",
                    "prediction": name,
                    "confidence": round(conf * 100, 2),
                    "hands_detected": hands_detected
                }
            else:
                return {
                    "success": False,
                    "message": "YOLO could not make a confident prediction",
                    "prediction": None,
                    "confidence": None,
                    "hands_detected": hands_detected
                }

    return {
        "success": False,
        "message": "Failed to process crop coordinates",
        "prediction": None,
        "confidence": None,
        "hands_detected": hands_detected
    }


@app.get("/")
async def root():
    """Root endpoint"""
    return {"message": "Hand Gesture Recognition API is running"}


@app.get("/api/live-mudra")
async def get_live_mudra():
    """
    Get the latest mudra detection from Firebase
    This endpoint is called by the Flutter app to get real-time mudra data
    """
    try:
        # Initialize Firebase on first request
        initialize_firebase()

        # Get latest data from Firebase
        data = firebase_ref.get()

        if data:
            return JSONResponse(content={
                "success": True,
                "message": "Data retrieved successfully",
                "data": {
                    "detectedMudraName": data.get('detectedMudraName'),
                    "confidence": data.get('confidence'),
                    "lastUpdatedAt": data.get('lastUpdatedAt')
                }
            })
        else:
            return JSONResponse(content={
                "success": False,
                "message": "No mudra data available yet. Make sure newStream.py is running.",
                "data": None
            })

    except Exception as e:
        return JSONResponse(
            status_code=500,
            content={
                "success": False,
                "message": f"Error fetching live mudra data: {str(e)}",
                "data": None
            }
        )


@app.post("/predict")
async def predict_gesture(file: UploadFile = File(...)):
    """
    Upload an image and get hand gesture prediction
    """
    try:
        # Load models on first request
        load_models()
        
        # Read image file
        contents = await file.read()
        nparr = np.frombuffer(contents, np.uint8)
        img = cv2.imdecode(nparr, cv2.IMREAD_COLOR)

        if img is None:
            return JSONResponse(
                status_code=400,
                content={
                    "success": False,
                    "message": "Invalid image file"
                }
            )

        # Process the image
        result = process_image(img)

        return JSONResponse(content=result)

    except Exception as e:
        return JSONResponse(
            status_code=500,
            content={
                "success": False,
                "message": f"Error processing image: {str(e)}"
            }
        )


if __name__ == "__main__":
    import uvicorn
    print("Starting FastAPI server on http://0.0.0.0:3000")
    print("Swagger UI: http://localhost:3000/docs")
    print("Live Mudra Endpoint: http://localhost:3000/api/live-mudra")
    uvicorn.run(app, host="0.0.0.0", port=3000, reload=False)
