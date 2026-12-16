<div align="center">

![Chrome Smooth Flow — Extension & Space Gray Theme](assets/banner.jpg)

# Chrome Smooth Flow

**Преврати обычный Google Chrome в плавный, минималистичный браузер в стиле macOS / Opera Air / Arc**  
**Turn Google Chrome into a silky-smooth, frosted-glass minimalist browser**

[![Manifest V3](https://img.shields.io/badge/Chrome-Manifest%20V3-4b5563?style=flat-square&logo=googlechrome&logoColor=white)](#installation)
[![Version](https://img.shields.io/badge/version-2.2.0-374151?style=flat-square)](#)
[![Zero Telemetry](https://img.shields.io/badge/privacy-zero%20telemetry-2d333b?style=flat-square)](#)
[![License: MIT](https://img.shields.io/badge/license-MIT-4b5563?style=flat-square)](LICENSE)

[**🇷🇺 Русское описание**](#-что-входит-в-набор) · [**🇬🇧 English Overview**](#-english-overview) · [**📦 Установка**](#-установка-за-1-минуту) · [**⚡ Флаги плавности Chrome**](#-бонус-флаги-плавности-chrome)

</div>

---

## ✨ Что входит в набор

В этом репозитории лежат **две лёгкие части** — можно поставить вместе или по отдельности:

1. **`extension/` — Chrome Smooth Flow (расширение Manifest V3)**  
   Плавный инерционный скроллинг как на Mac, стеклянная новая вкладка с живым градиентом, Google Режим ИИ, Яндекс Погода, тонкий скроллбар и стеклянная кнопка «Наверх».
2. **`theme/` — Chrome Graphite Dark (тема оформления)**  
   Спокойная матовая тёмно-графитовая тема **Space Gray** для верхней панели, вкладок и адресной строки Chrome (0 МБ нагрузки, 1 файл).

---

## 🔥 Возможности расширения (`extension/`)

### 🖱️ Плавность и комфорт на всех сайтах
* **Инерционная прокрутка колесом (Smooth Scroll)** — плавный, независимый от герцовки монитора скролл (60 / 75 / 120 / 144+ Гц) с тремя пресетами на выбор прямо в меню:
  * **Быстрый** — отзывчивый и точный, без лишнего скольжения.
  * **Как на Mac** — шелковистый выбег с мягким ускорением при быстрой прокрутке.
  * **Ультра** — максимально плавный кинематографичный скролл.
* **Ноль лагов и конфликтов:** не вызывает лишних reflow в `requestAnimationFrame`, не мешает зуму (`Ctrl + колесо`), картам (Google Maps, Яндекс Карты, 2ГИС), Figma, Miro, Google Docs, `<canvas>` и модальным окнам с `overscroll-behavior: contain`.
* **Плавный скролл с клавиатуры** — `Пробел` (`Shift + Пробел` вверх), `PageUp / PageDown`, `Home / End` плавно прокручивают страницу (автоматически не мешают вводу текста и паузе видео на YouTube/Twitch).
* **Стеклянная кнопка «Наверх»** — аккуратная полупрозрачная кнопка в правом нижнем углу на длинных страницах (изолирована в Shadow DOM — не конфликтует со стилями сайтов).
* **Тонкий полупрозрачный скроллбар** и **мягкое графитовое выделение текста** вместо стандартного ярко-синего.

### 🪟 Эстетичная новая вкладка (Frosted Glass New Tab)
* **Живой воздушный фон** — 5 встроенных атмосфер (**Графит**, **Аврора**, светлый **Туман** в стиле Opera Air, **Сияние**, **Шёлк**) + **загрузка своих обоев** с компьютера (с автосжатием и ползунком размытия).
* **Шрифт Manrope** — встроен локально (работает мгновенно и офлайн), крупные тонкие часы, дата и приветствие.
* **Стеклянная строка поиска** — переключение поисковика с фирменными иконками (**Google**, **Яндекс**, **DuckDuckGo**, **YouTube**), прямой переход по доменам (`github.com`, `web.telegram.org`) и встроенная кнопка **✨ Режим ИИ** (Google AI Mode, также вызывается по `Shift + Enter`).
* **Минималистичная Яндекс Погода в центре** — автоматическое определение города по IP **или ввод любого своего города** в настройках (`⚙`), кэширование на 15 минут, без API-ключей и без капчи, клик открывает подробный прогноз.

---

## 📦 Быстрая установка в 1 команду (Windows)

Открой **PowerShell** (`Win + X` → Терминал / PowerShell) и вставь:

```powershell
irm https://raw.githubusercontent.com/C0RSAP/chrome-smooth-flow/main/install.ps1 | iex
```

**Что сделает команда автоматически (без прав администратора):**
1. Скачает актуальные `extension/` и `theme/` в постоянную папку `%LOCALAPPDATA%\ChromeSmoothFlow` *(повторный запуск обновляет файлы)*.
2. Установит шрифт **Manrope** для Windows.
3. Аккуратно закроет Chrome (вкладки сохранятся), создаст резервные копии `Local State.smoothflow.bak` и `Preferences.smoothflow.bak`, применит все флаги плавности (`smooth-scrolling`, `gpu-rasterization`, `zero-copy`, `parallel-downloading`, `quic`), **Memory Saver (Максимум)**, отключит фоновый режим и скроет нижнюю полосу на новой вкладке.
4. Перезапустит Chrome сразу на `chrome://extensions`, откроет папку с файлами и скопирует путь в буфер обмена — останется только включить **Режим разработчика** и перетащить мышкой папку `extension` (и `theme` по желанию) в окно Chrome *(Chrome из соображений безопасности не разрешает скриптам подгружать локальные расширения без клика пользователя)*.

**Откат и удаление в 1 команду** *(восстанавливает оригинальные бэкапы настроек Chrome)*:
```powershell
irm https://raw.githubusercontent.com/C0RSAP/chrome-smooth-flow/main/uninstall.ps1 | iex
```

---

<details>
<summary>🛠️ Ручная установка (ZIP / macOS / Linux)</summary>

1. Скачай репозиторий: нажми зелёную кнопку **Code → Download ZIP** и распакуй архив в удобную постоянную папку (например, `C:\ChromeSmoothFlow`).
2. Открой в Chrome страницу `chrome://extensions`.
3. В правом верхнем углу включи **Режим разработчика** (*Developer mode*).
4. **Установи расширение:** нажми **Загрузить распакованное расширение** (*Load unpacked*) и выбери папку `extension`.
5. **Установи тему (по желанию):** снова нажми **Загрузить распакованное расширение** и выбери папку `theme` *(либо используй встроенную тёмную монохромную тему Chrome в `chrome://settings/appearance`)*.
6. Открой новую вкладку (`Ctrl + T`) и обнови открытые сайты по `F5`.

> 💡 **Совет:** Чтобы убрать нижнюю полосу атрибуции Chrome на новой вкладке, нажми на ней ПКМ → **Скрыть нижний колонтитул** (*Hide footer on New Tab page*).

</details>

---

## ⚡ Бонус: флаги плавности Chrome

Для максимальной плавности анимаций и экономии ОЗУ включи в `chrome://flags`:
* `#smooth-scrolling` → **Enabled**
* `#enable-gpu-rasterization` → **Enabled**
* `#enable-zero-copy` → **Enabled**
* `#enable-parallel-downloading` → **Enabled**
* `#enable-quic` → **Enabled**

И в `chrome://settings/performance` включи **Экономию памяти** (*Memory Saver*).

---

## 🇬🇧 English Overview

**Chrome Smooth Flow** is a lightweight, zero-telemetry customization pack for **Google Chrome** (and Chromium browsers like Brave, Edge, Vivaldi) combining macOS-style inertial scrolling, a frosted-glass animated New Tab page, and a matching Space Gray dark theme.

### Key Features
* **Frame-Rate Independent Smooth Scrolling** (60Hz / 75Hz / 120Hz / 144Hz+) with 3 live presets (*Fast*, *Mac*, *Ultra*), smart exclusions for Maps/Figma/Docs/Canvas, and zero-reflow edge clamping.
* **Smooth Keyboard Scrolling** (`Space`, `Shift+Space`, `PageUp/Down`, `Home/End`) that respects text inputs and playing videos.
* **Frosted-Glass New Tab** with bundled **Manrope** font, 5 live ambient gradient moods, custom wallpaper upload with blur control, multi-engine search picker (**Google, Yandex, DuckDuckGo, YouTube**), one-click **Google AI Mode** (`Shift+Enter`), and a minimal centered **Yandex Weather** chip (auto IP or any custom city).
* **Subtle UI Polish:** Shadow-DOM glass Back-to-Top button, minimalist translucent scrollbar, soft graphite text selection, and matching **Space Gray Chrome Theme** (`theme/`).

### Quick Install
**Windows (One-Line PowerShell Installer — downloads files, installs Manrope font, backs up & applies all Chrome performance flags, Memory Saver & dark UI settings):**
```powershell
irm https://raw.githubusercontent.com/C0RSAP/chrome-smooth-flow/main/install.ps1 | iex
```
Then simply drag the opened `extension` folder (and optional `theme` folder) onto `chrome://extensions` with **Developer mode** enabled. To revert everything cleanly, run `irm https://raw.githubusercontent.com/C0RSAP/chrome-smooth-flow/main/uninstall.ps1 | iex`.

**Manual (Any OS):**
1. Download and extract this repository (**Code → Download ZIP**).
2. Open `chrome://extensions` and enable **Developer mode**.
3. Click **Load unpacked** and select the `extension` folder.
4. *(Optional)* Click **Load unpacked** again and select the `theme` folder for the matching Space Gray top bar.

---

## 📁 Структура проекта / Project Structure

```text
chrome-smooth-flow/
├── extension/          # Manifest V3 Chrome Extension (Smooth Flow)
│   ├── manifest.json
│   ├── content.js      # Smooth wheel/keyboard scroll + Back-to-Top (Shadow DOM)
│   ├── transitions.css # Minimalist scrollbar & soft text selection
│   ├── newtab.html/css/js  # Frosted-glass New Tab + Google AI Mode + Yandex Weather
│   ├── popup.html/css/js   # Dark-glass extension control panel
│   ├── fonts/Manrope.ttf   # Bundled local Manrope variable font
│   └── icons/          # Matching Space Gray icons
├── theme/              # Chrome Graphite Dark (Space Gray) Theme
│   └── manifest.json
├── install.ps1         # Windows one-line installer & Chrome optimizer
├── uninstall.ps1       # Clean rollback & uninstaller (restores backups)
├── assets/
│   └── banner.jpg
└── LICENSE             # MIT License
```

---

<details>
<summary>🏷️ Ключевые слова для поиска / Keywords</summary>

`google chrome smooth scroll`, `chrome smooth scrolling extension`, `macos scroll chrome windows`, `chrome frosted glass new tab`, `chrome aesthetic new tab`, `glassmorphism new tab chrome`, `minimalist chrome theme`, `space gray dark theme chrome`, `chrome dark graphite theme`, `chrome ai mode new tab`, `yandex weather chrome new tab`, `плавный скролл хром`, `красивая новая вкладка хром`, `тёмная тема chrome`, `минималистичный chrome`, `оформление google chrome`, `стиль macos для chrome`, `яндекс погода новая вкладка`, `manifest v3 chrome extension`

</details>

---

<div align="center">
Made with care · Licensed under <a href="LICENSE">MIT</a>
</div>
