import CoreImage.CIFilterBuiltins
import SwiftUI

let appName = Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String ?? "No Refunds"

let ink = Color(red: 0.13, green: 0.12, blue: 0.15)
let paper = Color(red: 0.985, green: 0.98, blue: 0.965)

nonisolated struct TornPaper: Shape {
    func path(in rect: CGRect) -> Path {
        let teeth = 26
        let width = rect.width / CGFloat(teeth)
        var path = Path()
        path.move(to: .zero)
        path.addLine(to: CGPoint(x: rect.maxX, y: 0))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - 7))
        for tooth in (0..<teeth).reversed() {
            path.addLine(to: CGPoint(x: (CGFloat(tooth) + 0.5) * width, y: rect.maxY))
            path.addLine(to: CGPoint(x: CGFloat(tooth) * width, y: rect.maxY - 7))
        }
        path.closeSubpath()
        return path
    }
}

struct ReceiptView: View {
    let day: Day
    var hidden = Settings.hiddenApps
    var limit = Settings.appLimit

    var body: some View {
        VStack(spacing: 9) {
            Text(appName.uppercased())
                .font(.system(size: 25, weight: .black, design: .monospaced))
            Text(day.title)
            rule
            if day.apps.isEmpty {
                Text("Nothing to charge you for yet.").padding(.vertical, 12)
            } else {
                items
            }
            Text(day.verdict(hiding: hidden)).multilineTextAlignment(.center).padding(.top, 4)
            barcode
            Text("ALL TIME IS NON-REFUNDABLE").font(.system(size: 10, design: .monospaced))
        }
        .font(.system(size: 13, design: .monospaced))
        .foregroundStyle(ink)
        .padding(EdgeInsets(top: 24, leading: 22, bottom: 28, trailing: 22))
        .frame(width: 320)
        .background(TornPaper().fill(paper))
        .compositingGroup()
    }

    @ViewBuilder private var items: some View {
        let shown = day.shownApps(hiding: hidden, limit: limit)
        ForEach(shown, id: \.name) { app in
            HStack(spacing: 8) {
                Text(app.name).lineLimit(1).truncationMode(.tail)
                Spacer(minLength: 0)
                Text("x\(app.usage.opens)").fixedSize()
                Text(Day.duration(app.usage.seconds)).fixedSize().frame(width: 58, alignment: .trailing)
            }
        }
        if day.apps.count > shown.count {
            row("\(day.apps.count - shown.count) more", Day.duration(day.total - shown.reduce(0) { $0 + $1.usage.seconds }))
        }
        rule
        row("Switched apps", "x\(day.switches)")
        row("Longest focus", Day.duration(day.longestFocus))
        if let screenOn = day.screenOn { row("Screen on", Day.duration(screenOn)) }
        if let battery = day.batteryUsed, battery > 0 { row("Battery used", "\(battery)%") }
        rule
        row("TOTAL", Day.duration(day.total)).font(.system(size: 19, weight: .bold, design: .monospaced))
        row("Paid with", "1 human")
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text(value)
        }
    }

    private var rule: some View {
        Line().stroke(ink, style: StrokeStyle(lineWidth: 1, dash: [5, 4])).frame(height: 1).padding(.vertical, 3)
    }

    @ViewBuilder private var barcode: some View {
        if let image = Self.barcodeImage(day.date) {
            Image(decorative: image, scale: 1)
                .interpolation(.none)
                .resizable()
                .frame(width: 210, height: 42)
                .blendMode(.multiply)
                .padding(.top, 6)
        }
    }

    private static func barcodeImage(_ text: String) -> CGImage? {
        let filter = CIFilter.code128BarcodeGenerator()
        filter.message = Data(text.utf8)
        filter.quietSpace = 0
        guard let output = filter.outputImage else { return nil }
        return CIContext().createCGImage(output, from: output.extent)
    }
}

nonisolated struct Line: Shape {
    func path(in rect: CGRect) -> Path {
        Path { $0.move(to: CGPoint(x: 0, y: rect.midY)); $0.addLine(to: CGPoint(x: rect.maxX, y: rect.midY)) }
    }
}
