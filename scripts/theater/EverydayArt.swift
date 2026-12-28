import Foundation
import CoreGraphics

// Each object is drawn in its own coordinates. These same poses are exported
// as transparent interactive pieces. One art unit corresponds to one film pixel.
extension Stage {
    func sproutFace(_ mood:Int,_ x:D,_ y:D,_ s:D=1,_ angle:D=0,talk:Bool=false){
        place(x,y,s,angle){
            for d in [-1.0,1.0] {
                place(0,-92,1,d*0.84){
                    egg(0,-28,18,37,0x7dca43)
                    line(0,-8,0,-43,3,0x64a63c)
                }
            }
            egg(0,0,134,111,0xffcc32,0.11)
            glow(-42,-61,65,33,cream,0.68)
            for d in [-1.0,1.0] {
                glow(d*87,27,27,17,0xff6a5b,0.75)
                if mood==0{
                    curve(d*56-16,1,d*56,-26,d*56+16,1,8,cocoa)
                }else if mood==1{
                    eye(53*d,-4,15,0,blink())
                    curve(39*d,-39,51*d,-28,69*d,-32,6,cocoa)
                    let drop=(t*1.02).truncatingRemainder(dividingBy:1)
                    place(62*d,20+44*drop,0.88,0,1-drop){
                        polygon([(-7,2),(0,-13),(7,2)],0x59ceff,5)
                        egg(0,5,9,9,0x5dcdfa)
                    }
                }else{
                    curve(52*d-17,-5,52*d,9,52*d+17,-5,7,cocoa)
                }
            }
            let opening=talk ? 6*sin(24*t):0
            switch mood {
            case 0:
                egg(0,37,28,24+opening,0xcb521b)
                oval(0,46+opening,15,9,0xff9462)
                curve(-26,24,0,31,26,24,7,0xff801a)
            case 1:
                curve(-23,42,0,21-opening,23,42,13,0xed7020)
            default:
                let yaw=6+5*sin(3*t)
                egg(0,32,21,13+yaw,0xff8224)
                oval(0,32,11,6+yaw,0x9f4f26)
            }
        }
    }

    func pet(_ id:Int,_ x:D,_ y:D,_ scale:D,_ angle:D=0){
        place(x,y,scale,angle){
            let fur=[0xf4c681,0xf89842,0xfffaed][id]
            for d in [-1.0,1.0] {
                if id==0 {
                    place(104*d,-46,1,-0.54*d+0.08*sin(6*t)){
                        egg(0,0,43,90,0x925039)
                    }
                }else if id==1 {
                    place(72*d,-74,1,0.32*d){
                        polygon([(-43,18),(0,-60),(43,18)],fur,22)
                        polygon([(-20,6),(0,-36),(20,6)],0xff9b94,10)
                    }
                }else{
                    place(49*d,-93,1,d*(0.15+0.09*sin(t*3))){
                        egg(0,-26,34,108,fur);egg(0,-35,16,76,0xffb2bc)
                    }
                }
            }
            egg(0,0,124,102,fur,0.1)
            if id==0 {egg(-57,-23,40,48,0xb36a41)}
            if id==1 {
                for i in -1...1 {place(D(i)*25,-82,1,D(i)*0.14){oval(0,0,8,18,0xbf5a29)}}
            }
            for d in [-1.0,1.0] {
                eye(53*d,-13,14,0,blink(D(id)))
                glow(87*d,21,23,14,0xff7e79,0.79)
                egg(19*d,31,36,29,0xffefd0,0.03)
                if id==1 {
                    for j in [-1.0,1.0]{line(85*d,37+j*6,150*d,37+j*22,4,cocoa)}
                }
            }
            egg(0,18,id==0 ? 24:14,12,id==0 ? cocoa:0xef7f83)
            curve(-22,39,-11,53,0,35,5,cocoa)
            curve(0,35,11,53,22,39,5,cocoa)
        }
    }

    func cloud(_ x:D,_ y:D,_ scale:D,_ fill:Int){
        place(x,y,scale){
            egg(-74,6,55,47,fill,0.07)
            egg(68,2,60,51,fill,0.07)
            egg(-9,-23,70,69,fill,0.07)
            oval(0,18,95,39,fill)
        }
    }
    func sun(_ x:D,_ y:D,_ scale:D) {
        place(x,y,scale){
            for i in 0..<12{
                place(0,0,1,D(i)*tau/12+t*0.23){
                    line(0,-98,0,-124-4*sin(t*4),15,0xffaf19)
                }
            }
            egg(0,0,86,86,0xffd328)
            for d in [-1.0,1.0]{
                eye(34*d,-5,10,0,blink());glow(56*d,18,16,12,0xff7160,0.95)
            }
            curve(-18,16,0,43,18,16,6,cocoa)
        }
    }
    func moon(_ x:D,_ y:D,_ scale:D){
        place(x,y,scale){
            glow(0,0,156,156,0xfff198,0.58)
            egg(0,0,89,89,0xffe086,0.13)
            for d in [-1.0,1.0]{
                curve(d*32-11,-4,d*32,7,d*32+11,-4,5,cocoa)
                glow(53*d,17,14,9,0xff8474,0.9)
            }
            oval(-42,-49,14,11,0xf5c464)
            oval(-55,-29,8,7,0xf5c464)
            oval(44,48,12,10,0xf5c464)
            curve(-14,18,0,33,14,18,5,cocoa)
        }
    }

