import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.services
import qs.widgets

// Sessão. O clique abre o painel com bloquear, suspender, sair, reiniciar, UEFI e desligar (os
// botões visíveis vêm de Settings.data.powerActions). Com Settings.data.powerConfirm, as ações
// destrutivas pedem um segundo clique em até 3 s.
BarButton {
    id: root
    required property string screenName
    property string confirming: ""

    icon: Icons.session
    active: popup.visible
    onClicked: Popups.toggle("power", screenName)

    // Todas as ações; Configurações escolhe quais aparecem e se as destrutivas pedem confirmação
    readonly property var allActions: [
        { id: "lock",     icon: Icons.lock,   text: "Bloquear",  destructive: false },
        { id: "suspend",  icon: Icons.moon,   text: "Suspender", destructive: false },
        { id: "logout",   icon: Icons.logout, text: "Sair",      destructive: true },
        { id: "reboot",   icon: Icons.reboot,   text: "Reiniciar", destructive: true },
        { id: "firmware", icon: Icons.firmware, text: "UEFI",      destructive: true },
        { id: "shutdown", icon: Icons.power,    text: "Desligar",  destructive: true }
    ]
    readonly property var actions: allActions
        .filter(a => Settings.powerActionEnabled(a.id))
        .map(a => Object.assign({ confirm: a.destructive && Settings.data.powerConfirm }, a))

    // Ação sob o mouse (id): o nome dela aparece numa etiqueta à direita do título
    property string hovered: ""
    readonly property string confirmText: "Confirmar?"
    // Etiqueta: o pedido de confirmação ou, senão, o nome da ação sob o mouse
    readonly property int tagIndex: actions.findIndex(a => a.id === (confirming !== "" ? confirming : hovered))
    readonly property string tagText: confirming !== "" ? confirmText : tagIndex >= 0 ? actions[tagIndex].text : ""
    FontMetrics { id: tagMetrics; font.family: Theme.font; font.pixelSize: Theme.textSmall }
    FontMetrics { id: tagBoldMetrics; font.family: Theme.font; font.pixelSize: Theme.textSmall; font.bold: true }
    FontMetrics { id: titleMetrics; font.family: Theme.titleFont; font.pixelSize: Theme.textTitle; font.weight: Theme.titleWeight }
    // Cabeçalho mais largo possível: ícone, "Sessão" e a maior etiqueta (nome de ação ou confirmação)
    readonly property real headerWidth: {
        void tagMetrics.font   // refaz a conta quando a fonte muda
        void tagBoldMetrics.font
        void titleMetrics.font
        const tag = Math.max(tagBoldMetrics.advanceWidth(confirmText), ...actions.map(a => tagMetrics.advanceWidth(a.text))) + 20
        return Theme.iconSize + 8 + 10 + titleMetrics.advanceWidth("Sessão") + 8 + tag
    }

    function run(a) {
        if (a.confirm && confirming !== a.id) {
            confirming = a.id
            resetConfirm.restart()
            return
        }
        confirming = ""
        Popups.close()
        switch (a.id) {
        case "lock": Settings.shell(Settings.data.lockCommand); break
        case "suspend": Quickshell.execDetached(["systemctl", "suspend"]); break
        case "logout": Hyprland.dispatch("hl.dsp.exit()"); break
        case "reboot": Quickshell.execDetached(["systemctl", "reboot"]); break
        case "firmware": Quickshell.execDetached(["systemctl", "reboot", "--firmware-setup"]); break
        case "shutdown": Quickshell.execDetached(["systemctl", "poweroff"]); break
        }
    }

    Timer {
        id: resetConfirm
        interval: 3000
        onTriggered: root.confirming = ""
    }

    BarPopup {
        id: popup
        target: root
        popupId: "power"
        screenName: root.screenName
        // Justo ao conteúdo: a linha de botões ou, se for mais largo, o cabeçalho com a maior etiqueta
        panelWidth: Math.ceil(Math.max(root.actions.length * 52 - 8, root.headerWidth, 200)) + padding * 2
        onWantedChanged: root.confirming = ""

        PopupTitle {
            text: "Sessão"
            icon: Icons.session

            // Etiqueta à direita do título: o nome da ação sob o mouse ou, em vermelho, a confirmação.
            // Guarda o último texto para sumir inteira (sem encolher antes de apagar).
            Rectangle {
                id: tag
                readonly property bool asking: root.confirming !== ""
                property string shown: ""
                implicitWidth: tagLabel.implicitWidth + 20
                implicitHeight: tagLabel.implicitHeight + 6
                radius: height / 2
                color: asking ? Theme.red : Theme.bgAlt
                opacity: root.tagText !== "" ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Motion.ms(120) } }
                Behavior on color { ColorAnimation { duration: Motion.ms(120) } }
                Connections {
                    target: root
                    function onTagTextChanged() { if (root.tagText !== "") tag.shown = root.tagText }
                }

                Text {
                    id: tagLabel
                    anchors.centerIn: parent
                    text: tag.shown
                    color: tag.asking ? Theme.redText : Theme.fg
                    font.family: Theme.font
                    font.pixelSize: Theme.textSmall
                    font.bold: tag.asking
                }
            }
        }

        Text {
            visible: root.actions.length === 0
            Layout.fillWidth: true
            Layout.topMargin: 4
            Layout.bottomMargin: 4
            horizontalAlignment: Text.AlignHCenter
            text: "Nenhuma ação habilitada. Escolha em Configurações › Sessão."
            color: Theme.fgDim
            font.family: Theme.font
            font.pixelSize: Theme.textBody
        }

        // Um botão só com ícone por ação; o nome aparece na etiqueta do cabeçalho
        RowLayout {
            visible: root.actions.length > 0
            Layout.fillWidth: true
            spacing: 8

            Repeater {
                model: root.actions

                TileButton {
                    required property var modelData

                    icon: modelData.icon
                    danger: modelData.destructive
                    asking: root.confirming === modelData.id
                    countdown: resetConfirm.interval
                    onClicked: root.run(modelData)
                    onContainsMouseChanged: {
                        if (containsMouse) root.hovered = modelData.id
                        else if (root.hovered === modelData.id) root.hovered = ""
                    }
                }
            }
        }
    }
}
