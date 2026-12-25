import SwiftUI

struct ShareCard: View {
    let day: Day

    var body: some View {
        ReceiptView(day: day)
            .shadow(color: .black.opacity(0.28), radius: 14, y: 8)
            .padding(44)
            .background(Color(red: 0.42, green: 0.78, blue: 0.98))
    }

    static func png(_ day: Day) -> Data? {
        let renderer = ImageRenderer(content: ShareCard(day: day))
        renderer.scale = 3
        guard let image = renderer.cgImage else { return nil }
        return NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])
    }

    static func pdf(_ day: Day) -> Data? {
        let data = NSMutableData()
        ImageRenderer(content: ShareCard(day: day)).render { size, draw in
            var page = CGRect(origin: .zero, size: size)
            guard let consumer = CGDataConsumer(data: data),
                  let context = CGContext(consumer: consumer, mediaBox: &page, nil) else { return }
            context.beginPDFPage(nil)
            draw(context)
            context.endPDFPage()
            context.closePDF()
        }
        return data.length > 0 ? data as Data : nil
    }

    static func save(_ day: Day) -> Bool {
        guard let data = Settings.saveAsPDF ? pdf(day) : png(day) else { return false }
        let name = "\(appName) \(day.date).\(Settings.saveAsPDF ? "pdf" : "png")"
        do {
            try data.write(to: URL(filePath: Settings.saveFolder).appending(path: name), options: .atomic)
            return true
        } catch {
            log.error("Could not save the receipt file: \(error)")
            return false
        }
    }
}
