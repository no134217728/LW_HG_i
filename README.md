# 36 小時天氣預報 (LW_HG_iApp)

這是一個基於 iOS 26.5 與 SwiftUI 開發的天氣預報應用程式，串接中央氣象署的開放資料 API，提供使用者查詢各縣市今明 36 小時的天氣預報資訊。

## 🌟 核心功能與特色

* **四種 UI 狀態完整呈現**：包含初始畫面、載入中 (Loading)、查詢成功與錯誤提示。
* **智慧防呆機制**：使用者輸入「台」或「臺」皆可自動轉換並成功查詢，優化使用者體驗。
* **開發者專屬測試通道**：
    * 畫面內建「一鍵查臺北」與「模擬格式錯誤」測試按鈕，方便快速展示與驗證各種極端情境（Edge Cases）。
    * 後台自動將 API 回傳資料進行 Pretty Print 排版並輸出於 Console，方便除錯。
* **高效能非同步處理**：所有的 JSON 解析與 UI 顯示模型 (UI Model) 轉換，皆透過 `Task.detached` 獨立於背景執行緒處理，確保主畫面滑動順暢不卡頓。

## 🏗️ 系統架構 (MVVM)

專案採用嚴謹的 **MVVM (Model-View-ViewModel)** 架構開發：
* **Model (`WeatherModel.swift`)**：精準映射 API 回傳的 JSON 結構，並實作 `Codable` 協定。
* **ViewModel (`WeatherViewModel.swift`)**：負責 API 串接、資料格式驗證、錯誤攔截。為了確保 View 的純粹性，ViewModel 會在背景將原始資料轉換為專供 View 使用的 `WeatherCategoryUIModel` 與 `ForecastUIModel`。
* **View (`ContentView.swift`)**：只負責接收資料並進行畫面渲染，不包含任何業務或字串重組邏輯，達到完美的解耦。

## 🚀 環境與執行方式

* **Min Deployment Target**: iOS 26.5
* **語言**: Swift 5+
* **框架**: SwiftUI, Combine, Foundation
* **第三方套件**: 無 (完全使用原生 `URLSession` 與 `async/await` 實作)

**如何運行：**
1. 使用 Xcode (支援 iOS 26.5 SDK 版本) 開啟專案。
2. 選擇任意 iOS 模擬器。
3. 點擊 `Run` (Cmd + R) 即可編譯並執行。

## 🤖 AI 輔助開發說明

本專案在開發過程中使用了 **Google Gemini Pro** 進行輔助，主要應用於以下面向：
1.  **架構設計建議**：協助確認 MVVM 的資料流向，並建議採用 `UIModel` 的方式在 ViewModel 中預先處理好字串與邏輯，讓 View 保持純粹的渲染功能。
2.  **Mock 資料與測試策略**：協助生成錯誤格式的 Mock JSON，並設計出在 ViewModel 中攔截特定關鍵字（如「測試錯誤格式」）的測試後門，以安全且可控的方式驗證 `DecodingError` 的處理機制。
3.  **UI 佈局與 UX 優化**：協助撰寫 SwiftUI 的雙層 `ScrollView` 佈局，並建議加入 1 秒的 `Task.sleep` 以優化極速 API 回應下的 Loading 畫面閃爍問題。