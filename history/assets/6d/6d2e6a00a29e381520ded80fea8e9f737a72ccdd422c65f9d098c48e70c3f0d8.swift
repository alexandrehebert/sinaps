// From epsilon/: swift -module-cache-path /tmp/sinaps-swift-cache art/source/round-17-arena/wall-shadow-v11/review.swift
// Pixel checks and uniformly enlarged crops of native Godot frames; no artwork is drawn.
import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

let folder = "art/previews/round-17-arena/wall-shadow-v11/"
let space = CGColorSpace(name: CGColorSpace.sRGB)!
let mode = CGImageAlphaInfo.premultipliedLast.rawValue
func read(_ path: String) -> CGImage {
    let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil)!
    return CGImageSourceCreateImageAtIndex(source, 0, nil)!
}
func bytes(_ image: CGImage) -> [UInt8] {
    precondition(image.width == 744 && image.height == 764)
    var result = [UInt8](repeating: 0, count: 744 * 764 * 4)
    result.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: 744, height: 764,
                                bitsPerComponent: 8, bytesPerRow: 744 * 4,
                                space: space, bitmapInfo: mode)!
        context.draw(image, in: CGRect(x: 0, y: 0, width: 744, height: 764))
    }
    return result
}
func mean(_ pixels: [UInt8], origin: (Int, Int)) -> [Double] {
    // Equal 40 × 10 px spans under unobstructed masonry, excluding moss and wall paint.
    var sum = [Double](repeating: 0, count: 3)
    for y in 53..<63 {
        for x in 80..<120 {
            let index = ((origin.1 + y) * 744 + origin.0 + x) * 4
            for channel in 0..<3 { sum[channel] += Double(pixels[index + channel]) / 400 }
        }
    }
    return sum
}
func luma(_ rgb: [Double]) -> Double { rgb[0] * 0.2126 + rgb[1] * 0.7152 + rgb[2] * 0.0722 }
var report: [String: Any] = [:]
for name in ["godot-pose-v10.png", "godot-pose-grid-v10.png", "godot-pose-no-shadows-v10.png"] {
    let before = bytes(read(folder + "before/" + name)), after = bytes(read(folder + "after/" + name))
    var changed = 0
    for y in 0..<764 {
        for x in 0..<744 {
            let index = (y * 744 + x) * 4
            if before[index..<(index + 4)] == after[index..<(index + 4)] { continue }
            precondition((36..<228).contains(x) && (670..<688).contains(y), "Change outside lower receiver")
            changed += 1
        }
    }
    precondition(changed > 0)
    report[name] = ["changed_pixels": changed, "identical_outside_bottom_receiver": true,
                    "top_wall_unchanged": true]
}
let before = bytes(read(folder + "before/godot-pose-v10.png"))
let after = bytes(read(folder + "after/godot-pose-v10.png"))
let reference = mean(before, origin: (462, 90))
let oldBottom = mean(before, origin: (30, 618)), newBottom = mean(after, origin: (30, 618))
let oldGap = abs(luma(reference) - luma(oldBottom)), newGap = abs(luma(reference) - luma(newBottom))
precondition(newGap < 4 && newGap < oldGap * 0.3, "Bottom shadow still differs too strongly from top")
report["shade_comparison"] = ["top_mean_rgb": reference, "bottom_before_mean_rgb": oldBottom,
    "bottom_after_mean_rgb": newBottom, "luma_gap_before": oldGap, "luma_gap_after": newGap,
    "note": "0–255 sRGB sample values; residual variation comes from distinct painted floor tiles."]

let width = 1328, height = 230
let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                        bytesPerRow: width * 4, space: space, bitmapInfo: mode)!
context.setFillColor(CGColor(red: 0.08, green: 0.07, blue: 0.10, alpha: 1))
context.fill(CGRect(x: 0, y: 0, width: width, height: height))
context.interpolationQuality = .none
let panels = [("Top wall · reference", "before", CGRect(x: 462, y: 88, width: 216, height: 88)),
              ("Bottom wall · before", "before", CGRect(x: 30, y: 616, width: 216, height: 88)),
              ("Bottom wall · v11", "after", CGRect(x: 30, y: 616, width: 216, height: 88))]
for (index, panel) in panels.enumerated() {
    let x = 8 + index * 444
    let attributes: [NSAttributedString.Key: Any] = [
        NSAttributedString.Key(kCTFontAttributeName as String): CTFontCreateWithName("Helvetica" as CFString, 18, nil),
        NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(gray: 0.93, alpha: 1)]
    context.textPosition = CGPoint(x: x, y: 204)
    CTLineDraw(CTLineCreateWithAttributedString(NSAttributedString(string: panel.0, attributes: attributes)), context)
    let crop = read(folder + panel.1 + "/godot-pose-v10.png").cropping(to: panel.2)!
    context.draw(crop, in: CGRect(x: x, y: 10, width: 432, height: 176))
}
let destination = CGImageDestinationCreateWithURL(URL(fileURLWithPath: folder + "comparison-v11.png") as CFURL,
                                                 UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(destination, context.makeImage()!, nil)
precondition(CGImageDestinationFinalize(destination))
let json = try JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys])
try json.write(to: URL(fileURLWithPath: folder + "pixel-checks-v11.json"))
print("PASS: localized receiver correction, unchanged top wall; shadow shade luma gap \(oldGap) → \(newGap).")
print(String(data: json, encoding: .utf8)!)
