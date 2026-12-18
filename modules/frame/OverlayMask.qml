import QtQuick
import Quickshell

Region {
    id: mask
    required property Item sidebar
    required property var rightPanel
    required property var leftPanel
    required property var topPanel
    required property var bottomPanel

    item: mask.sidebar
    Region {
        intersection: Intersection.Combine
        x: mask.rightPanel.x
        y: mask.rightPanel.y
        width: mask.rightPanel.width
        height: Math.round(mask.rightPanel.height)
        topLeftRadius: mask.rightPanel.radius
        bottomLeftRadius: mask.rightPanel.radius
    }
    Region {
        intersection: Intersection.Combine
        x: mask.sidebar.width + Math.round(mask.bottomPanel.x)
        y: Math.round(mask.bottomPanel.y)
        width: Math.round(mask.bottomPanel.width)
        height: Math.round(mask.bottomPanel.height)
        topLeftRadius: mask.bottomPanel.corner
        topRightRadius: mask.bottomPanel.corner
    }
    Region {
        intersection: Intersection.Combine
        x: mask.sidebar.width
        y: mask.leftPanel.y
        width: Math.round(mask.leftPanel.width)
        height: mask.leftPanel.height
        topRightRadius: mask.leftPanel.radius
        bottomRightRadius: mask.leftPanel.radius
    }
    Region {
        intersection: Intersection.Combine
        x: mask.sidebar.width + Math.round(mask.topPanel.x)
        width: mask.topPanel.width
        height: mask.topPanel.height
        bottomLeftRadius: mask.topPanel.corner
        bottomRightRadius: mask.topPanel.corner
    }
}
