// Run from epsilon/: swift tools/pack_arena_charlie.swift <assembled source PNG>
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let output = "art/exports/arena-review-v1"
let bodyWidth = 30
let cellSize = 48
let alphaCutoff: UInt8 = 240
let colorSpace = CGColorSpaceCreateDeviceRGB()
let alphaInfo = CGImageAlphaInfo.premultipliedLast.rawValue

guard CommandLine.arguments.count == 2 else {
    fatalError("Specify the path to the assembled East source PNG")
}
let path = CommandLine.arguments[1]
let sourceURL = URL(fileURLWithPath: path)
guard let imageFile = CGImageSourceCreateWithURL(sourceURL as CFURL, nil),
      let source = CGImageSourceCreateImageAtIndex(imageFile, 0, nil) else {
    fatalError("Could not read \(path)")
}
let sourceWidth = source.width
let sourceHeight = source.height
var pixels = [UInt8](repeating: 0, count: sourceWidth * sourceHeight * 4)
pixels.withUnsafeMutableBytes { bytes in
    let context = CGContext(data: bytes.baseAddress, width: sourceWidth, height: sourceHeight,
                            bitsPerComponent: 8, bytesPerRow: sourceWidth * 4,
                            space: colorSpace, bitmapInfo: alphaInfo)!
    context.draw(source, in: CGRect(x: 0, y: 0, width: sourceWidth, height: sourceHeight))
}

var left = sourceWidth, top = sourceHeight, right = -1, bottom = -1
for y in 0..<sourceHeight {
    for x in 0..<sourceWidth where pixels[(y * sourceWidth + x) * 4 + 3] >= alphaCutoff {
        left = min(left, x)
        top = min(top, y)
        right = max(right, x)
        bottom = max(bottom, y)
    }
}
precondition(left < right && top < bottom && left > 0 && right < sourceWidth - 1)
let sectionX = (left + right) / 2
let bodySection = (top...bottom).filter { pixels[($0 * sourceWidth + sectionX) * 4 + 3] >= alphaCutoff }
guard let sectionTop = bodySection.first, let sectionBottom = bodySection.last else {
    fatalError("The torso does not cross the center of the source sprite")
}
let sourceBodyWidth = sectionBottom - sectionTop + 1
let scale = Double(bodyWidth) / Double(sourceBodyWidth)
let width = Int((Double(right - left + 1) * scale).rounded())
let height = Int((Double(bottom - top + 1) * scale).rounded())
var exported = [UInt8](repeating: 0, count: width * height * 4)
var visible = 0
for y in 0..<height {
    let sourceY = min(bottom, top + Int((Double(y) + 0.5) / scale))
    for x in 0..<width {
        let sourceX = min(right, left + Int((Double(x) + 0.5) / scale))
        let start = (sourceY * sourceWidth + sourceX) * 4
        if pixels[start + 3] >= alphaCutoff {
            let index = (y * width + x) * 4
            exported[index..<(index + 4)] = pixels[start..<(start + 4)]
            visible += 1
        }
    }
}
precondition(visible > 0 && visible < width * height)
let anchor = [width - 19, Int((Double(sectionTop + sectionBottom) * 0.5 - Double(top)) * scale + 0.5)]
precondition(anchor[0] >= 0 && anchor[1] >= 0 && anchor[1] < height)

try FileManager.default.createDirectory(atPath: output, withIntermediateDirectories: true)
let frame = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                    bytesPerRow: width * 4, space: colorSpace, bitmapInfo: CGBitmapInfo(rawValue: alphaInfo),
                    provider: CGDataProvider(data: Data(exported) as CFData)!, decode: nil,
                    shouldInterpolate: false, intent: .defaultIntent)!
let target = URL(fileURLWithPath: "\(output)/charlie-east.png")
let destination = CGImageDestinationCreateWithURL(target as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(destination, frame, nil)
precondition(CGImageDestinationFinalize(destination))

let metadata: [String: Any] = [
    "anchor": anchor, "body_width": bodyWidth, "cell_size": cellSize,
    "size": [width, height], "source": path, "source_body_width": sourceBodyWidth,
    "crop": [left, top, right - left + 1, bottom - top + 1], "scale": scale,
    "status": "static_east_review", "anchor_method": "ground on torso centerline at 19px behind sprite nose"
]
let json = try JSONSerialization.data(withJSONObject: metadata, options: [.prettyPrinted, .sortedKeys])
try json.write(to: URL(fileURLWithPath: "\(output)/charlie-east.json"))

let saved = CGImageSourceCreateWithURL(target as CFURL, nil)!
let savedFrame = CGImageSourceCreateImageAtIndex(saved, 0, nil)!
precondition(savedFrame.width == width && savedFrame.height == height)
print("PASS: East \(width)×\(height), body \(sourceBodyWidth)→\(bodyWidth), ground anchor \(anchor), \(visible) visible pixels")
