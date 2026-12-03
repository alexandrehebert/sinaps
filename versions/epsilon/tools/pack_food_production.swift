// From epsilon/: swift -module-cache-path /tmp/sinaps-food-production tools/pack_food_production.swift <biome>
// Calculation only: crop generated artwork, fit uniformly, threshold alpha, pack and annotate.
import Foundation
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers

let biome = CommandLine.arguments[1]
let sourceVersion = CommandLine.arguments.count > 2 ? CommandLine.arguments[2] : "v1"
precondition(sourceVersion.range(of:"^v[1-9][0-9]*$",options:.regularExpression) != nil)
let input = "art/source/round-19-preproduction/\(biome)"
let output = "art/exports/food-production-v1/\(biome)"
let preview = "art/previews/round-19-preproduction/food"
let catalogue = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: "data/design/food-catalogue.json"))) as! [String: Any]
let roster = (catalogue["biomes"] as! [[String: Any]]).first { $0["id"] as? String == biome }!
let foods = roster["foods"] as! [[String: Any]]
let layoutPath = input + "/layout-v1.json"
let layout = FileManager.default.fileExists(atPath: layoutPath) ? try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: layoutPath))) as! [String: [Int]] : [:]
let cs = CGColorSpace(name: CGColorSpace.sRGB)!
func read(_ path: String) -> CGImage {
    let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil)!
    return CGImageSourceCreateImageAtIndex(s, 0, nil)!
}
func context(_ w: Int, _ h: Int) -> CGContext {
    let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w*4, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.interpolationQuality = .none
    return c
}
func save(_ c: CGContext, _ path: String) {
    let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(d, c.makeImage()!, nil); precondition(CGImageDestinationFinalize(d))
}
func bounds(_ c: CGContext) -> [Int] {
    let p = c.data!.assumingMemoryBound(to: UInt8.self)
    var x0=c.width, y0=c.height, x1 = -1, y1 = -1
    for y in 0..<c.height { for x in 0..<c.width where p[y*c.bytesPerRow+x*4+3] >= 158 {
        x0=min(x0,x); y0=min(y0,y); x1=max(x1,x); y1=max(y1,y)
    }}
    precondition(x1 >= x0, "Empty drawing")
    return [x0,y0,x1-x0+1,y1-y0+1]
}
func rect(_ a: [Int]) -> CGRect { CGRect(x:a[0],y:a[1],width:a[2],height:a[3]) }
func solidAlpha(_ c: CGContext) {
    let p=c.data!.assumingMemoryBound(to: UInt8.self)
    for i in stride(from:0,to:c.height*c.bytesPerRow,by:4) {
        let a=p[i+3]
        if a < 158 { for j in 0..<4 { p[i+j]=0 } }
        else if a < 255 {
            for j in 0..<3 { p[i+j]=UInt8(clamping:Int(p[i+j])*255/Int(a)) }; p[i+3]=255
        }
    }
}
try FileManager.default.createDirectory(atPath: output, withIntermediateDirectories: true)
try FileManager.default.createDirectory(atPath: preview, withIntermediateDirectories: true)
let sourcePath = input + "/source-\(sourceVersion).png"
let source = read(sourcePath)
let atlas=context(224,112)
let board=context(1120,650)
board.setFillColor(CGColor(red:0.08,green:0.1,blue:0.15,alpha:1)); board.fill(CGRect(x:0,y:0,width:1120,height:650))
func text(_ s: String, _ x: Int, _ y: Int, _ size: CGFloat = 16) {
    board.saveGState()
    board.textMatrix = .identity
    board.textPosition = CGPoint(x:x,y:650-y)
    let attrs: [NSAttributedString.Key:Any] = [.init(kCTFontAttributeName as String):CTFontCreateWithName("Helvetica" as CFString,size,nil),.init(kCTForegroundColorAttributeName as String):CGColor(gray:0.9,alpha:1)]
    CTLineDraw(CTLineCreateWithAttributedString(NSAttributedString(string:s,attributes:attrs)),board)
    board.restoreGState()
}
text("\(biome) / production finish v1 / ART REVIEW PENDING",24,32,22)
text("56 px frames · 49 px silhouette · 48 px logical cell · no baked shadow",24,60)
var frames = [String: Any](), checks = [[String: Any]]()
let approvedBodies = ["blueberry":[5,15,39,36], "rosehip":[10,16,32,28], "slug_amber":[5,22,42,20]]
for (i,food) in foods.enumerated() {
    let id=food["id"] as! String
    let approved = biome == "twilight_forest" && approvedBodies[id] != nil
    let frame=context(56,56)
    var sourceRect = [Int]()
    if approved {
        let original="art/exports/arena-review-v4/food/\(id)-v2.png"
        try? FileManager.default.removeItem(atPath:output+"/\(id).png")
        try FileManager.default.copyItem(atPath:original,toPath:output+"/\(id).png")
        frame.draw(read(original),in:CGRect(x:0,y:0,width:56,height:56))
    } else {
        let x0=i%4*source.width/4, y0=i/4*source.height/2
        let x1=(i%4+1)*source.width/4, y1=(i/4+1)*source.height/2
        let cell=source.cropping(to:CGRect(x:x0,y:y0,width:x1-x0,height:y1-y0))!
        let scan=context(cell.width,cell.height); scan.draw(cell,in:CGRect(x:0,y:0,width:cell.width,height:cell.height))
        let b=bounds(scan)
        precondition(b[2]*b[3] < cell.width*cell.height*95/100,"Opaque/missing gutter: \(id)")
        sourceRect=[x0+b[0],y0+b[1],b[2],b[3]]
        let art=cell.cropping(to:rect(b))!
        let scale=49.0/Double(max(b[2],b[3]))
        let w=Int((Double(b[2])*scale).rounded()), h=Int((Double(b[3])*scale).rounded())
        frame.draw(art,in:CGRect(x:(56-w)/2,y:(56-h)/2,width:w,height:h))
        solidAlpha(frame)
        save(frame,output+"/\(id).png")
    }
    let b=bounds(frame), body=approvedBodies[id].flatMap { approved ? $0 : nil } ?? layout[id] ?? b
    precondition(body.count == 4 && body[2]>0 && body[3]>0 && CGRect(x:0,y:0,width:56,height:56).contains(rect(body)))
    let anchor=[Double(body[0])+Double(body[2])/2,Double(body[1])+Double(body[3])/2]
    precondition(max(b[2],b[3]) <= 49)
    atlas.draw(frame.makeImage()!,in:CGRect(x:i%4*56,y:112-(i/4+1)*56,width:56,height:56))
    frames[id] = ["rect":[i%4*56,i/4*56,56,56],"anchor":anchor,"body_rect":body,"paint_bounds":b,"source_rect":sourceRect,"image":id+".png","animation":"static_only","effect_id":"standard_growth","approved_forest_copy":approved,"body_bounds_reviewed":approved || layout[id] != nil]
    checks.append(["id":id,"paint_bounds":b,"anchor":anchor,"body_bounds_reviewed":approved || layout[id] != nil])
    let px=24+i%4*276, py=94+i/4*270
    text(food["name"] as! String,px,py)
    let im=frame.makeImage()!
    board.draw(im,in:CGRect(x:px,y:650-py-16-224,width:224,height:224))
    board.setStrokeColor(CGColor(red:0.95,green:0.58,blue:0.2,alpha:1)); board.setLineWidth(1)
    let bx = CGFloat(px + body[0]*4), by = CGFloat(650 - py - 16 - (body[1]+body[3])*4)
    board.stroke(CGRect(x:bx,y:by,width:CGFloat(body[2]*4),height:CGFloat(body[3]*4)))
}
text("Orange rectangle = measured edible body; leaves, legs, feelers, tails and outline excluded.",24,635)
save(atlas,output+"/food-atlas.png"); save(board,preview+"/\(biome)-v1.png")
let manifest: [String: Any] = ["schema_version":1,"biome_id":biome,"status":"production_finish_static_review_pending","runtime_ready":false,"cell_size":48,"frame_size":56,"max_silhouette":49,"image":"food-atlas.png","source":sourcePath,"frames":frames,"shadow":"separate_runtime_layer_not_baked","pivot_rule":"center_of_main_edible_body_rectangle"]
try JSONSerialization.data(withJSONObject:manifest,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:output+"/food-atlas.json"))
try JSONSerialization.data(withJSONObject:["biome":biome,"checks":checks,"artistic_approval":"pending","native_biome_floor_review":"pending","idle_animation":"not_delivered"],options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:output+"/validation.json"))
print("PASS \(biome): 8 frames exported; measured body bounds \(checks.filter { $0["body_bounds_reviewed"] as! Bool }.count)/8")
