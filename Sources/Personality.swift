import AppKit
import SwiftUI

// Splits' voice and its living menu bar icon.
// Voice: short, dry, friendly. Clarity first; the wit lives in status lines, empty states and help
// text, never in the labels you scan for.
// Languages: English, Portuguese, Simplified Chinese, Traditional Chinese and Japanese via L(...).

enum Voice {
    // MARK: Status (menu header, settings action row)
    static var joined: String {
        L("Joined. One big screen.",
          "Juntos. Um monitor só.",
          "已合并，恢复单屏显示。",
          "已合併，恢復單螢幕顯示。",
          "結合済み。1 枚の画面に戻りました。")
    }
    static var adjusting: String {
        L("Drawing the line…",
          "Traçando a linha…",
          "正在切分屏幕…",
          "正在分割螢幕…",
          "画面を分割しています…")
    }
    static func split(_ n: Int) -> String {
        L("Split into \(n). No bezels were harmed.",
          "Dividido em \(n). Nenhuma borda foi ferida.",
          "已拆分为 \(n) 块独立屏幕。",
          "已分割為 \(n) 個獨立螢幕。",
          "\(n) 枚の独立した画面に分割しました。")
    }

    // MARK: Menu
    static var screensToSplit: String {
        L("Screens to split", "Monitores a dividir", "要拆分的显示器", "要分割的顯示器", "分割するディスプレイ")
    }
    static var splitScreens: String {
        L("Split screens", "Dividir monitores", "拆分屏幕", "分割螢幕", "画面を分割")
    }
    static var joinScreens: String {
        L("Join screens (⌃⌥⌘J)", "Juntar monitores (⌃⌥⌘J)", "合并屏幕 (⌃⌥⌘J)", "合併螢幕 (⌃⌥⌘J)", "画面を結合 (⌃⌥⌘J)")
    }
    static var identifyScreens: String {
        L("Identify screens", "Identificar monitores", "识别屏幕编号", "識別螢幕編號", "画面番号を表示")
    }
    static var splitAutomatically: String {
        L("Split automatically", "Dividir automaticamente", "自动拆分", "自動分割", "自動で分割")
    }
    static var openAtLogin: String {
        L("Open at login", "Abrir ao iniciar sessão", "登录时打开", "登入時開啟", "ログイン時に開く")
    }
    static var settings: String {
        L("Settings…", "Ajustes…", "设置…", "設定…", "設定…")
    }
    static var permissions: String {
        L("Permissions…", "Permissões…", "权限…", "權限…", "権限…")
    }
    static var quit: String {
        L("Quit Splits", "Sair do Splits", "退出 Splits", "結束 Splits", "Splits を終了")
    }
    static var portrait: String {
        L("portrait", "vertical", "竖屏", "直向", "縦向き")
    }
    static var landscape: String {
        L("landscape", "horizontal", "横屏", "橫向", "横向き")
    }
    static func displayFallback(_ id: CGDirectDisplayID) -> String {
        L("Display \(id)", "Monitor \(id)", "显示器 \(id)", "顯示器 \(id)", "ディスプレイ \(id)")
    }

    // MARK: Errors (shown in #ff3b30 in settings, plain in the menu)
    /// Menu line for an error. No emoji: the menu stays monochrome.
    static func menuError(_ e: String) -> String {
        L("Snag: \(e)", "Ops: \(e)", "异常：\(e)", "異常：\(e)", "エラー：\(e)")
    }
    static var virtualDisplayMissing: String {
        L("The virtual screen never showed up. Try again.",
          "O monitor virtual não apareceu. Tente de novo.",
          "虚拟屏幕未就绪，请重试。",
          "虛擬螢幕未就緒，請再試一次。",
          "仮想ディスプレイが認識されませんでした。もう一度お試しください。")
    }
    static var virtualDisplayTerminated: String {
        L("macOS closed a virtual screen unexpectedly. Everything was joined to stay safe.",
          "O macOS encerrou um monitor virtual inesperadamente. Tudo foi juntado por segurança.",
          "macOS 意外关闭了虚拟屏幕，已自动合并以保证窗口安全。",
          "macOS 意外關閉了虛擬螢幕，已自動合併以確保視窗安全。",
          "macOS により仮想ディスプレイが予期せず終了されたため、安全のため結合しました。")
    }
    static var mouseUnavailable: String {
        L("Couldn't take the pointer. Check Accessibility.",
          "Não consegui o cursor. Confira a Acessibilidade.",
          "无法接管指针，请检查“辅助功能”权限。",
          "無法接管游標，請檢查「輔助使用」權限。",
          "ポインタを制御できませんでした。「アクセシビリティ」権限を確認してください。")
    }
    static var loginItemNeedsApproval: String {
        L("macOS wants a yes: System Settings → General → Login Items.",
          "O macOS quer um sim: Ajustes do Sistema → Geral → Itens de Início.",
          "需要在“系统设置 → 通用 → 登录项与扩展”中允许。",
          "需要在「系統設定 → 一般 → 登入項目與延伸功能」中允許。",
          "「システム設定 → 一般 → ログイン項目と機能拡張」で許可してください。")
    }

