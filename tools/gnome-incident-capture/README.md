# gnome-incident-capture

## 概要

GNOME ShellのCPU使用率を監視し、高負荷が一定回数続いた時点で診断情報を自動保存します。問題が不定期に発生し、発生時に手動調査できない場合に使用します。

## 使うとき

- GNOME Shellの高負荷が時々発生する
- 発生時刻や直前のログを残したい
- 拡張、プロセス、カーネルログをまとめて採取したい

## 基本的な使い方

```bash
./gnome-incident-capture.sh
```

標準ではCPU使用率10%以上が5回連続するとレポートを保存して終了します。

20%以上が10秒続いた場合に変更する例：

```bash
./gnome-incident-capture.sh --threshold 20 --consecutive 10
```

CPU条件を待たず、今すぐ採取する場合：

```bash
./gnome-incident-capture.sh --capture-now
```

## 保存内容

`../reports/gnome-incident-日時/`へ次を保存します。

- システムとセッションの概要
- CPU順のプロセス一覧
- 有効なGNOME拡張
- 直近15分のGNOME Shellログ
- ユーザーセッションログ
- カーネルログ
- Mutterの実験的機能設定

## 見方のポイント

最初に`summary.txt`と`processes.txt`を確認し、その時点で高負荷だったプロセスを特定します。その後、`gnome-shell.log`で同じ時刻にエラーが反復していないか確認します。

## 注意

レポートには実行コマンド、ユーザー名、ファイルパスなどが含まれます。外部へ共有する前に確認してください。監視は1回の採取後に終了します。
