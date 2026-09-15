/**
 * Dashboard Logic & Chart.js Integration (Light Positive Clinical Theme)
 */

document.addEventListener('DOMContentLoaded', async () => {
  // Mobile nav toggle
  const mobileBtn = document.getElementById('mobileMenuBtn');
  const sidebar = document.getElementById('sidebar');
  if (mobileBtn && sidebar) {
    mobileBtn.addEventListener('click', () => {
      sidebar.classList.toggle('open');
    });
  }

  // Load Dashboard Data
  const data = await window.caregiverApi.getDashboardData();

  // Populate Activity Stream Table
  const tableBody = document.getElementById('activityTableBody');
  if (tableBody && data.recentActivity) {
    tableBody.innerHTML = data.recentActivity.map(act => `
      <tr>
        <td>
          <div style="font-weight: 600; color: var(--text-primary);">${act.title}</div>
          <div style="font-size: 12.5px; color: var(--text-muted);">${act.detail}</div>
        </td>
        <td style="color: var(--text-secondary); font-size: 13.5px; font-weight: 500;">${act.time}</td>
        <td>
          <span class="badge badge-success">${act.score}</span>
        </td>
        <td style="font-size: 13px; color: var(--accent-primary); font-weight: 600;">✓ Synced</td>
      </tr>
    `).join('');
  }

  // Populate Quick Reminders with light card styling
  const remindersContainer = document.getElementById('quickRemindersList');
  if (remindersContainer) {
    const reminders = window.caregiverApi.getReminders();
    remindersContainer.innerHTML = reminders.slice(0, 3).map(rem => `
      <div style="display: flex; justify-content: space-between; align-items: center; padding: 12px 16px; background: #F8FAFC; border-radius: var(--radius-md); border: 1px solid var(--border-subtle);">
        <div style="display: flex; align-items: center; gap: 12px;">
          <span style="font-size: 22px;">${rem.category === 'medicine' ? '💊' : (rem.category === 'water' ? '💧' : '⏰')}</span>
          <div>
            <div style="font-size: 14px; font-weight: 700; color: var(--text-primary);">${rem.title}</div>
            <div style="font-size: 12px; color: var(--text-muted);">${rem.time} • ${rem.repeat}</div>
          </div>
        </div>
        <span class="badge ${rem.active ? 'badge-success' : 'badge-warning'}" style="font-size: 11px;">
          ${rem.active ? 'Active' : 'Paused'}
        </span>
      </div>
    `).join('');
  }

  // Render Chart.js Dual-Axis 7-Day Performance Trend (High Contrast Light Theme)
  const ctx = document.getElementById('trendChart');
  if (ctx && data.cognitiveTrend7Days) {
    new Chart(ctx, {
      type: 'line',
      data: {
        labels: data.cognitiveTrend7Days.labels,
        datasets: [
          {
            label: 'Accuracy (%)',
            data: data.cognitiveTrend7Days.accuracy,
            borderColor: '#2563EB',
            backgroundColor: 'rgba(37, 99, 235, 0.08)',
            fill: true,
            tension: 0.35,
            borderWidth: 3,
            pointBackgroundColor: '#2563EB',
            pointRadius: 4,
            yAxisID: 'y',
          },
          {
            label: 'Reaction Time (seconds)',
            data: data.cognitiveTrend7Days.reactionTime,
            borderColor: '#059669',
            backgroundColor: 'transparent',
            borderDash: [5, 5],
            tension: 0.35,
            borderWidth: 2.5,
            pointBackgroundColor: '#059669',
            pointRadius: 4,
            yAxisID: 'y1',
          }
        ]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        interaction: {
          mode: 'index',
          intersect: false,
        },
        plugins: {
          legend: {
            position: 'top',
            labels: {
              color: '#1E293B',
              font: { family: 'Inter', size: 12.5, weight: '600' }
            }
          },
          tooltip: {
            backgroundColor: '#0F172A',
            titleColor: '#FFFFFF',
            bodyColor: '#E2E8F0',
            borderColor: 'rgba(0, 0, 0, 0.1)',
            borderWidth: 1,
            padding: 12,
            cornerRadius: 8,
          }
        },
        scales: {
          x: {
            grid: { color: 'rgba(0, 0, 0, 0.04)' },
            ticks: { color: '#64748B', font: { family: 'Inter' } }
          },
          y: {
            type: 'linear',
            display: true,
            position: 'left',
            min: 50,
            max: 100,
            grid: { color: 'rgba(0, 0, 0, 0.04)' },
            ticks: {
              color: '#2563EB',
              font: { family: 'Inter', weight: '600' },
              callback: value => `${value}%`
            }
          },
          y1: {
            type: 'linear',
            display: true,
            position: 'right',
            min: 2,
            max: 8,
            grid: { drawOnChartArea: false },
            ticks: {
              color: '#059669',
              font: { family: 'Inter', weight: '600' },
              callback: value => `${value}s`
            }
          }
        }
      }
    });
  }
});
