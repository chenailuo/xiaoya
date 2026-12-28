import CoreGraphics
import Foundation

extension Stage {
    func weatherStory(){
        let clouds=ease(t,8.7,2.4)
        let winter=ease(t,18,3.6)
        rect(0,0,1280,720,0,0x21497f,clouds*0.32)
        oval(721,815-138*winter,1350,168,0xe6f6ff,winter)
        sun(849+sin(t)*10,184+sin(2*t)*8-430*clouds,1.23*appear(t,1.7,1.1))
        for i in 0..<5{
            let x=156+D(i)*282
            cloud(x+sin(t+D(i))*14,81-310*(1-clouds),1.66,i%2==0 ? 0x8eb7dc:0xbcd8ed)
        }
        let rain=ease(t,11,1)*(1-winter)
        if rain>0 {
            for i in 0..<105{
                let p=(D(i)*0.257+t*1.11).truncatingRemainder(dividingBy:1)
                let x=(i*619)%1357
                let y=113+511*p
                if p>0.965{oval(D(x)-62,620,16,5,0x8cdaff,rain)}
                else{line(D(x)-p*62,y,D(x)-p*62-4,y+19,4,0xb9eaff,rain)}
            }
        }
        critter(.bear,507,633,1.02,look:0.8,wave:t>26 ? 0.65:0.11,cold:t>18.6 && t<21.3)
        place(508,238,appear(t,20.9)) {hat(0,0,1.02)}
        place(506,488,appear(t,21.5)){scarf(0,0,1.02)}
        if t>10 && t<20{
            let p=appear(t,10,0.8)*(1-ease(t,17.8,1.7))
            place(675,457,p,-0.06){
                line(0,0,0,-355,14,0xf8ba56)
                curve(0,0,0,57,-36,41,15,0xca6f26)
                egg(-104,-403,15,22,0xdf394c)
                for i in 0..<5{
                    let left=D(i)*117-397,right=left+117
                    let n=i%2==0 ? 0xff5a62:0xffcc45
                    g.beginPath()
                    g.move(to:CGPoint(x:left,y:-267))
                    g.addQuadCurve(to:CGPoint(x:-104,y:-394),control:CGPoint(x:mix(-104,left,0.77),y:-398))
                    g.addQuadCurve(to:CGPoint(x:right,y:-267),control:CGPoint(x:mix(-104,right,0.77),y:-398))
                    g.addQuadCurve(to:CGPoint(x:left,y:-267),control:CGPoint(x:left+58,y:-228))
                    g.setFillColor(color(n))
                    g.setStrokeColor(color(n))
                    g.setLineWidth(3)
                    g.drawPath(using:.fillStroke)
                }
                egg(-28,17,39,32,0xe3a96c)
            }
        }
        if winter>0 {
            place(0,0,1,0,winter){snow()}
            let q=ease(t,26,3.4)
            let x=855-137*q+sin(q*D.pi*4)*62
            let y=212+204*q
            place(x,y,appear(t,25),t*0.7){flake(0,0,48)}
            sparkle(x,y,71,29.6)
        }
    }
    func flake(_ x:D,_ y:D,_ r:D){
        place(x,y,r/50){
            for i in 0..<6{
                place(0,0,1,D(i)*tau/6){
                    line(0,0,0,-46,8,white)
                    line(0,-25,12,-38,6,white)
                    line(0,-25,-12,-38,6,white)
                }
            }
        }
    }
    func gardenStory(){
        let q=ease(t,5.92,1.4)
        let sprout=ease(t,12.5,1.57)
        let grow=ease(t,15.9,5.4)
        let flower=appear(t,21.63,1.38)
        chick(283,593,1.08,hop:65*bounce(t,2.4,0.78)+62*bounce(t,23,0.8),wing:t>28 ? 0.74+0.2*sin(10*t):0.24,look:0.94,talk:t<2.3 || (t>26 && t<28.2))
        shadow(762,632,170)
        pot(762,481)
        if q<1{
            let x=496+q*266
            let y=294+165*q-134*4*q*(1-q)
            seed(x,y,1.74*appear(t,2.8)*(1-ease(t,6.96,0.41)))
            sparkle(496,294,98,3.6)
        }
        let pour=ease(t,8.94,0.88)*(1-ease(t,12.81,0.9))
        if t>7.65 && t<15.8{
            let x=1048+424*(1-ease(t,7.65,1.36)+ease(t,13.46,1.43))
            can(x,235,1.19,-0.93*pour)
            if pour>0.01{
                for i in 0..<13{
                    let p=(D(i)/13+t*1.7).truncatingRemainder(dividingBy:1)
                    let xx=842-110*p+15*sin(D(i)*13)
                    oval(xx,317+139*p*p,6,12,0x2fb5ee,pour*0.93)
                }
            }
        }
        if sprout>0 {
            let y=465-97*sprout-179*grow
            let x=762+8*sin(t*2.2)
            curve(762,464,729,352,x,y,17,0x287c3a)
            curve(758,462,729,352,x-3,y,7,0x89c943)
            for d in [-1.0,1.0]{
                let yy=420-grow*(d>0 ? 49:126)
                place(751,yy,sprout*(0.62+0.52*grow),d*(0.96+0.12*sin(4*t+d))){
                    egg(0,-49,27,59,0x63b43e)
                    line(0,0,0,-68,5,0x348c3a)
                }
            }
            egg(x,y,24*grow*(1-flower),45*grow*(1-flower),0x73b93c)
            petalFlower(x,y,flower*1.25,sin(t*2)*0.12)
            sparkle(x,y,165,22.1,1.9)
        }
    }

