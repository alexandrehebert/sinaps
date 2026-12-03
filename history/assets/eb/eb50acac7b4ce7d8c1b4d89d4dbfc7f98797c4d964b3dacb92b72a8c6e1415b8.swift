// Read-only comparison assembly. No painting, warping, recoloring or independent pose scale.
import Foundation
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers
import CryptoKit

let directory = "epsilon/art/sources/charlie-head-attitude-v1/"
let preview = "epsilon/art/previews/round-41-charlie-head-attitude/"
let width = 1160, height = 1200
let context = CGContext(data:nil,width:width,height:height,bitsPerComponent:8,bytesPerRow:width*4,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
context.interpolationQuality = .none
context.setFillColor(CGColor(red:0.157,green:0.137,blue:0.18,alpha:1))
context.fill(CGRect(x:0,y:0,width:width,height:height))

func read(_ path:String) -> CGImage {
    guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath:path) as CFURL,nil), let image=CGImageSourceCreateImageAtIndex(source,0,nil) else {fatalError("Unreadable image: \(path)")}
    return image
}
func label(_ value:String,_ x:Double,_ top:Double,_ size:CGFloat=17,_ color:CGColor=CGColor(gray:0.94,alpha:1)) {
    let attr:[NSAttributedString.Key:Any] = [.init(kCTFontAttributeName as String):CTFontCreateWithName("Helvetica" as CFString,size,nil),.init(kCTForegroundColorAttributeName as String):color]
    context.textPosition=CGPoint(x:x,y:Double(height)-top)
    CTLineDraw(CTLineCreateWithAttributedString(NSAttributedString(string:value,attributes:attr)),context)
}
func draw(_ image:CGImage,_ x:Double,_ top:Double,_ scale:Double) {
    context.draw(image,in:CGRect(x:x,y:Double(height)-top-Double(image.height)*scale,width:Double(image.width)*scale,height:Double(image.height)*scale))
}
func completePoseBounds(_ image:CGImage) -> [CGRect] {
    let c=CGContext(data:nil,width:image.width,height:image.height,bitsPerComponent:8,bytesPerRow:image.width*4,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.draw(image,in:CGRect(x:0,y:0,width:image.width,height:image.height))
    let p=c.data!.assumingMemoryBound(to:UInt8.self)
    var pigments=[Bool](repeating:false,count:image.width*image.height)
    var columnCounts=[Int](repeating:0,count:image.width)
    for y in 0..<image.height {for x in 0..<image.width {
        let i=(y*image.width+x)*4
        let r=Int(p[i]),g=Int(p[i+1]),b=Int(p[i+2]),a=Int(p[i+3])
        // The requested matte is dark plum. These are body-palette bounds,
        // not an alpha mask; only the source rectangle is cropped below.
        let pigment = (g>b+12 && g>r-25) || (r>100 && g>80 && b<g+10)
        if a>128 && pigment && max(r,max(g,b))>65 {
            pigments[y*image.width+x]=true;columnCounts[x] += 1
        }
    }}
    // Complete poses can cross nominal cell edges. Separate the four drawings
    // at actual empty projection gaps; bridge dark scale grooves within a head.
    var runs=[(Int,Int)](),start:Int?=nil,last=0
    for x in 0..<image.width {
        if columnCounts[x]>=3 {
            if start == nil {start=x}
            else if x-last>20 {runs.append((start!,last));start=x}
            last=x
        }
    }
    if let first=start {runs.append((first,last))}
    runs=runs.filter{$0.1-$0.0>80}
    precondition(runs.count==4,"Expected four separate whole poses, found \(runs.count)")
    return runs.map {range in
        var minY=image.height,maxY=0
        for y in 0..<image.height {for x in range.0...range.1 {
            if pigments[y*image.width+x] {minY=min(minY,y);maxY=max(maxY,y)}
        }}
        let pad=20,left=max(0,range.0-20),top=max(0,minY-pad)
        return CGRect(x:left,y:top,width:min(image.width-1,range.1+pad)-left+1,height:min(image.height-1,maxY+pad)-top+1)
    }
}
func hash(_ path:String) -> String {SHA256.hash(data:try! Data(contentsOf:URL(fileURLWithPath:path))).map{String(format:"%02x",$0)}.joined()}
func save(_ image:CGImage,_ path:String) {
    precondition(!FileManager.default.fileExists(atPath:path),"Refusing to replace \(path)")
    let d=CGImageDestinationCreateWithURL(URL(fileURLWithPath:path) as CFURL,UTType.png.identifier as CFString,1,nil)!
    CGImageDestinationAddImage(d,image,nil);precondition(CGImageDestinationFinalize(d))
}

label("CHARLIE / HEAD ATTITUDE STUDIES",28,32,24)
label("Original approved head / 3x native pixels",28,67,16)
let originalPath="epsilon/art/exports/snake-rig-v7/e-closed.png"
let original = read(originalPath).cropping(to:CGRect(x:51,y:54,width:64,height:43))!
draw(original,28,80,3)
label("Current prototype head / 3x native pixels",430,67,16)
let currentPath="epsilon/art/exports/charlie-2d-master-v1/assembled-v3-000.png"
let current = read(currentPath).cropping(to:CGRect(x:196,y:98,width:80,height:55))!
draw(current,430,80,3)
label("Concept rows below use one uniform scale per sheet; they are not production-size sprites.",28,269,14)

let headings=["TARGET: EAST / PROFILE","TARGET: 35 DEGREE RISE","TARGET: 70 DEGREE RISE","TARGET: NORTH / BACK"]
for column in 0..<4 {label(headings[column],Double(100+column*260),300,13)}
var records=[[String:Any]]()
for (row,key) in ["a","b","c"].enumerated() {
    let path=directory+"attempt-\(key)-v1.png"
    let source=read(path)
    let bounds=completePoseBounds(source)
    let largestWidth=bounds.map{$0.width}.max()!,largestHeight=bounds.map{$0.height}.max()!
    let scale=min(232/largestWidth,238/largestHeight)
    let top=322+Double(row)*274
    label(key.uppercased(),28,top+115,30)
    for column in 0..<4 {
        let crop=source.cropping(to:bounds[column])!
        let x=100+Double(column)*260+(232-Double(crop.width)*scale)/2
        let y=top+(238-Double(crop.height)*scale)/2
        draw(crop,x,y,scale)
    }
    records.append(["variant":key.uppercased(),"path":path,"source_size":[source.width,source.height],"sha256":hash(path),"uniform_scale_per_sheet":scale,"global_source_pose_bounds":bounds.map{[Double($0.minX),Double($0.minY),Double($0.width),Double($0.height)]},"interpolation":"nearest","no_anatomy_repainting":true,"no_pose_warping":true])
}
label("Compare crown, brow, muzzle and eye occlusion. These drawings do not establish turn registration.",28,1181,14)
save(context.makeImage()!,preview+"comparison-v2.png")
let report:[String:Any] = ["output_size":[width,height],"original_head_source":originalPath,"original_crop":[51,54,64,43],"current_head_source":currentPath,"current_crop":[196,98,80,55],"reference_scale":3,"requested_headings_degrees":[0,35,70,90],"requested_headings_are_measured":false,"rows":records,"packing":"Actual foreground-projection gaps, 20px bridging inside poses and 20px source-bounds padding. No nominal cell clipping.","rejected_trial":"comparison-v1.png and comparison-checks-v1.json use nominal equal columns; generated heads cross those boundaries, clipping muzzles and including neighboring fragments. Preserved as rejected packing evidence.","limits":"Headings are the requested targets, not measured pose angles. One uniform nearest scale per generated sheet; individual crops only remove empty matte. No independently fitted pose scale or altered character pixels. Concept scale is normalized for review and does not certify native pixel size, landmark registration, animation continuity or artistic approval."]
let reportPath=preview+"comparison-checks-v2.json"
precondition(!FileManager.default.fileExists(atPath:reportPath))
try! JSONSerialization.data(withJSONObject:report,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:reportPath))
print("PASS comparison: original and current heads 3x native; A/B/C use one nearest scale per sheet; source hashes and transforms recorded")
