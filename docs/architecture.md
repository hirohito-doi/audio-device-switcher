# アーキテクチャ

## 全体構成

```
ユーザー操作
    │
    ├─ デスクトップショートカット ─┐
    ├─ switch-audio.bat ──────────┤
    │                             ↓
    │                    switch-audio-device.ps1   （サイレント / MessageBox）
    ├─ 3_test-switch.bat ──────>  test-switch.ps1        （詳細表示 / コンソール）
    ├─ 2_list-audio-devices.bat > list-audio-devices.ps1 （一覧表示 / コンソール）
    │                             │
    │                             ↓
    │                        common.ps1  ← config.ps1（個人設定）
    │                             │
    │                             ↓
    │                    AudioDeviceCmdlets モジュール
    │                             │
    │                             ↓
    │                    Windows Core Audio API
    │
    ├─ 1_install-module.bat ───>  install-module.ps1
    └─ 4_create-shortcut.bat ──>  create-desktop-shortcut.ps1
```

## レイヤー分離

`common.ps1` に**ロジックだけ**、各スクリプトに**表示だけ**を置く。

`common.ps1` の関数は失敗時に必ず `throw` し、`Write-Host` も MessageBox も出さない。理由は、同じ処理を2種類の文脈で使うため:

- `switch-audio-device.ps1` は `-WindowStyle Hidden` で起動されるためコンソールが無く、MessageBox でしかエラーを伝えられない
- `test-switch.ps1` はコンソールで動くため、MessageBox はむしろ邪魔

ロジック側が表示手段を決め打ちすると、どちらかで破綻する。

## common.ps1 の関数

| 関数 | 責務 |
|---|---|
| `Import-SwitcherConfig` | `config.ps1` を読み、設定オブジェクトを返す。無ければ throw |
| `Assert-AudioModule` | AudioDeviceCmdlets を import。未インストールなら throw |
| `Find-PlaybackDevice` | パターンに一致する再生デバイスを1件返す（無ければ `$null`） |
| `Get-SwitchPlan` | **切り替え先を決めるだけ**。何も変更しない |
| `Invoke-SwitchPlan` | 計画を適用する。対象が `$null` なら throw |

### なぜ Get-SwitchPlan と Invoke-SwitchPlan を分けているか

`test-switch.ps1` が「これから何をするか」を実行前に表示できるようにするため。計画（現在のデバイス・切替方向・対象）を値として取り出せるので、表示とロジックが二重実装にならない。

### Import-SwitcherConfig のスコープ

`config.ps1` は関数の**内側**で dot-source している。これにより `$DeviceA` / `$DeviceB` が関数スコープに閉じ、呼び出し側の変数を汚染しない。関数はそれらを読んで `[pscustomobject]` に詰め替えて返す。

## 切り替えロジック

```
現在のデバイスが A に一致  ->  B へ
現在のデバイスが B に一致  ->  A へ
どちらにも一致しない       ->  A へ
```

3番目の分岐があるため、HDMI など第三のデバイスが選ばれている状態からでも必ず既知の状態（A）に復帰できる。

## デバイス名の照合方式

### 背景となった不具合（2026-08-22 修正）

`config.ps1` に完全一致の名前を書き、`-eq` で照合していた。ある時点から Razer ヘッドセットへの切り替えだけが `Device not found` で失敗するようになった。

調査の結果、デバイスは無効化されておらず、**名前が変わっていた**:

```
config.ps1: スピーカー (Razer BlackShark V2 Pro)
実際:       スピーカー (4- Razer BlackShark V2 Pro)
```

レジストリ `HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render` を確認すると、同一ヘッドセットのエンドポイントが4つ登録されていた:

| エンドポイント | DeviceState |
|---|---|
| `{0f099de2...}` | 4 (Not Present) |
| `{394f7930...}` | 4 (Not Present) |
| `{7e32f656...}` | **1 (Active)** |
| `{d359183e...}` | 4 (Not Present) |

Windows は USB デバイスの再接続やドライバ再インストールのたびに新しいオーディオエンドポイントを作る。古いものは `DeviceState=4`（Not Present）として残り続け、同名デバイスが複数存在することになるため、Windows が表示名の先頭に `4- ` のようなインスタンス番号を付けて区別する。

このとき当時のロジックは:

- 現在の名前が A にも B にも一致しない → 3番目の分岐で A（Realtek）へ切り替わる **← 動く**
- A から B へ戻ろうとすると B が見つからない **← 失敗**

という片道通行になっていた。

### 採用した解決策

照合を `-like` に変更し、`config.ps1` にワイルドカードを書けるようにした。

```powershell
$DeviceB = "スピーカー (*Razer BlackShark V2 Pro)"
```

`*` が `4- ` を吸収するので、番号が `5- ` に変わっても追従する。

前後を固定する書き方（`スピーカー (*...)`）を推奨しているのは、`*Realtek*` のような緩いパターンだと `Realtek Digital Output (Realtek(R) Audio)` のような別デバイスにも一致してしまうため。

### 検討して採用しなかった案

| 案 | 却下理由 |
|---|---|
| デバイスIDで指定 | エンドポイント再作成時にIDも変わるため、同じ問題が再発する |
| 名前を実測値に書き直すだけ | 次に USB を挿し直すと再発する（対症療法） |
| 古いエンドポイントをレジストリから削除 | 破壊的操作であり、Windows が再作成するため恒久的でない |

### Playback フィルタ

`Get-AudioDevice -List` は再生デバイスと録音デバイスの両方を返す。`Find-PlaybackDevice` は `Type -eq 'Playback'` で絞っている。ヘッドセットは再生・録音の両方に同名系のエントリを持つため、絞らないとマイク側を出力先として選ぶ事故が起きうる。

## 文字エンコーディングの制約

`config.ps1` は日本語のデバイス名を含み、**BOMなし UTF-8** で保存されている。

- `pwsh.exe`（PowerShell 7）: BOMなし UTF-8 を正しく読む → **現状の全 `.bat` はこちら**
- `powershell.exe`（Windows PowerShell 5.1）: BOMなし UTF-8 を ANSI と誤認する

5.1 に切り替えると日本語デバイス名が文字化けし、パターンが一致せず**エラーも出ないまま切り替えが機能しなくなる**。ランチャの実行ファイルを変更してはいけない。

`create-desktop-shortcut.ps1` が作るショートカットも `pwsh.exe` を指している。

## 設定ファイルの分離

`config.ps1` は `.gitignore` 対象。個人のデバイス名を含むため、リポジトリを公開しても漏れない。利用者は `config.example.ps1` をコピーして使う。

`Import-SwitcherConfig` は `$DeviceA` / `$DeviceB` が空でないことを検証し、`$ShowErrorNotification` が未設定の場合は `$true`（エラーを表示する）を既定とする。設定の書き忘れで障害が見えなくなるのを防ぐため。

## テスト方針

自動テストは無い。オーディオデバイスの構成は実機依存であり、モックしても意味のある検証にならないため。

代わりに `test-switch.ps1` が手動確認の役割を持つ。特に **「各パターンが実際にどのデバイスに一致したか」** を切り替え前に表示するので、上記のような名前ズレを一目で発見できる。
