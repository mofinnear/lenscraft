import AppKit
import CoreImage
import Foundation
import PDFKit
import SwiftUI
import UniformTypeIdentifiers

let LENSCRAFT_VERSION = "1.3.1"

let SUPPORTED_IMAGE_EXTS: Set<String> = [
    // Standard & Modern Web
    "png", "jpg", "jpeg", "jpe", "webp", "gif", "heic", "heif", "heics", "avif", "jxl", "jp2", "j2k",
    // System & Classic
    "tiff", "tif", "bmp", "ico", "icns", "svg", "tga", "pbm", "pgm", "ppm", "pnm", "pict", "pct", "sgi",
    // Design & HDR
    "psd", "exr", "hdr",
    // Camera RAW (Apple ImageIO native)
    "dng", "cr2", "cr3", "nef", "arw", "orf", "rw2", "raf", "pef", "srw", "raw",
]

let SUPPORTED_PDF_EXTS: Set<String> = ["pdf"]
let SUPPORTED_ALL_EXTS: Set<String> = SUPPORTED_IMAGE_EXTS.union(SUPPORTED_PDF_EXTS)

// MARK: - Localization (Auto / EN / 简体中文 / 繁體中文 / 日本語 / 한국어)

enum ViewerLang: String, CaseIterable, Identifiable {
    case auto = "auto", en = "en", zhHans = "zh-Hans", zhHant = "zh-Hant", ja = "ja", ko = "ko"
    var id: String { rawValue }
    var label: String {
        switch self {
        case .auto: return "Auto / 自动"
        case .en: return "English"
        case .zhHans: return "简体中文"
        case .zhHant: return "繁體中文"
        case .ja: return "日本語"
        case .ko: return "한국어"
        }
    }
    var resolved: ViewerLang {
        if self != .auto { return self }
        let p = Locale.preferredLanguages.first?.lowercased() ?? "en"
        if p.hasPrefix("zh-hant") || p.hasPrefix("zh-tw") || p.hasPrefix("zh-hk") { return .zhHant }
        if p.hasPrefix("zh") { return .zhHans }
        if p.hasPrefix("ja") { return .ja }
        if p.hasPrefix("ko") { return .ko }
        return .en
    }
}

struct L {
    let lang: ViewerLang
    private var r: ViewerLang { lang.resolved }
    func t(_ k: String) -> String {
        let m: [ViewerLang: [String: String]] = [
            .en: [
                "drop_hint": "Drop an image or folder here, or press ⌘O to open",
                "drop_sub": "Scroll wheel to zoom · Drag to pan · ← / → to browse folder · Double-click for 1:1",
                "open_btn": "Open Image / Folder…",
                "fit": "Fit",
                "actual": "1:1",
                "rotate_l": "Rotate Left (L)",
                "rotate_r": "Rotate Right (R)",
                "flip_h": "Flip Horizontal (H)",
                "checker": "Transparency Grid (T)",
                "filmstrip": "Filmstrip (B)",
                "copy": "Copy Image (⌘C)",
                "reveal": "Reveal in Finder",
                "trash": "Move to Trash (⌘⌫)",
                "prev": "Previous (←)",
                "next": "Next (→)",
                "copied_toast": "Copied image to clipboard",
                "trashed_toast": "Moved to Trash",
                "loading_wait_toast": "Loading image, please wait",
                "settings": "Preferences (⌘,)",
                "pref_title": "Controls & Zoom Rules",
                "pref_wheel_mode": "Mouse Wheel Behavior",
                "wheel_zoom": "Scroll to Zoom directly",
                "wheel_ctrl_zoom": "Hold Ctrl + Scroll to Zoom (Scroll to Pan)",
                "wheel_cmd_zoom": "Hold ⌘ + Scroll to Zoom (Scroll to Pan)",
                "wheel_switch": "Scroll to Switch Images (Ctrl + Scroll to Zoom)",
                "pref_zoom_speed": "Zoom Sensitivity / Step",
                "pref_invert_zoom": "Invert Zoom Direction",
                "pref_dbl_click": "Double-Click Canvas",
                "dbl_fit_100": "Toggle Fit ↔ 1:1 Actual Size",
                "dbl_fullscreen": "Toggle Full Screen",
                "pref_reset": "Reset Defaults",
                "pref_done": "Done",
            ],
            .zhHans: [
                "drop_hint": "拖入任意图片或文件夹，或按 ⌘O 打开",
                "drop_sub": "滚轮直接缩放 · 左键拖拽平移 · ← / → 秒切同目录上下张 · 双击切换 1:1 原图",
                "open_btn": "打开图片 / 文件夹…",
                "fit": "适应窗口",
                "actual": "1:1 原图",
                "rotate_l": "左旋 90° (L)",
                "rotate_r": "右旋 90° (R)",
                "flip_h": "水平翻转 (H)",
                "checker": "透明棋盘格 (T)",
                "filmstrip": "底部缩略图条 (B)",
                "copy": "复制图片 (⌘C)",
                "reveal": "在访达中显示",
                "trash": "移入废纸篓 (⌘⌫)",
                "prev": "上一张 (←)",
                "next": "下一张 (→)",
                "copied_toast": "已复制图片到剪贴板",
                "trashed_toast": "已移入废纸篓",
                "loading_wait_toast": "正在加载图片，请稍候",
                "settings": "交互与滚轮设置 (⌘,)",
                "pref_title": "交互与缩放规则设置",
                "pref_wheel_mode": "鼠标滚轮行为",
                "wheel_zoom": "直接滚轮缩放",
                "wheel_ctrl_zoom": "按住 Ctrl + 滚轮缩放（普通滚轮上下滚动）",
                "wheel_cmd_zoom": "按住 ⌘ + 滚轮缩放（普通滚轮上下滚动）",
                "wheel_switch": "滚轮切换上下张（按住 Ctrl + 滚轮缩放）",
                "pref_zoom_speed": "缩放步长 / 灵敏度",
                "pref_invert_zoom": "反转滚轮缩放方向",
                "pref_dbl_click": "双击画布行为",
                "dbl_fit_100": "切换「适应窗口 ↔ 1:1 原图」",
                "dbl_fullscreen": "切换全屏模式",
                "pref_reset": "恢复默认",
                "pref_done": "完成",
            ],
            .zhHant: [
                "drop_hint": "拖入圖片或資料夾，或按 ⌘O 開啟",
                "drop_sub": "滾輪直接縮放 · 左鍵拖曳平移 · ← / → 切換同目錄上下張 · 雙擊 1:1 原圖",
                "open_btn": "開啟圖片 / 資料夾…",
                "fit": "適應視窗",
                "actual": "1:1 原圖",
                "rotate_l": "左旋 90° (L)",
                "rotate_r": "右旋 90° (R)",
                "flip_h": "水平翻轉 (H)",
                "checker": "透明棋盤格 (T)",
                "filmstrip": "底部縮圖列 (B)",
                "copy": "複製圖片 (⌘C)",
                "reveal": "在 Finder 顯示",
                "trash": "移至垃圾桶 (⌘⌫)",
                "prev": "上一張 (←)",
                "next": "下一張 (→)",
                "copied_toast": "已複製圖片",
                "trashed_toast": "已移至垃圾桶",
                "loading_wait_toast": "正在載入圖片，請稍候",
                "settings": "互動與滾輪設定 (⌘,)",
                "pref_title": "互動與縮放規則設定",
                "pref_wheel_mode": "滑鼠滾輪行為",
                "wheel_zoom": "直接滾輪縮放",
                "wheel_ctrl_zoom": "按住 Ctrl + 滾輪縮放（一般滾輪上下捲動）",
                "wheel_cmd_zoom": "按住 ⌘ + 滾輪縮放（一般滾輪上下捲動）",
                "wheel_switch": "滾輪切換上下張（按住 Ctrl + 滾輪縮放）",
                "pref_zoom_speed": "縮放步長 / 靈敏度",
                "pref_invert_zoom": "反轉滾輪縮放方向",
                "pref_dbl_click": "雙擊畫布行為",
                "dbl_fit_100": "切換「適應視窗 ↔ 1:1 原圖」",
                "dbl_fullscreen": "切換全螢幕",
                "pref_reset": "恢復預設",
                "pref_done": "完成",
            ],
            .ja: [
                "drop_hint": "画像またはフォルダをドロップ、または ⌘O で開く",
                "drop_sub": "ホイールで拡大縮小 · ドラッグで移動 · ← / → でフォルダ内切替 · ダブルクリックで 1:1",
                "open_btn": "画像 / フォルダを開く…",
                "fit": "全体表示",
                "actual": "1:1",
                "rotate_l": "左回転 (L)",
                "rotate_r": "右回転 (R)",
                "flip_h": "左右反転 (H)",
                "checker": "透過グリッド (T)",
                "filmstrip": "サムネイルバー (B)",
                "copy": "画像をコピー (⌘C)",
                "reveal": "Finder で表示",
                "trash": "ゴミ箱へ移動 (⌘⌫)",
                "prev": "前へ (←)",
                "next": "次へ (→)",
                "copied_toast": "クリップボードにコピーしました",
                "trashed_toast": "ゴミ箱へ移動しました",
                "loading_wait_toast": "画像を読み込み中です。しばらくお待ちください",
                "settings": "操作・ズーム設定 (⌘,)",
                "pref_title": "ホイール＆ズーム設定",
                "pref_wheel_mode": "マウスホイールの動作",
                "wheel_zoom": "ホイールで直接ズーム",
                "wheel_ctrl_zoom": "Ctrl + ホイールでズーム（通常は上下移動）",
                "wheel_cmd_zoom": "⌘ + ホイールでズーム（通常は上下移動）",
                "wheel_switch": "ホイールで画像切替（Ctrl + ホイールでズーム）",
                "pref_zoom_speed": "ズーム感度 / ステップ",
                "pref_invert_zoom": "ズーム方向を反転",
                "pref_dbl_click": "ダブルクリック動作",
                "dbl_fit_100": "全体表示 ↔ 1:1 原寸を切替",
                "dbl_fullscreen": "フルスクリーンを切替",
                "pref_reset": "デフォルトに戻す",
                "pref_done": "完了",
            ],
            .ko: [
                "drop_hint": "이미지나 폴더를 끌어다 놓거나 ⌘O로 열기",
                "drop_sub": "휠로 확대/축소 · 드래그로 이동 · ← / → 로 폴더 탐색 · 더블클릭 1:1",
                "open_btn": "이미지 / 폴더 열기…",
                "fit": "창에 맞춤",
                "actual": "1:1 원본",
                "rotate_l": "왼쪽 회전 (L)",
                "rotate_r": "오른쪽 회전 (R)",
                "flip_h": "좌우 반전 (H)",
                "checker": "투명 격자 (T)",
                "filmstrip": "썸네일 바 (B)",
                "copy": "이미지 복사 (⌘C)",
                "reveal": "Finder에서 보기",
                "trash": "휴지통으로 이동 (⌘⌫)",
                "prev": "이전 (←)",
                "next": "다음 (→)",
                "copied_toast": "클립보드에 복사됨",
                "trashed_toast": "휴지통으로 이동됨",
                "loading_wait_toast": "이미지를 불러오는 중입니다. 잠시만 기다려 주세요",
                "settings": "휠 및 확대/축소 설정 (⌘,)",
                "pref_title": "조작 및 확대/축소 규칙",
                "pref_wheel_mode": "마우스 휠 동작",
                "wheel_zoom": "휠로 바로 확대/축소",
                "wheel_ctrl_zoom": "Ctrl + 휠로 확대/축소 (일반 휠은 상하 이동)",
                "wheel_cmd_zoom": "⌘ + 휠로 확대/축소 (일반 휠은 상하 이동)",
                "wheel_switch": "휠로 이전/다음 이미지 (Ctrl + 휠 확대/축소)",
                "pref_zoom_speed": "확대/축소 감도 / 단계",
                "pref_invert_zoom": "확대/축소 방향 반전",
                "pref_dbl_click": "더블클릭 동작",
                "dbl_fit_100": "창에 맞춤 ↔ 1:1 원본 전환",
                "dbl_fullscreen": "전체 화면 전환",
                "pref_reset": "기본값 복원",
                "pref_done": "완료",
            ],
        ]
        return m[r]?[k] ?? m[.en]?[k] ?? k
    }
}

