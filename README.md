# Audio Device Switcher (PowerShell)

Windows 10/11用の音声出力デバイス切り替えスクリプト

ワンクリックで2つの音声デバイス間を切り替えられるシンプルなツールです。

## 概要

PowerShellスクリプトでシンプルに実装された音声デバイス切り替えツールです。デスクトップにショートカットを置いて、ダブルクリックするだけで2つのデバイス間を切り替えられます。

## 特徴

- ✅ **シンプル**: わずか数十行のPowerShellスクリプト
- ✅ **確実**: Windowsネイティブの機能で確実に動作
- ✅ **軽量**: ビルド不要、即座に使える
- ✅ **サイレント**: 成功時は何も表示しない
- ✅ **保守しやすい**: スクリプトを開いて簡単に編集可能

## セットアップ

### 1. AudioDeviceCmdlets モジュールのインストール

初回のみ、PowerShellモジュールのインストールが必要です。

`1_install-module.bat` をダブルクリック、または以下を実行：

```powershell
Install-Module -Name AudioDeviceCmdlets -Scope CurrentUser -Force
```

### 2. 設定ファイルの作成

1. `config.example.ps1` を `config.ps1` にコピー
2. `config.ps1` をテキストエディタで開く

### 3. デバイス名の確認

`2_list-audio-devices.bat` をダブルクリックして、デバイス名をコピー

### 4. デバイス名の設定

`config.ps1` を編集：

```powershell
$DeviceA = "あなたのデバイスA名"  # 実際のデバイス名に変更
$DeviceB = "あなたのデバイスB名"  # 実際のデバイス名に変更
```

デバイス名は `-like` で照合されるため `*` ワイルドカードが使えます。

**USBデバイスは特にワイルドカード推奨です。** USBを挿し直したりドライバを再インストールすると、Windowsが新しいオーディオエンドポイントを作成し、同名デバイスの重複を避けるため `4- ` のようなインスタンス番号が名前の先頭に付きます（例: `スピーカー (Razer BlackShark V2 Pro)` → `スピーカー (4- Razer BlackShark V2 Pro)`）。完全一致で書いていると、この時点で切り替えが失敗します。

```powershell
$DeviceB = "スピーカー (*Razer BlackShark V2 Pro)"  # 番号が変わっても追従する
```

### 5. テスト実行

`3_test-switch.bat` をダブルクリックして、実際に切り替わるか確認

### 6. デスクトップショートカット作成

`4_create-shortcut.bat` をダブルクリックすると、デスクトップに「Switch Audio」ショートカットが作成されます

## 使い方

1. デスクトップのショートカットをダブルクリック
2. 音声デバイスが即座に切り替わります
3. 成功時は何も表示されません（サイレント実行）
4. エラー時のみメッセージボックスが表示されます

## 切り替えロジック

- 現在の出力先がA → Bに変更
- 現在の出力先がB → Aに変更
- それ以外 → Aに変更

## ファイル構成

### スクリプトファイル
- `common.ps1` - 共有ライブラリ（設定読込・デバイス検索・切り替えロジック）
- `switch-audio-device.ps1` - メインスクリプト（デバイス切り替え）
- `test-switch.ps1` - テストスクリプト（デバッグ情報表示）
- `list-audio-devices.ps1` - デバイス一覧表示
- `install-module.ps1` - AudioDeviceCmdlets モジュールのインストール
- `create-desktop-shortcut.ps1` - デスクトップショートカット作成

### バッチファイル（ダブルクリック実行用）
- `1_install-module.bat` - モジュールインストール
- `2_list-audio-devices.bat` - デバイス一覧表示
- `3_test-switch.bat` - 切り替えテスト
- `4_create-shortcut.bat` - ショートカット作成
- `switch-audio.bat` - デバイス切り替え（サイレント）

### 設定ファイル
- `config.ps1` - 個人設定（gitignoreで除外）
- `config.example.ps1` - 設定サンプル
- `.gitignore` - Git除外設定

### ドキュメント
- `README.md` - このファイル
- `CLAUDE.md` - Claude Code 向けガイド
- `docs/architecture.md` - 設計の詳細と、その設計に至った経緯

## トラブルシューティング

### デバイスが切り替わらない

1. `3_test-switch.bat` を実行すると、設定パターンが実際にどのデバイスに一致したかが表示されます。`(no match)` と出ていればパターンが古くなっています
2. `2_list-audio-devices.bat` で現在のデバイス名を確認して `config.ps1` を修正
3. 名前の先頭に `4- ` のような番号が付いていたら、USB再接続でエンドポイントが再作成されています。`スピーカー (*デバイス名)` のようにワイルドカードで書き直してください

### 「スクリプトの実行が無効になっています」エラー

PowerShellの実行ポリシーを変更する必要があります：

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

または、ショートカットのリンク先を以下のように変更：

```
pwsh.exe -ExecutionPolicy Bypass -WindowStyle Hidden -File "E:\scripts\powershell\audio-device-switcher\switch-audio-device.ps1"
```

> **注意:** `pwsh.exe`（PowerShell 7）を `powershell.exe`（Windows PowerShell 5.1）に置き換えないでください。`config.ps1` はBOMなしUTF-8で保存されており、5.1 はこれをANSIとして誤読します。日本語のデバイス名が文字化けし、エラーも出ないまま切り替えが機能しなくなります。

### AudioDeviceCmdlets が見つからない

`install-module.ps1` を実行してモジュールをインストールしてください。

## カスタマイズ

### エラー通知を無効にする

`config.ps1` で設定：

```powershell
$ShowErrorNotification = $false
```

### デバイス名を部分一致で検索

`config.ps1` にそのままワイルドカードを書けます（複数一致した場合は最初の1件が使われます）：

```powershell
$DeviceA = "*Realtek*"
```

なお `*Realtek*` は `Realtek Digital Output (Realtek(R) Audio)` にも一致してしまうため、`スピーカー (*Realtek(R) Audio)` のように前後を固定するほうが安全です。

## システム要件

- Windows 10/11
- PowerShell 5.1 以降（Windows標準搭載）
- AudioDeviceCmdlets モジュール

## GitHub で公開する場合

このプロジェクトは個人の設定ファイルを分離しているため、GitHubで公開できます。

### 重要なポイント

- ✅ `config.ps1` は `.gitignore` で除外されているため、個人のデバイス名は公開されません
- ✅ `config.example.ps1` をサンプルとして提供
- ✅ ユーザーは `config.example.ps1` を `config.ps1` にコピーして設定

### 初回セットアップ（リポジトリクローン後）

```bash
# 1. リポジトリをクローン
git clone https://github.com/your-username/audio-device-switcher.git
cd audio-device-switcher

# 2. 設定ファイルを作成
copy config.example.ps1 config.ps1

# 3. config.ps1 を編集してデバイス名を設定
notepad config.ps1

# 4. モジュールをインストール
1_install-module.bat
```

## ライセンス

個人使用・改変自由です。ライセンス表記は不要です。

## 参考

- [AudioDeviceCmdlets](https://github.com/frgnca/AudioDeviceCmdlets) - PowerShellモジュール
