# cpu-recorder

## 概要

`fzf`で選択した複数プロセスのCPU使用率を、1秒間隔でCSVファイルへ記録します。画面にも同じデータを表示します。

## 使うとき

- GNOME Shell、Alacritty、Mozcの負荷相関を後から比較したい
- 数分間の操作テストを記録したい
- 高負荷が始まった時刻と終わった時刻を残したい

## 使い方

```bash
./cpu-recorder.sh
```

`Tab`で複数プロセスを選び、`Enter`で記録を開始します。終了は`Ctrl-C`です。

標準の保存先：

```text
../reports/cpu-YYYYMMDD-HHMMSS.csv
```

保存先を変える場合：

```bash
OUTPUT_DIR=~/tmp ./cpu-recorder.sh
```

## CSVの項目

```text
timestamp,pid,command,cpu_percent
```

表計算ソフト、`column`、Pythonなどで後から分析できます。

## 使い方のポイント

記録を始めてから「アイドル」「日本語入力」「Claude出力」「ターミナルを隠す」のように条件を順番に変え、各操作の時刻をメモすると比較しやすくなります。

## 注意

対象プロセスが終了すると、そのPIDの記録は増えなくなります。アプリを再起動した場合はPIDが変わるため、記録をやり直してください。
