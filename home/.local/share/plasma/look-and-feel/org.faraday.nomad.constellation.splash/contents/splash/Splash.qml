pragma ComponentBehavior: Bound
import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    id: root
    color: "#0e1419"
    property int stage: 0
    readonly property int steps: Math.max(0, Math.min(6, stage))
    readonly property real scaleUnit: Math.max(0.65, Math.min(width / 1600, height / 900))
    readonly property bool motion: Kirigami.Units.longDuration > 1
    property real pulse: 1

    Image {
        anchors.fill: parent
        source: "images/orbital-wallpaper.png"
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
    }

    SequentialAnimation on pulse {
        running: root.motion && root.stage < 6
        loops: Animation.Infinite
        NumberAnimation { from: 0.4; to: 1; duration: 750; easing.type: Easing.InOutSine }
        NumberAnimation { from: 1; to: 0.4; duration: 750; easing.type: Easing.InOutSine }
    }

    Column {
        id: startupPanel
        x: Math.round(root.width * 0.12)
        y: Math.round(root.height * 0.45 - height / 2)
        width: Math.round(320 * root.scaleUnit)
        spacing: Math.round(10 * root.scaleUnit)

        NumberAnimation on opacity {
            running: root.motion
            from: 0
            to: 1
            duration: 220
            easing.type: Easing.OutCubic
        }

        Image {
            width: Math.round(80 * root.scaleUnit)
            height: width
            source: "images/nomad-emblem.svg"
            sourceSize: Qt.size(width, height)
            fillMode: Image.PreserveAspectFit
        }
        Item { width: 1; height: Math.round(5 * root.scaleUnit) }
        Text {
            text: "NOMAD"
            color: "#dce0d4"
            font.family: "Adwaita Sans"
            font.pixelSize: Math.round(48 * root.scaleUnit)
            font.letterSpacing: 5 * root.scaleUnit
        }
        Text {
            text: "ORBITAL SYSTEMS"
            color: "#94a1aa"
            font.family: "Adwaita Sans"
            font.pixelSize: Math.max(12, Math.round(14 * root.scaleUnit))
            font.letterSpacing: 3 * root.scaleUnit
        }
        Item { width: 1; height: Math.round(16 * root.scaleUnit) }
        Row {
            id: progress
            width: Math.round(248 * root.scaleUnit)
            spacing: Math.round(6 * root.scaleUnit)
            Repeater {
                model: 6
                Rectangle {
                    id: segment
                    required property int index
                    width: (progress.width - 5 * progress.spacing) / 6
                    height: Math.max(2, Math.round(3 * root.scaleUnit))
                    color: index < root.steps ? "#a4bdc4" : "#2a343e"
                    Rectangle {
                        anchors.fill: parent
                        color: "#e6b169"
                        opacity: segment.index === root.steps ? root.pulse : 0
                    }
                }
            }
        }
        Text {
            text: root.stage >= 6 ? "Desktop ready" : "Starting desktop…"
            color: "#94a1aa"
            font.family: "Adwaita Sans"
            font.pixelSize: Math.max(12, Math.round(14 * root.scaleUnit))
        }
    }
}
