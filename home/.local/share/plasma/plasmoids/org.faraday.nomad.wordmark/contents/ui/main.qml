import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
PlasmoidItem {
    Plasmoid.title: "NOMAD"
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    fullRepresentation: Item {
        implicitWidth: 88; implicitHeight: 26
        Layout.minimumWidth: 88; Layout.preferredWidth: 88; Layout.maximumWidth: 88
        Text { anchors.centerIn: parent; text: "NOMAD"; color: "#dce0d4"; font.family: "Inter"; font.pixelSize: 12; font.weight: Font.Medium; font.letterSpacing: 2 }
    }
}
