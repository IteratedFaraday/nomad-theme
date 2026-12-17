/*
 * Based on KDE's native QML decoration components.
 * SPDX-FileCopyrightText: 2012 Martin Gräßlin <mgraesslin@kde.org>
 * SPDX-License-Identifier: GPL-2.0-or-later
 */
import QtQuick
import org.kde.kwin.decoration

Decoration {
    id: root
    alpha: true
    readonly property int buttonSize: 22
    // Hovering any traffic light reveals all three glyphs, as on macOS.
    property int trafficHovered: 0
    readonly property color titleBarColor: decoration.client.active ? "#161d24" : "#161d24"
    readonly property color edgeColor: decoration.client.active ? "#3a4652" : "#2a343e"
    DecorationOptions { id: options; deco: decoration }
    Rectangle {
        anchors.fill: parent
        color: root.titleBarColor
        topLeftRadius: decoration.client.maximized ? 0 : 10
        topRightRadius: decoration.client.maximized ? 0 : 10
        border.width: decoration.client.maximized ? 0 : 1
        border.color: root.edgeColor
    }
    Item {
        id: titleRow
        x: decoration.client.maximized ? 0 : 1
        y: decoration.client.maximized ? 0 : 1
        width: parent.width - 2*x
        height: decoration.client.maximized ? 26 : 27
        ButtonGroup {
            id: leftButtons
            height: root.buttonSize
            anchors.left: parent.left
            anchors.leftMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0
            explicitSpacer: root.buttonSize
            buttons: options.titleButtonsLeft
            menuButton: menuComponent; appMenuButton: appMenuComponent
            minimizeButton: minimizeComponent; maximizeButton: maximizeComponent
            closeButton: closeComponent; keepAboveButton: aboveComponent
            keepBelowButton: belowComponent; helpButton: helpComponent
            shadeButton: shadeComponent; allDesktopsButton: stickyComponent
        }
        Text {
            // Centred on the whole title bar, but never under the buttons.
            readonly property real minX: leftButtons.x + leftButtons.width + 9
            readonly property real maxRight: rightButtons.x - 9
            x: Math.max(minX, (parent.width - implicitWidth) / 2)
            width: Math.max(0, Math.min(implicitWidth, maxRight - x))
            anchors.verticalCenter: parent.verticalCenter
            text: decoration.client.caption
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: decoration.client.active ? "#dce0d4" : "#94a1aa"
            font.family: "Inter"
            font.pointSize: 9
            font.weight: Font.Medium
        }
        ButtonGroup {
            id: rightButtons
            height: root.buttonSize
            anchors.right: parent.right
            anchors.rightMargin: 3
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            explicitSpacer: root.buttonSize
            buttons: options.titleButtonsRight
            menuButton: menuComponent; appMenuButton: appMenuComponent
            minimizeButton: minimizeComponent; maximizeButton: maximizeComponent
            closeButton: closeComponent; keepAboveButton: aboveComponent
            keepBelowButton: belowComponent; helpButton: helpComponent
            shadeButton: shadeComponent; allDesktopsButton: stickyComponent
        }
        Component.onCompleted: decoration.installTitleItem(titleRow)
    }
    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        y: decoration.client.maximized ? 25 : 27
        height: 1
        color: decoration.client.active ? "#2a343e" : "#2a343e"
    }
    Component { id: menuComponent; MenuButton { width: root.buttonSize; height: root.buttonSize } }
    Component { id: appMenuComponent; OrbitalButton { buttonType: DecorationOptions.DecorationButtonApplicationMenu; glyph: "application-menu" } }
    Component { id: closeComponent; TrafficButton { buttonType: DecorationOptions.DecorationButtonClose; showGlyph: root.trafficHovered > 0; onHoveredChanged: root.trafficHovered += hovered ? 1 : -1; Component.onDestruction: if (hovered) root.trafficHovered -= 1 } }
    Component { id: minimizeComponent; TrafficButton { buttonType: DecorationOptions.DecorationButtonMinimize; showGlyph: root.trafficHovered > 0; onHoveredChanged: root.trafficHovered += hovered ? 1 : -1; Component.onDestruction: if (hovered) root.trafficHovered -= 1 } }
    Component { id: maximizeComponent; TrafficButton { buttonType: DecorationOptions.DecorationButtonMaximizeRestore; showGlyph: root.trafficHovered > 0; onHoveredChanged: root.trafficHovered += hovered ? 1 : -1; Component.onDestruction: if (hovered) root.trafficHovered -= 1 } }
    Component { id: aboveComponent; OrbitalButton { buttonType: DecorationOptions.DecorationButtonKeepAbove; glyph: "window-keep-above" } }
    Component { id: belowComponent; OrbitalButton { buttonType: DecorationOptions.DecorationButtonKeepBelow; glyph: "window-keep-below" } }
    Component { id: helpComponent; OrbitalButton { buttonType: DecorationOptions.DecorationButtonQuickHelp; glyph: "help-contextual"; visible: decoration.client.providesContextHelp } }
    Component { id: shadeComponent; OrbitalButton { buttonType: DecorationOptions.DecorationButtonShade; glyph: decoration.client.shaded ? "window-unshade" : "window-shade" } }
    Component { id: stickyComponent; OrbitalButton { buttonType: DecorationOptions.DecorationButtonOnAllDesktops; glyph: "pin" } }
    Component.onCompleted: {
        borders.setBorders(1)
        borders.setTitle(28)
        maximizedBorders.setAllBorders(0)
        maximizedBorders.setTitle(26)
        extendedBorders.setAllBorders(7)
    }
}
