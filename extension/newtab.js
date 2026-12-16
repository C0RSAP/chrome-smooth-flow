const ENGINES = [
  {
    id: "google",
    name: "Google",
    url: "https://www.google.com/search?q=",
    svg: `<svg viewBox="0 0 24 24" aria-hidden="true">
      <path fill="#4285F4" d="M23.5 12.3c0-.8-.1-1.6-.2-2.3H12v4.5h6.5c-.3 1.5-1.1 2.7-2.4 3.6v3h3.8c2.3-2.1 3.6-5.2 3.6-8.8z"/>
      <path fill="#34A853" d="M12 24c3.2 0 6-1.1 8-3l-3.8-3c-1.1.7-2.5 1.2-4.2 1.2-3.2 0-6-2.2-7-5.1H1.1v3.1C3.1 21.2 7.2 24 12 24z"/>
      <path fill="#FBBC05" d="M5 14.1c-.2-.7-.4-1.4-.4-2.1s.1-1.4.4-2.1V6.8H1.1C.4 8.3 0 10.1 0 12s.4 3.7 1.1 5.2l3.9-3.1z"/>
      <path fill="#EA4335" d="M12 4.8c1.8 0 3.3.6 4.6 1.8l3.4-3.4C17.9 1.2 15.2 0 12 0 7.2 0 3.1 2.8 1.1 6.8L5 9.9c1-2.9 3.8-5.1 7-5.1z"/>
    </svg>`
  },
  {
    id: "yandex",
    name: "Яндекс",
    url: "https://yandex.ru/search/?text=",
    svg: `<svg viewBox="0 0 24 24" aria-hidden="true">
      <circle cx="12" cy="12" r="11" fill="#FC3F1D"/>
      <path fill="#FFFFFF" d="M13.4 18.2h2.2V5.8h-3.1c-3.1 0-4.9 1.6-4.9 4 0 1.8.8 2.9 2.4 3.8l-2.8 4.6h2.4l2.7-4.5-.9-.5c-1.1-.6-1.6-1.3-1.6-2.4 0-1.3.9-2.2 2.5-2.2h1.1v9.6z"/>
    </svg>`
  },
  {
    id: "ddg",
    name: "DuckDuckGo",
    url: "https://duckduckgo.com/?q=",
    svg: `<svg viewBox="0 0 24 24" aria-hidden="true">
      <circle cx="12" cy="12" r="11" fill="#DE5833"/>
      <path fill="#FFFFFF" d="M12.3 6.2c-2.6 0-4.4 1.6-4.4 4.1 0 1.8.9 3.1 2.2 3.8l-.6 3.7h5.8l-.5-3.4c1.3-.5 2.4-1.2 2.4-2.1 0-.7-.8-1-1.7-1-.6 0-1.2.1-1.6.3.5-.7.8-1.5.8-2.3 0-1.9-1-3.1-2.4-3.1z"/>
      <circle cx="11.1" cy="9.6" r="1.1" fill="#222"/>
      <path fill="#F5B82E" d="M13.5 11.4c1.5-.3 3.2-.2 3.7.5.4.6-.5 1.5-2 1.7-1.1.1-1.9-.2-2-.8-.1-.6.1-1.3.3-1.4z"/>
    </svg>`
  },
  {
    id: "youtube",
    name: "YouTube",
    url: "https://www.youtube.com/results?search_query=",
    svg: `<svg viewBox="0 0 24 24" aria-hidden="true">
      <rect x="1" y="4.5" width="22" height="15" rx="4.2" fill="#FF0033"/>
      <path fill="#FFFFFF" d="M10 9.1l5.6 2.9-5.6 2.9V9.1z"/>
    </svg>`
  }
];

