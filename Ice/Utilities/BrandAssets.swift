//
//  BrandAssets.swift
//  Klean
//

import AppKit
import Foundation

@MainActor
enum KleanBrandAssets {
    private static var cache = [String: NSImage]()

    static func templateMenuBarIcon(baseName: String, pointSize: CGFloat = 17.0) -> NSImage? {
        let key = "\(baseName):\(Int(pointSize))"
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
