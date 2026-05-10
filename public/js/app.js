// LearnSphere — Shared JavaScript Utilities
const API_BASE = '/api';

// Current user (simulated session)
let currentUser = JSON.parse(localStorage.getItem('ls_user')) || null;

function setCurrentUser(user) {
    currentUser = user;
    localStorage.setItem('ls_user', JSON.stringify(user));
}

function logout() {
    currentUser = null;
    localStorage.removeItem('ls_user');
    window.location.href = '/login.html';
}

function requireAuth() {
    if (!currentUser) {
        window.location.href = '/login.html';
        return false;
    }
    return true;
}

// API helpers
async function api(endpoint, options = {}) {
    const res = await fetch(`${API_BASE}${endpoint}`, {
        headers: { 'Content-Type': 'application/json', ...options.headers },
        ...options,
        body: options.body ? JSON.stringify(options.body) : undefined
    });
    const data = await res.json();
    if (!res.ok) throw new Error(data.error || 'API Error');
    return data;
}

const apiGet = (endpoint) => api(endpoint);
const apiPost = (endpoint, body) => api(endpoint, { method: 'POST', body });
const apiPut = (endpoint, body) => api(endpoint, { method: 'PUT', body });

// Toast notifications
function showToast(message, type = 'success') {
    let container = document.querySelector('.toast-container');
    if (!container) {
        container = document.createElement('div');
        container.className = 'toast-container';
        document.body.appendChild(container);
    }
    const toast = document.createElement('div');
    toast.className = `toast toast-${type}`;
    toast.innerHTML = `<span>${type === 'success' ? '✓' : '✕'}</span><span>${message}</span>`;
    container.appendChild(toast);
    setTimeout(() => toast.remove(), 3000);
}

// Render star rating
function renderStars(rating, max = 5) {
    let html = '<div class="stars">';
    for (let i = 1; i <= max; i++) {
        html += `<span class="star ${i <= Math.round(rating) ? 'filled' : ''}">★</span>`;
    }
    html += '</div>';
    return html;
}

// Avatar with initial
function renderAvatar(name, size = '') {
    const initial = (name || '?')[0].toUpperCase();
    const colors = ['#8b5cf6', '#06b6d4', '#ec4899', '#10b981', '#f59e0b'];
    const color = colors[initial.charCodeAt(0) % colors.length];
    const sizeClass = size ? `avatar-${size}` : '';
    return `<div class="avatar ${sizeClass}" style="background:${color};color:#fff">${initial}</div>`;
}

// Format date
function formatDate(dateStr) {
    const d = new Date(dateStr);
    return d.toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
}

function formatDateTime(dateStr) {
    const d = new Date(dateStr);
    return d.toLocaleDateString('en-US', { month: 'short', day: 'numeric', hour: 'numeric', minute: '2-digit' });
}

function timeAgo(dateStr) {
    const seconds = Math.floor((new Date() - new Date(dateStr)) / 1000);
    const intervals = [
        { label: 'year', seconds: 31536000 },
        { label: 'month', seconds: 2592000 },
        { label: 'week', seconds: 604800 },
        { label: 'day', seconds: 86400 },
        { label: 'hour', seconds: 3600 },
        { label: 'minute', seconds: 60 }
    ];
    for (const { label, seconds: s } of intervals) {
        const count = Math.floor(seconds / s);
        if (count >= 1) return `${count} ${label}${count > 1 ? 's' : ''} ago`;
    }
    return 'just now';
}

// Status badge
function statusBadge(status) {
    const map = {
        pending: 'amber', confirmed: 'cyan', completed: 'green',
        cancelled: 'red', in_progress: 'purple', active: 'green',
        archived: 'red', full: 'pink', open: 'cyan', matched: 'green', closed: 'red'
    };
    return `<span class="badge badge-${map[status] || 'purple'}">${status.replace('_', ' ')}</span>`;
}

// Proficiency badge
function proficiencyBadge(level) {
    const map = { beginner: 'cyan', intermediate: 'amber', advanced: 'purple', expert: 'pink' };
    return `<span class="badge badge-${map[level] || 'purple'}">${level}</span>`;
}

// Render navbar
function renderNavbar() {
    const nav = document.getElementById('navbar');
    if (!nav) return;

    const page = window.location.pathname.split('/').pop().replace('.html', '') || 'index';

    const links = [
        { href: '/dashboard.html', label: 'Dashboard', icon: '📊' },
        { href: '/skills.html', label: 'Skills', icon: '🎯' },
        { href: '/sessions.html', label: 'Sessions', icon: '📅' },
        { href: '/groups.html', label: 'Groups', icon: '👥' },
        { href: '/forum.html', label: 'Forum', icon: '💬' },
        { href: '/resources.html', label: 'Resources', icon: '📚' }
    ];

    nav.innerHTML = `
        <a href="/index.html" class="logo">
            <svg viewBox="0 0 24 24" fill="none" stroke="url(#grad)" stroke-width="2">
                <defs><linearGradient id="grad" x1="0%" y1="0%" x2="100%" y2="100%">
                    <stop offset="0%" style="stop-color:#8b5cf6"/>
                    <stop offset="100%" style="stop-color:#06b6d4"/>
                </linearGradient></defs>
                <path d="M12 2L2 7l10 5 10-5-10-5zM2 17l10 5 10-5M2 12l10 5 10-5"/>
            </svg>
            LearnSphere
        </a>
        <nav class="nav-links">
            ${links.map(l => `<a href="${l.href}" class="${page === l.href.split('/').pop().replace('.html', '') ? 'active' : ''}">${l.icon} ${l.label}</a>`).join('')}
        </nav>
        <div class="nav-user">
            ${currentUser ? `
                <span class="xp-badge">⚡ ${currentUser.xp_points || 0} XP</span>
                <div class="user-avatar" onclick="logout()" title="Click to logout">${(currentUser.full_name || 'U')[0]}</div>
            ` : `
                <a href="/login.html" class="btn btn-primary btn-sm">Sign In</a>
            `}
        </div>
    `;
}

// Init navbar on every page
document.addEventListener('DOMContentLoaded', renderNavbar);
