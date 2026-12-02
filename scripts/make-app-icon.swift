// Regenerates the FocusGuard app icon (1024x1024 PNG, no alpha).
// Usage (from repo root): swift scripts/make-app-icon.swift [output.png]
// Design: white shield (blocking) with a padlock cut out of its centre
// (the lock you can't undo early) on a deep red -> crimson gradient.
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let size = 1024
let out = CommandLine.arguments.count > 1
    ? CommandLine.arguments[1]
    : "FocusGuard/Assets.xcassets/AppIcon.appiconset/AppIcon.png"

let space = CGColorSpace(name: CGColorSpace.sRGB)!
guard let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8,
                          bytesPerRow: 0, space: space,
                          bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
    fatalError("cannot create context")
}
// Work in a top-left origin, y-down coordinate system.
ctx.translateBy(x: 0, y: CGFloat(size))
ctx.scaleBy(x: 1, y: -1)

func rgb(_ hex: UInt32) -> CGColor {
    CGColor(colorSpace: space, components: [CGFloat((hex >> 16) & 0xFF) / 255,
                                            CGFloat((hex >> 8) & 0xFF) / 255,
                                            CGFloat(hex & 0xFF) / 255, 1])!
}

let gradient = CGGradient(colorsSpace: space,
                          colors: [rgb(0xE8243C), rgb(0xB0102A), rgb(0x6E0614)] as CFArray,
                          locations: [0, 0.5, 1])!
func paintGradient() {
    ctx.drawLinearGradient(gradient, start: CGPoint(x: 200, y: 0),
                           end: CGPoint(x: 824, y: CGFloat(size)),
                           options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
}

// Background
paintGradient()

// Shield (~60% of canvas height)
let shield = CGMutablePath()
shield.move(to: CGPoint(x: 512, y: 214))
shield.addCurve(to: CGPoint(x: 764, y: 272), control1: CGPoint(x: 600, y: 256), control2: CGPoint(x: 690, y: 272))
shield.addLine(to: CGPoint(x: 764, y: 480))
shield.addCurve(to: CGPoint(x: 512, y: 808), control1: CGPoint(x: 764, y: 650), control2: CGPoint(x: 650, y: 755))
shield.addCurve(to: CGPoint(x: 260, y: 480), control1: CGPoint(x: 374, y: 755), control2: CGPoint(x: 260, y: 650))
shield.addLine(to: CGPoint(x: 260, y: 272))
shield.addCurve(to: CGPoint(x: 512, y: 214), control1: CGPoint(x: 334, y: 272), control2: CGPoint(x: 424, y: 256))
shield.closeSubpath()

ctx.setFillColor(rgb(0xFFFFFF))
ctx.setStrokeColor(rgb(0xFFFFFF))
ctx.setLineJoin(.round)
ctx.setLineWidth(24)            // rounds the shoulders / tip
ctx.addPath(shield); ctx.fillPath()
ctx.addPath(shield); ctx.strokePath()

// Padlock, cut out of the shield (background gradient shows through)
let bodyRect = CGRect(x: 512 - 120, y: 468, width: 240, height: 182)
let body = CGPath(roundedRect: bodyRect, cornerWidth: 30, cornerHeight: 30, transform: nil)
let shackleRadius: CGFloat = 64, shackleWidth: CGFloat = 46, shackleTop: CGFloat = 400
let shackle = CGMutablePath()
shackle.move(to: CGPoint(x: 512 - shackleRadius, y: bodyRect.minY + 10))
shackle.addLine(to: CGPoint(x: 512 - shackleRadius, y: shackleTop))
shackle.addArc(center: CGPoint(x: 512, y: shackleTop), radius: shackleRadius,
               startAngle: .pi, endAngle: 0, clockwise: false)
shackle.addLine(to: CGPoint(x: 512 + shackleRadius, y: bodyRect.minY + 10))
let shackleShape = shackle.copy(strokingWithWidth: shackleWidth, lineCap: .butt,
                                lineJoin: .round, miterLimit: 10)
// Clip each part on its own: a combined path's opposing windings would leave seams.
for part in [body, shackleShape] {
    ctx.saveGState()
    ctx.addPath(part)
    ctx.clip(using: .winding)
    paintGradient()
    ctx.restoreGState()
}

// Keyhole (white, same as shield)
let keyCenter = CGPoint(x: 512, y: bodyRect.midY - 14)
let keyhole = CGMutablePath()
keyhole.addEllipse(in: CGRect(x: keyCenter.x - 24, y: keyCenter.y - 24, width: 48, height: 48))
keyhole.move(to: CGPoint(x: keyCenter.x - 11, y: keyCenter.y + 8))
keyhole.addLine(to: CGPoint(x: keyCenter.x + 11, y: keyCenter.y + 8))
keyhole.addLine(to: CGPoint(x: keyCenter.x + 15, y: keyCenter.y + 58))
keyhole.addLine(to: CGPoint(x: keyCenter.x - 15, y: keyCenter.y + 58))
keyhole.closeSubpath()
ctx.addPath(keyhole)
ctx.fillPath(using: .winding)

// Write PNG
guard let image = ctx.makeImage() else { fatalError("cannot make image") }
let url = URL(fileURLWithPath: out)
guard let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
    fatalError("cannot create \(out)")
}
CGImageDestinationAddImage(dest, image, nil)
guard CGImageDestinationFinalize(dest) else { fatalError("cannot write \(out)") }
print("wrote \(out)")