    func feelingStory(){
        let sad=ease(t,9.64,1.35)
        let cuddle=ease(t,15.54,1.97)
        let sleepy=ease(t,20.7,1.87)
        rect(0,0,1280,720,0,0x281e69,0.17*sad+0.28*sleepy)
        let x=538+59*sad-132*cuddle
        let feet=576+8*sin(t*3)-56*bounce(t,3.9,0.64)
        shadow(x,604,165)
        if t<11.8 {
            let fly=ease(t,8.95,2.57)
            balloon(873+146*fly,205+10*sin(t*3)-616*fly,1.26,0xee5578,0.3)
        }
        if cuddle>0{
            critter(.bear,1492-747*cuddle,608,1.16,look:-1,wave:0.14,chew:t>18)
        }
        for d in [-1.0,1.0]{
            egg(x+d*55,feet,48,21,0xff8325)
        }
        egg(x,feet-130,146,138,0xffcf37)
        egg(x,feet-102,89,82,cream)
        for d in [-1.0,1.0]{
            place(x+d*126,feet-157,1,d*(0.57+0.26*sin(t*4))){egg(0,0,47,78,0xfeca31)}
        }
        let mood=t<10.4 ? 0:t<18 ? 1:t<21.6 ? 0:2
        sproutFace(mood,x,feet-285+35*sleepy,1.63,sad*0.075+0.034*sin(t*3)+0.17*sleepy,talk:t<8 || (t>12.45 && t<13.7))
        if cuddle>0.73 {
            place(646,426,1,1.19){egg(0,0,49,105,0xd5935b)}
            for i in 0..<3{
                let p=f(t,17+D(i)*0.6,2.25)
                place(581+sin(p*5+D(i))*65,293-p*187,sin(p*D.pi),0,1-p){
                    egg(-13,-6,19,20,0xf34865)
                    egg(13,-6,19,20,0xf34865)
                    polygon([(-27,3),(27,3),(0,30)],0xf34865,5)
                }
            }
        }
        if sleepy>0{
            for i in 0..<5 {star(133+D(i)*253,103+11*sin(t+D(i)),22*sleepy,gold,t*0.2)}
        }
    }

