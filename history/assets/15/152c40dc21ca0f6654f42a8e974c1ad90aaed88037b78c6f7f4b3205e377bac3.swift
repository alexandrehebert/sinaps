// Run from epsilon/: swift art/source/round-16-arena/walls/export.swift
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

struct Run {
    let name: String
    let cells: Int
    let origin: (x: Int, y: Int)
    let width: Int
    let masonry: [CGPoint]
    let foliage: [CGRect]
    let shadowRange: ClosedRange<Int>
    let shadowFoot: Int
}

let source = "art/previews/round-14-arena/audit/original-arena-v1.png"
let output = "art/exports/arena-review-v3/walls"
let height = 68
let offset = (x: -6, y: -4)
let runs = [
    Run(name: "border-top", cells: 5, origin: (350, 70), width: 252,
        masonry: [(347, 72), (349, 70), (528, 70), (531, 73), (531, 102),
                  (528, 107), (351, 107), (347, 104)].map { CGPoint(x: $0.0, y: $0.1) },
        foliage: [CGRect(x: 365, y: 103, width: 36, height: 11),
                  CGRect(x: 449, y: 104, width: 17, height: 10),
                  CGRect(x: 505, y: 103, width: 24, height: 12)],
        shadowRange: 348...532, shadowFoot: 106),
    Run(name: "border-bottom", cells: 4, origin: (26, 466), width: 206,
        masonry: [(25, 469), (27, 466), (171, 466), (174, 470), (174, 500),
                  (170, 503), (27, 503), (25, 500)].map { CGPoint(x: $0.0, y: $0.1) },
        foliage: [CGRect(x: 119, y: 499, width: 38, height: 14)],
        shadowRange: 25...177, shadowFoot: 501),
]

let srgb = CGColorSpace(name: CGColorSpace.sRGB)!
let alphaInfo = CGImageAlphaInfo.premultipliedLast.rawValue
func load(_ url: URL) -> CGImage {
    let file = CGImageSourceCreateWithURL(url as CFURL, nil)!
    return CGImageSourceCreateImageAtIndex(file, 0, nil)!
}

func read(_ image: CGImage) -> [UInt8] {
    var pixels = [UInt8](repeating: 0, count: image.width * image.height * 4)
    pixels.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: image.width, height: image.height,
                                bitsPerComponent: 8, bytesPerRow: image.width * 4,
                                space: srgb, bitmapInfo: alphaInfo)!
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    }
    return pixels
}

func save(_ pixels: [UInt8], width: Int, named name: String) -> [UInt8] {
    let provider = CGDataProvider(data: Data(pixels) as CFData)!
    let image = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                        bytesPerRow: width * 4, space: srgb, bitmapInfo: CGBitmapInfo(rawValue: alphaInfo),
                        provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    let url = URL(fileURLWithPath: "\(output)/\(name).png")
    let file = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(file, image, nil)
    precondition(CGImageDestinationFinalize(file))
    let saved = load(url)
    precondition(saved.width == width && saved.height == height)
    return read(saved)
}

func write(_ rgb: [UInt8], alpha: UInt8, into pixels: inout [UInt8], at i: Int) {
    for c in 0..<3 {
        pixels[i + c] = UInt8((Int(rgb[c]) * Int(alpha) + 127) / 255)
    }
    pixels[i + 3] = alpha
}

func sourcePixel(at p: Int, origin: Int, offset: Int) -> Int {
    // The illustration's 36 px squares map to the native 48 px art grid.
    origin + Int(floor((Double(p + offset) + 0.5) * 0.75))
}

let original = load(URL(fileURLWithPath: source))
precondition(original.width == 557 && original.height == 574)
let pixels = read(original)
try FileManager.default.createDirectory(atPath: output, withIntermediateDirectories: true)

for run in runs {
    let outline = CGMutablePath()
    outline.addLines(between: run.masonry)
    outline.closeSubpath()
    var object = [UInt8](repeating: 0, count: run.width * height * 4)
    var cast = object

    for y in 0..<height {
        let sy = sourcePixel(at: y, origin: run.origin.y, offset: offset.y)
        for x in 0..<run.width {
            let sx = sourcePixel(at: x, origin: run.origin.x, offset: offset.x)
            let sample = (sy * original.width + sx) * 4
            let rgb = Array(pixels[sample..<(sample + 3)])
            let point = CGPoint(x: Double(sx) + 0.5, y: Double(sy) + 0.5)
            let target = (y * run.width + x) * 4

            if outline.contains(point) {
                write(rgb, alpha: 255, into: &object, at: target)
            } else if run.foliage.contains(where: { $0.contains(point) }) {
                // The exterior leaves have olive rather than plum pigment. Keep the old
                // color while making the old slab behind them transparent.
                let leaf = Int(rgb[1]) - Int(rgb[2])
                let alpha = UInt8(clamping: (leaf + 7) * 10)
                if alpha > 0 {
                    write(rgb, alpha: alpha, into: &object, at: target)
                }
            }

            let distance = sy - run.shadowFoot
            if run.shadowRange.contains(sx), (0...8).contains(distance) {
                let edge = min(sx - run.shadowRange.lowerBound, run.shadowRange.upperBound - sx)
                let ink = min(100, (9 - distance) * 12, (edge + 1) * 18)
                let lowLight = max(0, min(35, 105 - Int(rgb[0])))
                let alpha = UInt8(clamping: ink * (65 + lowLight) / 100)
                write([23, 14, 29], alpha: alpha, into: &cast, at: target)
            }
        }
    }

    let saved = save(object, width: run.width, named: run.name)
    let savedCast = save(cast, width: run.width, named: "\(run.name)-shadow")
    let alphas = stride(from: 3, to: saved.count, by: 4)
    precondition(alphas.contains { saved[$0] == 0 } && alphas.contains { saved[$0] == 255 })
    precondition(alphas.contains { savedCast[$0] > 0 } && alphas.allSatisfy { savedCast[$0] <= 100 })
    let lowerCellEdge = -offset.y + 48
    let spill = (lowerCellEdge..<height).contains { y in
        (0..<run.width).contains { saved[(y * run.width + $0) * 4 + 3] > 0 }
    }
    precondition(spill)
    print("PASS: \(run.name), \(run.cells)×1 cells, \(run.width)×\(height) px with alpha and moss spill")
}