    func petalFlower(_ x:D,_ y:D,_ scale:D,_ rotate:D=0){
        place(x,y,scale,rotate){
            for i in 0..<9{
                place(0,0,1,D(i)*tau/9){egg(0,-55,26,44,0xffd32d)}
            }
            egg(0,0,47,47,0xdf7624)
            eye(-17,-5,6);eye(17,-5,6)
            curve(-9,9,0,20,9,9,4,cocoa)
        }
    }

    func pot(_ x:D,_ y:D,_ scale:D=1){
        place(x,y,scale){
            polygon([(-132,0),(132,0),(101,131),(-101,131)],0xc55a38,28)
            polygon([(-132,-12),(132,-12),(101,119),(-101,119)],0xf18d58,28)
            slab(-160,-24,320,55,16,0xffae65)
            oval(0,-22,153,28,0xb14d30)
            oval(0,-17,141,23,0x70432e)
            star(0,79,29,cream)
        }
    }
    func seed(_ x:D,_ y:D,_ scale:D){
        place(x,y,scale,0.53){
            egg(0,4,28,39,0xad6236)
            curve(-15,-13,-24,9,-8,27,5,cream,0.68)
        }
    }
    func can(_ x:D,_ y:D,_ scale:D,_ angle:D){
        place(x,y,scale,angle){
            curve(47,-38,169,-12,49,38,18,0x158aa2)
            polygon([(-60,24),(-143,-62),(-31,-6)],0x0baacc,14)
            line(-155,-48,-128,-78,16,0x067eaa)
            slab(-72,-60,144,125,29,0x28c4ce)
            rect(-76,-61,152,17,8,0x119fae)
            star(0,3,32,cream)
        }
    }
    func foodLayer(_ id:Int,_ x:D,_ y:D,_ scale:D,_ angle:D=0) {
        place(x,y,scale,angle){
            switch id{
            case 0:
                slab(-149,-45,298,90,41,0xc07837)
                rect(-148,-56,296,87,40,0xf6b65e)
                rect(-133,-49,266,64,32,0xffda8e)
                for i in 0..<7{
                    let k=D(i)
                    oval(-92+k*31,-12+10*sin(k*4),7,4,cream)
                }
            case 1:
                slab(-154,-31,308,62,14,0xffa317)
                rect(-154,-42,308,53,17,0xffd333)
                for i in 0..<6{
                    let k=D(i)
                    oval(-123+k*47,-11+8*cos(k*3),10,7,0xed9516)
                }
            default:
                egg(0,6,145,45,0xdb2939)
                oval(0,-10,142,37,0xff463f)
                oval(0,-10,121,29,0xff8d58)
                for i in 0..<4 {
                    let a=D(i)*tau/4
                    oval(73*cos(a),-10+18*sin(a),22,8,0xf0513d)
                    oval(73*cos(a)+12,-12+18*sin(a),6,3,cream)
                }
            }
        }
    }
    func lamp(_ x:D,_ y:D,_ scale:D,_ on:Bool){
        place(x,y,scale){
            if on{glow(0,-124,203,193,0xffdd83,0.86)}
            egg(0,0,62,17,0x117e8c)
            line(0,-10,0,-119,18,0x12a8a0)
            line(43,-103,43,-41,3,cream)
            egg(43,-41,9,11,gold)
            egg(0,-103,38,37,on ? 0xfff5ae:0x6b759d)
            polygon([(-81,-95),(81,-95),(48,-190),(-48,-190)],on ? 0xffb444:0x50629e,17)
            star(0,-138,24,on ? 0xfff6d8:0x92b1ea)
        }
    }
    func storyBook(_ x:D,_ y:D,_ s:D,_ progress:D=0){
        place(x,y,s){
            for d in [-1.0,1.0]{
                place(65*d,0,1,d*0.13){
                    slab(-72,-76,144,152,15,0xe65957)
                    rect(-64,-68,128,133,11,cream)
                    if d<0 {star(0,-17,31,gold)}
                    else {petalFlower(0,-13,0.31)}
                    for j in 0..<2 {rect(-39,29+D(j)*13,79,5,2,0xdeae74)}
                }
            }
            if progress>0 && progress<1{
                let width=cos(progress*D.pi)*116
                polygon([(0,-72),(width,-68),(width,55),(0,72)],0xfffff3,6)
            }
        }
    }
}
