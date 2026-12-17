pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: gauge
    property string label: ""
    property string value: "—"
    property string caption: ""
    property real percent: -1
    property color ink: "#9aaf9a"
    spacing: 5
    RowLayout {
        Layout.fillWidth: true
        Text { text: gauge.label; color: "#94a1aa"; font.family: "Inter"; font.pixelSize: 16; Layout.fillWidth: true }
        Text { text: gauge.value; color: "#dce0d4"; font.family: "Inter"; font.pixelSize: 22 }
    }
    Row {
        Layout.fillWidth: true
        spacing: 3
        Repeater {
            model: 32
            Rectangle {
                required property int index
                width: Math.max(1, (gauge.width - 31 * 3) / 32)
                height: 5
                color: gauge.percent >= 0 && index < Math.round(Math.min(100, gauge.percent) / 100 * 32) ? gauge.ink : "#2c3b3d"
            }
        }
    }
    Text {
        text: gauge.caption
        color: "#94a1aa"
        font.family: "Inter"
        font.pixelSize: 13
        Layout.fillWidth: true
        elide: Text.ElideRight
    }
}
