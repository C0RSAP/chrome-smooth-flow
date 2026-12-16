const IS_YANDEX = /YaBrowser/i.test(navigator.userAgent || "");
const NEWTAB_URL = chrome.runtime.getURL("newtab.html");

const YANDEX_NEWTAB_URLS = new Set([
  "chrome://newtab/",
  "chrome://newtab",
  "browser://newtab/",
  "browser://newtab",
  "yandex://newtab/",
  "yandex://newtab",
  "chrome://startpage/",
  "chrome://startpage",
  "browser://startpage/",
  "browser://startpage",
  "browser://tableau/",
  "browser://tableau"
]);

let yandexReplaceNewTab = true;
const recentlyRedirected = new Set();

function loadPrefs() {
  chrome.storage.sync.get({ yandexReplaceNewTab: true }, (stored) => {
    yandexReplaceNewTab = stored.yandexReplaceNewTab !== false;
  });
}

loadPrefs();

chrome.storage.onChanged.addListener((changes, area) => {
  if (area !== "sync") return;
  if ("yandexReplaceNewTab" in changes) {
    yandexReplaceNewTab = changes.yandexReplaceNewTab.newValue !== false;
  }
});

function isYandexSystemNewTab(url) {
  if (!url) return false;
  const clean = String(url).trim().toLowerCase();
  if (clean === NEWTAB_URL.toLowerCase()) return false;
  if (YANDEX_NEWTAB_URLS.has(clean)) return true;
  return /^(chrome|browser|yandex):\/\/(newtab|startpage|tableau)(\/|\?|#|$)/i.test(clean);
}

function redirectTabIfNeeded(tabId, candidateUrl) {
  if (!IS_YANDEX || !yandexReplaceNewTab) return;
  if (!tabId || !isYandexSystemNewTab(candidateUrl)) return;
  if (recentlyRedirected.has(tabId)) return;

  recentlyRedirected.add(tabId);
  setTimeout(() => recentlyRedirected.delete(tabId), 1500);

  chrome.tabs.update(tabId, { url: NEWTAB_URL }, () => {
    void chrome.runtime.lastError;
  });
}

if (IS_YANDEX) {
  chrome.tabs.onCreated.addListener((tab) => {
    const url = tab.pendingUrl || tab.url || "";
    redirectTabIfNeeded(tab.id, url);
  });

  chrome.tabs.onUpdated.addListener((tabId, changeInfo, tab) => {
    const url = changeInfo.url || (tab && (tab.pendingUrl || tab.url)) || "";
    if (changeInfo.url || changeInfo.status === "loading") {
      redirectTabIfNeeded(tabId, url);
    }
  });
}

chrome.commands.onCommand.addListener((command) => {
  if (command === "open-newtab") {
    chrome.tabs.create({ url: NEWTAB_URL });
  }
});
