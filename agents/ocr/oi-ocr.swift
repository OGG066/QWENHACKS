// oi-ocr: resim (png/jpg/heic/tiff...) ya da PDF'teki yaziyi macOS Vision ile okur (Turkce + Ingilizce). Cevrimdisi.
// Kullanim: oi-ocr dosya [azami_sayfa]  -> metin stdout (PDF sayfalari "\f" ile ayrilir)
import Foundation
import PDFKit
import Vision
import AppKit

func recognize(_ cg: CGImage) -> String {
    let req = VNRecognizeTextRequest()
    req.recognitionLevel = .accurate
    req.recognitionLanguages = ["tr-TR", "en-US"]
    req.usesLanguageCorrection = true
    try? VNImageRequestHandler(cgImage: cg, options: [:]).perform([req])
    return (req.results ?? []).compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
}

let args = CommandLine.arguments
guard args.count >= 2 else {
    FileHandle.standardError.write("kullanim: oi-ocr dosya [azami_sayfa]\n".data(using: .utf8)!); exit(1)
}
let url = URL(fileURLWithPath: (args[1] as NSString).expandingTildeInPath)
let maxPages = args.count >= 3 ? (Int(args[2]) ?? 30) : 30

if url.pathExtension.lowercased() == "pdf", let doc = PDFDocument(url: url) {
    let n = min(doc.pageCount, maxPages)
    for i in 0..<n {
        guard let page = doc.page(at: i) else { continue }
        let box = page.bounds(for: .mediaBox)
        let img = page.thumbnail(of: CGSize(width: box.width * 2.5, height: box.height * 2.5), for: .mediaBox)
        if let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) { print(recognize(cg)) }
        if i < n - 1 { print("\u{0C}") }
    }
} else if let img = NSImage(contentsOf: url), let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) {
    print(recognize(cg))
} else {
    FileHandle.standardError.write("acilamadi: \(url.path)\n".data(using: .utf8)!); exit(2)
}
