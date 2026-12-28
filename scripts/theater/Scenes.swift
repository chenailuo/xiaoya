import CoreGraphics
import Foundation

extension Stage {
    func scene(_ name:String){
        switch name {
        case "tidy":tidy()
        case "train":train()
        case "count":count()
        case "warm":warm()
        case "sea":sea()
        case "picnic":picnic()
        case "balloons":balloons()
        case "move":move()
        case "shapes":shapes()
        case "where":whereBall()
        case "weather":weatherStory()
        case "garden":gardenStory()
        case "feel":feelingStory()
        case "lunch":lunchStory()
        case "pets":petsStory()
        case "night":bedtime()
        default:fatalError("Unknown episode "+name)
        }
    }

    func tidy(){
        let frontX=996.0, floor=576.0
        chick(265,floor,1.18,hop:38*bounce(t,2.9,0.7)+56*bounce(t,24.5,0.85),tilt:0.08*sin(t*2),wing:t>24 ? 0.7+0.25*sin(10*t):0.55,look:0.9,talk:t<2.9 || (t>24 && t<25.5))
        box(frontX,floor,1.2,front:false)
        for i in 0...2 {
            let start=[6.35,12.0,17.75][i]
            let arc=[9.47,14.97,20.57][i]
            let rise=ease(t,start,0.77)
            let p=f(t,arc,1.4)
            let left=[405.0,587,768][i]
            let x=mix(mix(left,605,rise),frontX,ease(t,arc,1.22))
            let y=mix(mix(578,308,rise),floor-70,p)-117*4*p*(1-p)-sin((t-start)*3)*rise*(1-p)*8
            let scale=0.82 + 0.76*rise - 1.04*p
            if p<1 {
                shadow(x,635,88*scale,0.23*(1-0.56*rise))
                toy(i,x,y,scale,0.06*sin(t*3)+p*0.78)
            }
            sparkle(605,308,155,start+0.5,1.2)
        }
        box(frontX,floor,1.2,front:true)
        if t>22.3 {
            let close=ease(t,22.3,1.3)
            place(995,445-287*(1-close),1.2,0.12*(1-close),close){
                slab(-178,-25,356,50,17,0xffad46)
            }
        }
        sparkle(995,468,211,23.5,2.0)
        if t>25.2 {
            let p=appear(t,25.2)
            star(636,288+10*sin(4*t),97*p,gold,-0.09)
            sparkle(636,288,147,25.4,1.6)
        }
    }

    func train(){
        // The engine brakes, waits while the passengers hop aboard, then pulls away.
        let offset=1350*pow(1-f(t,0,4),2)-1460*pow(f(t,26.9,5.05),2)
        let floor=562.0
        let wheelAngle=offset/36
        engine(228+offset,floor,wheelAngle)
        let species:[Animal]=[.rabbit,.panda,.bear]
        for i in 0..<3 {
            let home=493+D(i)*240
            let start=6.0+D(i)*6
            let rise=ease(t,start,0.92),go=f(t,start+2.87,1.3)
            let x=home+offset
            if rise>0{
                let y=mix(510,434,rise)+45*go-68*bounce(t,start+2.87,1.3)
                let s=0.565*rise-0.08*go
                critter(species[i],x,y,s,look:-0.35,wave:0.46+0.39*sin(6*t+D(i)),talk:false)
                sparkle(x,342,134,start+4.05)
            }
            car(x,floor,i,wheelAngle)
        }
    }

    func count(){
        let floor=552.0
        let shades=[0xffcf35,0xffbf4d,0xffe35c]
        for i in 0..<3{
            let x=333+D(i)*310, at=6.15+D(i)*5
            let p=ease(t,at,0.64)
            let fade=1-ease(t,at+1.4,0.65)
            let countAt=22.5+D(i)*1.5
            let hop=58*bounce(t,countAt,0.8)+33*bounce(t,27.5+D(i)*0.17,0.7)
            let lift=138*bounce(t,at,0.92)
            if p>0 {
                chick(x,floor,0.7*p,hop:lift+hop,tilt:0.04*sin(t*4+D(i)),wing:0.45+0.27*sin(5*t+D(i)),seed:D(i),body:shades[i])
            }
            if fade>0 {
                let wobble=0.13*sin(32*t)*pulse(t,at-1.16,1.13)
                shadow(x,floor,132*fade)
                place(x,floor-106,1,wobble,fade){
                    for top in [true,false]{
                        place(top ? 102*p:0,top ? -207*p:30*p,1,top ? p*1.5:0) {
                            g.saveGState()
                            let cut:D=top ? -180:180
                            g.move(to:CGPoint(x:-133,y:cut))
                            for k in 0...10 {
                                let yy:D=k%2==0 ? -14:14
                                g.addLine(to:CGPoint(x:-130+D(k)*26,y:yy))
                            }
                            g.addLine(to:CGPoint(x:134,y:cut))
                            g.closePath();g.clip()
                            egg(0,-8,91,117,0xffefd5)
                            for k in 0..<5 {
                                let a=D(k)*1.4
                                oval(49*sin(a),62*cos(a),11,13,0xf3d5b7)
                            }
                            g.restoreGState()
                        }
                    }
                }
            }
            sparkle(x,354,130,at+0.15)
            if t>countAt {star(x,176,34*appear(t,countAt),gold,0.07)}
        }
    }

