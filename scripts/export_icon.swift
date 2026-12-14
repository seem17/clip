// Renders the Icon Composer source (AppIcon.icon) into docs/icon.png, the
// README / website logo. The app's own icon needs no export: Xcode compiles
// AppIcon.icon, including the flat fallback for macOS 13–15.
//
// Run from the repository root: `make icon` (needs Xcode 26+ for ictool).

import AppKit

let iconSource = "Sources/Clip/Resources/AppIcon.icon"
let logoOutput = "docs/icon.png"

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data("error: \(message)\n".utf8))
    exit(1)
}

@discardableResult
func run(_ launchPath: String, _ arguments: [String]) -> String {
    let process = Process()
    let pipe = Pipe()
    process.executableURL = URL(fileURLWithPath: launchPath)
    process.arguments = arguments
    process.standardOutput = pipe
    process.standardError = pipe
    do { try process.run() } catch { fail("could not run \(launchPath): \(error)") }
    let output = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
    process.waitUntilExit()
    guard process.terminationStatus == 0 else { fail("\(launchPath) failed:\n\(output)") }
    return output.trimmingCharacters(in: .whitespacesAndNewlines)
}

// ictool ships inside Icon Composer, which ships inside Xcode
let developerDir = run("/usr/bin/xcode-select", ["-p"])
let ictool = URL(fileURLWithPath: developerDir)
    .deletingLastPathComponent()
    .appendingPathComponent("Applications/Icon Composer.app/Contents/Executables/ictool").path
guard FileManager.default.isExecutableFile(atPath: ictool) else {
    fail("ictool not found at \(ictool). Install Xcode 26 or later.")
}

let workDir = FileManager.default.temporaryDirectory
    .appendingPathComponent("clip-icon-\(UUID().uuidString)", isDirectory: true)
try FileManager.default.createDirectory(at: workDir, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: workDir) }

// 1. Full-bleed render of the light (default) appearance, large enough to downsample from
let masterURL = workDir.appendingPathComponent("master.png")
run(ictool, [
    iconSource, "--export-image",
    "--output-file", masterURL.path,
    "--platform", "macOS",
    "--rendition", "Default",
    "--width", "1024", "--height", "1024", "--scale", "2",
])
guard let master = NSImage(contentsOf: masterURL) else { fail("ictool produced no image") }

// 2. Place it on the standard macOS icon grid: an 824pt body centered on a
//    1024pt canvas, with the same soft drop shadow Xcode gives fallback icons.
func renderCanvas(pixels: Int) -> Data {
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
    ), let context = NSGraphicsContext(bitmapImageRep: rep) else {
        fail("could not allocate a \(pixels)px bitmap")
    }
    let unit = CGFloat(pixels) / 1024
    let body = NSRect(x: 100 * unit, y: 100 * unit, width: 824 * unit, height: 824 * unit)

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = context
    context.imageInterpolation = .high
    let shadow = NSShadow()
    shadow.shadowOffset = NSSize(width: 0, height: -10 * unit)
    shadow.shadowBlurRadius = 24 * unit
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.28)
    shadow.set()
    master.draw(in: body, from: .zero, operation: .sourceOver, fraction: 1)
    NSGraphicsContext.restoreGraphicsState()

    guard let png = rep.representation(using: .png, properties: [:]) else { fail("PNG encoding failed") }
    return png
}

try FileManager.default.createDirectory(atPath: "docs", withIntermediateDirectories: true)
try renderCanvas(pixels: 512).write(to: URL(fileURLWithPath: logoOutput))
print("Wrote \(logoOutput)")
