// Progressive enhancement only: every page works without this file.
const root = document.documentElement;
const themes = ['system', 'light', 'dark'];
const toggle = document.querySelector('[data-theme-toggle]');

function applyTheme(theme) {
  root.dataset.theme = theme;
  if (toggle) toggle.textContent = `Theme: ${theme}`;
}

if (toggle) {
  toggle.hidden = false;
  toggle.addEventListener('click', () => {
    const next = themes[(themes.indexOf(root.dataset.theme) + 1) % themes.length];
    localStorage.setItem('theme', next);
    applyTheme(next);
  });
}
applyTheme(localStorage.getItem('theme') || 'system');

document.addEventListener('submit', (event) => {
  const message = event.target.dataset.confirm;
  if (message && !window.confirm(message)) event.preventDefault();
});

const operation = document.querySelector('[data-operation]');
if (operation) {
  const field = document.querySelector('[data-argument-field]');
  const sync = () => {
    const kind = operation.selectedOptions[0].dataset.argument;
    field.hidden = kind === 'none';
    field.querySelector('input').type = kind === 'count' ? 'number' : 'text';
  };
  operation.addEventListener('change', sync);
  sync();
}
