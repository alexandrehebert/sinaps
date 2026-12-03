// Depuis epsilon/ : swift art/source/round-15-arena/bricks/export.swift
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let masterPath = "art/source/round-15-arena/bricks/bricks-master-v1.png"
let outputDirectory = URL(fileURLWithPath: "art/exports/arena-review-v2", isDirectory: true)
let sourceURL = URL(fileURLWithPath: masterPath)
let source = CGImageSourceCreateWithURL(sourceURL as CFURL, nil)!
let master = CGImageSourceCreateImageAtIndex(source, 0, nil)!
precondition(master.width == 1817 && master.height == 866)
try FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)

let parts = [
    (name: "brick-top.png", crop: CGRect(x: 48, y: 246, width: 798, height: 376), height: 32),
    (name: "brick-face.png", crop: CGRect(x: 966, y: 247, width: 800, height: 372), height: 16),
]

for part in parts {
    let width = 48
    let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
    let context = CGContext(data: nil, width: width, height: part.height, bitsPerComponent: 8,
                            bytesPerRow: width * 4, space: colorSpace,
                            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    context.interpolationQuality = .none
    let crop = master.cropping(to: part.crop)!
    context.draw(crop, in: CGRect(x: 0, y: 0, width: width, height: part.height))

    let target = outputDirectory.appendingPathComponent(part.name)
    let destination = CGImageDestinationCreateWithURL(target as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(destination, context.makeImage()!, nil)
    precondition(CGImageDestinationFinalize(destination))

    let writtenSource = CGImageSourceCreateWithURL(target as CFURL, nil)!
    let written = CGImageSourceCreateImageAtIndex(writtenSource, 0, nil)!
    precondition(written.width == width && written.height == part.height)
    precondition(written.alphaInfo == .none || written.alphaInfo == .noneSkipLast)
    print("PASS · \(part.name) · \(written.width) × \(written.height) px · opaque")
}
