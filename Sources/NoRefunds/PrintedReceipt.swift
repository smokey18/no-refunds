import SwiftUI

struct PrintedReceipt: View {
    let day: Day
    let height: CGFloat
    let problem: String?
    let close: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var out = false
    @State private var copyLabel = "Copy image"

    var body: some View {
        VStack(spacing: 14) {
            ReceiptView(day: day)
                .offset(y: out ? 0 : -height)
                .frame(height: height, alignment: .top)
                .clipped()
                .shadow(color: .black.opacity(0.3), radius: 10, y: 5)
            if let problem {
                Text(problem)
                    .font(.system(size: 12))
                    .foregroundStyle(ink)
                    .multilineTextAlignment(.center)
                    .padding(10)
                    .frame(width: 320)
                    .background(RoundedRectangle(cornerRadius: 10).fill(paper))
            }
            HStack(spacing: 10) {
                button(copyLabel, action: copy)
                button("Close", action: close)
            }
            .opacity(out ? 1 : 0)
        }
        .padding(EdgeInsets(top: 0, leading: 24, bottom: 24, trailing: 24))
        .onAppear {
            withAnimation(reduceMotion ? nil : .linear(duration: 1.8)) { out = true }
        }
    }

    private func button(_ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 9)
                .background(Capsule().fill(ink))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func copy() {
        guard let png = ShareCard.png(day) else {
            copyLabel = "Couldn't copy"
            return
        }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setData(png, forType: .png)
        copyLabel = "Copied"
    }
}
