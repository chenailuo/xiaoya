import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

// Draw every density from the artwork used in the films. The iOS icon
// intentionally has no alpha channel or pre-rounded corners.
func buildBrand(_ root: URL, preview: Bool) throws {
    func output(_ name: String, _ pixels: Int, splash: Bool = false) {
        let alpha: CGImageAlphaInfo = splash ? .premultipliedFirst : .noneSkipFirst
        let bitmap = alpha.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        let g = CGContext(data: nil, width: pixels, height: pixels,
                          bitsPerComponent: 8, bytesPerRow: pixels*4, space: rgb, bitmapInfo: bitmap)!
        g.translateBy(x: 0, y: D(pixels))
        g.scaleBy(x: D(pixels)/400, y: -D(pixels)/400)
        let stage = Stage(g: g,t: 0)
        if splash {
            stage.chick(193, 367, 0.95, wing: 0.92, talk: true)
            stage.star(66, 100, 20, 0xffba30, 0.22)
            stage.star(318, 57, 14, 0x41bba3, -0.23)
        } else {
            let gradient = CGGradient(colorsSpace: rgb, colors: [color(0x39cbd1), color(0xb3f5df)] as CFArray, locations:nil)!
            g.drawLinearGradient(gradient, start: .zero, end: CGPoint(x:0,y:400),options:[])
            stage.glow(190,150,250,244,white,0.46)
            stage.star(67,80,21,white,-0.29)
            stage.star(319,67,14,white,0.24)
            stage.chick(194,454,1.22,tilt:0.01,wing:0.76,talk:true)
        }
        let target = root.appendingPathComponent(name)
        let file = CGImageDestinationCreateWithURL(target as CFURL, UTType.png.identifier as CFString, 1, nil)!
        CGImageDestinationAddImage(file,g.makeImage()!,nil)
        precondition(CGImageDestinationFinalize(file))
    }
    if preview {
        output("build/theater/icon.png",240)
        output("build/theater/launch.png",192,splash:true)
        return
    }
    let prefix = "ios/Runner/Assets.xcassets/"
    let icons = prefix + "AppIcon.appiconset/"
    let content = try Data(contentsOf:root.appendingPathComponent(icons+"Contents.json"))
    let manifest = try JSONSerialization.jsonObject(with:content) as! [String:Any]
    var rendered = Set<String>()
    for entry in manifest["images"] as! [[String:String]] {
        guard let name = entry["filename"], rendered.insert(name).inserted else {continue}
        let pt = D(entry["size"]!.split(separator:"x")[0])!
        let scale = D(entry["scale"]!.dropLast())!
        output(icons + name,Int(pt*scale))
    }
    for i in 1...3 {
        let suffix = i == 1 ? "" : "@\(i)x"
        output(prefix+"LaunchImage.imageset/LaunchImage"+suffix+".png",184*i,splash:true)
    }
    for (density,px) in [("mdpi",48),("hdpi",72),("xhdpi",96),("xxhdpi",144),("xxxhdpi",192)] {
        output("android/app/src/main/res/mipmap-"+density+"/ic_launcher.png",px)
    }
}
