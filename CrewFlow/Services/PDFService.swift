import UIKit

struct PDFService {
    static func generateInvoicePDF(invoice: Invoice, clientName: String, userName: String) -> Data {
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 612, height: 792))

        return renderer.pdfData { context in
            context.beginPage()
            let page = context.pdfContextBounds

            // Title
            let titleAttr: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 28, weight: .bold)]
            "INVOICE".draw(at: CGPoint(x: 40, y: 40), withAttributes: titleAttr)

            // Invoice number + dates
            let infoAttr: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 12), .foregroundColor: UIColor.gray]
            let boldAttr: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 12, weight: .semibold)]

            var y: CGFloat = 80
            "\(invoice.invoiceNumber)".draw(at: CGPoint(x: 40, y: y), withAttributes: boldAttr)

            let dateFormatter = DateFormatter()
            dateFormatter.dateStyle = .medium

            y += 20
            "Issued: \(dateFormatter.string(from: invoice.issueDate))".draw(at: CGPoint(x: 40, y: y), withAttributes: infoAttr)
            y += 16
            "Due: \(dateFormatter.string(from: invoice.dueDate))".draw(at: CGPoint(x: 40, y: y), withAttributes: infoAttr)

            // From / To
            y += 30
            "From".draw(at: CGPoint(x: 40, y: y), withAttributes: infoAttr)
            "Bill To".draw(at: CGPoint(x: 320, y: y), withAttributes: infoAttr)
            y += 16
            userName.draw(at: CGPoint(x: 40, y: y), withAttributes: boldAttr)
            clientName.draw(at: CGPoint(x: 320, y: y), withAttributes: boldAttr)

            // Line items header
            y += 40
            let headerAttr: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 10, weight: .semibold), .foregroundColor: UIColor.gray]
            "Description".draw(at: CGPoint(x: 40, y: y), withAttributes: headerAttr)
            "Qty".draw(at: CGPoint(x: 370, y: y), withAttributes: headerAttr)
            "Price".draw(at: CGPoint(x: 420, y: y), withAttributes: headerAttr)
            "Total".draw(at: CGPoint(x: 500, y: y), withAttributes: headerAttr)

            y += 6
            let line = UIBezierPath()
            line.move(to: CGPoint(x: 40, y: y + 10))
            line.addLine(to: CGPoint(x: page.width - 40, y: y + 10))
            UIColor.lightGray.setStroke()
            line.lineWidth = 0.5
            line.stroke()

            // Items
            y += 16
            let itemAttr: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 11)]
            for item in invoice.items {
                item.description.draw(at: CGPoint(x: 40, y: y), withAttributes: itemAttr)
                String(format: "%.0f", item.quantity).draw(at: CGPoint(x: 370, y: y), withAttributes: itemAttr)
                String(format: "$%.2f", item.unitPrice).draw(at: CGPoint(x: 420, y: y), withAttributes: itemAttr)
                String(format: "$%.2f", item.total).draw(at: CGPoint(x: 500, y: y), withAttributes: itemAttr)
                y += 20
            }

            // Total
            y += 10
            let totalLine = UIBezierPath()
            totalLine.move(to: CGPoint(x: 400, y: y))
            totalLine.addLine(to: CGPoint(x: page.width - 40, y: y))
            totalLine.stroke()

            y += 10
            let totalAttr: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 14, weight: .bold)]
            "Total".draw(at: CGPoint(x: 420, y: y), withAttributes: totalAttr)
            String(format: "$%.2f", invoice.total).draw(at: CGPoint(x: 500, y: y), withAttributes: totalAttr)

            // Notes
            if !invoice.notes.isEmpty {
                y += 40
                "Notes".draw(at: CGPoint(x: 40, y: y), withAttributes: headerAttr)
                y += 16
                invoice.notes.draw(at: CGPoint(x: 40, y: y), withAttributes: itemAttr)
            }
        }
    }
}
