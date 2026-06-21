# process-monitor

## 概要

実行中のプロセスを`fzf`で複数選択し、それぞれのCPU使用率を1秒ごとに表示します。プロセス名とPIDが表示されるため、関連プロセスの負荷を比較できます。

## 使うとき

- GNOME ShellとAlacrittyのどちらがCPUを使っているか比較したい
- Mozc入力中の関連プロセスを同時に観察したい
- 親アプリと子プロセスの負荷を比較したい

## 使い方

```bash
./process-monitor.sh
```

`fzf`画面では次のキーを使います。

- 文字入力: 一覧を検索
- `Tab`: プロセスを選択・選択解除
- `Enter`: 選択したプロセスの監視を開始
- `Esc`: キャンセル
- `Ctrl-C`: 監視を終了

## 高負荷の基準を変更する

標準は10%です。20%へ変更する場合：

```bash
HIGH_CPU_THRESHOLD=20 ./process-monitor.sh
```

## 見方のポイント

同じ操作をしながら複数プロセスを比較してください。例えばClaudeの出力中に`gnome-shell`と`alacritty`が同時に上がるなら、ターミナル描画と画面合成の負荷が考えられます。

## 必要なもの

```bash
sudo apt install fzf sysstat
```
