// OneDrive Watchdog site: step-by-step wizard, progress bar, quote slider, copy buttons, fireworks.
// Plain JavaScript, no dependencies, no build step.
(() => {
  'use strict';

  const $ = (sel, root = document) => root.querySelector(sel);
  const $$ = (sel, root = document) => [...root.querySelectorAll(sel)];
  const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  /* ------------------------------------------------------------------ */
  /* Wizard                                                              */
  /* ------------------------------------------------------------------ */
  const steps = $$('.step');
  const total = steps.length;                 // 8
  const listItems = $$('#stepsList li');
  const nextBtn = $('#nextBtn');
  const backBtn = $('#backBtn');
  const skipBtn = $('#skipBtn');
  const bar = $('#progressBar');
  const label = $('#progressLabel');
  const state = { os: null, installed: null, sym: null };
  let current = 1;
  let started = false;

  // Which answer each question step needs before "Continue" is allowed.
  const required = { 1: 'os', 2: 'installed', 3: 'sym' };
  const nextLabels = { 5: 'Done, continue →', 6: "I've installed it →", 7: 'It worked! Finish →' };

  function setProgress() {
    const pct = started ? Math.round(((current - 1) / (total - 1)) * 100) : 0;
    bar.style.width = pct + '%';
    label.textContent = pct === 100 ? 'Your fix: 100% done 🎉' : `Your fix: ${pct}% done`;
  }

  function render() {
    steps.forEach(s => s.classList.toggle('active', Number(s.dataset.step) === current));
    listItems.forEach((li, i) => {
      const n = i + 1;
      li.classList.toggle('current', n === current);
      li.classList.toggle('done', n < current);
      li.setAttribute('aria-current', n === current ? 'step' : 'false');
    });
    backBtn.style.visibility = current > 1 ? 'visible' : 'hidden';
    skipBtn.hidden = current !== 5;
    nextBtn.hidden = current === total;
    nextBtn.textContent = nextLabels[current] || 'Continue →';
    const need = required[current];
    nextBtn.disabled = Boolean(need && !state[need]);
    nextBtn.style.opacity = nextBtn.disabled ? .45 : 1;
    setProgress();
  }

  function go(n) {
    current = Math.max(1, Math.min(total, n));
    started = true;
    render();
    const panel = $('.step-panel');
    const top = panel.getBoundingClientRect().top;
    if (top < 80 || top > window.innerHeight * .6) {
      window.scrollTo({ top: window.scrollY + top - 120, behavior: reduceMotion ? 'auto' : 'smooth' });
    }
    if (current === total) celebrate();
  }

  function applyBodyClasses() {
    document.body.classList.toggle('os-mac', state.os === 'mac');
    document.body.classList.toggle('os-win', state.os === 'win');
    ['quits', 'stuck', 'never'].forEach(s => document.body.classList.toggle('sym-' + s, state.sym === s));
  }

  $$('.choice').forEach(btn => btn.addEventListener('click', () => {
    const key = btn.dataset.set;
    const value = btn.dataset.value;
    state[key] = value;
    $$(`.choice[data-set="${key}"]`).forEach(b => b.setAttribute('aria-pressed', String(b === btn)));
    $$(`.reveal[data-when^="${key}="]`).forEach(r => r.classList.toggle('open', r.dataset.when === `${key}=${value}`));
    applyBodyClasses();
    started = true;
    render();
    // Clear answers move on by themselves; "no" / "not sure" show help first.
    if (key !== 'installed' || value === 'yes') setTimeout(() => go(current + 1), 280);
  }));

  nextBtn.addEventListener('click', () => go(current + 1));
  skipBtn.addEventListener('click', () => go(current + 1));
  backBtn.addEventListener('click', () => go(current - 1));
  listItems.forEach((li, i) => li.addEventListener('click', () => { if (i + 1 < current) go(i + 1); }));

  // Pre-select the visitor's OS as a hint (they still confirm it).
  const ua = navigator.userAgent;
  const guess = /Windows/i.test(ua) ? 'win' : /Macintosh|Mac OS X/i.test(ua) ? 'mac' : null;
  if (guess) {
    $('#osHint').textContent = `Looks like you are on ${guess === 'mac' ? 'a Mac' : 'Windows'}. Click it to continue.`;
    $(`.choice[data-set="os"][data-value="${guess}"]`).style.borderColor = '#9cc3f0';
  }

  $('#celebrateAgain')?.addEventListener('click', celebrate);
  $('#shareBtn')?.addEventListener('click', async () => {
    const data = { title: 'OneDrive keeps closing? Fix it in 2 minutes', url: location.href.split('#')[0] };
    try {
      if (navigator.share) await navigator.share(data);
      else { await navigator.clipboard.writeText(data.url); $('#shareBtn').textContent = 'Link copied!'; }
    } catch { /* user cancelled */ }
  });

  render();
  label.textContent = 'Your fix: 0% done';

  // Open the matching FAQ entry when linked directly (e.g. #uninstall).
  const openFromHash = () => {
    const el = location.hash && document.getElementById(location.hash.slice(1));
    if (el && el.tagName === 'DETAILS') { el.open = true; el.scrollIntoView({ block: 'start' }); }
  };
  addEventListener('hashchange', openFromHash);
  openFromHash();

  /* ------------------------------------------------------------------ */
  /* Copy buttons                                                        */
  /* ------------------------------------------------------------------ */
  $$('.cmd .copy').forEach(btn => btn.addEventListener('click', async () => {
    const text = btn.previousElementSibling.textContent;
    try {
      await navigator.clipboard.writeText(text);
      btn.textContent = 'Copied ✓';
      btn.classList.add('done');
    } catch {
      const range = document.createRange();
      range.selectNodeContents(btn.previousElementSibling);
      getSelection().removeAllRanges();
      getSelection().addRange(range);
      btn.textContent = 'Press Ctrl/⌘+C';
    }
    setTimeout(() => { btn.textContent = 'Copy'; btn.classList.remove('done'); }, 1800);
  }));

  /* ------------------------------------------------------------------ */
  /* Quote slider                                                        */
  /* ------------------------------------------------------------------ */
  const slides = $('#slides');
  if (slides) {
    const stepSize = () => (slides.querySelector('.quote')?.offsetWidth || 300) + 22;
    const atEnd = () => slides.scrollLeft + slides.clientWidth >= slides.scrollWidth - 8;
    const next = () => (atEnd() ? slides.scrollTo({ left: 0 }) : slides.scrollBy({ left: stepSize() }));
    const prev = () => slides.scrollBy({ left: -stepSize() });
    $('#nextQuote').addEventListener('click', next);
    $('#prevQuote').addEventListener('click', prev);
    slides.addEventListener('keydown', e => {
      if (e.key === 'ArrowRight') { e.preventDefault(); next(); }
      if (e.key === 'ArrowLeft') { e.preventDefault(); prev(); }
    });
    if (!reduceMotion) {
      let paused = false;
      ['mouseenter', 'focusin', 'touchstart'].forEach(ev => slides.addEventListener(ev, () => (paused = true), { passive: true }));
      ['mouseleave', 'focusout'].forEach(ev => slides.addEventListener(ev, () => (paused = false)));
      setInterval(() => { if (!paused && !document.hidden) next(); }, 6000);
    }
  }

  /* ------------------------------------------------------------------ */
  /* Fireworks                                                           */
  /* ------------------------------------------------------------------ */
  const canvas = $('#fireworks');
  const ctx = canvas.getContext('2d');
  const colors = ['#0a66d6', '#3aa0f5', '#30a46c', '#f5b301', '#e5484d', '#8e4ec6', '#ff7a1a'];
  let particles = [];
  let rockets = [];
  let running = false;

  function resize() {
    const dpr = window.devicePixelRatio || 1;
    canvas.width = innerWidth * dpr;
    canvas.height = innerHeight * dpr;
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  }

  function launch() {
    rockets.push({
      x: innerWidth * (0.15 + Math.random() * 0.7),
      y: innerHeight,
      vx: (Math.random() - 0.5) * 2,
      vy: -(innerHeight / 55 + Math.random() * 4),
      color: colors[(Math.random() * colors.length) | 0],
    });
    if (!running) { running = true; requestAnimationFrame(frame); }
  }

  function explode(x, y, color) {
    const count = 70 + ((Math.random() * 40) | 0);
    for (let i = 0; i < count; i++) {
      const angle = (Math.PI * 2 * i) / count;
      const speed = 2 + Math.random() * 5;
      particles.push({
        x, y,
        vx: Math.cos(angle) * speed,
        vy: Math.sin(angle) * speed,
        life: 60 + Math.random() * 40,
        age: 0,
        color: Math.random() < 0.25 ? '#ffffff' : color,
        size: 2 + Math.random() * 2,
      });
    }
  }

  function frame() {
    ctx.clearRect(0, 0, innerWidth, innerHeight);
    rockets = rockets.filter(r => {
      r.x += r.vx; r.y += r.vy; r.vy += 0.18;
      ctx.fillStyle = r.color;
      ctx.beginPath(); ctx.arc(r.x, r.y, 3, 0, Math.PI * 2); ctx.fill();
      if (r.vy >= -1) { explode(r.x, r.y, r.color); return false; }
      return true;
    });
    particles = particles.filter(p => {
      p.age++;
      p.x += p.vx; p.y += p.vy;
      p.vx *= 0.97; p.vy = p.vy * 0.97 + 0.07;
      const alpha = Math.max(0, 1 - p.age / p.life);
      ctx.globalAlpha = alpha;
      ctx.fillStyle = p.color;
      ctx.beginPath(); ctx.arc(p.x, p.y, p.size * alpha + 0.5, 0, Math.PI * 2); ctx.fill();
      ctx.globalAlpha = 1;
      return p.age < p.life;
    });
    if (rockets.length || particles.length) requestAnimationFrame(frame);
    else { running = false; ctx.clearRect(0, 0, innerWidth, innerHeight); }
  }

  function celebrate() {
    if (reduceMotion) return;
    resize();
    const shots = 9;
    for (let i = 0; i < shots; i++) setTimeout(launch, i * 260 + Math.random() * 120);
  }

  addEventListener('resize', () => { if (running) resize(); });
})();
