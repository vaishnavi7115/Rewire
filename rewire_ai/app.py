from flask import Flask, request, jsonify
from flask_cors import CORS
import joblib
import numpy as np
from deepface import DeepFace
import tempfile
import os

app = Flask(__name__)
CORS(app)

# Load model
model = joblib.load("model.pkl")
vectorizer = joblib.load("vectorizer.pkl")

@app.route('/')
def home():
    return "AI Server Running 🚀"

@app.route('/predict-score', methods=['POST'])
def predict_score():
    try:
        data = request.json
        craving = data.get("craving")
        mood = data.get("mood")
        triggers = data.get("triggers")
        text = mood.strip() + " " + triggers.strip()
        text_vec = vectorizer.transform([text]).toarray()
        X = np.hstack([[[craving]], text_vec])
        prediction = model.predict(X)[0]
        return jsonify({
            "score": int(prediction)
        })
    except Exception as e:
        print("Error:", str(e))
        return jsonify({"error": "Internal server error"}), 500

@app.route('/analyze', methods=['POST'])
def analyze():
    try:
        text = request.form.get('text')
        craving = int(request.form.get('craving'))
        image_file = request.files.get('image')
        text_vec = vectorizer.transform([text]).toarray()
        X = np.hstack([[[craving]], text_vec])
        score = int(model.predict(X)[0])
        stress_level = "medium"

        if image_file:
            temp_path = None
            try:
                with tempfile.NamedTemporaryFile(delete=False, suffix='.jpg') as temp_file:
                    image_file.save(temp_file.name)
                    temp_path = temp_file.name

                result = DeepFace.analyze(
                    temp_path,
                    actions=['emotion'],
                    enforce_detection=False,
                    detector_backend='opencv'
                )

                emotion = result[0]['emotion']
                print("Emotion:", emotion)

                happy = emotion.get('happy', 0)
                sad = emotion.get('sad', 0)
                angry = emotion.get('angry', 0)
                fear = emotion.get('fear', 0)

                if happy > 15:
                    stress_level = "low"

                elif (sad + angry + fear) > 25:
                    stress_level = "high"

                else:
                    stress_level = "medium"

            except Exception as e:
                print("Face error:", e)
                stress_level = "medium"

            finally:
                if temp_path and os.path.exists(temp_path):
                    os.remove(temp_path)


        if stress_level == "low":
            exercises = ["Keep going 💪"]
        elif stress_level == "medium":
            exercises = ["Take a short break"]
        else:
            exercises = ["Relax & breathe"]

        return jsonify({
            "stress_level": stress_level,
            "score": score,
            "exercises": exercises
        })

    except Exception as e:
        print("Error:", e)
        return jsonify({"error": "Server error"}), 500


@app.route('/voice-session', methods=['POST'])
def voice_session():
    try:
        data = request.json
        text = data.get("text", "").lower()

        print("User said:", text)

       
        emotions_map = {
            "stress": ["stress", "tired", "overwhelmed", "pressure"],
            "sadness": ["sad", "depressed", "low", "lonely"],
            "anxiety": ["anxious", "worried", "nervous"],
            "anger": ["angry", "frustrated", "irritated"],
            "positive": ["happy", "good", "fine", "better"]
        }

        detected = []
        for emo, words in emotions_map.items():
            if any(word in text for word in words):
                detected.append(emo)

        if not detected:
            detected = ["neutral"]

        
        trigger = "general life situations"

        if "work" in text:
            trigger = "work pressure"
        elif "family" in text:
            trigger = "family issues"
        elif "friend" in text:
            trigger = "social relationships"
        elif "exam" in text or "study" in text:
            trigger = "academic stress"
        elif "alone" in text:
            trigger = "feelings of loneliness"
  
        intensity = "moderate"
        if any(word in text for word in ["very", "extremely", "too much", "can't handle"]):
            intensity = "high"
        elif any(word in text for word in ["little", "slightly"]):
            intensity = "low"
    
        if "sadness" in detected or "anxiety" in detected:
            risk = "high" if intensity == "high" else "medium"
        elif "stress" in detected:
            risk = "medium"
        elif "positive" in detected:
            risk = "low"
        else:
            risk = "low"

    
        summary = f"""
Based on what you shared, it seems that you are currently experiencing {", ".join(detected)} emotions. These feelings appear to be influenced primarily by {trigger}, which seems to be playing a significant role in your current mental state.

The intensity of your emotions appears to be {intensity}, which suggests that this is not just a passing feeling but something that is actively affecting your thoughts and behavior. When emotions reach this level, they can begin to impact decision-making, motivation, and overall well-being.

It’s important to recognize that what you're feeling is completely valid. Many people experience similar emotional patterns when facing situations like {trigger}. However, acknowledging these emotions is a strong and important first step toward regaining control.

Your current condition falls under a **{risk.upper()} RISK ZONE**, which means that taking small but meaningful actions right now can significantly improve your emotional state and prevent it from escalating further.

This is a moment where self-awareness can turn into positive action. By making small adjustments and taking care of your mental well-being, you can gradually bring yourself back to a more stable and positive state.
"""
        if risk == "high":
            tasks = [
                "🧘 Practice deep breathing: Inhale for 4 seconds, hold for 4, exhale for 6 — repeat for 5 minutes",
                "📞 Talk to someone you trust (friend/family) — do not isolate yourself",
                "📝 Write down everything you're feeling without filtering — release the thoughts",
                "🚶 Take a 10-minute walk away from your current environment",
                "📵 Avoid triggers (phone, stress sources, alcohol, etc.) for the next few hours"
            ]
            doctor = True

        elif risk == "medium":
            tasks = [
                "🎧 Listen to calming music or guided meditation",
                "🚶 Go for a short walk or stretch your body",
                "📝 Write 3 things that are bothering you and 1 small solution for each",
                "⏰ Take regular breaks from work/study",
                "💧 Drink water and reset your physical state"
            ]
            doctor = False

        else:
            tasks = [
                "🌱 Maintain your current positive routine",
                "🏃 Stay physically active (light exercise)",
                "📘 Reflect on what made you feel good today",
                "🤝 Stay socially connected",
                "✨ Continue doing activities that give you peace"
            ]
            doctor = False

        return jsonify({
            "summary": summary.strip(),
            "emotions": detected,
            "trigger": trigger,
            "intensity": intensity,
            "risk": risk,
            "tasks": tasks,
            "see_doctor": doctor
        })

    except Exception as e:
        print("Voice session error:", e)
        return jsonify({"error": "Voice session failed"}), 500

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)

