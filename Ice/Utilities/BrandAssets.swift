//
//  BrandAssets.swift
//  Klean
//

import AppKit
import Foundation

@MainActor
enum KleanBrandAssets {
    private static var cache = [String: NSImage]()

    /// Signature Klean green (`#1A7F37`) for the menu bar toggle arrow.
    static let arrowGreen = NSColor(srgbRed: 0x1A / 255.0, green: 0x7F / 255.0, blue: 0x37 / 255.0, alpha: 1.0)

    static func templateMenuBarIcon(baseName: String, pointSize: CGFloat = 17.0) -> NSImage? {
        let key = "template:\(baseName):\(Int(pointSize))"
        if let cached = cache[key] {
            return cached
        }

        let image = NSImage(size: NSSize(width: pointSize, height: pointSize))
        var addedRep = false

        for suffix in ["", "@2x", "@3x"] {
            if let url = locateResource(name: "\(baseName)\(suffix)", ext: "png"),
               let data = try? Data(contentsOf: url),
               let rep = NSBitmapImageRep(data: data) {
                rep.size = NSSize(width: pointSize, height: pointSize)
                image.addRepresentation(rep)
                addedRep = true
            }
        }

        guard addedRep else { return nil }
        image.isTemplate = true
        cache[key] = image
        return image
    }

    static func tintedMenuBarIcon(
        baseName: String,
        pointSize: CGFloat = 17.0,
        color: NSColor? = nil
    ) -> NSImage? {
        let resolvedColor = color ?? arrowGreen
        let key = "tinted:\(baseName):\(Int(pointSize)):\(resolvedColor.description)"
        if let cached = cache[key] {
            return cached
        }

        let image = NSImage(size: NSSize(width: pointSize, height: pointSize))
        var addedRep = false
        let cgColor = resolvedColor.cgColor

        for suffix in ["", "@2x", "@3x"] {
            guard let url = locateResource(name: "\(baseName)\(suffix)", ext: "png"),
                  let data = try? Data(contentsOf: url),
                  let sourceRep = NSBitmapImageRep(data: data),
                  let maskCG = sourceRep.cgImage else {
                continue
            }

            let width = maskCG.width
            let height = maskCG.height
            guard let srgb = CGColorSpace(name: CGColorSpace.sRGB),
                  let ctx = CGContext(
                      data: nil,
                      width: width,
                      height: height,
                      bitsPerComponent: 8,
                      bytesPerRow: 0,
                      space: srgb,
                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
                  ) else {
                continue
            }

            let rect = CGRect(x: 0, y: 0, width: width, height: height)
            ctx.clear(rect)
            ctx.clip(to: rect, mask: maskCG)
            ctx.setFillColor(cgColor)
            ctx.fill(rect)

            guard let tintedCG = ctx.makeImage() else {
                continue
            }
            let tintedRep = NSBitmapImageRep(cgImage: tintedCG)
            tintedRep.size = NSSize(width: pointSize, height: pointSize)
            image.addRepresentation(tintedRep)
            addedRep = true
        }

        guard addedRep else { return nil }
        image.isTemplate = false
        cache[key] = image
        return image
    }

    static func brandMark() -> NSImage? {
        if let cached = cache["brandMark"] {
            return cached
        }
        guard let url = locateResource(name: "klean-mark-transparent-256px", ext: "png"),
              let img = NSImage(contentsOf: url) else {
            return nil
        }
        cache["brandMark"] = img
        return img
    }

    private static func locateResource(name: String, ext: String) -> URL? {
        if let mainURL = Bundle.main.url(forResource: name, withExtension: ext) {
            return mainURL
        }
        if let resourceRoot = Bundle.main.resourceURL {
            let direct = resourceRoot.appendingPathComponent("\(name).\(ext)")
            if FileManager.default.fileExists(atPath: direct.path) {
                return direct
            }
            let swiftPMBundle = resourceRoot.appendingPathComponent("Klean_Klean.bundle")
            if let bundle = Bundle(url: swiftPMBundle),
               let bundledURL = bundle.url(forResource: name, withExtension: ext) {
                return bundledURL
            }
        }
        return Bundle.module.url(forResource: name, withExtension: ext)
    }
}