const WEATHER_SVGS = {
  sun: `<svg viewBox="0 0 28 28" fill="none">
    <circle cx="14" cy="14" r="5.5" fill="#FBBF24"/>
    <path d="M14 3.5v2.3M14 22.2v2.3M3.5 14h2.3M22.2 14h2.3M6.6 6.6l1.6 1.6M19.8 19.8l1.6 1.6M21.4 6.6l-1.6 1.6M8.2 19.8l-1.6 1.6" stroke="#FBBF24" stroke-width="2" stroke-linecap="round"/>
  </svg>`,
  moon: `<svg viewBox="0 0 28 28" fill="none">
    <path d="M20.8 16.9A7.8 7.8 0 0 1 11.1 7.2a7.8 7.8 0 1 0 9.7 9.7z" fill="#CBD5E1"/>
  </svg>`,
  partlyDay: `<svg viewBox="0 0 28 28" fill="none">
    <circle cx="11" cy="11" r="4.2" fill="#FBBF24"/>
    <path d="M11 4.2v1.6M4.2 11h1.6M6.3 6.3l1.1 1.1M15.7 6.3l-1.1 1.1" stroke="#FBBF24" stroke-width="1.6" stroke-linecap="round"/>
    <path d="M10.5 21.5h9.2a4.1 4.1 0 0 0 .5-8.2A5.3 5.3 0 0 0 10 14.5a3.5 3.5 0 0 0 .5 7z" fill="#E2E8F0"/>
  </svg>`,
  partlyNight: `<svg viewBox="0 0 28 28" fill="none">
    <path d="M15.8 10.6a4.8 4.8 0 0 1-5.6-5.6 4.8 4.8 0 1 0 5.6 5.6z" fill="#CBD5E1"/>
    <path d="M10 21.5h9.5a4 4 0 0 0 .5-8A5.2 5.2 0 0 0 9.8 14.6a3.5 3.5 0 0 0 .2 6.9z" fill="#CBD5E1" fill-opacity="0.92"/>
  </svg>`,
  cloud: `<svg viewBox="0 0 28 28" fill="none">
    <path d="M8.5 20.5h11.3a4.6 4.6 0 0 0 .6-9.1A6.2 6.2 0 0 0 8.2 12.6a4 4 0 0 0 .3 7.9z" fill="#D5DCE6"/>
  </svg>`,
  rain: `<svg viewBox="0 0 28 28" fill="none">
    <path d="M8.2 17.5h11.6a4.3 4.3 0 0 0 .5-8.6A5.8 5.8 0 0 0 8.1 10.2a3.7 3.7 0 0 0 .1 7.3z" fill="#CBD5E1"/>
    <path d="M10.5 20.5l-1 3M14.5 20.5l-1 3M18.5 20.5l-1 3" stroke="#60A5FA" stroke-width="2" stroke-linecap="round"/>
  </svg>`,
  snow: `<svg viewBox="0 0 28 28" fill="none">
    <path d="M8.2 17.2h11.6a4.3 4.3 0 0 0 .5-8.6A5.8 5.8 0 0 0 8.1 9.9a3.7 3.7 0 0 0 .1 7.3z" fill="#E2E8F0"/>
    <circle cx="10" cy="21.5" r="1.4" fill="#93C5FD"/>
    <circle cx="14.5" cy="22.8" r="1.4" fill="#E0F2FE"/>
    <circle cx="18.8" cy="21.2" r="1.4" fill="#93C5FD"/>
  </svg>`,
  storm: `<svg viewBox="0 0 28 28" fill="none">
    <path d="M8.2 17h11.6a4.3 4.3 0 0 0 .5-8.6A5.8 5.8 0 0 0 8.1 9.7a3.7 3.7 0 0 0 .1 7.3z" fill="#94A3B8"/>
    <path d="M15 16.5l-2.6 4.2h2.4l-1.4 3.8 4.4-5.2h-2.5l1.5-2.8H15z" fill="#FBBF24"/>
  </svg>`,
  fog: `<svg viewBox="0 0 28 28" fill="none">
    <path d="M5 11.5h18M7 15.5h14M6 19.5h16" stroke="#CBD5E1" stroke-width="2.2" stroke-linecap="round"/>
  </svg>`
};

function describeYandexWeather(iconCode = "", isNight = false) {
  const code = String(iconCode).toLowerCase();
  if (code.includes("ts")) return { label: "Гроза", svg: WEATHER_SVGS.storm };
  if (code.includes("ra") && code.includes("sn")) return { label: "Дождь со снегом", svg: WEATHER_SVGS.rain };
  if (code.includes("rs") || code.includes("sleet")) return { label: "Мокрый снег", svg: WEATHER_SVGS.snow };
  if (code.includes("sn") || code.includes("bl")) return { label: "Снег", svg: WEATHER_SVGS.snow };
  if (code.includes("ra") || code.includes("dz")) {
    const label = code.includes("-ra") || code.includes("_m_") || code.includes("dz") ? "Небольшой дождь" : "Дождь";
    return { label, svg: WEATHER_SVGS.rain };
  }
  if (code.includes("fg") || code.includes("fog") || code.includes("mist")) {
    return { label: "Туман", svg: WEATHER_SVGS.fog };
  }
  if (code.startsWith("skc")) {
    return { label: "Ясно", svg: isNight || code.endsWith("_n") ? WEATHER_SVGS.moon : WEATHER_SVGS.sun };
  }
  if (code.startsWith("bkn")) {
    return { label: "Облачно", svg: isNight || code.endsWith("_n") ? WEATHER_SVGS.partlyNight : WEATHER_SVGS.partlyDay };
  }
  return { label: "Пасмурно", svg: WEATHER_SVGS.cloud };
}

