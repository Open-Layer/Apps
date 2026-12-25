// Creates the images for Google Play and the App Store, and the ones of the website and of the web app,
// from the icon and the captures of the apps. It only needs a Mac with Xcode. See ../README.md.
// Use: swift docs/brand/source/render.swift
import AppKit

/// The captures of an app: where they are, their size, and the rows of pixels of the status bar, which the
/// images do not show.
struct Captures {
    let folder: String
    let width: Int
    let height: Int
    let statusBar: Int
}

let android = Captures(folder: "docs/play-store/source", width: 1080, height: 1887, statusBar: 63)
let ios = Captures(folder: "docs/app-store/source", width: 1206, height: 2622, statusBar: 186)
let names = ["light", "dark"]
let sizesOfAppStore = [(1320, 2868), (1206, 2622)]
let texts: [(language: String, feature: String, titles: [String])] = [
    ("es", "Una app de prueba,\nde GitHub a las tiendas", ["Un mensaje,\ny nada más", "También en\nmodo oscuro"]),
    ("en", "A test app,\nfrom GitHub to the stores", ["One message,\nand nothing else", "In dark\nmode too"]),
]

let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .appendingPathComponent("../../..").standardizedFileURL
let teal = CGColor(srgbRed: 0x0F / 255.0, green: 0x76 / 255.0, blue: 0x6E / 255.0, alpha: 1)

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data("error: \(message)\n".utf8))
    exit(1)
}

guard let icon = NSImage(contentsOf: root.appendingPathComponent("docs/brand/icon.svg")) else {
    fail("cannot read docs/brand/icon.svg")
}

func canvas(_ width: Int, _ height: Int, transparency: Bool = false) -> CGContext {
    let alpha = transparency ? CGImageAlphaInfo.premultipliedLast : CGImageAlphaInfo.noneSkipLast
    guard let context = CGContext(
        data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: alpha.rawValue
    ) else { fail("cannot create an image of \(width) x \(height)") }
    context.interpolationQuality = .high
    context.setFillColor(teal)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    return context
}

func save(_ context: CGContext, _ path: String) {
    let file = root.appendingPathComponent(path)
    try? FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
    guard let image = context.makeImage(),
          let destination = CGImageDestinationCreateWithURL(file as CFURL, "public.png" as CFString, 1, nil)
    else { fail("cannot create \(path)") }
    CGImageDestinationAddImage(destination, image, nil)
    guard CGImageDestinationFinalize(destination) else { fail("cannot write \(path)") }
    print("\(path): \(context.width) x \(context.height)")
}

