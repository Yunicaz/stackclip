import SwiftUI
import AppKit

extension Notification.Name {
    static let closePopover = Notification.Name("closeClipboardPopover")
}

struct ClipboardItemRow: View {
    let item: ClipboardItem
    @EnvironmentObject var store: ClipboardStore
    @State private var isHovered = false
    @State private var copied = false

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            typeIcon
            content
            Spacer(minLength: 0)
            trailingView
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(isHovered ? Color.accentColor.opacity(0.08) : Color.clear)
        .contentShape(Rectangle())
        .onHover { isHovered = $0 }
        .onTapGesture { copyItem() }
    }

    private var typeIcon: some View {
        let (name, color): (String, Color) = {
            switch item.type {
            case .text: return ("text.alignleft", .blue)
            case .image: return ("photo", .purple)
            case .filePath: return ("folder", .orange)
            }
        }()
        return Image(systemName: name)
            .foregroundColor(color)
            .frame(width: 16, height: 16)
            .padding(.top, 2)
    }

    @ViewBuilder
    private var content: some View {
        VStack(alignment: .leading, spacing: 3) {
            if item.type == .image, let data = item.imageData, let nsImg = NSImage(data: data) {
                Image(nsImage: nsImg)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 80)
                    .cornerRadius(4)
            } else {
                Text(item.displayText)
                    .font(.system(.caption, design: .monospaced))
                    .lineLimit(3)
                    .foregroundColor(.primary)
            }
            Text(timeAgo)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }

    @ViewBuilder
    private var trailingView: some View {
        if isHovered {
            HStack(spacing: 6) {
                Button { copyItem() } label: {
                    Image(systemName: copied ? "checkmark" : "doc.on.doc")
                        .foregroundColor(copied ? .green : .secondary)
                }
                .buttonStyle(.plain)

                Button { store.togglePin(item) } label: {
                    Image(systemName: item.isPinned ? "pin.slash" : "pin")
                        .foregroundColor(item.isPinned ? .accentColor : .secondary)
                }
                .buttonStyle(.plain)

                Button { store.delete(item) } label: {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
                .buttonStyle(.plain)
            }
            .font(.caption)
        } else if item.isPinned {
            Image(systemName: "pin.fill")
                .font(.caption)
                .foregroundColor(.accentColor)
        }
    }

    private func copyItem() {
        store.copyToClipboard(item)
        withAnimation { copied = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation { copied = false }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            NotificationCenter.default.post(name: .closePopover, object: nil)
        }
    }

    private var timeAgo: String {
        let s = Date().timeIntervalSince(item.createdAt)
        if s < 60 { return "刚刚" }
        if s < 3600 { return "\(Int(s / 60)) 分钟前" }
        if s < 86400 { return "\(Int(s / 3600)) 小时前" }
        return "\(Int(s / 86400)) 天前"
    }
}