// MARK: - User Interaction Preferences

enum ScrollWheelMode: String, CaseIterable, Identifiable {
    case zoomDirectly = "zoomDirectly"
    case ctrlToZoom = "ctrlToZoom"
    case cmdToZoom = "cmdToZoom"
    case switchImages = "switchImages"
    var id: String { rawValue }
    var l10nKey: String {
        switch self {
        case .zoomDirectly: return "wheel_zoom"
        case .ctrlToZoom: return "wheel_ctrl_zoom"
        case .cmdToZoom: return "wheel_cmd_zoom"
        case .switchImages: return "wheel_switch"
        }
    }
}

enum DoubleClickMode: String, CaseIterable, Identifiable {
    case toggleFitActual = "toggleFitActual"
    case toggleFullscreen = "toggleFullscreen"
    var id: String { rawValue }
    var l10nKey: String {
        switch self {
        case .toggleFitActual: return "dbl_fit_100"
        case .toggleFullscreen: return "dbl_fullscreen"
        }
    }
}

// MARK: - Viewer State & Fast Folder Scanner

@MainActor
final class ViewerModel: ObservableObject {
    static let shared = ViewerModel()

    @Published var folderImages: [URL] = []
    @Published var currentIndex: Int = 0
    @Published var currentImage: NSImage?
    @Published var currentPDF: PDFDocument?
    @Published var pdfPageIndex: Int = 0
    @Published var pdfPageCount: Int = 0
    @Published var pixelSize: CGSize = .zero
    @Published var fileSizeBytes: Int64 = 0

    // Viewport transform state
    @Published var zoom: CGFloat = 1.0
    @Published var isFitMode: Bool = true
    @Published var panOffset: CGSize = .zero
    @Published var rotationDegrees: Int = 0
    @Published var flippedH: Bool = false
    @Published var showCheckerboard: Bool = false
    @Published var showFilmstrip: Bool = true
    @Published var showPreferences: Bool = false
    @Published var toastMessage: String?
    @Published var loadErrorMessage: String?
    @Published var displayedURL: URL?
    @Published var isLoadingCurrent: Bool = false

    private final class GenerationTracker: @unchecked Sendable {
        private let lock = NSLock()
        private var value: Int = 0

        func set(_ newValue: Int) {
            lock.lock()
            value = newValue
            lock.unlock()
        }

        func isCurrent(_ gen: Int) -> Bool {
            lock.lock()
            defer { lock.unlock() }
            return value == gen
        }
    }

    nonisolated private static let decodeQueue = DispatchQueue(label: "io.github.mofinnear.lenscraft.decode", qos: .userInitiated)
    nonisolated private static let maxDecodeLongEdge = 8192
    nonisolated private static let maxDecodeTotalPixels: Int64 = 64_000_000
    nonisolated private static let safeDownsampleMaxPixelSize = 6144
    nonisolated private static let maxPDFCopyLongEdge: CGFloat = 4096.0

    private var toastID = UUID()
    private var loadGeneration: Int = 0
    private var folderGeneration: Int = 0
    private let generationTracker = GenerationTracker()
    private var prefetchTask: Task<Void, Never>?
    private var failedThumbURLs: Set<URL> = []
    weak var activePDFView: InteractivePDFView?

    // User-customizable wheel & zoom rules (persisted in UserDefaults)
    @Published var scrollWheelMode: ScrollWheelMode {
        didSet { UserDefaults.standard.set(scrollWheelMode.rawValue, forKey: "lenscraft.wheelMode") }
    }
    @Published var zoomSensitivity: Double {
        didSet { UserDefaults.standard.set(zoomSensitivity, forKey: "lenscraft.zoomSensitivity") }
    }
    @Published var invertZoomDirection: Bool {
        didSet { UserDefaults.standard.set(invertZoomDirection, forKey: "lenscraft.invertZoom") }
    }
    @Published var doubleClickMode: DoubleClickMode {
        didSet { UserDefaults.standard.set(doubleClickMode.rawValue, forKey: "lenscraft.doubleClickMode") }
    }

    @Published var language: ViewerLang {
        didSet { UserDefaults.standard.set(language.rawValue, forKey: "lenscraft.lang") }
    }

    // Lightweight thumbnail cache for filmstrip
    @Published var thumbnails: [URL: NSImage] = [:]

    var loc: L { L(lang: language) }

    var currentURL: URL? {
        guard currentIndex >= 0 && currentIndex < folderImages.count else { return nil }
        return folderImages[currentIndex]
    }

    init() {
        let saved = UserDefaults.standard.string(forKey: "lenscraft.lang") ?? "auto"
        self.language = ViewerLang(rawValue: saved) ?? .auto

        let savedWheel = UserDefaults.standard.string(forKey: "lenscraft.wheelMode") ?? ScrollWheelMode.zoomDirectly.rawValue
        self.scrollWheelMode = ScrollWheelMode(rawValue: savedWheel) ?? .zoomDirectly

        let savedSpeed = UserDefaults.standard.object(forKey: "lenscraft.zoomSensitivity") as? Double
        self.zoomSensitivity = savedSpeed ?? 0.55

        self.invertZoomDirection = UserDefaults.standard.bool(forKey: "lenscraft.invertZoom")

        let savedDbl = UserDefaults.standard.string(forKey: "lenscraft.doubleClickMode") ?? DoubleClickMode.toggleFitActual.rawValue
        self.doubleClickMode = DoubleClickMode(rawValue: savedDbl) ?? .toggleFitActual
    }

    func resetPreferences() {
        scrollWheelMode = .zoomDirectly
        zoomSensitivity = 0.55
        invertZoomDirection = false
        doubleClickMode = .toggleFitActual
    }

    /// Button step factor derived from user zoomSensitivity (gentle ~10% by default).
    var buttonZoomInFactor: CGFloat { 1.0 + CGFloat(0.18 * zoomSensitivity) }
    var buttonZoomOutFactor: CGFloat { 1.0 / buttonZoomInFactor }

    func open(url: URL, sync: Bool = false) {
        let resolvedURL = url.resolvingSymlinksInPath().standardizedFileURL
        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: resolvedURL.path, isDirectory: &isDir) else { return }

        folderGeneration += 1
        prefetchTask?.cancel()
        thumbnails.removeAll()
        failedThumbURLs.removeAll()

        let folder: URL = isDir.boolValue ? resolvedURL : resolvedURL.deletingLastPathComponent()
        let images = scanImages(in: folder)
        self.folderImages = images

