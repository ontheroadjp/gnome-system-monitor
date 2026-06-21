# gnome-reset-extensions

## 概要

現在有効なGNOME拡張を記録し、すべて無効化した後に元の状態へ戻します。拡張のJavaScript状態を再生成する、比較的軽い切り分け手段です。

## 使うとき

- GNOME Shellの動作がおかしいが、すぐログアウトしたくない
- 拡張由来の問題か切り分けたい
- 拡張を一度すべて無効化してCPUを比較したい

## 通常の再読み込み

```bash
./gnome-reset-extensions.sh
```

有効な拡張を保存し、すべて無効化し、3秒後に保存した拡張を再度有効化します。

## 無効状態でテストする

```bash
./gnome-reset-extensions.sh --disable-only
```

CPUや挙動を確認した後、復元します。

```bash
./gnome-reset-extensions.sh --restore
```

現在有効な拡張の確認：

```bash
./gnome-reset-extensions.sh --list
```

待機時間を10秒へ変更する場合：

```bash
EXTENSION_RESET_WAIT=10 ./gnome-reset-extensions.sh
```

## 状態ファイル

最後に保存した一覧は、同じディレクトリの`last-enabled.txt`へ保存されます。`--disable-only`実行後にターミナルを閉じてしまっても、`--restore`で復元できます。

## 注意

- 実行中はDock、デスクトップアイコン、インジケーターなどが一時的に消えます。
- GNOME Shell本体を再起動するものではありません。
- Waylandで完全にGNOME Shellを再初期化するには、ログアウトと再ログインが必要です。
- 問題のある拡張も復元されるため、原因切り分けでは`--disable-only`を使って比較してください。
