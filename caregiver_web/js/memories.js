/**
 * Memory Lane Gallery & Voice Note Audio Synthesis
 */

document.addEventListener('DOMContentLoaded', () => {
  const gallery = document.getElementById('memoryGalleryGrid');
  const modal = document.getElementById('memoryModal');
  const openModalBtn = document.getElementById('openMemoryModalBtn');
  const closeModalBtn = document.getElementById('closeMemoryModalBtn');
  const cancelModalBtn = document.getElementById('cancelMemoryModalBtn');
  const saveMemoryBtn = document.getElementById('saveMemoryBtn');

  function renderGallery() {
    const list = window.caregiverApi.getMemories();
    gallery.innerHTML = list.map(item => `
      <div class="glass-card glass-card-interactive" style="display: flex; flex-direction: column;">
        <div style="height: 190px; background: #F8FAFC; border-radius: var(--radius-md); display: flex; align-items: center; justify-content: center; position: relative; margin-bottom: 16px; border: 1px solid var(--border-subtle);">
          <span style="font-size: 54px;">🖼️</span>
          <span class="badge badge-info" style="position: absolute; top: 12px; left: 12px; font-size: 11px;">
            ${item.relationship}
          </span>
          ${item.dateContext ? `
            <span class="badge" style="position: absolute; bottom: 12px; right: 12px; background: #FFFFFF; color: #475569; border: 1px solid var(--border-subtle); font-size: 11px;">
              📅 ${item.dateContext}
            </span>
          ` : ''}
        </div>

        <h3 style="font-size: 18px; margin-bottom: 6px; color: var(--text-primary);">${item.title}</h3>
        <p style="font-size: 13.5px; color: var(--text-secondary); line-height: 1.5; margin-bottom: 16px; flex: 1;">
          ${item.description}
        </p>

        <div style="background: #EFF6FF; border: 1px solid #BFDBFE; border-radius: var(--radius-md); padding: 12px; margin-bottom: 16px;">
          <div style="font-size: 11px; text-transform: uppercase; font-weight: 700; color: var(--accent-primary); margin-bottom: 4px;">
            🎙️ Caregiver Voice Note:
          </div>
          <p style="font-size: 12.5px; color: #1E293B; font-style: italic;">
            "${item.audioNote || 'Papa, ye hamara parivar hai.'}"
          </p>
        </div>

        <button class="btn btn-secondary btn-sm" onclick="playVoiceNote('${escape(item.audioNote || item.description)}')">
          Play Voice Note 🔊
        </button>
      </div>
    `).join('');
  }

  window.playVoiceNote = function(escapedText) {
    const text = unescape(escapedText);
    if ('speechSynthesis' in window) {
      window.speechSynthesis.cancel();
      const utterance = new SpeechSynthesisUtterance(text);
      utterance.lang = 'hi-IN';
      utterance.rate = 0.88;
      window.speechSynthesis.speak(utterance);
    } else {
      alert("Voice Note: " + text);
    }
  };

  openModalBtn.addEventListener('click', () => modal.classList.add('active'));
  closeModalBtn.addEventListener('click', () => modal.classList.remove('active'));
  cancelModalBtn.addEventListener('click', () => modal.classList.remove('active'));

  saveMemoryBtn.addEventListener('click', () => {
    const title = document.getElementById('memTitle').value.trim();
    const relationship = document.getElementById('memRelationship').value.trim();
    const dateContext = document.getElementById('memDate').value.trim();
    const description = document.getElementById('memDescription').value.trim();
    const audioNote = document.getElementById('memAudioNote').value.trim();

    if (!title || !relationship) {
      alert("Please enter title and relationship tag.");
      return;
    }

    window.caregiverApi.saveMemory({
      title,
      relationship,
      dateContext,
      description: description || 'Family memory shared with patient.',
      audioNote: audioNote || description,
    });

    modal.classList.remove('active');
    document.getElementById('memoryForm').reset();
    renderGallery();
  });

  renderGallery();
});
