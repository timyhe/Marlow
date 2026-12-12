// Records the website's share video and still from website/share.html: the dog over a wall of task cards getting done.
// Serve website/ locally first (cd website && python3 -m http.server 4173), then:
//   swiftc -O scripts/record-share-video.swift -o /tmp/record-share && /tmp/record-share "http://localhost:4173/share.html?rec" website/assets/share/marlow.mp4 website/assets/share/marlow.jpg 6.5 5.6
// usage: record-share <url> <out.mp4> <still.jpg> <seconds> <stillAt>
import AppKit
import WebKit
import AVFoundation

let args = CommandLine.arguments
let url = URL(string: args[1])!
let outURL = URL(fileURLWithPath: args[2])
let stillURL = URL(fileURLWithPath: args[3])
let duration = Double(args[4]) ?? 6
let stillAt = Double(args[5]) ?? 4.5
let W = 1200, H = 630, fps = 30.0
let zoom: CGFloat = 2, pageW: CGFloat = CGFloat(W) * 2, pageH: CGFloat = CGFloat(H) * 2

// share.html?rec draws the scene and exposes __ready and __frame(t), which sets every animation and the dog's clock to t.
let prep = "window.__ready && __ready.then(() => 1)"

final class Rec: NSObject, WKNavigationDelegate {
  let web: WKWebView
  var rect = CGRect.zero
  var writer: AVAssetWriter!
  var input: AVAssetWriterInput!
  var adaptor: AVAssetWriterInputPixelBufferAdaptor!
  var t0 = Date()
  var nextFrame = 0
  var stillSaved = false
  init(_ w: WKWebView) { web = w }

  func webView(_ w: WKWebView, didFinish n: WKNavigation!) {
    DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
      w.callAsyncJavaScript("return await (\(prep))", arguments: [:], in: nil, in: .page) { r in
        guard case .success(let v) = r, (v as? Int) == 1 else { print("scene not ready", r); exit(1) }
        self.rect = CGRect(x: 0, y: 0, width: pageW, height: pageH)
        self.setUpWriter()
        self.capture()
      }
    }
  }

  func setUpWriter() {
    try? FileManager.default.removeItem(at: outURL)
    writer = try! AVAssetWriter(outputURL: outURL, fileType: .mp4)
    input = AVAssetWriterInput(mediaType: .video, outputSettings: [
      AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: W, AVVideoHeightKey: H,
      AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: 2_400_000, AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,
                                        AVVideoMaxKeyFrameIntervalKey: 60],
    ])
    input.expectsMediaDataInRealTime = false
    adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
      kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB, kCVPixelBufferWidthKey as String: W, kCVPixelBufferHeightKey as String: H,
    ])
    writer.add(input)
    writer.startWriting()
    writer.startSession(atSourceTime: .zero)
  }

  func capture() {
    let t = Double(nextFrame) / fps
    if t >= duration { finish(); return }
    web.evaluateJavaScript("__frame(\(t))") { _, _ in
      let cfg = WKSnapshotConfiguration()
      cfg.rect = self.rect
      cfg.snapshotWidth = NSNumber(value: W)
      self.web.takeSnapshot(with: cfg) { img, _ in
        if let img, let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) {
          self.append(cg, t)
          if !self.stillSaved, t >= stillAt { self.saveStill(cg); self.stillSaved = true }
        }
        self.nextFrame += 1
        self.capture()
      }
    }
  }

  func append(_ cg: CGImage, _ time: Double) {
    var pb: CVPixelBuffer?
    CVPixelBufferPoolCreatePixelBuffer(nil, adaptor.pixelBufferPool!, &pb)
    guard let pb else { return }
    CVPixelBufferLockBaseAddress(pb, [])
    let ctx = CGContext(data: CVPixelBufferGetBaseAddress(pb), width: W, height: H, bitsPerComponent: 8,
                        bytesPerRow: CVPixelBufferGetBytesPerRow(pb), space: CGColorSpace(name: CGColorSpace.sRGB)!,
                        bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue)!
    ctx.interpolationQuality = .high
    ctx.setFillColor(.white); ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))
    ctx.draw(cg, in: CGRect(x: 0, y: 0, width: W, height: H))
    CVPixelBufferUnlockBaseAddress(pb, [])
    while !input.isReadyForMoreMediaData { RunLoop.current.run(until: Date().addingTimeInterval(0.002)) }
    adaptor.append(pb, withPresentationTime: CMTime(seconds: time, preferredTimescale: 600))
  }

  func saveStill(_ cg: CGImage) {
    let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    ctx.interpolationQuality = .high
    ctx.setFillColor(.white); ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))
    ctx.draw(cg, in: CGRect(x: 0, y: 0, width: W, height: H))
    let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
    try! rep.representation(using: .jpeg, properties: [.compressionFactor: 0.86])!.write(to: stillURL)
  }

  func finish() {
    input.markAsFinished()
    writer.endSession(atSourceTime: CMTime(seconds: duration, preferredTimescale: 600))
    writer.finishWriting { print("saved", outURL.path, "frames", self.nextFrame); exit(self.writer.status == .completed ? 0 : 1) }
  }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let win = NSWindow(contentRect: NSRect(x: -4000, y: -4000, width: pageW, height: pageH), styleMask: [.borderless], backing: .buffered, defer: false)
let web = WKWebView(frame: NSRect(x: 0, y: 0, width: pageW, height: pageH))
win.contentView = web
web.pageZoom = zoom
win.orderFrontRegardless()
let rec = Rec(web); web.navigationDelegate = rec
web.load(URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData))
DispatchQueue.main.asyncAfter(deadline: .now() + 240) { print("timeout"); exit(1) }
app.run()