        if isDir.boolValue {
            self.currentIndex = 0
        } else if let idx = images.firstIndex(where: { $0.resolvingSymlinksInPath().standardizedFileURL == resolvedURL }) {
            self.currentIndex = idx
        } else {
            // Keep sibling images intact while inserting the explicitly requested file
            self.folderImages.insert(resolvedURL, at: 0)
            self.currentIndex = 0
        }
        loadCurrentImage(sync: sync)
    }

    func scanImages(in folder: URL) -> [URL] {
        let items: [URL]
        do {
            items = try FileManager.default.contentsOfDirectory(
                at: folder,
                includingPropertiesForKeys: [.isRegularFileKey, .isDirectoryKey],
                options: [.skipsHiddenFiles]
            )
        } catch {
            showToast("无法读取文件夹：\(error.localizedDescription)")
            return []
        }
        return items
            .filter { url in
                let vals = try? url.resourceValues(forKeys: [.isRegularFileKey, .isDirectoryKey])
                if vals?.isDirectory == true { return false }
                return SUPPORTED_ALL_EXTS.contains(url.pathExtension.lowercased())
            }
            .sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
    }

    var isFileSelected: Bool { currentURL != nil }
    var isViewingPDF: Bool { currentPDF != nil }
    var hasLoadedContent: Bool { currentImage != nil || currentPDF != nil }
    var canDeleteCurrent: Bool { currentURL != nil && !isLoadingCurrent && displayedURL == currentURL }
    var canCopyCurrent: Bool { hasLoadedContent && !isLoadingCurrent && displayedURL == currentURL }

    func loadCurrentImage(sync: Bool = false) {
        loadGeneration += 1
        let gen = loadGeneration
        generationTracker.set(gen)

        guard let url = currentURL else {
            currentImage = nil
            currentPDF = nil
            displayedURL = nil
            loadErrorMessage = nil
            isLoadingCurrent = false
            pdfPageIndex = 0
            pdfPageCount = 0
            pixelSize = .zero
            fileSizeBytes = 0
            return
        }

        let attrs = try? FileManager.default.attributesOfItem(atPath: url.path)
        fileSizeBytes = (attrs?[.size] as? Int64) ?? 0
        loadErrorMessage = nil
        currentImage = nil
        currentPDF = nil
        displayedURL = nil

        // Reset viewport smoothly for new file
        isFitMode = true
        zoom = 1.0
        panOffset = .zero
        rotationDegrees = 0
        flippedH = false

        let ext = url.pathExtension.lowercased()
        let isPDFExt = SUPPORTED_PDF_EXTS.contains(ext)

        if sync {
            isLoadingCurrent = false
            applyDecodedResult(url: url, isPDFExt: isPDFExt, result: Self.decodeFile(url: url, isPDFExt: isPDFExt))
            prefetchThumbnailsAround(index: currentIndex)
            return
        }

        isLoadingCurrent = true
        let tracker = generationTracker
        Self.decodeQueue.async { [weak self] in
            guard tracker.isCurrent(gen) else { return }
            let result = Self.decodeFile(url: url, isPDFExt: isPDFExt)
            guard tracker.isCurrent(gen) else { return }
            DispatchQueue.main.async {
                guard let self = self, self.loadGeneration == gen else { return }
                self.isLoadingCurrent = false
                self.applyDecodedResult(url: url, isPDFExt: isPDFExt, result: result)
                self.prefetchThumbnailsAround(index: self.currentIndex)
            }
        }
    }

    private enum DecodedFileResult: @unchecked Sendable {
        case pdf(PDFDocument)
        case image(NSImage, CGSize)
        case error(String)
    }

    private func applyDecodedResult(url: URL, isPDFExt: Bool, result: DecodedFileResult) {
        displayedURL = url
        switch result {
        case .pdf(let pdf):
            currentImage = nil
            currentPDF = pdf
            pdfPageCount = pdf.pageCount
            pdfPageIndex = 0
            loadErrorMessage = nil
            if let page = pdf.page(at: 0) {
                let b = page.bounds(for: .mediaBox)
                pixelSize = CGSize(width: b.width, height: b.height)
            } else {
                pixelSize = .zero
            }
        case .image(let img, let sz):
            currentPDF = nil
            pdfPageCount = 0
            pdfPageIndex = 0
            currentImage = img
            pixelSize = sz
            loadErrorMessage = nil
        case .error(let msg):
            currentImage = nil
            currentPDF = nil
            pdfPageCount = 0
            pdfPageIndex = 0
            pixelSize = .zero
            loadErrorMessage = msg
        }
    }

    nonisolated private static func decodeFile(url: URL, isPDFExt: Bool) -> DecodedFileResult {
        if isPDFExt {
            guard let pdf = PDFDocument(url: url) else {
                return .error("无法打开 PDF 文档")
            }
            if pdf.isLocked {
                return .error("该 PDF 文档已加密，无法预览")
            }
            if pdf.pageCount == 0 {
                return .error("该 PDF 文档没有任何页面")
            }
            return .pdf(pdf)
        }
        if let decoded = decodeImage(url: url) {
            return .image(decoded.0, decoded.1)
        }
        guard let img = NSImage(contentsOf: url), let sz = imagePixelSize(for: img) else {
            return .error("不支持的图片格式或文件已损坏")
        }
        return .image(img, sz)
    }

    nonisolated private static func imagePixelSize(for img: NSImage) -> CGSize? {
        if let rep = img.representations.first, rep.pixelsWide > 0 && rep.pixelsHigh > 0 {
            return CGSize(width: rep.pixelsWide, height: rep.pixelsHigh)
        }
        if img.size.width > 0 && img.size.height > 0 {
            return img.size
        }
        return nil
    }

    nonisolated private static func decodeImage(url: URL) -> (NSImage, CGSize)? {
        let ext = url.pathExtension.lowercased()
        // Let NSImage handle SVG/ICNS/GIF directly (preserves vector/multi-rep)
        if ["svg", "icns", "gif"].contains(ext) {
            guard let img = NSImage(contentsOf: url), let sz = imagePixelSize(for: img) else { return nil }
            return (img, sz)
        }
        guard let src = CGImageSourceCreateWithURL(url as CFURL, nil) else {
            return nil
        }
        // Pre-read pixel dimensions and downsample oversized images before decoding full bitmap
        let props = CGImageSourceCopyPropertiesAtIndex(src, 0, nil) as? [CFString: Any]
        let rawW = (props?[kCGImagePropertyPixelWidth] as? NSNumber)?.intValue ?? 0
        let rawH = (props?[kCGImagePropertyPixelHeight] as? NSNumber)?.intValue ?? 0
        let maxDim = max(rawW, rawH)
        let totalPixels = Int64(rawW) * Int64(rawH)
        if maxDim > maxDecodeLongEdge || totalPixels > maxDecodeTotalPixels {
            let thumbOpts: [CFString: Any] = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: safeDownsampleMaxPixelSize,
                kCGImageSourceShouldCacheImmediately: true,
            ]
            if let thumb = CGImageSourceCreateThumbnailAtIndex(src, 0, thumbOpts as CFDictionary) {
                let sz = CGSize(width: thumb.width, height: thumb.height)
                return (NSImage(cgImage: thumb, size: sz), sz)
            }
            // Never fall back to full-size decode for oversized images (prevents OOM).
            return nil
        }

        guard let cg = CGImageSourceCreateImageAtIndex(src, 0, nil) else {
            return nil
        }
        // Apply EXIF Orientation so portrait phone photos & RAW files display upright
        let orientation = (props?[kCGImagePropertyOrientation] as? Int32) ?? 1
        if orientation != 1 {
            let ci = CIImage(cgImage: cg).oriented(forExifOrientation: orientation)
            let ciCtx = CIContext(options: nil)
            if let upright = ciCtx.createCGImage(ci, from: ci.extent) {
                let sz = CGSize(width: upright.width, height: upright.height)
                return (NSImage(cgImage: upright, size: sz), sz)
            }
        }
        let sz = CGSize(width: cg.width, height: cg.height)
        return (NSImage(cgImage: cg, size: sz), sz)
    }

    func prefetchThumbnailsAround(index: Int) {
        guard !folderImages.isEmpty else { return }
        prefetchTask?.cancel()

        // Evict distant thumbnails to keep memory bounded in huge folders
        if thumbnails.count > 120 {
            let keepLo = max(0, index - 60)
            let keepHi = min(folderImages.count - 1, index + 60)
            let keepSet = Set(folderImages[keepLo...keepHi])
            thumbnails = thumbnails.filter { keepSet.contains($0.key) }
        }

        let lo = max(0, index - 12)
        let hi = min(folderImages.count - 1, index + 12)
        let targets = Array(folderImages[lo...hi]).filter { thumbnails[$0] == nil && !failedThumbURLs.contains($0) }
        if targets.isEmpty { return }

        let gen = folderGeneration
        prefetchTask = Task.detached(priority: .utility) {
            var batch: [URL: NSImage] = [:]
            var failed: [URL] = []
            for url in targets {
                if Task.isCancelled { return }
                if let thumb = Self.makeThumbnail(url: url, maxSide: 120) {
                    batch[url] = thumb
                } else {
                    failed.append(url)
                }
            }
            if Task.isCancelled { return }
            let finalBatch = batch
            let finalFailed = failed
            await MainActor.run {
                guard self.folderGeneration == gen else { return }
                for (u, im) in finalBatch {
                    self.thumbnails[u] = im
                }
                for u in finalFailed {
                    self.failedThumbURLs.insert(u)
                }
            }
        }
    }

    nonisolated private static func makeThumbnail(url: URL, maxSide: CGFloat) -> NSImage? {
        if SUPPORTED_PDF_EXTS.contains(url.pathExtension.lowercased()) {
            if let doc = PDFDocument(url: url), let page = doc.page(at: 0) {
                return page.thumbnail(of: NSSize(width: maxSide * 2, height: maxSide * 2), for: .mediaBox)
            }
            return nil
        }
        guard let src = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        let opts: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: Int(maxSide * 2),
        ]
        guard let cg = CGImageSourceCreateThumbnailAtIndex(src, 0, opts as CFDictionary) else { return nil }
        return NSImage(cgImage: cg, size: NSSize(width: cg.width, height: cg.height))
    }

    func nextImage(sync: Bool = false) {
        guard !folderImages.isEmpty else { return }
        currentIndex = (currentIndex + 1) % folderImages.count
        loadCurrentImage(sync: sync)
    }

    func prevImage(sync: Bool = false) {
        guard !folderImages.isEmpty else { return }
        currentIndex = (currentIndex - 1 + folderImages.count) % folderImages.count
        loadCurrentImage(sync: sync)
    }

    func selectImage(at idx: Int) {
        guard idx >= 0 && idx < folderImages.count else { return }
        currentIndex = idx
        loadCurrentImage()
    }

    func fitToWindow() {
        isFitMode = true
        panOffset = .zero
    }

    func actualSize() {
        isFitMode = false
        zoom = 1.0
        panOffset = .zero
    }

    func zoomBy(factor: CGFloat) {
        isFitMode = false
        let maxZ: CGFloat = isViewingPDF ? 12.0 : 16.0
        let minZ: CGFloat = isViewingPDF ? 0.1 : 0.08
        zoom = max(minZ, min(maxZ, zoom * factor))
    }

    func rotateLeft() {
        rotationDegrees = (rotationDegrees - 90 + 360) % 360
        if isViewingPDF { activePDFView?.rotateCurrentPage(by: -90) }
    }
    func rotateRight() {
        rotationDegrees = (rotationDegrees + 90) % 360
        if isViewingPDF { activePDFView?.rotateCurrentPage(by: 90) }
    }
    func toggleFlipH() {
        guard !isViewingPDF else { return }
        flippedH.toggle()
    }

    static func cappedPDFCopySize(for bounds: CGRect, maxEdge: CGFloat = maxPDFCopyLongEdge) -> NSSize {
        let rawW = max(1.0, bounds.width * 2.0)
        let rawH = max(1.0, bounds.height * 2.0)
        let longEdge = max(rawW, rawH)
        let scale = longEdge > maxEdge ? (maxEdge / longEdge) : 1.0
        return NSSize(width: round(rawW * scale), height: round(rawH * scale))
    }

    func copyCurrentImage() {
        guard canCopyCurrent else {
            if isLoadingCurrent || displayedURL != currentURL {
                showToast(loc.t("loading_wait_toast"))
            }
            return
        }
        if isViewingPDF {
            if let pdfView = activePDFView, let sel = pdfView.currentSelection, let text = sel.string, !text.isEmpty {
                let pb = NSPasteboard.general
                pb.clearContents()
                pb.setString(text, forType: .string)
                showToast(loc.t("copied_toast"))
                return
            }
            if let page = activePDFView?.currentPage ?? currentPDF?.page(at: pdfPageIndex) {
                let b = page.bounds(for: .mediaBox)
                let thumb = page.thumbnail(of: Self.cappedPDFCopySize(for: b), for: .mediaBox)
                let pb = NSPasteboard.general
                pb.clearContents()
                pb.writeObjects([thumb])
                showToast(loc.t("copied_toast"))
            }
            return
        }
        guard let img = currentImage else { return }
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.writeObjects([img])
        showToast(loc.t("copied_toast"))
    }

    func revealInFinder() {
        guard let url = currentURL else { return }
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    func moveCurrentToTrash() {
        guard let url = currentURL else { return }
        guard !isLoadingCurrent, displayedURL == url else {
            showToast(loc.t("loading_wait_toast"))
            return
        }
        do {
            try FileManager.default.trashItem(at: url, resultingItemURL: nil)
            thumbnails.removeValue(forKey: url)
            failedThumbURLs.remove(url)
            folderImages.remove(at: currentIndex)
            if currentIndex >= folderImages.count {
                currentIndex = max(0, folderImages.count - 1)
            }
            loadCurrentImage()
            showToast(loc.t("trashed_toast"))
        } catch {
            showToast("移入废纸篓失败：\(error.localizedDescription)")
        }
    }

    func openPanel() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [.image, .pdf, .folder]
        if panel.runModal() == .OK, let url = panel.url {
            open(url: url)
        }
    }

    func showToast(_ msg: String) {
        let id = UUID()
        toastID = id
        toastMessage = msg
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { [weak self] in
            if self?.toastID == id { self?.toastMessage = nil }
        }
    }

    var formattedFileSize: String {
        ByteCountFormatter.string(fromByteCount: fileSizeBytes, countStyle: .file)
    }
}

