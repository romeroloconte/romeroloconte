// Banners del perfil de GitHub, calcados a la portada de producción.
// Uso: gen <carpeta de salida> <carpeta de fuentes>
import Foundation
import CoreText
let out = CommandLine.arguments[1], fonts = CommandLine.arguments[2]
func f(_ v: CGFloat) -> String { String(format: "%.2f", Double(v)) }
func desc(_ file: String) -> CTFontDescriptor { (CTFontManagerCreateFontDescriptorsFromURL(URL(fileURLWithPath: fonts + "/" + file) as CFURL) as! [CTFontDescriptor])[0] }
let interDesc = desc("Inter.ttf")
func inter(_ size: CGFloat, _ wght: Int) -> CTFont {
  var d = CTFontDescriptorCreateCopyWithVariation(interDesc, NSNumber(value: 0x6F70737A), min(32, max(14, size)))
  d = CTFontDescriptorCreateCopyWithVariation(d, NSNumber(value: 0x77676874), CGFloat(wght))
  return CTFontCreateWithFontDescriptor(d, size, nil)
}
let clash = CTFontCreateWithFontDescriptor(desc("ClashDisplay-Semibold.otf"), 56, nil)
func line(_ s: String, _ ft: CTFont, _ x0: CGFloat, _ y: CGFloat, _ track: CGFloat) -> [(String, CGFloat, CGFloat)] {
  var a: [CFString: Any] = [kCTFontAttributeName: ft]
  if track != 0 { a[kCTKernAttributeName] = track }
  let l = CTLineCreateWithAttributedString(CFAttributedStringCreate(nil, s as CFString, a as CFDictionary)!)
  var r: [(String, CGFloat, CGFloat)] = []
  for run in CTLineGetGlyphRuns(l) as! [CTRun] {
    let n = CTRunGetGlyphCount(run)
    var gs = [CGGlyph](repeating: 0, count: n); var ps = [CGPoint](repeating: .zero, count: n); var ad = [CGSize](repeating: .zero, count: n)
    CTRunGetGlyphs(run, CFRange(), &gs); CTRunGetPositions(run, CFRange(), &ps); CTRunGetAdvances(run, CFRange(), &ad)
    let rf = (CTRunGetAttributes(run) as NSDictionary)[kCTFontAttributeName as String] as! CTFont
    for i in 0..<n {
      var d = ""
      var t = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: x0 + ps[i].x, ty: y)
      if let p = CTFontCreatePathForGlyph(rf, gs[i], &t) {
        p.applyWithBlock { e in
          let k = e.pointee; let q = k.points
          func pt(_ j: Int) -> String { f(q[j].x) + " " + f(q[j].y) }
          switch k.type {
            case .moveToPoint: d += "M" + pt(0)
            case .addLineToPoint: d += "L" + pt(0)
            case .addQuadCurveToPoint: d += "Q" + pt(0) + " " + pt(1)
            case .addCurveToPoint: d += "C" + pt(0) + " " + pt(1) + " " + pt(2)
            case .closeSubpath: d += "Z"
            @unknown default: break
          }
        }
      }
      r.append((d, x0 + ps[i].x, ad[i].width))
    }
  }
  return r
}
let accents = ["#EDEDED", "#DCDCDC", "#8A8A8A", "#6B6B6B", "#4B4B4B"]
let swaps = Array("aX7%k#R?e<m&Z}2/")
for (name, bg, fg, sub, muted, rule, big, track) in [
  ("dark", "#000000", "#FFFFFF", "#DCDCDC", "#8A8A8A", "#FFFFFF29", inter(56, 500), CGFloat(-1.12)),
  ("light", "#FFFFFF", "#000000", "#4B4B4B", "#6B6B6B", "#00000029", clash, CGFloat(-0.28))] {
  var css = ""; var art = ""; var boxes = ""
  var seed: UInt64 = 7
  func rnd(_ m: Int) -> Int { seed = seed &* 6364136223846793005 &+ 1442695040888963407; return Int((seed >> 33) % UInt64(m)) }
  for (li, (text, y)) in [("Luis Romero Loconte", CGFloat(99)), ("UX & Visual Designer", CGFloat(161))].enumerated() {
    let gl = line(text, big, 48, y, track)
    let mid = Double(gl.count - 1) / 2
    let top: CGFloat = li == 0 ? 48 : 109.6
    for (i, g) in gl.enumerated() where !g.0.isEmpty {
      let c = rnd(5)
      let dl = String(format: "%.2fs", 1.0 + Double(li) * 2.5 + abs(Double(i) - mid) * 0.03)
      let st = "style=\"animation-delay:\(dl)\""
      let swap = rnd(2) == 1
      art += "<g class=\"c\(c)\" \(st)><path \(swap ? "class=\"o\" \(st) " : "")d=\"\(g.0)\"/>"
      if swap {
        let alt = line(String(swaps[rnd(swaps.count)]), big, g.1, y, 0)
        art += "<path class=\"a\" \(st) d=\"\(alt.map { $0.0 }.joined())\"/>"
      }
      if rnd(3) == 1 {
        for lg in line("\u{25B3}x = \(Int(g.2.rounded()))px", inter(12, 400), g.1, top + 72, 0) where !lg.0.isEmpty { art += "<path class=\"a\" \(st) d=\"\(lg.0)\"/>" }
        boxes += "<rect class=\"a\" \(st) x=\"\(f(g.1))\" y=\"\(f(top))\" width=\"\(f(g.2))\" height=\"61.6\" fill=\"none\" stroke=\"\(accents[rnd(5)])\"/>\n"
      }
      art += "</g>\n"
    }
  }
  art += boxes
  for (i, a) in accents.enumerated() { css += ".c\(i){animation:k\(i) 8s infinite}@keyframes k\(i){0%{fill:\(fg);animation-timing-function:cubic-bezier(.215,.61,.355,1)}3.75%{fill:\(a);animation-timing-function:cubic-bezier(.645,0,.785,.39)}7.5%,100%{fill:\(fg)}}\n" }
  css += ".a{opacity:0;animation:s 8s step-end infinite}@keyframes s{0%{opacity:1}7.5%,100%{opacity:0}}\n.o{animation:o 8s step-end infinite}@keyframes o{0%{opacity:0}7.5%,100%{opacity:1}}\n@media (prefers-reduced-motion:reduce){*{animation:none!important}}\n"
  var s = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"736\" height=\"406\" viewBox=\"0 0 736 406\" role=\"img\" aria-label=\"Luis Romero Loconte, UX and Visual Designer. I turn complex products into clear, consistent design systems. Open to collaborations. Valencia, Spain.\">\n<style>\n\(css)</style>\n<rect width=\"736\" height=\"406\" fill=\"\(bg)\"/>\n<g fill=\"\(fg)\">\n\(art)</g>\n"
  func text(_ t: String, _ ft: CTFont, _ x: CGFloat, _ y: CGFloat, _ col: String) { for g in line(t, ft, x, y, 0) where !g.0.isEmpty { s += "<path fill=\"\(col)\" d=\"\(g.0)\"/>\n" } }
  text("I TURN COMPLEX PRODUCTS INTO CLEAR, CONSISTENT DESIGN SYSTEMS.", inter(16, 400), 48, 212, sub)
  text("OPEN TO COLLABORATIONS", inter(12, 400), 48, 264, muted)
  text("VALENCIA, SPAIN", inter(12, 400), 48, 280, muted)
  for y in ["235.5", "317.5", "357.5"] { s += "<path stroke=\"\(rule)\" d=\"M48 \(y)H688\"/>\n" }
  text("[Projects]", inter(12, 400), 48, 342, fg)
  let ar = line("\u{2198}", inter(12, 400), 0, 0, 0)[0].2
  text("\u{2198}", inter(12, 400), 688 - ar, 342, fg)
  s += "</svg>\n"
  try! s.write(toFile: out + "/banner-\(name).svg", atomically: true, encoding: .utf8)
}