    // MARK: Onboarding
    static var onboardingTitle: String {
        L("Two permissions, then I'm out of your way",
          "Duas permissões e eu saio do caminho",
          "授予两项权限即可开始使用",
          "授予兩項權限即可開始使用",
          "2 つの権限を許可すれば準備完了です")
    }
    static var accessibility: String {
        L("Accessibility", "Acessibilidade", "辅助功能", "輔助使用", "アクセシビリティ")
    }
    static var accessibilityDetail: String {
        L("Walks the pointer between screens and tidies windows.",
          "Leva o cursor entre os monitores e arruma as janelas.",
          "用于在各块分屏之间路由指针并整理窗口位置。",
          "用於在各個分割螢幕之間路由游標並整理視窗位置。",
          "分割した画面間のポインタ移動とウィンドウ配置に使用します。")
    }
    static var screenRecording: String {
        L("Screen Recording", "Gravação de Tela", "录屏与系统录音", "螢幕錄製與系統音訊錄製", "画面収録とシステムオーディオ録音")
    }
    static var screenRecordingDetail: String {
        L("Splits records only its own virtual screens, to show them on your monitor. No picture is saved or sent. macOS shows a recording indicator while split; join and it's gone.",
          "O Splits grava só os próprios monitores virtuais, para mostrá-los no seu monitor. Nenhuma imagem é salva nem enviada. O macOS mostra um indicador de gravação enquanto está dividido; junte e ele some.",
          "Splits 仅捕获自身创建的虚拟屏幕并实时显示到物理显示器上，不会保存或上传任何画面。分屏时 macOS 会显示录屏指示灯，合并后即消失。",
          "Splits 僅擷取自身建立的虛擬螢幕並即時顯示在實體顯示器上，不會儲存或傳送任何畫面。分割期間 macOS 會顯示錄製指示燈，合併後即消失。",
          "Splits は自身が作成した仮想ディスプレイのみをキャプチャし、物理モニターにリアルタイム表示します。画像の保存や送信は一切行いません。分割中は macOS の収録インジケータが表示されますが、結合すると消えます。")
    }
    static var notInList: String {
        L("Not in the list? Drag Splits.app in, or use the + button.",
          "Não está na lista? Arraste o Splits.app ou use o botão +.",
          "列表里找不到？请将 Splits.app 拖入列表，或点击 + 按钮手动添加。",
          "清單中找不到？請將 Splits.app 拖入清單，或點按 + 按鈕手動加入。",
          "一覧に見当たらない場合は、Splits.app をドラッグするか「+」ボタンで追加してください。")
    }
    static var reopenHint: String {
        L("Switched them on? macOS only believes it after a restart.",
          "Ativou? O macOS só acredita depois de reabrir.",
          "已开启开关？macOS 需要重新打开应用后权限才会生效。",
          "已開啟開關？macOS 需要重新開啟應用程式後權限才會生效。",
          "オンにしたら、権限を反映させるためアプリを再起動してください。")
    }
    static var allow: String { L("Allow", "Permitir", "前往授权", "前往授權", "許可する") }
    static var done: String { L("Done", "Pronto", "完成", "完成", "完了") }
    static var reopen: String { L("Reopen Splits", "Reabrir o Splits", "重新打开 Splits", "重新開啟 Splits", "Splits を再起動") }

    // MARK: Settings: sidebar and panes
    static var monitors: String { L("Monitors", "Monitores", "显示器", "顯示器", "ディスプレイ") }
    static var behaviour: String { L("Behaviour", "Comportamento", "行为", "行為", "動作") }
    static var about: String { L("About", "Sobre", "关于", "關於", "このアプリについて") }
    static var settingsTitle: String { L("Splits Settings", "Ajustes do Splits", "Splits 设置", "Splits 設定", "Splits 設定") }

