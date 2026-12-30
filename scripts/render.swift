import AppKit

let a = CommandLine.arguments
let sizes: [String: [CGFloat]] = [
  "1:1": [1800, 1800], "3:4": [1500, 2000], "4:3": [2000, 1500], "9:16": [1260, 2240],
  "16:9": [2240, 1260],
]
guard a.count == 6, let art = NSImage(contentsOfFile: a[1]), let dim = sizes[a[4]] else {
  fatalError("art.png title subtitle ratio output.png")
}
let w = dim[0]
let h = dim[1]
let side = w / h > 1.6
let tall = h / w > 1.5
let wide = w / h > 1.2
let bmp = NSBitmapImageRep(
  bitmapDataPlanes: nil, pixelsWide: Int(w), pixelsHigh: Int(h), bitsPerSample: 8,
  samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0,
  bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bmp)
NSGraphicsContext.current!.imageInterpolation = .high
NSColor.black.setFill()
NSRect(x: 0, y: 0, width: w, height: h).fill()
let m = w * 0.055
let iw = side ? w * 0.42 : w - 2 * m
let ih = side ? iw : (tall ? h * 0.484 : (wide ? h * 0.45 : h * 0.54))
let top = side ? (h - ih) / 2 : (wide ? h * 0.057 : m)
let frame = NSRect(x: m, y: h - top - ih, width: iw, height: ih)
let factor = min(ih / art.size.height, iw / (art.size.width * 0.57))
let aw = art.size.width * factor
let ah = art.size.height * factor

NSGraphicsContext.saveGraphicsState()
frame.clip()
if ah < ih {
  let n = Int(ceil(iw / (aw * 0.17)))
  for i in 0..<n {
    art.draw(
      in: NSRect(
        x: m + CGFloat(i) * iw / CGFloat(n), y: frame.minY, width: iw / CGFloat(n) + 1, height: ih),
      from: NSRect(x: 0, y: 0, width: art.size.width * 0.17, height: art.size.height),
      operation: .copy, fraction: 1)
  }
}
do {
  NSGraphicsContext.saveGraphicsState()
  let tr = NSAffineTransform()
  tr.translateX(by: frame.midX, yBy: frame.midY)
  tr.concat()
  let center = NSRect(x: -aw / 2, y: -ah / 2, width: aw, height: ah)
  art.draw(in: center.integral, from: .zero, operation: .copy, fraction: 1)
  if aw < iw {
    let ext = (iw - aw) / 2 + 1
    for sign in [-1.0, 1.0] {
      let strip = NSRect(
        x: sign < 0 ? 0 : art.size.width * 0.82, y: 0, width: art.size.width * 0.18,
        height: art.size.height)
      art.draw(
        in: NSRect(x: sign < 0 ? -aw / 2 - ext : aw / 2, y: -ah / 2, width: ext, height: ah),
        from: strip, operation: .copy, fraction: 1)
    }
  }
  NSGraphicsContext.restoreGraphicsState()
}
NSGraphicsContext.restoreGraphicsState()
let x = side ? w * 0.53 : m
let width = w - m - x
let region = side ? ih * 0.80 : h - top - ih - (wide ? h * 0.06 : m)
let y = side ? (h - region) / 2 : top + ih
func draw(_ str: String, _ face: String, _ maxSize: CGFloat, _ pos: CGFloat, _ bold: Bool = false) {
  let lines = str.components(separatedBy: "|")
  var size = maxSize
  let limit: CGFloat = a[3].isEmpty ? 0.75 : (bold ? 0.38 : 0.30)
  while size >= 10 {
    let font = NSFont(name: face, size: size) ?? NSFont.systemFont(ofSize: size)
    var att: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor.white]
    if bold { att[.strokeWidth] = -2.7 }
    let dims = lines.map { ($0 as NSString).size(withAttributes: att) }
    if dims.allSatisfy({ $0.width <= width * 0.995 })
      && size * CGFloat(lines.count) <= region * limit
    {
      for (i, l) in lines.enumerated() {
        let cy = h - y - region * pos - (CGFloat(i) - CGFloat(lines.count - 1) / 2) * size * 1.20
        (l as NSString).draw(at: NSPoint(x: x, y: cy - dims[i].height / 2), withAttributes: att)
      }
      return
    }
    size -= 1
  }
  fatalError("Shorten the text or split it with |")
}
draw(a[2], "PingFangSC-Semibold", width * 0.124, a[3].isEmpty ? 0.5 : 0.31, true)
if !a[3].isEmpty { draw(a[3], "AvenirNext-Medium", width * 0.055, 0.733) }
try bmp.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: a[5]))
