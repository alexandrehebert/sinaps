// Extract complete directional head+neck masters. No face warping or jaw recolor.
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import CryptoKit
let sourceRevision=(CommandLine.arguments.contains("--v4") || CommandLine.arguments.contains("--v5") || CommandLine.arguments.contains("--v6")) ? "v3" : (CommandLine.arguments.contains("--v3") ? "v2" : "v1")
let sourcePath="epsilon/art/sources/charlie-2d-perspective-v2/turnaround-"+sourceRevision+".png"
let output="epsilon/art/exports/charlie-2d-perspective-v2/"
let preview="epsilon/art/previews/round-42-charlie-2d-perspective/"
let revision=CommandLine.arguments.contains("--v6") ? "v6" : (CommandLine.arguments.contains("--v5") ? "v5" : (CommandLine.arguments.contains("--v4") ? "v4" : (CommandLine.arguments.contains("--v3") ? "v3" : (CommandLine.arguments.contains("--v2") ? "v2" : "v1"))))
let native=256,scale=revision=="v1" ? 0.7 : 0.6,anchor=128.0
func context(_ w:Int,_ h:Int)->CGContext {
    let c=CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.interpolationQuality = .none;return c
}
func save(_ image:CGImage,_ path:String) {
    precondition(!FileManager.default.fileExists(atPath:path),"Refusing to overwrite \(path)")
    let d=CGImageDestinationCreateWithURL(URL(fileURLWithPath:path) as CFURL,UTType.png.identifier as CFString,1,nil)!
    CGImageDestinationAddImage(d,image,nil);precondition(CGImageDestinationFinalize(d))
}
func json(_ value:[String:Any],_ path:String) {
    precondition(!FileManager.default.fileExists(atPath:path))
    try! JSONSerialization.data(withJSONObject:value,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:path))
}
let src=CGImageSourceCreateWithURL(URL(fileURLWithPath:sourcePath) as CFURL,nil)!
let image=CGImageSourceCreateImageAtIndex(src,0,nil)!,w=image.width,h=image.height
let input=context(w,h);input.draw(image,in:CGRect(x:0,y:0,width:w,height:h))
let bytes=Array(Data(bytes:input.data!,count:w*h*4))
var labels=[Int](repeating:-1,count:w*h),components=[[Int]]()
for seed in labels.indices {
    if labels[seed] != -1 || bytes[seed*4+3]<220 {continue}
    var queue=[seed],cursor=0;let id=components.count;labels[seed]=id
    while cursor<queue.count {
        let p=queue[cursor];cursor += 1;let x=p%w,y=p/w
        for (nx,ny) in [(x-1,y),(x+1,y),(x,y-1),(x,y+1)] {
            if nx<0 || ny<0 || nx>=w || ny>=h {continue}
            let q=ny*w+nx
            if labels[q] == -1 && bytes[q*4+3]>=220 {labels[q]=id;queue.append(q)}
        }
    }
    components.append(queue)
}
let major=components.indices.filter{components[$0].count>1000}
print("Detected foreground components \(major.count): \(major.map{components[$0].count})")
precondition(major.count==24,"Need24 complete foreground assemblies")
func centroid(_ id:Int)->(Double,Double) {
    let ps=components[id]
    return (ps.reduce(0.0){$0+Double($1%w)}/Double(ps.count),ps.reduce(0.0){$0+Double($1/w)}/Double(ps.count))
}
let ordered=major.sorted {a,b in
    let ca=centroid(a),cb=centroid(b),ra=Int(ca.1/(Double(h)/4)),rb=Int(cb.1/(Double(h)/4))
    return ra==rb ? ca.0<cb.0 : ra<rb
}
var views=[[String:Any]](),reports=[[String:Any]](),nativeImages=[CGImage]()
let sheet=context(1152,768)
sheet.setFillColor(CGColor(red:40/255,green:35/255,blue:46/255,alpha:1));sheet.fill(CGRect(x:0,y:0,width:1152,height:768))
for i in 0..<24 {
    let angle=Double(i)*Double.pi/12,dx=cos(angle),dy=sin(angle),nx = -sin(angle),ny=cos(angle)
    let pixels=components[ordered[i]]
    func along(_ p:Int)->Double {Double(p%w)*dx+Double(p/w)*dy}
    func across(_ p:Int)->Double {Double(p%w)*nx+Double(p/w)*ny}
    let rear=pixels.map{along($0)}.min()!,front=pixels.map{along($0)}.max()!
    let portAlong=rear+8,clipAlong=rear+3.5
    let portPixels=pixels.filter{abs(along($0)-portAlong)<1.8}
    precondition(portPixels.count>=12,"No broad posterior port at \(i)")
    let lo=portPixels.map{across($0)}.min()!,hi=portPixels.map{across($0)}.max()!,mid=(lo+hi)/2
    let portX=dx*portAlong+nx*mid,portY=dy*portAlong+ny*mid
    let nativeHalf=(hi-lo+1)*scale/2
    precondition(nativeHalf>9 && nativeHalf<23,"Implausible neck port \(i):\(nativeHalf)")
    let minX=pixels.map{$0%w}.min()!,maxX=pixels.map{$0%w}.max()!,minY=pixels.map{$0/w}.min()!,maxY=pixels.map{$0/w}.max()!
    let cropW=maxX-minX+1,cropH=maxY-minY+1
    let extracted=context(cropW,cropH),dst=extracted.data!.assumingMemoryBound(to:UInt8.self)
    for p in pixels where along(p)>=clipAlong {
        let q=((p/w-minY)*cropW+p%w-minX)*4
        for channel in 0..<4 {dst[q+channel]=bytes[p*4+channel]}
    }
    let out=context(native,native)
    let left=anchor+(Double(minX)-portX)*scale,top=anchor+(Double(minY)-portY)*scale
    out.draw(extracted.makeImage()!,in:CGRect(x:left,y:Double(native)-top-Double(cropH)*scale,width:Double(cropW)*scale,height:Double(cropH)*scale))
    let painted=out.makeImage()!,data=Array(Data(bytes:out.data!,count:native*native*4))
    var clipped=0,cream=0,gold=0,opaque=0,bx=native,by=native,ex=0,ey=0
    for y in 0..<native {for x in 0..<native {
        let q=(y*native+x)*4
        if data[q+3]<220 {continue}
        opaque += 1;bx=min(bx,x);by=min(by,y);ex=max(ex,x);ey=max(ey,y)
        if x==0 || y==0 || x==native-1 || y==native-1 {clipped += 1}
        let r=Int(data[q]),g=Int(data[q+1]),b=Int(data[q+2])
        if r>120 && g>105 && b>75 && r-g>0 && r-g<70 && g-b>5 && g-b<65 {cream += 1}
        if r>120 && r>g+10 && g>b+25 {gold += 1}
    }}
    precondition(clipped==0 && opaque>900,"Clipped/empty assembled pose\(i)")
    // A posterior width measured on one source line can include a jagged edge
    // that narrows inside the overlap. Calibrate the declared single port to
    // the actual opaque corridor, including the renderer's +/-7.5deg selection.
    var safeHalf=nativeHalf
    var coverageProbes=0
    if revision=="v3" || revision=="v4" || revision=="v5" || revision=="v6" {
        safeHalf=min(18,nativeHalf)
        func covered(_ half:Double)->Bool {
            for tick in -15...15 {
                let actual=angle+Double(tick)*Double.pi/360
                let ax=cos(actual),ay=sin(actual)
                // The endpoint must be occluded. Inside the overlap the tube
                // and paint legitimately share the visible curved contour;
                // requiring a full cap at every interior line overnarrows it.
                for lead in (revision=="v3" ? [0.0,1.0,2.0,3.0] : [3.0]) {
                    for probe in 0..<55 {
                        let across = revision=="v6" ? (-half+1)+(2*half-2)*Double(probe)/54 : half*(-0.9+1.8*Double(probe)/54)
                        let px=anchor+ax*lead-ay*across,py=anchor+ay*lead+ax*across
                        // Godot stores Vector2 vertices in float32. Check both
                        // sides of a source-pixel boundary rather than relying
                        // on Double rounding a mathematically integral point.
                        let offsets=(revision=="v5" || revision=="v6") ? [-0.01,0.0,0.01] : [0.0]
                        for ox in offsets {for oy in offsets {
                            let x=Int(floor(px+ox)),y=Int(floor(py+oy))
                            coverageProbes += 1
                            if x<0 || y<0 || x>=native || y>=native || data[(y*native+x)*4+3]<220 {return false}
                        }}
                    }
                }
            }
            return true
        }
        while safeHalf>11 && !covered(safeHalf) {safeHalf -= 0.1}
        precondition(safeHalf>=12,"Source port requires excessive narrowing at\(i):\(safeHalf)")
        precondition(covered(safeHalf),"Opaque corridor not verified at\(i)")
    }
    let reusePaint=revision=="v5" || revision=="v6"
    let paintRevision=reusePaint ? "v4" : revision
    let name=String(format:"front-\(paintRevision)-%03d.png",i*15)
    if !reusePaint {save(painted,output+name)}
    else {precondition(FileManager.default.fileExists(atPath:output+name),"V5 reuses existing V4 artwork")}
    nativeImages.append(painted)
    // Actual leading painted pixels determine a mouth/nose landmark diagnostic.
    let leading=pixels.filter{along($0)>front-4}
    let noseAcross=leading.map{across($0)}.reduce(0,+)/Double(leading.count)
    let muzzle=[anchor+scale*((front-portAlong)*dx+(noseAcross-mid)*nx),anchor+scale*((front-portAlong)*dy+(noseAcross-mid)*ny)]
    views.append(["id":String(format:"yaw-%03d",i*15),"angle":angle,"texture":name,"port":[anchor,anchor],"muzzle":muzzle,"port_half_width_px":safeHalf,"measured_line_half_width_px":nativeHalf,"overlap_px":(portAlong-clipAlong)*scale,"source_component":ordered[i]])
    reports.append(["index":i,"angle_degrees":i*15,"source_port":[portX,portY],"source_port_half_span":(hi-lo+1)/2,"native_port_half_width":safeHalf,"measured_native_line_half_width":nativeHalf,"opaque_corridor_probes":coverageProbes,"native_bounds":[bx,by,ex-bx+1,ey-by+1],"clipped_opaque_pixels":clipped,"cream_candidates":cream,"amber_candidates":gold,"opaque_pixels":opaque,"muzzle_axis_error_px":scale*(noseAcross-mid)])
    // All drawings at SAME scale; only review-panel placement differs.
    let crop=painted.cropping(to:CGRect(x:max(0,bx-5),y:max(0,by-5),width:min(native-bx+5,ex-bx+11),height:min(native-by+5,ey-by+11)))!
    let x=Double((i%6)*192)+(192-Double(crop.width)*1.5)/2,topPanel=Double((i/6)*192)+(192-Double(crop.height)*1.5)/2
    sheet.draw(crop,in:CGRect(x:x,y:768-topPanel-Double(crop.height)*1.5,width:Double(crop.width)*1.5,height:Double(crop.height)*1.5))
}
save(sheet.makeImage()!,preview+"directions-"+revision+".png")
let sha=SHA256.hash(data:try! Data(contentsOf:URL(fileURLWithPath:sourcePath))).map{String(format:"%02x",$0)}.joined()
let manifest:[String:Any] = ["version":"fixed-camera-yaw-"+revision,"canvas_size":[native,native],"nominal_body_width_px":30,"source":sourcePath,"source_sha256":sha,"common_nearest_scale":scale,"views":views,"limitations":"Whole-head/neck assembly with measured posterior alpha port. Headings are authored15degree yaw views; exact face landmarks and artistic approval remain separate. Fixed art pixel phases are not continuous skin advection." ]
json(manifest,output+"manifest-"+revision+".json")
json(["source_sha256":sha,"source_size":[w,h],"alpha_threshold":220,"common_nearest_scale":scale,"posterior_clip_native_px":4.5*scale,"source_pixel_boundary_guard":(revision=="v5" || revision=="v6") ? 0.01 : 0.0,"terminal_sampling_inset":revision=="v6" ? "absolute1nativepixel" : "10percentofhalfwidth","pose_checks":reports,"notes":"Gold/cream counts are diagnostics; inspect art semantics. One shared-port wholefront, no separate skull/neck warp or runtime opacity fade."],preview+"asset-checks-"+revision+".json")
print("PASS24 fullhead+neck assemblies, common\(scale)nearestscale, measuredposteriorports, no clippedopaqueedges")
