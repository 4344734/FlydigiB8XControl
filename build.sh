#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="飞智 B8X"
EXEC_NAME="FlydigiB8XControl"
BUILD_DIR="$ROOT/build"
APP_BUNDLE="$BUILD_DIR/${APP_NAME}.app"

run_tests() {
    echo "==> Building and running protocol unit tests..."
    mkdir -p "$BUILD_DIR"
    swiftc -O -swift-version 5 -parse-as-library \
        "$ROOT/Sources/B8XProtocol.swift" \
        "$ROOT/Tests/ProtocolTests.swift" \
        -o "$BUILD_DIR/protocol_tests"
    "$BUILD_DIR/protocol_tests"
}

generate_icon() {
    local iconset="$BUILD_DIR/AppIcon.iconset"
    rm -rf "$iconset"
    mkdir -p "$iconset"

    cat > "$BUILD_DIR/make_icon.swift" << 'EOF'
import AppKit

let outDir = CommandLine.arguments[1]
let previewPath = CommandLine.arguments.count > 2 ? CommandLine.arguments[2] : nil
let sizes: [(String, CGFloat)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024),
]

func renderIcon(size: CGFloat) -> Data? {
    let px = Int(size)
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: px,
        pixelsHigh: px,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!
    NSGraphicsContext.saveGraphicsState()
    let nsCtx = NSGraphicsContext(bitmapImageRep: rep)!
    NSGraphicsContext.current = nsCtx
    let cg = nsCtx.cgContext
    cg.setAllowsAntialiasing(true)
    cg.setShouldAntialias(true)

    let rect = CGRect(x: 0, y: 0, width: size, height: size)
    let inset = size * 0.085
    let bgRect = rect.insetBy(dx: inset, dy: inset)
    let radius = bgRect.width * 0.24 // ColorOS 17 smooth squircle proportion
    let center = CGPoint(x: size / 2, y: size / 2)
    let cs = CGColorSpaceCreateDeviceRGB()

    let bgPath = CGPath(roundedRect: bgRect, cornerWidth: radius, cornerHeight: radius, transform: nil)

    // Subtle soft neutral ambient shadow under the pearl squircle
    cg.saveGState()
    cg.setShadow(
        offset: CGSize(width: 0, height: -size * 0.018),
        blur: size * 0.042,
        color: NSColor(calibratedWhite: 0.0, alpha: 0.14).cgColor
    )
    cg.addPath(bgPath)
    cg.setFillColor(NSColor.white.cgColor)
    cg.fillPath()
    cg.restoreGState()

    // Clip to squircle: ColorOS 17 Light-Field Pearl Base (matching Camera / Notes / Translate)
    cg.saveGState()
    cg.addPath(bgPath)
    cg.clip()

    let baseColors = [
        NSColor(calibratedRed: 0.933, green: 0.949, blue: 0.965, alpha: 1.0).cgColor, // #EEF2F6 bottom
        NSColor(calibratedRed: 0.985, green: 0.988, blue: 0.992, alpha: 1.0).cgColor,
        NSColor(calibratedRed: 1.000, green: 1.000, blue: 1.000, alpha: 1.0).cgColor, // #FFFFFF top
    ] as CFArray
    let baseGrad = CGGradient(colorsSpace: cs, colors: baseColors, locations: [0.0, 0.45, 1.0])!
    cg.drawLinearGradient(
        baseGrad,
        start: CGPoint(x: center.x, y: bgRect.minY),
        end: CGPoint(x: center.x, y: bgRect.maxY),
        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
    )

    // Soft cool light-field tint bloom from bottom-center
    let bloomColors = [
        NSColor(calibratedRed: 0.000, green: 0.502, blue: 1.000, alpha: 0.10).cgColor,
        NSColor(calibratedRed: 0.000, green: 0.502, blue: 1.000, alpha: 0.00).cgColor,
    ] as CFArray
    let bloomGrad = CGGradient(colorsSpace: cs, colors: bloomColors, locations: [0.0, 1.0])!
    cg.drawRadialGradient(
        bloomGrad,
        startCenter: CGPoint(x: center.x, y: center.y - bgRect.height * 0.08),
        startRadius: bgRect.width * 0.10,
        endCenter: CGPoint(x: center.x, y: center.y - bgRect.height * 0.08),
        endRadius: bgRect.width * 0.54,
        options: []
    )

    // Sculpted anodized pearl-silver outer magnetic ring (authentic ColorOS hardware icon)
    let outerR = bgRect.width * 0.355
    let outerRect = CGRect(x: center.x - outerR, y: center.y - outerR, width: outerR * 2, height: outerR * 2)
    cg.saveGState()
    cg.setShadow(
        offset: CGSize(width: 0, height: -size * 0.018),
        blur: size * 0.044,
        color: NSColor(calibratedRed: 0.00, green: 0.28, blue: 0.62, alpha: 0.18).cgColor
    )
    cg.addEllipse(in: outerRect)
    let bezelGrad = CGGradient(colorsSpace: cs, colors: [
        NSColor(calibratedRed: 0.855, green: 0.878, blue: 0.906, alpha: 1.0).cgColor,
        NSColor(calibratedRed: 0.960, green: 0.968, blue: 0.978, alpha: 1.0).cgColor,
        NSColor(calibratedRed: 1.000, green: 1.000, blue: 1.000, alpha: 1.0).cgColor,
    ] as CFArray, locations: [0.0, 0.58, 1.0])!
    cg.saveGState()
    cg.clip()
    cg.drawLinearGradient(
        bezelGrad,
        start: CGPoint(x: center.x, y: outerRect.minY),
        end: CGPoint(x: center.x, y: outerRect.maxY),
        options: []
    )
    cg.restoreGState()
    cg.restoreGState()

    // Crisp specular ring edge on metallic bezel
    cg.addEllipse(in: outerRect.insetBy(dx: size * 0.004, dy: size * 0.004))
    cg.setStrokeColor(NSColor(calibratedWhite: 1.0, alpha: 0.85).cgColor)
    cg.setLineWidth(max(1, size * 0.006))
    cg.strokePath()

    // Translucent luminous ColorOS Azure (#0080FF) cooling chamber well
    let wellR = bgRect.width * 0.278
    let wellRect = CGRect(x: center.x - wellR, y: center.y - wellR, width: wellR * 2, height: wellR * 2)
    cg.saveGState()
    cg.addEllipse(in: wellRect)
    cg.clip()

    let wellGrad = CGGradient(colorsSpace: cs, colors: [
        NSColor(calibratedRed: 0.000, green: 0.420, blue: 0.960, alpha: 1.0).cgColor, // deep azure
        NSColor(calibratedRed: 0.000, green: 0.502, blue: 1.000, alpha: 1.0).cgColor, // COUI #0080FF
        NSColor(calibratedRed: 0.231, green: 0.651, blue: 1.000, alpha: 1.0).cgColor, // #3BA6FF
    ] as CFArray, locations: [0.0, 0.55, 1.0])!
    cg.drawLinearGradient(
        wellGrad,
        start: CGPoint(x: wellRect.minX, y: wellRect.minY),
        end: CGPoint(x: wellRect.maxX, y: wellRect.maxY),
        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
    )

    // Subtle soft light-field glow upper-right inside chamber
    let innerGlow = CGGradient(colorsSpace: cs, colors: [
        NSColor(calibratedRed: 0.62, green: 0.89, blue: 1.00, alpha: 0.55).cgColor,
        NSColor(calibratedRed: 0.20, green: 0.65, blue: 1.00, alpha: 0.00).cgColor,
    ] as CFArray, locations: [0.0, 1.0])!
    cg.drawRadialGradient(
        innerGlow,
        startCenter: CGPoint(x: center.x + wellR * 0.42, y: center.y + wellR * 0.42),
        startRadius: 0,
        endCenter: CGPoint(x: center.x + wellR * 0.42, y: center.y + wellR * 0.42),
        endRadius: wellR * 1.15,
        options: []
    )

    // 7 layered frosted-white translucent glass fan blades (alternating depth)
    let bladeCount = 7
    let hubR = bgRect.width * 0.082
    let bladeTipR = wellR * 0.90
    for i in 0..<bladeCount {
        let baseAngle = CGFloat(i) * (2.0 * .pi / CGFloat(bladeCount)) + 0.18
        cg.saveGState()
        cg.translateBy(x: center.x, y: center.y)
        cg.rotate(by: baseAngle)

        let blade = CGMutablePath()
        blade.move(to: CGPoint(x: hubR * 0.72, y: -hubR * 0.22))
        blade.addCurve(
            to: CGPoint(x: bladeTipR * 0.86, y: bladeTipR * 0.42),
            control1: CGPoint(x: bladeTipR * 0.42, y: -bladeTipR * 0.28),
            control2: CGPoint(x: bladeTipR * 0.92, y: -bladeTipR * 0.02)
        )
        blade.addCurve(
            to: CGPoint(x: hubR * 0.48, y: hubR * 0.58),
            control1: CGPoint(x: bladeTipR * 0.70, y: bladeTipR * 0.62),
            control2: CGPoint(x: bladeTipR * 0.34, y: bladeTipR * 0.30)
        )
        blade.closeSubpath()

        let bColors = [
            NSColor(calibratedWhite: 1.0, alpha: (i % 2 == 0) ? 0.96 : 0.80).cgColor,
            NSColor(calibratedRed: 0.78, green: 0.93, blue: 1.0, alpha: (i % 2 == 0) ? 0.76 : 0.58).cgColor,
        ] as CFArray
        let bGrad = CGGradient(colorsSpace: cs, colors: bColors, locations: [0.0, 1.0])!
        cg.saveGState()
        cg.addPath(blade)
        cg.clip()
        cg.drawLinearGradient(
            bGrad,
            start: CGPoint(x: hubR * 0.6, y: 0),
            end: CGPoint(x: bladeTipR * 0.88, y: bladeTipR * 0.42),
            options: []
        )
        cg.restoreGState()
        cg.restoreGState()
    }

    // Subtle inner bevel ring shadow around chamber perimeter
    cg.addEllipse(in: wellRect.insetBy(dx: size * 0.002, dy: size * 0.002))
    cg.setStrokeColor(NSColor(calibratedRed: 0.0, green: 0.18, blue: 0.46, alpha: 0.22).cgColor)
    cg.setLineWidth(max(1.5, size * 0.014))
    cg.strokePath()
    cg.restoreGState() // end chamber clip

    // Luminous pearl-white center hub
    let hubRect = CGRect(x: center.x - hubR, y: center.y - hubR, width: hubR * 2, height: hubR * 2)
    cg.saveGState()
    cg.setShadow(
        offset: CGSize(width: 0, height: -size * 0.006),
        blur: size * 0.022,
        color: NSColor(calibratedRed: 0.0, green: 0.22, blue: 0.54, alpha: 0.28).cgColor
    )
    cg.addEllipse(in: hubRect)
    cg.setFillColor(NSColor.white.cgColor)
    cg.fillPath()
    cg.restoreGState()

    // Precision COUI #0080FF downward rounded triangle emblem
    let triR = hubR * 0.45
    let tri = CGMutablePath()
    for k in 0..<3 {
        let a = CGFloat(k) * (2.0 * .pi / 3.0) + .pi / 2.0
        let pt = CGPoint(x: center.x + cos(a) * triR, y: center.y - sin(a) * triR * 0.96)
        if k == 0 { tri.move(to: pt) } else { tri.addLine(to: pt) }
    }
    tri.closeSubpath()
    cg.saveGState()
    cg.addPath(tri)
    cg.setStrokeColor(NSColor(calibratedRed: 0.000, green: 0.502, blue: 1.000, alpha: 1.0).cgColor)
    cg.setLineWidth(max(1, size * 0.012))
    cg.setLineJoin(.round)
    cg.setFillColor(NSColor(calibratedRed: 0.000, green: 0.502, blue: 1.000, alpha: 1.0).cgColor)
    cg.drawPath(using: .fillStroke)
    cg.restoreGState()

    // Crisp outer light-field rim on pearl squircle
    cg.addPath(bgPath)
    cg.setStrokeColor(NSColor(calibratedWhite: 0.0, alpha: 0.05).cgColor)
    cg.setLineWidth(max(1, size * 0.008))
    cg.strokePath()

    cg.restoreGState() // end squircle clip
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])
}

