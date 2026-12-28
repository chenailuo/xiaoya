import Foundation
import AVFoundation
import CoreGraphics
import CoreVideo

struct Episode:Decodable{
    let id:String
    let scene:String
    let poster:D
    let length:Int
}
let cwd=URL(fileURLWithPath:FileManager.default.currentDirectoryPath,isDirectory:true)
let assets=cwd.appendingPathComponent("xiaoya_l0/assets")
let build=cwd.appendingPathComponent("xiaoya_l0/build/theater")
let films=assets.appendingPathComponent("movies")
let entries=try JSONDecoder().decode([Episode].self,from:Data(contentsOf:cwd.appendingPathComponent("xiaoya_l0/assets/movies/episodes.json")))
let w=1280,h=720,fps=24
let bitmap=CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
let cacheSize=CGSize(width:w,height:h)
func failure(_ text:String) -> Never {
    fputs(text+"\n",stderr);exit(1)
}
func cachedBackdrop(_ e:Episode)->CGImage{
    let picture=loadImage(assets.appendingPathComponent("images/scenes/"+e.scene+".png"))
    let g=CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:rgb,bitmapInfo:bitmap)!
    let k=max(D(w)/D(picture.width),D(h)/D(picture.height))
    let rect=CGRect(x:(D(w)-D(picture.width)*k)/2,y:(D(h)-D(picture.height)*k)/2,width:D(picture.width)*k,height:D(picture.height)*k)
    g.interpolationQuality = .high
    g.draw(picture,in:rect)
    return g.makeImage()!
}
func draw(_ g:CGContext,_ e:Episode,_ bg:CGImage,_ t:D){
    g.draw(bg,in:CGRect(origin:.zero,size:cacheSize))
    g.translateBy(x:0,y:D(h))
    g.scaleBy(x:1,y:-1)
    let stage=Stage(g:g,t:t)
    stage.scene(e.id)
}
func still(_ e:Episode,_ bg:CGImage,_ t:D)->CGImage{
    let g=CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:rgb,bitmapInfo:bitmap)!
    draw(g,e,bg,t)
    return g.makeImage()!
}
func sample(_ e:Episode,_ bg:CGImage){
    let g=CGContext(data:nil,width:4*320,height:3*180,bitsPerComponent:8,bytesPerRow:1280*4,space:rgb,bitmapInfo:bitmap)!
    for i in 0..<12{
        let t=D(e.length)*(D(i)+0.55)/12
        g.draw(still(e,bg,t),in:CGRect(x:i%4*320,y:(2-i/4)*180,width:320,height:180))
    }
    jpeg(g.makeImage()!,build.appendingPathComponent(e.id+"-strip.jpg"))
}
func encode(_ e:Episode,_ bg:CGImage,_ url:URL)throws{
    let writer=try AVAssetWriter(outputURL:url,fileType:.mp4)
    let settings:[String:Any]=[
        AVVideoCodecKey:AVVideoCodecType.h264,AVVideoWidthKey:w,AVVideoHeightKey:h,
        AVVideoCompressionPropertiesKey:[AVVideoAverageBitRateKey:1_800_000,AVVideoExpectedSourceFrameRateKey:fps,AVVideoMaxKeyFrameIntervalKey:fps*2,AVVideoProfileLevelKey:AVVideoProfileLevelH264MainAutoLevel]
    ]
    let track=AVAssetWriterInput(mediaType:.video,outputSettings:settings)
    let props:[String:Any]=[kCVPixelBufferPixelFormatTypeKey as String:kCVPixelFormatType_32BGRA,kCVPixelBufferWidthKey as String:w,kCVPixelBufferHeightKey as String:h,kCVPixelBufferCGImageCompatibilityKey as String:true,kCVPixelBufferCGBitmapContextCompatibilityKey as String:true]
    let adaptor=AVAssetWriterInputPixelBufferAdaptor(assetWriterInput:track,sourcePixelBufferAttributes:props)
    writer.add(track)
    guard writer.startWriting() else{failure("start \(String(describing:writer.error))")}
    writer.startSession(atSourceTime:.zero)
    guard let pool=adaptor.pixelBufferPool else{failure("missing pixel buffer pool")}
    for i in 0..<(fps*e.length){
        autoreleasepool{
            var attempts=0
            while !track.isReadyForMoreMediaData {
                if writer.status != .writing || attempts>15000 {failure("stall \(String(describing:writer.error))")}
                attempts+=1;Thread.sleep(forTimeInterval:0.002)
            }
            var item:CVPixelBuffer?
            let status=CVPixelBufferPoolCreatePixelBuffer(nil,pool,&item)
            guard status==kCVReturnSuccess,let p=item else{failure("pool allocation failed \(status)")}
            CVPixelBufferLockBaseAddress(p,[])
            let g=CGContext(data:CVPixelBufferGetBaseAddress(p),width:w,height:h,bitsPerComponent:8,bytesPerRow:CVPixelBufferGetBytesPerRow(p),space:rgb,bitmapInfo:bitmap)!
            draw(g,e,bg,D(i)/D(fps))
            g.flush()
            CVPixelBufferUnlockBaseAddress(p,[])
            if !adaptor.append(p,withPresentationTime:CMTime(value:Int64(i),timescale:Int32(fps))) {failure("append failed \(String(describing:writer.error))")}
        }
    }
    writer.endSession(atSourceTime:CMTime(seconds:D(e.length),preferredTimescale:600))
    track.markAsFinished()
    let gate=DispatchSemaphore(value:0)
    writer.finishWriting { gate.signal() }
    _=gate.wait(timeout:.now()+90)
    if writer.status != .completed {failure("encode \(String(describing:writer.error))")}
}
func compose(_ e:Episode,_ silent:URL,_ output:URL)throws{
    let comp=AVMutableComposition()
    let time=CMTime(seconds:D(e.length),preferredTimescale:600)
    for (file,kind) in [(silent,AVMediaType.video),(build.appendingPathComponent(e.id+".wav"),.audio)] {
        let asset=AVURLAsset(url:file)
        let track=asset.tracks(withMediaType:kind).first!
        let into=comp.addMutableTrack(withMediaType:kind,preferredTrackID:kCMPersistentTrackID_Invalid)!
        try into.insertTimeRange(CMTimeRange(start:.zero,duration:time),of:track,at:.zero)
    }
    let session=AVAssetExportSession(asset:comp,presetName:AVAssetExportPresetHighestQuality)!
    session.outputURL=output
    session.outputFileType = .mp4
    session.shouldOptimizeForNetworkUse=true
    let semaphore=DispatchSemaphore(value:0)
    session.exportAsynchronously{semaphore.signal()}
    _=semaphore.wait(timeout:.now()+240)
    if session.status != .completed {failure("mux \(String(describing:session.error))")}
    let verify=AVURLAsset(url:output)
    precondition(abs(verify.duration.seconds-D(e.length))<0.15)
    for kind in [AVMediaType.video,.audio]{
        precondition(verify.tracks(withMediaType:kind).count==1)
    }
}
try FileManager.default.createDirectory(at:build,withIntermediateDirectories:true)
try FileManager.default.createDirectory(at:films,withIntermediateDirectories:true)
let args=CommandLine.arguments.dropFirst()
if args.contains("brand") || args.contains("brand-preview") {
    try buildBrand(assets.deletingLastPathComponent(), preview:args.contains("brand-preview"))
}
if args.contains("pieces"){try buildPieces(assets.appendingPathComponent("images/pieces"))}
for e in entries where args.contains(e.id)||args.contains("all") {
    let bg=cachedBackdrop(e)
    if args.contains("sample"){sample(e,bg);continue}
    let final=films.appendingPathComponent(e.id+".mp4")
    if !args.contains("update") && FileManager.default.fileExists(atPath:final.path){continue}
    let stamp=UUID().uuidString
    let video=build.appendingPathComponent(stamp+".mp4")
    let rendered=build.appendingPathComponent(stamp+"-sound.mp4")
    defer {try? FileManager.default.removeItem(at:video)}
    try encode(e,bg,video)
    try compose(e,video,rendered)
    if FileManager.default.fileExists(atPath:final.path){
        _=try FileManager.default.replaceItemAt(final,withItemAt:rendered)
    }else{try FileManager.default.moveItem(at:rendered,to:final)}
    jpeg(still(e,bg,e.poster),films.appendingPathComponent(e.id+".jpg"))
    print("Built",e.id,e.length,"seconds");fflush(stdout)
}
