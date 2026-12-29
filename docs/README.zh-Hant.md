<div align="center">

<img src="media/icon.png" alt="Splits 圖示" width="104" height="104" />

# Splits

**一台超寬螢幕，分割成 2–4 個獨立 macOS 螢幕。單線實現高更新率軟體 PbP。**

<p>
  <a href="../README.md">English</a> ·
  <a href="README.zh-Hans.md">简体中文</a> ·
  <strong>繁體中文</strong> ·
  <a href="README.ja.md">日本語</a> ·
  <a href="README.pt.md">Português</a>
</p>

<p>
  <a href="https://thr1345833940-bot.github.io/Splits/?lang=zh-Hant"><strong>專案主頁</strong></a> ·
  <a href="#核心功能">核心功能</a> ·
  <a href="#安裝與建置">安裝與建置</a> ·
  <a href="#運作原理">運作原理</a> ·
  <a href="#隱私說明">隱私說明</a> ·
  <a href="#致謝與授權">致謝與授權</a>
</p>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="media/hero-dark.png" />
  <source media="(prefers-color-scheme: light)" srcset="media/hero-light.png" />
  <img src="media/hero-dark.png" alt="Splits 設定視窗" width="72%" />
</picture>

</div>

---

Splits 是一款輕量級 macOS 選單列工具，可將外接顯示器（特別適合 34 吋 3440×1440 等超寬帶魚螢幕）分割為 **2 至 4 個真正的獨立螢幕**。每個分割螢幕都擁有獨立選單列、獨立全螢幕空間（Space）與獨立 Mission Control，無須雙線硬體 PbP 即可單線享有自由比例與高更新率。

本專案基於 [`YassineBenZriouil/Splits`](https://github.com/YassineBenZriouil/Splits)（上游源自 [`eduardoworrel/telas`](https://github.com/eduardoworrel/telas)）改進，強化了並發穩定性、高更新率與 OLED 體驗、草稿確認流程、分割線樣式、多螢幕桌布以及五語系支援。

## 核心功能

### 彈性分割與「預覽 → 確認套用」
- **2–4 個獨立螢幕**：支援左右並排或上下堆疊，自動模式會依橫向/直向智慧選擇。
- **拖曳預覽 + 確認再生效**：拖曳分割線（靠近 ½、⅓、¼ 自動吸附）、變更分割數、畫質、分割線或桌布時不會立刻反覆重排；調整完畢後點按 **確認套用** 一次生效（隨時可 **還原**）。
- **多段更新率**：可跟隨顯示器原生更新率（已於 Alienware AW3423DWF 實測 **165 Hz**），亦可指定 **120 Hz / 100 Hz / 60 Hz / 30 Hz**。
- **清晰文字 (HiDPI)**：可選 2 倍解析度算繪縮放，文字更銳利。

### 分割線樣式
- 在相鄰分割螢幕的接縫處繪製極簡分割線（位於畫面之上、自繪游標之下，跨螢幕不遮擋游標）。
- 可自訂 **寬度（1–12 px）**、**不透明度（5%–100%）** 與 **色調（淺色 / 深色）**，設定頁即時預覽。
- **免重排即時生效**：僅調整分割線或桌布時無須重建虛擬螢幕，畫面不閃爍、視窗不移動。

### 桌布設定
- **跟隨系統**：不更動 macOS 預設桌布。
- **橫跨分割**：選取單張圖片，自動依實體顯示器像素尺寸置中填滿（支援 EXIF 方向校正與 HiDPI），並依目前分割比例無縫裁切套用至各個虛擬螢幕。
- **個別設定**：為螢幕 1、螢幕 2、… 分別指定不同桌布。
- 選取的圖片會自動快取至 Application Support，原檔移動或刪除後仍可正常套用。

### 穩定性與並發架構
- **獨立游標路由執行緒**：`CGEvent` 事件攔截於獨立高優先權 RunLoop 執行緒運作並快取顯示器座標，主執行緒忙碌或第三方 App 卡頓也不會凍結游標。
- **背景無阻塞視窗整理**：輔助使用巡檢、全螢幕切換與當機復原快照全部移至背景序列佇列。
- **單槽最新畫面合併**：高更新率下不堆積主執行緒影格佇列，維持流暢無閃爍。
- **可取消操作代次**：按下 **`⌃⌥⌘J`** 緊急合併時立刻取消進行中的分割與擷取流程，不殘留擷取串流。
- **可調斷線寬限時間**：支援 30 秒 / 2 分鐘 / 5 分鐘 / 10 分鐘，對應待機重連或 OLED 像素更新週期。
- **Swift 6 嚴格並發**：以 `-swift-version 6` 零錯誤、零警告編譯通過。

### 多語言介面
預設跟隨 macOS 系統語言，亦可於 **設定 → 行為 → 介面語言** 即時切換：
- **繁體中文** · **简体中文** · **日本語** · **English** · **Português**

## 安裝與建置

### 系統需求
- macOS 14 Sonoma 或以上（Apple Silicon + AW3423DWF 3440×1440 @ 165 Hz 實測通過）
- Xcode（建議安裝，提供完整 SwiftUI 巨集編譯外掛以支援 `-swift-version 6`）

### 編譯並安裝

```sh
git clone https://github.com/thr1345833940-bot/Splits.git
cd Splits
./build.sh --install
```

- `./build.sh`：僅建置 `build/Splits.app`，不安裝不啟動。
- `./build.sh --install`：建置、平滑結束舊執行個體、覆蓋安裝至 `/Applications` 並啟動。

### 系統權限
首次啟動會顯示權限引導視窗，完成授權後點按 **重新開啟 Splits**：
1. **輔助使用**：負責跨分割螢幕路由游標與整理視窗。
2. **螢幕錄製與系統音訊錄製**：負責將虛擬螢幕畫面即時顯示在實體顯示器上（請於上方「螢幕錄製與系統音訊錄製」清單開啟）。

### 建議：建立本機固定簽章，重建免重新授權
於登入鑰匙圈建立名為 **`Splits Local Signing`** 的本機自簽憑證後，`build.sh` 會自動沿用該簽章身分，後續重編覆蓋安裝即可保留系統權限（私鑰僅留本機，勿提交至版本庫）：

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

## 運作原理

1. **虛擬顯示器（`CGVirtualDisplay`）**：透過 macOS 私有 CoreGraphics API 依比例建立獨立虛擬螢幕。
2. **即時投射（`ScreenCaptureKit`）**：即時擷取各虛擬螢幕畫面並顯示在實體顯示器對應區域的無邊框視窗上，並依設定疊加分割線圖層。
3. **游標路由（`CGEvent` Tap）**：於獨立執行緒追蹤滑鼠事件，同區域原生速度移動、跨邊界無縫銜接。
4. **視窗搬移（`Accessibility`）**：分割/合併時保留視窗位置、滿版狀態與全螢幕 App。

**緊急復原**：隨時按下 **`⌃⌥⌘J`** 即可立即合併所有螢幕。

## 隱私說明

Splits **不含任何網路程式碼**，不會儲存或傳送任何螢幕畫面。日誌僅存於本機 `~/Library/Logs/Splits/splits.log`，絕不記錄視窗標題或螢幕內容。

## 致謝與授權

採用 [MIT 授權條款](../LICENSE)。

- 核心概念與初代實作：[Eduardo Worrel (`eduardoworrel/telas`)](https://github.com/eduardoworrel/telas)
- 上游 Splits 架構、設定介面與日誌系統：[Yassine Ben Zriouil (`YassineBenZriouil/Splits`)](https://github.com/YassineBenZriouil/Splits)