func read(_ name: String, of captures: Captures) -> CGImage {
    let path = "\(captures.folder)/\(name).png"
    guard let source = CGImageSourceCreateWithURL(root.appendingPathComponent(path) as CFURL, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
    else { fail("cannot read \(path)") }
    guard image.width == captures.width, image.height == captures.height else {
        fail("\(path) is \(image.width) x \(image.height), and not \(captures.width) x \(captures.height)")
    }
    return image
}

/// Draws the icon so that one unit of its 108 is `scale` pixels, and its point (x, y) is at `point`.
func drawIcon(in context: CGContext, scale: CGFloat, x: CGFloat, y: CGFloat, at point: CGPoint) {
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    icon.draw(in: CGRect(
        x: point.x - x * scale, y: point.y - (108 - y) * scale, width: 108 * scale, height: 108 * scale
    ))
    NSGraphicsContext.current = nil
}

/// Draws the lines of a text from `top` down. Each line starts at `left`, or is centered on it.
func draw(
    _ text: String, in context: CGContext, font name: String, size: CGFloat, lineHeight: CGFloat,
    left: CGFloat, top: CGFloat, centered: Bool, opacity: CGFloat = 1
) {
    let font = CTFontCreateWithName(name as CFString, size, nil)
    guard CTFontCopyPostScriptName(font) as String == name else { fail("this Mac does not have the font \(name)") }
    let color = CGColor(srgbRed: 1, green: 1, blue: 1, alpha: opacity)
    let ascent = CTFontGetAscent(font)
    var baseline = top - (lineHeight - ascent - CTFontGetDescent(font)) / 2 - ascent
    for words in text.components(separatedBy: "\n") {
        let attributes = [kCTFontAttributeName: font, kCTForegroundColorAttributeName: color] as CFDictionary
        let line = CTLineCreateWithAttributedString(CFAttributedStringCreate(nil, words as CFString, attributes))
        let width = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
        context.textPosition = CGPoint(x: centered ? left - width / 2 : left, y: baseline)
        CTLineDraw(line, context)
        baseline -= lineHeight
    }
}

/// A title, and below it the capture without its status bar, with round corners.
func screenshot(_ name: String, of captures: Captures, title: String, width: Int, height: Int) -> CGContext {
    let image = read(name, of: captures)
    let context = canvas(width, height)
    let unit = CGFloat(width) / 1080
    let frameWidth = CGFloat(width) - 2 * (90 * unit).rounded()
    let scale = frameWidth / CGFloat(image.width)
    let frame = CGRect(
        x: (CGFloat(width) - frameWidth) / 2, y: (56 * unit).rounded(),
        width: frameWidth, height: (CGFloat(image.height - captures.statusBar) * scale).rounded()
    )
    context.saveGState()
    context.addPath(CGPath(roundedRect: frame, cornerWidth: 36 * unit, cornerHeight: 36 * unit, transform: nil))
    context.clip()
    // The status bar is above the frame, so it is not drawn.
    context.draw(image, in: CGRect(
        x: frame.minX, y: frame.minY, width: frameWidth, height: CGFloat(image.height) * scale
    ))
    context.restoreGState()

    let lines = CGFloat(title.components(separatedBy: "\n").count)
    let size = 66 * unit
    let lineHeight = size * 1.18
    let space = CGFloat(height) - frame.maxY
    guard space > lines * lineHeight + 80 * unit else {
        fail("the capture leaves no room for the title in \(width) x \(height)")
    }
    draw(
        title, in: context, font: "AvenirNext-DemiBold", size: size, lineHeight: lineHeight,
        left: CGFloat(width) / 2, top: frame.maxY + (space + lines * lineHeight) / 2, centered: true
    )
    return context
}

/// The icon as a square. `part` is how many of its 108 units the square shows, from the center.
func squareIcon(_ side: Int, part: CGFloat, transparency: Bool = false) -> CGContext {
    let context = canvas(side, side, transparency: transparency)
    let center = CGPoint(x: CGFloat(side) / 2, y: CGFloat(side) / 2)
    drawIcon(in: context, scale: CGFloat(side) / part, x: 54, y: 54, at: center)
    return context
}

// The 72 units of the center are the part of the icon that Android shows. Google Play rounds its corners.
save(squareIcon(512, part: 72, transparency: true), "docs/play-store/icon.png")

// The icons of the website and of the web app. A browser can cut the maskable one as Android does, so it is whole.
save(squareIcon(180, part: 72), "apps/website/public/apple-touch-icon.png")
save(squareIcon(180, part: 72), "apps/web/public/apple-touch-icon.png")
save(squareIcon(192, part: 72), "apps/web/public/icons/icon-192.png")
save(squareIcon(512, part: 72), "apps/web/public/icons/icon-512.png")
save(squareIcon(512, part: 108), "apps/web/public/icons/icon-maskable-512.png")

// The icons of the browser tabs are the files of this folder.
for (file, copy) in [("icon.svg", "apps/web/public/favicon.svg"), ("logo.svg", "apps/website/public/favicon.svg")] {
    let target = root.appendingPathComponent(copy)
    try? FileManager.default.removeItem(at: target)
    do {
        try FileManager.default.copyItem(at: root.appendingPathComponent("docs/brand/\(file)"), to: target)
    } catch { fail("cannot copy docs/brand/\(file) to \(copy)") }
    print("\(copy): a copy of docs/brand/\(file)")
}

// The screen of the app for the home page of the website, without the status bar.
for name in names {
    let image = read(name, of: android)
    let screen = canvas(image.width, image.height - android.statusBar)
    screen.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    save(screen, "apps/website/src/assets/screen-\(name).png")
}

for text in texts {
    let feature = canvas(1024, 500)
    drawIcon(in: feature, scale: 6.6, x: 54, y: 55, at: CGPoint(x: 760, y: 250))
    draw(
        "Hola Mundo", in: feature, font: "AvenirNext-Bold", size: 76, lineHeight: 90,
        left: 72, top: 372, centered: false
    )
    draw(
        text.feature, in: feature, font: "AvenirNext-Medium", size: 33, lineHeight: 44,
        left: 72, top: 262, centered: false, opacity: 0.92
    )
    save(feature, "docs/play-store/\(text.language)/feature-graphic.png")

    for (number, name) in names.enumerated() {
        let file = "\(number + 1)-\(name).png"
        let title = text.titles[number]
        save(
            screenshot(name, of: android, title: title, width: 1080, height: 1920),
            "docs/play-store/\(text.language)/\(file)"
        )
        for (width, height) in sizesOfAppStore {
            save(
                screenshot(name, of: ios, title: title, width: width, height: height),
                "docs/app-store/\(text.language)/\(width)x\(height)/\(file)"
            )
        }
    }
}
