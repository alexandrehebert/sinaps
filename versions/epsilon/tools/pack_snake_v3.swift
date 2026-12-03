import CoreGraphics
// From epsilon/: swiftc -O -module-cache-path /tmp/sinaps-swift-module-cache tools/pack_snake_v3.swift -o /tmp/sinaps-pack-snake-v3
// Then run /tmp/sinaps-pack-snake-v3. No new painting: approved pixels and an existing mouth insert.
import Foundation
import ImageIO
import UniformTypeIdentifiers

let output = "art/exports/snake-rig-v3"
let preview = "art/previews/round-21-snake-v3"
let sourceDir = "art/source/round-21-snake-v3"
let prior = "art/exports/snake-rig-v2"
let reference = "art/exports/arena-review-v4/charlie-east-finish-v1.png"
let canvas = 160
let anchor = [96.0, 80.0]
let oldAnchor = [72.0, 72.0]
let skullJoin = 52.0
let rigidRear = 48.0
let order = ["e", "ne", "n", "nw", "w", "sw", "s", "se"]
struct P {
  var x: Double
  var y: Double
}
func pt(_ value: Any) -> P {
  let a = value as! [Double]
  return P(x: a[0], y: a[1])
}
func dot(_ a: P, _ b: P) -> Double { a.x * b.x + a.y * b.y }
struct Raster {
  let width: Int, height: Int
  var bytes: [UInt8]
  init(_ w: Int = canvas, _ h: Int = canvas) {
    width = w
    height = h
    bytes = [UInt8](repeating: 0, count: w * h * 4)
  }
  init(path: String) {
    guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil),
      let im = CGImageSourceCreateImageAtIndex(source, 0, nil)
    else { fatalError("Missing \(path)") }
    // Direct unassociated RGBA avoids losing RGB precision under source alpha253.
    precondition(
      im.bitsPerComponent == 8 && im.bitsPerPixel == 32 && im.alphaInfo == .last
        && im.bitmapInfo.rawValue == 3)
    width = im.width
    height = im.height
    let data = Array(im.dataProvider!.data! as Data)
    bytes = [UInt8](repeating: 0, count: width * height * 4)
    for y in 0..<height {
      for x in 0..<width {
        for c in 0..<4 { bytes[(y * width + x) * 4 + c] = data[y * im.bytesPerRow + x * 4 + c] }
      }
    }
  }
  func pixel(_ x: Int, _ y: Int) -> [UInt8] {
    if x < 0 || y < 0 || x >= width || y >= height { return [0, 0, 0, 0] }
    let i = (y * width + x) * 4
    return Array(bytes[i..<i + 4])
  }
  mutating func put(_ x: Int, _ y: Int, _ p: [UInt8]) {
    guard x >= 0 && y >= 0 && x < width && y < height else { return }
    let i = (y * width + x) * 4
    for c in 0..<4 { bytes[i + c] = p[c] }
  }
  func save(_ path: String) {
    let im = CGImage(
      width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4,
      space: CGColorSpace(name: CGColorSpace.sRGB)!,
      bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue),
      provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil, shouldInterpolate: false,
      intent: .defaultIntent)!
    let dest = CGImageDestinationCreateWithURL(
      URL(fileURLWithPath: path) as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(dest, im, nil)
    precondition(CGImageDestinationFinalize(dest))
  }
}
func json(_ path: String) -> [String: Any] {
  try! JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: path)))
    as! [String: Any]
}
func write(_ value: [String: Any], _ path: String) {
  try! JSONSerialization.data(withJSONObject: value, options: [.prettyPrinted, .sortedKeys]).write(
    to: URL(fileURLWithPath: path))
}
func relative(_ x: Double, _ y: Double, _ h: P) -> (Double, Double) {
  let d = P(x: x - anchor[0], y: y - anchor[1])
  return (dot(d, h), dot(d, P(x: -h.y, y: h.x)))
}
func section(_ image: Raster, _ h: P, _ along: Double) -> [String: Double]? {
  let n = P(x: -h.y, y: h.x)
  let origin = P(x: anchor[0] + h.x * along, y: anchor[1] + h.y * along)
  var occupied = [Bool]()
  for i in -256...256 {
    let c = Double(i) * 0.25
    occupied.append(
      image.pixel(Int((origin.x + n.x * c).rounded()), Int((origin.y + n.y * c).rounded()))[3] > 240
    )
  }
  guard
    let mid = occupied.indices.filter({ occupied[$0] }).min(by: { abs($0 - 256) < abs($1 - 256) })
  else { return nil }
  var l = mid
  var r = mid
  while l > 0 && occupied[l - 1] { l -= 1 }
  while r + 1 < occupied.count && occupied[r + 1] { r += 1 }
  return ["along": along, "center": Double(l + r - 512) * 0.125, "width": Double(r - l + 1) * 0.25]
}
func leftCut(_ y: Int) -> Int {
  switch y {
  case 6: return 356
  case 7: return 354
  case 8: return 352
  case 9...10: return 350
  case 11...13: return 349
  case 14...30: return 348
  case 31...33: return 349
  case 34...36: return 350
  case 37...39: return 352
  case 40: return 353
  case 41: return 354
  default: return 355
  }
}
for path in [output, preview, sourceDir] {
  try! FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
}
let previous = json(prior + "/manifest.json")
let approved = Raster(path: reference)
let previousDirections = previous["directions"] as! [String: [String: Any]]
let mapping: [String: Any] = [
  "source": "res://" + reference, "source_anchor": [393, 30], "canvas_anchor": anchor,
  "translation": [-297, 50], "face_bounds": [348, 3, 64, 43], "opaque_pixels": 2018,
]
var entries = [String: Any]()
var checks = [[String: Any]]()
var atlas = Raster(canvas * 8, canvas * 2)
var eClosed = Raster()
var approvedFaceCount = 0
for (index, key) in order.enumerated() {
  let old = previousDirections[key]!
  let h = pt(previousDirections[key]!["heading"]!)
  let oldMouth = pt(previousDirections[key]!["mouth"]!)
  let oldClosed = Raster(path: prior + "/" + (old["closed"] as! String))
  let oldOpen = Raster(path: prior + "/" + (old["open"] as! String))
  let oldMask = Raster(path: prior + "/" + (old["mouth_mask"] as! String))
  let backwards = dot(P(x: oldMouth.x - oldAnchor[0], y: oldMouth.y - oldAnchor[1]), h) - 18
  let dx = Int((anchor[0] - oldAnchor[0] - h.x * backwards).rounded())
  let dy = Int((anchor[1] - oldAnchor[1] - h.y * backwards).rounded())
  var closed = Raster()
  var opened = Raster()
  var mouth = Raster()
  var flow = Raster()
  var face = Raster()
  var droppedRear = 0
  if key == "e" {
    for y in 0..<canvas {
      for x in 0..<canvas {
        let sx = x + 297
        let sy = y - 50
        guard sy >= 0 && sy < approved.height else { continue }
        if sx >= 315 && sx < 412 {
          closed.put(x, y, approved.pixel(66 + ((sx - 341 + 249 * 4) % 249), sy))
        }
        if sx >= leftCut(sy) && sx < 412 {
          let exact = approved.pixel(sx, sy)
          closed.put(x, y, exact)
          if exact[3] > 240 {
            face.put(x, y, [255, 255, 255, 255])
            approvedFaceCount += 1
          }
        }
      }
    }
    precondition(approvedFaceCount == 2018, "Approved mask changed: \(approvedFaceCount)")
    opened = closed
    // Existing lower jaw only. Original crown, amber eye and upper snout remain exact.
    for sy in 30..<56 {
      for sx in 366..<425 {
        opened.put(sx - 297, sy + 50, oldOpen.pixel(sx - 306, sy + 43))
        mouth.put(sx - 297, sy + 50, [255, 255, 255, 255])
      }
    }
    eClosed = closed
  } else {
    for y in 0..<oldClosed.height {
      for x in 0..<oldClosed.width {
        let nx = x + dx
        let ny = y + dy
        if nx < 0 || ny < 0 || nx >= canvas || ny >= canvas {
          if oldClosed.pixel(x, y)[3] > 240 {
            let (along, _) = relative(Double(nx) + 0.5, Double(ny) + 0.5, h)
            precondition(along < -skullJoin, "A cranial pixel was clipped: \(key)")
            droppedRear += 1
          }
          continue
        }
        // Six old coral edge pixels from the South collar survived the v2
        // restoration. Mat them out now that the full skull is visible.
        let oldCollarFringe = key == "s" && [69, 122].contains(nx) && (60...62).contains(ny)
        closed.put(nx, ny, oldCollarFringe ? [0, 0, 0, 0] : oldClosed.pixel(x, y))
        opened.put(nx, ny, oldCollarFringe ? [0, 0, 0, 0] : oldOpen.pixel(x, y))
        mouth.put(nx, ny, oldMask.pixel(x, y))
      }
    }
  }
  var changed = 0
  var preserved = 0
  var flowCount = 0
  for y in 0..<canvas {
    for x in 0..<canvas {
      let p = closed.pixel(x, y)
      let q = opened.pixel(x, y)
      if p != q {
        changed += 1
        precondition(mouth.pixel(x, y)[0] > 0, "Jaw changed protected pixel")
      }
      if face.pixel(x, y)[0] > 0 {
        precondition(p == approved.pixel(x + 297, y - 50), "Approved RGBA modified")
        preserved += 1
      }
      let (along, _) = relative(Double(x) + 0.5, Double(y) + 0.5, h)
      if along < -rigidRear && p[3] > 240 && max(p[0], p[1], p[2]) > 61 && face.pixel(x, y)[0] == 0
      {
        flow.put(x, y, [255, 255, 255, 255])
        flowCount += 1
      }
      atlas.put(index * canvas + x, y, p)
      atlas.put(index * canvas + x, canvas + y, q)
    }
  }
  let files = [
    "closed": "head-\(key)-closed.png", "open": "head-\(key)-open.png",
    "flow_mask": "flow-\(key).png", "mouth_mask": "mouth-\(key).png",
  ]
  for (name, image) in [
    (files["closed"]!, closed), (files["open"]!, opened), (files["flow_mask"]!, flow),
    (files["mouth_mask"]!, mouth),
  ] {
    image.save(output + "/" + name)
    precondition(
      Raster(path: output + "/" + name).bytes == image.bytes, "PNG RGBA readback changed \(name)")
  }
  if key == "e" { face.save(output + "/approved-face-mask.png") }
  var profiles = [[String: Double]]()
  for along in stride(from: -60.0, through: -34.0, by: 2.0) {
    if let s = section(closed, h, along) {
      profiles.append(s)
    } else {
      var fallback: [String: Double]?
      for nearby in stride(from: along + 2, through: 0.0, by: 2.0) {
        if let s = section(closed, h, nearby) {
          fallback = s
          break
        }
      }
      var s = fallback ?? ["along": along, "center": 0, "width": 30]
      s["along"] = along
      profiles.append(s)
    }
  }
  let cut = profiles.first(where: { $0["along"] == -52 })!
  let normal = P(x: -h.y, y: h.x)
  let socket = [
    anchor[0] - h.x * skullJoin + normal.x * cut["center"]!,
    anchor[1] - h.y * skullJoin + normal.y * cut["center"]!,
  ]
  var entry: [String: Any] = [
    "closed": files["closed"]!, "open": files["open"]!, "flow_mask": files["flow_mask"]!,
    "mouth_mask": files["mouth_mask"]!, "skin_mask": files["flow_mask"]!, "anchor": anchor,
    "size": [canvas, canvas], "heading": [h.x, h.y],
    "mouth": [oldMouth.x + Double(dx), oldMouth.y + Double(dy)], "neck_sections": profiles,
    "neck_distance": skullJoin, "body_socket": socket, "body_socket_width": cut["width"]!,
    "body_socket_lateral": cut["center"]!, "rigid_face_rear": rigidRear,
    "source": key == "e" ? reference : prior + "/" + (old["closed"] as! String),
    "translation_from_v2": [dx, dy], "mouth_visibility": old["mouth_visibility"]!,
    "status": "native_review_pending",
  ]
  if key == "s" { entry["removed_old_collar_fringe_pixels"] = [[69, 60], [69, 61], [69, 62], [122, 60], [122, 61], [122, 62]] }
  if key == "e" {
    entry["mouth"] = [111, 80]
    entry["approved_face_mask"] = "approved-face-mask.png"
    entry["approved_source_mapping"] = mapping
    entry["neutral_reference_pixels_exact"] = true
    entry["feeding_insert"] = [
      "source": prior + "/head-e-open.png", "source_xy_from_reference_xy": [-306, 43],
      "reference_roi": [366, 30, 59, 26],
      "method": "Existing lower jaw only; original upper cranium preserved",
    ]
  }
  entries[key] = entry
  checks.append([
    "direction": key, "neutral_reference_pixels_exact": key == "e", "reference_pixels": preserved,
    "jaw_changed_pixels": changed, "flow_pixels": flowCount, "translation_from_v2": [dx, dy],
    "dropped_rear_only_pixels": droppedRear, "section_width": cut["width"]!,
  ])
  print(
    "\(key): jaw \(changed), flow \(flowCount), exact approved \(preserved), reanchor \(dx),\(dy), cut \(cut)"
  )
}
let bandana = previous["bandana"] as! [String: Any]
for field in ["collar", "master"] {
  let name = bandana[field] as! String
  try! Data(contentsOf: URL(fileURLWithPath: prior + "/" + name)).write(
    to: URL(fileURLWithPath: output + "/" + name))
}
for tip in bandana["tips"] as! [[String: Any]] {
  let name = tip["image"] as! String
  try! Data(contentsOf: URL(fileURLWithPath: prior + "/" + name)).write(
    to: URL(fileURLWithPath: output + "/" + name))
}
let manifest: [String: Any] = [
  "schema_version": 3, "reference_source": reference, "source": reference, "cell_size": 48,
  "body_width": 30, "neck_distance": skullJoin, "rigid_face_rear": rigidRear, "directions": entries,
  "bandana": bandana, "status": "approved_head_v3_review_pending",
  "artistic_approval":
    "Exact approved East neutral pixels retained; new motion and other directions pending review",
  "export_method":
    "Unassociated RGBA copy of approved East face at native scale; existing jaw insert restricted below mouth; other views integer-translated without resampling; canonical cloth copied unchanged.",
  "limitations": [
    "Only East neutral artwork has approved-reference pixel identity; other seven authored views remain direction studies.",
    "East feeding lower jaw is a calibrated insert from existing v2 artwork, pending visual review.",
    "Obsolete rear-stub pixels beyond the runtime52px cut may be clipped to the new canvas; cranial pixels are preserved.",
  ],
]
let report: [String: Any] = [
  "status": "export_checks_passed", "approved_source_mapping": mapping,
  "approved_face_pixels_exact": approvedFaceCount, "output_size": [canvas, canvas],
  "anchor": anchor, "checks": checks, "no_new_generated_artwork": true,
  "checks_executed": [
    "Direct unassociated RGBA retains alpha253 without premultiplication rounding",
    "All2018approvedneutralEastfacepixels exact and excluded from flow mask",
    "Persisted PNG RGBA byte equality", "Jaw changes restricted to explicit mouth mask",
    "Other7views integer-translated without scaling or rotation",
    "Only rear stubs beyond52px clipped", "Canonical fabric PNG bytes unchanged",
  ],
]
write(manifest, output + "/manifest.json")
write(report, output + "/validation.json")
write(report, sourceDir + "/packing-v3.json")
atlas.save(preview + "/atlas-directions-v3.png")
// Native-size geometry comparison, enlarged4x with nearest sampling. Left:
// original approved unit; middle:v2 cropped appearance; right:exact v3 face.
let panelW = 128
let panelH = 80
let mul = 4
var comparison = Raster(panelW * 3 * mul, panelH * mul)
let oldE = Raster(path: prior + "/head-e-closed.png")
for panel in 0..<3 {
  for y in 0..<panelH {
    for x in 0..<panelW {
      let sx = x + 300
      let sy = y - 12
      let value: [UInt8]
      if panel == 0 {
        value = approved.pixel(sx, sy)
      } else if panel == 1 {
        let ox = x - 21
        let oy = y + 30
        value = ox < 56 ? [0, 0, 0, 0] : oldE.pixel(ox, oy)
      } else {
        value = eClosed.pixel(sx - 297, sy + 50)
      }
      for yy in 0..<mul {
        for xx in 0..<mul { comparison.put((panel * panelW + x) * mul + xx, y * mul + yy, value) }
      }
    }
  }
}
comparison.save(preview + "/atlas-head-reference-v3.png")
print(
  "PASS: exact approved East2018RGBA pixels, original-scale other views, calibrated lower jaw, fixed52px sections, canonical fabric byte identity, PNG readback"
)
