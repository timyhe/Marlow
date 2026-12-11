// Records the website's share video and still: the hero phone and stickers coming in, then tasks getting done.
// Serve website/ locally first (cd website && python3 -m http.server 4173), then:
//   swiftc -O scripts/record-share-video.swift -o /tmp/record-share && /tmp/record-share http://localhost:4173/ website/assets/share/marlow.mp4 website/assets/share/marlow.jpg 6.5 5.0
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
let zoom: CGFloat = 2, pageW: CGFloat = 1280 * 2, pageH: CGFloat = 1600 * 2

let prep = """
(() => {
  document.head.insertAdjacentHTML('beforeend', `<style>
    .nav, .marquee, .hero-copy * { visibility: hidden !important; }
    body.rec-wait .hero-phone .phone, body.rec-wait .sticker { opacity: 0; }
    body.rec .hero-phone .phone { animation: rec-phone 900ms cubic-bezier(0.22, 1, 0.36, 1) both; }
    body.rec .sticker { animation: rec-sticker 520ms linear(0, 0.2 6%, 0.62 18%, 0.92 30%, 1.05 42%, 1.06 50%, 1.02 64%, 0.995 80%, 1) both; }
    @keyframes rec-phone { from { transform: translateY(140px); opacity: 0; } 40% { opacity: 1; } to { transform: none; opacity: 1; } }
    @keyframes rec-sticker { from { scale: 0.2; opacity: 0; } 30% { opacity: 1; } to { scale: 1; opacity: 1; } }
  </style>`);
  // Stop the page's own loop (a tap does that), then put every task back to not done.
  const cards = [...document.querySelectorAll('#app-grid .app-card')];
  cards[0].querySelector('.app-btn').click();
  cards.forEach((c) => { c.classList.remove('done', 'pop'); c.querySelector('.app-sub').textContent = c.dataset.time; });
  // Stickers pop on from the phone outwards, top to bottom.
  [...document.querySelectorAll('.sticker')]
    .map((s, i) => ({ s, k: parseFloat(s.style.getPropertyValue('--y')) * 10 + Math.abs(parseFloat(s.style.getPropertyValue('--x'))) / 400 }))
    .sort((a, b) => a.k - b.k)
    .forEach(({ s }, i) => { s.style.animationDelay = `${380 + i * 70}ms`; });
  document.body.classList.add('rec-wait');
  scrollTo(0, 0);
  const p = document.querySelector('.hero-phone .phone').getBoundingClientRect();
  return [p.left + p.width / 2, p.top];
})()
"""
let go = """
(() => {
  // Frames are stepped by hand: every animation is paused and set to the frame's time, so nothing depends on real time.
  const btns = [...document.querySelectorAll('#app-grid .app-btn')];
  const clicks = [2.1, 2.8, 3.5, 4.2].map((t, i) => ({ t, b: btns[i], done: false }));
  const starts = new Map();
  let last = 0;
  document.body.classList.replace('rec-wait', 'rec');
  window.__frame = (t) => {
    for (const c of clicks) if (!c.done && c.t <= t) { c.b.click(); c.done = true; last = c.t; }
    for (const a of document.getAnimations()) {
      if (!starts.has(a)) starts.set(a, last);
      a.pause();
      a.currentTime = Math.max(0, (t - starts.get(a)) * 1000);
    }
    return document.body.offsetHeight;
  };
  return 1;
})()
"""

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
      w.evaluateJavaScript(prep) { r, err in
        guard let a = r as? [Double] else { print("prep failed", err as Any); exit(1) }
        // The frame: phone centered, its top 56px down; the bottom of the phone runs off the frame.
        let cw = 960.0, ch = cw * Double(H) / Double(W); let z = Double(zoom); self.rect = CGRect(x: (a[0] - cw / 2) * z, y: (a[1] - 44) * z, width: cw * z, height: ch * z)
        print("rect", self.rect)
        self.setUpWriter()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
          w.evaluateJavaScript(go) { _, _ in self.capture() }
        }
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
