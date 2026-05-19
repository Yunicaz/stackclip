import AppKit

class ClipboardMonitor {
    private var timer: Timer?
    private var lastChangeCount: Int = NSPasteboard.general.changeCount
    private var skipNext = false
    var onNewItem: ((ClipboardItem) -> Void)?

    func start() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.check()
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    func skipNextChange() {
        skipNext = true
    }

    private func check() {
        let pb = NSPasteboard.general
        guard pb.changeCount != lastChangeCount else { return }
        lastChangeCount = pb.changeCount

        if skipNext {
            skipNext = false
            return
        }

        let fileOptions: [NSPasteboard.ReadingOptionKey: Any] = [.urlReadingFileURLsOnly: true]
        if let urls = pb.readObjects(forClasses: [NSURL.self], options: fileOptions) as? [URL], !urls.isEmpty {
            let paths = urls.map(\.path).joined(separator: "\n")
            onNewItem?(.filePath(paths))
            return
        }

        if let imgs = pb.readObjects(forClasses: [NSImage.self], options: nil) as? [NSImage],
           let first = imgs.first,
           let data = first.tiffRepresentation {
            onNewItem?(.image(data))
            return
        }

        if let text = pb.string(forType: .string), !text.isEmpty {
            onNewItem?(.text(text))
        }
    }
}