    static var monitorsSubtitle: String {
        L("Pick a monitor, adjust the layout, then click Apply to take effect.",
          "Escolha um monitor, ajuste o layout e clique em Aplicar para valer.",
          "选择显示器并调整布局，点击“确认应用”后生效。",
          "選擇顯示器並調整版面，點按「確認套用」後生效。",
          "ディスプレイを選んでレイアウトを調整し、「適用」をクリックすると反映されます。")
    }
    static var emptyTitle: String {
        L("No external monitor", "Nenhum monitor externo", "未检测到外接显示器", "未偵測到外接顯示器", "外部ディスプレイが見つかりません")
    }
    static var emptyBody: String {
        L("Plug one in. I'll wait.",
          "Conecte um. Eu espero.",
          "连接一台外接显示器后，这里会自动显示。",
          "連接一台外接顯示器後，這裡會自動顯示。",
          "外部ディスプレイを接続するとここに表示されます。")
    }
    static var splitBadge: String { L("Split", "Dividido", "已拆分", "已分割", "分割中") }
    static var joinedBadge: String { L("Joined", "Junto", "未拆分", "未分割", "未分割") }
    static var pendingBadge: String { L("Pending", "Pendente", "待确认", "待確認", "未適用") }
    static var portraitTitle: String { L("Portrait", "Vertical", "竖屏", "直向", "縦向き") }
    static var landscapeTitle: String { L("Landscape", "Horizontal", "横屏", "橫向", "横向き") }
    static var dragHint: String {
        L("Drag a divider. It snaps to halves, thirds and quarters.",
          "Arraste um divisor. Ele encaixa em metades, terços e quartos.",
          "拖动分割线可调整比例，靠近 1/2、1/3、1/4 时自动吸附。",
          "拖曳分割線可調整比例，靠近 1/2、1/3、1/4 時會自動吸附。",
          "境界線をドラッグして比率を調整できます（1/2・1/3・1/4 にスナップ）。")
    }
    static var pendingHint: String {
        L("Unapplied changes. Click Apply to update your screens.",
          "Alterações pendentes. Clique em Aplicar para atualizar os monitores.",
          "当前为待应用预览，点击“确认应用”后生效。",
          "目前為待套用預覽，點按「確認套用」後生效。",
          "未適用の変更があります。「適用」をクリックすると反映されます。")
    }
    static var applyChanges: String { L("Apply", "Aplicar", "确认应用", "確認套用", "適用") }
    static var discardChanges: String { L("Revert", "Reverter", "撤销", "還原", "元に戻す") }
    static var layout: String { L("Layout", "Layout", "布局", "版面配置", "レイアウト") }
    static var direction: String { L("Direction", "Direção", "方向", "方向", "分割方向") }
    static var auto: String { L("Auto", "Auto", "自动", "自動", "自動") }
    static var sideBySide: String { L("Side by side", "Lado a lado", "左右并排", "左右並排", "左右") }
    static var stacked: String { L("Stacked", "Empilhado", "上下堆叠", "上下堆疊", "上下") }
    static var screens: String { L("Screens", "Monitores", "分屏数", "分割數", "分割数") }
    static var sizes: String { L("Sizes", "Tamanhos", "比例", "比例", "比率") }
    static var resetToEqual: String { L("Reset to equal", "Igualar", "恢复均分", "恢復均分", "均等に戻す") }
    static var autoSplitHelp: String {
        L("Split it the moment it's plugged in, or when Splits opens.",
          "Divide assim que conectar ou quando o Splits abrir.",
          "在显示器接入或 Splits 启动时自动拆分该显示器。",
          "在顯示器接入或 Splits 啟動時自動分割此顯示器。",
          "ディスプレイ接続時や Splits 起動時に自動で分割します。")
    }
    static var quality: String { L("Quality", "Qualidade", "画质", "畫質", "画質") }
    static var sharpText: String { L("Sharp text", "Texto nítido", "清晰文本 (HiDPI)", "清晰文字 (HiDPI)", "文字をくっきり (HiDPI)") }
    static var sharpTextHelp: String {
        L("Renders at 2x. Crisper text, same space, a bit more GPU.",
          "Renderiza em 2x. Texto mais nítido, mesmo espaço, um pouco mais de GPU.",
          "按 2 倍分辨率渲染后缩放显示：文字更细腻，空间不变，但会增加 GPU 与内存开销。",
          "以 2 倍解析度算繪後縮放顯示：文字更細膩、空間不變，但會增加 GPU 與記憶體負擔。",
          "2 倍解像度で描画して縮小表示します。文字が鮮明になりますが GPU とメモリ使用量が増えます。")
    }
    static var refreshRate: String { L("Refresh rate", "Taxa de atualização", "刷新率", "更新率", "リフレッシュレート") }
    static func monitorRate(_ hz: Int) -> String {
        L("Monitor (\(hz) Hz)", "Monitor (\(hz) Hz)", "显示器原生 (\(hz) Hz)", "顯示器原生 (\(hz) Hz)", "標準 (\(hz) Hz)")
    }
    static var splitNow: String { L("Split now", "Dividir agora", "立即拆分", "立即分割", "今すぐ分割") }
    static var join: String { L("Join screens", "Juntar monitores", "合并屏幕", "合併螢幕", "画面を結合") }
    static var identify: String { L("Identify", "Identificar", "识别编号", "識別編號", "番号を表示") }
    static var nothingSelected: String {
        L("Nothing to split yet. Turn on Split automatically for a monitor.",
          "Nada para dividir ainda. Ative Dividir automaticamente em um monitor.",
          "尚未选择要拆分的显示器，请先为某台显示器开启“自动拆分”。",
          "尚未選擇要分割的顯示器，請先為某台顯示器開啟「自動分割」。",
          "分割対象のディスプレイが未選択です。「自動で分割」をオンにしてください。")
    }
    static var divider: String { L("Divider", "Divisor", "分割线", "分割線", "境界線") }
    static var dividerCardTitle: String { L("Divider line", "Linha divisória", "分屏分割线", "分割線樣式", "分割ライン") }
    static var showDivider: String { L("Show divider", "Mostrar linha", "显示分割线", "顯示分割線", "分割ラインを表示") }
    static var showDividerHelp: String {
        L("Draw a subtle line between split parts. Updates live without re-splitting.",
          "Desenha uma linha sutil entre as partes. Atualiza na hora sem redividir.",
          "在相邻分屏接缝处绘制分割线，应用后即时生效且无需重新分屏。",
          "在相鄰分割螢幕的接縫處繪製分割線，套用後即時生效且無須重新分割。",
          "分割された画面の境目にラインを表示します。再分割なしで即座に反映されます。")
    }
    static var dividerWidth: String { L("Width", "Largura", "宽度", "寬度", "太さ") }
    static var dividerOpacity: String { L("Opacity", "Opacidade", "透明度", "不透明度", "不透明度") }
    static var dividerTone: String { L("Tone", "Cor", "色调", "色調", "カラー") }
    static var dividerLight: String { L("Light", "Clara", "浅色", "淺色", "ライト") }
    static var dividerDark: String { L("Dark", "Escura", "深色", "深色", "ダーク") }

