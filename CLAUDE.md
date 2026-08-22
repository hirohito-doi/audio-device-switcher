# CLAUDE.md

このファイルは Claude Code (claude.ai/code) がこのリポジトリで作業する際のガイドです。

## プロジェクト概要

Windows の既定の音声出力デバイスを、設定した2つのデバイス間でトグル切り替えするスクリプト群。デスクトップショートカットをダブルクリックして使う。

- 実行基盤: PowerShell 7 (`pwsh.exe`) + [AudioDeviceCmdlets](https://github.com/frgnca/AudioDeviceCmdlets)
- 設計方針: **シンプルさ優先**。ビルド不要、依存は上記モジュール1つのみ

## アーキテクチャ

詳細は [docs/architecture.md](docs/architecture.md) を参照。

```
*.bat  ──>  *.ps1  ──>  common.ps1  ──>  AudioDeviceCmdlets
                            ↑
                        config.ps1（個人設定・gitignore対象）
```

`common.ps1` が唯一のロジック置き場。各 `*.ps1` は「設定を読む → 計画を立てる → 実行する」を呼ぶだけの薄いラッパで、**エラーの見せ方だけが違う**。

| スクリプト | エラー表示 |
|---|---|
| `switch-audio-device.ps1` | MessageBox（ウィンドウ非表示で動くため） |
| `test-switch.ps1` / `list-audio-devices.ps1` | コンソール |

`common.ps1` の関数は**必ず throw する。表示は一切しない**。この分離は崩さないこと。

## 最重要の制約: デバイス名は不安定

Windows は USB オーディオデバイスを再列挙するたびに新しいエンドポイントを作り、同名の重複を避けるため名前の先頭にインスタンス番号を付ける。

```
スピーカー (Razer BlackShark V2 Pro)  ->  スピーカー (4- Razer BlackShark V2 Pro)
```

そのため `config.ps1` のデバイス名は **完全一致ではなく `-like` で照合する**（`Find-PlaybackDevice`）。設定値にはワイルドカードを書ける。

```powershell
$DeviceB = "スピーカー (*Razer BlackShark V2 Pro)"
```

**このマッチングを `-eq` に戻してはいけない。** 過去にそれが原因で片方向にしか切り替わらない不具合が起きている。経緯は [docs/architecture.md](docs/architecture.md) に記録済み。

デバイスIDでの指定も検討したが、エンドポイントが再作成されるとIDも変わるため解決にならない。

## 変更時の注意

### 切り替えロジックを触る場合

ロジックは `common.ps1` に1箇所だけ。以前は `switch-audio-device.ps1` と `test-switch.ps1` に重複しており、修正漏れの温床だった。**呼び出し側にロジックを書き戻さないこと。**

### 文字エンコーディング

`config.ps1` は日本語デバイス名を含み、**BOMなし UTF-8** で保存されている。`.bat` はすべて `pwsh.exe`（PowerShell 7）を使っており、7 は BOMなし UTF-8 を正しく読む。

`powershell.exe`（Windows PowerShell 5.1）に変えると BOMなし UTF-8 を ANSI と誤認して日本語が文字化けし、**デバイス名が一致せず切り替えが静かに壊れる**。`pwsh.exe` から変更しないこと。

新しく追加する `.ps1` のコンソール出力は ASCII に留めると安全。

### 動作確認

```powershell
# 対話確認（パターンが何に一致したかを表示する）
.\test-switch.ps1

# 非対話での往復確認
Import-Module AudioDeviceCmdlets
.\switch-audio-device.ps1; (Get-AudioDevice -Playback).Name
.\switch-audio-device.ps1; (Get-AudioDevice -Playback).Name
```

自動テストは無い。オーディオデバイスの状態は実機依存のため、実機で往復させて確認する。

## ファイル構成

| ファイル | 役割 |
|---|---|
| `common.ps1` | 共有ライブラリ（設定読込・デバイス検索・切替ロジック） |
| `switch-audio-device.ps1` | 本番用。サイレント実行 |
| `test-switch.ps1` | デバッグ用。全ステップを表示 |
| `list-audio-devices.ps1` | デバイス一覧表示 |
| `install-module.ps1` | AudioDeviceCmdlets インストール |
| `create-desktop-shortcut.ps1` | ショートカット作成 |
| `config.ps1` | 個人設定（**gitignore対象・コミットしない**） |
| `config.example.ps1` | 設定サンプル |
| `*.bat` | ダブルクリック実行用ランチャ |
