import SwiftUI

// MARK: - Layout anchors (design space is 300 x 340)

struct PetAnchors {
    let head: CGPoint
    let headRadius: CGFloat
    let eyeLeft: CGPoint
    let eyeRight: CGPoint
    let neckY: CGFloat
    let bodyCenter: CGPoint
    let bodySize: CGSize
}

// MARK: - Main view

struct PetDrawingView: View {
    let species: Species
    let colorIndex: Int
    let mood: Double
    let hunger: Double
    var equipped: [String: String] = [:]

    private var info: SpeciesInfo { Catalog.info(of: species) }

    private var palette: PetColor {
        let colors = info.colors
        return colors[min(max(colorIndex, 0), colors.count - 1)]
    }

    var body: some View {
        GeometryReader { proxy in
            let scale = min(proxy.size.width / 300, proxy.size.height / 340)
            ZStack(alignment: .topLeading) {
                animal
                ClothingLayer(anchors: anchors, equipped: equipped)
            }
            .frame(width: 300, height: 340)
            .scaleEffect(scale)
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .aspectRatio(300.0 / 340.0, contentMode: .fit)
    }

    private var anchors: PetAnchors {
        switch species {
        case .cat:
            return PetAnchors(head: CGPoint(x: 150, y: 118), headRadius: 76,
                              eyeLeft: CGPoint(x: 120, y: 122), eyeRight: CGPoint(x: 180, y: 122),
                              neckY: 206, bodyCenter: CGPoint(x: 150, y: 256), bodySize: CGSize(width: 180, height: 158))
        case .dog:
            return PetAnchors(head: CGPoint(x: 150, y: 118), headRadius: 74,
                              eyeLeft: CGPoint(x: 122, y: 120), eyeRight: CGPoint(x: 178, y: 120),
                              neckY: 204, bodyCenter: CGPoint(x: 150, y: 256), bodySize: CGSize(width: 176, height: 156))
        case .sphynx:
            return PetAnchors(head: CGPoint(x: 150, y: 116), headRadius: 74,
                              eyeLeft: CGPoint(x: 119, y: 120), eyeRight: CGPoint(x: 181, y: 120),
                              neckY: 202, bodyCenter: CGPoint(x: 150, y: 256), bodySize: CGSize(width: 168, height: 150))
        case .hamster:
            return PetAnchors(head: CGPoint(x: 150, y: 135), headRadius: 84,
                              eyeLeft: CGPoint(x: 116, y: 126), eyeRight: CGPoint(x: 184, y: 126),
                              neckY: 208, bodyCenter: CGPoint(x: 150, y: 260), bodySize: CGSize(width: 196, height: 150))
        case .gecko:
            return PetAnchors(head: CGPoint(x: 150, y: 112), headRadius: 64,
                              eyeLeft: CGPoint(x: 100, y: 102), eyeRight: CGPoint(x: 200, y: 102),
                              neckY: 176, bodyCenter: CGPoint(x: 150, y: 232), bodySize: CGSize(width: 132, height: 180))
        case .snake:
            return PetAnchors(head: CGPoint(x: 150, y: 110), headRadius: 64,
                              eyeLeft: CGPoint(x: 112, y: 100), eyeRight: CGPoint(x: 188, y: 100),
                              neckY: 172, bodyCenter: CGPoint(x: 150, y: 262), bodySize: CGSize(width: 228, height: 128))
        }
    }

    @ViewBuilder private var animal: some View {
        switch species {
        case .cat: CatView(palette: palette, mood: mood, anchors: anchors)
        case .dog: DogView(palette: palette, mood: mood, anchors: anchors)
        case .sphynx: SphynxView(palette: palette, mood: mood, anchors: anchors)
        case .hamster: HamsterView(palette: palette, mood: mood, anchors: anchors)
        case .gecko: GeckoView(palette: palette, mood: mood, anchors: anchors)
        case .snake: SnakeView(palette: palette, mood: mood, anchors: anchors)
        }
    }
}

// MARK: - Shared parts

private let faceInk = Color(hex: 0x2B2833)
private let nosePink = Color(hex: 0xFF8FA3)
private let innerEarPink = Color(hex: 0xF7B8C4)
private let catMouthInk = Color(hex: 0x5A3A2E)

struct PetEyes: View {
    let mood: Double
    let left: CGPoint
    let right: CGPoint
    var size: CGFloat = 22
    var withRings: Bool = false