    static var wallpaper: String { L("Wallpaper", "Papel de parede", "壁纸", "桌布", "壁紙") }
    static var wallpaperMode: String { L("Mode", "Modo", "模式", "模式", "モード") }
    static var wallpaperModeHelp: String {
        L("Span crops one image seamlessly across every part; Individual sets a separate image per screen.",
          "Estender recorta uma imagem entre todas as partes; Individual define uma imagem por monitor.",
          "“横跨分屏”将一张壁纸无缝裁切铺满各块分屏；“单独设置”可为每块屏幕分别指定壁纸。",
          "「橫跨分割」會將一張桌布無縫裁切鋪滿各個螢幕；「個別設定」可為每個螢幕分別指定桌布。",
          "「連結スパン」は 1 枚の画像を全画面に継ぎ目なく配置し、「個別設定」は画面ごとに壁紙を指定できます。")
    }
    static var wallpaperSystem: String { L("System", "Sistema", "跟随系统", "跟隨系統", "システム標準") }
    static var wallpaperSpan: String { L("Span", "Estender", "横跨分屏", "橫跨分割", "連結スパン") }
    static var wallpaperIndividual: String { L("Individual", "Individual", "单独设置", "個別設定", "個別設定") }
    static var wallpaperImage: String { L("Image", "Imagem", "壁纸图片", "桌布圖片", "壁紙画像") }
    static func wallpaperPart(_ n: Int) -> String {
        L("Screen \(n)", "Monitor \(n)", "屏幕 \(n)", "螢幕 \(n)", "画面 \(n)")
    }
    static var chooseImage: String { L("Choose…", "Escolher…", "选择图片…", "選擇圖片…", "画像を選択…") }
    static var clearImage: String { L("Clear", "Limpar", "清除", "清除", "クリア") }
    static var noImageSelected: String { L("No image selected", "Nenhuma imagem", "未选择图片", "未選擇圖片", "画像未選択") }