const IS_YANDEX_BROWSER = /YaBrowser/i.test(navigator.userAgent || "");

const DEFAULT_NT = {
  ntMood: "graphite",
  ntEngine: IS_YANDEX_BROWSER ? "yandex" : "google",
  ntShowWeather: true,
  ntWeatherCity: "",
  ntAnimateBg: true,
  ntShowSeconds: false,
  ntShowGreeting: true,
  ntWallBlur: 6
};

let state = { ...DEFAULT_NT };

const weatherPill = document.getElementById("weatherPill");
const weatherIconEl = document.getElementById("weatherIcon");
const weatherTempEl = document.getElementById("weatherTemp");
const weatherCondEl = document.getElementById("weatherCond");
const weatherCityEl = document.getElementById("weatherCity");

const greetingEl = document.getElementById("greeting");
const clockEl = document.getElementById("clock");
const dateEl = document.getElementById("date");
const searchForm = document.getElementById("searchForm");
const searchInput = document.getElementById("searchInput");
const aiModeBtn = document.getElementById("aiModeBtn");

const enginePicker = document.getElementById("enginePicker");
const engineBtn = document.getElementById("engineBtn");
const engineIcon = document.getElementById("engineIcon");
const engineName = document.getElementById("engineName");
const engineMenu = document.getElementById("engineMenu");

const settingsBtn = document.getElementById("settingsBtn");
const settingsDrawer = document.getElementById("settingsDrawer");
const closeDrawerBtn = document.getElementById("closeDrawerBtn");
const moodCards = Array.from(document.querySelectorAll(".mood-card"));

const customWallEl = document.getElementById("customWall");
const wallDimEl = document.getElementById("wallDim");
const wallInput = document.getElementById("wallInput");
const clearWallBtn = document.getElementById("clearWallBtn");
const wallControls = document.getElementById("wallControls");
const wallBlurInput = document.getElementById("wallBlur");

const optWeather = document.getElementById("optWeather");
const weatherCityForm = document.getElementById("weatherCityForm");
const optWeatherCity = document.getElementById("optWeatherCity");
const weatherCityHint = document.getElementById("weatherCityHint");
const optAnimateBg = document.getElementById("optAnimateBg");
const optSeconds = document.getElementById("optSeconds");
const optGreeting = document.getElementById("optGreeting");

function saveSync(partial) {
  state = { ...state, ...partial };
  chrome.storage.sync.set(partial);
  render();
}

function updateClock() {
  const now = new Date();
  const h = String(now.getHours()).padStart(2, "0");
  const m = String(now.getMinutes()).padStart(2, "0");
  const s = String(now.getSeconds()).padStart(2, "0");
  clockEl.textContent = state.ntShowSeconds ? `${h}:${m}:${s}` : `${h}:${m}`;

  const hour = now.getHours();
  let greet = "Добрый вечер";
  if (hour >= 5 && hour < 12) greet = "Доброе утро";
  else if (hour >= 12 && hour < 18) greet = "Добрый день";
  else if (hour >= 0 && hour < 5) greet = "Доброй ночи";
  greetingEl.textContent = greet;

  dateEl.textContent = now.toLocaleDateString("ru-RU", {
    weekday: "long",
    day: "numeric",
    month: "long"
  });
}

// --- Yandex Weather Loader (Auto by IP or ANY custom city name) ---
const WEATHER_TTL_MS = 15 * 60 * 1000;

function formatTemp(t) {
  const clean = String(t)
    .replace(/[\u2212\u2013\u2014]/g, "-")
    .replace(/[^\d+\-]/g, "");
  const num = Number(clean);
  if (Number.isNaN(num)) return String(t || "—");
  return (num > 0 ? "+" : "") + num + "°";
}