// MARK: - Native AppKit High-FPS Scroll-Zoom & Drag-Pan Canvas (Cursor-Anchored Zoom!)

final class InteractiveImageNSView: NSView {
    weak var model: ViewerModel?
    private var isDragging = false
    private var dragStartPoint: NSPoint = .zero
    private var dragStartPan: CGSize = .zero

    override var acceptsFirstResponder: Bool { true }
    override var isFlipped: Bool { true }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        registerForDraggedTypes([.fileURL])
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        window?.makeFirstResponder(self)
    }

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        syncFitScaleIfNeeded()
    }

    func syncFitScaleIfNeeded() {
        guard let m = model, m.isFitMode, let img = m.currentImage else { return }
        let baseW = m.pixelSize.width > 0 ? m.pixelSize.width : img.size.width
        let baseH = m.pixelSize.height > 0 ? m.pixelSize.height : img.size.height
        guard baseW > 0 && baseH > 0 else { return }
        let fitScale = computeFitScale(for: CGSize(width: baseW, height: baseH))
        if abs(m.zoom - fitScale) > 0.002 {
            DispatchQueue.main.async {
                guard m.isFitMode else { return }
                m.zoom = fitScale
            }
        }
    }

    private func computeFitScale(for imgSize: CGSize) -> CGFloat {
        guard imgSize.width > 0 && imgSize.height > 0 && bounds.width > 40 && bounds.height > 40 else { return 1.0 }
        let rotated = ((model?.rotationDegrees ?? 0) % 180) != 0
        let w = rotated ? imgSize.height : imgSize.width
        let h = rotated ? imgSize.width : imgSize.height
        let scale = min((bounds.width - 36) / w, (bounds.height - 36) / h)
        return max(0.01, min(scale, 1.0))
    }

    private func clampedPan(_ pan: CGSize, scale: CGFloat) -> CGSize {
        guard let m = model, let img = m.currentImage else { return pan }
        let baseW = m.pixelSize.width > 0 ? m.pixelSize.width : img.size.width
        let baseH = m.pixelSize.height > 0 ? m.pixelSize.height : img.size.height
        let rotated = (m.rotationDegrees % 180) != 0
        let drawW = (rotated ? baseH : baseW) * scale
        let drawH = (rotated ? baseW : baseH) * scale
        let maxX = max(0, (drawW + bounds.width) / 2 - 48)
        let maxY = max(0, (drawH + bounds.height) / 2 - 48)
        return CGSize(
            width: max(-maxX, min(maxX, pan.width)),
            height: max(-maxY, min(maxY, pan.height))
        )
    }

    override func draw(_ dirtyRect: NSRect) {
        NSColor(srgbRed: 0.075, green: 0.088, blue: 0.115, alpha: 1.0).setFill()
        dirtyRect.fill()

        guard let m = model, let img = m.currentImage else { return }
        let baseW = m.pixelSize.width > 0 ? m.pixelSize.width : img.size.width
        let baseH = m.pixelSize.height > 0 ? m.pixelSize.height : img.size.height
        guard baseW > 0 && baseH > 0 else { return }

        let fitScale = computeFitScale(for: CGSize(width: baseW, height: baseH))
        let effectiveScale = m.isFitMode ? fitScale : m.zoom

        let drawW = baseW * effectiveScale
        let drawH = baseH * effectiveScale
        let cx = bounds.midX + m.panOffset.width
        let cy = bounds.midY + m.panOffset.height

        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        ctx.saveGState()
        ctx.interpolationQuality = effectiveScale >= 3.0 ? .none : .high
        ctx.translateBy(x: cx, y: cy)
        if m.rotationDegrees != 0 {
            ctx.rotate(by: CGFloat(m.rotationDegrees) * .pi / 180.0)
        }
        if m.flippedH {
            ctx.scaleBy(x: -1, y: 1)
        }

        let destRect = CGRect(x: -drawW / 2, y: -drawH / 2, width: drawW, height: drawH)

        if m.showCheckerboard {
            drawCheckerboard(in: destRect, ctx: ctx)
        }

        // Unflip vertically inside flipped NSView so image draws upright
        ctx.scaleBy(x: 1, y: -1)
        let uprightRect = CGRect(x: -drawW / 2, y: -drawH / 2, width: drawW, height: drawH)
        if let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) {
            ctx.draw(cg, in: uprightRect)
        } else {
            NSGraphicsContext.saveGraphicsState()
            img.draw(in: uprightRect)
            NSGraphicsContext.restoreGraphicsState()
        }
        ctx.restoreGState()
    }

    private static let checkerboardColor: NSColor = {
        let tile: CGFloat = 14
        let size = NSSize(width: tile * 2, height: tile * 2)
        let img = NSImage(size: size, flipped: false) { _ in
            NSColor(white: 0.22, alpha: 1).setFill()
            NSRect(origin: .zero, size: size).fill()
            NSColor(white: 0.30, alpha: 1).setFill()
            NSRect(x: 0, y: 0, width: tile, height: tile).fill()
            NSRect(x: tile, y: tile, width: tile, height: tile).fill()
            return true
        }
        return NSColor(patternImage: img)
    }()

    private func drawCheckerboard(in rect: CGRect, ctx: CGContext) {
        ctx.saveGState()
        ctx.clip(to: rect)
        let visible = ctx.boundingBoxOfClipPath
        if !visible.isNull && !visible.isEmpty {
            Self.checkerboardColor.setFill()
            NSRect(x: visible.origin.x, y: visible.origin.y, width: visible.size.width, height: visible.size.height).fill()
        }
        ctx.restoreGState()
    }

    private var lastWheelSwitchTime: TimeInterval = 0

    // Configurable smooth scroll wheel: direct zoom, Ctrl+scroll zoom, Cmd+scroll zoom, or wheel image switch!
    override func scrollWheel(with event: NSEvent) {
        guard let m = model, m.currentImage != nil else { return }
        let deltaY = event.scrollingDeltaY
        let deltaX = event.scrollingDeltaX
        if abs(deltaY) < 0.01 && abs(deltaX) < 0.01 { return }

        let mods = event.modifierFlags
        let ctrlHeld = mods.contains(.control)
        let cmdHeld = mods.contains(.command)

        let shouldZoom: Bool = {
            switch m.scrollWheelMode {
            case .zoomDirectly: return true
            case .ctrlToZoom: return ctrlHeld
            case .cmdToZoom: return cmdHeld
            case .switchImages: return ctrlHeld || cmdHeld
            }
        }()

        if shouldZoom {
            // Allow pure horizontal scroll to pan horizontally even in direct zoom mode
            if abs(deltaY) < 0.01 && abs(deltaX) >= 0.01 {
                let panScale: CGFloat = event.hasPreciseScrollingDeltas ? 1.0 : 18.0
                m.isFitMode = false
                m.panOffset = clampedPan(CGSize(width: m.panOffset.width + deltaX * panScale, height: m.panOffset.height), scale: m.zoom)
                needsDisplay = true
                return
            }
            let signedDelta = m.invertZoomDirection ? -deltaY : deltaY
            if abs(signedDelta) < 0.01 { return }
            // Gentle base sensitivity scaled by user preference (default 0.55x -> ~6-8% per notch)
            let base: CGFloat = event.hasPreciseScrollingDeltas ? 0.0042 : 0.036
            let clamped = max(-8.0, min(8.0, signedDelta))
            let factor = exp(clamped * base * CGFloat(m.zoomSensitivity))
            applyCursorAnchoredZoom(factor: factor, locationInView: convert(event.locationInWindow, from: nil))
            return
        }

        if m.scrollWheelMode == .switchImages {
            // Ignore trackpad inertia momentum so a single flick switches exactly one image
            guard event.momentumPhase.isEmpty else { return }
            let now = Date().timeIntervalSinceReferenceDate
            if now - lastWheelSwitchTime > 0.22 && abs(deltaY) >= 0.8 {
                lastWheelSwitchTime = now
                if deltaY < 0 { m.nextImage() } else { m.prevImage() }
                needsDisplay = true
            }
            return
        }

        // Otherwise: pan smoothly up/down/left/right
        let panScale: CGFloat = event.hasPreciseScrollingDeltas ? 1.0 : 18.0
        m.isFitMode = false
        m.panOffset = clampedPan(CGSize(
            width: m.panOffset.width + deltaX * panScale,
            height: m.panOffset.height + deltaY * panScale
        ), scale: m.zoom)
        needsDisplay = true
    }

    override func magnify(with event: NSEvent) {
        guard let m = model, m.currentImage != nil else { return }
        let scaled = event.magnification * CGFloat(max(0.35, m.zoomSensitivity))
        let factor = max(0.75, min(1.35, 1.0 + scaled))
        applyCursorAnchoredZoom(factor: factor, locationInView: convert(event.locationInWindow, from: nil))
    }

    private func applyCursorAnchoredZoom(factor: CGFloat, locationInView loc: NSPoint) {
        guard let m = model else { return }
        let oldZoom = m.zoom
        let newZoom = max(0.08, min(16.0, oldZoom * factor))
        let actualFactor = newZoom / max(oldZoom, 0.0001)

        // Keep the pixel under the mouse cursor fixed on screen
        let dx = loc.x - (bounds.midX + m.panOffset.width)
        let dy = loc.y - (bounds.midY + m.panOffset.height)
        let newPan = CGSize(
            width: m.panOffset.width - dx * (actualFactor - 1.0),
            height: m.panOffset.height - dy * (actualFactor - 1.0)
        )

        m.isFitMode = false
        m.zoom = newZoom
        m.panOffset = newPan
        needsDisplay = true
    }

    override func mouseDown(with event: NSEvent) {
        window?.makeFirstResponder(self)
        guard let m = model, m.currentImage != nil else { return }
        if event.clickCount == 2 {
            switch m.doubleClickMode {
            case .toggleFitActual:
                if m.isFitMode { m.actualSize() } else { m.fitToWindow() }
            case .toggleFullscreen:
                window?.toggleFullScreen(nil)
            }
            needsDisplay = true
            return
        }
        isDragging = true
        dragStartPoint = convert(event.locationInWindow, from: nil)
        dragStartPan = m.panOffset
        NSCursor.closedHand.set()
    }

    override func mouseDragged(with event: NSEvent) {
        guard isDragging, let m = model else { return }
        let p = convert(event.locationInWindow, from: nil)
        m.isFitMode = false
        m.panOffset = clampedPan(CGSize(
            width: dragStartPan.width + (p.x - dragStartPoint.x),
            height: dragStartPan.height + (p.y - dragStartPoint.y)
        ), scale: m.zoom)
        needsDisplay = true
    }

    override func mouseUp(with event: NSEvent) {
        if isDragging {
            isDragging = false
            NSCursor.arrow.set()
        }
    }

    override func keyDown(with event: NSEvent) {
        guard let m = model else { super.keyDown(with: event); return }
        switch event.keyCode {
        case 123: m.prevImage() // Left arrow
        case 124, 49: m.nextImage() // Right arrow / Space
        default:
            let ch = event.charactersIgnoringModifiers?.lowercased() ?? ""
            switch ch {
            case "a": m.prevImage()
            case "d": m.nextImage()
            case "0": m.fitToWindow()
            case "1": m.actualSize()
            case "=", "+": m.zoomBy(factor: m.buttonZoomInFactor)
            case "-": m.zoomBy(factor: m.buttonZoomOutFactor)
            case "l": m.rotateLeft()
            case "r": m.rotateRight()
            case "h": m.toggleFlipH()
            case "t": m.showCheckerboard.toggle()
            case "b": m.showFilmstrip.toggle()
            case "f": window?.toggleFullScreen(nil)
            default: super.keyDown(with: event)
            }
        }
        needsDisplay = true
    }

    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation { .copy }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        guard let urls = sender.draggingPasteboard.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL],
              let first = urls.first else { return false }
        Task { @MainActor in
            self.model?.open(url: first)
        }
        return true
    }
}

