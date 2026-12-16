<div align="center">

![Chrome Smooth Flow — Extension & Space Gray Theme](assets/banner.jpg)

# Chrome Smooth Flow

**Плавный скролл как на Mac, минималистичная стеклянная новая вкладка и тёмно-графитовая тема для Google Chrome.**

[![Manifest V3](https://img.shields.io/badge/Chrome-Manifest%20V3-4b5563?style=flat-square&logo=googlechrome&logoColor=white)](#установка)
[![Version](https://img.shields.io/badge/v2.2.0-374151?style=flat-square)](#)
[![License: MIT](https://img.shields.io/badge/MIT-4b5563?style=flat-square)](LICENSE)

</div>

---

## 📦 Установка (Windows, 1 команда)

Открой **PowerShell** и выполни:

```powershell
irm https://raw.githubusercontent.com/C0RSAP/chrome-smooth-flow/main/install.ps1 | iex
```

Скрипт сам скачает файлы, поставит шрифт **Manrope**, сохранит бэкапы, включит флаги плавности + **Memory Saver** и откроет `chrome://extensions` с папкой файлов. Останется включить **Режим разработчика** и перетащить папку **`extension`** *(и `theme` по желанию)* в окно Chrome.

<details>
<summary>Откат / Ручная установка (ZIP, macOS, Linux)</summary>

**Удаление и откат настроек Chrome (Windows):**
```powershell
irm https://raw.githubusercontent.com/C0RSAP/chrome-smooth-flow/main/uninstall.ps1 | iex
```

**Вручную (любая ОС):**
1. Нажми **Code → Download ZIP** и распакуй архив.
2. Открой `chrome://extensions` и включи **Режим разработчика**.
3. Нажми **Загрузить распакованное расширение** → выбери `extension` *(и `theme` для тёмной панели)*.

</details>

---

## ✨ Что внутри

* **Инерционный скролл** — 3 пресета (*Быстрый*, *Как на Mac*, *Ультра*), плавный скролл с клавиатуры (`Пробел`, `Home/End`), без лагов и конфликтов с картами/Figma/видео.
* **Стеклянная новая вкладка** — 5 живых фонов + свои обои, встроенный шрифт **Manrope**, часы и минимум шума.
* **Умный поиск + Google Режим ИИ** — выбор поисковика с иконками (*Google, Яндекс, DuckDuckGo, YouTube*) и кнопка **✨ Режим ИИ** (`Shift + Enter`).
* **Яндекс Погода в центре** — авто по IP или любой свой город в настройках (`⚙`), без API-ключей и капчи.
* **Чистый визуал** — стеклянная кнопка «Наверх», тонкий скроллбар, мягкое выделение текста и отдельная тема **Space Gray** (`theme/`).

---

<details>
<summary>🇬🇧 English & SEO Keywords</summary>

**Chrome Smooth Flow** is a zero-telemetry Manifest V3 Chrome extension + Space Gray theme adding macOS-style smooth wheel/keyboard scrolling, a frosted-glass animated New Tab (Manrope font, multi-engine search, Google AI Mode, Yandex Weather), a Shadow-DOM Back-to-Top button, and a clean scrollbar.

**Windows quick install:** `irm https://raw.githubusercontent.com/C0RSAP/chrome-smooth-flow/main/install.ps1 | iex`

`google chrome smooth scroll`, `chrome smooth scrolling extension`, `macos scroll chrome windows`, `chrome frosted glass new tab`, `glassmorphism new tab`, `minimalist chrome theme`, `space gray dark theme chrome`, `google ai mode new tab`, `yandex weather new tab`, `manifest v3`, `плавный скролл хром`, `красивая новая вкладка chrome`, `тёмная тема chrome`, `минималистичный chrome`

</details>
