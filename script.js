// The film follows your scroll. With reduced motion, or without scripts that can seek, it is an ordinary video with controls.
const still = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
const run = document.querySelector('.run');
if (run) {
  const film = run.querySelector('video');
  const lines = [...run.querySelectorAll('.run-lines p')];
  if (still) { film.controls = true; run.classList.add('plain'); }
  else {
    run.classList.add('scrub');
    let queued = false;
    const sync = () => {
      queued = false;
      const distance = Math.max(1, run.offsetHeight - innerHeight);
      const p = Math.min(1, Math.max(0, -run.getBoundingClientRect().top / distance));
      run.style.setProperty('--p', p.toFixed(4));
      lines.forEach((el, i) => el.classList.toggle('on', i === Math.min(lines.length - 1, Math.floor(p * lines.length))));
      if (film.duration) { const t = p * (film.duration - 0.05); if (Math.abs(film.currentTime - t) > 0.04) film.currentTime = t; }
    };
    const ask = () => { if (!queued) { queued = true; requestAnimationFrame(sync); } };
    // fetch the whole file only when the film is near
    new IntersectionObserver((es, io) => { if (es[0].isIntersecting) { film.preload = 'auto'; film.load(); io.disconnect(); } }, { rootMargin: '600px' }).observe(run);
    film.addEventListener('loadeddata', ask);
    addEventListener('scroll', ask, { passive: true });
    addEventListener('resize', ask, { passive: true });
    sync();
  }
}

const dialog = document.querySelector('dialog.note');
if (dialog) {
  document.querySelectorAll('[data-note]').forEach((b) => b.addEventListener('click', () => {
    const from = b.querySelector('img'); const img = dialog.querySelector('img');
    img.src = from.src; img.alt = from.alt;
    dialog.querySelector('#note-text').textContent = b.dataset.note;
    dialog.showModal();
  }));
  dialog.addEventListener('click', (e) => { if (e.target === dialog) dialog.close(); });
}

const answer = document.querySelector('.answer');
document.querySelectorAll('[data-a]').forEach((b) => b.addEventListener('click', () => {
  document.querySelectorAll('[data-a]').forEach((x) => x.setAttribute('aria-pressed', String(x === b)));
  answer.textContent = b.dataset.a;
}));
// one reel at a time
document.querySelectorAll('.reels video').forEach((v) => v.addEventListener('play', () => document.querySelectorAll('.reels video').forEach((o) => { if (o !== v) o.pause(); })));