struct ImageCanvasView: NSViewRepresentable {
    @ObservedObject var model: ViewerModel

    func makeNSView(context: Context) -> InteractiveImageNSView {
        let v = InteractiveImageNSView()
        v.model = model
        return v
    }

    func updateNSView(_ nsView: InteractiveImageNSView, context: Context) {
        nsView.model = model
        nsView.syncFitScaleIfNeeded()
        nsView.needsDisplay = true
    }
}

// MARK: - Native PDFKit Viewer (Full Parity with Wheel Rules, Zoom Sync & Rotation)

final class InteractivePDFView: PDFView {
    weak var model: ViewerModel?
    var isSyncingFromModel = false
    private var lastWheelSwitchTime: TimeInterval = 0

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        window?.makeFirstResponder(self)
    }

    func rotateCurrentPage(by delta: Int) {
        guard let page = currentPage ?? document?.page(at: 0) else { return }
        page.rotation = (page.rotation + delta + 360) % 360
        layoutDocumentView()
    }

    override func scrollWheel(with event: NSEvent) {
        guard let m = model else { super.scrollWheel(with: event); return }
        let deltaY = event.scrollingDeltaY
        let mods = event.modifierFlags
        let ctrlHeld = mods.contains(.control)
        let cmdHeld = mods.contains(.command)

        let shouldZoom: Bool = {
            switch m.scrollWheelMode {
            case .zoomDirectly: return true
            case .ctrlToZoom: return ctrlHeld
            case .cmdToZoom: return cmdHeld
            case .switchImages: return ctrlHeld || cmdHeld
            }
        }()

        if shouldZoom {
            let signedDelta = m.invertZoomDirection ? -deltaY : deltaY
            if abs(signedDelta) < 0.01 { return }
            let base: CGFloat = event.hasPreciseScrollingDeltas ? 0.0042 : 0.036
            let clamped = max(-8.0, min(8.0, signedDelta))
            let factor = exp(clamped * base * CGFloat(m.zoomSensitivity))
            let nextScale = max(0.1, min(12.0, scaleFactor * factor))
            isSyncingFromModel = true
            autoScales = false
            scaleFactor = nextScale
            isSyncingFromModel = false
            m.isFitMode = false
            m.zoom = nextScale
            return
        }

        if m.scrollWheelMode == .switchImages {
            guard event.momentumPhase.isEmpty else { return }
            let now = Date().timeIntervalSinceReferenceDate
            if now - lastWheelSwitchTime > 0.22 && abs(deltaY) >= 0.8 {
                lastWheelSwitchTime = now
                if deltaY < 0 { m.nextImage() } else { m.prevImage() }
            }
            return
        }

        super.scrollWheel(with: event)
    }

    override func magnify(with event: NSEvent) {
        guard let m = model else { super.magnify(with: event); return }
        let scaled = event.magnification * CGFloat(max(0.35, m.zoomSensitivity))
        let factor = max(0.75, min(1.35, 1.0 + scaled))
        let nextScale = max(0.1, min(12.0, scaleFactor * factor))
        isSyncingFromModel = true
        autoScales = false
        scaleFactor = nextScale
        isSyncingFromModel = false
        m.isFitMode = false
        m.zoom = nextScale
    }

    override func mouseDown(with event: NSEvent) {
        if event.clickCount == 2, let m = model {
            switch m.doubleClickMode {
            case .toggleFitActual:
                if m.isFitMode { m.actualSize() } else { m.fitToWindow() }
            case .toggleFullscreen:
                window?.toggleFullScreen(nil)
            }
            return
        }
        super.mouseDown(with: event)
    }
}

