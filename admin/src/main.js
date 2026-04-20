import './style.css';

const ADMIN_USERNAME = 'admin';
const ADMIN_PASSWORD = 'admin2024';
const ADMIN_NAME = 'Asadbek O.';
const ADMIN_ROLE = 'Bosh administrator';
const ADMIN_AVATAR =
  'https://lh3.googleusercontent.com/aida-public/AB6AXuB9gpFeNi768nz3Ct61X-Q5nSxcSxCiOuIaMayjyEnI3AOzbp4sNjhczXx1d6ZGr8V4Y4sPaDUnipJWqMOMdIO40-3m7LGvE8Xvg3jwpuFUa8dFNeFLey3aOTauVAudIG4Hi5hJ9SMXCABPU_rcBk_xtssjB549Rz8_o5Dn0-q_LKOeAdGvVF7epqx7wXys20BebbBE2-nXeAFFBAMqhxgBg0pH6meRMcKHHI73nnHrtLPM1-siArF8czPRy-Y1GT0eFAXhiZ3t5BO9';
const DEFAULT_API_BASE_URL = 'http://127.0.0.1:8080/v1';

const state = {
  apiBaseUrl: localStorage.getItem('admin_api_base_url') || DEFAULT_API_BASE_URL,
  isAuthed: false,
  loginUsername: '',
  loginPassword: '',
  loginError: '',
  activeTab: 'overview',
  loading: true,
  saving: false,
  error: '',
  notice: '',
  healthOk: false,
  clubCreating: false,
  lessonCreating: false,
  formMode: null,
  activePanel: null,
  data: {
    stats: null,
    users: [],
    clubs: [],
    lessons: [],
  },
  selectedClubId: null,
  selectedLessonId: null,
};

const app = document.querySelector('#app');

function esc(value) {
  return String(value ?? '')
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#39;');
}

function formatNumber(value) {
  return new Intl.NumberFormat('en-US').format(Number(value || 0));
}

function formatDate(value) {
  if (!value) return '-';
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return value;
  return new Intl.DateTimeFormat('uz-UZ', {
    dateStyle: 'medium',
    timeStyle: 'short',
  }).format(date);
}

function splitList(value) {
  return String(value ?? '')
    .split(',')
    .map((part) => part.trim())
    .filter(Boolean);
}

function joinList(value) {
  return Array.isArray(value) ? value.join(', ') : '';
}

function emptyClub() {
  return {
    id: '',
    name: '',
    language: 'English',
    languageFlag: 'EN',
    level: "Boshlang'ich",
    description: '',
    schedule: '',
    memberCount: 0,
    maxMembers: 20,
    hostName: '',
    hostAvatar: '',
    isOnline: true,
    nextSession: '',
    tags: '',
    memberIds: '',
  };
}

function emptyLesson() {
  return {
    id: '',
    title: '',
    language: 'English',
    languageFlag: 'EN',
    level: "Boshlang'ich",
    description: '',
    youtubeId: '',
    thumbnailUrl: '',
    durationMin: 0,
    teacherName: '',
    teacherAvatar: '',
    viewCount: 0,
    rating: 0,
    topics: '',
    isFree: true,
    category: 'Suhbat',
  };
}

function clubToForm(club) {
  if (!club) return emptyClub();
  return {
    id: club.id ?? '',
    name: club.name ?? '',
    language: club.language ?? 'English',
    languageFlag: club.languageFlag ?? 'EN',
    level: club.level ?? "Boshlang'ich",
    description: club.description ?? '',
    schedule: club.schedule ?? '',
    memberCount: club.memberCount ?? 0,
    maxMembers: club.maxMembers ?? 20,
    hostName: club.hostName ?? '',
    hostAvatar: club.hostAvatar ?? '',
    isOnline: Boolean(club.isOnline),
    nextSession: club.nextSession ?? '',
    tags: joinList(club.tags),
    memberIds: joinList(club.memberIds),
  };
}

function lessonToForm(lesson) {
  if (!lesson) return emptyLesson();
  return {
    id: lesson.id ?? '',
    title: lesson.title ?? '',
    language: lesson.language ?? 'English',
    languageFlag: lesson.languageFlag ?? 'EN',
    level: lesson.level ?? "Boshlang'ich",
    description: lesson.description ?? '',
    youtubeId: lesson.youtubeId ?? '',
    thumbnailUrl: lesson.thumbnailUrl ?? '',
    durationMin: lesson.durationMin ?? 0,
    teacherName: lesson.teacherName ?? '',
    teacherAvatar: lesson.teacherAvatar ?? '',
    viewCount: lesson.viewCount ?? 0,
    rating: lesson.rating ?? 0,
    topics: joinList(lesson.topics),
    isFree: Boolean(lesson.isFree ?? true),
    category: lesson.category ?? 'Suhbat',
  };
}

async function api(path, options = {}) {
  const response = await fetch(`${state.apiBaseUrl}${path}`, {
    ...options,
    headers: {
      Accept: 'application/json',
      'Content-Type': 'application/json',
      ...(options.headers || {}),
    },
  });

  const text = await response.text();
  const payload = text ? safeJsonParse(text) : null;

  if (!response.ok) {
    const message = payload && payload.error ? payload.error : `HTTP ${response.status}`;
    throw new Error(message);
  }

  return payload;
}

function safeJsonParse(text) {
  try {
    return JSON.parse(text);
  } catch {
    return text;
  }
}

function setNotice(message, kind = 'success') {
  state.notice = message;
  state.noticeKind = kind;
  render();
}