for (name, size) in sizes {
    if let png = renderIcon(size: size) {
        let url = URL(fileURLWithPath: outDir).appendingPathComponent(name)
        try png.write(to: url)
        if name == "icon_512x512.png", let previewPath {
            try png.write(to: URL(fileURLWithPath: previewPath))
        }
    }
}
EOF
    swift "$BUILD_DIR/make_icon.swift" "$iconset" "$BUILD_DIR/AppIcon_preview.png"
    iconutil -c icns "$iconset" -o "$BUILD_DIR/AppIcon.icns"
    rm -rf "$iconset" "$BUILD_DIR/make_icon.swift"
}

build_app() {
    echo "==> Building ${APP_NAME}.app..."
    rm -rf "$APP_BUNDLE"
    mkdir -p "$APP_BUNDLE/Contents/MacOS" "$APP_BUNDLE/Contents/Resources"

    generate_icon
    cp "$BUILD_DIR/AppIcon.icns" "$APP_BUNDLE/Contents/Resources/AppIcon.icns"
    cp "$ROOT/Info.plist" "$APP_BUNDLE/Contents/Info.plist"

    swiftc -O -swift-version 5 \
        -target arm64-apple-macosx15.0 \
        -framework SwiftUI \
        -framework AppKit \
        -framework CoreBluetooth \
        "$ROOT/Sources/B8XProtocol.swift" \
        "$ROOT/Sources/B8XBluetoothManager.swift" \
        "$ROOT/Sources/ContentView.swift" \
        "$ROOT/Sources/FlydigiB8XApp.swift" \
        -o "$APP_BUNDLE/Contents/MacOS/$EXEC_NAME"

    echo "==> Ad-hoc signing ${APP_NAME}.app..."
    codesign --force --deep --sign - "$APP_BUNDLE"
    codesign --verify --verbose "$APP_BUNDLE"
    echo "==> Built: $APP_BUNDLE"
}

case "${1:-all}" in
    test) run_tests ;;
    build) build_app ;;
    all) run_tests && build_app ;;
    *) echo "Usage: $0 [all|build|test]"; exit 1 ;;
esac
