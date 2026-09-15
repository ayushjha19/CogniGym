/**
 * Actionable Alerts & Clinical Intervention Logging
 */

document.addEventListener('DOMContentLoaded', () => {
  const container = document.getElementById('alertsContainer');

  function renderAlerts() {
    const list = window.caregiverApi.getAlerts();
    const openAlerts = list.filter(a => a.status === 'open');

    if (openAlerts.length === 0) {
      container.innerHTML = `
        <div class="glass-card" style="text-align: center; padding: 48px 24px;">
          <span style="font-size: 48px;">🟢</span>
          <h3 style="font-size: 20px; margin-top: 12px;">All Patient Signals Nominal</h3>
          <p style="color: var(--text-secondary); font-size: 14px; margin-top: 6px;">
            No active risks, missed medications, or negative behavioral drifts detected in the last 48 hours.
          </p>
        </div>
      `;
      return;
    }

    container.innerHTML = openAlerts.map(alert => `
      <div class="glass-card" style="border-left: 4px solid ${alert.severity === 'danger' ? 'var(--accent-danger)' : 'var(--accent-warning)'};">
        <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 10px; flex-wrap: wrap; gap: 8px;">
          <div style="display: flex; align-items: center; gap: 10px;">
            <span style="font-size: 22px;">${alert.severity === 'danger' ? '🚨' : '⚠️'}</span>
            <h3 style="font-size: 17px; font-weight: 600;">${alert.title}</h3>
          </div>
          <span class="badge ${alert.severity === 'danger' ? 'badge-danger' : 'badge-warning'}">
            ${alert.timestamp}
          </span>
        </div>

        <p style="font-size: 14px; color: var(--text-secondary); line-height: 1.5; margin-bottom: 16px;">
          ${alert.description}
        </p>

        ${alert.notes && alert.notes.length > 0 ? `
          <div style="background: #F8FAFC; border-radius: var(--radius-sm); padding: 12px 16px; margin-bottom: 16px; border: 1px solid var(--border-subtle);">
            <strong style="font-size: 12px; color: var(--accent-primary); text-transform: uppercase; letter-spacing: 0.5px;">Caregiver Notes Logged:</strong>
            <ul style="margin-left: 18px; margin-top: 6px; font-size: 13.5px; color: var(--text-primary);">
              ${alert.notes.map(n => `<li>${n}</li>`).join('')}
            </ul>
          </div>
        ` : ''}

        <div style="display: flex; justify-content: flex-end; gap: 12px;">
          <button class="btn btn-secondary btn-sm" onclick="addInterventionNote('${alert.id}')">
            + Log Caregiver Note 📝
          </button>
          <button class="btn btn-success btn-sm" onclick="resolveAlertItem('${alert.id}')">
            Mark Resolved ✓
          </button>
        </div>
      </div>
    `).join('');
  }

  window.addInterventionNote = function(id) {
    const note = prompt("Enter observation / intervention note (e.g., 'Called Ram Ji, gave warm water.'):");
    if (note && note.trim()) {
      const list = window.caregiverApi.getAlerts();
      const item = list.find(a => a.id === id);
      if (item) {
        item.notes.push(note.trim());
        localStorage.setItem('caregiver_alerts', JSON.stringify(list));
        renderAlerts();
      }
    }
  };

  window.resolveAlertItem = function(id) {
    if (confirm("Mark this alert as resolved?")) {
      window.caregiverApi.resolveAlert(id);
      renderAlerts();
    }
  };

  renderAlerts();
});
