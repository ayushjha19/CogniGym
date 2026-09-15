/**
 * Cognitive Analytics Radar & Longitudinal Progression Charts (Light Positive Theme)
 */

document.addEventListener('DOMContentLoaded', async () => {
  const analytics = await window.caregiverApi.getCognitiveAnalytics();

  // 1. Render Cognitive Domain Radar Chart
  const radarCtx = document.getElementById('radarChart');
  if (radarCtx && analytics.domains) {
    new Chart(radarCtx, {
      type: 'radar',
      data: {
        labels: analytics.domains.labels,
        datasets: [
          {
            label: 'Current Patient Scores',
            data: analytics.domains.patientScores,
            borderColor: '#2563EB',
            backgroundColor: 'rgba(37, 99, 235, 0.18)',
            borderWidth: 2.5,
            pointBackgroundColor: '#2563EB',
            pointRadius: 4,
          },
          {
            label: 'Personal Baseline',
            data: analytics.domains.baselineScores,
            borderColor: '#64748B',
            backgroundColor: 'rgba(100, 116, 139, 0.08)',
            borderWidth: 2,
            borderDash: [4, 4],
            pointBackgroundColor: '#64748B',
            pointRadius: 3,
          }
        ]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: {
            position: 'top',
            labels: { color: '#0F172A', font: { family: 'Inter', size: 12.5, weight: '600' } }
          }
        },
        scales: {
          r: {
            angleLines: { color: 'rgba(0, 0, 0, 0.08)' },
            grid: { color: 'rgba(0, 0, 0, 0.08)' },
            pointLabels: {
              color: '#0F172A',
              font: { family: 'Inter', size: 12.5, weight: '700' }
            },
            ticks: {
              backdropColor: 'transparent',
              color: '#64748B',
              min: 40,
              max: 100,
              stepSize: 20,
            }
          }
        }
      }
    });
  }

  // 2. Render 30-Day Longitudinal Chart
  const longCtx = document.getElementById('longitudinalChart');
  if (longCtx && analytics.timeSeries30Days) {
    new Chart(longCtx, {
      type: 'line',
      data: {
        labels: analytics.timeSeries30Days.labels,
        datasets: [
          {
            label: 'Accuracy (%)',
            data: analytics.timeSeries30Days.accuracy,
            borderColor: '#2563EB',
            backgroundColor: 'rgba(37, 99, 235, 0.08)',
            fill: true,
            tension: 0.35,
            borderWidth: 2.5,
          },
          {
            label: 'Engagement Signal Index (%)',
            data: analytics.timeSeries30Days.engagementSignal,
            borderColor: '#7C3AED',
            backgroundColor: 'transparent',
            tension: 0.35,
            borderWidth: 2.5,
          },
          {
            label: 'Reaction Time (sec)',
            data: analytics.timeSeries30Days.reactionSeconds,
            borderColor: '#059669',
            backgroundColor: 'transparent',
            borderDash: [5, 5],
            tension: 0.35,
            borderWidth: 2,
            yAxisID: 'y1',
          }
        ]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: {
            position: 'top',
            labels: { color: '#0F172A', font: { family: 'Inter', size: 12.5, weight: '600' } }
          },
          tooltip: {
            backgroundColor: '#0F172A',
            titleColor: '#FFFFFF',
            bodyColor: '#E2E8F0',
            padding: 12,
            cornerRadius: 8,
          }
        },
        scales: {
          x: {
            grid: { color: 'rgba(0, 0, 0, 0.04)' },
            ticks: { color: '#64748B' }
          },
          y: {
            min: 50,
            max: 100,
            grid: { color: 'rgba(0, 0, 0, 0.04)' },
            ticks: { color: '#2563EB', font: { family: 'Inter', weight: '600' } }
          },
          y1: {
            position: 'right',
            min: 2,
            max: 10,
            grid: { drawOnChartArea: false },
            ticks: { color: '#059669', font: { family: 'Inter', weight: '600' } }
          }
        }
      }
    });
  }
});
