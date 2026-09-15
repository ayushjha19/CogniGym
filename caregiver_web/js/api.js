/**
 * CogniGym Caregiver Portal - API & Data Service Layer
 * Supports live FastAPI connection with graceful fallback to rich mock data.
 */

const API_BASE_URL = 'http://127.0.0.1:8000/api/v1';

class CaregiverApi {
  constructor() {
    this.token = localStorage.getItem('caregiver_token') || 'demo_caregiver_token';
  }

  // --- Header Helpers ---
  getHeaders() {
    return {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${this.token}`,
    };
  }

  // --- Auth ---
  async login(email, password) {
    try {
      const res = await fetch(`${API_BASE_URL}/auth/caregiver-login`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ email, password }),
      });
      if (res.ok) {
        const data = await res.json();
        localStorage.setItem('caregiver_token', data.token);
        this.token = data.token;
        return data;
      }
    } catch (e) {
      console.warn("Backend offline, using demo auth session.");
    }
    // Demo fallback session
    const demoToken = 'caregiver_demo_jwt_9876';
    localStorage.setItem('caregiver_token', demoToken);
    this.token = demoToken;
    return { token: demoToken, caregiver: { name: 'Sunita Sharma', role: 'Primary Caregiver' } };
  }

  // --- Patient Overview & KPIs ---
  async getDashboardData(patientId = 'P001') {
    try {
      const res = await fetch(`${API_BASE_URL}/patients/${patientId}/dashboard`, {
        headers: this.getHeaders(),
      });
      if (res.ok) return await res.json();
    } catch (e) {
      // Return structured offline/demo dashboard data
    }

    return {
      patient: {
        id: 'P001',
        name: 'Ram Kumar Ji',
        age: 72,
        diagnosisContext: 'Early-stage Mild Cognitive Impairment (MCI)',
        caregiver: 'Sunita Sharma (Daughter)',
        baselineScore: 72.0,
        currentScore: 78.5,
        streakDays: 5,
        syncStatus: 'Live Connected',
      },
      kpis: {
        cognitiveScore: { value: '78.5%', delta: '+6.5%', isPositive: true },
        sessionCompletion: { value: '3 / 3', label: '100% Completed Today', isPositive: true },
        engagementIndex: { value: 'Attentive', label: 'Normal baseline signals', isPositive: true },
        medicationCompliance: { value: '100%', label: '2 of 2 Taken on time', isPositive: true },
      },
      recentActivity: [
        { title: 'Memory Match Completed', time: '10:15 AM', score: '85%', detail: 'Found all 3 pairs with 0 errors' },
        { title: 'Subah Ki Dawai Taken', time: '9:02 AM', score: 'On Time', detail: 'BP & Sugar medication confirmed' },
        { title: 'Morning Brain Workout Started', time: '10:12 AM', score: 'Active', detail: 'Session SESS-20260912' },
        { title: 'Voice Sathi Interaction', time: 'Yesterday 4:30 PM', score: '3 mins', detail: 'Discussed family memories' },
      ],
      cognitiveTrend7Days: {
        labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Today'],
        accuracy: [68, 70, 72, 75, 74, 77, 78.5],
        reactionTime: [6.2, 5.8, 5.5, 5.1, 5.2, 4.8, 4.4],
      }
    };
  }

  // --- Detailed 30-Day Cognitive Analytics ---
  async getCognitiveAnalytics(patientId = 'P001') {
    return {
      domains: {
        labels: ['Associative Memory', 'Visual Recall', 'Routine Sequencing', 'Reaction Velocity', 'Attention Span'],
        patientScores: [82, 75, 88, 70, 76],
        baselineScores: [72, 70, 78, 65, 70],
      },
      timeSeries30Days: {
        labels: Array.from({ length: 15 }, (_, i) => `Day ${i * 2 + 1}`),
        accuracy: [65, 68, 67, 72, 70, 74, 73, 76, 75, 78, 77, 80, 79, 81, 82],
        reactionSeconds: [7.1, 6.8, 6.5, 6.2, 6.0, 5.7, 5.5, 5.3, 5.1, 4.9, 4.8, 4.6, 4.5, 4.3, 4.2],
        engagementSignal: [60, 65, 68, 70, 72, 75, 73, 80, 82, 85, 83, 88, 86, 90, 89],
      }
    };
  }

  // --- Reminders CRUD ---
  getReminders() {
    const cached = localStorage.getItem('caregiver_reminders');
    if (cached) return JSON.parse(cached);

    const initial = [
      { id: 'REM-01', title: 'Subah Ki Dawai (BP & Sugar)', category: 'medicine', time: '09:00 AM', repeat: 'Daily', voice: true, voiceText: 'Namaste Ram Ji, ab aapki BP dawai lene ka samay ho gaya hai.', active: true },
      { id: 'REM-02', title: 'Taza Paani Piyein', category: 'water', time: '11:00 AM', repeat: 'Daily', voice: true, voiceText: 'Ek gilaas taaza paani zaroor piyein.', active: true },
      { id: 'REM-03', title: 'Dopehar Ka Khana (Lunch)', category: 'meal', time: '01:30 PM', repeat: 'Daily', voice: false, voiceText: '', active: true },
      { id: 'REM-04', title: 'Sham Ki Sair (Garden Walk)', category: 'exercise', time: '05:30 PM', repeat: 'Daily', voice: true, voiceText: 'Aadhe ghante ke liye park mein tahalne ka samay ho gaya hai.', active: true },
    ];
    localStorage.setItem('caregiver_reminders', JSON.stringify(initial));
    return initial;
  }

  saveReminder(reminder) {
    const list = this.getReminders();
    if (reminder.id) {
      const idx = list.findIndex(r => r.id === reminder.id);
      if (idx !== -1) list[idx] = reminder;
    } else {
      reminder.id = 'REM-' + Date.now();
      list.push(reminder);
    }
    localStorage.setItem('caregiver_reminders', JSON.stringify(list));
    return list;
  }

  deleteReminder(id) {
    let list = this.getReminders();
    list = list.filter(r => r.id !== id);
    localStorage.setItem('caregiver_reminders', JSON.stringify(list));
    return list;
  }

  // --- Memory Lane Gallery ---
  getMemories() {
    const cached = localStorage.getItem('caregiver_memories');
    if (cached) return JSON.parse(cached);

    const initial = [
      {
        id: 'MEM-01',
        title: 'Poti Ananya Ka 5th Birthday',
        description: '2019 mein hum sab Jaipur mein ikattha hue the. Ananya ne chocolate cake cut kiya tha aur Ram Ji ne sabse pehle aashirwad diya.',
        relationship: 'Poti Ananya',
        dateContext: 'Jaipur, 2019',
        audioNote: 'Papa, ye Ananya ke 5th birthday ka photo hai. Aapne usko gudiya gift ki thi.',
      },
      {
        id: 'MEM-02',
        title: 'Hamara Gaon Wala Purana Ghar',
        description: 'Alwar ke aangan mein lamba neem ka ped, jahan dopahar mein chai peete the aur parivar ke sabhi log baatein karte the.',
        relationship: 'Gaon Ka Ghar',
        dateContext: 'Alwar, Rajasthan',
        audioNote: 'Papa, ye hamara Alwar wala aangan hai jahan aap neem ke ped ke neeche baithte the.',
      },
      {
        id: 'MEM-03',
        title: 'Diwali Pooja Aur Parivar',
        description: 'Saare bache aur poore parivar ke sath Lakshmi Pooja ke baad phuljhadi jalate hue.',
        relationship: 'Diwali Festival',
        dateContext: 'Diwali 2021',
        audioNote: 'Diwali ki sham ki pooja aur sabhi bachon ka pyara aashirwad.',
      },
    ];
    localStorage.setItem('caregiver_memories', JSON.stringify(initial));
    return initial;
  }

  saveMemory(memory) {
    const list = this.getMemories();
    memory.id = 'MEM-' + Date.now();
    list.unshift(memory);
    localStorage.setItem('caregiver_memories', JSON.stringify(list));
    return list;
  }

  // --- Actionable Clinical Alerts ---
  getAlerts() {
    const cached = localStorage.getItem('caregiver_alerts');
    if (cached) return JSON.parse(cached);

    const initial = [
      {
        id: 'ALT-101',
        severity: 'warning',
        title: 'Evening Hydration Missed Yesterday',
        description: 'Patient unacknowledged 5:00 PM water reminder yesterday. Re-prompt scheduled today.',
        timestamp: '14 hours ago',
        status: 'open',
        notes: [],
      },
      {
        id: 'ALT-102',
        severity: 'info',
        title: 'Cognitive Baseline Improvement (+6.5%)',
        description: 'Consistent high accuracy (>80%) in Memory Match over 5 consecutive sessions.',
        timestamp: 'Today at 10:20 AM',
        status: 'open',
        notes: ['Patient was very enthusiastic today - noted by Sunita'],
      }
    ];
    localStorage.setItem('caregiver_alerts', JSON.stringify(initial));
    return initial;
  }

  resolveAlert(id, noteText = '') {
    const list = this.getAlerts();
    const alert = list.find(a => a.id === id);
    if (alert) {
      alert.status = 'resolved';
      if (noteText) alert.notes.push(noteText);
      localStorage.setItem('caregiver_alerts', JSON.stringify(list));
    }
    return list;
  }
}

window.caregiverApi = new CaregiverApi();
