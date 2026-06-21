# system-monitor

Linuxデスクトップやプロセスの状態を、ターミナルから調査するための小さなツール集です。GNOME Shellの高CPU使用率、アプリケーションの負荷、systemdサービスのログなどを確認できます。

## ツール一覧

| ツール | 用途 |
|---|---|
| `gnome-shell-htop` | GNOME ShellのCPU使用率を1秒ごとに表示 |
| `process-monitor` | `fzf`で選択した複数プロセスをリアルタイム監視 |
| `process-ps` | 選択したプロセスの完全な実行コマンドを表示 |
| `gnome-incident-capture` | GNOME Shellの高負荷を検知して診断情報を自動保存 |
| `journal-follow` | systemdサービスを選択してログをリアルタイム表示 |
| `process-tree` | プロセスの親子関係、詳細、cgroupを表示 |
| `cpu-recorder` | 複数プロセスのCPU使用率をCSVへ記録 |
| `gnome-reset-extensions` | GNOME拡張の有効状態を保存して再読み込み |

各ツールの詳しい使い方は、それぞれのディレクトリにある`README.md`を参照してください。

## 必要なパッケージ

Ubuntuでは次のコマンドで主要な依存パッケージを導入できます。

```bash
sudo apt install fzf sysstat psmisc
```

- `fzf`: プロセスやサービスの対話的な選択
- `pidstat`: CPU使用率のリアルタイム計測。`sysstat`に含まれます
- `pstree`: プロセス親子関係の表示。`psmisc`に含まれます

GNOME用ツールはGNOMEデスクトップへログインしている状態で使用してください。

## 基本的な実行方法

リポジトリのディレクトリから、目的のスクリプトを実行します。

```bash
~/WORKSPACE/system-monitor/process-monitor/process-monitor.sh
```

実行権限が失われている場合は次のように設定します。

```bash
find ~/WORKSPACE/system-monitor -name '*.sh' -exec chmod +x {} +
```

## 推奨する調査手順

GNOME Shellが重い場合は、次の順番で確認します。

1. `gnome-shell-htop`で高負荷が継続しているか確認
2. `process-monitor`でGNOME Shell、ターミナル、Mozcなどを比較
3. `journal-follow`または`journalctl`で同時刻のエラーを確認
4. 再発待ちの場合は`gnome-incident-capture`を起動
5. 必要に応じて`gnome-reset-extensions`で拡張を再読み込み

CPU使用率、Load Average、メモリなどの一般的な見方は、[Linuxシステム指標の基礎](docs/linux-system-metrics-basics.md)を参照してください。

## 出力ファイル

診断レポートとCPU記録は、標準では次へ保存されます。

```text
~/WORKSPACE/system-monitor/reports/
```

保存先を変える場合は`OUTPUT_DIR`を指定します。

```bash
OUTPUT_DIR=~/tmp/system-reports \
  ~/WORKSPACE/system-monitor/cpu-recorder/cpu-recorder.sh
```

## 注意事項

- CPU使用率は瞬間値だけでなく、アイドル中に何秒継続するかで判断してください。
- 診断ログにはユーザー名、実行コマンド、ファイルパスなどが含まれます。外部へ共有する前に内容を確認してください。
- `gnome-reset-extensions`実行中はDockなどが一時的に消えます。
- スクリプトはプロセスを強制終了しません。ただし、GNOME拡張の有効状態を変更するツールが1つあります。
