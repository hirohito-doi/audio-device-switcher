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

## トラブルシューティング

### デバイスが切り替わらない

1. `list-audio-devices.ps1` を実行して、デバイス名が完全に一致しているか確認
2. デバイス名は大文字・小文字、スペース、括弧なども完全に一致する必要があります

### 「スクリプトの実行が無効になっています」エラー

PowerShellの実行ポリシーを変更する必要があります：

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

または、ショートカットのリンク先を以下のように変更：

```
powershell.exe -ExecutionPolicy Bypass -WindowStyle Hidden -File "E:\scripts\powershell\switch-audio-device.ps1"
```

### AudioDeviceCmdlets が見つからない

`install-module.ps1` を実行してモジュールをインストールしてください。

## カスタマイズ

### エラー通知を無効にする

`config.ps1` で設定：

```powershell
$ShowErrorNotification = $false
```

### デバイス名を部分一致で検索

デバイス名が長すぎる場合、部分一致で検索できます：

```powershell
$targetDevice = Get-AudioDevice -List | Where-Object { $_.Name -like "*Realtek*" } | Select-Object -First 1
```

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

## 貢献

Issue や Pull Request は歓迎します！
