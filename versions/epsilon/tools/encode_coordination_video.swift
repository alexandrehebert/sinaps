// Encode native Godot PNG captures without resizing or artistic modifications.
// From epsilon/: swift tools/encode_coordination_video.swift <frames_dir> <output.mp4> [fps=30]
// H.264 compression is lossy; the PNG captures remain the reference images.
import Foundation
import AVFoundation
import CoreGraphics
import CoreVideo
import ImageIO
import UniformTypeIdentifiers

struct EncodingFailure: Error, CustomStringConvertible {
 let description: String
 init(_ description: String) { self.description = description }
}
func require(_ condition: Bool, _ message: String) throws {
 if !condition { throw EncodingFailure(message) }
}
func writerError(_ writer: AVAssetWriter) -> String {
 guard let error = writer.error else { return "Unexpected status without an error message" }
 return String(describing: error as NSError)
}
func readImage(_ url: URL) throws -> CGImage {
 guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
       let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
  throw EncodingFailure("Unreadable PNG: \(url.path)")
 }
 return image
}
func savePNG(_ image: CGImage, _ url: URL) throws {
 guard let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
  throw EncodingFailure("Could not create the PNG proof: \(url.path)")
 }
 CGImageDestinationAddImage(destination, image, nil)
 try require(CGImageDestinationFinalize(destination), "Could not save the PNG proof")
}
func makeBuffer(_ image: CGImage, width: Int, height: Int, colorSpace: CGColorSpace) throws -> CVPixelBuffer {
 var result: CVPixelBuffer?
 let attributes: [String: Any] = [
  kCVPixelBufferCGImageCompatibilityKey as String: true,
  kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
 ]
 let status = CVPixelBufferCreate(kCFAllocatorDefault, width, height, kCVPixelFormatType_32BGRA, attributes as CFDictionary, &result)
 guard status == kCVReturnSuccess, let buffer = result else {
  throw EncodingFailure("Could not allocate the BGRA buffer: \(status)")
 }
 try require(CVPixelBufferLockBaseAddress(buffer, []) == kCVReturnSuccess, "Could not lock the buffer")
 defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
 let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
 guard let context = CGContext(data: CVPixelBufferGetBaseAddress(buffer), width: width, height: height,
                               bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
                               space: colorSpace, bitmapInfo: bitmapInfo) else {
  throw EncodingFailure("Could not create the sRGB BGRA context")
 }
 context.interpolationQuality = .none
 context.setBlendMode(.copy)
 context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
 CVBufferSetAttachment(buffer, kCVImageBufferCGColorSpaceKey, colorSpace, .shouldPropagate)
 CVBufferSetAttachment(buffer, kCVImageBufferColorPrimariesKey, kCVImageBufferColorPrimaries_ITU_R_709_2, .shouldPropagate)
 CVBufferSetAttachment(buffer, kCVImageBufferTransferFunctionKey, kCVImageBufferTransferFunction_sRGB, .shouldPropagate)
 CVBufferSetAttachment(buffer, kCVImageBufferYCbCrMatrixKey, kCVImageBufferYCbCrMatrix_ITU_R_709_2, .shouldPropagate)
 return buffer
}

