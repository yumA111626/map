# ARFrameのアプリ内撮影・保存調査

調査日: 2026-12-12

## 方針

- 写真アプリには保存せず、アプリのサンドボックス内だけで管理する。
- 保存先は`Application Support/Captures`とする。
- 1回の撮影につき、JPEG画像と`metadata.json`を同じディレクトリへ保存する。
- 画像、位置・姿勢、タイムスタンプ、カメラ内部パラメータは同じ`ARFrame`から取得する。
- 写真ライブラリを使用しないため、写真ライブラリ用の権限説明は追加しない。

## 保存対象

- `ARFrame.capturedImage`: カメラが撮影した`CVPixelBuffer`
- `ARFrame.timestamp`: フレームの撮影時刻
- `ARFrame.camera.transform`: ARKitローカル世界座標におけるカメラ姿勢
- `ARFrame.camera.eulerAngles`: Roll、Pitch、Yaw表示用の姿勢
- `ARFrame.camera.intrinsics`: 画像平面と3D座標を対応付ける内部パラメータ
- 画像の幅と高さ

`cameraTransform`と`cameraIntrinsics`はSIMD行列の列順で一次元配列へ保存する。

## 画像形式

`capturedImage`はYUV形式のピクセルバッファである。Core ImageでRGB画像へ変換し、初期実装ではJPEG品質0.9で保存する。保存画像はARのUIを含まないカメラ画像とする。

## 保存構成

```text
Application Support/
└── Captures/
    └── UUID/
        ├── image.jpg
        └── metadata.json
```

`Application Support`はiOSではアプリのサンドボックス内に配置される。アプリを削除すると保存データも削除される。

## 参照資料

- [ARFrame](https://developer.apple.com/documentation/arkit/arframe)
- [capturedImage](https://developer.apple.com/documentation/arkit/arframe/capturedimage)
- [ARCamera](https://developer.apple.com/documentation/arkit/arcamera)
- [intrinsics](https://developer.apple.com/documentation/arkit/arcamera/intrinsics)
- [applicationSupportDirectory](https://developer.apple.com/documentation/foundation/url/applicationsupportdirectory)