function clearNoticeLater() {
  window.clearTimeout(state.noticeTimer);
  state.noticeTimer = window.setTimeout(() => {
    state.notice = '';
    render();
  }, 2500);
}

function setError(message) {
  state.error = message;
  render();
}

function setBaseUrl(value) {
  state.apiBaseUrl = value.trim() || DEFAULT_API_BASE_URL;
  localStorage.setItem('admin_api_base_url', state.apiBaseUrl);
}

function login() {
  const username = state.loginUsername.trim();
  const password = state.loginPassword.trim();
  if (!username || !password) {
    state.loginError = 'Login va parolni kiriting.';
    render();
    return;
  }

  if (username !== ADMIN_USERNAME || password !== ADMIN_PASSWORD) {
    state.loginError = 'Login yoki parol noto\'g\'ri.';
    render();
    return;
  }

  sessionStorage.setItem('admin_authed', '1');
  state.isAuthed = true;
  state.loginError = '';
  state.activeTab = 'overview';
  state.loading = true;
  render();
  loadDashboard();
}

function logout() {
  state.isAuthed = false;
  state.loading = false;
  state.error = '';
  state.notice = '';
  state.loginUsername = '';
  state.loginPassword = '';
  state.loginError = '';
  state.formMode = null;
  render();
}

async function loadDashboard() {
  state.loading = true;
  state.error = '';
  render();

  try {
    const [health, stats, users, clubs, lessons] = await Promise.all([
      api('/health'),
      api('/admin/stats'),
      api('/admin/users'),
      api('/clubs'),
      api('/lessons'),
    ]);

    state.healthOk = Boolean(health && health.ok);
    state.data = {
      stats: stats || null,
      users: Array.isArray(users.users) ? users.users : [],
      clubs: Array.isArray(clubs.clubs) ? clubs.clubs : [],
      lessons: Array.isArray(lessons.lessons) ? lessons.lessons : [],
    };

    if (!state.selectedClubId && state.data.clubs.length) {
      state.selectedClubId = state.data.clubs[0].id;
    }

    if (!state.selectedLessonId && state.data.lessons.length) {
      state.selectedLessonId = state.data.lessons[0].id;
    }
  } catch (error) {
    state.error = error.message || 'Ma\'lumotlarni yuklab bo\'lmadi.';
  } finally {
    state.loading = false;
    render();
  }
}

function refreshData() {
  if (!state.isAuthed) return;
  loadDashboard();
}

function selectedClub() {
  return state.data.clubs.find((club) => club.id === state.selectedClubId) || null;
}

function selectedLesson() {
  return state.data.lessons.find((lesson) => lesson.id === state.selectedLessonId) || null;
}

function beginClubCreate() {
  state.selectedClubId = null;
  state.clubCreating = true;
  state.formMode = 'club-create';
  render();
}

function beginLessonCreate() {
  state.selectedLessonId = null;
  state.lessonCreating = true;
  state.formMode = 'lesson-create';
  render();
}

function resetClubForm() {
  state.selectedClubId = null;
  state.clubCreating = true;
  state.formMode = 'club-create';
  render();
}

function resetLessonForm() {
  state.selectedLessonId = null;
  state.lessonCreating = true;
  state.formMode = 'lesson-create';
  render();
}

function openPanel(panel) {
  state.activePanel = panel;
  render();
}

function closePanel() {
  state.activePanel = null;
  render();
}

function renderLogin() {
  return `
    <main class="login-shell">
      <section class="login-card">
        <div class="login-hero">
          <div class="eyebrow">Chet Tili Klubi</div>
          <h1>Admin panel</h1>
          <p>
            Klublar, darslar, foydalanuvchilar va statistikani boshqarish uchun alohida web sayt.
          </p>
          <div class="login-badges">
            <span>Backendga ulangan</span>
            <span>CRUD tayyor</span>
            <span>Chrome uchun</span>
          </div>
        </div>

        <section class="login-form">
          <h2>Kirish</h2>
          <p class="muted">Login: <strong>admin</strong></p>
          <p class="muted">Parol: <strong>admin2024</strong></p>
          <label class="field">
            <span>Login</span>
            <input id="login-username" type="text" placeholder="admin" value="${esc(state.loginUsername)}" />
          </label>
          <label class="field">
            <span>Parol</span>
            <input id="login-password" type="password" placeholder="admin2024" value="${esc(state.loginPassword)}" />
          </label>
          ${state.loginError ? `<div class="alert error">${esc(state.loginError)}</div>` : ''}
          <button class="btn primary full" id="login-btn" type="button">Admin panelga kirish</button>
        </section>
      </section>
    </main>
  `;
}

function renderStatCards() {
  const stats = state.data.stats || {};
  const cards = [
    ['Foydalanuvchilar', stats.totalUsers ?? state.data.users.length, 'Users'],
    ['Klublar', stats.totalClubs ?? state.data.clubs.length, 'Clubs'],
    ['Darslar', stats.totalLessons ?? state.data.lessons.length, 'Lessons'],
    ['Jami XP', stats.totalXpAwarded ?? 0, 'XP'],
    ['Online klublar', stats.onlineClubs ?? 0, 'Live'],
    ['Xabarlar', stats.messagesCount ?? 0, 'Chat'],
  ];

  return cards
    .map(([label, value, tag]) => {
      return [
        '<article class="stat-card card">',
        '  <div class="stat-top">',
        `    <span class="stat-tag">${esc(tag)}</span>`,
        `    <strong>${formatNumber(value)}</strong>`,
        '  </div>',
        `  <span class="stat-label">${esc(label)}</span>`,
        '</article>',
      ].join('\n');
    })
    .join('');
}