    static var behaviourSubtitle: String {
        L("What Splits does when you're not looking.",
          "O que o Splits faz quando você não está olhando.",
          "自动行为、断连策略与界面语言设置。",
          "自動行為、斷線寬限與介面語言設定。",
          "自動分割・再接続の待機時間・表示言語の設定。")
    }
    static var splitOnConnect: String { L("Split on connect", "Dividir ao conectar", "连接时自动拆分", "連接時自動分割", "接続時に自動分割") }
    static var splitOnConnectHelp: String {
        L("Split your chosen monitors as soon as they're plugged in.",
          "Divide os monitores escolhidos assim que forem conectados.",
          "已选中的显示器在接入或唤醒后自动拆分。",
          "已選取的顯示器在接入或喚醒後自動分割。",
          "選択したディスプレイが接続またはスリープ復帰したときに自動で分割します。")
    }
    static var openAtLoginHelp: String {
        L("Be in the menu bar before you need it.",
          "Estar na barra de menus antes de você precisar.",
          "开机登录时自动在菜单栏就绪。",
          "開機登入時自動在選單列待命。",
          "ログイン時に自動で起動しメニューバーに常駐します。")
    }
    static var reconnectGrace: String { L("Disconnect grace", "Tolerância de desconexão", "断连宽限时长", "斷線寬限時間", "切断の猶予時間") }
    static var reconnectGraceHelp: String {
        L("How long to keep parts when a split monitor briefly drops offline (standby or OLED pixel refresh).",
          "Quanto tempo manter as partes quando o monitor sai do ar brevemente (repouso ou atualização de pixels OLED).",
          "分屏中的显示器短暂离线（如待机或 OLED 像素刷新）时保留分屏的等待时间。",
          "分割中的顯示器短暫離線（如待機或 OLED 像素更新）時保留分割的等待時間。",
          "スタンバイや OLED ピクセルリフレッシュ等で一時的にオフラインになっても分割を維持する時間です。")
    }
    static func seconds(_ n: Int) -> String { L("\(n) s", "\(n) s", "\(n) 秒", "\(n) 秒", "\(n) 秒") }
    static func minutes(_ n: Int) -> String { L("\(n) min", "\(n) min", "\(n) 分钟", "\(n) 分鐘", "\(n) 分") }
    static var language: String { L("Language", "Idioma", "界面语言", "介面語言", "表示言語") }
    static var languageHelp: String {
        L("Follows macOS by default. Changes apply right away.",
          "Segue o macOS por padrão. Vale na hora.",
          "默认跟随 macOS 系统语言，切换后立即生效。",
          "預設跟隨 macOS 系統語言，切換後立即生效。",
          "既定では macOS の言語設定に従います。切り替えると即座に反映されます。")
    }
    static var languageSystem: String { L("System", "Sistema", "跟随系统", "跟隨系統", "システム") }
    static var emergencyJoin: String { L("Emergency join", "Junção de emergência", "紧急合并", "緊急合併", "緊急結合") }
    static var emergencyJoinHelp: String {
        L("Joins everything at once, even if the pointer wanders off.",
          "Junta tudo de uma vez, mesmo se o cursor sumir.",
          "随时一键合并所有屏幕，即使指针跑偏也能立刻恢复。",
          "隨時一鍵合併所有螢幕，即使游標跑偏也能立刻復原。",
          "ポインタを見失っても、すべての分割を即座に解除して元の画面に戻します。")
    }
    static var recordingTitle: String { L("About the recording indicator", "Sobre o indicador de gravação", "关于录屏指示灯", "關於螢幕錄製指示燈", "画面収録インジケータについて") }
    static var recordingWhy: String {
        L("macOS doesn't draw virtual screens anywhere, so Splits records each one and plays it back on your monitor. That's the whole trick, and it's why macOS shows its recording indicator.",
          "O macOS não desenha monitores virtuais em lugar nenhum, então o Splits grava cada um e o reproduz no seu monitor. É todo o truque, e é por isso que o macOS mostra o indicador de gravação.",
          "macOS 不会直接显示虚拟屏幕，因此 Splits 通过捕获每个虚拟屏幕并实时投射到你的物理显示器来实现分屏。这也是菜单栏会出现录屏指示灯的原因。",
          "macOS 不會直接繪製虛擬螢幕，因此 Splits 會擷取每個虛擬螢幕並即時顯示在實體顯示器上。這也是選單列出現螢幕錄製指示燈的原因。",
          "macOS は仮想ディスプレイを直接描画しないため、Splits は各仮想画面をキャプチャして物理モニターに表示しています。メニューバーの収録インジケータはこの仕組みによるものです。")
    }
    static var recordingWhat: String {
        L("Only Splits' own virtual screens. Never your other displays, never audio.",
          "Só os monitores virtuais do Splits. Nunca seus outros monitores, nunca áudio.",
          "仅捕获 Splits 自己创建的虚拟屏幕，不捕获其他显示器，也不采集音频。",
          "僅擷取 Splits 自行建立的虛擬螢幕，不擷取其他顯示器，也不錄製音訊。",
          "Splits が作成した仮想ディスプレイのみ。他の画面や音声は一切収録しません。")
    }
    static var recordingNot: String {
        L("No saved images, no network. Splits has no network code at all, and each frame goes straight to your monitor and is gone.",
          "Nenhuma imagem salva, nenhuma rede. O Splits não tem nenhum código de rede, e cada quadro vai direto para o seu monitor e some.",
          "不保存画面、不联网。Splits 不包含任何网络代码，每一帧直接送显后即释放。",
          "不儲存畫面、不連網。Splits 不含任何網路程式碼，每一格畫面送出顯示後即釋放。",
          "画像の保存や通信は行いません。ネットワークコードは一切なく、フレームは表示後すぐに破棄されます。")
    }
    static var recordingWhen: String {
        L("Only while a monitor is split. Join and the indicator goes with it.",
          "Só enquanto um monitor está dividido. Junte e o indicador vai junto.",
          "仅在分屏期间显示，合并屏幕后立即消失。",
          "僅在分割期間顯示，合併螢幕後立即消失。",
          "画面を分割している間のみ表示され、結合すると消えます。")
    }
    static var recordingPrompt: String {
        L("Now and then macOS asks if Splits may keep recording. Choose Allow, or the screens go dark.",
          "De vez em quando o macOS pergunta se o Splits pode continuar gravando. Escolha Permitir, ou os monitores apagam.",
          "macOS 偶尔会弹窗确认是否允许继续录屏，请选择“允许”，否则分屏画面会变黑。",
          "macOS 偶爾會跳出視窗確認是否允許繼續錄製，請選擇「允許」，否則分割畫面會變黑。",
          "macOS が継続許可を確認するダイアログを時折表示します。「許可」を選ばないと分割画面が暗くなります。")
    }
    static var recordingWhatLabel: String { L("What's captured", "O que é capturado", "捕获范围", "擷取範圍", "対象") }
    static var recordingNotLabel: String { L("What isn't", "O que não é", "绝不涉及", "絕不涉及", "対象外") }
    static var recordingWhenLabel: String { L("When it shows", "Quando aparece", "显示时机", "顯示時機", "表示タイミング") }
    static var recordingPromptLabel: String { L("The occasional prompt", "O aviso ocasional", "系统周期提示", "系統定期提示", "定期確認ダイアログ") }
    static var displaySettings: String { L("Display Settings", "Ajustes de Tela", "显示器设置", "顯示器設定", "ディスプレイ設定") }
    static var displaySettingsNote: String {
        L("macOS can't split a real monitor, so it stays listed in System Settings → Displays. It's the canvas the screens are painted on. Splits keeps every window and the pointer off it.",
          "O macOS não divide um monitor real, então ele continua em Ajustes do Sistema → Monitores. É a tela onde os monitores são pintados. O Splits mantém as janelas e o cursor fora dele.",
          "macOS 无法原生拆分物理显示器，因此物理显示器仍会出现在“系统设置 → 显示器”中，作为承载分屏画面的底布。Splits 会让所有窗口和指针停留在虚拟分屏内。",
          "macOS 無法原生分割實體顯示器，因此實體顯示器仍會出現在「系統設定 → 顯示器」中作為承載畫面的底布。Splits 會讓所有視窗與游標停留在虛擬螢幕內。",
          "macOS は物理モニター自体を分割できないため、「システム設定 → ディスプレイ」には物理モニターも残ります。Splits はウィンドウとポインタを仮想画面内に保ちます。")
    }

