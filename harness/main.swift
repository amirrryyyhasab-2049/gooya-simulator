import Foundation

// تست کد واقعی استخراج PDF اپ گویا روی یک فایل PDF.
// این برنامه از همان فایل‌های Swift خود اپ ساخته می‌شود.

let args = CommandLine.arguments
guard args.count > 1 else {
    print("usage: pdfharness file.pdf")
    exit(2)
}

let url = URL(fileURLWithPath: args[1])
let started = Date()

do {
    let out = try PdfTextExtractor.extract(from: url, progress: { done, total in
        FileHandle.standardError.write("progress \(done)/\(total)\n".data(using: .utf8)!)
    })
    let ms = Int(Date().timeIntervalSince(started) * 1000)
    print("RESULT ok")
    print("PAGES \(out.pageCount)")
    print("WORDS \(out.wordCount)")
    print("CHARS \(out.text.count)")
    print("MS \(ms)")
    print("---TEXT-START---")
    print(out.text)
    print("---TEXT-END---")
} catch let e as PdfImportError {
    print("RESULT error \(e.logName)")
    exit(1)
} catch {
    print("RESULT error unknown")
    exit(1)
}
