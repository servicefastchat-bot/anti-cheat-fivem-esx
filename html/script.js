// Anti-Cheat UI Script
// Handles notifications and status display

let antiCheatStatus = {
    active: true,
    detectionLevel: 'High',
    lastCheck: new Date()
};

// Listen for messages from NUI
window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.action) {
        case 'showWarning':
            showWarning(data.violation, data.count, data.max);
            break;
        case 'showBanned':
            showBanned(data.reason, data.expire);
            break;
        case 'showStatus':
            showStatus(data.active, data.level);
            break;
        case 'hideAll':
            hideAll();
            break;
        case 'updateStatus':
            updateStatus(data.active, data.level);
            break;
    }
});

// Show warning
function showWarning(violation, count, max) {
    hideAll();
    
    const warningDiv = document.getElementById('anticheat-warning');
    const messageDiv = document.getElementById('warning-message');
    const countDiv = document.getElementById('violation-count');
    
    messageDiv.textContent = `Violation: ${violation}`;
    countDiv.textContent = `Count: ${count}/${max}`;
    
    warningDiv.classList.remove('hidden');
    
    // Auto-hide after 5 seconds
    setTimeout(() => {
        warningDiv.classList.add('hidden');
    }, 5000);
}

// Show banned screen
function showBanned(reason, expire) {
    hideAll();
    
    const bannedDiv = document.getElementById('anticheat-banned');
    const reasonDiv = document.getElementById('ban-reason');
    const expireDiv = document.getElementById('ban-expire');
    
    reasonDiv.textContent = `Reason: ${reason}`;
    expireDiv.textContent = `Expire: ${expire}`;
    
    bannedDiv.classList.remove('hidden');
}

// Show status
function showStatus(active, level) {
    const statusDiv = document.getElementById('anticheat-status');
    const statusText = document.getElementById('system-status');
    const levelText = document.getElementById('detection-level');
    
    antiCheatStatus.active = active;
    antiCheatStatus.detectionLevel = level;
    antiCheatStatus.lastCheck = new Date();
    
    statusText.textContent = active ? 'Active' : 'Inactive';
    statusText.className = active ? 'status-active' : 'status-inactive';
    
    levelText.textContent = level;
    
    statusDiv.classList.remove('hidden');
    
    // Update last check time
    updateLastCheck();
}

// Update status
function updateStatus(active, level) {
    antiCheatStatus.active = active;
    antiCheatStatus.detectionLevel = level;
    antiCheatStatus.lastCheck = new Date();
    
    const statusText = document.getElementById('system-status');
    const levelText = document.getElementById('detection-level');
    
    statusText.textContent = active ? 'Active' : 'Inactive';
    statusText.className = active ? 'status-active' : 'status-inactive';
    
    levelText.textContent = level;
    
    updateLastCheck();
}

// Update last check time
function updateLastCheck() {
    const lastCheckDiv = document.getElementById('last-check');
    const now = new Date();
    const timeString = now.toLocaleTimeString();
    lastCheckDiv.textContent = timeString;
}

// Hide all elements
function hideAll() {
    document.getElementById('anticheat-warning').classList.add('hidden');
    document.getElementById('anticheat-banned').classList.add('hidden');
    document.getElementById('anticheat-status').classList.add('hidden');
}

// Initialize
document.addEventListener('DOMContentLoaded', function() {
    // Send ready message to client
    fetch(`https://${GetParentResourceName()}/ready`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({})
    });
    
    // Update last check time every second
    setInterval(updateLastCheck, 1000);
});

// Close status panel on escape
document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape') {
        const statusDiv = document.getElementById('anticheat-status');
        if (!statusDiv.classList.contains('hidden')) {
            statusDiv.classList.add('hidden');
        }
    }
});