    // MARK: Log
    static var log: String { L("Log", "Registro", "日志", "日誌", "ログ") }
    static var logSubtitle: String {
        L("What Splits did, and where it tripped. Copy it into a bug report.",
          "O que o Splits fez e onde tropeçou. Copie para um relato de bug.",
          "记录每次拆分、合并与异常详情，方便排查问题。",
          "記錄每次分割、合併與異常詳情，方便排查問題。",
          "分割・結合・エラーの履歴を記録します。不具合報告にそのままコピーできます。")
    }
    static var logAll: String { L("All", "Tudo", "全部", "全部", "すべて") }
    static var logProblems: String { L("Problems", "Problemas", "仅异常", "僅異常", "エラーのみ") }
    static var copyLog: String { L("Copy log", "Copiar registro", "复制日志", "複製日誌", "ログをコピー") }
    static var copyProblems: String { L("Copy problems", "Copiar problemas", "复制异常", "複製異常", "問題のみコピー") }
    static var showInFinder: String { L("Show in Finder", "Mostrar no Finder", "在访达中显示", "在 Finder 中顯示", "Finder で表示") }
    static var clearLog: String { L("Clear", "Limpar", "清空", "清除", "消去") }
    static var copied: String { L("Copied", "Copiado", "已复制", "已複製", "コピー済み") }
    static func logCount(_ lines: Int, _ problems: Int) -> String {
        L("\(lines) lines · \(problems) \(problems == 1 ? "problem" : "problems")",
          "\(lines) linhas · \(problems) \(problems == 1 ? "problema" : "problemas")",
          "\(lines) 条记录 · \(problems) 条异常",
          "\(lines) 筆記錄 · \(problems) 筆異常",
          "\(lines) 件 · 問題 \(problems) 件")
    }
    static var logEmptyTitle: String { L("Nothing to report", "Nada a relatar", "暂无日志", "尚無日誌", "ログはありません") }
    static var logEmptyBody: String {
        L("Quiet in here. The good kind of quiet.", "Silêncio por aqui. Do tipo bom.", "一切风平浪静。", "目前一切正常。", "記録されたイベントはまだありません。")
    }
    static var noProblemsTitle: String { L("No problems", "Nenhum problema", "没有异常", "沒有異常", "問題なし") }
    static var noProblemsBody: String {
        L("Not a single snag. Enjoy it while it lasts.", "Nenhum tropeço. Aproveite enquanto dura.", "目前没有任何警告或错误。", "目前沒有任何警告或錯誤。", "警告やエラーは記録されていません。")
    }
    static var logPrivacy: String {
        L("No window titles, nothing from your screens. Just what Splits did and when. Kept in ~/Library/Logs/Splits.",
          "Nenhum título de janela, nada dos seus monitores. Só o que o Splits fez e quando. Guardado em ~/Library/Logs/Splits.",
          "不含窗口标题和任何屏幕内容，仅记录操作与耗时。文件位于 ~/Library/Logs/Splits。",
          "不含視窗標題與任何螢幕內容，僅記錄操作與耗時。檔案位於 ~/Library/Logs/Splits。",
          "ウィンドウタイトルや画面内容は含まれません。ログは ~/Library/Logs/Splits に保存されます。")
    }
    /// Menu item shown when errors were logged that the user hasn't seen yet. Copies the problem report.
    static var somethingWentWrong: String {
        L("Something went wrong — Copy log",
          "Algo deu errado — Copiar registro",
          "出现异常 — 复制日志",
          "發生異常 — 複製日誌",
          "エラーが発生しました — ログをコピー")
    }
    static var openLog: String { L("Open log…", "Abrir registro…", "打开日志…", "開啟日誌…", "ログを開く…") }
    static func captureStopped(_ reason: String) -> String {
        L("macOS stopped showing a screen: \(reason)",
          "O macOS parou de mostrar um monitor: \(reason)",
          "macOS 停止了某块分屏的画面捕获：\(reason)",
          "macOS 停止了某個分割螢幕的畫面擷取：\(reason)",
          "macOS により画面キャプチャが停止されました：\(reason)")
    }

