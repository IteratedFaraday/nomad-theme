pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root
    property var reading: ({})
    property var previousCpu: null
    property double previousTime: 0
    property real cpuPercent: -1
    property double lastUpdate: 0
    property double clockNow: Date.now()
    property bool loggedReady: false
    readonly property bool stale: clockNow - lastUpdate > 15000
    Plasmoid.title: "NOMAD Instruments"
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    toolTipMainText: "NOMAD / ONBOARD INSTRUMENTS"
    toolTipSubText: "Local CPU, memory, CPU temperature, battery and root filesystem usage."
    Timer { interval: 2000; running: true; repeat: true; onTriggered: root.clockNow = Date.now() }
    Plasma5Support.DataSource {
        engine: "executable"
        connectedSources: ["/usr/bin/python @HOME@/.local/share/orbital-console/instrument_status.py"]
        interval: 3000
        onNewData: function(sourceName, data) {
            if (data["exit code"] !== 0) return;
            try {
                const next = JSON.parse(data.stdout);
                if (!next.checked) return;
                if (next.cpu && root.previousCpu && next.checked - root.previousTime < 15) {
                    const total = next.cpu.total - root.previousCpu.total;
                    const busy = next.cpu.busy - root.previousCpu.busy;
                    root.cpuPercent = total > 0 && busy >= 0 && busy <= total ? busy / total * 100 : -1;
                } else root.cpuPercent = -1;
                root.previousCpu = next.cpu;
                root.previousTime = next.checked;
                root.reading = next;
                root.lastUpdate = next.checked * 1000;
                root.clockNow = Date.now();
                if (!root.loggedReady && root.cpuPercent >= 0) {
                    console.info("NOMAD Instruments: live CPU, memory, thermal, power and storage telemetry ready");
                    root.loggedReady = true;
                }
            } catch (e) { console.warn("NOMAD Instruments: telemetry unavailable"); }
        }
    }
    fullRepresentation: InstrumentPanel {
        reading: root.reading
        cpuPercent: root.cpuPercent
        stale: root.stale
        Layout.minimumWidth: 310
        Layout.minimumHeight: 450
        Layout.preferredWidth: 352
        Layout.preferredHeight: 462
    }
}
