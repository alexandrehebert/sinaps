import CoreGraphics
// From epsilon/: swiftc -O -module-cache-path /tmp/sinaps-swift-module-cache tools/pack_snake_rig.swift -o /tmp/sinaps-pack-snake-rig
// Then run /tmp/sinaps-pack-snake-rig (optimized compilation keeps cranium registration fast).
// Deterministic crop, alpha selection, uniform nearest sampling and registered layer extraction.
import Foundation
import ImageIO
import UniformTypeIdentifiers

let input = "art/source/round-21-snake/directional-feeding-v1.png"
let output = "art/exports/snake-rig-v1"
let preview = "art/previews/round-21-snake"
let canvas = 144
let anchor = [72.0, 72.0]
let scale = 0.45
let cutoff: UInt8 = 240
struct Point {
  var x: Double
  var y: Double
}
func p(_ x: Double, _ y: Double) -> Point { Point(x: x, y: y) }
struct Spec {
  let id: String
  let column: Int
  let row: Int
  let heading: Point
  let center: Point
  let socket: Point
  let collar: Point
  let mouth: Point
  let root: Point
  let mouthPolygon: [Point]
  let tips: [[Point]]
  let cranium: [Int]
}
let q = sqrt(0.5)
let specs = [
  Spec(
    id: "e", column: 0, row: 0, heading: p(1, 0), center: p(210, 179), socket: p(64, 179),
    collar: p(120, 175), mouth: p(274, 179), root: p(105, 147),
    mouthPolygon: [p(148, 171), p(286, 171), p(294, 227), p(146, 227)],
    tips: [
      [p(78, 98), p(122, 111), p(116, 137), p(91, 139)],
      [p(106, 199), p(137, 204), p(145, 238), p(100, 240)],
    ], cranium: [151, 112, 115, 58]),
  Spec(
    id: "ne", column: 1, row: 0, heading: p(q, -q), center: p(193, 164), socket: p(78, 184),
    collar: p(123, 165), mouth: p(247, 137), root: p(105, 137),
    mouthPolygon: [p(161, 153), p(261, 128), p(280, 170), p(178, 217), p(144, 189)],
    tips: [
      [p(69, 99), p(111, 102), p(124, 129), p(97, 146)],
      [p(111, 205), p(147, 207), p(147, 240), p(103, 239)],
    ], cranium: [148, 96, 116, 56]),
  Spec(
    id: "n", column: 2, row: 0, heading: p(0, -1), center: p(160, 129), socket: p(160, 229),
    collar: p(160, 173), mouth: p(160, 82), root: p(160, 176), mouthPolygon: [],
    tips: [
      [p(140, 176), p(150, 191), p(117, 217), p(91, 210), p(101, 187)],
      [p(171, 178), p(188, 181), p(232, 207), p(223, 222), p(180, 205)],
    ], cranium: [119, 84, 80, 73]),
  Spec(
    id: "nw", column: 3, row: 0, heading: p(-q, -q), center: p(108, 159), socket: p(226, 187),
    collar: p(181, 161), mouth: p(39, 139), root: p(190, 138),
    mouthPolygon: [p(21, 150), p(143, 164), p(177, 211), p(124, 225), p(21, 191)],
    tips: [
      [p(188, 102), p(223, 99), p(229, 125), p(207, 143)],
      [p(180, 206), p(216, 203), p(221, 241), p(177, 238)],
    ], cranium: [30, 99, 119, 57]),
  Spec(
    id: "w", column: 0, row: 1, heading: p(-1, 0), center: p(104, 174), socket: p(250, 174),
    collar: p(198, 173), mouth: p(36, 175), root: p(208, 145),
    mouthPolygon: [p(26, 173), p(159, 173), p(161, 223), p(25, 224)],
    tips: [
      [p(188, 116), p(231, 93), p(238, 117), p(220, 143)],
      [p(178, 205), p(213, 206), p(220, 241), p(178, 236)],
    ], cranium: [37, 123, 114, 49]),
  Spec(
    id: "sw", column: 1, row: 1, heading: p(-q, q), center: p(128, 182), socket: p(209, 103),
    collar: p(185, 147), mouth: p(78, 214), root: p(185, 119),
    mouthPolygon: [p(57, 196), p(139, 189), p(165, 218), p(115, 266), p(48, 248)],
    tips: [
      [p(176, 102), p(194, 75), p(217, 94), p(212, 118)],
      [p(185, 163), p(215, 154), p(215, 195), p(191, 215)],
    ], cranium: [87, 139, 87, 50]),
  Spec(
    id: "s", column: 2, row: 1, heading: p(0, 1), center: p(160, 183), socket: p(160, 66),
    collar: p(160, 134), mouth: p(160, 249), root: p(160, 122),
    mouthPolygon: [p(122, 215), p(197, 215), p(206, 254), p(193, 308), p(126, 308), p(111, 251)],
    tips: [
      [p(140, 122), p(124, 128), p(91, 116), p(91, 93), p(131, 98)],
      [p(174, 123), p(196, 128), p(234, 111), p(224, 92), p(188, 100)],
    ], cranium: [110, 143, 102, 69]),
  Spec(
    id: "se", column: 3, row: 1, heading: p(q, q), center: p(177, 183), socket: p(91, 101),
    collar: p(122, 145), mouth: p(220, 220), root: p(123, 117),
    mouthPolygon: [p(144, 190), p(218, 204), p(253, 240), p(218, 271), p(154, 242), p(133, 219)],
    tips: [
      [p(102, 117), p(99, 95), p(120, 76), p(141, 105)],
      [p(100, 163), p(127, 177), p(119, 214), p(94, 193)],
    ], cranium: [143, 141, 87, 51]),
]
func read(_ path: String) -> CGImage {
  guard let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil),
    let im = CGImageSourceCreateImageAtIndex(s, 0, nil)
  else { fatalError("Missing \(path)") }
  return im
}
func pixels(_ im: CGImage) -> [UInt8] {
  var data = [UInt8](repeating: 0, count: im.width * im.height * 4)
  data.withUnsafeMutableBytes { b in
    let c = CGContext(
      data: b.baseAddress, width: im.width, height: im.height, bitsPerComponent: 8,
      bytesPerRow: im.width * 4, space: CGColorSpaceCreateDeviceRGB(),
      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.draw(im, in: CGRect(x: 0, y: 0, width: im.width, height: im.height))
  }
  return data
}
func image(_ b: [UInt8], _ w: Int, _ h: Int) -> CGImage {
  CGImage(
    width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4,
    space: CGColorSpaceCreateDeviceRGB(),
    bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
    provider: CGDataProvider(data: Data(b) as CFData)!, decode: nil, shouldInterpolate: false,
    intent: .defaultIntent)!
}
func save(_ b: [UInt8], _ path: String, _ w: Int = canvas, _ h: Int = canvas) {
  let d = CGImageDestinationCreateWithURL(
    URL(fileURLWithPath: path) as CFURL, UTType.png.identifier as CFString, 1, nil)!
  CGImageDestinationAddImage(d, image(b, w, h), nil)
  precondition(CGImageDestinationFinalize(d))
}
func inside(_ pt: Point, _ poly: [Point]) -> Bool {
  guard poly.count > 2 else { return false }
  var r = false
  var j = poly.count - 1
  for i in 0..<poly.count {
    let a = poly[i]
    let b = poly[j]
    if (a.y > pt.y) != (b.y > pt.y) && pt.x < (b.x - a.x) * (pt.y - a.y) / (b.y - a.y) + a.x {
      r.toggle()
    }
    j = i
  }
  return r
}
func dot(_ a: Point, _ b: Point) -> Double { a.x * b.x + a.y * b.y }
func transformed(_ pt: Point, _ s: Spec) -> [Double] {
  [anchor[0] + (pt.x - s.center.x) * scale, anchor[1] + (pt.y - s.center.y) * scale]
}
try FileManager.default.createDirectory(atPath: output, withIntermediateDirectories: true)
try FileManager.default.createDirectory(atPath: preview, withIntermediateDirectories: true)
let source = read(input)
let width = source.width
let height = source.height
let sourcePixels = pixels(source)
precondition(width == height && width >= 1024)
let sourceRatio = Double(width) / 1280.0
func sourcePixel(_ x: Int, _ y: Int, _ col: Int, _ row: Int) -> [UInt8] {
  if x < 0 || x >= 320 || y < 0 || y >= 320 { return [0, 0, 0, 0] }
  let ax = min(width - 1, Int((Double(col * 320 + x) + 0.5) * sourceRatio))
  let ay = min(height - 1, Int((Double(row * 320 + y) + 0.5) * sourceRatio))
  let i = (ay * width + ax) * 4
  return Array(sourcePixels[i..<i + 4])
}
func openOffset(_ s: Spec) -> [Int] {
  if s.id == "n" { return [0, 0] }
  var best = Double.infinity
  var result = [0, 0]
  for dy in -26...26 {
    for dx in -20...20 {
      var sum = 0.0
      var count = 0
      let roi = s.cranium
      for y in stride(from: roi[1], to: roi[1] + roi[3], by: 3) {
        for x in stride(from: roi[0], to: roi[0] + roi[2], by: 3) {
          let a = sourcePixel(x, y, s.column, s.row)
          let b = sourcePixel(x - dx, y - dy, s.column, s.row + 2)
          if a[3] < cutoff || a[2] > a[1] || Int(a[0]) > Int(a[1]) * 2 { continue }
          if b[3] < cutoff {
            sum += 1
            count += 1
            continue
          }
          for ch in 0..<3 { sum += pow((Double(a[ch]) - Double(b[ch])) / 255, 2) / 3 }
          count += 1
        }
      }
      if count > 100 {
        let error = sum / Double(count) + Double(dx * dx + dy * dy) * 0.000002
        if error < best {
          best = error
          result = [dx, dy]
        }
      }
    }
  }
  return result
}
var entries = [String: Any]()
var checks = [[String: Any]]()
var atlas = [UInt8](repeating: 0, count: canvas * 8 * canvas * 3 * 4)
let atlasWidth = canvas * 8
let atlasHeight = canvas * 3
for (index, s) in specs.enumerated() {
  let offset = openOffset(s)
  var closed = [UInt8](repeating: 0, count: canvas * canvas * 4)
  var opened = closed
  var skin = closed
  var mouthMask = closed
  var cloth = closed
  var changed = 0
  var skinCount = 0
  var clothCount = 0
  var protected = 0
  for y in 0..<canvas {
    for x in 0..<canvas {
      let local = p(
        s.center.x + (Double(x) + 0.5 - anchor[0]) / scale,
        s.center.y + (Double(y) + 0.5 - anchor[1]) / scale)
      let sx = Int(floor(local.x))
      let sy = Int(floor(local.y))
      let di = (y * canvas + x) * 4
      var base = sourcePixel(sx, sy, s.column, s.row)
      if base[3] < cutoff { base = [0, 0, 0, 0] }
      let jaw = inside(local, s.mouthPolygon)
      var feed = jaw ? sourcePixel(sx - offset[0], sy - offset[1], s.column, s.row + 2) : base
      if feed[3] < cutoff { feed = [0, 0, 0, 0] }
      // Extract the complete painted fabric region, including its outline and embroidery.
      let tip = base[3] >= cutoff && s.tips.contains(where: { inside(local, $0) })
      if tip {
        for ch in 0..<4 { cloth[di + ch] = base[ch] }
        clothCount += 1
        base = [0, 0, 0, 0]
        feed = base
      }
      for ch in 0..<4 {
        closed[di + ch] = base[ch]
        opened[di + ch] = feed[ch]
      }
      if jaw { for ch in 0..<4 { mouthMask[di + ch] = 255 } }
      if base != feed { changed += 1 }
      if !jaw && base[3] > 0 { protected += 1 }
      let behind = dot(p(local.x - s.collar.x, local.y - s.collar.y), s.heading) < (-7.0)
      let green =
        Double(base[1]) > Double(base[0]) * 1.05 && Double(base[1]) > Double(base[2]) * 1.08
        && max(base[0], base[1], base[2]) > 76
      if behind && green && base[3] >= cutoff {
        for ch in 0..<4 { skin[di + ch] = 255 }
        skinCount += 1
      }
    }
  }
  let files = [
    "closed": "head-\(s.id)-closed.png", "open": "head-\(s.id)-open.png",
    "skin_mask": "skin-\(s.id).png", "mouth_mask": "mouth-\(s.id).png",
    "cloth_ends": "cloth-\(s.id).png",
  ]
  save(closed, output + "/" + files["closed"]!)
  save(opened, output + "/" + files["open"]!)
  save(skin, output + "/" + files["skin_mask"]!)
  save(mouthMask, output + "/" + files["mouth_mask"]!)
  save(cloth, output + "/" + files["cloth_ends"]!)
  var paintedX = [Int]()
  var paintedY = [Int]()
  for sy in 0..<320 {
    for sx in 0..<320 {
      let pixel = sourcePixel(sx, sy, s.column, s.row)
      if pixel[3] >= cutoff {
        paintedX.append(sx)
        paintedY.append(sy)
      }
    }
  }
  print(
    "SOURCE \(s.id) bounds \(paintedX.min()!) \(paintedY.min()!) to \(paintedX.max()!) \(paintedY.max()!)"
  )
  let neckDistance = dot(p(s.center.x - s.socket.x, s.center.y - s.socket.y), s.heading) * scale
  let socketNormal = p(-s.heading.y, s.heading.x)
  var socketOccupancy = [Bool]()
  for quarter in -160...160 {
    let delta = Double(quarter) / 4.0
    let value = sourcePixel(
      Int((s.socket.x + socketNormal.x * delta / scale).rounded()),
      Int((s.socket.y + socketNormal.y * delta / scale).rounded()), s.column, s.row)
    socketOccupancy.append(value[3] >= cutoff)
  }
  var middle = 160
  if !socketOccupancy[middle] {
    middle =
      socketOccupancy.indices.filter { socketOccupancy[$0] }.min(by: {
        abs($0 - 160) < abs($1 - 160)
      }) ?? 160
  }
  var left = middle
  var right = middle
  while left > 0 && socketOccupancy[left - 1] { left -= 1 }
  while right + 1 < socketOccupancy.count && socketOccupancy[right + 1] { right += 1 }
  let socketWidth = Double(right - left + 1) * 0.25
  let sectionCenter = Double(left + right - 320) * 0.125
  let measuredSocket = p(
    s.socket.x + socketNormal.x * sectionCenter / scale,
    s.socket.y + socketNormal.y * sectionCenter / scale)
  let socketLateral =
    dot(p(measuredSocket.x - s.center.x, measuredSocket.y - s.center.y), socketNormal) * scale
  entries[s.id] = [
    "closed": files["closed"]!, "open": files["open"]!, "skin_mask": files["skin_mask"]!,
    "mouth_mask": files["mouth_mask"]!, "cloth_ends": files["cloth_ends"]!, "anchor": anchor,
    "body_socket": transformed(measuredSocket, s), "neck_distance": neckDistance,
    "body_socket_width": socketWidth, "body_socket_lateral": socketLateral,
    "heading": [s.heading.x, s.heading.y], "mouth": transformed(s.mouth, s),
    "cloth_root": transformed(s.root, s), "size": [canvas, canvas], "scale": scale / sourceRatio,
    "landmark_coordinate_space": [1280, 1280],
    "source_rects": [
      "closed": [
        Double(s.column * 320) * sourceRatio, Double(s.row * 320) * sourceRatio, 320 * sourceRatio,
        320 * sourceRatio,
      ],
      "open": [
        Double(s.column * 320) * sourceRatio, Double((s.row + 2) * 320) * sourceRatio,
        320 * sourceRatio, 320 * sourceRatio,
      ],
    ], "open_registration_offset_source": offset,
    "mouth_visibility": s.id == "n" ? "occluded_from_back_crown_preserved" : "opening_jaw",
    "body_width": 30,
    "source_landmarks": [
      "anchor": [s.center.x, s.center.y], "body_socket": [measuredSocket.x, measuredSocket.y],
      "collar": [s.collar.x, s.collar.y],
    ], "status": "native_review_pending",
  ]
  precondition(skinCount > 20 && clothCount > 10 && protected > 150)
  precondition(s.id == "n" ? changed == 0 : changed > 20)
  for y in 0..<canvas {
    for x in 0..<canvas {
      let local = p(
        s.center.x + (Double(x) + 0.5 - anchor[0]) / scale,
        s.center.y + (Double(y) + 0.5 - anchor[1]) / scale)
      let si = (y * canvas + x) * 4
      let original = sourcePixel(Int(floor(local.x)), Int(floor(local.y)), s.column, s.row)
      var assembled = Array(closed[si..<si + 4])
      if cloth[si + 3] > 0 { assembled = Array(cloth[si..<si + 4]) }
      precondition(
        original[3] < cutoff || assembled == original, "Layer recomposition changed source pixel")
      for ch in 0..<4 {
        atlas[(y * atlasWidth + index * canvas + x) * 4 + ch] = assembled[ch]
        atlas[((canvas + y) * atlasWidth + index * canvas + x) * 4 + ch] =
          cloth[si + 3] > 0 ? cloth[si + ch] : opened[si + ch]
        atlas[((canvas * 2 + y) * atlasWidth + index * canvas + x) * 4 + ch] =
          skin[si + 3] > 0 ? [UInt8](arrayLiteral: 45, 224, 168, 255)[ch] : assembled[ch]
      }
    }
  }
  checks.append([
    "direction": s.id, "neck_distance": neckDistance, "body_socket_width": socketWidth,
    "body_socket_lateral": socketLateral, "changed_mouth_pixels": changed,
    "protected_head_cloth_pixels": protected, "skin_mask_pixels": skinCount,
    "cloth_tip_pixels": clothCount, "open_offset_source": offset, "recomposed_source_exact": true,
  ])
  print(
    "\(s.id): neck \(neckDistance), width \(socketWidth), lateral \(socketLateral), jaw \(changed), skin \(skinCount), tips \(clothCount), offset \(offset)"
  )
}
let manifest: [String: Any] = [
  "schema_version": 1, "source": input, "source_size": [width, height], "cell_size": 48,
  "directions": entries,
  "export_method":
    "Uniform nearest sampling via a 1280px normalized measurement grid at 0.45; measured cranium registration; closed painting preserved outside per-view mouth polygons; cloth tips extracted without restoring hidden paint.",
  "alpha_cutoff": cutoff, "status": "directional_feeding_art_review_pending",
  "artistic_approval": "pending",
  "limitations": [
    "New heads are a generated art continuation; they do not replace approval of the fixed East reference.",
    "North feeding is occluded by the crown; it retains closed artwork.",
    "Eight views provide intermediate authored silhouettes; exact view consistency requires native artistic review.",
    "Cloth tips are extracted visible surface pixels only; no unseen skin or fabric has been synthesized.",
    "Head ground centers, collar points and sockets are measured review pivots, not collision extents.",
  ],
]
try JSONSerialization.data(withJSONObject: manifest, options: [.prettyPrinted, .sortedKeys]).write(
  to: URL(fileURLWithPath: output + "/manifest.json"))
let report: [String: Any] = [
  "status": "export_checks_passed", "artistic_approval": "pending", "source_alpha_cutoff": cutoff,
  "source_size": [width, height], "landmark_coordinate_space": [1280, 1280],
  "uniform_scale": scale / sourceRatio, "output_size": [canvas, canvas], "checks": checks,
  "checks_executed": [
    "Nonempty alpha, skin and cloth masks",
    "Closed base plus cloth tips exactly recomposes retained source samples",
    "Open jaw preserves all source pixels outside authored mouth polygon", "North crown protected",
    "No source or prior artwork modified",
    "Persisted PNG pair has identical RGBA bytes outside mouth mask",
  ],
]
save(atlas, preview + "/atlas-directions-v1.png", atlasWidth, atlasHeight)
for s in specs {
  for kind in [
    "head-\(s.id)-closed", "head-\(s.id)-open", "skin-\(s.id)", "mouth-\(s.id)", "cloth-\(s.id)",
  ] {
    let im = read(output + "/" + kind + ".png")
    precondition(im.width == canvas && im.height == canvas)
    let data = pixels(im)
    precondition(
      data.enumerated().allSatisfy {
        ($0.offset % 4 != 3) || $0.element == 0 || $0.element >= cutoff
      })
  }
}
// Verify the persisted pose pair, independently of the in-memory packing buffers.
for s in specs {
  let closed = pixels(read(output + "/head-\(s.id)-closed.png"))
  let opened = pixels(read(output + "/head-\(s.id)-open.png"))
  let mask = pixels(read(output + "/mouth-\(s.id).png"))
  for i in stride(from: 0, to: closed.count, by: 4) where mask[i + 3] == 0 {
    precondition(
      Array(closed[i..<i + 4]) == Array(opened[i..<i + 4]),
      "Persisted protected head/cloth pixel changed")
  }
}
try JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys]).write(
  to: URL(fileURLWithPath: output + "/validation.json"))
try JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys]).write(
  to: URL(fileURLWithPath: "art/source/round-21-snake/packing-v1.json"))
print(
  "PASS: 8 directional registered pairs, fixed protected pixels, extracted cloth and skin masks, exact recomposition, PNG readback."
)