    static var aboutSubtitle: String {
        L("One monitor, several screens. No new hardware.",
          "Um monitor, vários monitores. Sem hardware novo.",
          "一台显示器，拆成多块独立屏幕。",
          "一台顯示器，分割成多個獨立螢幕。",
          "1 台のモニターを、複数の独立した画面に。")
    }
    static var version: String { L("Version", "Versão", "版本", "版本", "バージョン") }
    static var madeBy: String { L("Made by", "Feito por", "作者", "作者", "クレジット") }
    static var on: String { L("On", "Sim", "开", "開", "オン") }
    static var off: String { L("Off", "Não", "关", "關", "オフ") }
}

// MARK: - Living menu bar icon

/// What the menu bar icon shows.
enum MenuBarIconState: Equatable {
    case joined
    case busy(sideBySide: Bool)
    case split(parts: Int, sideBySide: Bool)
}

/// Monochrome template glyph for the menu bar: a monitor outline, with its dividers when split.
/// While busy, a divider draws itself in, on a ~1 s loop. Static under Reduce Motion.
struct MenuBarIcon: View {
    let state: MenuBarIconState
    @StateObject private var ticker = IconTicker()

    var body: some View {
        Image(nsImage: MenuBarIcon.image(state, phase: ticker.phase))
            .onAppear { ticker.run(Self.animates(state)) }
            .onChange(of: state) { _, s in ticker.run(Self.animates(s)) }
    }

