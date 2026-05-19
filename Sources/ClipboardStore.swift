import Foundation
import AppKit

class ClipboardStore: ObservableObject {
    @Published var items: [ClipboardItem] = []
    private let monitor: ClipboardMonitor
    private let storageKey = "clipboard_items"

    init(monitor: ClipboardMonitor) {
        self.monitor = monitor
        load()
        scheduleNightlyCleanup()
    }

    func addItem(_ item: ClipboardItem) {
        if let last = items.first {
            let sameText = last.type == item.type && last.textContent == item.textContent && item.textContent != nil
            let sameImage = last.type == .image && last.imageData == item.imageData
            if sameText || sameImage { return }
        }
        items.insert(item, at: 0)
        if items.count > 200 { items.removeLast() }
        save()
    }

    func togglePin(_ item: ClipboardItem) {
        guard let i = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[i].isPinned.toggle()
        save()
    }

    func delete(_ item: ClipboardItem) {
        items.removeAll { $0.id == item.id }
        save()
    }

    func clearUnpinned() {
        items.removeAll { !$0.isPinned }
        save()
    }

    func copyToClipboard(_ item: ClipboardItem) {
        monitor.skipNextChange()
        let pb = NSPasteboard.general
        pb.clearContents()
        switch item.type {
        case .text, .filePath:
            if let text = item.textContent { pb.setString(text, forType: .string) }
        case .image:
            if let data = item.imageData, let img = NSImage(data: data) { pb.writeObjects([img]) }
        }
    }

    private func scheduleNightlyCleanup() {
        let cal = Calendar.current
        var comps = cal.dateComponents([.year, .month, .day], from: Date())
        comps.hour = 0; comps.minute = 0; comps.second = 0
        guard let today = cal.date(from: comps),
              let tomorrow = cal.date(byAdding: .day, value: 1, to: today) else { return }
        let delay = tomorrow.timeIntervalSinceNow
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            self?.clearUnpinned()
            self?.scheduleNightlyCleanup()
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let saved = try? JSONDecoder().decode([ClipboardItem].self, from: data) else { return }
        items = saved
    }
}
