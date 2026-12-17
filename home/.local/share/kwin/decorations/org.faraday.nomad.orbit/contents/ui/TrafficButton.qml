/* SPDX-License-Identifier: GPL-2.0-or-later */
/* NOMAD Constellation traffic-light button: a 12px livery-coloured dot whose
 * glyph appears on hover. Drop-in for OrbitalButton for close/minimize/maximize;
 * bind showGlyph to a shared group-hover flag for the macOS "all three" reveal. */
import QtQuick
import org.kde.kwin.decoration

DecorationButton {
    id: control
    property bool showGlyph: control.hovered
    readonly property bool isClose: buttonType === DecorationOptions.DecorationButtonClose
    readonly property bool isMinimize: buttonType === DecorationOptions.DecorationButtonMinimize
    readonly property color tone: isClose ? "#d18672" : isMinimize ? "#e6b169" : "#6f8fa8"
    width: 20
    height: 22

    Rectangle {
        id: dot
        anchors.centerIn: parent
        width: 12
        height: 12
        radius: 6
        color: decoration.client.active || control.hovered ? control.tone : "#3a444c"
        border.width: 1
        border.color: Qt.darker(color, 1.25)
        opacity: control.pressed ? 0.75 : 1

        Item {
            id: glyph
            anchors.centerIn: parent
            width: 7
            height: 7
            visible: control.showGlyph
            readonly property color ink: "#0e1419"
            // minus: minimize; plus: maximize/restore; cross: close
            Rectangle { anchors.centerIn: parent; width: 7; height: 1.4; radius: 0.7; color: glyph.ink; opacity: 0.8
                        rotation: control.isClose ? 45 : 0 }
            Rectangle { anchors.centerIn: parent; width: 7; height: 1.4; radius: 0.7; color: glyph.ink; opacity: 0.8
                        rotation: control.isClose ? -45 : 90; visible: !control.isMinimize }
        }
    }
}