    private static func animates(_ s: MenuBarIconState) -> Bool {
        if case .busy = s { return !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }
        return false
    }

    /// Draws the glyph (18×18 pt, template). `phase` 0…1 drives the busy divider.
    static func image(_ state: MenuBarIconState, phase: Double = 1) -> NSImage {
        let img = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
            NSColor.black.setStroke()
            NSColor.black.setFill()
            let screen = NSRect(x: 1.75, y: 3.75, width: 14.5, height: 10.5)
            let outline = NSBezierPath(roundedRect: screen, xRadius: 2, yRadius: 2)
            outline.lineWidth = 1.5
            outline.stroke()

            func divider(at f: Double, sideBySide: Bool, length: Double = 1) {
                let p = NSBezierPath()
                p.lineWidth = 1.5
                p.lineCapStyle = .round
                if sideBySide {
                    let x = screen.minX + screen.width * f
                    let top = screen.maxY - 2, bottom = screen.minY + 2
                    p.move(to: NSPoint(x: x, y: top))
                    p.line(to: NSPoint(x: x, y: top - (top - bottom) * length))
                } else {
                    let y = screen.maxY - screen.height * f
                    let left = screen.minX + 2, right = screen.maxX - 2
                    p.move(to: NSPoint(x: left, y: y))
                    p.line(to: NSPoint(x: left + (right - left) * length, y: y))
                }
                p.stroke()
            }

            switch state {
            case .joined:
                break
            case let .busy(sideBySide):
                // The line draws in, holds, and starts over.
                let grow = min(1, max(0, phase / 0.7))
                if grow > 0.02 { divider(at: 0.5, sideBySide: sideBySide, length: grow) }
            case let .split(parts, sideBySide):
                let n = max(2, min(4, parts))
                for i in 1..<n { divider(at: Double(i) / Double(n), sideBySide: sideBySide) }
            }
            NSBezierPath(roundedRect: NSRect(x: 6, y: 1, width: 6, height: 1.5), xRadius: 0.75, yRadius: 0.75).fill()   // stand
            return true
        }
        img.isTemplate = true   // the menu bar tints it for light, dark and highlighted states
        return img
    }
}

/// Drives the busy animation: ~30 fps phase 0…1 over one second, only while running.
@MainActor
final class IconTicker: ObservableObject {
    @Published var phase: Double = 1
    private var timer: Timer?
    private var start = Date()

    func run(_ on: Bool) {
        timer?.invalidate()
        timer = nil
        guard on else { phase = 1; return }
        start = Date()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                self.phase = Date().timeIntervalSince(self.start).truncatingRemainder(dividingBy: 1)
            }
        }
    }
}
