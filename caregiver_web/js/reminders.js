/**
 * Reminders Management & Web Speech API Voice Preview
 */

document.addEventListener('DOMContentLoaded', () => {
  const tableBody = document.getElementById('remindersTableBody');
  const modal = document.getElementById('reminderModal');
  const openModalBtn = document.getElementById('openReminderModalBtn');
  const closeModalBtn = document.getElementById('closeReminderModalBtn');
  const cancelModalBtn = document.getElementById('cancelModalBtn');
  const saveReminderBtn = document.getElementById('saveReminderBtn');
  const testVoiceInputBtn = document.getElementById('testVoiceInputBtn');

  // Load and Render Reminders
  function renderReminders() {
    const list = window.caregiverApi.getReminders();
    tableBody.innerHTML = list.map(rem => `
      <tr>
        <td>
          <span style="font-size: 20px; vertical-align: middle; margin-right: 6px;">
            ${rem.category === 'medicine' ? '💊' : (rem.category === 'water' ? '💧' : (rem.category === 'meal' ? '🍽️' : '🚶'))}
          </span>
          <span style="text-transform: capitalize; font-weight: 500;">${rem.category}</span>
        </td>
        <td style="font-weight: 600;">${rem.title}</td>
        <td style="font-size: 13.5px; color: var(--accent-cyan); font-weight: 600;">${rem.time}</td>
        <td style="color: var(--text-secondary);">${rem.repeat}</td>
        <td>
          <button class="btn btn-secondary btn-sm" onclick="speakPrompt('${escape(rem.voiceText || rem.title)}')">
            Test Voice 🔊
          </button>
        </td>
        <td>
          <span class="badge ${rem.active ? 'badge-success' : 'badge-warning'}">
            ${rem.active ? 'Active' : 'Paused'}
          </span>
        </td>
        <td>
          <button class="btn btn-danger btn-sm" onclick="deleteItem('${rem.id}')">
            Delete ✕
          </button>
        </td>
      </tr>
    `).join('');
  }

  // Voice Preview using Browser Web Speech Synthesis
  window.speakPrompt = function(escapedText) {
    const text = unescape(escapedText);
    if ('speechSynthesis' in window) {
      window.speechSynthesis.cancel();
      const utterance = new SpeechSynthesisUtterance(text);
      utterance.lang = 'hi-IN';
      utterance.rate = 0.85; // Slightly slower, comforting cadence
      window.speechSynthesis.speak(utterance);
    } else {
      alert("TTS Audio Preview: " + text);
    }
  };

  // Delete Reminder
  window.deleteItem = function(id) {
    if (confirm("Are you sure you want to remove this reminder?")) {
      window.caregiverApi.deleteReminder(id);
      renderReminders();
    }
  };

  // Modal Open / Close
  openModalBtn.addEventListener('click', () => modal.classList.add('active'));
  closeModalBtn.addEventListener('click', () => modal.classList.remove('active'));
  cancelModalBtn.addEventListener('click', () => modal.classList.remove('active'));

  // Test modal input voice
  testVoiceInputBtn.addEventListener('click', () => {
    const text = document.getElementById('remVoiceText').value || document.getElementById('remTitle').value;
    if (text) {
      window.speakPrompt(escape(text));
    } else {
      alert("Please enter a title or prompt first.");
    }
  });

  // Save Reminder
  saveReminderBtn.addEventListener('click', () => {
    const title = document.getElementById('remTitle').value.trim();
    const category = document.getElementById('remCategory').value;
    const time = document.getElementById('remTime').value.trim();
    const repeat = document.getElementById('remRepeat').value;
    const voiceText = document.getElementById('remVoiceText').value.trim();

    if (!title || !time) {
      alert("Please enter a reminder title and time.");
      return;
    }

    window.caregiverApi.saveReminder({
      title,
      category,
      time,
      repeat,
      voice: true,
      voiceText: voiceText || title,
      active: true,
    });

    modal.classList.remove('active');
    document.getElementById('reminderForm').reset();
    renderReminders();
  });

  renderReminders();
});
