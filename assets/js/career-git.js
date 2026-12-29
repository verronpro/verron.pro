(() => {
  const section = document.querySelector('.career-git');
  if (!section) return;

  const rows = [...section.querySelectorAll('.career-git__row--start[data-tid], .career-git__row--milestone[data-tid]')];
  const parts = [...section.querySelectorAll('.career-git__graph [data-branch]')];

  const focusRow = (row) => {
    const lane = row.dataset.lane;
    const [a, b] = row.dataset.span.split(',').map(Number);
    const lo = Math.min(a, b);
    const hi = Math.max(a, b);
    const chain = new Set(row.dataset.chain.split(','));
    const lineage = new Set(row.dataset.branches.split(','));
    section.classList.add('career-git--focus');
    for (const part of parts) {
      const parentRow = Number(part.closest('.career-git__row').dataset.row);
      const inSpan = parentRow >= lo && parentRow <= hi;
      const branch = part.dataset.branch;
      let active = false;
      if (part.classList.contains('career-git__rail')) {
        active = inSpan && part.dataset.lane === lane && chain.has(branch)
          || row.contains(part) && lineage.has(branch);
      } else {
        active = inSpan && chain.has(part.dataset.commit || branch);
      }
      part.classList.toggle('is-active', active);
    }
  };

  const clear = () => {
    section.classList.remove('career-git--focus');
    for (const part of parts) part.classList.remove('is-active');
  };

  for (const row of rows) {
    row.addEventListener('mouseenter', () => focusRow(row));
    row.addEventListener('mouseleave', clear);
    row.addEventListener('focusin', () => focusRow(row));
    row.addEventListener('focusout', clear);
  }

  const toggles = [...section.querySelectorAll('.career-git__toggle')];
  for (const button of toggles) {
    const list = button.closest('.career-git__body').querySelector('.career-git__highlights');
    if (!list) continue;
    button.setAttribute('aria-expanded', 'false');
    list.hidden = true;
    button.addEventListener('click', () => {
      const open = button.getAttribute('aria-expanded') !== 'true';
      button.setAttribute('aria-expanded', String(open));
      list.hidden = !open;
    });
  }
})();
