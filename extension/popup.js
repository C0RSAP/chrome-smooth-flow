const DEFAULT_SETTINGS = {
  smoothScroll: true,
  keyboardScroll: true,
  backToTop: true,
  cleanScrollbar: true,
  softSelection: true,
  preset: "mac"
};

const toggles = [
  { id: "smoothScroll", on: "Плавный скролл включён", off: "Плавный скролл выключен" },
  { id: "keyboardScroll", on: "Скролл с клавиатуры включён", off: "Скролл с клавиатуры выключен" },
  { id: "backToTop", on: "Кнопка «Наверх» включена", off: "Кнопка «Наверх» выключена" },
  { id: "cleanScrollbar", on: "Тонкий скроллбар включён", off: "Стандартный скроллбар" },
  { id: "softSelection", on: "Мягкое выделение включено", off: "Стандартное выделение текста" }
];

const presetBlockEl = document.getElementById("presetBlock");
const segBtns = Array.from(document.querySelectorAll(".seg-btn"));
const statusTextEl = document.getElementById("statusText");

let currentState = { ...DEFAULT_SETTINGS };

function flashStatus(text) {
  statusTextEl.textContent = text;
  clearTimeout(flashStatus._t);
  flashStatus._t = setTimeout(() => {
    statusTextEl.textContent = "Изменения применяются сразу";
  }, 1600);
}

function render() {
  for (const t of toggles) {
    const el = document.getElementById(t.id);
    if (el) el.checked = Boolean(currentState[t.id]);
  }

  presetBlockEl.classList.toggle("disabled", !currentState.smoothScroll);

  for (const btn of segBtns) {
    btn.classList.toggle("active", btn.dataset.preset === currentState.preset);
  }
}

function save(partial, message) {
  currentState = { ...currentState, ...partial };
  chrome.storage.sync.set(partial, () => {
    render();
    if (message) flashStatus(message);
  });
}

chrome.storage.sync.get(DEFAULT_SETTINGS, (stored) => {
  currentState = { ...DEFAULT_SETTINGS, ...stored };
  render();
});

for (const t of toggles) {
  const el = document.getElementById(t.id);
  if (!el) continue;
  el.addEventListener("change", () => {
    save({ [t.id]: el.checked }, el.checked ? t.on : t.off);
  });
}

for (const btn of segBtns) {
  btn.addEventListener("click", () => {
    save({ preset: btn.dataset.preset }, `Пресет: ${btn.textContent}`);
  });
}
