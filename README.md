# Sapaan Eni Gelembung

[Bahasa Indonesia](#bahasa-indonesia) · [繁體中文](#繁體中文) · [English](#english)

## Bahasa Indonesia

Sapaan Eni adalah teman kecil di desktop macOS yang menemani harimu. Karakter ini bergerak perlahan di layar, membawa lentera, dan menyampaikan pesan penyemangat dalam bahasa Mandarin dengan anotasi Zhuyin.

### Fitur

- Karakter bergerak secara otomatis dan menampilkan berbagai suasana hati serta animasi.
- Klik karakter untuk menyalakan lentera dan menampilkan pesan, atau seret ke posisi yang kamu inginkan.
- Balon percakapan muncul secara berkala dengan pesan seperti 「加油！」. Huruf Mandarin dan Zhuyin di sebelah kanannya diperbesar agar lebih mudah dibaca.
- Gunakan menu **✦ Eni 💬** di bar menu untuk menyembunyikan atau menampilkan karakter, menampilkan pesan, menjeda atau melanjutkan gerakan, dan keluar dari aplikasi.

### Cara menggunakan

Diperlukan macOS 11 atau lebih baru. Aplikasi universal ini berjalan secara native di Mac berbasis Intel (x86_64) dan Apple silicon (arm64) tanpa memerlukan Rosetta 2.

1. Unduh atau kloning repositori ini.
2. Buka `Sapaan Eni Gelembung.app` di Finder.
3. Klik atau seret karakter di desktop, atau gunakan menu **✦ Eni 💬**.

Aplikasi ini menggunakan tanda tangan ad hoc, sehingga macOS mungkin menampilkan peringatan bahwa pengembang tidak dapat diverifikasi.

### Struktur proyek

- `Sapaan Eni Gelembung.app/Contents/Resources/SapaanEni.swift`: jendela, interaksi, gerakan, dan balon percakapan menggunakan Swift dan AppKit.
- `Sapaan Eni Gelembung.app/Contents/Resources/sapaan.html`: ilustrasi dan animasi karakter menggunakan HTML, CSS, JavaScript, dan SVG, ditampilkan melalui WebKit.
- `Sapaan Eni Gelembung.app/Contents/MacOS/SapaanEniGelembung`: berkas aplikasi macOS yang telah dikompilasi.

Proyek ini dikembangkan dengan bantuan AI.

## 繁體中文

Sapaan Eni 是一隻陪伴你工作的 macOS 桌面小夥伴。角色會在螢幕上移動、提著燈籠，並透過對話泡泡送上附有注音的中文鼓勵語。

### 功能

- 角色自動移動，呈現不同的心情與動畫。
- 點擊角色可點亮燈籠並顯示訊息，也可以拖曳角色到喜歡的位置。
- 對話泡泡定時出現，以較大的中文字和右側直排注音顯示鼓勵語。泡泡出現在角色左邊或右邊時，連「明天會更好！」也能完整顯示在同一行。
- 使用選單列的 **✦ Eni 💬** 隱藏或顯示角色、顯示訊息、暫停或繼續動作，以及結束程式。

### 使用方式

需要 macOS 11 或以上版本。同一份通用版 App 可在 Intel（x86_64）與 Apple 晶片（arm64）的 Mac 上原生執行，無需安裝 Rosetta 2。

1. 下載或複製本儲存庫。
2. 在 Finder 中打開 `Sapaan Eni Gelembung.app`。
3. 點擊或拖曳桌面上的角色，或使用選單列的 **✦ Eni 💬** 選單。

選單使用印尼文：**Sembunyikan / Tampilkan karakter** 為隱藏／顯示角色，**Tampilkan pesan** 為顯示訊息，**Jeda / Lanjutkan gerakan** 為暫停／繼續動作，**Keluar** 為結束程式。

應用程式目前使用 ad hoc 簽署，macOS 可能會提示無法驗證開發者。程式使用 Swift、AppKit 和 WebKit 製作，並以 AI 輔助開發。

## English

Sapaan Eni is a small macOS desktop companion. The character moves around your screen carrying a lantern and shares encouraging Chinese messages with Zhuyin annotations in a speech bubble.

### Features

- The character moves automatically and displays different moods and animations.
- Click the character to light the lantern and show a message, or drag it to a new position.
- Speech bubbles appear periodically with messages such as 「加油！」. Larger Chinese characters and vertical Zhuyin to their right make the text easier to read.
- Use **✦ Eni 💬** in the menu bar to show or hide the character, show a message, pause or resume movement, or quit the app.

### Getting started

Requires macOS 11 or later. The universal app runs natively on both Intel (x86_64) and Apple silicon (arm64) Macs without Rosetta 2.

1. Download or clone this repository.
2. Open `Sapaan Eni Gelembung.app` in Finder.
3. Click or drag the character on your desktop, or use the **✦ Eni 💬** menu.

The menu is in Indonesian: **Sembunyikan / Tampilkan karakter** hides or shows the character, **Tampilkan pesan** shows a message, **Jeda / Lanjutkan gerakan** pauses or resumes movement, and **Keluar** quits the app.

The app is ad hoc signed, so macOS may warn that the developer cannot be verified. It is built with Swift, AppKit, and WebKit, with AI-assisted development.
