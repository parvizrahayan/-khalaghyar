const TECHNIQUES = [
  { id: 'brainstorm', title: 'طوفان فکری', desc: 'تولید حداکثر ایده بدون قضاوت. کمیت مهم‌تر از کیفیت است. ارزیابی را به بعد موکول کنید.' },
  { id: 'mindmap', title: 'نقشه ذهنی', desc: 'ایده مرکزی را وسط بگذارید و شاخه‌های مرتبط، رنگ و تصویر اضافه کنید تا ارتباطات پنهان دیده شود.' },
  { id: 'scamper', title: 'SCAMPER', desc: 'هفت سوال برای بهبود هر چیز: جایگزین، ترکیب، تطبیق، تغییر، کاربرد دیگر، حذف، معکوس.' },
  { id: 'sixhats', title: 'شش کلاه تفکر', desc: 'مسئله را از شش زاویه جداگانه بررسی کنید تا تفکر منظم و همه‌جانبه شود.' },
  { id: 'lateral', title: 'تفکر جانبی', desc: 'از مسیرهای غیرمنتظره و تداعی تصادفی استفاده کنید. الگوهای معمول را بشکنید.' },
  { id: 'question', title: 'پرسشگری ساختاریافته', desc: '۵ چرا، «چه می‌شود اگر»، وارونه‌سازی مسئله. سوال خوب نیمی از راه‌حل است.' }
];

const TIPS = [
  'هر روز ۱۰ ایده بنویسید — حتی احمقانه.',
  'محدودیت اغلب خلاقیت را تحریک می‌کند.',
  'ایده‌های نامرتبط را به هم وصل کنید.',
  'پیاده‌روی بدون هدف برای ذهن سرگردان عالی است.',
  'از حوزه کاملاً متفاوت الهام بگیرید.',
  'اشتباه را بخشی از فرآیند بدانید.'
];

const QUOTES = [
  'خلاقیت یعنی دیدن آنچه همه می‌بینند و فکر کردن به آنچه هیچ‌کس فکر نکرده.',
  'بهترین راه داشتن ایده خوب، داشتن ایده‌های زیاد است.',
  'تفکر جانبی مکمل تفکر منطقی است، نه جایگزین آن.'
];

const RANDOM_WORDS = ['درخت','اقیانوس','ساعت شنی','ربات','کتاب کهنه','آتش‌بازی','پل','آینه','بادبادک','قطره باران','قطب‌نما','لانه پرنده','شطرنج','رنگین‌کمان','چرخ‌دنده','ستاره دریایی','فانوس','پازل','رعد','کوه یخ'];

const SCAMPER_Q = [
  'چه چیزی را می‌توان جایگزین کرد؟ (Substitute)',
  'چگونه می‌توان با چیز دیگری ترکیب کرد؟ (Combine)',
  'از چه چیز دیگری می‌توان تطبیق داد؟ (Adapt)',
  'چگونه می‌توان آن را تغییر داد، بزرگ یا کوچک کرد؟ (Modify)',
  'کاربردهای کاملاً جدید چیست؟ (Put to other uses)',
  'چه چیزی را می‌توان حذف کرد؟ (Eliminate)',
  'چگونه می‌توان معکوس یا بازآرایی کرد؟ (Reverse)'
];

const HATS = {
  white: 'کلاه سفید — فقط حقایق و داده‌ها. چه اطلاعاتی داریم؟ چه چیزی کم است؟',
  red: 'کلاه قرمز — احساسات و شهود. الآن چه حسی دارید؟ بدون توجیه.',
  black: 'کلاه سیاه — احتیاط و نقد. ریسک‌ها، مشکلات و نقاط ضعف چیست؟',
  yellow: 'کلاه زرد — خوش‌بینی. مزایا، ارزش‌ها و جنبه‌های مثبت کدام‌اند؟',
  green: 'کلاه سبز — خلاقیت. ایده‌های جایگزین، امکانات جدید و راه‌های غیرمعمول؟',
  blue: 'کلاه آبی — مدیریت فرآیند. الان کجاییم؟ قدم بعدی چیست؟ جمع‌بندی.'
};

let timerInterval = null;

function loadData() {
  const ideas = JSON.parse(localStorage.getItem('ct_ideas') || '[]');
  const completed = JSON.parse(localStorage.getItem('ct_completed') || '[]');
  document.getElementById('ideaCount').textContent = ideas.length;
  document.getElementById('techCount').textContent = completed.length;
  const pct = (completed.length / 6) * 100;
  document.getElementById('progressFill').style.width = pct + '%';
  return { ideas, completed };
}

function saveData(ideas, completed) {
  localStorage.setItem('ct_ideas', JSON.stringify(ideas));
  localStorage.setItem('ct_completed', JSON.stringify(completed));
  loadData();
}

function switchSection(id) {
  document.querySelectorAll('.section').forEach(s => s.classList.remove('active'));
  document.querySelectorAll('.nav-link').forEach(l => l.classList.remove('active'));
  document.getElementById(id).classList.add('active');
  document.querySelector(`[data-section="${id}"]`).classList.add('active');
  const titles = { home: 'داشبورد شما', learn: 'یادگیری تکنیک‌ها', practice: 'تمرین و ابزار', progress: 'پیشرفت من', resources: 'منابع' };
  document.getElementById('pageTitle').textContent = titles[id];
  if (id === 'progress') renderProgress();
  if (id === 'learn') renderTechniques();
}

