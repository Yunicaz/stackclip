import AppKit
import SwiftUI

class StatusBarController {
    private let statusItem: NSStatusItem
    private let popover = NSPopover()
    private var closeObserver: NSObjectProtocol?

    init(store: ClipboardStore) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: "Clipboard Board")
            button.action = #selector(toggle)
            button.target = self
        }

        popover.contentViewController = NSHostingController(
            rootView: ClipboardHistoryView().environmentObject(store)
        )
        popover.contentSize = NSSize(width: 320, height: 480)
        popover.behavior = .transient
        popover.animates = true

        closeObserver = NotificationCenter.default.addObserver(
            forName: .closePopover,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.popover.performClose(nil)
        }
    }

    @objc private func toggle() {
        guard let button = statusItem.button else { return }
        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }
}