struct PDFCanvasView: NSViewRepresentable {
    @ObservedObject var model: ViewerModel

    @MainActor
    final class Coordinator: NSObject {
        weak var model: ViewerModel?
        weak var pdfView: InteractivePDFView?

        @objc func scaleDidChange(_ note: Notification) {
            guard let pv = pdfView, let m = model, !pv.isSyncingFromModel else { return }
            let current = pv.scaleFactor
            if abs(m.zoom - current) > 0.005 {
                m.zoom = current
                if !pv.autoScales { m.isFitMode = false }
            }
        }

        @objc func pageDidChange(_ note: Notification) {
            guard let pv = pdfView, let m = model,
                  let doc = pv.document, let page = pv.currentPage else { return }
            let idx = doc.index(for: page)
            if m.pdfPageIndex != idx {
                m.pdfPageIndex = idx
            }
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> InteractivePDFView {
        let pdfView = InteractivePDFView()
        pdfView.model = model
        pdfView.autoScales = true
        pdfView.minScaleFactor = 0.1
        pdfView.maxScaleFactor = 12.0
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        pdfView.backgroundColor = NSColor(srgbRed: 0.075, green: 0.088, blue: 0.115, alpha: 1.0)
        pdfView.displaysPageBreaks = true

        context.coordinator.model = model
        context.coordinator.pdfView = pdfView
        NotificationCenter.default.addObserver(context.coordinator, selector: #selector(Coordinator.scaleDidChange(_:)), name: .PDFViewScaleChanged, object: pdfView)
        NotificationCenter.default.addObserver(context.coordinator, selector: #selector(Coordinator.pageDidChange(_:)), name: .PDFViewPageChanged, object: pdfView)
        model.activePDFView = pdfView
        return pdfView
    }

    func updateNSView(_ pdfView: InteractivePDFView, context: Context) {
        pdfView.model = model
        model.activePDFView = pdfView
        pdfView.isSyncingFromModel = true
        defer { pdfView.isSyncingFromModel = false }

        if pdfView.document !== model.currentPDF {
            pdfView.document = model.currentPDF
            pdfView.autoScales = true
            let s = pdfView.scaleFactor
            if abs(model.zoom - s) > 0.005 {
                DispatchQueue.main.async { model.zoom = s }
            }
        }
        if model.isFitMode {
            if !pdfView.autoScales { pdfView.autoScales = true }
            let s = pdfView.scaleFactor
            if abs(model.zoom - s) > 0.005 {
                DispatchQueue.main.async {
                    guard model.isFitMode else { return }
                    model.zoom = s
                }
            }
        } else {
            pdfView.autoScales = false
            let clamped = max(0.1, min(12.0, model.zoom))
            if abs(pdfView.scaleFactor - clamped) > 0.01 {
                pdfView.scaleFactor = clamped
            }
        }
    }

    static func dismantleNSView(_ pdfView: InteractivePDFView, coordinator: Coordinator) {
        NotificationCenter.default.removeObserver(coordinator)
    }
}

// MARK: - Main Darkroom UI

struct LensCraftRootView: View {
    @ObservedObject var model: ViewerModel
    private var loc: L { model.loc }

    var body: some View {
        ZStack {
            Color(red: 0.075, green: 0.088, blue: 0.115).ignoresSafeArea()

            if model.isFileSelected {
                VStack(spacing: 0) {
                    topHUD
                    ZStack {
                        if model.isLoadingCurrent {
                            ProgressView()
                                .controlSize(.large)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else if model.isViewingPDF {
                            PDFCanvasView(model: model)
                        } else if model.currentImage != nil {
                            ImageCanvasView(model: model)
                        } else {
                            errorPlaceholderView
                        }
                        // Subtle edge Prev / Next buttons
                        if model.folderImages.count > 1 {
                            HStack {
                                navOverlayButton(systemName: "chevron.left", help: loc.t("prev")) {
                                    model.prevImage()
                                }
                                Spacer()
                                navOverlayButton(systemName: "chevron.right", help: loc.t("next")) {
                                    model.nextImage()
                                }
                            }
                            .padding(.horizontal, 14)
                        }
                    }
                    if model.showFilmstrip && model.folderImages.count > 1 {
                        filmstripBar
                    }
                }
            } else {
                emptyDropView
            }

            if let toast = model.toastMessage {
                VStack {
                    Spacer()
                    Text(toast)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.black.opacity(0.78))
                        .clipShape(Capsule())
                        .padding(.bottom, 96)
                }
                .transition(.opacity)
            }
        }
        .preferredColorScheme(.dark)
        .frame(minWidth: 860, minHeight: 580)
        .sheet(isPresented: $model.showPreferences) {
            preferencesSheet
        }
        .onDrop(of: [.fileURL], isTargeted: nil) { providers in
            guard let item = providers.first else { return false }
            _ = item.loadObject(ofClass: URL.self) { url, _ in
                if let url = url {
                    Task { @MainActor in model.open(url: url) }
                }
            }
            return true
        }
    }

    private var preferencesSheet: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Image(systemName: "slider.horizontal.3")
                    .foregroundColor(Color(red: 0.22, green: 0.74, blue: 0.97))
                Text(loc.t("pref_title"))
                    .font(.system(size: 16, weight: .bold))
                Spacer()
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(loc.t("pref_wheel_mode"))
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundColor(.white.opacity(0.85))
                Picker("", selection: $model.scrollWheelMode) {
                    ForEach(ScrollWheelMode.allCases) { mode in
                        Text(loc.t(mode.l10nKey)).tag(mode)
                    }
                }
                .pickerStyle(.radioGroup)
                .labelsHidden()
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(loc.t("pref_zoom_speed"))
                        .font(.system(size: 12.5, weight: .semibold))
                    Spacer()
                    Text("\(Int(round(model.zoomSensitivity * 100)))%")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(red: 0.22, green: 0.74, blue: 0.97))
                        .monospacedDigit()
                }
                Slider(value: $model.zoomSensitivity, in: 0.20...2.0, step: 0.05)
            }

            Toggle(loc.t("pref_invert_zoom"), isOn: $model.invertZoomDirection)
                .toggleStyle(.switch)

            VStack(alignment: .leading, spacing: 6) {
                Text(loc.t("pref_dbl_click"))
                    .font(.system(size: 12.5, weight: .semibold))
                Picker("", selection: $model.doubleClickMode) {
                    ForEach(DoubleClickMode.allCases) { mode in
                        Text(loc.t(mode.l10nKey)).tag(mode)
                    }
                }
                .labelsHidden()
            }

            Divider()

