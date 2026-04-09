# Auto Highlight Cutting

使用 Flutter 開發的手機拍攝影片 App，可透過手機相機錄製影片並儲存至相簿。

**新手入門：** 詳細的專案改動說明、原理與模組介紹請見 [PROJECT_GUIDE.md](PROJECT_GUIDE.md)。

## 功能說明

- **錄製影片**：點擊按鈕開啟系統相機進行錄影
- **影片儲存**：錄製完成後自動儲存至相簿「Auto Highlight Cutting」，可在手機相簿 App 中直接找到

## 使用方法

1. 在實體手機上執行 App（相機功能無法在模擬器上運作）
2. 首次開啟時，允許相機與麥克風權限
3. 點擊畫面中央的白色圓形按鈕
4. 系統相機會開啟，錄製完成後返回 App
5. 影片會自動儲存至相簿，並顯示成功訊息

## 執行專案

```bash
flutter pub get
flutter run
```

建議使用實體 Android 或 iOS 裝置測試：`flutter run -d <device_id>`

## 專案架構

```
lib/
├── main.dart              # App 進入點，導向相機畫面
└── screens/
    └── camera_screen.dart # 相機預覽與錄影邏輯
```

## 依賴套件

- `image_picker`：透過系統相機錄影，相容 ASUS 等裝置
- `gal`：將錄製的影片儲存至相簿，方便在相簿 App 中管理
- `permission_handler`：處理相機與麥克風權限請求

## 平台權限

- **Android**：CAMERA、RECORD_AUDIO
- **iOS**：NSCameraUsageDescription、NSMicrophoneUsageDescription
