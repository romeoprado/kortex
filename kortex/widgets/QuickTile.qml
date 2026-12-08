import QtQuick
import QtQuick.Layouts
import qs.services

// Bloco de liga/desliga do Painel Rápido: ícone, nome e estado. Ligado, fica no acento (como o
// bloco marcado do TileButton). O clique alterna; com `detailed`, a seta à direita (ou o clique
// direito no bloco) abre o painel completo daquilo (rede, Bluetooth...). Use onToggled e onDetails.
MouseArea {
    id: root

    property string icon: ""
    property string text: ""
    property string subtitle: ""
    property bool on: false
    property bool detailed: false
    signal toggled()     // clique esquerdo (ou Espaço/Enter)
    signal details()     // seta à direita ou clique direito

    readonly property color hoverFill: Qt.tint(Theme.bgAlt, Qt.alpha(Theme.accent, 0.18))
    readonly property color tone: on ? Theme.accentText : containsMouse ? Theme.accent : Theme.fg

    Layout.fillWidth: true
    implicitHeight: 54
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    scale: pressed ? 0.97 : 1
    Behavior on scale { NumberAnimation { duration: Motion.ms(90); easing.type: Easing.OutCubic } }
    onClicked: mouse => {
        if (mouse.button === Qt.RightButton) { if (detailed) root.details() }
        else root.toggled()
    }

    activeFocusOnTab: enabled && visible
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            root.toggled()
            event.accepted = true
        }
    }
    Accessible.role: Accessible.CheckBox
    Accessible.name: root.text
    Accessible.checked: root.on

    FocusRing { baseRadius: Theme.radius }

    GradientBorder {
        anchors.fill: parent
        radius: Theme.radius
        borderWidth: 1
        fill: root.on ? Theme.accent : root.containsMouse ? root.hoverFill : Theme.bgAlt
        color: root.on ? Theme.accent : root.containsMouse ? Theme.accent : "transparent"
        Behavior on fill { ColorAnimation { duration: Motion.ms(120) } }
        Behavior on color { ColorAnimation { duration: Motion.ms(120) } }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: root.detailed ? 4 : 12
        spacing: 10

        Icon {
            text: root.icon
            color: root.tone
            size: Theme.iconSize + 4
            filled: root.on
            Behavior on color { ColorAnimation { duration: Motion.ms(120) } }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            Text {
                Layout.fillWidth: true
                text: root.text
                color: root.tone
                font.family: Theme.font
                font.pixelSize: Theme.textBody
                font.bold: root.on
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                visible: root.subtitle !== ""
                text: root.subtitle
                color: root.on ? root.tone : Theme.fgDim
                opacity: root.on ? 0.85 : 1
                font.family: Theme.font
                font.pixelSize: Theme.textSmall
                elide: Text.ElideRight
            }
        }

        // abre o painel completo
        MouseArea {
            visible: root.detailed
            Layout.fillHeight: true
            implicitWidth: 28
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.details()

            Icon {
                anchors.centerIn: parent
                text: Icons.right
                color: parent.containsMouse ? (root.on ? Theme.accentText : Theme.accent) : root.tone
                size: Theme.iconSize
            }
        }
    }
}
