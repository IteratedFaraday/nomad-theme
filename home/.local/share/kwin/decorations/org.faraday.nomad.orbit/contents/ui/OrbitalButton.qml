/* SPDX-License-Identifier: GPL-2.0-or-later */
import QtQuick
import org.kde.kwin.decoration
import org.kde.kirigami as Kirigami

DecorationButton {
    id: control
    property string glyph
    width: 22
    height: 22
    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: 6
        color: control.pressed ? "#38434e" : control.hovered ? (control.buttonType === DecorationOptions.DecorationButtonClose ? "#76514a" : "#293540") : control.toggled ? "#303d48" : "transparent"
    }
    Kirigami.Icon {
        anchors.centerIn: parent
        width: 14
        height: 14
        source: control.glyph
        color: control.hovered ? "#e6b169" : decoration.client.active ? "#dce0d4" : "#94a1aa"
        isMask: true
    }
}