    var body: some View {
        ZStack {
            eye(at: left)
            eye(at: right)
        }
    }

    @ViewBuilder private func eye(at p: CGPoint) -> some View {
        if mood >= 0.65 {
            HappyEyeShape()
                .stroke(faceInk, style: StrokeStyle(lineWidth: max(4, size * 0.2), lineCap: .round))
                .frame(width: size * 1.25, height: size * 0.72)
                .position(p)
        } else {
            ZStack {
                if withRings {
                    Circle().fill(Color.white.opacity(0.9))
                        .frame(width: size * 1.75, height: size * 1.75)
                }
                Circle().fill(faceInk)
                    .frame(width: size, height: size)
                Circle().fill(.white)
                    .frame(width: size * 0.34, height: size * 0.34)
                    .offset(x: -size * 0.2, y: -size * 0.22)
            }
            .position(p)
        }
    }
}

private struct BlushPair: View {
    let left: CGPoint
    let right: CGPoint
    var width: CGFloat = 26
    var height: CGFloat = 14
    var color: Color = nosePink
    var opacity: Double = 0.35

    var body: some View {
        ZStack {
            Ellipse().fill(color.opacity(opacity)).frame(width: width, height: height).position(left)
            Ellipse().fill(color.opacity(opacity)).frame(width: width, height: height).position(right)
        }
    }
}

private struct TwoPartMouth: View {
    let mood: Double
    let x: CGFloat
    let y: CGFloat

