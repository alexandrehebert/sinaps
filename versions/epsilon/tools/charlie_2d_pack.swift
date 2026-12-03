// Deterministic cell extraction and nearest-neighbor calibration, never repainting.
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import CryptoKit

let source = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "epsilon/art/sources/charlie-2d-master-v1/master-sheet-v1.png"
let exportDir = "epsilon/art/exports/charlie-2d-master-v1/"
let previewDir = "epsilon/art/previews/round-40-charlie-2d-master/"
func read(_ path:String)->CGImage {
    guard let s=CGImageSourceCreateWithURL(URL(fileURLWithPath:path) as CFURL,nil),let im=CGImageSourceCreateImageAtIndex(s,0,nil) else {fatalError("Cannot read \(path)")}
    return im
}
func save(_ im:CGImage,_ path:String) {
    precondition(!FileManager.default.fileExists(atPath:path),"Refusing to replace \(path)")
    let d=CGImageDestinationCreateWithURL(URL(fileURLWithPath:path) as CFURL,UTType.png.identifier as CFString,1,nil)!
    CGImageDestinationAddImage(d,im,nil);precondition(CGImageDestinationFinalize(d))
}
func context(_ w:Int,_ h:Int)->CGContext {
    let c=CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.interpolationQuality = .none
    return c
}
func write(_ data:[String:Any],_ path:String) {
    precondition(!FileManager.default.fileExists(atPath:path))
    try! JSONSerialization.data(withJSONObject:data,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:path))
}
let im=read(source)
precondition(im.width==im.height,"Expected a square 4x4 sheet")
let cellW=Double(im.width)/4,cellH=Double(im.height)/4,native=320
// Generated sheets can drift across nominal cell boundaries. Extract connected
// complete characters rather than clipping the next row's crown into this one.
let input=context(im.width,im.height)
input.draw(im,in:CGRect(x:0,y:0,width:im.width,height:im.height))
let inputBytes=Array(Data(bytes:input.data!,count:im.width*im.height*4))
var labels=[Int](repeating:-1,count:im.width*im.height)
var components=[[Int]]()
for seed in labels.indices {
    if labels[seed] != -1 || inputBytes[seed*4+3] < 32 {continue}
    let id=components.count
    var queue=[seed],cursor=0
    labels[seed]=id
    while cursor<queue.count {
        let p=queue[cursor];cursor += 1
        let x=p%im.width,y=p/im.width
        for (nx,ny) in [(x-1,y),(x+1,y),(x,y-1),(x,y+1)] {
            if nx<0 || ny<0 || nx>=im.width || ny>=im.height {continue}
            let q=ny*im.width+nx
            if labels[q] == -1 && inputBytes[q*4+3] >= 32 {labels[q]=id;queue.append(q)}
        }
    }
    components.append(queue)
}
let major=components.indices.filter{components[$0].count>1000}
print("Detected complete-character components: \(major.count); sizes \(major.map{components[$0].count})")
precondition(major.count==16,"Need exactly 16 complete character components")
let ordered=major.sorted{a,b in
    let ca=components[a].reduce(0.0){$0+Double($1/im.width)}/Double(components[a].count)
    let cb=components[b].reduce(0.0){$0+Double($1/im.width)}/Double(components[b].count)
    let rowA=Int(ca/cellH),rowB=Int(cb/cellH)
    if rowA != rowB {return rowA<rowB}
    let xa=components[a].reduce(0.0){$0+Double($1%im.width)}/Double(components[a].count)
    let xb=components[b].reduce(0.0){$0+Double($1%im.width)}/Double(components[b].count)
    return xa<xb
}
let layout = try! JSONSerialization.jsonObject(with:Data(contentsOf:URL(fileURLWithPath:"epsilon/art/sources/charlie-2d-master-v1/layout-guide-v1.json"))) as! [String:Any]
let guideFrames=layout["frames"] as! [[String:Any]]
var frames=[[String:Any]](),diagnostics=[[String:Any]]()
let sheet=context(1280,1280)
sheet.setFillColor(CGColor(red:0.157,green:0.137,blue:0.18,alpha:1));sheet.fill(CGRect(x:0,y:0,width:1280,height:1280))
for i in 0..<16 {
    let component=components[ordered[i]]
    let minSourceX=component.map{$0%im.width}.min()!,maxSourceX=component.map{$0%im.width}.max()!
    let minSourceY=component.map{$0/im.width}.min()!,maxSourceY=component.map{$0/im.width}.max()!
    let sourceW=maxSourceX-minSourceX+1,sourceH=maxSourceY-minSourceY+1
    let extracted=context(sourceW,sourceH)
    let extractedBytes=extracted.data!.assumingMemoryBound(to:UInt8.self)
    for p in component {
        let q=((p/im.width-minSourceY)*sourceW+(p%im.width-minSourceX))*4
        for channel in 0..<4 {extractedBytes[q+channel]=inputBytes[p*4+channel]}
    }
    let crop=extracted.makeImage()!
    let c=context(native,native)
    // One uniform scale for the entire sheet, retaining the assembled drawing.
    // Per-frame translation only keeps full components safely inside the canvas.
    let scale=Double(native)/cellW
    let x=max(4,min(316-Double(sourceW)*scale,(Double(minSourceX)-Double(i%4)*cellW)*scale))
    let top=max(4,min(316-Double(sourceH)*scale,(Double(minSourceY)-Double(i/4)*cellH)*scale))
    c.draw(crop,in:CGRect(x:x,y:Double(native)-top-Double(sourceH)*scale,width:Double(sourceW)*scale,height:Double(sourceH)*scale))
    let frame=c.makeImage()!
    let name=String(format:"frame-%03d.png",i)
    save(frame,exportDir+name)
    sheet.draw(frame,in:CGRect(x:(i%4)*native,y:(3-i/4)*native,width:native,height:native))
    let bytes=Array(Data(bytes:c.data!,count:native*native*4))
    var minX=native,minY=native,maxX=0,maxY=0,opaque=0,edge=0,cream=0,red=0
    for y in 0..<native {for x in 0..<native {
        let k=(y*native+x)*4
        if bytes[k+3] < 128 {continue}
        opaque += 1;minX=min(minX,x);minY=min(minY,y);maxX=max(maxX,x);maxY=max(maxY,y)
        if x==0 || y==0 || x==native-1 || y==native-1 {edge += 1}
        if bytes[k]>110 && bytes[k+1]>95 && bytes[k+2]>65 && abs(Int(bytes[k])-Int(bytes[k+1]))<65 && Int(bytes[k+2])>Int(bytes[k+1])/2 {cream += 1}
        if Int(bytes[k])>Int(bytes[k+1])*2 && bytes[k]>100 {red += 1}
    }}
    var record=guideFrames[i]
    record["file"]=name
    frames.append(record)
    diagnostics.append(["index":i,"component":ordered[i],"source_bounds":[minSourceX,minSourceY,sourceW,sourceH],"translation_xy":[x,top],"opaque_pixels":opaque,"bounds":[minX,minY,maxX-minX+1,maxY-minY+1],"canvas_edge_opaque_pixels":edge,"cream_candidate_pixels":cream,"red_candidate_pixels":red])
    precondition(opaque>1000 && edge==0,"Missing or clipped frame \(i)")
}
save(sheet.makeImage()!,previewDir+"assembled-poses-v1.png")
let hash=SHA256.hash(data:try! Data(contentsOf:URL(fileURLWithPath:source))).map{String(format:"%02x",$0)}.joined()
write(["version":"2d-master-v1","fps":12,"frame_spacing_px":18,"frame_size":[320,320],"reference":"res://art/exports/arena-review-v4/charlie-east-finish-v1.png","source":source,"source_sha256":hash,"frames":frames,"rail":layout["rail"]!,"registration":"Guide anchors are intended positions, not verified generated landmarks.","limitations":"Whole assembled-frame study only. Source likeness, pose consistency and route conformity require visual review. No reusable body rig, arbitrary steering or growth."],exportDir+"manifest.json")
write(["source_size":[im.width,im.height],"source_cell_size":[cellW,cellH],"output_frame_size":[native,native],"source_sha256":hash,"resampling":"nearest, common scale; full connected character extraction, alpha >=32; translation to preserve 4px margins, no anatomy fitting or painting","frames":diagnostics,"limits":"Color counts are diagnostics, not anatomy or garment certification. Guide coordinates remain intended and unverified."],previewDir+"export-checks-v1.json")
print("PASS 16 whole-cell transparent frames; no clipped opaque canvas edges; source SHA256 retained. Source \(im.width)x\(im.height), native 320x320.")