            HStack {
                Button(loc.t("pref_reset")) {
                    model.resetPreferences()
                }
                .buttonStyle(.bordered)
                Spacer()
                Button(loc.t("pref_done")) {
                    model.showPreferences = false
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(red: 0.055, green: 0.647, blue: 0.914))
                .keyboardShortcut(.defaultAction)
            }
        }
        .background(
            Button("") { model.showPreferences = false }
                .keyboardShortcut(.cancelAction)
                .opacity(0)
                .frame(width: 0, height: 0)
        )
        .padding(22)
        .frame(width: 440)
        .preferredColorScheme(.dark)
    }

    private var errorPlaceholderView: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 36, weight: .light))
                .foregroundColor(.orange.opacity(0.85))
            if let url = model.currentURL {
                Text(url.lastPathComponent)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
            }
            Text(model.loadErrorMessage ?? "无法预览此文件")
                .font(.system(size: 12.5))
                .foregroundColor(.white.opacity(0.65))
            HStack(spacing: 10) {
                Button(loc.t("reveal")) { model.revealInFinder() }
                    .buttonStyle(.bordered)
                if model.folderImages.count > 1 {
                    Button(loc.t("next")) { model.nextImage() }
                        .buttonStyle(.borderedProminent)
                        .tint(Color(red: 0.055, green: 0.647, blue: 0.914))
                }
            }
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyDropView: some View {
        VStack(spacing: 18) {
            if let icnsURL = Bundle.main.url(forResource: "LensCraft", withExtension: "icns"),
               let img = NSImage(contentsOf: icnsURL) {
                Image(nsImage: img)
                    .resizable()
                    .frame(width: 76, height: 76)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: Color.black.opacity(0.45), radius: 14, x: 0, y: 6)
            }
            VStack(spacing: 6) {
                Text("LensCraft")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                Text(loc.t("drop_hint"))
                    .font(.system(size: 13.5))
                    .foregroundColor(.white.opacity(0.82))
            }
            Button {
                model.openPanel()
            } label: {
                Label(loc.t("open_btn"), systemImage: "folder.badge.plus")
                    .font(.system(size: 13, weight: .semibold))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 7)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color(red: 0.055, green: 0.647, blue: 0.914))

            Text(loc.t("drop_sub"))
                .font(.system(size: 11.5))
                .foregroundColor(.white.opacity(0.48))
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.05))
                .clipShape(Capsule())
        }
        .padding(.horizontal, 48)
        .padding(.vertical, 40)
        .background(Color.white.opacity(0.03))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(style: StrokeStyle(lineWidth: 1.2, dash: [6, 5]))
                .foregroundColor(Color.white.opacity(0.14))
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var topHUD: some View {
        HStack(spacing: 10) {
            if let url = model.currentURL {
                Text(url.lastPathComponent)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)

                Text("\(model.currentIndex + 1) / \(model.folderImages.count)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Color(red: 0.22, green: 0.74, blue: 0.97))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(Color.white.opacity(0.08))
                    .clipShape(Capsule())
                    .monospacedDigit()

                if model.isViewingPDF {
                    Text("PDF · \(model.pdfPageIndex + 1)/\(model.pdfPageCount) · \(model.formattedFileSize)")
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.58))
                        .monospacedDigit()
                } else {
                    Text("\(Int(model.pixelSize.width))×\(Int(model.pixelSize.height)) · \(model.formattedFileSize)")
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.58))
                        .monospacedDigit()
                }
            }

            Spacer()

            // Zoom cluster
            HStack(spacing: 4) {
                hudBtn("minus.magnifyingglass", help: "-") { model.zoomBy(factor: model.buttonZoomOutFactor) }
                Text("\(Int(round(model.zoom * 100)))%")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
                    .frame(width: 46)
                    .monospacedDigit()
                hudBtn("plus.magnifyingglass", help: "+") { model.zoomBy(factor: model.buttonZoomInFactor) }
                hudTextBtn(loc.t("fit"), active: model.isFitMode) { model.fitToWindow() }
                hudTextBtn(loc.t("actual"), active: !model.isFitMode && abs(model.zoom - 1.0) < 0.02) { model.actualSize() }
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(Color.white.opacity(0.06))
            .clipShape(Capsule())

            // Transform cluster
            HStack(spacing: 3) {
                hudBtn("rotate.left", help: loc.t("rotate_l")) { model.rotateLeft() }
                hudBtn("rotate.right", help: loc.t("rotate_r")) { model.rotateRight() }
                hudBtn("arrow.left.and.right.righttriangle.left.righttriangle.right", help: loc.t("flip_h")) { model.toggleFlipH() }
                    .disabled(model.isViewingPDF)
                    .opacity(model.isViewingPDF ? 0.35 : 1.0)
                hudBtn("checkerboard.rectangle", help: loc.t("checker"), active: model.showCheckerboard) { model.showCheckerboard.toggle() }
                    .disabled(model.isViewingPDF)
                    .opacity(model.isViewingPDF ? 0.35 : 1.0)
                hudBtn("film", help: loc.t("filmstrip"), active: model.showFilmstrip) { model.showFilmstrip.toggle() }
            }
            .padding(.horizontal, 5)
            .padding(.vertical, 3)
            .background(Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            // File & preferences cluster
            HStack(spacing: 3) {
                hudBtn("doc.on.doc", help: loc.t("copy")) { model.copyCurrentImage() }
                    .disabled(!model.canCopyCurrent)
                    .opacity(model.canCopyCurrent ? 1.0 : 0.35)
                hudBtn("folder", help: loc.t("reveal")) { model.revealInFinder() }
                hudBtn("trash", help: loc.t("trash")) { model.moveCurrentToTrash() }
                    .disabled(!model.canDeleteCurrent)
                    .opacity(model.canDeleteCurrent ? 1.0 : 0.35)
                hudBtn("gearshape", help: loc.t("settings"), active: model.showPreferences) { model.showPreferences.toggle() }
            }
            .padding(.horizontal, 5)
            .padding(.vertical, 3)
            .background(Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            Menu {
                Picker("Language", selection: $model.language) {
                    ForEach(ViewerLang.allCases) { lang in
                        Text(lang.label).tag(lang)
                    }
                }
                Divider()
                Button(loc.t("open_btn")) { model.openPanel() }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.7))
            }
            .menuStyle(.borderlessButton)
            .fixedSize()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color(red: 0.10, green: 0.118, blue: 0.155))
        .overlay(Rectangle().fill(Color.white.opacity(0.08)).frame(height: 1), alignment: .bottom)
    }

    private func hudBtn(_ icon: String, help: String, active: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(active ? Color(red: 0.22, green: 0.74, blue: 0.97) : .white.opacity(0.8))
                .frame(width: 26, height: 24)
                .background(active ? Color(red: 0.055, green: 0.647, blue: 0.914).opacity(0.2) : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
        .buttonStyle(.plain)
        .help(help)
    }

    private func hudTextBtn(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(active ? Color(red: 0.22, green: 0.74, blue: 0.97) : .white.opacity(0.75))
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(active ? Color(red: 0.055, green: 0.647, blue: 0.914).opacity(0.2) : Color.clear)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func navOverlayButton(systemName: String, help: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white.opacity(0.9))
                .frame(width: 38, height: 38)
                .background(Color(red: 0.08, green: 0.10, blue: 0.14).opacity(0.72))
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.white.opacity(0.14), lineWidth: 1))
                .shadow(color: Color.black.opacity(0.35), radius: 8, x: 0, y: 3)
        }
        .buttonStyle(.plain)
        .help(help)
    }

    private var filmstripBar: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 8) {
                    ForEach(Array(model.folderImages.enumerated()), id: \.element) { idx, url in
                        let selected = idx == model.currentIndex
                        Group {
                            if let th = model.thumbnails[url] {
                                Image(nsImage: th)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                Color.white.opacity(0.08)
                            }
                        }
                        .frame(width: 64, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .stroke(selected ? Color(red: 0.22, green: 0.74, blue: 0.97) : Color.white.opacity(0.12), lineWidth: selected ? 2.2 : 1)
                        )
                        .id(idx)
                        .onTapGesture {
                            model.selectImage(at: idx)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
            }
            .frame(height: 68)
            .background(Color(red: 0.09, green: 0.105, blue: 0.14))
            .overlay(Rectangle().fill(Color.white.opacity(0.08)).frame(height: 1), alignment: .top)
            .onChange(of: model.currentIndex) { newIdx in
                withAnimation(.easeInOut(duration: 0.2)) {
                    proxy.scrollTo(newIdx, anchor: .center)
                }
            }
        }
    }
}

// MARK: - AppDelegate (Handles macOS Finder Double-Click / Open With)

final class LensCraftAppDelegate: NSObject, NSApplicationDelegate {
    private var keyMonitor: Any?

    func applicationDidFinishLaunching(_ notification: Notification) {
        if let icnsURL = Bundle.main.url(forResource: "LensCraft", withExtension: "icns"),
           let img = NSImage(contentsOf: icnsURL) {
            NSApplication.shared.applicationIconImage = img
        }
        // Global single-key shortcut monitor so navigation & zoom work even after clicking HUD/filmstrip
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            let mods = event.modifierFlags.intersection([.command, .control, .option])
            guard mods.isEmpty else { return event }
            if let fr = event.window?.firstResponder, fr is NSTextView || fr is NSTextField {
                return event
            }
            let handled = MainActor.assumeIsolated { () -> Bool in
                let m = ViewerModel.shared
                guard !m.showPreferences, m.isFileSelected else { return false }
                switch event.keyCode {
                case 123: m.prevImage(); return true
                case 124, 49: m.nextImage(); return true
                default:
                    let ch = event.charactersIgnoringModifiers?.lowercased() ?? ""
                    switch ch {
                    case "a": m.prevImage(); return true
                    case "d": m.nextImage(); return true
                    case "0": m.fitToWindow(); return true
                    case "1": m.actualSize(); return true
                    case "=", "+": m.zoomBy(factor: m.buttonZoomInFactor); return true
                    case "-": m.zoomBy(factor: m.buttonZoomOutFactor); return true
                    case "l": m.rotateLeft(); return true
                    case "r": m.rotateRight(); return true
                    case "h": m.toggleFlipH(); return true
                    case "t": if !m.isViewingPDF { m.showCheckerboard.toggle() }; return true
                    case "b": m.showFilmstrip.toggle(); return true
                    case "f": event.window?.toggleFullScreen(nil); return true
                    default: return false
                    }
                }
            }
            return handled ? nil : event
        }

