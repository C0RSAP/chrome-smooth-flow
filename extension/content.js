(() => {
  if (window !== window.top) return;

  const DEFAULT_EXCLUDED = [
    "maps.google.com",
    "earth.google.com",
    "figma.com",
    "www.figma.com",
    "miro.com",
    "excalidraw.com",
    "docs.google.com",
    "sheets.google.com",
    "slides.google.com",
    "yandex.ru/maps",
    "2gis.ru"
  ];

  const PRESETS = {
    fast: {
      stepMultiplier: 1.15,
      damping: 9.5,
      accelBoost: 1.15,
      maxStep: 420
    },
    mac: {
      stepMultiplier: 1.35,
      damping: 5.8,
      accelBoost: 1.32,
      maxStep: 520
    },
    ultra: {
      stepMultiplier: 1.55,
      damping: 3.9,
      accelBoost: 1.45,
      maxStep: 620
    }
  };

  const DEFAULT_SETTINGS = {
    smoothScroll: true,
    keyboardScroll: true,
    backToTop: true,
    cleanScrollbar: true,
    softSelection: true,
    preset: "mac"
  };

  let settings = { ...DEFAULT_SETTINGS };
  const currentHost = location.hostname.toLowerCase();

  function isExcluded() {
    if (!currentHost) return true;
    return DEFAULT_EXCLUDED.some((entry) => {
      if (entry.includes("/")) {
        return (currentHost + location.pathname.toLowerCase()).startsWith(entry);
      }
      return currentHost === entry || currentHost.endsWith("." + entry);
    });
  }

  function applyStaticClasses() {
    const html = document.documentElement;
    if (!html) return;
    const excluded = isExcluded();
    html.classList.toggle("csf-clean-scrollbar", Boolean(settings.cleanScrollbar && !excluded));
    html.classList.toggle("csf-soft-selection", Boolean(settings.softSelection && !excluded));
    scheduleBackToTopCheck();
  }

  if (!isExcluded() && document.documentElement) {
    document.documentElement.classList.add("csf-clean-scrollbar", "csf-soft-selection");
  }

  // --- Isolated Shadow DOM Glass "Back to Top" Button ---
  let uiHost = null;
  let backToTopEl = null;
  let bttTimer = null;

  function ensureBackToTopUI() {
    if (uiHost || !document.documentElement || isExcluded()) return;

    uiHost = document.createElement("div");
    uiHost.id = "csf-ui-host";
    uiHost.style.cssText =
      "position:fixed;inset:0;pointer-events:none;z-index:2147483647;";
    const shadow = uiHost.attachShadow({ mode: "open" });

    shadow.innerHTML = `
      <style>
        :host { all: initial; }
        .top-btn {
          position: fixed;
          right: 22px;
          bottom: 22px;
          width: 40px;
          height: 40px;
          border-radius: 999px;
          border: 1px solid rgba(255, 255, 255, 0.16);
          background: rgba(28, 30, 36, 0.78);
          backdrop-filter: blur(16px);
          -webkit-backdrop-filter: blur(16px);
          color: #eef2ff;
          display: flex;
          align-items: center;
          justify-content: center;
          cursor: pointer;
          pointer-events: none;
          opacity: 0;
          transform: translateY(12px) scale(0.9);
          transition: opacity 0.24s ease, transform 0.26s cubic-bezier(0.22, 1, 0.36, 1), border-color 0.2s ease, box-shadow 0.2s ease, background 0.2s ease;
          box-shadow: 0 8px 24px rgba(0, 0, 0, 0.34);
        }
        .top-btn.show {
          opacity: 1;
          pointer-events: auto;
          transform: translateY(0) scale(1);
        }
        .top-btn:hover {
          background: rgba(28, 30, 36, 0.9);
          border-color: rgba(255, 255, 255, 0.34);
          transform: translateY(-2px) scale(1.06);
          box-shadow: 0 10px 28px rgba(0, 0, 0, 0.45);
        }
        .top-btn:active {
          transform: translateY(0) scale(0.95);
        }
        .top-btn svg {
          width: 18px;
          height: 18px;
          stroke: currentColor;
          stroke-width: 2.2;
          fill: none;
          stroke-linecap: round;
          stroke-linejoin: round;
        }
      </style>
      <button class="top-btn" id="topBtn" type="button" title="Плавно наверх" aria-label="Наверх">
        <svg viewBox="0 0 24 24"><path d="M12 19V5M5 12l7-7 7 7"/></svg>
      </button>
    `;

    backToTopEl = shadow.getElementById("topBtn");
    backToTopEl.addEventListener("click", (e) => {
      e.stopPropagation();
      smoothScrollRootTo(0);
    });

    document.documentElement.appendChild(uiHost);
  }

  function updateBackToTop() {
    bttTimer = null;
    if (!settings.backToTop || isExcluded()) {
      if (backToTopEl) backToTopEl.classList.remove("show");
      return;
    }
    const scrollY = window.scrollY || document.documentElement.scrollTop || 0;
    const threshold = window.innerHeight * 1.15;
    if (scrollY > threshold) {
      ensureBackToTopUI();
      if (backToTopEl) backToTopEl.classList.add("show");
    } else if (backToTopEl) {
      backToTopEl.classList.remove("show");
    }
  }

  function scheduleBackToTopCheck() {
    if (bttTimer) return;
    bttTimer = window.setTimeout(updateBackToTop, 120);
  }

  window.addEventListener("scroll", scheduleBackToTopCheck, { passive: true });
  window.addEventListener("resize", scheduleBackToTopCheck, { passive: true });

  if (typeof chrome !== "undefined" && chrome.storage && chrome.storage.sync) {
    chrome.storage.sync.get(DEFAULT_SETTINGS, (stored) => {
      settings = { ...DEFAULT_SETTINGS, ...stored };
      applyStaticClasses();
    });

    chrome.storage.onChanged.addListener((changes, area) => {
      if (area !== "sync") return;
      for (const [key, { newValue }] of Object.entries(changes)) {
        settings[key] = newValue;
      }
      applyStaticClasses();
    });
  }

  // --- Smooth Scroll Engine (Zero Edge Jitter / Zero Reflow In rAF) ---
  const activeAnimations = new Map();
  let lastWheelTime = 0;
  let wheelStreak = 0;

  function isRootScroller(el) {
    return (
      el === document.scrollingElement ||
      el === document.documentElement ||
      el === document.body
    );
  }

  function getScrollTop(el) {
    return isRootScroller(el)
      ? window.scrollY || document.documentElement.scrollTop || 0
      : el.scrollTop;
  }

  function setScrollTop(el, value) {
    if (isRootScroller(el)) {
      window.scrollTo({ top: value, behavior: "instant" });
    } else {
      if (el.style.scrollBehavior !== "auto") {
        el.dataset.csfPrevScrollBehavior = el.style.scrollBehavior || "";
        el.style.scrollBehavior = "auto";
      }
      el.scrollTop = value;
    }
  }

  function restoreScrollBehavior(el) {
    if (!isRootScroller(el) && el && el.dataset && "csfPrevScrollBehavior" in el.dataset) {
      el.style.scrollBehavior = el.dataset.csfPrevScrollBehavior;
      delete el.dataset.csfPrevScrollBehavior;
    }
  }

  function getMaxScroll(el) {
    if (isRootScroller(el)) {
      const root = document.scrollingElement || document.documentElement;
      return Math.max(0, root.scrollHeight - window.innerHeight);
    }
    return Math.max(0, el.scrollHeight - el.clientHeight);
  }

  function canScrollInDirection(el, deltaY) {
    if (!el || el.nodeType !== 1) return false;
    const maxScroll = getMaxScroll(el);
    if (maxScroll <= 2) return false;

    if (!isRootScroller(el)) {
      const style = window.getComputedStyle(el);
      const overflowY = style.overflowY;
      if (overflowY !== "auto" && overflowY !== "scroll" && overflowY !== "overlay") {
        return false;
      }
    }

    const current = getScrollTop(el);
    if (deltaY > 0 && current < maxScroll - 0.5) return true;
    if (deltaY < 0 && current > 0.5) return true;
    return false;
  }

  function findScrollTarget(startEl, deltaY) {
    let el = startEl;
    while (el && el !== document && el !== window) {
      if (el.nodeType === 1) {
        const tag = el.tagName;
        if (tag === "SELECT" || tag === "CANVAS") {
          return { target: null, blocked: true };
        }
        if (canScrollInDirection(el, deltaY)) {
          return { target: el, blocked: false };
        }
        if (!isRootScroller(el)) {
          const st = window.getComputedStyle(el);
          if (st.overscrollBehaviorY === "contain" || st.overscrollBehaviorY === "none") {
            return { target: null, blocked: true };
          }
        }
      }
      if (el.parentElement) {
        el = el.parentElement;
      } else if (el.getRootNode && el.getRootNode() instanceof ShadowRoot) {
        el = el.getRootNode().host;
      } else {
        break;
      }
    }

    const root = document.scrollingElement || document.documentElement;
    if (root && canScrollInDirection(root, deltaY)) {
      return { target: root, blocked: false };
    }
    return { target: null, blocked: false };
  }

  function normalizeDeltaY(e) {
    let delta = e.deltaY;
    if (e.deltaMode === 1) {
      delta *= 36;
    } else if (e.deltaMode === 2) {
      delta *= window.innerHeight * 0.85;
    }
    return delta;
  }

  function stopAnimation(el) {
    const state = activeAnimations.get(el);
    if (!state) return;
    if (state.rafId) cancelAnimationFrame(state.rafId);
    restoreScrollBehavior(el);
    activeAnimations.delete(el);
  }

  function cancelAll() {
    for (const [el, state] of activeAnimations.entries()) {
      if (state.rafId) cancelAnimationFrame(state.rafId);
      restoreScrollBehavior(el);
    }
    activeAnimations.clear();
  }

  function runGlide(target, targetPos, damping) {
    const maxScroll = getMaxScroll(target);
    const clampedTarget = Math.max(0, Math.min(maxScroll, targetPos));
    const currentPos = getScrollTop(target);

    let state = activeAnimations.get(target);
    if (!state) {
      state = {
        current: currentPos,
        target: clampedTarget,
        maxScroll,
        damping,
        stalledFrames: 0,
        lastTime: performance.now(),
        rafId: null
      };
      activeAnimations.set(target, state);
    } else {
      state.maxScroll = maxScroll;
      state.damping = damping;
      state.stalledFrames = 0;
      if (Math.abs(state.current - currentPos) > 80) {
        state.current = currentPos;
      }
      state.target = clampedTarget;
    }

    if (!state.rafId) {
      state.lastTime = performance.now();
      const step = (now) => {
        const dt = Math.min(0.05, Math.max(0.001, (now - state.lastTime) / 1000));
        state.lastTime = now;

        const diff = state.target - state.current;
        if (Math.abs(diff) < 0.75) {
          setScrollTop(target, Math.round(state.target));
          stopAnimation(target);
          return;
        }

        const prevActual = getScrollTop(target);
        const factor = 1 - Math.exp(-state.damping * dt);
        state.current += diff * factor;
        setScrollTop(target, state.current);

        const nextActual = getScrollTop(target);
        if (Math.abs(nextActual - prevActual) < 0.05 && Math.abs(diff) > 1) {
          state.stalledFrames += 1;
          if (state.stalledFrames >= 2) {
            stopAnimation(target);
            return;
          }
        } else {
          state.stalledFrames = 0;
        }

        state.rafId = requestAnimationFrame(step);
      };
      state.rafId = requestAnimationFrame(step);
    }
  }

  function smoothScrollRootTo(pos) {
    const root = document.scrollingElement || document.documentElement;
    if (!root) return;
    runGlide(root, pos, 7.5);
  }

  const IS_EDGE = /\bEdg\//i.test(navigator.userAgent || "");
  const BROWSER_STEP_SCALE = IS_EDGE ? 0.94 : 1;

  function startOrUpdateWheelAnimation(target, deltaPx) {
    const preset = PRESETS[settings.preset] || PRESETS.mac;
    const nowTs = performance.now();
    if (nowTs - lastWheelTime < 140) {
      wheelStreak = Math.min(5, wheelStreak + 1);
    } else {
      wheelStreak = 0;
    }
    lastWheelTime = nowTs;

    const streakBoost = 1 + (wheelStreak * (preset.accelBoost - 1)) / 4;
    const existing = activeAnimations.get(target);
    const basePos = existing ? existing.target : getScrollTop(target);

    const scaled = deltaPx * preset.stepMultiplier * BROWSER_STEP_SCALE * streakBoost;
    const clampedStep = Math.max(-preset.maxStep, Math.min(preset.maxStep, scaled));
    runGlide(target, basePos + clampedStep, preset.damping);
  }

  window.addEventListener(
    "wheel",
    (e) => {
      if (!settings.smoothScroll || isExcluded()) return;
      if (e.defaultPrevented) return;
      if (e.ctrlKey || e.metaKey || e.altKey || e.shiftKey) return;
      if (Math.abs(e.deltaX) > Math.abs(e.deltaY)) return;

      const deltaPx = normalizeDeltaY(e);
      if (Math.abs(deltaPx) < 0.5) return;

      const { target, blocked } = findScrollTarget(e.target, deltaPx);
      if (blocked) return;

      if (!target) {
        const root = document.scrollingElement || document.documentElement;
        if (root && activeAnimations.has(root)) {
          e.preventDefault();
        }
        return;
      }

      e.preventDefault();
      startOrUpdateWheelAnimation(target, deltaPx);
    },
    { passive: false }
  );

  // --- Smooth Keyboard Scroll (Space, PageUp/Down, Home/End) ---
  function isEditableOrInteractive(el) {
    if (!el || el.nodeType !== 1) return false;
    const tag = el.tagName;
    if (
      tag === "INPUT" ||
      tag === "TEXTAREA" ||
      tag === "SELECT" ||
      tag === "BUTTON" ||
      tag === "A" ||
      tag === "VIDEO" ||
      tag === "AUDIO"
    ) {
      return true;
    }
    if (el.isContentEditable) return true;
    const role = el.getAttribute && el.getAttribute("role");
    if (role && /^(textbox|combobox|searchbox|slider|button|menuitem|tab|checkbox|radio)$/i.test(role)) {
      return true;
    }
    return false;
  }

  function hasActiveVideoPlayer() {
    if (typeof document.querySelector !== "function") return false;
    const v = document.querySelector("video");
    return Boolean(v && !v.paused && !v.ended);
  }

  window.addEventListener("mousedown", cancelAll, { passive: true });
  window.addEventListener("touchstart", cancelAll, { passive: true });

  window.addEventListener("keydown", (e) => {
    if (e.defaultPrevented || e.ctrlKey || e.metaKey || e.altKey) return;

    const key = e.key;
    if (key === "ArrowUp" || key === "ArrowDown") {
      cancelAll();
      return;
    }

    if (!settings.keyboardScroll || isExcluded()) {
      if (key === "PageUp" || key === "PageDown" || key === "Home" || key === "End" || key === " ") {
        cancelAll();
      }
      return;
    }

    if (key !== "PageUp" && key !== "PageDown" && key !== "Home" && key !== "End" && key !== " ") {
      return;
    }

    const active = document.activeElement || e.target;
    if (isEditableOrInteractive(active)) return;
    if (key === " " && hasActiveVideoPlayer()) return;

    const root = document.scrollingElement || document.documentElement;
    if (!root) return;
    const maxScroll = getMaxScroll(root);
    if (maxScroll <= 2) return;

    const existing = activeAnimations.get(root);
    const base = existing ? existing.target : getScrollTop(root);
    const pageStep = Math.round(window.innerHeight * 0.84);

    let dest = null;
    if (key === "PageDown" || (key === " " && !e.shiftKey)) {
      dest = base + pageStep;
    } else if (key === "PageUp" || (key === " " && e.shiftKey)) {
      dest = base - pageStep;
    } else if (key === "Home") {
      dest = 0;
    } else if (key === "End") {
      dest = maxScroll;
    }

    if (dest === null) return;
    e.preventDefault();
    runGlide(root, dest, 7.2);
  });
})();
