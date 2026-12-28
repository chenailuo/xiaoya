import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

// Reuse the vector models in both video and Flutter. Transparent PNGs contain
// only the movable piece. The backdrop, transit paths and prompts live in Dart.
func buildPieces(_ destination:URL)throws {
    try FileManager.default.createDirectory(at:destination,withIntermediateDirectories:true)
    func asset(_ key:String,_ w:Int,_ h:Int,_ body:(Stage)->Void){
        let bitmap=CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        let g=CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:rgb,bitmapInfo:bitmap)!
        g.clear(CGRect(x:0,y:0,width:w,height:h))
        g.translateBy(x:D(w)/2,y:D(h)/2)
        g.scaleBy(x:1,y:-1)
        body(Stage(g:g,t:0))
        let name=destination.appendingPathComponent(key+".png")
        let out=CGImageDestinationCreateWithURL(name as CFURL,UTType.png.identifier as CFString,1,nil)!
        CGImageDestinationAddImage(out,g.makeImage()!,nil)
        precondition(CGImageDestinationFinalize(out))
    }
    for (i,name) in ["ball","car","robot"].enumerated(){
        asset(name,384,384){$0.toy(i,0,i==2 ? 18:0,[2.5,1.9,2.04][i])}
    }
    for (i,name) in ["apple","banana","strawberry"].enumerated(){
        asset(name,384,384){$0.food(i,0,16,[2.72,2.17,2.5][i])}
    }
    for (i,name) in ["rabbit","panda","bear"].enumerated(){
        asset(name,420,480){$0.critter([.rabbit,.panda,.bear][i],0,231,i==0 ? 0.86:1.0,wave:0.15)}
    }
    asset("hat",576,360){$0.hat(0,124,2)}
    asset("scarf",540,312){$0.scarf(0,-128,1.87)}
    asset("boots",504,184){$0.boots(0,76,1.91)}
    asset("chick",388,432){$0.chick(0,197,1.14)}
    asset("fish",450,318){$0.fish(20,8,1.7)}
    asset("turtle",512,316){$0.turtle(46,-14,1.58)}
    asset("crab",512,330){$0.crab(0,56,1.34)}
    asset("box_back",732,384){$0.box(0,161,2,front:false)}
    asset("box_front",732,384){$0.box(0,161,2,front:true)}
    asset("engine",560,560){v in v.place(-20,191,2){v.engine(0,0,0)}}
    for n in 0..<3 {asset("wagon_\(n)",516,360){v in v.place(0,98,2){v.car(0,0,n,0)}}}
    for (i,name) in ["square","triangle","circle"].enumerated(){
        asset(name,432,432){$0.shape(i,0,i==1 ? 16:0,[1.6,1.18,3.14][i])}
    }
    asset("snow_bear",600,720){$0.critter(.bear,0,316,1.34)}
    asset("happy_bear",600,720){$0.critter(.bear,0,316,1.34,wave:0.45,chew:true)}
    asset("dressed",640,760){
        $0.critter(.bear,0,342,1.24)
        $0.hat(0,-144,1.24)
        $0.scarf(0,142,1.24)
        $0.boots(0,342,1.24)
    }

    for (i,key) in ["happy","sad","sleepy"].enumerated() {
        asset(key,540,540){$0.sproutFace(i,0,33,1.83)}
    }
    for (i,key) in ["dog","cat","bunny"].enumerated(){
        asset(key,540,540){$0.pet(i,0,i==2 ? 106:16,i==2 ? 1.48:1.65)}
    }
    for (i,key) in ["bread","cheese","tomato"].enumerated(){
        asset(key,660,264){$0.foodLayer(i,0,0,2)}
    }
    asset("sun",550,550){$0.sun(0,0,1.97)}
    asset("moon",536,536){$0.moon(0,0,2.12)}
    asset("cloud",550,360){$0.cloud(0,36,2,0xb5cee8)}
    asset("flower",458,458){$0.petalFlower(0,0,2.16)}
    asset("pot",660,432){$0.pot(0,-96,2)}
    asset("seed",374,374){$0.seed(0,-16,4.1)}
    asset("can",596,348){$0.can(47,16,2,0)}
    asset("lamp_on",560,560){$0.lamp(0,203,2.19,true)}
    asset("lamp_off",560,560){$0.lamp(0,203,2.19,false)}
    asset("storybook",623,441){$0.storyBook(0,0,2)}
}
