// Whole-front extraction and straight posterior assembly. No head/neck deformation.
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import CryptoKit

let srcPath="epsilon/art/sources/charlie-2d-master-v1/master-sheet-v3.png"
let output="epsilon/art/exports/charlie-2d-master-v1/"
let previews="epsilon/art/previews/round-40-charlie-2d-master/"
let nativeW=320,nativeH=176,columns=4,rows=2
func context(_ w:Int,_ h:Int)->CGContext {
    let c=CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.interpolationQuality = .none
    return c
}
func save(_ im:CGImage,_ path:String) {
    precondition(!FileManager.default.fileExists(atPath:path),"Refusing to replace \(path)")
    let d=CGImageDestinationCreateWithURL(URL(fileURLWithPath:path) as CFURL,UTType.png.identifier as CFString,1,nil)!
    CGImageDestinationAddImage(d,im,nil);precondition(CGImageDestinationFinalize(d))
}
func write(_ value:[String:Any],_ path:String) {
    precondition(!FileManager.default.fileExists(atPath:path))
    try! JSONSerialization.data(withJSONObject:value,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:path))
}
let source=CGImageSourceCreateWithURL(URL(fileURLWithPath:srcPath) as CFURL,nil)!
let im=CGImageSourceCreateImageAtIndex(source,0,nil)!
let input=context(im.width,im.height)
input.draw(im,in:CGRect(x:0,y:0,width:im.width,height:im.height))
let bytes=Array(Data(bytes:input.data!,count:im.width*im.height*4))
let cellW=Double(im.width)/4,cellH=Double(im.height)/2,scale=320/cellW
// A stringent foreground component excludes generation's low-alpha backdrop.
var labels=[Int](repeating:-1,count:im.width*im.height),components=[[Int]]()
for seed in labels.indices {
    if labels[seed] != -1 || bytes[seed*4+3] < 220 {continue}
    var queue=[seed],cursor=0
    let id=components.count;labels[seed]=id
    while cursor<queue.count {
        let p=queue[cursor];cursor += 1
        let x=p%im.width,y=p/im.width
        for (nx,ny) in [(x-1,y),(x+1,y),(x,y-1),(x,y+1)] {
            if nx<0 || ny<0 || nx>=im.width || ny>=im.height {continue}
            let q=ny*im.width+nx
            if labels[q] == -1 && bytes[q*4+3]>=220 {labels[q]=id;queue.append(q)}
        }
    }
    components.append(queue)
}
let majors=components.indices.filter{components[$0].count>3000}
print("Foreground complete-character components \(majors.count), sizes \(majors.map{components[$0].count})")
precondition(majors.count==8,"Expected 8 foreground snakes")
let ordered=majors.sorted {a,b in
    let ya=components[a].reduce(0.0){$0+Double($1/im.width)}/Double(components[a].count)
    let yb=components[b].reduce(0.0){$0+Double($1/im.width)}/Double(components[b].count)
    let ra=Int(ya/cellH),rb=Int(yb/cellH)
    if ra != rb {return ra<rb}
    let xa=components[a].reduce(0.0){$0+Double($1%im.width)}/Double(components[a].count)
    let xb=components[b].reduce(0.0){$0+Double($1%im.width)}/Double(components[b].count)
    return xa<xb
}
let guide=try! JSONSerialization.jsonObject(with:Data(contentsOf:URL(fileURLWithPath:"epsilon/art/sources/charlie-2d-master-v1/layout-guide-v2.json"))) as! [String:Any]
let guideFrames=guide["frames"] as! [[String:Any]]
// Visually registered posterior-head landmarks in the generated source canvas.
// They place complete drawings, not separately fitted skulls. Review precision
// is about 3 native pixels; collision-perfect rail conformity is not asserted.
let sourceSeats:[[Double]]=[[345,262],[909,260],[1456,243],[2044,225],[382,588],[937,561],[1482,551],[2056,535]]
var rawFrames=[[UInt8]](),frameRecords=[[String:Any]]()
let rawSheet=context(1280,nativeH*2),assembledSheet=context(1280,nativeH*2)
for c in [rawSheet,assembledSheet] {c.setFillColor(CGColor(red:0.157,green:0.137,blue:0.18,alpha:1));c.fill(CGRect(x:0,y:0,width:1280,height:nativeH*2))}
for i in 0..<8 {
    let comp=components[ordered[i]]
    let minX=comp.map{$0%im.width}.min()!,maxX=comp.map{$0%im.width}.max()!
    let minY=comp.map{$0/im.width}.min()!,maxY=comp.map{$0/im.width}.max()!
    let w=maxX-minX+1,h=maxY-minY+1
    let extracted=context(w,h),target=extracted.data!.assumingMemoryBound(to:UInt8.self)
    for p in comp {
        let q=((p/im.width-minY)*w+p%im.width-minX)*4
        for channel in 0..<4 {target[q+channel]=bytes[p*4+channel]}
    }
    let cellX=Double(i%4)*cellW,cellY=Double(i/4)*cellH
    let anchor=guideFrames[i]["head_anchor"] as! [Double]
    let dx=anchor[0]-(sourceSeats[i][0]-cellX)*scale
    // Register the straight body's transverse axis; let the front retain its
    // authored silhouette rather than warp it to force every guide landmark.
    let baselineSource=i<4 ? 265.0 : 627.0
    let dy=132-(baselineSource-cellY)*scale
    let x=(Double(minX)-cellX)*scale+dx
    let top=(Double(minY)-cellY)*scale+dy
    let native=context(nativeW,nativeH)
    native.draw(extracted.makeImage()!,in:CGRect(x:x,y:Double(nativeH)-top-Double(h)*scale,width:Double(w)*scale,height:Double(h)*scale))
    rawFrames.append(Array(Data(bytes:native.data!,count:nativeW*nativeH*4)))
    save(native.makeImage()!,output+String(format:"registered-front-v3-%03d.png",i))
    rawSheet.draw(native.makeImage()!,in:CGRect(x:(i%4)*nativeW,y:(1-i/4)*nativeH,width:nativeW,height:nativeH))
    frameRecords.append(["index":i,"component":ordered[i],"source_bounds":[minX,minY,w,h],"source_seat":sourceSeats[i],"common_scale":scale,"whole_front_translation":[dx,dy],"intended_head_anchor":anchor,"intended_tail_tip":guideFrames[i]["tail_tip"]!,"uncertainty_native_px":3])
}
// Reuse one complete posterior drawing, trimming only its far-forward straight
// run. The full head, bare neck, cream transition and curved elbow remain one
// untouched foreground painting. Each output is a complete assembled frame.
let posterior=rawFrames[0]
var tipX=nativeW
for y in 115..<150 {for x in 0..<180 {if posterior[(y*nativeW+x)*4+3]>220 {tipX=min(tipX,x)}}}
precondition(tipX>0 && tipX<50)
var manifestFrames=[[String:Any]](),checks=[[String:Any]]()
for i in 0..<8 {
    let target=context(nativeW,nativeH),dst=target.data!.assumingMemoryBound(to:UInt8.self)
    let front=rawFrames[i]
    let tail=guideFrames[i]["tail_tip"] as! [Double]
    let tailX=Int(tail[0].rounded())
    // Compare contour/color at possible straight-body cuts; no animation-time
    // search, deformation, blur, crossfade or head/body socket fitting exists.
    var bestCut=180,bestError=Double.greatestFiniteMagnitude
    for cut in 172...188 {
        let sx=tipX+cut-tailX
        if sx<0 || sx>=195 {continue}
        var error=0.0
        for y in 108..<154 {
            let a=(y*nativeW+sx)*4,b=(y*nativeW+cut)*4
            for channel in 0..<4 {
                let diff=Double(Int(posterior[a+channel])-Int(front[b+channel]))
                error += abs(diff)*(channel==3 ? 3 : 1)
            }
        }
        if error<bestError {bestError=error;bestCut=cut}
    }
    for y in 0..<nativeH {for x in 0..<nativeW {
        let q=(y*nativeW+x)*4
        if x>=bestCut {
            for channel in 0..<4 {dst[q+channel]=front[q+channel]}
        } else {
            let sx=x-tailX+tipX
            if sx>=0 && sx<nativeW {
                let p=(y*nativeW+sx)*4
                for channel in 0..<4 {dst[q+channel]=posterior[p+channel]}
            }
        }
    }}
    let name=String(format:"assembled-v3-%03d.png",i)
    save(target.makeImage()!,output+name)
    assembledSheet.draw(target.makeImage()!,in:CGRect(x:(i%4)*nativeW,y:(1-i/4)*nativeH,width:nativeW,height:nativeH))
    let data=Array(Data(bytes:target.data!,count:nativeW*nativeH*4))
    var edge=0,whiteVertical=0,greenVertical=0,preserved=0
    for y in 0..<nativeH {for x in 0..<nativeW {
        let p=(y*nativeW+x)*4
        if data[p+3]<220 {continue}
        if x==0 || y==0 || x==nativeW-1 || y==nativeH-1 {edge += 1}
        if x>=bestCut && data[p..<p+4].elementsEqual(front[p..<p+4]) {preserved += 1}
        if i==7 && y<100 {
            if data[p+1]>data[p] && data[p+1]>data[p+2] {greenVertical += 1}
            if data[p]>150 && data[p+1]>130 && data[p+2]>95 && abs(Int(data[p])-Int(data[p+1]))<65 {whiteVertical += 1}
        }
    }}
    precondition(edge==0,"Clipped frame \(i)")
    manifestFrames.append(["file":name,"index":i,"travel_px":Double(i)*13,"head_anchor":guideFrames[i]["head_anchor"]!,"tail_tip":tail])
    checks.append(["index":i,"posterior_cut_x":bestCut,"posterior_source_tip_x":tipX,"tail_target_x":tailX,"cut_rgba_absolute_error":bestError,"unchanged_front_pixels":preserved,"canvas_edge_opaque_pixels":edge,"north_upper_green_pixels":greenVertical,"north_upper_cream_candidates":whiteVertical])
}
save(rawSheet.makeImage()!,previews+"registered-fronts-v3.png")
save(assembledSheet.makeImage()!,previews+"assembled-poses-v3.png")
let sha=SHA256.hash(data:try! Data(contentsOf:URL(fileURLWithPath:srcPath))).map{String(format:"%02x",$0)}.joined()
let manifest:[String:Any] = ["version":"2d-assembled-v3","fps":12,"frame_size":[nativeW,nativeH],"frame_spacing_px":13,"reference":"res://art/exports/arena-review-v4/charlie-east-finish-v1.png","source":srcPath,"source_sha256":sha,"frames":manifestFrames,"limitations":"Authored local turn with manually registered whole fronts and common straight posterior. Exact physical rail/collision alignment, scale-flow continuity around painted bends and artistic approval are not established. No general renderer, steering or growth."]
write(manifest,output+"manifest-v3.json")
write(["source_sha256":sha,"source_size":[im.width,im.height],"foreground_alpha_threshold":220,"registration":frameRecords,"checks":checks,"note":"Masks extract source foreground only. Upper-North cream counts are diagnostics, not a semantic anatomical guarantee. Shared posterior fixes tail progression, not exact full centerline length."],previews+"registration-checks-v3.json")
print("PASS 8 registered complete fronts, common unwarped posterior; no opaque canvas-edge clipping; source front pixels retained. Artistic and exact-route checks remain separate.")
