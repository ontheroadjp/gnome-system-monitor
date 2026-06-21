# process-ps

## 概要

実行中のプロセスを`fzf`で選択し、PID、短いプロセス名、完全な起動コマンドを表示します。複数選択にも対応しています。

## 使うとき

- `gnome-shell-cal`のように省略された名前の正体を確認したい
- 同名プロセスを起動引数で区別したい
- どの実行ファイルやオプションで起動されたか確認したい

## 使い方

```bash
./process-ps.sh
```

- 文字入力: 検索
- `Tab`: 複数選択
- `Enter`: 詳細表示
- `Esc`: キャンセル

出力例：

```text
PID COMMAND         COMMAND
123 gnome-shell-cal /usr/libexec/gnome-shell-calendar-server
```

## 見方のポイント

`COMMAND`の短い名前は文字数制限などで省略されることがあります。右側の完全なコマンドラインを確認してください。

## 必要なもの

```bash
sudo apt install fzf
```