function renderOverview() {
  const stats = state.data.stats || {};
  const topUsers = [...state.data.users].sort((a, b) => (b.xp || 0) - (a.xp || 0)).slice(0, 5);
  const activeClub = state.data.clubs.find((club) => club.isOnline) || state.data.clubs[0] || null;
  const recentActivity = [
    ['Yangi dars yuklandi', 'Fransuz tili - A2 / 10 min avval', 'schedule'],
    ['Jonli efir boshlandi', 'IELTS Speaking / 24 min avval', 'live_tv'],
    ['15 ta yangi a\'zo', 'Bugun qo\'shilganlar', 'group_add'],
  ];

  return `
    <section class="stats-card">
      <div class="stat-grid">
        ${renderStatCards()}
      </div>
    </section>

    <section class="overview-layout">
      <div class="overview-main">
        <article class="card chart-box">
          <div class="chart-header">
            <div>
              <h3>Oylik XP Trendi</h3>
              <p class="muted">Chet Tili Klubi platformasining bugungi holati.</p>
            </div>
            <div class="pill-toggle">
              <span>XP</span>
              <span>Darslar</span>
            </div>
          </div>

          <div class="bars" aria-label="XP chart">
            <div class="bar light" style="height: 36%"></div>
            <div class="bar mid" style="height: 58%"></div>
            <div class="bar light" style="height: 32%"></div>
            <div class="bar" style="height: 86%"></div>
            <div class="bar mid" style="height: 48%"></div>
            <div class="bar dark" style="height: 96%"></div>
            <div class="bar dark" style="height: 72%"></div>
          </div>
          <div class="chart-labels">
            <span>YAN</span><span>FEB</span><span>MAR</span><span>APR</span><span>MAY</span><span>IYUN</span><span>IYUL</span>
          </div>
        </article>

        <article class="table-card leader-card">
          <div class="leader-head">
            <h3>Top Foydalanuvchilar</h3>
            <button class="link-btn" type="button">Hammasini ko'rish -></button>
          </div>
          <div class="overflow-auto">
            <table>
              <thead>
                <tr>
                  <th>Foydalanuvchi</th>
                  <th>Klub</th>
                  <th>XP</th>
                  <th>Holat</th>
                  <th class="text-right">Amallar</th>
                </tr>
              </thead>
              <tbody>
                ${topUsers
                  .map(
                    (user, index) => `
                      <tr>
                        <td>
                          <div class="user-top">
                            <img src="${esc(user.avatar)}" alt="${esc(user.name)}" />
                            <div>
                              <strong>${esc(user.name)}</strong>
                              <span>@${esc(user.name.toLowerCase().replace(/\s+/g, '_'))}</span>
                            </div>
                          </div>
                        </td>
                        <td>${esc(user.languages?.[0] || 'Ingliz tili')} - ${esc(String(user.level || ''))}</td>
                        <td><strong style="color: var(--primary)">${formatNumber(user.xp)} XP</strong></td>
                        <td><span class="role-pill">${user.isAdmin ? 'Admin' : 'Faol'}</span></td>
                        <td class="text-right"><span class="material-symbols-outlined" style="opacity:.5">more_vert</span></td>
                      </tr>
                    `
                  )
                  .join('')}
              </tbody>
            </table>
          </div>
        </article>
      </div>

      <aside class="overview-side">
        <div class="quick-card">
          <h3>Tezkor Amallar</h3>
          <div class="quick-grid">
            <button class="quick-item" data-action="new-club" type="button">
              <span class="quick-icon"><span class="material-symbols-outlined">person_add</span></span>
              <span>
                <strong>Yangi a'zo qo'shish</strong>
                <small>Talabalar bazasini yangilang</small>
              </span>
            </button>
            <button class="quick-item" data-action="new-lesson" type="button">
              <span class="quick-icon" style="background: var(--secondary-fixed); color: #4f5d73;"><span class="material-symbols-outlined">add_box</span></span>
              <span>
                <strong>Yangi dars yaratish</strong>
                <small>O'quv rejasini boyiting</small>
              </span>
            </button>
            <button class="quick-item" type="button">
              <span class="quick-icon" style="background: var(--tertiary-fixed); color: var(--tertiary);"><span class="material-symbols-outlined">campaign</span></span>
              <span>
                <strong>Xabarnoma yuborish</strong>
                <small>Barchani habardor qiling</small>
              </span>
            </button>
          </div>
        </div>

        <article class="spotlight-card">
          <span class="category-pill" style="margin-bottom: 12px; display:inline-flex;">Hafta klubi</span>
          <h3>${esc(activeClub?.name || 'English Speaking Club')}</h3>
          <p>${formatNumber(activeClub?.memberCount || 42)} ta faol a'zo | ${esc(activeClub?.level || 'B2 Level')}</p>
          <div class="spotlight-image"></div>
        </article>

        <article class="activity-card">
          <h3>So'nggi harakatlar</h3>
          <div class="activity-list">
            ${recentActivity
              .map(
                ([title, subtitle, icon]) => `
                  <div class="activity-item">
                    <span class="activity-dot"></span>
                    <div>
                      <strong>${esc(title)}</strong>
                      <p>${esc(subtitle)}</p>
                    </div>
                    <span class="material-symbols-outlined">${icon}</span>
                  </div>
                `
              )
              .join('')}
          </div>
        </article>
      </aside>
    </section>
  `;
}