    var body: some View {
        ZStack {
            if mood >= 0.6 {
                SmileShape()
                    .stroke(catMouthInk, style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
                    .frame(width: 30, height: 12)
                    .position(x: x, y: y)
            } else if mood >= 0.3 {
                Capsule().fill(catMouthInk)
                    .frame(width: 18, height: 4)
                    .position(x: x, y: y + 1)
            } else {
                FrownShape()
                    .stroke(catMouthInk, style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
                    .frame(width: 28, height: 12)
                    .position(x: x, y: y + 6)
            }
        }
    }
}

// MARK: - Cat

private struct CatView: View {
    let palette: PetColor
    let mood: Double
    let anchors: PetAnchors

    var body: some View {
        ZStack(alignment: .topLeading) {
            Capsule().fill(palette.body)
                .frame(width: 24, height: 116)
                .rotationEffect(.degrees(28), anchor: .bottom)
                .position(x: 234, y: 244)

            EarShape().fill(palette.body).frame(width: 64, height: 72)
                .rotationEffect(.degrees(-18)).position(x: 98, y: 60)
            EarShape().fill(palette.body).frame(width: 64, height: 72)
                .rotationEffect(.degrees(18)).position(x: 202, y: 60)
            EarShape().fill(innerEarPink).frame(width: 34, height: 44)
                .rotationEffect(.degrees(-18)).position(x: 100, y: 65)
            EarShape().fill(innerEarPink).frame(width: 34, height: 44)
                .rotationEffect(.degrees(18)).position(x: 200, y: 65)

            Ellipse().fill(palette.body).frame(width: 180, height: 158).position(x: 150, y: 256)
            Ellipse().fill(palette.belly).frame(width: 112, height: 104).position(x: 150, y: 268)
            Ellipse().fill(palette.belly).frame(width: 48, height: 30).position(x: 110, y: 322)
            Ellipse().fill(palette.belly).frame(width: 48, height: 30).position(x: 190, y: 322)

            Circle().fill(palette.body).frame(width: 152, height: 152).position(x: 150, y: 118)

            Capsule().fill(palette.dark.opacity(0.55)).frame(width: 9, height: 22)
                .rotationEffect(.degrees(-12)).position(x: 134, y: 60)
            Capsule().fill(palette.dark.opacity(0.55)).frame(width: 9, height: 24)
                .position(x: 150, y: 55)
            Capsule().fill(palette.dark.opacity(0.55)).frame(width: 9, height: 22)
                .rotationEffect(.degrees(12)).position(x: 166, y: 60)

            whiskers

            if mood >= 0.6 {
                BlushPair(left: CGPoint(x: 100, y: 142), right: CGPoint(x: 200, y: 142))
            }
            PetEyes(mood: mood, left: anchors.eyeLeft, right: anchors.eyeRight, size: 22)
            Ellipse().fill(nosePink).frame(width: 18, height: 12).position(x: 150, y: 136)
            TwoPartMouth(mood: mood, x: 150, y: 150)
        }
    }

    private var whiskers: some View {
        ZStack {
            Capsule().fill(catMouthInk.opacity(0.3)).frame(width: 30, height: 3)
                .rotationEffect(.degrees(8)).position(x: 76, y: 134)
            Capsule().fill(catMouthInk.opacity(0.3)).frame(width: 30, height: 3)
                .rotationEffect(.degrees(-6)).position(x: 76, y: 148)
            Capsule().fill(catMouthInk.opacity(0.3)).frame(width: 30, height: 3)
                .rotationEffect(.degrees(-8)).position(x: 224, y: 134)
            Capsule().fill(catMouthInk.opacity(0.3)).frame(width: 30, height: 3)
                .rotationEffect(.degrees(6)).position(x: 224, y: 148)
        }
    }
}

// MARK: - Dog

private struct DogView: View {
    let palette: PetColor
    let mood: Double
    let anchors: PetAnchors

    var body: some View {
        ZStack(alignment: .topLeading) {
            Capsule().fill(palette.body)
                .frame(width: 24, height: 90)
                .rotationEffect(.degrees(38), anchor: .bottom)
                .position(x: 226, y: 240)

            Ellipse().fill(palette.dark).frame(width: 52, height: 96)
                .rotationEffect(.degrees(-20)).position(x: 66, y: 124)
            Ellipse().fill(palette.dark).frame(width: 52, height: 96)
                .rotationEffect(.degrees(20)).position(x: 234, y: 124)

            Ellipse().fill(palette.body).frame(width: 176, height: 156).position(x: 150, y: 256)
            Ellipse().fill(palette.belly).frame(width: 114, height: 104).position(x: 150, y: 270)
            Ellipse().fill(palette.belly).frame(width: 48, height: 30).position(x: 110, y: 322)
            Ellipse().fill(palette.belly).frame(width: 48, height: 30).position(x: 190, y: 322)

            Circle().fill(palette.body).frame(width: 148, height: 148).position(x: 150, y: 118)
            Ellipse().fill(palette.belly).frame(width: 84, height: 60).position(x: 150, y: 148)

            PetEyes(mood: mood, left: anchors.eyeLeft, right: anchors.eyeRight, size: 22)
            Capsule().fill(palette.dark.opacity(0.6)).frame(width: 16, height: 6)
                .rotationEffect(.degrees(-12)).position(x: 120, y: 92)
            Capsule().fill(palette.dark.opacity(0.6)).frame(width: 16, height: 6)
                .rotationEffect(.degrees(12)).position(x: 180, y: 92)

            Ellipse().fill(Color(hex: 0x2E2A36)).frame(width: 26, height: 17).position(x: 150, y: 136)
            Ellipse().fill(.white.opacity(0.5)).frame(width: 8, height: 4).position(x: 144, y: 132)
            TwoPartMouth(mood: mood, x: 150, y: 150)
        }
    }
}

// MARK: - Sphynx

private struct SphynxView: View {
    let palette: PetColor
    let mood: Double
    let anchors: PetAnchors

    var body: some View {
        ZStack(alignment: .topLeading) {
            Capsule().fill(palette.body)
                .frame(width: 16, height: 120)
                .rotationEffect(.degrees(26), anchor: .bottom)
                .position(x: 232, y: 246)

            EarShape().fill(palette.body).frame(width: 74, height: 92)
                .rotationEffect(.degrees(-24)).position(x: 92, y: 62)
            EarShape().fill(palette.body).frame(width: 74, height: 92)
                .rotationEffect(.degrees(24)).position(x: 208, y: 62)
            EarShape().fill(innerEarPink).frame(width: 44, height: 58)
                .rotationEffect(.degrees(-24)).position(x: 96, y: 70)
            EarShape().fill(innerEarPink).frame(width: 44, height: 58)
                .rotationEffect(.degrees(24)).position(x: 204, y: 70)

            Ellipse().fill(palette.body).frame(width: 168, height: 150).position(x: 150, y: 256)
            Ellipse().fill(palette.belly).frame(width: 100, height: 92).position(x: 150, y: 270)
            Ellipse().fill(palette.belly).frame(width: 46, height: 28).position(x: 112, y: 322)
            Ellipse().fill(palette.belly).frame(width: 46, height: 28).position(x: 188, y: 322)

            Circle().fill(palette.body).frame(width: 148, height: 148).position(x: 150, y: 116)

            Capsule().fill(palette.dark.opacity(0.35)).frame(width: 46, height: 6).position(x: 150, y: 74)
            Capsule().fill(palette.dark.opacity(0.35)).frame(width: 58, height: 6).position(x: 150, y: 86)
            Capsule().fill(palette.dark.opacity(0.35)).frame(width: 36, height: 6).position(x: 150, y: 96)

            if mood >= 0.6 {
                BlushPair(left: CGPoint(x: 98, y: 142), right: CGPoint(x: 202, y: 142))
            }
            PetEyes(mood: mood, left: anchors.eyeLeft, right: anchors.eyeRight, size: 26)
            Ellipse().fill(nosePink).frame(width: 18, height: 12).position(x: 150, y: 136)
            TwoPartMouth(mood: mood, x: 150, y: 150)
        }
    }
}

// MARK: - Hamster

private struct HamsterView: View {
    let palette: PetColor
    let mood: Double
    let anchors: PetAnchors

    var body: some View {
        ZStack(alignment: .topLeading) {
            Circle().fill(palette.body).frame(width: 46, height: 46).position(x: 96, y: 68)
            Circle().fill(palette.body).frame(width: 46, height: 46).position(x: 204, y: 68)
            Circle().fill(innerEarPink).frame(width: 26, height: 26).position(x: 97, y: 69)
            Circle().fill(innerEarPink).frame(width: 26, height: 26).position(x: 203, y: 69)

            Ellipse().fill(palette.body).frame(width: 196, height: 152).position(x: 150, y: 260)
            Ellipse().fill(palette.belly).frame(width: 136, height: 116).position(x: 150, y: 268)
            Ellipse().fill(innerEarPink).frame(width: 36, height: 24).position(x: 112, y: 324)
            Ellipse().fill(innerEarPink).frame(width: 36, height: 24).position(x: 188, y: 324)

            Circle().fill(palette.body).frame(width: 168, height: 168).position(x: 150, y: 135)
            Ellipse().fill(palette.belly).frame(width: 66, height: 52).position(x: 104, y: 160)
            Ellipse().fill(palette.belly).frame(width: 66, height: 52).position(x: 196, y: 160)

            Ellipse().fill(nosePink.opacity(0.3)).frame(width: 26, height: 13).position(x: 96, y: 150)
            Ellipse().fill(nosePink.opacity(0.3)).frame(width: 26, height: 13).position(x: 204, y: 150)
            PetEyes(mood: mood, left: anchors.eyeLeft, right: anchors.eyeRight, size: 24)
            Ellipse().fill(nosePink).frame(width: 16, height: 11).position(x: 150, y: 146)
            TwoPartMouth(mood: mood, x: 150, y: 158)
        }
    }
}

// MARK: - Gecko

private struct GeckoView: View {
    let palette: PetColor
    let mood: Double
    let anchors: PetAnchors

    var body: some View {
        ZStack(alignment: .topLeading) {
            GeckoTailShape()
                .stroke(palette.body, style: StrokeStyle(lineWidth: 30, lineCap: .round))
                .frame(width: 110, height: 100)
                .position(x: 205, y: 275)

            Ellipse().fill(palette.body).frame(width: 52, height: 28)
                .rotationEffect(.degrees(-25)).position(x: 92, y: 228)
            Ellipse().fill(palette.body).frame(width: 52, height: 28)
                .rotationEffect(.degrees(25)).position(x: 208, y: 228)
            Ellipse().fill(palette.body).frame(width: 60, height: 36)
                .rotationEffect(.degrees(-15)).position(x: 86, y: 302)
            Ellipse().fill(palette.body).frame(width: 60, height: 36)
                .rotationEffect(.degrees(15)).position(x: 214, y: 302)

            Ellipse().fill(palette.body).frame(width: 132, height: 180).position(x: 150, y: 232)
            Ellipse().fill(palette.belly).frame(width: 86, height: 136).position(x: 150, y: 242)

            Circle().fill(palette.dark.opacity(0.5)).frame(width: 18, height: 18).position(x: 104, y: 196)
            Circle().fill(palette.dark.opacity(0.5)).frame(width: 14, height: 14).position(x: 198, y: 210)
            Circle().fill(palette.dark.opacity(0.5)).frame(width: 16, height: 16).position(x: 102, y: 258)
            Circle().fill(palette.dark.opacity(0.5)).frame(width: 12, height: 12).position(x: 200, y: 266)

            Ellipse().fill(palette.body).frame(width: 176, height: 124).position(x: 150, y: 112)

            if mood >= 0.6 {
                BlushPair(left: CGPoint(x: 92, y: 132), right: CGPoint(x: 208, y: 132), width: 28, color: Color(hex: 0xFF9EB5), opacity: 0.8)
            }
            PetEyes(mood: mood, left: anchors.eyeLeft, right: anchors.eyeRight, size: 24, withRings: true)

            Circle().fill(palette.dark.opacity(0.7)).frame(width: 6, height: 6).position(x: 140, y: 114)
            Circle().fill(palette.dark.opacity(0.7)).frame(width: 6, height: 6).position(x: 160, y: 114)

            if mood >= 0.6 {
                WideSmileShape()
                    .stroke(faceInk, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .frame(width: 64, height: 30)
                    .position(x: 150, y: 122)
            } else if mood >= 0.3 {
                Capsule().fill(faceInk).frame(width: 30, height: 5).position(x: 150, y: 134)
            } else {
                FrownShape()
                    .stroke(faceInk, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .frame(width: 34, height: 14)
                    .position(x: 150, y: 140)
            }
        }
    }
}

// MARK: - Snake

private struct SnakeView: View {
    let palette: PetColor
    let mood: Double
    let anchors: PetAnchors

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 64).fill(palette.body)
                .frame(width: 230, height: 132).position(x: 150, y: 262)
            Circle().fill(palette.dark.opacity(0.5)).frame(width: 24, height: 24).position(x: 92, y: 250)
            Circle().fill(palette.dark.opacity(0.5)).frame(width: 30, height: 30).position(x: 204, y: 276)
            Circle().fill(palette.dark.opacity(0.5)).frame(width: 18, height: 18).position(x: 128, y: 304)
            Circle().fill(palette.dark.opacity(0.5)).frame(width: 20, height: 20).position(x: 182, y: 244)
            Circle().fill(palette.dark.opacity(0.5)).frame(width: 16, height: 16).position(x: 234, y: 252)

            Capsule().fill(palette.body).frame(width: 78, height: 130).position(x: 150, y: 182)
            Capsule().fill(palette.belly.opacity(0.9)).frame(width: 50, height: 11).position(x: 150, y: 178)
            Capsule().fill(palette.belly.opacity(0.9)).frame(width: 56, height: 11).position(x: 150, y: 196)
            Capsule().fill(palette.belly.opacity(0.9)).frame(width: 60, height: 11).position(x: 150, y: 214)

            Ellipse().fill(palette.body).frame(width: 144, height: 100).position(x: 150, y: 110)

            if mood >= 0.6 {
                BlushPair(left: CGPoint(x: 94, y: 126), right: CGPoint(x: 206, y: 126), color: Color(hex: 0xFF9EB5), opacity: 0.8)
            }
            PetEyes(mood: mood, left: anchors.eyeLeft, right: anchors.eyeRight, size: 22, withRings: true)

            Circle().fill(palette.dark.opacity(0.7)).frame(width: 5, height: 5).position(x: 142, y: 112)
            Circle().fill(palette.dark.opacity(0.7)).frame(width: 5, height: 5).position(x: 158, y: 112)

            if mood >= 0.6 {
                WideSmileShape()
                    .stroke(faceInk, style: StrokeStyle(lineWidth: 4.5, lineCap: .round))
                    .frame(width: 56, height: 26)
                    .position(x: 150, y: 120)
            } else if mood >= 0.3 {
                Capsule().fill(faceInk).frame(width: 26, height: 5).position(x: 150, y: 132)
            } else {
                FrownShape()
                    .stroke(faceInk, style: StrokeStyle(lineWidth: 4.5, lineCap: .round))
                    .frame(width: 30, height: 12)
                    .position(x: 150, y: 132)
            }

            tongue
        }
    }

    private var tongue: some View {
        ZStack {
            Capsule().fill(Color(hex: 0xE4586B)).frame(width: 6, height: 22).position(x: 150, y: 148)
            Capsule().fill(Color(hex: 0xE4586B)).frame(width: 5, height: 14)
                .rotationEffect(.degrees(-32)).position(x: 143, y: 161)
            Capsule().fill(Color(hex: 0xE4586B)).frame(width: 5, height: 14)
                .rotationEffect(.degrees(32)).position(x: 157, y: 161)
        }
    }
}

// MARK: - Clothing layer

struct ClothingLayer: View {
    let anchors: PetAnchors
    let equipped: [String: String]

