<div align="center">

![Chrome Smooth Flow — Extension & Space Gray Theme](assets/banner.jpg)

# Chrome Smooth Flow

**Плавный скролл как на Mac, стеклянная новая вкладка и тёмно-графитовая тема для Google Chrome, Microsoft Edge и Яндекс Браузера.**

[![Browsers](https://img.shields.io/badge/Chrome_%7C_Edge_%7C_Яндекс-Manifest%20V3-4b5563?style=flat-square&logo=googlechrome&logoColor=white)](#поддерживаемые-браузеры)
[![Version](https://img.shields.io/badge/v2.3.0-374151?style=flat-square)](#)
[![License: MIT](https://img.shields.io/badge/MIT-4b5563?style=flat-square)](LICENSE)

</div>

---

## 📦 Установка (Windows, 1 команда)

Открой **PowerShell** и выполни:

```powershell
irm https://raw.githubusercontent.com/C0RSAP/chrome-smooth-flow/main/install.ps1 | iex
```

Скрипт сам найдёт установленные на ПК браузеры и предложит выбрать нужный (**Chrome**, **Edge**, **Яндекс Браузер** или все сразу): скачает файлы, поставит шрифт **Manrope**, сохранит бэкапы, настроит GPU-флаги плавности и откроет страницу расширений с папкой файлов.

<details>
<summary>Откат / Ручная установка (ZIP, macOS, Linux)</summary>

**Удаление и откат настроек (Windows):**
```powershell
irm https://raw.githubusercontent.com/C0RSAP/chrome-smooth-flow/main/uninstall.ps1 | iex
```

**Вручную (любая ОС):**
1. Нажми **Code → Download ZIP** и распакуй архив.
2. Открой `chrome://extensions`, `edge://extensions` или `browser://extensions` и включи **Режим разработчика**.
3. Нажми **Загрузить распакованное** → выбери `extension` *(для Chrome и Edge можно также загрузить `theme`)*.

</details>

---

## 🌐 Поддерживаемые браузеры

| Браузер | Скролл и скроллбар | Стеклянная новая вкладка | Тема Space Gray | GPU-флаги и Manrope |
| :--- | :---: | :---: | :---: | :---: |
| **Google Chrome** | ✅ | ✅ Нативно | ✅ | ✅ + Memory Saver |
| **Microsoft Edge** | ✅ С калибровкой | ✅ Нативно | ✅ | ✅ Без двойной инерции |
| **Яндекс Браузер** | ✅ | ✅ Автоподмена Табло + `Alt+Shift+N` | ⚪ Встроенная тёмная | ✅ |

---

## ✨ Что внутри

* **Инерционный скролл** — 3 пресета (*Быстрый*, *Как на Mac*, *Ультра*), плавный скролл с клавиатуры (`Пробел`, `Home/End`), калибровка под Edge, без лагов и конфликтов с картами/Figma/видео.
* **Стеклянная новая вкладка** — 5 живых фонов + свои обои, встроенный шрифт **Manrope**, часы, выбор поисковика с иконками (*Google, Яндекс, DuckDuckGo, YouTube*) и кнопка **✨ Режим ИИ** (`Shift + Enter`).
* **Яндекс Погода в центре** — авто по IP или любой город в настройках (`⚙`), без API-ключей и капчи.
* **Работает даже в Яндекс Браузере** — встроенная автоподмена Табло (можно выключить в один клик в меню расширения) и хоткей `Alt + Shift + N`.
* **Чистый визуал** — стеклянная кнопка «Наверх», тонкий скроллбар, мягкое выделение текста и отдельная тема **Space Gray** (`theme/`).

---

<details>
<summary>🇬🇧 English & SEO Keywords</summary>

**Chrome Smooth Flow** is a zero-telemetry Manifest V3 extension + Space Gray theme for **Google Chrome**, **Microsoft Edge**, and **Yandex Browser** featuring macOS-style smooth scrolling, a frosted-glass animated New Tab (Manrope font, Google AI Mode, Yandex Weather, automatic Yandex Tableau override), a Shadow-DOM Back-to-Top button, and an interactive Windows PowerShell installer.

**Quick install (Windows):** `irm https://raw.githubusercontent.com/C0RSAP/chrome-smooth-flow/main/install.ps1 | iex`

`google chrome smooth scroll`, `microsoft edge smooth scroll`, `yandex browser smooth scroll`, `chrome edge yandex extension`, `macos scroll windows`, `frosted glass new tab`, `space gray dark theme chrome edge`, `yandex weather new tab`, `плавный скролл хром`, `плавный скролл edge`, `плавный скролл яндекс браузер`, `красивая новая вкладка яндекс браузер`, `тёмная тема edge`

</details>
