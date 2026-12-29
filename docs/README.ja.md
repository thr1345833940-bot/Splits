<div align="center">

<img src="media/icon.png" alt="Splits アイコン" width="104" height="104" />

# Splits

**1 台のウルトラワイドモニターを 2〜4 枚の独立した macOS 画面に。ケーブル 1 本で高リフレッシュレートなソフトウェア PbP を実現。**

<p>
  <a href="../README.md">English</a> ·
  <a href="README.zh-Hans.md">简体中文</a> ·
  <a href="README.zh-Hant.md">繁體中文</a> ·
  <strong>日本語</strong> ·
  <a href="README.pt.md">Português</a>
</p>

<p>
  <a href="https://thr1345833940-bot.github.io/Splits/?lang=ja"><strong>プロジェクトホームページ</strong></a> ·
  <a href="#主な機能">主な機能</a> ·
  <a href="#インストール">インストール</a> ·
  <a href="#仕組み">仕組み</a> ·
  <a href="#プライバシー">プライバシー</a> ·
  <a href="#クレジットとライセンス">クレジットとライセンス</a>
</p>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="media/hero-dark.png" />
  <source media="(prefers-color-scheme: light)" srcset="media/hero-light.png" />
  <img src="media/hero-dark.png" alt="Splits 設定画面" width="72%" />
</picture>

</div>

---

Splits は、外部ディスプレイ（34 インチ 3440×1440 ウルトラワイド等）を **2〜4 枚の独立したディスプレイ** として分割できる軽量な macOS メニューバーアプリです。各画面は独自のメニューバー、フルスクリーン操作スペース、Mission Control を持ち、2 本目のケーブルを使わずに高リフレッシュレートかつ自由な比率で PbP 環境を構築できます。

