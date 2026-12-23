//
//  ControlItemImageSet.swift
//  Klean
//

/// A named set of images that are used by control items.
struct ControlItemImageSet: Codable, Hashable, Identifiable {
    enum Name: String, Codable, Hashable {
        case arrow = "Arrow"
        case chevron = "Chevron"
        case door = "Door"
        case dot = "Dot"
        case ellipsis = "Ellipsis"
        case klean = "Klean"
        case sunglasses = "Sunglasses"
        case custom = "Custom"
    }

    let name: Name
    let hidden: ControlItemImage
    let visible: ControlItemImage

    var id: Int { hashValue }

    init(name: Name, hidden: ControlItemImage, visible: ControlItemImage) {
        self.name = name
        self.hidden = hidden
        self.visible = visible
    }

    init(name: Name, image: ControlItemImage) {
        self.init(name: name, hidden: image, visible: image)
    }
}

extension ControlItemImageSet {
    /// The default image set for the Klean icon.
    static let defaultIceIcon = ControlItemImageSet(
        name: .dot,
        hidden: .builtin(.dotFill),
        visible: .builtin(.dotStroke)
    )

    /// The image sets that the user can choose to display in the Klean icon.
    static let userSelectableIceIcons = [
        ControlItemImageSet(
            name: .arrow,
            hidden: .symbol("arrowshape.left.fill"),
            visible: .symbol("arrowshape.right.fill")
        ),
        ControlItemImageSet(
            name: .chevron,
            hidden: .symbol("chevron.left"),
            visible: .symbol("chevron.right")
        ),
        ControlItemImageSet(
            name: .door,
            hidden: .symbol("door.left.hand.closed"),
            visible: .symbol("door.left.hand.open")
        ),
        ControlItemImageSet(
            name: .dot,
            hidden: .builtin(.dotFill),
            visible: .builtin(.dotStroke)
        ),
        ControlItemImageSet(
            name: .ellipsis,
            hidden: .builtin(.ellipsisFill),
            visible: .builtin(.ellipsisStroke)
        ),
        ControlItemImageSet(
            name: .klean,
            hidden: .symbol("line.3.horizontal.decrease.circle"),
            visible: .symbol("line.3.horizontal.decrease.circle.fill")
        ),
        ControlItemImageSet(
            name: .sunglasses,
            hidden: .symbol("sunglasses.fill"),
            visible: .symbol("sunglasses")
        ),
    ]
}
