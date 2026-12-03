import CoreGraphics
// From epsilon/: swiftc -O -module-cache-path /tmp/sinaps-swift-module-cache tools/pack_snake_v2.swift -o /tmp/sinaps-pack-snake-v2
// Then run /tmp/sinaps-pack-snake-v2 (optimized compilation keeps cranium registration fast).
// Deterministic crop, alpha selection, uniform nearest sampling and registered layer extraction.
import Foundation
import ImageIO
import UniformTypeIdentifiers

let input = "art/source/round-21-snake/directional-feeding-v1.png"
let output = "art/exports/snake-rig-v2"
let preview = "art/previews/round-21-snake-v2"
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
// Source-space rectangles cover cloth and the anatomy it formerly concealed.
let restorationRects: [String: [Double]] = [
  "e": [0, 91, 154, 157], "ne": [0, 92, 154, 155],
  "n": [85, 155, 155, 165], "nw": [166, 91, 154, 155],
  "w": [168, 86, 152, 160], "sw": [143, 72, 81, 148],
  "s": [83, 0, 160, 165], "se": [65, 55, 85, 166],
]
func inRect(_ point: Point, _ r: [Double]) -> Bool {
  point.x >= r[0] && point.y >= r[1] && point.x <= r[0] + r[2] && point.y <= r[1] + r[3]
}
func fabric(_ value: [UInt8]) -> Bool {
  value[3] >= cutoff && Double(value[0]) > Double(value[1]) * 1.1
    && Double(value[0]) > Double(value[2]) * 1.1
}
try FileManager.default.createDirectory(atPath: output, withIntermediateDirectories: true)
try FileManager.default.createDirectory(atPath: preview, withIntermediateDirectories: true)
let source = read(input)
let bareInput = "art/source/round-21-snake-v2/bare-neck-v2.png"
let bare = read(bareInput)
let width = source.width
let height = source.height
let sourcePixels = pixels(source)
let barePixels = pixels(bare)
let oldManifest =
  try JSONSerialization.jsonObject(
    with: Data(contentsOf: URL(fileURLWithPath: "art/exports/snake-rig-v1/manifest.json")))
  as! [String: Any]