本リポジトリは [`YassineBenZriouil/Splits`](https://github.com/YassineBenZriouil/Splits)（元プロジェクト: [`eduardoworrel/telas`](https://github.com/eduardoworrel/telas)）をベースに、並行安全性・高リフレッシュレート/OLED 対応・確定適用フロー・分割ライン・壁紙機能・5 言語対応を強化したフォークです。

## 主な機能

### 画面分割と「プレビュー → 適用」ワークフロー
- **2〜4 分割**：左右分割・上下分割に対応（自動モードでは横向き／縦向きを自動判定）。
- **適用ボタンで一括反映**：境界線のドラッグ（1/2・1/3・1/4 にスナップ）、分割数、画質、分割ライン、壁紙を変更しても即座に再分割せず、**「適用」** をクリックしたタイミングで一度だけ反映します（**「元に戻す」** で破棄可能）。
- **柔軟なリフレッシュレート**：モニター標準（Alienware AW3423DWF で **165 Hz** 動作確認済み）のほか、**120 Hz / 100 Hz / 60 Hz / 30 Hz** を選択可能。
- **文字をくっきり (HiDPI)**：2 倍解像度レンダリングのオン／オフをモニターごとに設定可能。

### 分割ライン
- 分割した画面の境目にシンプルな区切り線を表示（映像の上、ポインタの下に描画されるためカーソルを遮りません）。
- **太さ（1〜12 px）**・**不透明度（5%〜100%）**・**カラー（ライト／ダーク）** を設定画面のプレビューで確認しながら調整可能。
- 分割ラインや壁紙のみの変更は **再分割なしで即座に反映** され、画面のちらつきやウィンドウ移動が発生しません。

### 壁紙設定
- **システム標準**：macOS の壁紙設定をそのまま維持します。
- **連結スパン**：1 枚の画像を物理モニター全体に合わせて自動トリミングし（EXIF 回転・HiDPI 対応）、任意の分割比率に合わせて継ぎ目なく各仮想画面へ配置します。
- **個別設定**：画面 1・画面 2・… ごとに異なる壁紙を指定できます。
- 選択画像は Application Support にキャッシュされるため、元ファイルを移動・削除しても設定が維持されます。

### 安定性とパフォーマンス
- **専用ポインタスレッド**：`CGEvent` タップを独立した `.userInteractive` スレッドで実行し、ディスプレイ座標をキャッシュすることで、他アプリのフリーズ時でもカーソルが止まりません。
- **バックグラウンド Accessibility 処理**：ウィンドウ巡回・フルスクリーン制御・クラッシュ復元スナップショットをバックグラウンド直列キューで処理。
- **最新フレーム統合**：高リフレッシュレート時にメインスレッドへフレームが滞留するのを防止。
- **操作の世代管理と即時キャンセル**：**`⌃⌥⌘J`** で進行中の分割・キャプチャ処理を即座に中断し、収録ストリームのリークを防ぎます。
- **切断の猶予時間設定**：30 秒／2 分／5 分／10 分から選択でき、スタンバイや OLED ピクセルリフレッシュによる一時切断に対応。
- **Swift 6 厳格並行チェック**：`-swift-version 6` でエラー 0・警告 0 でビルド。

### 5 言語対応 UI
macOS の言語設定に自動で追従し、**設定 → 動作 → 表示言語** から再起動なしで切り替え可能です：
- **日本語** · **English** · **简体中文** · **繁體中文** · **Português**

## インストール

### 動作要件
- macOS 14 Sonoma 以降（Apple Silicon + AW3423DWF 3440×1440 @ 165 Hz で実機検証済み）
- Xcode（`-swift-version 6` および SwiftUI マクロビルドのため推奨）

### ビルドとインストール

```sh
git clone https://github.com/thr1345833940-bot/Splits.git
cd Splits
./build.sh --install
```

- `./build.sh`：`build/Splits.app` をビルドのみ実行。
- `./build.sh --install`：ビルド後、起動中の旧プロセスを安全に終了して `/Applications` へインストール・起動。

### 必要な権限
初回起動時に 2 つの権限を許可し、**Splits を再起動** をクリックしてください：
1. **アクセシビリティ**：画面間のポインタ移動とウィンドウ配置。
2. **画面収録とシステムオーディオ録音**：Splits 自身が作成した仮想ディスプレイを物理モニターへ表示するため（上部の「画面収録とシステムオーディオ録音」で許可してください）。

### 推奨：ローカル固定署名で再ビルド時の権限リセットを防ぐ
ログインキーチェーンに **`Splits Local Signing`** というローカル自己署名証明書を作成しておくと、`build.sh` が自動で再利用し、再ビルド後も権限が維持されます（秘密鍵は手元のみに保管し、リポジトリには含めないでください）：

```sh
CERT_DIR="$HOME/.local/splits-signing"
mkdir -p "$CERT_DIR" && chmod 700 "$CERT_DIR"
cat > "$CERT_DIR/splits-sign.cnf" <<'EOF'
[req]
distinguished_name = dn
x509_extensions = ext
prompt = no
[dn]
CN = Splits Local Signing
[ext]
basicConstraints = critical,CA:false
keyUsage = critical,digitalSignature
extendedKeyUsage = critical,codeSigning
EOF
PASS="$(/usr/bin/openssl rand -hex 16)"
/usr/bin/openssl req -x509 -newkey rsa:2048 -nodes -days 3650 \
  -config "$CERT_DIR/splits-sign.cnf" -keyout "$CERT_DIR/splits.key" -out "$CERT_DIR/splits.crt"
/usr/bin/openssl pkcs12 -export -inkey "$CERT_DIR/splits.key" -in "$CERT_DIR/splits.crt" \
  -out "$CERT_DIR/splits.p12" -passout "pass:$PASS"
security import "$CERT_DIR/splits.p12" -k ~/Library/Keychains/login.keychain-db -P "$PASS" -T /usr/bin/codesign
rm -f "$CERT_DIR/splits.p12"
```

## 仕組み

1. **仮想ディスプレイ（`CGVirtualDisplay`）**：非公開 CoreGraphics API で分割サイズに合わせた仮想ディスプレイを生成します。
2. **ライブ映像表示（`ScreenCaptureKit`）**：各仮想ディスプレイを物理モニターの該当領域を覆う枠なしウィンドウへリアルタイム描画し、分割ラインを重ねます。
3. **ポインタ制御（`CGEvent` Tap）**：専用スレッドで境界越えのみをシームレスにワープし、領域内はネイティブ速度を維持します。
4. **ウィンドウ管理（`Accessibility`）**：分割・結合時にウィンドウ配置・最大化・フルスクリーン状態を復元します。

**緊急結合**：いつでも **`⌃⌥⌘J`** で全画面を即座に元へ戻せます。

## プライバシー

Splits に**ネットワーク通信コードは一切ありません**。画面画像の保存や送信は行わず、ログ（`~/Library/Logs/Splits/splits.log`）にもウィンドウタイトルや画面内容は記録されません。

## クレジットとライセンス

[MIT ライセンス](../LICENSE) のもとで公開されています。

- 原案・初期実装：[Eduardo Worrel (`eduardoworrel/telas`)](https://github.com/eduardoworrel/telas)
- 上流 Splits UI・レイアウト・ログ基盤：[Yassine Ben Zriouil (`YassineBenZriouil/Splits`)](https://github.com/YassineBenZriouil/Splits)