function capitalizeCity(str) {
  const s = String(str || "").trim();
  if (!s) return "";
  return s.replace(/(^|[\s-])([a-zа-яё])/giu, (m, sep, ch) => {
    return sep + ch.toUpperCase();
  });
}

function renderWeather(data) {
  if (!state.ntShowWeather || !data) {
    weatherPill.classList.add("hidden");
    return;
  }
  const desc = describeYandexWeather(data.icon, data.isNight);
  weatherIconEl.innerHTML = desc.svg;
  weatherTempEl.textContent = formatTemp(data.temp);
  weatherCondEl.textContent = desc.label;
  weatherCityEl.textContent = data.city || "Яндекс Погода";
  weatherPill.href = data.link || "https://yandex.ru/pogoda";
  weatherPill.classList.remove("hidden");
}

async function fetchYandexWeatherByAutoIp() {
  const regRes = await fetch("https://export.yandex.ru/bar/reginfo.xml", { cache: "no-store" });
  if (!regRes.ok) throw new Error("reginfo " + regRes.status);
  const xml = await regRes.text();
  const match = xml.match(/<region[^>]*\bid="(\d+)"/i);
  const geoId = match ? match[1] : "213";

  const res = await fetch(`https://yandex.ru/time/sync.json?geo=${encodeURIComponent(geoId)}`, {
    cache: "no-store"
  });
  if (!res.ok) throw new Error("sync " + res.status);
  const json = await res.json();
  const clockObj = (json.clocks && (json.clocks[geoId] || Object.values(json.clocks)[0])) || null;
  if (!clockObj || !clockObj.weather) throw new Error("no weather payload");

  return {
    cityKey: "",
    city: clockObj.name || "",
    temp: clockObj.weather.temp,
    icon: clockObj.weather.icon || "ovc",
    isNight: Boolean(clockObj.isNight),
    link: clockObj.weather.link || `https://yandex.ru/pogoda/${geoId}`,
    fetchedAt: Date.now()
  };
}

async function fetchYandexWeatherByCityName(cityName) {
  const query = `погода ${cityName}`;
  const res = await fetch(
    `https://yandex.ru/suggest/suggest-ya.cgi?v=4&part=${encodeURIComponent(query)}`,
    { cache: "no-store" }
  );
  if (!res.ok) throw new Error("suggest " + res.status);
  const data = await res.json();
  const items = Array.isArray(data && data[1]) ? data[1] : [];
  const weatherItem = items.find((it) => Array.isArray(it) && it[0] === "weather");
  if (!weatherItem) throw new Error("NOT_FOUND");

  const tempStr = weatherItem[2] || "";
  const iconCode = weatherItem[3] || "ovc";
  const rawLink = weatherItem[4] || "yandex.ru/pogoda";
  const fullLink = rawLink.startsWith("http") ? rawLink : "https://" + rawLink;

  return {
    cityKey: cityName.toLowerCase(),
    city: capitalizeCity(cityName),
    temp: tempStr,
    icon: iconCode,
    isNight: String(iconCode).endsWith("_n"),
    link: fullLink,
    fetchedAt: Date.now()
  };
}

function loadWeather(force = false, onResult = null) {
  if (!state.ntShowWeather) {
    weatherPill.classList.add("hidden");
    return;
  }
  const cityInputVal = (state.ntWeatherCity || "").trim();
  const desiredKey = cityInputVal.toLowerCase();

  chrome.storage.local.get({ ntWeatherCache: null }, async (res) => {
    const cached = res.ntWeatherCache;
    const isFresh =
      cached &&
      (cached.cityKey || "") === desiredKey &&
      Date.now() - (cached.fetchedAt || 0) < WEATHER_TTL_MS;

    if (cached && (cached.cityKey || "") === desiredKey) {
      renderWeather(cached);
    }

    if (!force && isFresh) {
      if (onResult) onResult(true, cached.city);
      return;
    }

    try {
      const fresh = cityInputVal
        ? await fetchYandexWeatherByCityName(cityInputVal)
        : await fetchYandexWeatherByAutoIp();
      chrome.storage.local.set({ ntWeatherCache: fresh });
      renderWeather(fresh);
      if (onResult) onResult(true, fresh.city);
    } catch (err) {
      if (cached && !force) renderWeather(cached);
      if (onResult) onResult(false, err && err.message === "NOT_FOUND" ? "Город не найден в Яндексе" : "Ошибка загрузки");
    }
  });
}

