import QtQuick
import QtQuick.Layouts
import qs.services

// Linha de configuração: título à esquerda, o controle (declarado dentro) à direita.
RowLayout {
    id: root

    property string title: ""
    property bool dimmed: false
    property string keywords: ""   // termos extras para a busca das Configurações (sinônimos)
    default property alias control: slot.data

    // lido pela busca das Configurações (modules/settings/KortexSettings.qml)
    readonly property string searchTitle: title
    readonly property string searchText: keywords

    Layout.fillWidth: true
    Layout.minimumHeight: 38
    spacing: 16
    opacity: dimmed ? 0.5 : 1

    Text {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter
        text: root.title
        color: Theme.fg
        font.family: Theme.font
        font.pixelSize: Theme.textBody
        elide: Text.ElideRight
    }

    RowLayout {
        id: slot
        Layout.alignment: Qt.AlignVCenter
        spacing: 8
    }
}
