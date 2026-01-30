# 🚜 Kisan Project: The Farmer's Digital Companion

### *Empowering Agriculture with Technology*

**Kisan Project** is a smart farming assistant designed to bridge the gap between traditional knowledge and modern science.

In a country where agriculture is the backbone of the economy, farmers often struggle with unpredictable weather, soil health issues, and crop diseases. Kisan Project solves these problems by putting an expert agronomist right in their pocket. Whether it's choosing the right crop for specific soil or diagnosing a leaf disease in seconds, this app is built to make farming smarter, safer, and more profitable.

---

## 🌟 What Makes It Special?

### 🩺 **Instant Plant Doctor (AI Disease Detection)**
Farmers often lose crops because they can't identify diseases in time.
* **How it helps:** Simply take a photo of a sick leaf (Tomato, Potato, Corn, Apple, etc.), and our AI instantly identifies the disease.
* **The Cure:** It doesn't just name the problem—it suggests **Organic** and **Chemical** remedies immediately.

### 📅 **Smart Crop Planning**
Not sure what to grow next?
* **How it helps:** Enter your **Soil Type** (e.g., Red, Black) and how many months you have. The app recommends the most profitable crops for your specific situation and shows current market rates.

### ⛈️ **Be Weather Wise**
Don't let the rain catch you off guard.
* **How it helps:** Using live GPS location, the app gives hyper-local weather updates (Temperature, Humidity, Wind) so farmers can plan their sowing and harvesting days perfectly.

### 📒 **Your Digital Farm Diary**
Forget pen and paper.
* **How it helps:** The **Farm Log** tracks your planting dates and sets automatic reminders ("pop-ups") so you never miss a critical harvest or fertilization day.

### 🗣️ **Speaking Your Language**
Technology shouldn't have a language barrier.
* **We support:** English, Hindi (हिंदी), Kannada (ಕನ್ನಡ), Telugu (తెలుగు), Tamil (தமிழ்), and Malayalam (മലയാളം).

---

## 🛠️ Built With
This project combines a robust mobile frontend with a powerful AI backend.

* **Mobile App:** Built with **Flutter** (Dart) for a smooth, native experience on Android.
* **Brain (Backend):** Powered by **Python (Flask)**.
* **Database:** **Firebase Firestore** for real-time data syncing.
* **Intelligence:** **OpenWeatherMap API** for forecasts & Custom **CNN Model** for disease detection.

---

## 🔒 *Security & Privacy Note*
You might notice some files are missing from this repository.

* **serviceAccountKey.json:** This contains live Google Cloud credentials.

* **disease_model.h5:** This is the binary AI model file (excluded to keep the repo lightweight).

---

## 🚀 How to Run This Project

If you want to test this on your local machine:


```bash
**1. The Mobile App**

cd mobile_app
flutter pub get
flutter run

**2. The Backend**

cd backend
pip install -r requirements.txt
python flask_app.py





