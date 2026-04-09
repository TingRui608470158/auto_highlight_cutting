# Auto Highlight Cutting 專案改動說明

> 本文件專為 Flutter 新手設計，詳細說明專案從預設範本到目前狀態的所有改動、原因、原理，以及額外安裝的模組。

---

## 1. 專案概述

### 原始狀態

- Flutter 建立專案時的**預設計數器範本**
- 首頁顯示一個數字與「+」按鈕，點擊會增加數字
- 僅使用 Flutter 內建的 `flutter`、`cupertino_icons` 套件

### 目前狀態

- **手機拍攝影片 App**
- 點擊按鈕會開啟**系統相機**進行錄影
- 錄製完成後自動儲存至相簿「Auto Highlight Cutting」
- 可在手機的相簿 App 中直接找到並管理影片

### 目標平台

- **Android**、**iOS** 實體手機
- 相機功能需在實機測試，模擬器無法正常運作

---

## 2. 額外安裝的模組

在 `pubspec.yaml` 的 `dependencies` 區塊中，除了 Flutter 預設的 `cupertino_icons` 外，新增了以下三個套件：

| 模組 | 版本 | 用途 | 原理簡述 |
|------|------|------|----------|
| **image_picker** | ^1.0.7 | 開啟系統相機錄影 | 透過系統 Intent（Android）/ Activity（iOS）呼叫原生相機 App，不直接操作硬體，相容性高 |
| **permission_handler** | ^11.0.0 | 請求相機與麥克風權限 | 統一處理 Android/iOS 的執行時權限彈窗，讓使用者授權後才能使用相機與麥克風 |
| **gal** | ^2.3.2 | 將影片儲存至相簿 | 透過 Android MediaStore / iOS Photos 框架，將檔案寫入系統相簿，讓影片出現在相簿 App 中 |

### 為何不用 camera 套件？

專案開發過程中曾使用 Flutter 官方的 `camera` 套件，實作 App 內即時相機預覽與錄影。但在部分裝置（如 ASUS 手機）上遇到以下問題：

- **「No such camera id」**：開始錄影時報錯
- **初始化卡住**：`CameraController.initialize()` 無法完成，畫面一直顯示「正在初始化相機」

原因與 Android 的 CameraX 在特定裝置上的相容性有關。因此改為使用 `image_picker` 呼叫**系統相機**，由系統負責硬體操作，繞過上述問題，提升相容性。

---

## 3. 程式碼改動說明

### main.dart

**改動內容：**

- 移除計數器範本（`MyHomePage`、`_counter` 等）
- 將 `home` 改為 `const CameraScreen()`，App 啟動後直接進入錄影畫面
- 設定 App 標題為「Auto Highlight Cutting」
- 使用 Material 3 主題（`useMaterial3: true`）

**原理：** `MaterialApp` 的 `home` 指定 App 啟動時顯示的第一個畫面，改為 `CameraScreen` 後，使用者一開啟 App 就會看到錄影介面。

### lib/screens/camera_screen.dart（新增）

這是專案的核心畫面，負責錄影流程。

#### 為何使用 StatefulWidget？

因為需要管理**會隨時間變化的狀態**：

- `_isRecording`：是否正在錄影（控制按鈕樣式與載入動畫）
- `_lastVideoPath`：上次錄製的影片路徑（顯示在畫面上）

`StatelessWidget` 無法儲存這類狀態，故使用 `StatefulWidget`。

#### _requestPermissions()

請求相機與麥克風權限。Android 6.0+ 和 iOS 都需要在使用敏感功能前取得使用者授權，否則無法使用相機或錄音。

#### _recordVideo()

錄影的主要流程：

1. 檢查權限，若未授權則先請求
2. 呼叫 `ImagePicker().pickVideo(source: ImageSource.camera)` 開啟系統相機
3. 使用者錄完後，系統回傳影片檔案的 `XFile`
4. 使用 `Gal.putVideo(video.path, album: 'Auto Highlight Cutting')` 將影片存入相簿
5. 顯示成功或失敗的 SnackBar 訊息