    private var headItem: String? { equipped[ItemSlot.head.rawValue] }
    private var faceItem: String? { equipped[ItemSlot.face.rawValue] }
    private var neckItem: String? { equipped[ItemSlot.neck.rawValue] }
    private var bodyItem: String? { equipped[ItemSlot.body.rawValue] }

    var body: some View {
        ZStack(alignment: .topLeading) {
            if bodyItem == "sweater" { sweater }
            if neckItem == "scarf" { scarf }
            if neckItem == "bow" { bow }
            if faceItem == "glasses" { glasses }
            switch headItem {
            case "crown": crown
            case "hat": hat
            case "cap": cap
            case "headphones": headphones
            default: EmptyView()
            }
        }
    }

    private var sweater: some View {
        let w = anchors.bodySize.width * 1.04
        let h = anchors.bodySize.height * 0.66
        let x = anchors.bodyCenter.x
        let y = anchors.bodyCenter.y + anchors.bodySize.height * 0.14
        let color = Color(hex: 0x5B8DEF)
        let dark = Color(hex: 0x4576D6)
        return ZStack {
            RoundedRectangle(cornerRadius: w * 0.26).fill(color)
                .frame(width: w, height: h)
                .position(x: x, y: y)
            Capsule().fill(Color(hex: 0xFBE9D8).opacity(0.9))
                .frame(width: w * 0.78, height: h * 0.09)
                .position(x: x, y: y - h * 0.14)
            Capsule().fill(Color(hex: 0xFBE9D8).opacity(0.9))
                .frame(width: w * 0.78, height: h * 0.09)
                .position(x: x, y: y + h * 0.12)
            Capsule().fill(dark)
                .frame(width: w * 0.5, height: 16)
                .position(x: x, y: y - h * 0.5 + 4)
        }
    }