        // Check CLI file argument if launched from terminal
        let args = CommandLine.arguments.dropFirst().filter { !$0.hasPrefix("-") }
        if let first = args.first {
            let url = URL(fileURLWithPath: first)
            if FileManager.default.fileExists(atPath: url.path) {
                Task { @MainActor in ViewerModel.shared.open(url: url) }
            }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let monitor = keyMonitor {
            NSEvent.removeMonitor(monitor)
            keyMonitor = nil
        }
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        if let first = urls.first {
            Task { @MainActor in ViewerModel.shared.open(url: first) }
        }
    }
}

struct LensCraftApp: App {
    @NSApplicationDelegateAdaptor(LensCraftAppDelegate.self) var appDelegate
    @ObservedObject private var model = ViewerModel.shared

    var body: some Scene {
        Window("LensCraft", id: "main") {
            LensCraftRootView(model: model)
        }
        .windowStyle(.titleBar)
        .commands {
            CommandGroup(replacing: .appSettings) {
                Button("Preferences…") { model.showPreferences = true }
                    .keyboardShortcut(",", modifiers: .command)
            }
            CommandGroup(replacing: .newItem) {
                Button("Open Image / Folder…") { model.openPanel() }
                    .keyboardShortcut("o", modifiers: .command)
            }
            CommandGroup(replacing: .pasteboard) {
                Button("Copy Image") { model.copyCurrentImage() }
                    .keyboardShortcut("c", modifiers: .command)
                    .disabled(model.showPreferences || !model.canCopyCurrent)
                Button("Move to Trash") { model.moveCurrentToTrash() }
                    .keyboardShortcut(.delete, modifiers: .command)
                    .disabled(model.showPreferences || !model.canDeleteCurrent)
            }
            CommandMenu("View") {
                Button("Fit to Window") { model.fitToWindow() }
                    .keyboardShortcut("0", modifiers: .command)
                    .disabled(model.showPreferences || !model.hasLoadedContent)
                Button("Actual Size (1:1)") { model.actualSize() }
                    .keyboardShortcut("1", modifiers: .command)
                    .disabled(model.showPreferences || !model.hasLoadedContent)
                Button("Zoom In") { model.zoomBy(factor: model.buttonZoomInFactor) }
                    .keyboardShortcut("=", modifiers: .command)
                    .disabled(model.showPreferences || !model.hasLoadedContent)
                Button("Zoom Out") { model.zoomBy(factor: model.buttonZoomOutFactor) }
                    .keyboardShortcut("-", modifiers: .command)
                    .disabled(model.showPreferences || !model.hasLoadedContent)
                Divider()
                Button("Rotate Left") { model.rotateLeft() }
                    .keyboardShortcut("l", modifiers: .command)
                    .disabled(model.showPreferences || !model.hasLoadedContent)
                Button("Rotate Right") { model.rotateRight() }
                    .keyboardShortcut("r", modifiers: .command)
                    .disabled(model.showPreferences || !model.hasLoadedContent)
                Button("Toggle Filmstrip") { model.showFilmstrip.toggle() }
                    .keyboardShortcut("b", modifiers: .command)
                    .disabled(model.showPreferences || !model.isFileSelected)
            }
        }
    }
}

func requireCheck(_ cond: Bool, _ msg: String) {
    if !cond {
        fputs("SELF-TEST FAIL: \(msg)\n", stderr)
        exit(1)
    }
}

@main
enum LensCraftEntry {
    static func main() {
        let args = Array(CommandLine.arguments.dropFirst())
        if args.contains("--version") || args.contains("-v") {
            print("LensCraft \(LENSCRAFT_VERSION)")
            return
        }
        if args.contains("--self-test") {
            let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("lenscraft-selftest-\(UUID().uuidString)")
            try? FileManager.default.createDirectory(at: tmp, withIntermediateDirectories: true)
            defer { try? FileManager.default.removeItem(at: tmp) }

            // Create 2 sample PNGs + 1 sample PDF + 1 corrupted 0-byte PNG + 1 decoy directory named fake.png + 1 oversized PNG
            for name in ["01_a.png", "02_b.png"] {
                let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 320, pixelsHigh: 200, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
                let png = rep.representation(using: .png, properties: [:])!
                try! png.write(to: tmp.appendingPathComponent(name))
            }
            let samplePDF = PDFDocument()
            samplePDF.insert(PDFPage(), at: 0)
            let pdfURL = tmp.appendingPathComponent("03_doc.pdf")
            samplePDF.write(to: pdfURL)
            try! Data().write(to: tmp.appendingPathComponent("04_broken.png"))
            try! FileManager.default.createDirectory(at: tmp.appendingPathComponent("05_fake_dir.png"), withIntermediateDirectories: true)

            let largeRep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 9000, pixelsHigh: 64, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
            let largePNG = largeRep.representation(using: .png, properties: [:])!
            try! largePNG.write(to: tmp.appendingPathComponent("06_large.png"))

            MainActor.assumeIsolated {
                let vm = ViewerModel()
                vm.open(url: tmp.appendingPathComponent("01_a.png"), sync: true)
                requireCheck(vm.folderImages.count == 5, "Should ignore decoy directory and list 5 files")
                requireCheck(vm.pixelSize == CGSize(width: 320, height: 200), "Unexpected initial PNG pixel size")
                requireCheck(!vm.isViewingPDF, "01_a.png should not be treated as PDF")
                requireCheck(vm.displayedURL == vm.currentURL && !vm.isLoadingCurrent, "displayedURL must match currentURL after sync load")
                requireCheck(vm.canDeleteCurrent && vm.canCopyCurrent, "Delete and copy must be enabled after load completes")

                // Verify loading guard blocks deletion & copy while async switch is in flight
                vm.nextImage(sync: false)
                requireCheck(vm.currentURL?.lastPathComponent == "02_b.png", "Index should advance to 02_b.png")
                requireCheck(vm.isLoadingCurrent, "Async switch must mark isLoadingCurrent = true")
                requireCheck(vm.displayedURL != vm.currentURL, "displayedURL must remain stale/nil while loading")
                requireCheck(!vm.canDeleteCurrent && !vm.canCopyCurrent, "Delete and copy must be disabled while loading")
                vm.moveCurrentToTrash()
                requireCheck(FileManager.default.fileExists(atPath: tmp.appendingPathComponent("02_b.png").path), "Must refuse to trash file while loading")
                requireCheck(vm.folderImages.count == 5, "Folder list must stay intact when trash is rejected during loading")
                requireCheck(vm.toastMessage != nil, "Rejected trash during loading must surface toast feedback")

                // Complete load for 02_b.png synchronously and continue state checks
                vm.loadCurrentImage(sync: true)
                requireCheck(vm.currentURL?.lastPathComponent == "02_b.png", "Current file should be 02_b.png")
                requireCheck(vm.displayedURL == vm.currentURL && !vm.isLoadingCurrent, "displayedURL must update after decode")
                vm.zoomBy(factor: 2.0)
                requireCheck(!vm.isFitMode && vm.zoom > 1.5, "Zoom should exit fit mode and increase scale")
                vm.rotateRight()
                requireCheck(vm.rotationDegrees == 90, "Rotation should advance by 90 degrees")

                vm.nextImage(sync: true)
                requireCheck(vm.currentURL?.lastPathComponent == "03_doc.pdf", "Should switch to 03_doc.pdf")
                requireCheck(vm.isViewingPDF && vm.pdfPageCount == 1, "Should detect 1-page PDF")
                let capped = ViewerModel.cappedPDFCopySize(for: CGRect(x: 0, y: 0, width: 5000, height: 3000))
                requireCheck(max(capped.width, capped.height) <= 4096, "PDF copy render size must be capped at 4096px")

                vm.nextImage(sync: true)
                requireCheck(vm.currentURL?.lastPathComponent == "04_broken.png", "Should switch to 04_broken.png")
                requireCheck(vm.isFileSelected && vm.loadErrorMessage != nil, "Corrupted file must show error placeholder without kicking back to welcome")
                requireCheck(vm.displayedURL == vm.currentURL && !vm.isLoadingCurrent, "Failed decode should finish loading and allow delete")
                requireCheck(vm.canDeleteCurrent && !vm.canCopyCurrent, "Broken file can be trashed after load finishes, but cannot be copied")

                vm.nextImage(sync: true)
                requireCheck(vm.currentURL?.lastPathComponent == "06_large.png", "Should switch to 06_large.png")
                requireCheck(vm.pixelSize.width <= 6144 && vm.pixelSize.width > 0, "Oversized image (>8192px) must be downsampled to <= 6144px")

                print("SELF-TEST PASS: files=\(vm.folderImages.count), pngSize=320x200, pdfPages=\(vm.pdfPageCount), brokenHandled=true, loadingDeleteGuarded=true, largeDownsampled=\(Int(vm.pixelSize.width))x\(Int(vm.pixelSize.height)), supportedExts=\(SUPPORTED_ALL_EXTS.count)")
            }
            return
        }
        LensCraftApp.main()
    }
}
