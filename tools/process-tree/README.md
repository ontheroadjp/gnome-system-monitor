# process-tree

## 概要

`fzf`で1つのプロセスを選択し、詳細、祖先、直接の子プロセス、systemd cgroupをまとめて表示します。

## 使うとき

- そのプロセスを起動した親を知りたい
- アプリケーションが生成した子プロセスを確認したい
- プロセスがどのsystemdサービスやscopeに属するか確認したい

## 使い方

```bash
./process-tree.sh
```

検索文字を入力して絞り込み、`Enter`で選択します。

## 出力の見方

- `Process`: PID、親PID、状態、CPU、メモリ、起動時刻、完全なコマンド
- `Ancestry`: PID 1から対象までの親子関係
- `Direct children`: 対象が直接起動した子プロセス
- `Control group`: 所属するsystemd serviceやapplication scope

プロセス状態の主な値：

- `R`: 実行中
- `S`: 待機中。通常よく見られます
- `D`: I/O待ち
- `T`: 一時停止
- `Z`: ゾンビ

## 必要なもの

```bash
sudo apt install fzf psmisc
```