var ownedOutputs: [URL] = []
do {
 let arguments = CommandLine.arguments
 try require((3...4).contains(arguments.count), "Usage: <frames_dir> <output.mp4> [fps=30]")
 let frameRate = arguments.count == 4 ? Int(arguments[3]) : 30
 guard let fps = frameRate, (1...120).contains(fps) else { throw EncodingFailure("fps must be an integer between 1 and 120") }
 let sourceDirectory = URL(fileURLWithPath: arguments[1], isDirectory: true).standardizedFileURL
 let output = URL(fileURLWithPath: arguments[2]).standardizedFileURL
 try require(output.pathExtension.lowercased() == "mp4", "The output file must have an .mp4 extension")
 let reportURL = output.deletingPathExtension().appendingPathExtension("json")
 let proofURL = output.deletingPathExtension().appendingPathExtension("proof.png")
 let manager = FileManager.default
 for url in [output, reportURL, proofURL] {
  try require(!manager.fileExists(atPath: url.path), "Output already exists: \(url.path)")
 }
 let frames = try manager.contentsOfDirectory(at: sourceDirectory, includingPropertiesForKeys: [.isRegularFileKey], options: [.skipsHiddenFiles])
  .filter { $0.pathExtension.lowercased() == "png" }
  .sorted { $0.lastPathComponent < $1.lastPathComponent }
 try require(!frames.isEmpty, "The directory contains no PNG files")
 let firstImage = try readImage(frames[0])
 let width = firstImage.width, height = firstImage.height
 try require(width >= 2 && height >= 2 && width <= 3840 && height <= 3840 && width % 2 == 0 && height % 2 == 0,
             "Native H.264 dimensions must be even and between 2 and 3840 px")
 // Validate the entire sequence before creating the output file.
 for frame in frames {
  try autoreleasepool {
   let image = try readImage(frame)
   try require(image.width == width && image.height == height, "Expected \(width)×\(height), but \(frame.lastPathComponent) is \(image.width)×\(image.height)")
  }
 }
 try manager.createDirectory(at: output.deletingLastPathComponent(), withIntermediateDirectories: true)
 ownedOutputs.append(output)
 let writer = try AVAssetWriter(outputURL: output, fileType: .mp4)
 writer.shouldOptimizeForNetworkUse = true
 let settings: [String: Any] = [
  AVVideoCodecKey: AVVideoCodecType.h264,
  AVVideoWidthKey: width, AVVideoHeightKey: height,
  AVVideoColorPropertiesKey: [
   AVVideoColorPrimariesKey: AVVideoColorPrimaries_ITU_R_709_2,
   AVVideoTransferFunctionKey: AVVideoTransferFunction_IEC_sRGB,
   AVVideoYCbCrMatrixKey: AVVideoYCbCrMatrix_ITU_R_709_2
  ],
  AVVideoCompressionPropertiesKey: [
   AVVideoAverageBitRateKey: 12_000_000,
   AVVideoExpectedSourceFrameRateKey: fps,
   AVVideoMaxKeyFrameIntervalKey: fps * 2,
   AVVideoAllowFrameReorderingKey: false,
   AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel
  ]
 ]
 let input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
 input.expectsMediaDataInRealTime = false
 try require(writer.canAdd(input), "AVAssetWriter rejected the H.264 settings")
 writer.add(input)
 let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
  kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
  kCVPixelBufferWidthKey as String: width,
  kCVPixelBufferHeightKey as String: height
 ])
 try require(writer.startWriting(), "Could not start H.264 encoding: \(writerError(writer))")
 writer.startSession(atSourceTime: .zero)
 let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
 for (index, frame) in frames.enumerated() {
  let waitStarted = Date()
  while !input.isReadyForMoreMediaData {
   try require(writer.status == .writing, "Writing interrupted: \(writerError(writer))")
   try require(Date().timeIntervalSince(waitStarted) < 30, "Codec timed out")
   try await Task.sleep(nanoseconds: 2_000_000)
  }
  try autoreleasepool {
   let image = try readImage(frame)
   let buffer = try makeBuffer(image, width: width, height: height, colorSpace: colorSpace)
   try require(adaptor.append(buffer, withPresentationTime: CMTime(value: Int64(index), timescale: Int32(fps))),
               "Frame rejected: \(frame.lastPathComponent) — \(writerError(writer))")
  }
  if index == 0 || (index + 1) % 120 == 0 || index + 1 == frames.count {
   print("ENCODE \(index + 1)/\(frames.count)")
  }
 }
 let expectedDuration = Double(frames.count) / Double(fps)
 writer.endSession(atSourceTime: CMTime(value: Int64(frames.count), timescale: Int32(fps)))
 input.markAsFinished()
 await writer.finishWriting()
 try require(writer.status == .completed, "Could not finish encoding: \(writerError(writer))")

 // Re-open the MP4 independently of the source buffers and decode one proof frame.
 let asset = AVURLAsset(url: output)
 let tracks = try await asset.loadTracks(withMediaType: .video)
 try require(tracks.count == 1, "Expected exactly one video track")
 let naturalSize = try await tracks[0].load(.naturalSize)
 let nominalFPS = try await tracks[0].load(.nominalFrameRate)
 let duration = CMTimeGetSeconds(try await asset.load(.duration))
 try require(Int(naturalSize.width.rounded()) == width && Int(naturalSize.height.rounded()) == height, "Encoded MP4 dimensions are incorrect")
 try require(abs(duration - expectedDuration) <= 1.0 / Double(fps) + 0.001, "Encoded duration is \(duration), expected \(expectedDuration)")
 try require(abs(Double(nominalFPS) - Double(fps)) < 0.1, "Unexpected encoded frame rate: \(nominalFPS)")
 let generator = AVAssetImageGenerator(asset: asset)
 generator.appliesPreferredTrackTransform = true
 generator.requestedTimeToleranceBefore = .zero
 generator.requestedTimeToleranceAfter = .zero
 let proof = try await generator.image(at: .zero)
 try require(proof.image.width == width && proof.image.height == height, "Decoded frame dimensions are incorrect")
 ownedOutputs.append(proofURL)
 try savePNG(proof.image, proofURL)
 let report: [String: Any] = [
  "status": "encoded_and_read_back", "codec": "H.264", "container": "MP4",
  "source_directory": sourceDirectory.path, "frame_count": frames.count,
  "first_source": frames.first!.lastPathComponent, "last_source": frames.last!.lastPathComponent,
  "width": width, "height": height, "fps": fps, "readback_fps": nominalFPS,
  "expected_duration_seconds": expectedDuration, "readback_duration_seconds": duration,
  "color_input": "sRGB BGRA", "resized": false, "artistic_modifications": false,
  "compression": "lossy H.264; native source PNGs retained",
  "proof_image": proofURL.lastPathComponent,
  "proof_method": "First frame independently decoded from completed MP4 by AVAssetImageGenerator"
 ]
 ownedOutputs.append(reportURL)
 try JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys]).write(to: reportURL)
 print("PASS: \(frames.count) PNG → MP4 H.264 \(width)×\(height), \(fps) fps, \(String(format: "%.3f", duration)) s; duration/dimensions/decoded proof verified.")
 print("OUTPUT \(output.path)")
 print("REPORT \(reportURL.path)")
 print("PROOF \(proofURL.path)")
} catch {
 // Only these new artifacts were authorized for this run; inputs are untouched.
 for url in ownedOutputs { try? FileManager.default.removeItem(at: url) }
 fputs("ERROR: \(error)\n", stderr)
 exit(1)
}