    func lunchStory(){
        let share=ease(t,26,1.63)
        chick(228,566,1.05,hop:51*bounce(t,23.7,0.84),wing:0.45,look:0.94,talk:t<2 || t>27)
        if share>0 {critter(.rabbit,1476-429*share,584,0.92,look:-1,wave:0.4)}
        slab(-4,513,1290,223,15,0xe99b5c)
        let cx=713-share*71
        shadow(cx,614,253)
        egg(cx,555,264,85,0x3fa5bf)
        oval(cx,547,254,71,0xb4f1fc)
        for i in 0..<4 {
            let begin=[5.57,11.8,15.3,19.55][i]
            let land=[9.0,14.48,18.44,21.58][i]
            if t<begin {continue}
            let enter=ease(t,begin,0.8)
            let p=ease(t,land-1.16,1.16)
            let y=238+7*sin(t*4+D(i))*(1-p)+p*(304-D(i)*72)+8*bounce(t,land,0.32)
            foodLayer([0,1,2,0][i],cx+sin((1-p)*D.pi)*51,y,enter*(1.33-0.08*p),0.08*(1-p)*sin(t*4))
            sparkle(cx,y,201,begin+0.61)
        }
        sparkle(cx,404,250,23.1,1.72)
    }

    func petsStory(){
        for i in 0..<3{
            let x=267+D(i)*375
            let start=[5.96,12.42,19.11][i]
            let p=ease(t,start,0.61)-ease(t,25.8,0.89)+ease(t,28.1,0.54)
            let peek=ease(t,start-3.9,0.66)*(1-ease(t,start,0.45))
            let y=704-395*p
            if i==0{
                place(x+97,536,peek,0.47+0.27*sin(t*9)){egg(0,-89,35,111,0xb2633e);egg(0,-171,32,46,cream)}
            }
            if i==1 {for d in [-1.0,1.0]{for j in 0..<3 {
                line(x+d*38,483,x+d*(126+22*peek),493-D(j)*17-77*peek,5,cocoa)
            }}}
            if i==2 && peek>0{
                for d in [-1.0,1.0]{place(x+d*38,526-133*peek,1,d*0.18+0.07*sin(6*t)){
                    egg(0,0,38,132,cream);egg(0,-12,18,103,0xf6a9a8)
                }}
            }
            if p>0{
                pet(i,x,y+sin(t*3+D(i))*6,1.07,0.05*sin(3*t+D(i)))
                for d in [-1.0,1.0]{egg(x+d*65,y+120,38,29,i==1 ? 0xfca755:cream)}
            }
            for j in 0..<6{
                let xx=x-145+D(j)*56
                egg(xx,542+31*sin(D(j)*2),81,104,j%2==0 ? 0x58aa46:0x83bd43)
            }
            egg(x,571,192,106,0x65ae45)
            for j in 0..<4{
                petalFlower(x-116+81*D(j),554+29*cos(t+D(j)*2.7),0.236,D(j))
            }
            sparkle(x,311,152,start+0.57)
        }
    }

    func bedtime(){
        let lights=ease(t,14.5,0.44)
        let close=ease(t,9.6,1.1)
        rect(0,0,1280,720,0,0x151948,0.67+0.19*lights)
        moon(862+11*sin(t*0.67),158-20*lights+7*sin(t*1.2),1.1)
        for i in 0..<15 {
            let x=D(i*293%1221)+28,y=D(i*77%236)+34
            if abs(x-833)>125{star(x,y,(9+4*sin(D(i)+t*4))*lights,cream)}
        }
        sparkle(833,147,138,22.42,2.02)
        glow(292,439,629,486,0xffdd72,0.62*(1-lights))
        slab(109,507,279,139,24,0x804b41)
        lamp(231,486,1.32,t<14.68)
        slab(389,392,770,244,49,0xb67351)
        rect(400,339,737,244,107,0xffebce)
        sproutFace(t>16 ? 2:0,677,372+25*lights,1.17,0.04*sin(t*3)+0.18*lights)
        slab(386,473,781,165,50,0x4966be)
        rect(389,462,775,59,29,0x7bbbef)
        for i in 0..<7{star(471+99*D(i),574,19,cream,0.15)}
        storyBook(695-473*close,473+85*close,1.23-close*0.77,ease(t,6.9,1.02))
        rect(0,0,1280,720,0,0x162644,0.19*lights)
    }
}
