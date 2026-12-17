/*
 * Visual opacity transitions adapted from KDE's WallpaperFader.qml.
 * SPDX-FileCopyrightText: 2014 Aleix Pol Gonzalez <aleixpol@blue-systems.com>
 * SPDX-License-Identifier: LGPL-2.0-or-later
 */
import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: fader
    property Item clock
    property Item mainStack
    property Item footer
    property Item source
    property bool alwaysShowClock: false
    states: [
        State {
            name: "on"
            PropertyChanges { target: fader.mainStack; opacity: 1 }
            PropertyChanges { target: fader.footer; opacity: 1 }
            PropertyChanges { target: fader.clock; opacity: 1 }
            PropertyChanges { target: fader.clock.shadow; opacity: 0 }
        },
        State {
            name: "off"
            PropertyChanges { target: fader.mainStack; opacity: 0 }
            PropertyChanges { target: fader.footer; opacity: 0 }
            PropertyChanges { target: fader.clock; opacity: fader.alwaysShowClock ? 1 : 0 }
            PropertyChanges { target: fader.clock.shadow; opacity: fader.alwaysShowClock ? 1 : 0 }
        }
    ]
    transitions: Transition {
        NumberAnimation {
            targets: [fader.mainStack, fader.footer, fader.clock]
            property: "opacity"
            duration: Kirigami.Units.veryLongDuration
            easing.type: Easing.InOutQuad
        }
    }
}