    private var scarf: some View {
        let w = anchors.headRadius * 1.62
        let color = Color(hex: 0xD95858)
        let dark = Color(hex: 0xC24747)
        let tailH = anchors.headRadius * 0.95
        return ZStack {
            RoundedRectangle(cornerRadius: 12).fill(dark)
                .frame(width: 30, height: tailH)
                .rotationEffect(.degrees(10))
                .position(x: anchors.head.x + w * 0.34, y: anchors.neckY + tailH * 0.42)
            Capsule().fill(color)
                .frame(width: w, height: 30)
                .position(x: anchors.head.x, y: anchors.neckY)
            Capsule().fill(Color(hex: 0xFBE9D8).opacity(0.85))
                .frame(width: w * 0.82, height: 3)
                .position(x: anchors.head.x, y: anchors.neckY - 5)
            Capsule().fill(Color(hex: 0xFBE9D8).opacity(0.85))
                .frame(width: w * 0.82, height: 3)
                .position(x: anchors.head.x, y: anchors.neckY + 5)
        }
    }

    private var bow: some View {
        let w = anchors.headRadius * 0.82
        let h = w * 0.62
        let x = anchors.head.x + anchors.headRadius * 0.55
        let y = anchors.head.y - anchors.headRadius * 0.92
        return ZStack {
            BowShape().fill(Color(hex: 0xF26B9A)).frame(width: w, height: h)
            Circle().fill(Color(hex: 0xD94F80)).frame(width: h * 0.42, height: h * 42 / 100)
        }
        .position(x: x, y: y)
    }

