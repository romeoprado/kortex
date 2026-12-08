import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import qs.services
import qs.widgets

// Painel Rápido: o que mais se liga e desliga, num lugar só (Wi-Fi, Bluetooth, Não Perturbe, luz
// noturna, Manter Acordado, microfone), o volume e o brilho, o modo de energia e as próximas
// tarefas. Os painéis de cada indicador continuam onde estão: a seta de um bloco (ou o clique
// direito nele) abre o painel completo.
//   Clique: abre · Clique direito: Tarefas
//   qs -c kortex ipc call quick toggle
// Um número ao lado do ícone conta os lembretes de tarefas que já venceram.
BarButton {
    id: root
    required property string screenName

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? true
    readonly property bool micMuted: source?.audio?.muted ?? true
    readonly property var nextTasks: Tasks.pending.slice()
        .sort((a, b) => (a.remindAt || Infinity) - (b.remindAt || Infinity) || (b.created || 0) - (a.created || 0))
        .slice(0, 3)

    icon: Icons.quick
    label: Tasks.overdueCount > 0 ? String(Tasks.overdueCount) : ""
    color: Tasks.overdueCount > 0 ? Theme.accent : Theme.fg
    active: popup.visible

    onClicked: mouse => {
        if (mouse.button === Qt.RightButton) Popups.toggleTasks()
        else Popups.toggle("quick", screenName)
    }

    PwObjectTracker { objects: [root.sink, root.source] }

    BarPopup {
        id: popup
        target: root
        popupId: "quick"
        screenName: root.screenName
        panelWidth: 460

        PopupTitle {
            text: "Painel Rápido"
            icon: Icons.quick

            PlainButton {
                icon: Icons.cog
                implicitWidth: 34
                onClicked: Popups.openSettings()
            }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 8
            rowSpacing: 8

            QuickTile {
                visible: Network.hasWifi
                icon: Icons.wifi
                text: "Wi-Fi"
                on: Network.wifiEnabled
                subtitle: !Network.wifiEnabled ? "Desligado" : Network.active ? Network.active.ssid : "Desconectado"
                detailed: true
                onToggled: Network.setWifi(!Network.wifiEnabled)
                onDetails: Popups.toggle("network", root.screenName)
            }

            QuickTile {
                visible: root.adapter !== null
                icon: Icons.bluetooth
                text: "Bluetooth"
                on: root.adapter?.enabled ?? false
                subtitle: {
                    if (!on) return "Desligado"
                    const names = root.adapter.devices.values.filter(d => d.connected).map(d => d.name)
                    return names.length > 0 ? names.join(", ") : "Ligado"
                }
                detailed: true
                onToggled: if (root.adapter) root.adapter.enabled = !root.adapter.enabled
                onDetails: Popups.toggle("bluetooth", root.screenName)
            }

            QuickTile {
                icon: Settings.data.dnd ? Icons.bellOff : Icons.bell
                text: "Não Perturbe"
                on: Settings.data.dnd
                subtitle: on ? "Só avisos urgentes" : "Desligado"
                detailed: true
                onToggled: Settings.data.dnd = !Settings.data.dnd
                onDetails: Popups.toggle("notifications", root.screenName)
            }

            QuickTile {
                icon: Icons.nightLight
                text: "Luz noturna"
                on: Settings.data.nightLight
                subtitle: on ? Settings.data.nightLightTemp + " K" : "Desligada"
                detailed: true
                onToggled: Settings.data.nightLight = !Settings.data.nightLight
                onDetails: Popups.toggle("display", root.screenName)
            }

            QuickTile {
                icon: Icons.keepAwake
                text: "Manter acordado"
                on: KeepAwake.active
                subtitle: on ? "Sem bloqueio nem suspensão" : "Desligado"
                onToggled: KeepAwake.toggle()
            }

            QuickTile {
                visible: root.source !== null
                icon: root.micMuted ? Icons.micOff : Icons.mic
                text: "Microfone"
                on: !root.micMuted
                subtitle: root.micMuted ? "Mudo" : "Ligado"
                detailed: true
                onToggled: if (root.source?.audio) root.source.audio.muted = !root.source.audio.muted
                onDetails: Popups.toggle("audio", root.screenName)
            }
        }

        SliderBar {
            Layout.topMargin: 4
            icon: root.muted || root.volume <= 0 ? Icons.volMute : Icons.volHigh
            value: root.volume
            dimmed: root.muted
            onMoved: v => { if (root.sink?.audio) { root.sink.audio.muted = false; root.sink.audio.volume = v } }
            onIconClicked: if (root.sink?.audio) root.sink.audio.muted = !root.sink.audio.muted
        }

        SliderBar {
            visible: Brightness.available
            icon: Icons.sun
            value: Brightness.value
            onMoved: v => Brightness.setValue(Math.max(0.01, v))
        }

        Segmented {
            visible: Energy.profiles.length > 0
            Layout.fillWidth: true
            Layout.topMargin: 2
            current: Energy.profile
            model: Energy.profiles.map(p => ({ label: p.text, value: p.id }))
            onPicked: v => Energy.setProfile(v)
        }

        // ── Tarefas ──
        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 6
            spacing: 8

            Icon {
                text: Icons.tasks
                color: Theme.accent
                size: Theme.iconSize
            }
            Text {
                Layout.fillWidth: true
                text: Tasks.pendingCount === 0 ? "Tarefas" : "Tarefas · " + Tasks.pendingCount + (Tasks.pendingCount === 1 ? " pendente" : " pendentes")
                color: Theme.fgBright
                font.family: Theme.font
                font.pixelSize: Theme.textBody
                font.bold: true
            }
            PlainButton {
                icon: Icons.plus
                text: "Abrir"
                onClicked: Popups.toggleTasks()
            }
        }

        Repeater {
            model: root.nextTasks

            RowLayout {
                id: taskRow
                required property var modelData
                readonly property bool overdue: modelData.remindAt > 0 && modelData.remindAt <= Tasks.now
                Layout.fillWidth: true
                spacing: 8

                MouseArea {
                    implicitWidth: 22
                    implicitHeight: 22
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Tasks.toggle(taskRow.modelData.id)
                    Icon {
                        anchors.centerIn: parent
                        text: Icons.taskOpen
                        color: parent.containsMouse ? Theme.accent : Theme.fgDim
                        size: Theme.iconSize
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: taskRow.modelData.text
                    color: Theme.fg
                    font.family: Theme.font
                    font.pixelSize: Theme.textBody
                    elide: Text.ElideRight
                }

                Text {
                    visible: taskRow.modelData.remindAt > 0
                    text: Tasks.whenText(taskRow.modelData.remindAt)
                    color: taskRow.overdue ? Theme.red : Theme.fgDim
                    font.family: Theme.font
                    font.pixelSize: Theme.textSmall
                }
            }
        }
    }
}