#### 為何要檢查 mounted？

在 `async` 函式中，`await` 之後程式會暫停，等非同步操作完成後才繼續。這段時間內，使用者可能已經離開畫面，導致 `CameraScreen` 被 `dispose` 銷毀。

若在 widget 已銷毀後還呼叫 `setState()` 或使用 `context`，會造成錯誤。因此每次 `await` 之後都要先檢查 `if (!mounted) return;`，確認 widget 仍存在才繼續操作。

---

## 4. 平台權限設定

### Android（android/app/src/main/AndroidManifest.xml）

| 設定 | 說明 |
|------|------|
| `CAMERA` | 使用相機拍照或錄影 |
| `RECORD_AUDIO` | 錄製影片時一併錄製聲音 |
| `android.hardware.camera` | 宣告 App 需要相機硬體（無相機的裝置可能無法安裝） |
| `requestLegacyExternalStorage="true"` | 讓 gal 在 Android 10 上能正確寫入相簿（相容舊版儲存方式） |

### iOS（ios/Runner/Info.plist）

| 設定 | 說明 |
|------|------|
| `NSCameraUsageDescription` | 向使用者說明為何需要相機權限 |
| `NSMicrophoneUsageDescription` | 向使用者說明為何需要麥克風權限 |
| `NSPhotoLibraryUsageDescription` | 讀取相簿時的說明（gal 可能需要） |
| `NSPhotoLibraryAddUsageDescription` | 寫入相簿時的說明（gal 儲存影片時需要） |

iOS 規定：只要使用到相機、麥克風、相簿等，都必須在 Info.plist 中提供說明文字，否則 App 會無法通過審核或直接閃退。

---

## 5. 資料流程圖

```
使用者點擊按鈕
       │
       ▼
  權限已授權？
   │       │
  否      是
   │       │
   ▼       │
permission_handler 請求
   │       │
   └───────┘
       │
       ▼
image_picker.pickVideo
       │
       ▼
  系統相機開啟
       │
       ▼
  使用者錄影完成
       │
       ▼
  回傳影片路徑 (XFile)
       │
       ▼
gal.putVideo 儲存至相簿
       │
       ▼
  顯示成功訊息
```

---

## 6. 新手常見問題

### 為何要檢查 mounted？

`async` 完成時，widget 可能已被關閉（例如使用者按返回鍵）。若此時還呼叫 `setState()` 或使用 `context`，會觸發「use_build_context_synchronously」等錯誤。因此每次 `await` 後都要先檢查 `mounted`。

### 為何用系統相機而非 App 內預覽？

部分裝置（如 ASUS）的 CameraX 有相容性問題，會導致初始化卡住或錄影失敗。使用系統相機可繞過這些問題，且系統相機通常功能更完整（如 HDR、美顏等）。

### 影片存在哪裡？

- 相簿 App 的「Auto Highlight Cutting」相簿
- 或裝置的 DCIM / 相簿目錄（依 gal 與系統實作而定）

### 如何安裝到手機？

1. 用 USB 連接手機，並開啟「USB 偵錯」（Android）或信任電腦（iOS）
2. 在專案目錄執行 `flutter run`
3. 或先執行 `flutter build apk` 產生 APK，再傳到手機安裝

---

## 7. 檔案清單

| 檔案路徑 | 說明 |
|----------|------|
| `lib/main.dart` | App 進入點，設定主題與首頁 |
| `lib/screens/camera_screen.dart` | 錄影畫面，包含權限請求、錄影、儲存至相簿 |
| `pubspec.yaml` | 專案設定與依賴套件 |
| `android/app/src/main/AndroidManifest.xml` | Android 權限與 App 設定 |
| `ios/Runner/Info.plist` | iOS 權限說明與 App 設定 |

---

## 8. 延伸閱讀

- [image_picker 官方文件](https://pub.dev/packages/image_picker)
- [gal 官方文件](https://pub.dev/packages/gal)
- [permission_handler 官方文件](https://pub.dev/packages/permission_handler)
- [Flutter 官方文件](https://docs.flutter.dev/)