    private var glasses: some View {
        let gap = anchors.eyeRight.x - anchors.eyeLeft.x
        let lensW = gap * 0.7
        let lensH = lensW * 0.84
        let y = (anchors.eyeLeft.y + anchors.eyeRight.y) / 2
        let color = Color(hex: 0x33303D)
        let midX = (anchors.eyeLeft.x + anchors.eyeRight.x) / 2
        return ZStack {
            lens(at: CGPoint(x: anchors.eyeLeft.x - gap * 0.08, y: y), w: lensW, h: lensH, color: color)
            lens(at: CGPoint(x: anchors.eyeRight.x + gap * 0.08, y: y), w: lensW, h: lensH, color: color)
            Capsule().fill(color)
                .frame(width: gap * 0.46 + 10, height: 6)
                .position(x: midX, y: y - lensH * 0.12)
        }
    }

    private func lens(at p: CGPoint, w: CGFloat, h: CGFloat, color: Color) -> some View {
        RoundedRectangle(cornerRadius: w * 0.3)
            .fill(Color.white.opacity(0.22))
            .frame(width: w, height: h)
            .overlay(RoundedRectangle(cornerRadius: w * 0.3).stroke(color, lineWidth: 5))
            .position(p)
    }

    private var crown: some View {
        let w = anchors.headRadius * 1.3
        let h = w * 0.66
        let baseY = anchors.head.y - anchors.headRadius * 0.5
        return ZStack {
            CrownShape().fill(Color(hex: 0xFFC93D))
                .frame(width: w, height: h)
                .overlay(CrownShape().stroke(Color(hex: 0xE3A21A), lineWidth: 3))
            Circle().fill(Color(hex: 0xE4586B)).frame(width: 13, height: 13).offset(y: h * 0.22)
            Circle().fill(Color(hex: 0x4D8DF7)).frame(width: 10, height: 10).offset(x: -w * 0.27, y: h * 0.2)
            Circle().fill(Color(hex: 0x4D8DF7)).frame(width: 10, height: 10).offset(x: w * 0.27, y: h * 0.2)
        }
        .position(x: anchors.head.x, y: baseY - h / 2)
    }