let oldDirections = oldManifest["directions"] as! [String: [String: Any]]
precondition(width == height && bare.width == bare.height && width >= 1024)
func sampleSheet(_ bytes: [UInt8], _ sheetWidth: Int, _ x: Int, _ y: Int, _ col: Int, _ row: Int)
  -> [UInt8]
{
  if x < 0 || x >= 320 || y < 0 || y >= 320 { return [0, 0, 0, 0] }
  let ratio = Double(sheetWidth) / 1280.0
  let ax = min(sheetWidth - 1, Int((Double(col * 320 + x) + 0.5) * ratio))
  let ay = min(sheetWidth - 1, Int((Double(row * 320 + y) + 0.5) * ratio))
  let i = (ay * sheetWidth + ax) * 4
  let result = Array(bytes[i..<i + 4])
  return result[3] >= cutoff ? result : [0, 0, 0, 0]
}
func original(_ x: Int, _ y: Int, _ s: Spec, _ feeding: Bool = false) -> [UInt8] {
  sampleSheet(sourcePixels, width, x, y, s.column, s.row + (feeding ? 2 : 0))
}
func restored(_ x: Int, _ y: Int, _ s: Spec) -> [UInt8] {
  sampleSheet(barePixels, bare.width, x, y, s.column, s.row)
}
func restorationOffset(_ s: Spec) -> [Int] {
  var best = Double.infinity
  var result = [0, 0]
  for dy in -8...8 {
    for dx in -8...8 {
      var error = 0.0
      var count = 0
      for y in stride(from: s.cranium[1], to: s.cranium[1] + s.cranium[3], by: 3) {
        for x in stride(from: s.cranium[0], to: s.cranium[0] + s.cranium[2], by: 3) {
          let a = original(x, y, s)
          let b = restored(x - dx, y - dy, s)
          if a[3] < cutoff || fabric(a) { continue }
          count += 1
          if b[3] < cutoff {
            error += 1
            continue
          }
          for c in 0..<3 { error += pow((Double(a[c]) - Double(b[c])) / 255, 2) / 3 }
        }
      }
      guard count > 100 else { continue }
      error = error / Double(count) + Double(dx * dx + dy * dy) * 0.00001
      if error < best {
        best = error
        result = [dx, dy]
      }
    }
  }
  return result
}
func pixel(_ bytes: [UInt8], _ point: Point) -> [UInt8] {
  let x = Int(point.x.rounded())
  let y = Int(point.y.rounded())
  if x < 0 || y < 0 || x >= canvas || y >= canvas { return [0, 0, 0, 0] }
  let i = (y * canvas + x) * 4
  return Array(bytes[i..<i + 4])
}
func section(_ bytes: [UInt8], _ heading: Point, _ along: Double) -> [String: Double] {
  let normal = p(-heading.y, heading.x)
  let origin = p(anchor[0] + heading.x * along, anchor[1] + heading.y * along)
  var occupied = [Bool]()
  for step in -256...256 {
    let across = Double(step) * 0.25
    occupied.append(
      pixel(bytes, p(origin.x + normal.x * across, origin.y + normal.y * across))[3] >= cutoff)
  }
  let candidates = occupied.indices.filter { occupied[$0] }
  precondition(!candidates.isEmpty, "Missing neck section")
  let mid = candidates.min(by: { abs($0 - 256) < abs($1 - 256) })!
  var left = mid
  var right = mid
  while left > 0 && occupied[left - 1] { left -= 1 }
  while right + 1 < occupied.count && occupied[right + 1] { right += 1 }
  return [
    "along": along, "center": Double(left + right - 512) * 0.125,
    "width": Double(right - left + 1) * 0.25,
  ]
}
var entries = [String: Any]()
var checks = [[String: Any]]()
let atlasWidth = canvas * 8
let atlasHeight = canvas * 3
var atlas = [UInt8](repeating: 0, count: atlasWidth * atlasHeight * 4)
var assembledEast = [UInt8](repeating: 0, count: canvas * canvas * 4)
for (index, s) in specs.enumerated() {
  let registration = restorationOffset(s)
  let jawOffset = oldDirections[s.id]!["open_registration_offset_source"] as! [Int]
  var closed = [UInt8](repeating: 0, count: canvas * canvas * 4)
  var opened = closed
  var flow = closed
  var mouth = closed
  var restoration = closed
  var preserved = 0
  var restoredCount = 0
  var changed = 0
  for y in 0..<canvas {
    for x in 0..<canvas {
      let local = p(
        s.center.x + (Double(x) + 0.5 - anchor[0]) / scale,
        s.center.y + (Double(y) + 0.5 - anchor[1]) / scale)
      let sx = Int(floor(local.x))
      let sy = Int(floor(local.y))
      let i = (y * canvas + x) * 4
      let old = original(sx, sy, s)
      let relative = p((local.x - s.center.x) * scale, (local.y - s.center.y) * scale)
      let along = dot(relative, s.heading)
      let replace = inRect(local, restorationRects[s.id]!) || (along < -8 && fabric(old))
      let base = replace ? restored(sx - registration[0], sy - registration[1], s) : old
      let jaw = inside(local, s.mouthPolygon) && !replace
      let feed = jaw ? original(sx - jawOffset[0], sy - jawOffset[1], s, true) : base
      for c in 0..<4 {
        closed[i + c] = base[c]
        opened[i + c] = feed[c]
      }
      if jaw { for c in 0..<4 { mouth[i + c] = 255 } }
      if replace {
        for c in 0..<4 { restoration[i + c] = 255 }
        restoredCount += 1
      } else if old[3] > 0 {
        precondition(base == old)
        preserved += 1
      }
      if base != feed { changed += 1 }
      // Include belly skin, while retaining the dark silhouette contour.
      if along < -8 && base[3] >= cutoff && max(base[0], base[1], base[2]) > 61 {
        let a = UInt8(min(255, max(0, (-along - 8) / 4 * 255)))
        flow[i] = a
        flow[i + 1] = a
        flow[i + 2] = a
        flow[i + 3] = 255
      }
      for c in 0..<4 {
        atlas[(y * atlasWidth + index * canvas + x) * 4 + c] = base[c]
        atlas[((y + canvas) * atlasWidth + index * canvas + x) * 4 + c] = feed[c]
        atlas[((y + canvas * 2) * atlasWidth + index * canvas + x) * 4 + c] =
          flow[i + 3] > 0 ? [UInt8](arrayLiteral: 45, 224, 168, 255)[c] : base[c]
        if s.id == "e" { assembledEast[i + c] = old[c] }
      }
    }
  }
  let files = [
    "closed": "head-\(s.id)-closed.png", "open": "head-\(s.id)-open.png",
    "mouth_mask": "mouth-\(s.id).png", "flow_mask": "flow-\(s.id).png",
    "restoration_mask": "restoration-\(s.id).png",
  ]
  save(closed, output + "/" + files["closed"]!)
  save(opened, output + "/" + files["open"]!)
  save(mouth, output + "/" + files["mouth_mask"]!)
  save(flow, output + "/" + files["flow_mask"]!)
  save(restoration, output + "/" + files["restoration_mask"]!)
  var profiles = [[String: Double]]()
  for along in stride(from: -28.0, through: 0.0, by: 2.0) {
    profiles.append(section(closed, s.heading, along))
  }
  let cut = profiles.first(where: { $0["along"] == -22 })!
  let normal = p(-s.heading.y, s.heading.x)
  let socket = [
    anchor[0] - s.heading.x * 22 + normal.x * cut["center"]!,
    anchor[1] - s.heading.y * 22 + normal.y * cut["center"]!,
  ]
  entries[s.id] = [
    "closed": files["closed"]!, "open": files["open"]!, "mouth_mask": files["mouth_mask"]!,
    "flow_mask": files["flow_mask"]!, "skin_mask": files["flow_mask"]!,
    "restoration_mask": files["restoration_mask"]!, "anchor": anchor, "size": [canvas, canvas],
    "heading": [s.heading.x, s.heading.y], "mouth": transformed(s.mouth, s),
    "neck_sections": profiles, "neck_distance": 22, "body_socket": socket,
    "body_socket_width": cut["width"]!, "body_socket_lateral": cut["center"]!,
    "restoration_offset_source": registration, "open_registration_offset_source": jawOffset,
    "source_rect_normalized": [s.column * 320, s.row * 320, 320, 320],
    "mouth_visibility": s.id == "n" ? "occluded_from_back_crown_preserved" : "opening_jaw",
    "status": "native_review_pending",
  ]
  precondition(preserved > 500 && restoredCount > 100)
  precondition(s.id == "n" ? changed == 0 : changed > 20)
  checks.append([
    "direction": s.id, "preserved_original_pixels": preserved,
    "restoration_region_pixels": restoredCount, "mouth_changed_pixels": changed,
    "restoration_offset_source": registration, "cut_center": cut["center"]!,
    "cut_width": cut["width"]!,
  ])
  print(
    "\(s.id): original \(preserved), restored region \(restoredCount), jaw \(changed), registration \(registration), cut \(cut)"
  )
}
// One fabric master follows the rail rather than changing with the head view.
let east = specs[0]
let collarOrigin = transformed(east.collar, east)
let rootsSource = [p(109, 134), p(121, 203)]
let roots = rootsSource.map { transformed($0, east) }
let core = [
  p(97, 131), p(118, 123), p(135, 137), p(143, 165), p(147, 202), p(137, 217), p(109, 211),
  p(101, 189), p(94, 153),
]
func nearPolygon(_ point: Point, _ polygon: [Point], _ radius: Double) -> Bool {
  if inside(point, polygon) { return true }
  for dy in [-radius, 0, radius] {
    for dx in [-radius, 0, radius] {
      if inside(p(point.x + dx, point.y + dy), polygon) { return true }
    }
  }
  return false
}
var seed = [Bool](repeating: false, count: canvas * canvas)
var full = [UInt8](repeating: 0, count: canvas * canvas * 4)
for y in 0..<canvas {
  for x in 0..<canvas {
    let local = p(
      east.center.x + (Double(x) + 0.5 - anchor[0]) / scale,
      east.center.y + (Double(y) + 0.5 - anchor[1]) / scale)
    let region = nearPolygon(local, core, 3) || east.tips.contains { nearPolygon(local, $0, 3) }
    let i = (y * canvas + x) * 4
    if region && fabric(Array(assembledEast[i..<i + 4])) { seed[y * canvas + x] = true }
  }
}
for y in 0..<canvas {
  for x in 0..<canvas {
    let i = (y * canvas + x) * 4
    let value = Array(assembledEast[i..<i + 4])
    var keep = seed[y * canvas + x]
    if value[3] >= cutoff && max(value[0], value[1], value[2]) < 79 {
      for dy in -1...1 {
        for dx in -1...1 {
          let xx = x + dx
          let yy = y + dy
          if xx >= 0 && yy >= 0 && xx < canvas && yy < canvas && seed[yy * canvas + xx] {
            keep = true
          }
        }
      }
    }
    if keep { for c in 0..<4 { full[i + c] = value[c] } }
  }
}
var collar = full
var tipLayers = [[UInt8]]()
var tipCounts = [Int]()
for index in 0..<2 {
  var tip = [UInt8](repeating: 0, count: full.count)
  var count = 0
  for y in 0..<canvas {
    for x in 0..<canvas {
      let local = p(
        east.center.x + (Double(x) + 0.5 - anchor[0]) / scale,
        east.center.y + (Double(y) + 0.5 - anchor[1]) / scale)
      let i = (y * canvas + x) * 4
      if full[i + 3] == 0 || !nearPolygon(local, east.tips[index], 3) { continue }
      for c in 0..<4 { tip[i + c] = full[i + c] }
      count += 1
      let root = roots[index]
      let distance = hypot(Double(x) + 0.5 - root[0], Double(y) + 0.5 - root[1])
      if distance > 2.25 { for c in 0..<4 { collar[i + c] = 0 } }
    }
  }
  precondition(count > 50)
  tipLayers.append(tip)
  tipCounts.append(count)
  save(tip, output + "/bandana-tip-\(index).png")
}
save(collar, output + "/bandana-collar.png")
save(full, output + "/bandana-master.png")
var recomposed = collar
for tip in tipLayers {
  for i in stride(from: 0, to: tip.count, by: 4) where tip[i + 3] > 0 {
    for c in 0..<4 { recomposed[i + c] = tip[i + c] }
  }
}
precondition(recomposed == full, "Canonical cloth recomposition differs")
for (index, root) in roots.enumerated() {
  let point = p(root[0], root[1])
  print(
    "cloth root \(index) full alpha \(pixel(full,point)[3]), tip alpha \(pixel(tipLayers[index],point)[3]), collar alpha \(pixel(collar,point)[3])"
  )
  precondition(
    pixel(full, point)[3] >= cutoff && pixel(tipLayers[index], point)[3] >= cutoff
      && pixel(collar, point)[3] >= cutoff, "Root has no common opaque attachment")
}
let bandana: [String: Any] = [
  "collar": "bandana-collar.png", "master": "bandana-master.png", "origin": collarOrigin,
  "size": [canvas, canvas], "heading": [1, 0],
  "tips": [
    ["image": "bandana-tip-0.png", "root": roots[0]],
    ["image": "bandana-tip-1.png", "root": roots[1]],
  ], "source": "art/source/round-21-snake/directional-feeding-v1.png",
  "root_overlap_radius": 2.25,
  "recomposition": "exact RGBA match to selected original East fabric pixels",
]
let manifest: [String: Any] = [
  "schema_version": 2, "source": bareInput, "restoration_source": bareInput,
  "original_source": input,
  "source_size": [bare.width, bare.height], "cell_size": 48, "body_width": 30, "neck_distance": 22,
  "directions": entries, "bandana": bandana, "status": "skin_cloth_v2_review_pending",
  "artistic_approval": "pending",
  "export_method":
    "Uniform nearest sampling; original v1 face pixels retained outside measured garment-removal polygons; generated restoration only under removed fabric; original registered mouth masks; fixed22px skull sockets; one canonical East cloth master with two independently rooted tips.",
  "limitations": [
    "Restored anatomy beneath old fabric is new generated artwork, pending visual review.",
    "Directional face view boundaries still use eight authored views.",
    "The canonical cloth master follows continuous 2D neck geometry rather than swapping per-view cloth paintings.",
    "North jaw remains naturally hidden behind crown.",
  ],
]
let report: [String: Any] = [
  "status": "export_checks_passed", "artistic_approval": "pending",
  "output_size": [canvas, canvas],
  "original_source_size": [width, height], "restoration_source_size": [bare.width, bare.height],
  "landmark_coordinate_space": [1280, 1280], "scale_in_normalized_source": scale,
  "fixed_skull_join": 22, "checks": checks, "bandana": bandana, "tip_pixels": tipCounts,
  "canonical_fabric_recomposition_exact": true,
  "checks_executed": [
    "Original face RGBA retained outside restoration regions",
    "Registered jaw pairs differ only inside original mouth masks",
    "All eight fixed22px sections have nonempty connected opaque anatomy",
    "Canonical fabric collar plus two tips exactly recomposes selected original East fabric",
    "Persisted PNG dimensions/alpha and protected-pixel readback",
  ],
]
func writeJSON(_ value: [String: Any], _ path: String) throws {
  try JSONSerialization.data(withJSONObject: value, options: [.prettyPrinted, .sortedKeys]).write(
    to: URL(fileURLWithPath: path))
}
try writeJSON(manifest, output + "/manifest.json")
try writeJSON(report, output + "/validation.json")
try writeJSON(report, "art/source/round-21-snake-v2/packing-v2.json")
save(atlas, preview + "/atlas-bare-directions-v2.png", atlasWidth, atlasHeight)
let fabricWidth = canvas * 4
var fabricAtlas = [UInt8](repeating: 0, count: fabricWidth * canvas * 4)
for (index, layer) in [full, collar, tipLayers[0], tipLayers[1]].enumerated() {
  for y in 0..<canvas {
    for x in 0..<canvas {
      for c in 0..<4 {
        fabricAtlas[(y * fabricWidth + index * canvas + x) * 4 + c] =
          layer[(y * canvas + x) * 4 + c]
      }
    }
  }
}
save(fabricAtlas, preview + "/atlas-canonical-bandana-v2.png", fabricWidth, canvas)
for s in specs {
  let closed = pixels(read(output + "/head-\(s.id)-closed.png"))
  let opened = pixels(read(output + "/head-\(s.id)-open.png"))
  let mask = pixels(read(output + "/mouth-\(s.id).png"))
  let restoration = pixels(read(output + "/restoration-\(s.id).png"))
  let priorHead = pixels(read("art/exports/snake-rig-v1/head-\(s.id)-closed.png"))
  let priorCloth = pixels(read("art/exports/snake-rig-v1/cloth-\(s.id).png"))
  for i in stride(from: 0, to: closed.count, by: 4) where restoration[i + 3] == 0 {
    let expected =
      priorCloth[i + 3] > 0 ? Array(priorCloth[i..<i + 4]) : Array(priorHead[i..<i + 4])
    precondition(
      Array(closed[i..<i + 4]) == expected,
      "Original persisted face pixel changed outside restoration")
  }
  for i in stride(from: 0, to: closed.count, by: 4) where mask[i + 3] == 0 {
    precondition(
      Array(closed[i..<i + 4]) == Array(opened[i..<i + 4]), "Protected persisted face changed")
  }
  for field in [
    "head-\(s.id)-closed", "head-\(s.id)-open", "mouth-\(s.id)", "flow-\(s.id)",
    "restoration-\(s.id)",
  ] {
    let im = read(output + "/" + field + ".png")
    precondition(im.width == canvas && im.height == canvas)
    let bytes = pixels(im)
    precondition(
      bytes.enumerated().allSatisfy {
        $0.offset % 4 != 3 || $0.element == 0 || $0.element >= cutoff
      })
  }
}
print(
  "PASS: eight bare head/jaw pairs with protected original faces, calibrated fixed22px skull sections, continuous skin masks, canonical collar and two independently rooted cloth tips; persisted readback passed."
)
