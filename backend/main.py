from fastapi import FastAPI, UploadFile, File, Form
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Optional
import datetime

app = FastAPI(
    title="CogniGym Central Cognitive Care API",
    version="1.0.0",
    description="Backend API serving Flutter Patient App and Web Caregiver Portal"
)

# Enable CORS for local development
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# --- Pydantic Data Models ---
class PatientLoginRequest(BaseModel):
    patient_id: str
    pin: Optional[str] = "1234"

class CaregiverLoginRequest(BaseModel):
    email: str
    password: str

class GameResultPayload(BaseModel):
    id: Optional[str] = None
    session_id: Optional[str] = None
    game_type: str
    difficulty_level: str = "easy"
    score: float
    accuracy: float
    reaction_time_seconds: float
    errors_count: int = 0
    hints_used: int = 0
    started_at: Optional[str] = None
    completed_at: Optional[str] = None

class ReminderPayload(BaseModel):
    id: Optional[str] = None
    title: str
    category: str
    time: str
    repeat: str = "Daily"
    voice_text: Optional[str] = None

class VoiceChatRequest(BaseModel):
    transcript: str
    patient_id: str = "P001"

# --- In-Memory State for Demonstration ---
PATIENT_DB = {
    "P001": {
        "id": "P001",
        "name": "Ram Kumar Ji",
        "age": 72,
        "language_preference": "hi",
        "caregiver_name": "Sunita Sharma",
        "caregiver_phone": "+91 98765 43210",
        "baseline_score": 72.0,
    }
}

GAME_RESULTS_DB = []
REMINDERS_DB = [
    {"id": "REM-01", "title": "Subah Ki Dawai (BP & Sugar)", "category": "medicine", "time": "09:00 AM", "repeat": "Daily", "voice_text": "Namaste Ram Ji, ab aapki BP dawai lene ka samay ho gaya hai.", "active": True},
    {"id": "REM-02", "title": "Taza Paani Piyein", "category": "water", "time": "11:00 AM", "repeat": "Daily", "voice_text": "Ek gilaas taaza paani zaroor piyein.", "active": True},
]

# --- 1. Authentication Endpoints ---
@app.post("/api/v1/auth/patient-login")
def patient_login(req: PatientLoginRequest):
    patient = PATIENT_DB.get(req.patient_id, PATIENT_DB["P001"])
    return {
        "token": f"jwt_patient_{req.patient_id}_{int(datetime.datetime.now().timestamp())}",
        "patient": patient,
    }

@app.post("/api/v1/auth/caregiver-login")
def caregiver_login(req: CaregiverLoginRequest):
    return {
        "token": f"jwt_caregiver_{int(datetime.datetime.now().timestamp())}",
        "caregiver": {"name": "Sunita Sharma", "role": "Primary Caregiver", "email": req.email}
    }

# --- 2. Patient Profile & Dashboard Endpoints ---
@app.get("/api/v1/patients/{patient_id}/dashboard")
def get_patient_dashboard(patient_id: str):
    patient = PATIENT_DB.get(patient_id, PATIENT_DB["P001"])
    return {
        "patient": patient,
        "kpis": {
            "cognitiveScore": {"value": "78.5%", "delta": "+6.5%", "isPositive": True},
            "sessionCompletion": {"value": "3 / 3", "label": "100% Completed Today", "isPositive": True},
            "engagementIndex": {"value": "Attentive", "label": "Normal baseline signals", "isPositive": True},
            "medicationCompliance": {"value": "100%", "label": "2 of 2 Taken on time", "isPositive": True},
        },
        "recentActivity": [
            {"title": "Memory Match Completed", "time": "10:15 AM", "score": "85%", "detail": "Found 3 pairs with 0 errors"},
            {"title": "Subah Ki Dawai Taken", "time": "9:02 AM", "score": "On Time", "detail": "BP medication acknowledged"},
            {"title": "Morning Brain Workout Started", "time": "10:12 AM", "score": "Active", "detail": "Session SESS-20260912"},
        ],
        "cognitiveTrend7Days": {
            "labels": ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Today"],
            "accuracy": [68, 70, 72, 75, 74, 77, 78.5],
            "reactionTime": [6.2, 5.8, 5.5, 5.1, 5.2, 4.8, 4.4],
        }
    }

# --- 3. Cognitive Games Endpoints ---
@app.get("/api/v1/games/today")
def get_today_games():
    return {
        "session_id": f"SESS-{datetime.date.today().isoformat()}",
        "games": ["memory_match", "remember_recall", "routine_recall"],
        "recommended_difficulty": "easy",
        "estimated_minutes": 8,
    }

@app.post("/api/v1/games/result")
def post_game_result(res: GameResultPayload):
    GAME_RESULTS_DB.append(res.model_dump())
    # Adaptive rule engine evaluation:
    next_diff = "medium" if res.accuracy >= 0.85 else ("easy" if res.accuracy < 0.65 else "easy")
    return {
        "status": "recorded",
        "recorded_id": res.id or f"RES-{len(GAME_RESULTS_DB)}",
        "adaptive_difficulty_recommendation": next_diff,
        "message": "Telemetry successfully ingested into baseline engine"
    }

# --- 4. Reminders Endpoints ---
@app.get("/api/v1/reminders")
def list_reminders():
    return REMINDERS_DB

@app.post("/api/v1/reminders")
def create_reminder(payload: ReminderPayload):
    item = payload.model_dump()
    item["id"] = payload.id or f"REM-{len(REMINDERS_DB)+1:02d}"
    item["active"] = True
    REMINDERS_DB.append(item)
    return {"status": "created", "item": item}

@app.post("/api/v1/reminders/{rem_id}/ack")
def acknowledge_reminder(rem_id: str):
    return {"status": "acknowledged", "reminder_id": rem_id, "timestamp": datetime.datetime.now().isoformat()}

# --- 5. Voice Companion Endpoints ---
@app.post("/api/v1/voice/chat")
def voice_chat(req: VoiceChatRequest):
    t = req.transcript.lower()
    if "dawai" in t or "medicine" in t or "goli" in t:
        reply = "Aapki agli dawai ka samay subah 9 baje hai. Sab theek chal raha hai."
    elif "khel" in t or "game" in t or "shuru" in t:
        reply = "Aaj ke 3 saral khel tayar hain. Start button dabakar shuru karein."
    elif "beti" in t or "sunita" in t or "call" in t:
        reply = "Maine Sunita Ji ko notification bhej diya hai. Wo aapse jald baat karengi."
    else:
        reply = "Aapki baat sunkar achha laga. Aaj aap kaisa mehsoos kar rahe hain?"
    return {"reply_text": reply}

# --- 6. Contextual Camera Capture Endpoint ---
@app.post("/api/v1/emotion/capture")
async def capture_emotion(frame: UploadFile = File(...)):
    return {
        "status": "processed",
        "engagement_signal": "attentive",
        "confidence": 0.86,
        "privacy_guarantee": "Frame purged immediately after feature extraction"
    }

# --- 7. Offline Batch Sync Endpoint ---
@app.post("/api/v1/sync/batch")
def sync_batch(payload: dict):
    return {
        "status": "synced",
        "items_processed": len(payload.get("items", [])),
        "synced_at": datetime.datetime.now().isoformat()
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="127.0.0.1", port=8000)
