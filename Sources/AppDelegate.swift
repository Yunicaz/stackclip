import AppKit

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusBarController: StatusBarController!
    private let monitor = ClipboardMonitor()
    private lazy var store = ClipboardStore(monitor: monitor)

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        monitor.onNewItem = { [weak self] item in
            DispatchQueue.main.async { self?.store.addItem(item) }
        }
        monitor.start()

        statusBarController = StatusBarController(store: store)
    }

    func applicationWillTerminate(_ notification: Notification) {
        monitor.stop()
    }
}
