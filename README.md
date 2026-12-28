# Sapaan Eni Gelembung

一隻陪伴你工作的 macOS 桌面小夥伴。Sapaan Eni 會在螢幕上緩緩移動，點亮手中的燈籠，並透過對話泡泡送上附有注音的中文鼓勵語。

## 功能

- 桌面角色會自動移動，並呈現不同的心情與動畫。
- 點擊角色可點亮燈籠，並顯示一則鼓勵語；也可以拖曳角色到喜歡的位置。
- 對話泡泡定時出現，顯示中文和注音，例如「加油！」。
- 從選單列的 **✦ Eni 💬** 控制角色：顯示或隱藏角色、顯示訊息、暫停或繼續動作，以及結束程式。

## 使用方式

需要 macOS 11 或以上版本。目前包含的可執行檔為 Intel（x86_64）版本；Apple 晶片 Mac 需要 Rosetta 2。

1. 下載或複製本儲存庫。
2. 在 Finder 中打開 `Sapaan Eni Gelembung.app`。
3. 點擊或拖曳桌面上的角色，或使用選單列的 **✦ Eni 💬** 選單。

選單使用印尼文：**Sembunyikan / Tampilkan karakter** 為隱藏／顯示角色，**Tampilkan pesan** 為顯示訊息，**Jeda / Lanjutkan gerakan** 為暫停／繼續動作，**Keluar** 為結束程式。

應用程式目前使用 ad hoc 簽署，macOS 可能會提示無法驗證開發者。

## 專案結構

- `Sapaan Eni Gelembung.app/Contents/Resources/SapaanEni.swift`：使用 Swift 和 AppKit 實作視窗、互動、移動與對話泡泡。
- `Sapaan Eni Gelembung.app/Contents/Resources/sapaan.html`：透過 HTML、CSS、JavaScript 和 SVG 繪製角色及動畫，由 WebKit 顯示。
- `Sapaan Eni Gelembung.app/Contents/MacOS/SapaanEniGelembung`：已編譯的 macOS 可執行檔。

此專案使用 AI 輔助開發。
