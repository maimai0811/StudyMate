#!/usr/bin/env swift
// Xuất từng màn hình trong mockups/index.html ra PNG (ảnh @2x) vào thư mục screens/.
// Cách chạy (từ thư mục gốc dự án):
//   swift docs/design/export-screens.swift

import AppKit
import WebKit

let screens = [
    "today", "schedule", "course-form", "assignments", "assignment-form",
    "focus", "statistics", "settings", "widgets", "today-dark",
]

let designDir = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
let mockupURL = designDir.appendingPathComponent("mockups/index.html")
let outputDir = designDir.appendingPathComponent("screens")
let viewportSize = NSSize(width: 413, height: 872)

final class Exporter: NSObject, WKNavigationDelegate {
    private let webView: WKWebView
    private let window: NSWindow
    private var queue: [(index: Int, name: String)]

    override init() {
        webView = WKWebView(frame: NSRect(origin: .zero, size: viewportSize))
        window = NSWindow(
            contentRect: NSRect(origin: NSPoint(x: -10_000, y: -10_000), size: viewportSize),
            styleMask: .borderless, backing: .buffered, defer: false
        )
        queue = Array(screens.enumerated().map { (index: $0.offset + 1, name: $0.element) })
        super.init()
        window.contentView = webView
        window.orderBack(nil)
        webView.navigationDelegate = self
        try? FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)
    }

    func start() {
        webView.loadFileURL(mockupURL, allowingReadAccessTo: designDir)
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        exportNext()
    }

    private func exportNext() {
        guard let item = queue.first else {
            print("Đã xuất \(screens.count) màn hình vào \(outputDir.path)")
            NSApp.terminate(nil)
            return
        }
        webView.evaluateJavaScript("showScreen('\(item.name)'); window.scrollTo(0, 0);") { _, _ in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { self.snapshot() }
        }
    }

    private func snapshot() {
        let item = queue.removeFirst()
        let config = WKSnapshotConfiguration()
        config.rect = NSRect(origin: .zero, size: viewportSize)
        config.snapshotWidth = NSNumber(value: Double(viewportSize.width * 2))

        webView.takeSnapshot(with: config) { image, error in
            if let image, let tiff = image.tiffRepresentation,
               let png = NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:]) {
                let fileName = String(format: "%02d-%@.png", item.index, item.name)
                try? png.write(to: outputDir.appendingPathComponent(fileName))
                print("✓ \(fileName)")
            } else {
                print("✗ \(item.name): \(error?.localizedDescription ?? "unknown error")")
            }
            self.exportNext()
        }
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.prohibited)
let exporter = Exporter()
exporter.start()
app.run()