function getEngine() {
  return ENGINES.find((e) => e.id === state.ntEngine) || ENGINES[0];
}

function renderEngineMenu() {
  engineMenu.innerHTML = "";
  for (const eng of ENGINES) {
    const btn = document.createElement("button");
    btn.type = "button";
    btn.className = "engine-option" + (eng.id === state.ntEngine ? " active" : "");
    btn.setAttribute("role", "option");
    btn.setAttribute("aria-selected", String(eng.id === state.ntEngine));
    btn.innerHTML = `
      <span class="engine-option-left">
        <span class="engine-svg">${eng.svg}</span>
        <span>${eng.name}</span>
      </span>
      <span class="engine-check">✓</span>
    `;
    btn.addEventListener("click", () => {
      enginePicker.classList.remove("open");
      engineBtn.setAttribute("aria-expanded", "false");
      saveSync({ ntEngine: eng.id });
      searchInput.focus();
    });
    engineMenu.appendChild(btn);
  }
}

function normalizeUrl(raw) {
  const trimmed = raw.trim();
  if (/^https?:\/\//i.test(trimmed)) return trimmed;
  return "https://" + trimmed;
}

function looksLikeUrl(text) {
  if (/\s/.test(text)) return false;
  if (/^https?:\/\//i.test(text)) return true;
  return /^([a-z0-9-]+\.)+[a-z]{2,}(:\d+)?(\/.*)?$/i.test(text);
}

function applyWallpaper(dataUrl) {
  if (dataUrl) {
    customWallEl.style.backgroundImage = `url("${dataUrl}")`;
    customWallEl.style.filter = `blur(${state.ntWallBlur}px) scale(1.04)`;
    customWallEl.classList.add("active");
    wallDimEl.classList.add("active");
    wallControls.classList.remove("hidden");
  } else {
    customWallEl.style.backgroundImage = "";
    customWallEl.classList.remove("active");
    wallDimEl.classList.remove("active");
    wallControls.classList.add("hidden");
  }
}

function render() {
  document.documentElement.dataset.mood = state.ntMood || "graphite";
  document.documentElement.classList.toggle("bg-paused", !state.ntAnimateBg);

  greetingEl.classList.toggle("hidden", !state.ntShowGreeting);
  weatherCityForm.classList.toggle("hidden", !state.ntShowWeather);
  weatherCityHint.classList.toggle("hidden", !state.ntShowWeather);

  const eng = getEngine();
  engineIcon.innerHTML = eng.svg;
  engineName.textContent = eng.name;
  searchInput.placeholder = `Поиск в ${eng.name} или адрес сайта…`;
  renderEngineMenu();

  moodCards.forEach((card) => {
    card.classList.toggle("active", card.dataset.mood === state.ntMood);
  });

  optWeather.checked = Boolean(state.ntShowWeather);
  if (document.activeElement !== optWeatherCity) {
    optWeatherCity.value = state.ntWeatherCity || "";
  }
  optAnimateBg.checked = Boolean(state.ntAnimateBg);
  optSeconds.checked = Boolean(state.ntShowSeconds);
  optGreeting.checked = Boolean(state.ntShowGreeting);
  wallBlurInput.value = String(state.ntWallBlur ?? 6);
  customWallEl.style.filter = `blur(${state.ntWallBlur ?? 6}px) scale(1.04)`;

  updateClock();
}

function openGoogleAiMode() {
  const q = searchInput.value.trim();
  if (q) {
    location.href = "https://www.google.com/search?udm=50&q=" + encodeURIComponent(q);
  } else {
    location.href = "https://www.google.com/search?udm=50";
  }
}

aiModeBtn.addEventListener("click", openGoogleAiMode);

searchInput.addEventListener("keydown", (e) => {
  if (e.key === "Enter" && e.shiftKey) {
    e.preventDefault();
    openGoogleAiMode();
  }
});

searchForm.addEventListener("submit", (e) => {
  e.preventDefault();
  const q = searchInput.value.trim();
  if (!q) return;
  if (looksLikeUrl(q)) {
    location.href = normalizeUrl(q);
  } else {
    location.href = getEngine().url + encodeURIComponent(q);
  }
});

engineBtn.addEventListener("click", (e) => {
  e.stopPropagation();
  settingsDrawer.classList.remove("open");
  const isOpen = enginePicker.classList.toggle("open");
  engineBtn.setAttribute("aria-expanded", String(isOpen));
});

settingsBtn.addEventListener("click", (e) => {
  e.stopPropagation();
  enginePicker.classList.remove("open");
  engineBtn.setAttribute("aria-expanded", "false");
  settingsDrawer.classList.toggle("open");
});

closeDrawerBtn.addEventListener("click", () => {
  settingsDrawer.classList.remove("open");
});

document.addEventListener("keydown", (e) => {
  if (e.key === "Escape") {
    enginePicker.classList.remove("open");
    engineBtn.setAttribute("aria-expanded", "false");
    settingsDrawer.classList.remove("open");
  }
});

document.addEventListener("click", (e) => {
  if (enginePicker.classList.contains("open") && !enginePicker.contains(e.target)) {
    enginePicker.classList.remove("open");
    engineBtn.setAttribute("aria-expanded", "false");
  }
  if (
    settingsDrawer.classList.contains("open") &&
    !settingsDrawer.contains(e.target) &&
    e.target !== settingsBtn
  ) {
    settingsDrawer.classList.remove("open");
  }
});

moodCards.forEach((card) => {
  card.addEventListener("click", () => {
    saveSync({ ntMood: card.dataset.mood });
  });
});

optWeather.addEventListener("change", () => {
  saveSync({ ntShowWeather: optWeather.checked });
  loadWeather(false);
});

weatherCityForm.addEventListener("submit", (e) => {
  e.preventDefault();
  const nextCity = optWeatherCity.value.trim();
  weatherCityHint.textContent = "Обновляю погоду…";
  saveSync({ ntWeatherCity: nextCity });
  loadWeather(true, (ok, info) => {
    if (ok) {
      weatherCityHint.textContent = nextCity ? `Выбран город: ${info}` : `Авто: ${info}`;
    } else {
      weatherCityHint.textContent = info;
    }
  });
});

optAnimateBg.addEventListener("change", () => saveSync({ ntAnimateBg: optAnimateBg.checked }));
optSeconds.addEventListener("change", () => saveSync({ ntShowSeconds: optSeconds.checked }));
optGreeting.addEventListener("change", () => saveSync({ ntShowGreeting: optGreeting.checked }));

wallBlurInput.addEventListener("input", () => {
  const val = Number(wallBlurInput.value);
  state.ntWallBlur = val;
  customWallEl.style.filter = `blur(${val}px) scale(1.04)`;
});
wallBlurInput.addEventListener("change", () => {
  saveSync({ ntWallBlur: Number(wallBlurInput.value) });
});

wallInput.addEventListener("change", () => {
  const file = wallInput.files && wallInput.files[0];
  if (!file) return;
  const reader = new FileReader();
  reader.onload = () => {
    const rawUrl = String(reader.result || "");
    const img = new Image();
    img.onload = () => {
      const maxDim = 1920;
      let w = img.naturalWidth || maxDim;
      let h = img.naturalHeight || maxDim;
      if (w > maxDim || h > maxDim) {
        const scale = maxDim / Math.max(w, h);
        w = Math.round(w * scale);
        h = Math.round(h * scale);
      }
      const canvas = document.createElement("canvas");
      canvas.width = w;
      canvas.height = h;
      const ctx = canvas.getContext("2d");
      ctx.drawImage(img, 0, 0, w, h);
      const compactUrl = canvas.toDataURL("image/jpeg", 0.88);
      chrome.storage.local.set({ ntCustomWall: compactUrl }, () => {
        applyWallpaper(compactUrl);
      });
    };
    img.onerror = () => {
      chrome.storage.local.set({ ntCustomWall: rawUrl }, () => {
        applyWallpaper(rawUrl);
      });
    };
    img.src = rawUrl;
  };
  reader.readAsDataURL(file);
  wallInput.value = "";
});

clearWallBtn.addEventListener("click", () => {
  chrome.storage.local.remove("ntCustomWall", () => {
    applyWallpaper("");
  });
});

chrome.storage.sync.get(DEFAULT_NT, (stored) => {
  state = { ...DEFAULT_NT, ...stored };
  render();
  loadWeather(false);
});

chrome.storage.local.get({ ntCustomWall: "" }, (res) => {
  applyWallpaper(res.ntCustomWall || "");
});

setInterval(updateClock, 1000);
