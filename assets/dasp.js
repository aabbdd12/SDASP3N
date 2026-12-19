// The small things of the DASP site: the menu on a phone, the Copy buttons, the search of a module, the opening figure.
(() => {
  const $ = (s, e = document) => e.querySelector(s), all = (s, e = document) => [...e.querySelectorAll(s)];

  const burger = $('.burger'), menu = $('.menu');
  burger?.addEventListener('click', () => {
    const open = menu.classList.toggle('show');
    burger.setAttribute('aria-expanded', open);
  });

  all('.copy').forEach(box => {
    const b = document.createElement('button');
    b.type = 'button'; b.textContent = 'Copy';
    b.addEventListener('click', async () => {
      const text = $('pre, .cite', box).innerText;
      try { await navigator.clipboard.writeText(text); b.textContent = 'Copied'; }
      catch { getSelection().selectAllChildren($('pre, .cite', box)); b.textContent = 'Press Ctrl+C'; }
      setTimeout(() => b.textContent = 'Copy', 1800);
    });
    box.append(b);
  });

  // the list on the left follows the reading
  const links = all('.toc a[href^="#"]');
  if (links.length && 'IntersectionObserver' in window) {
    const parts = links.map(a => document.getElementById(a.hash.slice(1))).filter(Boolean);
    const mark = () => {
      let now = parts[0];
      for (const p of parts) if (!p.hidden && p.getBoundingClientRect().top < 200) now = p;
      if (innerHeight + scrollY >= document.body.scrollHeight - 4 && !$('#q')?.value) now = parts.filter(p => !p.hidden).pop() || now;
      links.forEach(a => a.classList.toggle('on', a.hash.slice(1) === now.id));
    };
    addEventListener('scroll', mark, { passive: true }); mark();
  }

  const q = $('#q');
  if (q) {
    const rows = all('.mods > div'), groups = all('.group'), out = $('.find output');
    const run = () => {
      const w = q.value.toLowerCase().trim().split(/\s+/).filter(Boolean); let n = 0;
      rows.forEach(r => {
        const t = (r.textContent + ' ' + r.closest('.group').dataset.name).toLowerCase();
        r.hidden = !w.every(x => t.includes(x)); n += !r.hidden;
      });
      groups.forEach(g => g.hidden = !$('.mods > div:not([hidden])', g));
      out.textContent = w.length ? (n ? `${n} ${n > 1 ? 'modules' : 'module'}` : 'No module has these words. Try "poverty" or "curve".') : `${rows.length} modules`;
    };
    q.addEventListener('input', run); run();
  }

  // the share of poor persons for each poverty line
  const fig = $('#fgt');
  if (fig) {
    const D = JSON.parse($('#fgt-data').textContent), svg = $('svg', fig), r = $('input', fig);
    const X = z => 44 + z / 200 * 440, at = (k, z) => {
      let i = D.z.findIndex(v => v >= z); if (i <= 0) return D[k][0];
      const t = (z - D.z[i - 1]) / (D.z[i] - D.z[i - 1]);
      return D[k][i - 1].map((v, j) => v + t * (D[k][i][j] - v));
    };
    const Y = p => 292 - p / 100 * 272, pc = v => Math.round(v) + '%';
    const draw = z => {
      $('.zline', svg).setAttribute('transform', `translate(${X(z)} 0)`);
      for (const k of ['rural', 'urban']) {
        const [e, a, b] = at(k, z);
        $('.dot-' + k, svg).setAttribute('cx', X(z)); $('.dot-' + k, svg).setAttribute('cy', Y(e));
        $('#' + k).innerHTML = `${pc(e)}<small>between ${pc(Math.max(a, 0))} and ${pc(b)}</small>`;
      }
      $('#line').innerHTML = `${Math.round(z * 1000).toLocaleString('en-US')} FCFA<small>${Math.abs(z - 41.099) < 1e-6 ? 'the official line of 1994' : 'per person and per year'}</small>`;
      r.setAttribute('aria-valuetext', `${Math.round(z * 1000)} FCFA: rural ${pc(at('rural', z)[0])}, urban ${pc(at('urban', z)[0])}`);
    };
    r.addEventListener('input', () => draw(+r.value));
    const point = e => {
      const p = new DOMPoint(e.clientX, e.clientY).matrixTransform(svg.getScreenCTM().inverse());
      const z = Math.max(0, Math.min(200, Math.round((p.x - 44) / 440 * 200))); r.value = z; draw(z);
    };
    let down = false;
    svg.addEventListener('pointerdown', e => { down = true; svg.setPointerCapture(e.pointerId); point(e); });
    svg.addEventListener('pointermove', e => { if (down || e.pointerType === 'mouse') point(e); });
    svg.addEventListener('pointerup', () => down = false);
    svg.addEventListener('pointerleave', e => { if (!down && e.pointerType === 'mouse') { r.value = 41; draw(41.099); } });
    draw(41.099);
  }
})();
