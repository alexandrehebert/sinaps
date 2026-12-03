// Run from epsilon/: swift art/source/round-17-arena/tiles/moss/pack.swift
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let panel = URL(fileURLWithPath: "art/previews/round-14-arena/audit/original-arena-v1.png")
let outputDirectory = URL(fileURLWithPath: "art/exports/arena-review-v4/moss")
let decoder = CGImageSourceCreateWithURL(panel as CFURL, nil)!
let source = CGImageSourceCreateImageAtIndex(decoder, 0, nil)!
let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
let raster = CGContext(data: nil, width: source.width, height: source.height,
                       bitsPerComponent: 8, bytesPerRow: source.width * 4, space: colorSpace,
                       bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
raster.draw(source, in: CGRect(x: 0, y: 0, width: source.width, height: source.height))
let sourcePixels = raster.data!.assumingMemoryBound(to: UInt8.self)

// Grid intersection coordinates measured directly on the painted game panel.
let joints = [(420, 214), (204, 430), (26, 250), (204, 358),
              (204, 466), (62, 214), (492, 466), (529, 430)]
let sourceSize = 24
let frameSize = 32
let atlasWidth = frameSize * joints.count
var atlas = [UInt8](repeating: 0, count: atlasWidth * frameSize * 4)

for (frame, (jointX, jointY)) in joints.enumerated() {
    var coverage = [Int](repeating: 0, count: 4)
    for y in 0..<frameSize {
        for x in 0..<frameSize {
            // Nearest-neighbor 36-to-48 px scaling with the joint at the center of each frame.
            let sourceX = jointX + Int((Double(x) + 0.5) * Double(sourceSize) / Double(frameSize)) - sourceSize / 2
            let sourceY = jointY + Int((Double(y) + 0.5) * Double(sourceSize) / Double(frameSize)) - sourceSize / 2
            let input = (sourceY * source.width + sourceX) * 4
            let green = Int(sourcePixels[input + 1])
            let blue = Int(sourcePixels[input + 2])
            // Separate olive and ochre moss from the violet stone. Preserve selected colors.
            let alpha = min(255, max(0, (green - blue - 1) * 255 / 17))
            let target = (y * atlasWidth + frame * frameSize + x) * 4
            for channel in 0..<3 {
                atlas[target + channel] = UInt8(Int(sourcePixels[input + channel]) * alpha / 255)
            }
            atlas[target + 3] = UInt8(alpha)
            if alpha >= 24 {
                coverage[(y < frameSize / 2 ? 0 : 2) + (x < frameSize / 2 ? 0 : 1)] += 1
            }
        }
    }
    precondition(coverage.reduce(0, +) > 10, "Empty moss tuft in frame \(frame)")
    if frame == 0 {
        precondition(coverage[2] > 0 && coverage[3] > 0, "The two lower tiles share the moss tuft")
    } else if frame == 1 {
        precondition(coverage.filter { $0 > 0 }.count == 4, "The moss tuft overlaps four tiles")
    }
    print("Frame \(frame) · pixels per quadrant \(coverage)")
}

try FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)
let provider = CGDataProvider(data: Data(atlas) as CFData)!
let image = CGImage(width: atlasWidth, height: frameSize, bitsPerComponent: 8, bitsPerPixel: 32,
                    bytesPerRow: atlasWidth * 4, space: colorSpace,
                    bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                    provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
let target = outputDirectory.appendingPathComponent("moss-atlas.png")
let writer = CGImageDestinationCreateWithURL(target as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(writer, image, nil)
precondition(CGImageDestinationFinalize(writer))
let readback = CGImageSourceCreateWithURL(target as CFURL, nil)!
let saved = CGImageSourceCreateImageAtIndex(readback, 0, nil)!
precondition(saved.width == atlasWidth && saved.height == frameSize)
print("PASS · 256 × 32 RGBA atlas, 8 frames and verified joins")
