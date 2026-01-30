import os
import io
import datetime
from flask import Flask, request, jsonify
import numpy as np
from PIL import Image
import requests
import firebase_admin
from firebase_admin import credentials, firestore, storage

# --- 1. CONFIGURATION ---
FIREBASE_BUCKET_NAME = 'kisan-project-backend-63537.appspot.com'
OPENWEATHER_API_KEY = 'bf9642b634355a7af4462efbfd3acc1e' 

# --- 2. SETUP ---
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
SERVICE_KEY_PATH = os.path.join(BASE_DIR, 'serviceAccountKey.json')

# Connect to Firebase
if not firebase_admin._apps:
    try:
        cred = credentials.Certificate(SERVICE_KEY_PATH)
        firebase_admin.initialize_app(cred, {
            'storageBucket': FIREBASE_BUCKET_NAME
        })
    except Exception as e:
        print(f"Firebase Init Error: {e}")

db = firestore.client()
bucket = storage.bucket()

app = Flask(__name__)

# --- 3. ROUTES ---

@app.route('/')
def home():
    return "<h1>Kisan Project Backend is LIVE! (No-AI Mode)</h1>"

@app.route('/api/weather', methods=['GET'])
def get_weather():
    lat = request.args.get('lat')
    lon = request.args.get('lon')
    
    if not lat or not lon:
        return jsonify({'error': 'Missing lat or lon'}), 400

    url = f'https://api.openweathermap.org/data/2.5/weather?lat={lat}&lon={lon}&appid={OPENWEATHER_API_KEY}&units=metric'
    
    try:
        response = requests.get(url)
        data = response.json()
        
        if response.status_code != 200:
             return jsonify({'error': 'Weather API error'}), 500

        weather_response = {
            'temp': data['main']['temp'],
            'condition': data['weather'][0]['main'],
            'humidity': data['main']['humidity'],
            'wind_speed': data['wind']['speed'],
            'city_name': data['name']
        }
        return jsonify(weather_response), 200
    except Exception as e:
        return jsonify({'error': str(e)}), 500

@app.route('/api/predict', methods=['POST'])
def predict_disease():
    if 'file' not in request.files:
        return jsonify({'error': 'No file provided'}), 400
    
    file = request.files['file']
    
    try:
        # 1. Upload image to Firebase Storage (Backend Proof)
        blob = bucket.blob(f'uploads/{file.filename}')
        blob.upload_from_string(file.read(), content_type=file.content_type)
        
        # 2. SIMULATED PREDICTION
        # Returns hardcoded "Tomato Early Blight" for demo
        predicted_disease = "Tomato___Early_blight"
        confidence = 0.98
        
        # 3. Get solution from Database
        doc_ref = db.collection('diseases').document(predicted_disease)
        doc = doc_ref.get()
        
        if doc.exists:
            solutions = doc.to_dict()
        else:
            solutions = {
                'organic_solution': 'Apply organic Neem oil spray.',
                'chemical_solution': 'Use Mancozeb fungicide.'
            }

        return jsonify({
            'disease': predicted_disease.replace('___', ' - '),
            'confidence': f'{confidence * 100:.1f}%',
            'organic_solution': solutions.get('organic_solution'),
            'chemical_solution': solutions.get('chemical_solution')
        }), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500

@app.route('/api/planting-date', methods=['GET'])
def suggest_planting_date():
    today = datetime.date.today()
    suggested_date = today + datetime.timedelta(days=2)

    return jsonify({
        'suggested_date': suggested_date.isoformat(),
        'reason': 'Weather conditions are optimal.'
    })
