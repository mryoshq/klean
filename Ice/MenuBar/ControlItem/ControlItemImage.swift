//
//  ControlItemImage.swift
//  Klean
//

import Cocoa

/// A Codable image for a control item.
enum ControlItemImage: Codable, Hashable {
    /// An image created from drawing code built into the app.
    case builtin(_ name: ImageBuiltinName)
    /// A system symbol image.
    case symbol(_ name: String)
    /// Legacy catalog image name resolved cleanly without requiring an Xcode asset catalog.
    case catalog(_ name: String)
    /// An image stored as data.
    case data(_ data: Data)

    /// A Cocoa representation of this image.
    @MainActor
    func nsImage(for appState: AppState) -> NSImage? {
        switch self {
        case .builtin(let name):
            return switch name {
            case .chevronLarge: StaticBuiltins.Chevron.large
            case .chevronSmall: StaticBuiltins.Chevron.small
            case .dotFill: StaticBuiltins.Dot.fill
            case .dotStroke: StaticBuiltins.Dot.stroke
            case .ellipsisFill: StaticBuiltins.Ellipsis.fill
            case .ellipsisStroke: StaticBuiltins.Ellipsis.stroke
            case .kleanCollapsed:
                KleanBrandAssets.templateMenuBarIcon(baseName: "klean-menubar-collapsed-18pt", pointSize: 17)
                    ?? StaticBuiltins.Chevron.large
            case .kleanExpanded:
                KleanBrandAssets.templateMenuBarIcon(baseName: "klean-menubar-expanded-18pt", pointSize: 17)
                    ?? StaticBuiltins.Chevron.large
            case .kleanSeparator:
                KleanBrandAssets.templateMenuBarIcon(baseName: "klean-menubar-separator-18pt", pointSize: 16)
                    ?? StaticBuiltins.Chevron.small
            }
        case .symbol(let name):
            let image = NSImage(systemSymbolName: name, accessibilityDescription: nil)
            image?.isTemplate = true
            return image
        case .catalog(let name):
            switch name {
            case "DotFill": return StaticBuiltins.Dot.fill
            case "DotStroke": return StaticBuiltins.Dot.stroke
            case "EllipsisFill": return StaticBuiltins.Ellipsis.fill
            case "EllipsisStroke": return StaticBuiltins.Ellipsis.stroke
            case "IceCubeStroke":
                return KleanBrandAssets.templateMenuBarIcon(baseName: "klean-menubar-collapsed-18pt", pointSize: 17)
                    ?? StaticBuiltins.Dot.fill
            case "IceCubeFill":
                return KleanBrandAssets.templateMenuBarIcon(baseName: "klean-menubar-expanded-18pt", pointSize: 17)
                    ?? StaticBuiltins.Dot.stroke
            default:
                guard let originalImage = NSImage(named: name) else {
                    return StaticBuiltins.Dot.fill
                }
                let originalWidth = originalImage.size.width
                let originalHeight = originalImage.size.height
                let ratio = max(originalWidth / 25, originalHeight / 17)
                let newSize = CGSize(width: originalWidth / ratio, height: originalHeight / ratio)
                return originalImage.resized(to: newSize)
            }
        case .data(let data):
            let image = NSImage(data: data)
            let generalSettingsManager = appState.settingsManager.generalSettingsManager
            image?.isTemplate = generalSettingsManager.customIceIconIsTemplate
            return image
        }
    }
}

extension ControlItemImage {
    /// A name for an image that is created from drawing code in the app.
    enum ImageBuiltinName: Codable, Hashable {
        case chevronLarge
        case chevronSmall
        case dotFill
        case dotStroke
        case ellipsisFill
        case ellipsisStroke
        case kleanCollapsed
        case kleanExpanded
        case kleanSeparator
    }
}

extension ControlItemImage {
    private enum StaticBuiltins {
        enum Chevron {
            private static func chevron(size: CGSize, lineWidth: CGFloat) -> NSImage {
                let image = NSImage(size: size, flipped: false) { bounds in
                    let insetBounds = bounds.insetBy(dx: lineWidth / 2, dy: lineWidth / 2)
                    let path = NSBezierPath()
                    path.move(to: CGPoint(x: (insetBounds.midX + insetBounds.maxX) / 2, y: insetBounds.maxY))
                    path.line(to: CGPoint(x: (insetBounds.minX + insetBounds.midX) / 2, y: insetBounds.midY))
                    path.line(to: CGPoint(x: (insetBounds.midX + insetBounds.maxX) / 2, y: insetBounds.minY))
                    path.lineWidth = lineWidth
                    path.lineCapStyle = .butt
                    NSColor.black.setStroke()
                    path.stroke()
                    return true
                }
                image.isTemplate = true
                return image
            }

            static let large = chevron(size: CGSize(width: 12, height: 12), lineWidth: 2)
            static let small = chevron(size: CGSize(width: 9, height: 9), lineWidth: 2)
        }

        enum Dot {
            private static func dot(filled: Bool) -> NSImage {
                let size = CGSize(width: 14, height: 14)
                let image = NSImage(size: size, flipped: false) { bounds in
                    let circleRect = bounds.insetBy(dx: 3.5, dy: 3.5)
                    let path = NSBezierPath(ovalIn: circleRect)
                    NSColor.black.set()
                    if filled {
                        path.fill()
                    } else {
                        path.lineWidth = 1.6
                        path.stroke()
                    }
                    return true
                }
                image.isTemplate = true
                return image
            }

            static let fill = dot(filled: true)
            static let stroke = dot(filled: false)
        }

        enum Ellipsis {
            private static func ellipsis(filled: Bool) -> NSImage {
                let size = CGSize(width: 18, height: 14)
                let image = NSImage(size: size, flipped: false) { _ in
                    let diameter: CGFloat = 3.2
                    let ys: CGFloat = (size.height - diameter) / 2
                    let xs: [CGFloat] = [2.2, 7.4, 12.6]
                    NSColor.black.set()
                    for x in xs {
                        let path = NSBezierPath(ovalIn: CGRect(x: x, y: ys, width: diameter, height: diameter))
                        if filled {
                            path.fill()
                        } else {
                            path.lineWidth = 1.1
                            path.stroke()
                        }
                    }
                    return true
                }
                image.isTemplate = true
                return image
            }

            static let fill = ellipsis(filled: true)
            static let stroke = ellipsis(filled: false)
        }
    }
}
