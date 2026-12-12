# Issue #2　周囲のマッピング状態を観察する

カメラのトラッキング状態は端末の位置・向きの推定状況を表す。一方、各フレームの `worldMappingStatus` は、その時点でカメラに見えている範囲のマップの状態を表す。トラッキングが正常な間にも、カメラを別の場所に向けるとマッピング状態は変わり得る。

| ARKitの値 | 表示 | 意味 |
| --- | --- | --- |
| `.notAvailable` | マップ未取得 | 利用できるマップがない |
| `.limited` | 周囲の情報が不足 | 現在位置付近のマッピングが不十分 |
| `.extending` | 周囲を記録中 | 最近通った場所を把握し、現在位置付近の情報を集めている |
| `.mapped` | 見えている範囲を記録済み | 現在の視野が十分にマッピングされた |

表示の「記録」はセッション内で空間情報が蓄積されたことを指す。端末へのマップ保存は Issue #3 で扱う。

## 実機での確認手順

対応端末でAR画面を開き、家具や模様が見える方向へゆっくり移動する。現在の視野と位置・向きの推定状況を別々の行で確認する。さらに、まだ映していない方向を向き、視野に応じた状態の変化を観察する。表示の順番は固定しない。

## Apple公式資料

- [ARFrame.WorldMappingStatus](https://developer.apple.com/documentation/arkit/arframe/worldmappingstatus-swift.enum)
- [ARFrame.WorldMappingStatus.extending](https://developer.apple.com/documentation/arkit/arframe/worldmappingstatus-swift.enum/extending)