    func warm(){
        let bearX=565+70*ease(t,21.6,2.3)
        let ground=633.0
        let up=44*bounce(t,26.8,1.3)
        critter(.bear,bearX,ground-up,1,look:0.28*(1-ease(t,21,2)),wave:t>24 ? 0.5+0.32*sin(6*t):0.04,talk:t<4.9,cold:t<5.8)
        for i in 0..<3{
            let start=[5.6,11.4,17.45][i]
            let move=[8.7,14.6,20.4][i]
            let p=ease(t,move,1.39)
            let x=mix(986,bearX,p)
            let dest=[ground-392,ground-157,ground][i]-up
            let y=mix([355.0,254,354][i],dest,p)-sin(p*D.pi)*(i==0 ? 169:66)
            let s=appear(t,start,0.72)*mix(1.2,1,p)
            if i==0 {hat(x,y,s)}
            else if i==1 {scarf(x,y,s)}
            else {boots(x,y,s)}
            sparkle(x,y,134,move+1.18)
        }
        snow()
    }

    func sea(){
        for i in 0..<18{
            let y=(D(i*167)+t*(25+D(i%3)*15)).truncatingRemainder(dividingBy:790)
            bubble(40+D((i*291)%1220)+16*sin(t+D(i)),747-y,D(i%5)*3+6)
        }
        let x1=mix(-185,584,ease(t,2.2,2.28))+374*ease(t,6.96,2.78)+470*ease(t,25,3.5)
        let y1=295+39*sin(t*1.8)-56*ease(t,6.96,2.78)
        fish(x1,y1,1.55-0.38*ease(t,7,2.6))
        let x2=mix(1474,530,ease(t,8.52,3.76))-243*ease(t,14.3,3.54)-520*ease(t,25.3,3.53)
        turtle(x2,273+158*(1-ease(t,10,2.1))+25*sin(t*1.6),1.4)
        let y3=mix(980,522,ease(t,18.4,1.5))+355*ease(t,26,2.6)
        crab(632+93*sin(t*2.15),y3,1.39)
        if t>18.66 && t<21.4 {
            for i in 0..<7 {
                let p=f(t,18.7+D(i)*0.13,1.36)
                bubble(532+33*D(i)+17*cos(t*3),602-p*440,14*sin(p*D.pi))
            }
        }
    }

    func picnic(){
        let x=407.0,y=570.0
        let bite=[9.62,15.72,22.3]
        let chew=bite.contains{t>$0 && t<$0+1.34}
        let open=bite.contains{t>$0-0.72 && t<$0}
        critter(.bear,x,y,1.06,look:t<24 ? 0.67:0,wave:t>26 ? 0.68+sin(5*t)*0.26:0.25,talk:open,chew:chew)
        for i in 0..<3{
            let start=[5.9,12.1,18.2][i]
            let p=f(t,bite[i]-1.14,1.14)
            if t<start || p==1 {continue}
            let u=ease(t,bite[i]-1.14,1.14)
            let px=mix(899,x+13,u)
            let py=mix(332+10*sin(4*t),y-232,u)-135*bounce(t,bite[i]-1.14,1.14)
            let s=2.6*appear(t,start,0.79)*(1-0.94*u*u)
            shadow(px,y+3,s*92)
            food(i,px,py,s,0.07*sin(t*2.3)+0.36*u)
        }
        for at in bite {sparkle(x+8,y-220,170,at)}
        if t>23.8{
            chick(911,587,appear(t,23.8)*1.04,hop:44*bounce(t,25.4,0.8),wing:0.54+0.31*sin(t*5),look:-1)
        }
    }
}