    private var hat: some View {
        let w = anchors.headRadius * 1.8
        let domeH = w / 2
        let baseY = anchors.head.y - anchors.headRadius * 0.42
        let topY = baseY - domeH
        return ZStack {
            HatDomeShape().fill(Color(hex: 0xE4586B))
                .frame(width: w, height: domeH)
                .position(x: anchors.head.x, y: topY + domeH / 2)
            RoundedRectangle(cornerRadius: 9).fill(Color(hex: 0xF7EFE4))
                .frame(width: w + 10, height: 22)
                .position(x: anchors.head.x, y: baseY - 6)
            Circle().fill(Color(hex: 0xF7EFE4)).frame(width: 30, height: 30)
                .position(x: anchors.head.x, y: topY + 2)
        }
    }

    private var cap: some View {
        let w = anchors.headRadius * 1.78
        let domeH = w / 2
        let baseY = anchors.head.y - anchors.headRadius * 0.45
        let topY = baseY - domeH
        let visorW = w * 0.72
        return ZStack {
            HatDomeShape().fill(Color(hex: 0x4D8DF7))
                .frame(width: w, height: domeH)
                .position(x: anchors.head.x, y: topY + domeH / 2)
            Capsule().fill(Color(hex: 0x2F6BE0))
                .frame(width: visorW, height: 18)
                .rotationEffect(.degrees(10))
                .position(x: anchors.head.x + w * 0.3, y: baseY + 2)
            Circle().fill(Color(hex: 0x2F6BE0)).frame(width: 13, height: 13)
                .position(x: anchors.head.x, y: topY + 3)
        }
    }

