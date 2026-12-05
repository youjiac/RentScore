# RentScore

看房評分：看完一間房子，把條件填進表單，App 算出一個 0 到 100 的分數，之後照分數排序比較。

![demo](media/demo.gif)

<p align="center">
  <img src="media/01_form_inputs.png" width="240">
  <img src="media/05_score_alert.png" width="240">
  <img src="media/06_list_context_menu.png" width="240">
</p>

## 功能

- 表單用了 TextField、Picker、Slider、Stepper、Toggle、DatePicker、MultiDatePicker、PhotosPicker、ColorPicker、TextEditor
- 分數由每坪租金 35、硬體條件 40、安靜程度 15、樓層 10 加權而成
- 按「評分」會跳 alert，可選擇加入清單或再改改
- 清單依分數由高到低排，長按可複製或刪除
- 目前清單只存在記憶體，App 關掉資料就沒了

## 作業需求對照

海大 SwiftUI iOS 課，作業 #233（各種輸入元件與 alert）。

| 需求 | 做法 | 檔案 |
|---|---|---|
| TextField | 房子名稱或地址，沒填時按「評分」會跳 alert | `Sources/RentScoreApp.swift`（`ListingForm`） |
| Slider | 月租（3000 到 40000，每格 500）、安靜程度（1 到 5） | `Sources/RentScoreApp.swift`（`ListingForm`） |
| Toggle | 對外窗、可開伙、電梯、可報稅／租補、可養寵物 | `Sources/RentScoreApp.swift`（`ListingForm`） |
| Picker | 房型（套房、雅房、整層），segmented 樣式 | `Sources/RentScoreApp.swift`（`ListingForm`） |
| DatePicker／MultiDatePicker | 看房日；可入住日（`Set<DateComponents>`） | `Sources/RentScoreApp.swift`（`ListingForm`） |
| Stepper／TextEditor | 坪數、樓層；多行筆記 | `Sources/RentScoreApp.swift`（`ListingForm`） |
| contextMenu | 清單列的複製與刪除；筆記欄快速插入常用句子 | `Sources/RentScoreApp.swift` |
| alert | 沒填名稱時提醒；填完顯示分數並讓使用者選擇 | `Sources/RentScoreApp.swift`（`evaluate()`） |
| PhotosPicker／ColorPicker | 選照片顯示在表單與清單列；選標籤色用在分數圓環 | `Sources/RentScoreApp.swift` |

## 建置方式

需要 Xcode 26 以上，iOS 最低支援 18.0。

直接開 `RentScore.xcodeproj`，選 iPhone 模擬器執行即可。

專案由 [XcodeGen](https://github.com/yonaskolb/XcodeGen) 的 `project.yml` 產生。想重新產生的話：

```bash
brew install xcodegen
xcodegen generate
```

UI 測試（`testDemoFlow` 會把主要操作流程走一遍）：在 Xcode 選 `RentScore` scheme 後按 ⌘U，或用指令列。模擬器名稱換成你機器上有的，可用 `xcrun simctl list devices` 查。

```bash
xcodebuild test -project RentScore.xcodeproj -scheme RentScore \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

本專案由作者與 AI（Claude）協作開發。
