import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let args = Array(CommandLine.arguments.dropFirst())
guard args.count == 10 else {
    fatalError("Usage: swift pack.swift SOURCE.png DEST x,y,w,h [seven more squares]")
}

let input = URL(fileURLWithPath: args[0])
let destination = URL(fileURLWithPath: args[1], isDirectory: true)
guard let decoder = CGImageSourceCreateWithURL(input as CFURL, nil),
      let source = CGImageSourceCreateImageAtIndex(decoder, 0, nil),
      let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else {
    fatalError("Cannot decode \(input.path)")
}

let cellSize = 48
let atlas = CGContext(data: nil, width: cellSize * 4, height: cellSize * 2,
                      bitsPerComponent: 8, bytesPerRow: 0, space: colorSpace,
                      bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
atlas.interpolationQuality = .none
try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: true)

func save(_ image: CGImage, named name: String) {
    let path = destination.appendingPathComponent(name)
    guard let file = CGImageDestinationCreateWithURL(path as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        fatalError("Cannot encode \(path.path)")
    }
    CGImageDestinationAddImage(file, image, nil)
    precondition(CGImageDestinationFinalize(file), "Cannot write \(path.path)")
}

for (index, crop) in args.dropFirst(2).enumerated() {
    let rect = crop.split(separator: ",").compactMap { Int($0) }
    precondition(rect.count == 4 && rect[2] > 0 && rect[3] > 0, "Invalid crop \(crop)")
    let bounds = CGRect(x: rect[0], y: rect[1], width: rect[2], height: rect[3])
    precondition(CGRect(x: 0, y: 0, width: source.width, height: source.height).contains(bounds),
                 "Out-of-range crop \(crop)")
    guard let section = source.cropping(to: bounds),
          let context = CGContext(data: nil, width: cellSize, height: cellSize,
                                  bitsPerComponent: 8, bytesPerRow: 0, space: colorSpace,
                                  bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
        fatalError("Cannot extract tile \(index)")
    }
    context.interpolationQuality = .none
    context.draw(section, in: CGRect(x: 0, y: 0, width: cellSize, height: cellSize))
    let tile = context.makeImage()!
    save(tile, named: "floor_\(index).png")
    atlas.draw(tile, in: CGRect(x: (index % 4) * cellSize, y: (1 - index / 4) * cellSize,
                               width: cellSize, height: cellSize))
}
save(atlas.makeImage()!, named: "floor_atlas.png")