    private var headphones: some View {
        let r = anchors.headRadius * 1.06
        let h = r * 0.75
        let color = Color(hex: 0x4A4F6A)
        let padW = anchors.headRadius * 0.4
        let padH = anchors.headRadius * 0.85
        let padY = anchors.head.y + anchors.headRadius * 0.12
        return ZStack {
            HeadbandShape()
                .stroke(color, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .frame(width: r * 2, height: h)
                .position(x: anchors.head.x, y: anchors.head.y - h / 2)
            RoundedRectangle(cornerRadius: 13).fill(color)
                .frame(width: padW, height: padH)
                .position(x: anchors.head.x - r * 0.97, y: padY)
            RoundedRectangle(cornerRadius: 13).fill(color)
                .frame(width: padW, height: padH)
                .position(x: anchors.head.x + r * 0.97, y: padY)
            Capsule().fill(Color(hex: 0x6B7194))
                .frame(width: padW * 0.4, height: padH * 0.6)
                .position(x: anchors.head.x - r * 0.97, y: padY)
            Capsule().fill(Color(hex: 0x6B7194))
                .frame(width: padW * 0.4, height: padH * 0.6)
                .position(x: anchors.head.x + r * 0.97, y: padY)
        }
    }
}

// MARK: - Shapes

struct EarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

struct HappyEyeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let r = min(rect.width, rect.height) / 2
        p.addArc(center: CGPoint(x: rect.midX, y: rect.midY + r * 0.45), radius: r,
                 startAngle: .degrees(205), endAngle: .degrees(335), clockwise: false)
        return p
    }
}

struct SmileShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let r = rect.width / 4
        let cy = rect.minY
        p.addArc(center: CGPoint(x: rect.midX - r, y: cy), radius: r,
                 startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false)
        p.addArc(center: CGPoint(x: rect.midX + r, y: cy), radius: r,
                 startAngle: .degrees(180), endAngle: .degrees(0), clockwise: true)
        return p
    }
}

struct FrownShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let r = rect.width / 2
        p.addArc(center: CGPoint(x: rect.midX, y: rect.maxY), radius: r,
                 startAngle: .degrees(200), endAngle: .degrees(340), clockwise: false)
        return p
    }
}

struct WideSmileShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let r = rect.width / 2
        p.addArc(center: CGPoint(x: rect.midX, y: rect.minY), radius: r,
                 startAngle: .degrees(20), endAngle: .degrees(160), clockwise: false)
        return p
    }
}

struct GeckoTailShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.15),
                       control: CGPoint(x: rect.maxX, y: rect.maxY))
        return p
    }
}

struct CrownShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX + w * 0.02, y: rect.minY + h * 0.18))
        p.addLine(to: CGPoint(x: rect.minX + w * 0.27, y: rect.minY + h * 0.55))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.minX + w * 0.73, y: rect.minY + h * 0.55))
        p.addLine(to: CGPoint(x: rect.minX + w * 0.98, y: rect.minY + h * 0.18))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

struct HatDomeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let r = rect.width / 2
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addArc(center: CGPoint(x: rect.midX, y: rect.maxY), radius: r,
                 startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
        p.closeSubpath()
        return p
    }
}

struct HeadbandShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let r = rect.width / 2
        p.addArc(center: CGPoint(x: rect.midX, y: rect.maxY), radius: r,
                 startAngle: .degrees(198), endAngle: .degrees(342), clockwise: false)
        return p
    }
}

struct BowShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let m = CGPoint(x: rect.midX, y: rect.midY)
        p.move(to: m)
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.minX + rect.width * 0.08, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        p.move(to: m)
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.08, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}