function renderTechniques() {
  const { completed } = loadData();
  const container = document.getElementById('techList');
  container.innerHTML = TECHNIQUES.map(t => `
    <div class="card tech-card ${completed.includes(t.id) ? 'completed' : ''}">
      <h3>${t.title}</h3>
      <p>${t.desc}</p>
      <button class="btn mark-btn" onclick="toggleComplete('${t.id}')">${completed.includes(t.id) ? '✓ یادگرفته شد' : 'علامت به عنوان یادگرفته'}</button>
    </div>
  `).join('');
}

function toggleComplete(id) {
  let { ideas, completed } = loadData();
  if (completed.includes(id)) completed = completed.filter(c => c !== id);
  else completed.push(id);
  saveData(ideas, completed);
  renderTechniques();
}

function startBrainstorm(minutes) {
  clearInterval(timerInterval);
  let seconds = minutes * 60;
  const display = document.getElementById('timerDisplay');
  timerInterval = setInterval(() => {
    const m = String(Math.floor(seconds / 60)).padStart(2, '0');
    const s = String(seconds % 60).padStart(2, '0');
    display.textContent = `${m}:${s}`;
    if (seconds <= 0) {
      clearInterval(timerInterval);
      alert('وقت تمام شد! ایده‌ها را مرور و ذخیره کنید.');
    }
    seconds--;
  }, 1000);
}

function saveBrainstorm() {
  const problem = document.getElementById('brainstormProblem').value.trim();
  const text = document.getElementById('brainstormIdeas').value.trim();
  if (!text) return alert('چیزی برای ذخیره نیست.');
  let { ideas, completed } = loadData();
  ideas.unshift({ date: new Date().toLocaleString('fa-IR'), problem, text, type: 'طوفان فکری' });
  saveData(ideas, completed);
  document.getElementById('brainstormIdeas').value = '';
  alert('ایده‌ها ذخیره شد!');
}

function generateSCAMPER() {
  const item = document.getElementById('scamperItem').value.trim() || 'این مورد';
  document.getElementById('scamperList').innerHTML = SCAMPER_Q.map(q => `<li>برای <strong>${item}</strong>: ${q}</li>`).join('');
}

document.querySelectorAll('.hat').forEach(btn => {
  btn.addEventListener('click', () => {
    const hat = btn.dataset.hat;
    const problem = document.getElementById('hatsProblem').value.trim();
    document.getElementById('hatOutput').innerHTML = `<strong>${HATS[hat]}</strong><br>${problem ? 'در مورد: ' + problem : ''}`;
  });
});

function randomWord() {
  const word = RANDOM_WORDS[Math.floor(Math.random() * RANDOM_WORDS.length)];
  document.getElementById('randomWordDisplay').textContent = word;
}

function generateMindmap() {
  const center = document.getElementById('mindCenter').value.trim() || 'ایده مرکزی';
  const branches = document.getElementById('mindBranches').value.split(/[,،]/).map(s => s.trim()).filter(Boolean);
  let code = `mindmap\n  root((${center}))\n`;
  branches.forEach(b => { code += `    ${b}\n`; });
  document.getElementById('mindmapCode').textContent = code;
}

function renderProgress() {
  const { ideas, completed } = loadData();
  const list = document.getElementById('savedIdeasList');
  list.innerHTML = ideas.length ? ideas.map(i => `
    <li><strong>${i.date}</strong> — ${i.problem || 'بدون عنوان'}<br><small>${i.text.substring(0, 120)}${i.text.length > 120 ? '...' : ''}</small></li>
  `).join('') : '<p>هنوز ایده‌ای ذخیره نشده.</p>';
  document.getElementById('completedList').innerHTML = TECHNIQUES
    .filter(t => completed.includes(t.id))
    .map(t => `<li>✓ ${t.title}</li>`).join('') || '<li>هنوز تکنیکی علامت نزده‌اید.</li>';
}

function exportIdeas() {
  const { ideas } = loadData();
  const text = ideas.map(i => `[${i.date}] ${i.problem}\n${i.text}\n`).join('\n---\n');
  navigator.clipboard.writeText(text || 'ایده‌ای وجود ندارد').then(() => alert('کپی شد!'));
}

document.querySelectorAll('.nav-link').forEach(link => {
  link.addEventListener('click', e => {
    e.preventDefault();
    switchSection(link.dataset.section);
  });
});

const day = new Date().getDate();
document.getElementById('dailyTip').textContent = 'نکته روز: ' + TIPS[day % TIPS.length];
document.getElementById('dailyChallenge').textContent = 'امروز یک وسیله روزمره را با SCAMPER یا شش کلاه بررسی کنید و حداقل ۷ ایده بنویسید.';
document.getElementById('creativityQuote').textContent = QUOTES[day % QUOTES.length];

loadData();
renderTechniques();