function renderClubs() {
  const selected = selectedClub();
  const shouldCreate = state.clubCreating || (!selected && !state.selectedClubId);
  const club = shouldCreate
    ? emptyClub()
    : clubToForm(selected || state.data.clubs[0] || null);
  const selectedId = shouldCreate ? null : state.selectedClubId || club.id;

  return `
    <section class="split">
      <div class="card section">
        <div class="section-head">
          <div>
            <h2>Klublar</h2>
            <p class="muted">Yaratish, tahrirlash va o'chirish.</p>
          </div>
          <button class="btn primary" data-action="new-club" type="button">Yangi klub</button>
        </div>

        <div class="item-list">
          ${state.data.clubs
            .map(
              (item) => `
                <button class="list-item ${item.id === selectedId ? 'active' : ''}" data-action="select-club" data-id="${esc(item.id)}">
                  <span class="flag">${esc(item.languageFlag || '')}</span>
                  <span class="info">
                    <strong>${esc(item.name)}</strong>
                    <small>${esc(item.language)} | ${esc(item.level)} | ${formatNumber(item.memberCount)}/${formatNumber(item.maxMembers)}</small>
                  </span>
                  <span class="status ${item.isOnline ? 'online' : ''}">${item.isOnline ? 'Online' : 'Offline'}</span>
                </button>
              `
            )
            .join('')}
        </div>
      </div>

      <div class="card section">
        <div class="section-head">
          <div>
            <h3>${selectedId ? 'Klubni tahrirlash' : 'Yangi klub'}</h3>
            <p class="muted">${selectedId ? `ID: ${esc(selectedId)}` : "Bo'sh forma"}</p>
          </div>
          ${selectedId ? `<button class="btn danger" data-action="delete-club" data-id="${esc(selectedId)}">O'chirish</button>` : ''}
        </div>

        <form class="form-grid" id="club-form">
          <label class="field">
            <span>ID</span>
            <input name="id" value="${esc(club.id)}" ${selectedId ? 'readonly' : ''} placeholder="club_7" />
          </label>
          <label class="field">
            <span>Nomi</span>
            <input name="name" value="${esc(club.name)}" />
          </label>
          <label class="field">
            <span>Til</span>
            <input name="language" value="${esc(club.language)}" />
          </label>
          <label class="field">
            <span>Flag / belgi</span>
            <input name="languageFlag" value="${esc(club.languageFlag)}" />
          </label>
          <label class="field">
            <span>Daraja</span>
            <input name="level" value="${esc(club.level)}" />
          </label>
          <label class="field">
            <span>Sana / vaqt</span>
            <input name="schedule" value="${esc(club.schedule)}" />
          </label>
          <label class="field">
            <span>A'zolar soni</span>
            <input name="memberCount" type="number" min="0" value="${esc(club.memberCount)}" />
          </label>
          <label class="field">
            <span>Maksimum</span>
            <input name="maxMembers" type="number" min="0" value="${esc(club.maxMembers)}" />
          </label>
          <label class="field">
            <span>Host nomi</span>
            <input name="hostName" value="${esc(club.hostName)}" />
          </label>
          <label class="field">
            <span>Host avatar</span>
            <input name="hostAvatar" value="${esc(club.hostAvatar)}" />
          </label>
          <label class="field">
            <span>Keyingi session</span>
            <input name="nextSession" value="${esc(club.nextSession)}" placeholder="2024-12-31T10:00:00" />
          </label>
          <label class="field">
            <span>Taglar</span>
            <input name="tags" value="${esc(club.tags)}" placeholder="Suhbat, Yangi Boshlovchi" />
          </label>
          <label class="field">
            <span>A'zo ID lar</span>
            <input name="memberIds" value="${esc(club.memberIds)}" placeholder="user_001, user_002" />
          </label>
          <label class="field full">
            <span>Tavsif</span>
            <textarea name="description" rows="4">${esc(club.description)}</textarea>
          </label>
          <label class="check full">
            <input name="isOnline" type="checkbox" ${club.isOnline ? 'checked' : ''} />
            <span>Online klub</span>
          </label>
          <div class="form-actions full">
            <button class="btn primary" type="submit">${selectedId ? 'Saqlash' : 'Yaratish'}</button>
            <button class="btn secondary" type="button" data-action="reset-club">Tozalash</button>
          </div>
        </form>
      </div>
    </section>
  `;
}

function renderLessons() {
  const selected = selectedLesson();
  const shouldCreate = state.lessonCreating || (!selected && !state.selectedLessonId);
  const lesson = shouldCreate
    ? emptyLesson()
    : lessonToForm(selected || state.data.lessons[0] || null);
  const selectedId = shouldCreate ? null : state.selectedLessonId || lesson.id;

  return `
    <section class="split">
      <div class="card section">
        <div class="section-head">
          <div>
            <h2>Darslar</h2>
            <p class="muted">YouTube darslar va meta ma'lumotlar.</p>
          </div>
          <button class="btn primary" data-action="new-lesson" type="button">Yangi dars</button>
        </div>

        <div class="item-list">
          ${state.data.lessons
            .map(
              (item) => `
                <button class="list-item ${item.id === selectedId ? 'active' : ''}" data-action="select-lesson" data-id="${esc(item.id)}">
                  <span class="flag">${esc(item.languageFlag || '')}</span>
                  <span class="info">
                    <strong>${esc(item.title)}</strong>
                    <small>${esc(item.language)} | ${esc(item.category)} | ${formatNumber(item.viewCount)} views</small>
                  </span>
                  <span class="status">${item.isFree ? 'Free' : 'Paid'}</span>
                </button>
              `
            )
            .join('')}
        </div>
      </div>

      <div class="card section">
        <div class="section-head">
          <div>
            <h3>${selectedId ? 'Darsni tahrirlash' : 'Yangi dars'}</h3>
            <p class="muted">${selectedId ? `ID: ${esc(selectedId)}` : "Bo'sh forma"}</p>
          </div>
          ${selectedId ? `<button class="btn danger" data-action="delete-lesson" data-id="${esc(selectedId)}">O'chirish</button>` : ''}
        </div>

        <form class="form-grid" id="lesson-form">
          <label class="field">
            <span>ID</span>
            <input name="id" value="${esc(lesson.id)}" ${selectedId ? 'readonly' : ''} placeholder="lesson_9" />
          </label>
          <label class="field">
            <span>Sarlavha</span>
            <input name="title" value="${esc(lesson.title)}" />
          </label>
          <label class="field">
            <span>Til</span>
            <input name="language" value="${esc(lesson.language)}" />
          </label>
          <label class="field">
            <span>Flag / belgi</span>
            <input name="languageFlag" value="${esc(lesson.languageFlag)}" />
          </label>
          <label class="field">
            <span>Daraja</span>
            <input name="level" value="${esc(lesson.level)}" />
          </label>
          <label class="field">
            <span>Toifa</span>
            <input name="category" value="${esc(lesson.category)}" />
          </label>
          <label class="field">
            <span>YouTube ID</span>
            <input name="youtubeId" value="${esc(lesson.youtubeId)}" />
          </label>
          <label class="field">
            <span>Thumbnail</span>
            <input name="thumbnailUrl" value="${esc(lesson.thumbnailUrl)}" />
          </label>
          <label class="field">
            <span>Davomiylik minut</span>
            <input name="durationMin" type="number" min="0" value="${esc(lesson.durationMin)}" />
          </label>
          <label class="field">
            <span>O'qituvchi</span>
            <input name="teacherName" value="${esc(lesson.teacherName)}" />
          </label>
          <label class="field">
            <span>O'qituvchi avatar</span>
            <input name="teacherAvatar" value="${esc(lesson.teacherAvatar)}" />
          </label>
          <label class="field">
            <span>Ko'rishlar</span>
            <input name="viewCount" type="number" min="0" value="${esc(lesson.viewCount)}" />
          </label>
          <label class="field">
            <span>Reyting</span>
            <input name="rating" type="number" min="0" max="5" step="0.1" value="${esc(lesson.rating)}" />
          </label>
          <label class="field full">
            <span>Tavsif</span>
            <textarea name="description" rows="4">${esc(lesson.description)}</textarea>
          </label>
          <label class="field full">
            <span>Topics</span>
            <input name="topics" value="${esc(lesson.topics)}" placeholder="Salomlashish, Grammatika" />
          </label>
          <label class="check full">
            <input name="isFree" type="checkbox" ${lesson.isFree ? 'checked' : ''} />
            <span>Bepul dars</span>
          </label>
          <div class="form-actions full">
            <button class="btn primary" type="submit">${selectedId ? 'Saqlash' : 'Yaratish'}</button>
            <button class="btn secondary" type="button" data-action="reset-lesson">Tozalash</button>
          </div>
        </form>
      </div>
    </section>
  `;
}

function renderUsers() {
  return `
    <section class="card section">
      <div class="section-head">
        <div>
          <h2>Foydalanuvchilar</h2>
          <p class="muted">Ro'yxat va tezkor XP qo'shish.</p>
        </div>
        <button class="btn secondary" data-action="refresh">Yangilash</button>
      </div>

      <div class="user-grid">
        ${state.data.users
          .map(
            (user) => `
              <article class="user-card">
                <div class="user-top">
                  <img src="${esc(user.avatar)}" alt="${esc(user.name)}" />
                  <div>
                    <strong>${esc(user.name)}</strong>
                    <span>${esc(user.email || '-')}</span>
                  </div>
                  <b>${formatNumber(user.xp)} XP</b>
                </div>
                <div class="user-meta">
                  <span>Daraja ${esc(user.level)}</span>
                  <span>${esc(user.badge || '')}</span>
                  <span>${user.isAdmin ? 'Admin' : 'User'}</span>
                  <span>${formatDate(user.joinedAt)}</span>
                </div>
                <div class="row gap">
                  <button class="btn ghost" data-action="grant-xp" data-user="${esc(user.id)}" data-amount="50">+50 XP</button>
                  <button class="btn ghost" data-action="grant-xp" data-user="${esc(user.id)}" data-amount="100">+100 XP</button>
                </div>
              </article>
            `
          )
          .join('')}
      </div>
    </section>
  `;
}

function navItem(tab, icon, label, active) {
  return `
    <button class="side-link ${active ? 'active' : ''}" data-tab="${tab}" type="button">
      <span class="material-symbols-outlined">${icon}</span>
      <span>${label}</span>
    </button>
  `;
}

function renderDashboard() {
  const tab = state.activeTab;
  const titleMap = {
    overview: 'Dashboard',
    clubs: 'Klublar Boshqaruvi',
    lessons: 'Darslar Boshqaruvi',
    users: 'Foydalanuvchilar Boshqaruvi',
  };
  const searchMap = {
    overview: 'Qidiruv...',
    clubs: 'Klublarni qidirish...',
    lessons: 'Darslarni qidirish...',
    users: 'Foydalanuvchilarni qidirish...',
  };
  return `
    <div class="admin-shell">
      <aside class="sidebar">
        <div class="brand-block">
          <div class="brand-mark">
            <span class="material-symbols-outlined" style="font-variation-settings: 'FILL' 1;">school</span>
          </div>
          <div>
            <h1>Chet Tili Klubi</h1>
            <p>ADMIN PANELI</p>
          </div>
        </div>

        <nav class="side-nav">
          ${navItem('overview', 'dashboard', 'Dashboard', tab === 'overview')}
          ${navItem('clubs', 'groups', 'Klublar', tab === 'clubs')}
          ${navItem('lessons', 'school', 'Darslar', tab === 'lessons')}
          ${navItem('users', 'person', 'Foydalanuvchilar', tab === 'users')}
        </nav>

        <div class="admin-card profile-card">
          <img src="${ADMIN_AVATAR}" alt="Admin" />
          <div>
            <strong>${esc(ADMIN_NAME)}</strong>
            <span>${ADMIN_ROLE}</span>
          </div>
        </div>
      </aside>

      <main class="workspace">
        <header class="topbar">
          <div class="search-shell">
            <span class="material-symbols-outlined">search</span>
            <input type="text" placeholder="${esc(searchMap[tab])}" aria-label="Qidiruv" />
          </div>

          <div class="topbar-actions">
            <button class="icon-btn" type="button" title="Notifications" data-action="open-notifications">
              <span class="material-symbols-outlined">notifications</span>
              <span class="dot"></span>
            </button>
            <button class="icon-btn" type="button" title="Messages" data-action="open-messages">
              <span class="material-symbols-outlined">chat_bubble</span>
            </button>
            <button class="icon-btn" type="button" title="Settings" data-action="open-settings">
              <span class="material-symbols-outlined">settings</span>
            </button>
            <button class="avatar-btn" type="button" title="Admin" data-action="open-account">
              <span>Admin</span>
              <img src="${ADMIN_AVATAR}" alt="Admin avatar" />
            </button>
            <button class="btn secondary" type="button" data-action="logout">Chiqish</button>
          </div>
        </header>

        <div class="canvas">
          <section class="page-hero">
            <div>
              <h2>${titleMap[tab]}</h2>
              <p>
                ${tab === 'overview'
                  ? 'Chet Tili Klubi platformasining bugungi holati.'
                  : tab === 'clubs'
                    ? 'Chet tili klublarini boshqaring, yangi a\'zolar qo\'shing va faoliyatini kuzatib boring.'
                    : tab === 'lessons'
                      ? 'Akademiya o\'quv dasturlarini boshqarish va tahrirlash markazi.'
                      : 'Klub a\'zolarini boshqarish, ularning yutuqlarini kuzatish va rollarini tahrirlash.'}
              </p>
            </div>
            <button class="cta-btn" data-action="${tab === 'overview' ? 'refresh' : tab === 'clubs' ? 'new-club' : tab === 'lessons' ? 'new-lesson' : 'refresh'}" type="button">
              <span class="material-symbols-outlined">${tab === 'overview' ? 'sync' : 'add'}</span>
              ${tab === 'overview' ? 'Yangilash' : tab === 'clubs' ? 'Yangi klub' : tab === 'lessons' ? 'Yangi dars' : 'Yangilash'}
            </button>
          </section>

          ${state.notice ? `<div class="alert success">${esc(state.notice)}</div>` : ''}
          ${state.error ? `<div class="alert error">${esc(state.error)}</div>` : ''}
          ${state.loading ? `<div class="loading-state admin-card">Ma'lumotlar yuklanmoqda...</div>` : ''}

          ${tab === 'overview' ? renderOverview() : ''}
          ${tab === 'clubs' ? renderClubs() : ''}
          ${tab === 'lessons' ? renderLessons() : ''}
          ${tab === 'users' ? renderUsers() : ''}
        </div>

        <footer class="workspace-footer">
          <p>&copy; 2024 Chet Tili Klubi. Barcha huquqlar himoyalangan.</p>
          <div class="footer-links">
            <a href="#" onclick="return false;">Yordam</a>
            <a href="#" onclick="return false;">Qoidalar</a>
          </div>
        </footer>
      </main>

      ${state.activePanel ? renderPanelDrawer() : ''}

      <button class="fab" type="button" data-action="${tab === 'clubs' ? 'new-club' : tab === 'lessons' ? 'new-lesson' : 'refresh'}">
        <span class="material-symbols-outlined">${tab === 'clubs' || tab === 'lessons' ? 'add' : 'add'}</span>
      </button>

      <nav class="mobile-nav">
        ${navItem('overview', 'dashboard', 'Dashboard', tab === 'overview')}
        ${navItem('clubs', 'groups', 'Klublar', tab === 'clubs')}
        ${navItem('lessons', 'school', 'Darslar', tab === 'lessons')}
        ${navItem('users', 'person', 'Profil', tab === 'users')}
      </nav>
    </div>
  `;
}

function renderPanelDrawer() {
  const stats = state.data.stats || {};
  const recentUsers = [...state.data.users].sort((a, b) => (b.xp || 0) - (a.xp || 0)).slice(0, 4);
  const recentClubs = [...state.data.clubs].slice(0, 4);

  const contentMap = {
    notifications: `
      <div class="drawer-section">
        <h3>Bildirishnomalar</h3>
        <p>So'nggi tizim holati va yangiliklar.</p>
        <div class="drawer-list">
          <div class="drawer-item">Backend ulandi</div>
          <div class="drawer-item">Klublar soni: ${formatNumber(stats.totalClubs ?? state.data.clubs.length)}</div>
          <div class="drawer-item">Darslar soni: ${formatNumber(stats.totalLessons ?? state.data.lessons.length)}</div>
        </div>
      </div>
    `,
    messages: `
      <div class="drawer-section">
        <h3>Xabarlar</h3>
        <p>Tezkor yozishmalar va admin holati.</p>
        <div class="drawer-list">
          <div class="drawer-item">Yangi a'zolarni kutib olish</div>
          <div class="drawer-item">Darslar bo'yicha eslatmalar</div>
          <div class="drawer-item">Klub xabarlari</div>
        </div>
      </div>
    `,
    settings: `
      <div class="drawer-section">
        <h3>Sozlamalar</h3>
        <p>API va admin boshqaruvi.</p>
        <label class="field">
          <span>API base URL</span>
          <input id="settings-api-base-url" value="${esc(state.apiBaseUrl)}" />
        </label>
        <div class="row gap" style="margin-top: 12px;">
          <button class="btn primary" type="button" data-action="save-settings">Saqlash</button>
          <button class="btn secondary" type="button" data-action="logout">Chiqish</button>
        </div>
      </div>
    `,
    account: `
      <div class="drawer-section">
        <h3>Admin profil</h3>
        <p>${esc(ADMIN_NAME)}</p>
        <div class="drawer-list">
          <div class="drawer-item">${esc(ADMIN_ROLE)}</div>
          <div class="drawer-item">Login: ${ADMIN_USERNAME}</div>
          <div class="drawer-item">Panel: web admin</div>
        </div>
        <h4 style="margin-top:16px;">Top foydalanuvchilar</h4>
        <div class="drawer-list">
          ${recentUsers
            .map((u) => `<div class="drawer-item">${esc(u.name)} - ${formatNumber(u.xp)} XP</div>`)
            .join('')}
        </div>
      </div>
    `,
  };

  const active = state.activePanel;
  const fallbackClubs = recentClubs
    .map((club) => `<div class="drawer-item">${esc(club.name)} - ${esc(club.level)}</div>`)
    .join('');

  return `
    <div class="panel-backdrop" data-action="close-panel"></div>
    <aside class="panel-drawer">
      <div class="drawer-head">
        <strong>${active === 'notifications' ? 'Notifications' : active === 'messages' ? 'Messages' : active === 'settings' ? 'Settings' : 'Account'}</strong>
        <button class="icon-btn" type="button" data-action="close-panel">✕</button>
      </div>
      ${contentMap[active] || ''}
      <div class="drawer-section">
        <h3>Oxirgi klublar</h3>
        <div class="drawer-list">${fallbackClubs || '<div class="drawer-item">Ma\'lumot yo\'q</div>'}</div>
      </div>
    </aside>
  `;
}

function render() {
  app.innerHTML = state.isAuthed ? renderDashboard() : renderLogin();
  bindEvents();
}

function bindEvents() {
  const loginUsername = document.querySelector('#login-username');
  if (loginUsername) {
    loginUsername.addEventListener('input', (event) => {
      state.loginUsername = event.target.value;
    });
  }

  const loginPassword = document.querySelector('#login-password');
  if (loginPassword) {
    loginPassword.addEventListener('input', (event) => {
      state.loginPassword = event.target.value;
    });
  }

  document.querySelector('#login-btn')?.addEventListener('click', login);
  document.querySelector('#login-username')?.addEventListener('keydown', (event) => {
    if (event.key === 'Enter') {
      login();
    }
  });
  document.querySelector('#login-password')?.addEventListener('keydown', (event) => {
    if (event.key === 'Enter') {
      login();
    }
  });

  document.querySelectorAll('[data-tab]').forEach((button) => {
    button.addEventListener('click', () => {
      state.activeTab = button.dataset.tab;
      render();
    });
  });

  document.querySelectorAll('[data-action="refresh"]').forEach((button) => {
    button.addEventListener('click', refreshData);
  });

  document.querySelectorAll('[data-action="open-notifications"]').forEach((button) => {
    button.addEventListener('click', () => openPanel('notifications'));
  });

  document.querySelectorAll('[data-action="open-messages"]').forEach((button) => {
    button.addEventListener('click', () => openPanel('messages'));
  });

  document.querySelectorAll('[data-action="open-settings"]').forEach((button) => {
    button.addEventListener('click', () => openPanel('settings'));
  });

  document.querySelectorAll('[data-action="open-account"]').forEach((button) => {
    button.addEventListener('click', () => openPanel('account'));
  });

  document.querySelectorAll('[data-action="close-panel"]').forEach((button) => {
    button.addEventListener('click', closePanel);
  });

  document.querySelectorAll('[data-action="logout"]').forEach((button) => {
    button.addEventListener('click', logout);
  });

  document.querySelectorAll('[data-action="new-club"]').forEach((button) => {
    button.addEventListener('click', beginClubCreate);
  });

  document.querySelectorAll('[data-action="new-lesson"]').forEach((button) => {
    button.addEventListener('click', beginLessonCreate);
  });

  document.querySelectorAll('[data-action="reset-club"]').forEach((button) => {
    button.addEventListener('click', resetClubForm);
  });

  document.querySelectorAll('[data-action="reset-lesson"]').forEach((button) => {
    button.addEventListener('click', resetLessonForm);
  });

  document.querySelectorAll('[data-action="save-settings"]').forEach((button) => {
    button.addEventListener('click', () => {
      const input = document.querySelector('#settings-api-base-url');
      if (input) {
        setBaseUrl(input.value);
        setNotice('Sozlamalar saqlandi.');
        clearNoticeLater();
      }
      closePanel();
    });
  });

  document.querySelectorAll('[data-action="select-club"]').forEach((button) => {
    button.addEventListener('click', () => {
      state.selectedClubId = button.dataset.id;
      state.clubCreating = false;
      render();
    });
  });

  document.querySelectorAll('[data-action="select-lesson"]').forEach((button) => {
    button.addEventListener('click', () => {
      state.selectedLessonId = button.dataset.id;
      state.lessonCreating = false;
      render();
    });
  });

  document.querySelectorAll('[data-action="delete-club"]').forEach((button) => {
    button.addEventListener('click', async () => {
      if (!confirm('Bu klubni o\'chiramizmi?')) return;
      try {
        await api(`/clubs/${button.dataset.id}`, { method: 'DELETE' });
        state.selectedClubId = null;
        state.clubCreating = true;
        await loadDashboard();
        setNotice('Klub o\'chirildi.');
        clearNoticeLater();
      } catch (error) {
        setError(error.message);
      }
    });
  });

  document.querySelectorAll('[data-action="delete-lesson"]').forEach((button) => {
    button.addEventListener('click', async () => {
      if (!confirm('Bu darsni o\'chiramizmi?')) return;
      try {
        await api(`/lessons/${button.dataset.id}`, { method: 'DELETE' });
        state.selectedLessonId = null;
        state.lessonCreating = true;
        await loadDashboard();
        setNotice('Dars o\'chirildi.');
        clearNoticeLater();
      } catch (error) {
        setError(error.message);
      }
    });
  });

  document.querySelectorAll('[data-action="grant-xp"]').forEach((button) => {
    button.addEventListener('click', async () => {
      try {
        await api(`/users/${button.dataset.user}/xp`, {
          method: 'POST',
          body: JSON.stringify({ xp: Number(button.dataset.amount || 0) }),
        });
        await loadDashboard();
        setNotice(`${button.dataset.amount} XP qo'shildi.`);
        clearNoticeLater();
      } catch (error) {
        setError(error.message);
      }
    });
  });

  document.querySelector('#club-form')?.addEventListener('submit', async (event) => {
    event.preventDefault();
    event.stopPropagation();
    const form = new FormData(event.target);
    const id = String(form.get('id') || '').trim();
    const selected = state.formMode === 'club-create' ? null : selectedClub();
    const payload = {
      id: selected?.id || id,
      name: String(form.get('name') || '').trim(),
      language: String(form.get('language') || '').trim(),
      languageFlag: String(form.get('languageFlag') || '').trim(),
      level: String(form.get('level') || '').trim(),
      description: String(form.get('description') || '').trim(),
      schedule: String(form.get('schedule') || '').trim(),
      memberCount: Number(form.get('memberCount') || 0),
      maxMembers: Number(form.get('maxMembers') || 0),
      hostName: String(form.get('hostName') || '').trim(),
      hostAvatar: String(form.get('hostAvatar') || '').trim(),
      isOnline: Boolean(form.get('isOnline')),
      nextSession: String(form.get('nextSession') || '').trim(),
      tags: splitList(form.get('tags')),
      memberIds: splitList(form.get('memberIds')),
    };

    if (!payload.name) {
      setError('Klub nomi majburiy.');
      return;
    }

    try {
      const method = selected ? 'PUT' : 'POST';
      const endpoint = selected ? `/clubs/${selected.id}` : '/clubs';
      const saved = await api(endpoint, {
        method,
        body: JSON.stringify(payload),
      });
      state.selectedClubId = saved?.id || payload.id || state.selectedClubId;
      state.clubCreating = false;
      state.formMode = null;
      state.error = '';
      await loadDashboard();
      setNotice(selected ? 'Klub yangilandi.' : 'Klub yaratildi.');
      clearNoticeLater();
    } catch (error) {
      setError(error.message);
    }
  });

  document.querySelector('#lesson-form')?.addEventListener('submit', async (event) => {
    event.preventDefault();
    event.stopPropagation();
    const form = new FormData(event.target);
    const selected = state.formMode === 'lesson-create' ? null : selectedLesson();
    const id = String(form.get('id') || '').trim();
    const payload = {
      id: selected?.id || id,
      title: String(form.get('title') || '').trim(),
      language: String(form.get('language') || '').trim(),
      languageFlag: String(form.get('languageFlag') || '').trim(),
      level: String(form.get('level') || '').trim(),
      description: String(form.get('description') || '').trim(),
      youtubeId: String(form.get('youtubeId') || '').trim(),
      thumbnailUrl: String(form.get('thumbnailUrl') || '').trim(),
      durationMin: Number(form.get('durationMin') || 0),
      teacherName: String(form.get('teacherName') || '').trim(),
      teacherAvatar: String(form.get('teacherAvatar') || '').trim(),
      viewCount: Number(form.get('viewCount') || 0),
      rating: Number(form.get('rating') || 0),
      topics: splitList(form.get('topics')),
      isFree: Boolean(form.get('isFree')),
      category: String(form.get('category') || '').trim(),
    };

    if (!payload.title) {
      setError('Dars sarlavhasi majburiy.');
      return;
    }

    try {
      const method = selected ? 'PUT' : 'POST';
      const endpoint = selected ? `/lessons/${selected.id}` : '/lessons';
      const saved = await api(endpoint, {
        method,
        body: JSON.stringify(payload),
      });
      state.selectedLessonId = saved?.id || payload.id || state.selectedLessonId;
      state.lessonCreating = false;
      state.formMode = null;
      state.error = '';
      await loadDashboard();
      setNotice(selected ? 'Dars yangilandi.' : 'Dars yaratildi.');
      clearNoticeLater();
    } catch (error) {
      setError(error.message);
    }
  });
}

render();
if (state.isAuthed) {
  loadDashboard();
}
