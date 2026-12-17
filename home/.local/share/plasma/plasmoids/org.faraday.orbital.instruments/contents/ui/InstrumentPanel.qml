pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: panel
    property var reading: ({})
    property real cpuPercent: -1
    property bool stale: true
    implicitWidth: 352
    implicitHeight: 462
    color: "#f00e1419"
    border.color: "#2a343e"
    border.width: 1
    radius: 12
    function value(number, suffix) { return typeof number === "number" && Number.isFinite(number) ? Math.round(number) + suffix : "—"; }
    function percent(number) { return !panel.stale && typeof number === "number" ? number : -1; }
    
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 10
        RowLayout {
            Layout.fillWidth: true
            Text { text: "NOMAD"; color: "#e6b169"; font.family: "Inter"; font.pixelSize: 26; font.letterSpacing: 3; Layout.fillWidth: true }
            Text { text: "SYS / 01"; color: "#94a1aa"; font.family: "Inter"; font.pixelSize: 13 }
        }
        Text { text: "ONBOARD INSTRUMENTS"; color: "#94a1aa"; font.family: "Inter"; font.pixelSize: 13; font.letterSpacing: 1 }
        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#2a343e" }
        Gauge {
            Layout.fillWidth: true
            label: "CPU"
            value: panel.stale || panel.cpuPercent < 0 ? "—" : panel.value(panel.cpuPercent, "%")
            percent: panel.stale ? -1 : panel.cpuPercent
            caption: "PROCESSOR LOAD"
            ink: panel.cpuPercent >= 85 ? "#d18672" : "#e6b169"
        }
        Gauge {
            Layout.fillWidth: true
            label: "MEMORY"
            value: panel.stale ? "—" : panel.value(panel.reading.memory?.percent, "%")
            percent: panel.percent(panel.reading.memory?.percent)
            caption: panel.stale || !panel.reading.memory ? "WAITING FOR TELEMETRY" : panel.reading.memory.used_gib + " / " + panel.reading.memory.total_gib + " GiB USED"
        }
        Gauge {
            Layout.fillWidth: true
            label: "CPU TEMP"
            value: panel.stale ? "—" : panel.value(panel.reading.temperature, "°C")
            percent: panel.percent(panel.reading.temperature)
            caption: "SCALE 0–100°C · CPU SENSORS"
            ink: panel.reading.temperature >= 85 ? "#d18672" : "#9aaf9a"
        }
        Gauge {
            Layout.fillWidth: true
            label: "BATTERY"
            value: panel.stale ? "—" : panel.value(panel.reading.battery?.percent, "%")
            percent: panel.percent(panel.reading.battery?.percent)
            caption: panel.stale || !panel.reading.battery ? "NO BATTERY DATA" : panel.reading.battery.status.toUpperCase()
            ink: panel.reading.battery?.percent <= 15 ? "#d18672" : "#9aaf9a"
        }
        Gauge {
            Layout.fillWidth: true
            label: "STORAGE /"
            value: panel.stale ? "—" : panel.value(panel.reading.disk?.percent, "%")
            percent: panel.percent(panel.reading.disk?.percent)
            caption: panel.stale || !panel.reading.disk ? "NO STORAGE DATA" : panel.reading.disk.free_gib + " GiB AVAILABLE · ROOT FILESYSTEM"
            ink: panel.reading.disk?.percent >= 90 ? "#d18672" : "#9aaf9a"
        }
        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#2a343e" }
        RowLayout {
            Layout.fillWidth: true
            Rectangle { implicitWidth: 5; implicitHeight: 5; color: panel.stale ? "#94a1aa" : "#9aaf9a" }
            Text { text: panel.stale ? "AWAITING TELEMETRY" : "LOCAL TELEMETRY / 3 SEC"; color: "#94a1aa"; font.family: "Inter"; font.pixelSize: 12; Layout.fillWidth: true }
        }
    }
}
