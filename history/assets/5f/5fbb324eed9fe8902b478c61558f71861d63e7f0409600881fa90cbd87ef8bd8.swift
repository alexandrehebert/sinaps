// From epsilon/: swift -module-cache-path /tmp/sinaps-swift-cache art/source/round-17-arena/canopy/review-v2.swift
// Compare native engine captures; only crop and uniformly enlarge existing pixels.
import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

let folder = "art/previews/round-17-arena/canopy-v2/"
let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
let mode = CGImageAlphaInfo.premultipliedLast.rawValue
func read(_ path: String) -> CGImage {
    let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil)!
    return CGImageSourceCreateImageAtIndex(source, 0, nil)!
}
func bytes(_ image: CGImage) -> [UInt8] {
    var result = [UInt8](repeating: 0, count: image.width * image.height * 4)
    result.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: image.width, height: image.height,
                                bitsPerComponent: 8, bytesPerRow: image.width * 4,
                                space: colorSpace, bitmapInfo: mode)!
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    }
    return result
}
func difference(_ before: CGImage, _ after: CGImage, allowed: CGRect) -> [String: Any] {
    precondition(before.width == 744 && before.height == 764)
    precondition(after.width == before.width && after.height == before.height)
    let old = bytes(before), new = bytes(after)
    var count = 0, minX = 744, minY = 764, maxX = -1, maxY = -1
    for y in 0..<764 {
        for x in 0..<744 {
            let offset = (y * 744 + x) * 4
            guard old[offset..<(offset + 4)] != new[offset..<(offset + 4)] else { continue }
            precondition(allowed.contains(CGPoint(x: x, y: y)), "Unexpected change at \(x),\(y)")
            count += 1
            minX = min(minX, x); minY = min(minY, y)
            maxX = max(maxX, x); maxY = max(maxY, y)
        }
    }
    precondition(count > 0)
    return ["changed_pixels": count, "bounds_xywh": [minX, minY, maxX-minX+1, maxY-minY+1],
            "identical_outside_removed_clump_and_shadow": true]
}

var report: [String: Any] = [:]
let oldCanopy = read("art/exports/arena-review-v4/forest-canopy-leaves.png")
let newCanopy = read("art/exports/arena-review-v4/forest-canopy-leaves-v2.png")
let central = CGRect(x: 280, y: 50, width: 90, height: 85)
report["export"] = difference(oldCanopy, newCanopy, allowed: central)
let alpha = bytes(newCanopy)
for y in 50..<135 {
    for x in 280..<370 { precondition(alpha[(y * 744 + x) * 4 + 3] == 0) }
}
report["central_duplicate_fully_transparent"] = true
for name in ["godot-pose-v10.png", "godot-pose-grid-v10.png", "godot-pose-no-shadows-v10.png"] {
    report[name] = difference(read(folder + "before/" + name), read(folder + "after/" + name), allowed: central)
}

let width = 656, height = 350
let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                        bytesPerRow: width * 4, space: colorSpace, bitmapInfo: mode)!
context.setFillColor(CGColor(red: 0.08, green: 0.07, blue: 0.10, alpha: 1))
context.fill(CGRect(x: 0, y: 0, width: width, height: height))
context.interpolationQuality = .none
for (index, version) in ["before", "after"].enumerated() {
    let x = 16 + index * 328
    let attributes: [NSAttributedString.Key: Any] = [
        NSAttributedString.Key(kCTFontAttributeName as String): CTFontCreateWithName("Helvetica" as CFString, 18, nil),
        NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(gray: 0.93, alpha: 1)]
    context.textPosition = CGPoint(x: x, y: 322)
    CTLineDraw(CTLineCreateWithAttributedString(NSAttributedString(string: version.capitalized + (index == 0 ? " · canopy v1" : " · canopy v2"), attributes: attributes)), context)
    let crop = read(folder + version + "/godot-pose-v10.png").cropping(to: CGRect(x: 255, y: 0, width: 148, height: 146))!
    context.draw(crop, in: CGRect(x: x, y: 12, width: 296, height: 292))
}
let destination = CGImageDestinationCreateWithURL(URL(fileURLWithPath: folder + "comparison-v2.png") as CFURL,
                                                 UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(destination, context.makeImage()!, nil)
precondition(CGImageDestinationFinalize(destination))
let json = try JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys])
try json.write(to: URL(fileURLWithPath: folder + "pixel-checks-v2.json"))
print("PASS: central duplicate removed; both side clusters and all native pixels outside its paint/shadow region are unchanged.")
print(String(data: json, encoding: .utf8)!)
