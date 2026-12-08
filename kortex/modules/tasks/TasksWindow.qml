import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.widgets

// Tarefas: lista com lembretes (ver services/Tasks.qml). Janela com teclado, como as outras que
// têm campo de texto. Abre pelo Painel Rápido da barra ou por
//   qs -c kortex ipc call tasks toggle
//   Enter adiciona · Esc fecha
// Lembrete no próprio texto, depois de "@": @15:30, @20m, @2h, @amanhã 9h. Ou pelo despertador
// de cada tarefa, com atalhos (15 min, 1 h, 3 h, 18:00, amanhã 9:00).
LazyLoader {
    active: Popups.tasksOpen

    OverlayPanel {
        id: win

        layerNamespace: "kortex-tasks"
        panelWidth: 540
        panelHeight: frame.implicitHeight
        onDismissed: close()

        function close() { Popups.tasksOpen = false }

        // abertas primeiro (as com lembrete mais cedo no topo), depois as concluídas
        readonly property var ordered: Tasks.items.slice().sort((a, b) => {
            if (a.done !== b.done) return a.done ? 1 : -1
            const ra = a.remindAt || Infinity, rb = b.remindAt || Infinity
            if (ra !== rb) return ra - rb
            return (b.created || 0) - (a.created || 0)
        })
        readonly property int doneCount: Tasks.items.length - Tasks.pendingCount
        property string editingReminder: ""   // id da tarefa com os atalhos de lembrete abertos

        Component.onCompleted: field.focusInput()

        GradientFrame {
            id: frame
            width: win.panelWidth
            implicitHeight: column.implicitHeight + 40
            radius: Theme.radius
            focus: true
            Keys.onEscapePressed: win.close()

            ColumnLayout {
                id: column
                x: 20
                y: 20
                width: parent.width - 40
                spacing: 12

                PopupTitle {
                    icon: Icons.tasks
                    text: "Tarefas"
                    subtitle: Tasks.pendingCount === 0 ? "Nada pendente"
                        : Tasks.pendingCount === 1 ? "1 pendente" : Tasks.pendingCount + " pendentes"

                    PlainButton {
                        icon: Icons.close
                        implicitWidth: 34
                        onClicked: win.close()
                    }
                }

                Field {
                    id: field
                    icon: Icons.plus
                    placeholder: "Nova tarefa (Enter adiciona)"
                    onAccepted: {
                        if (text.trim() === "") return
                        Tasks.add(text)
                        text = ""
                    }
                }

                // o que o "@" vai entender, enquanto se digita
                Text {
                    Layout.fillWidth: true
                    readonly property var parsed: Tasks.parse(field.text)
                    text: parsed.remindAt > 0 ? "Lembrete: " + Tasks.whenText(parsed.remindAt)
                        : "Lembrete no fim do texto: @15:30, @20m, @2h ou @amanhã 9h."
                    color: parsed.remindAt > 0 ? Theme.accent : Theme.fgDim
                    font.family: Theme.font
                    font.pixelSize: Theme.textSmall
                    wrapMode: Text.Wrap
                }

                Text {
                    visible: Tasks.items.length === 0
                    Layout.fillWidth: true
                    Layout.topMargin: 10
                    Layout.bottomMargin: 10
                    horizontalAlignment: Text.AlignHCenter
                    text: "Nenhuma tarefa."
                    color: Theme.fgDim
                    font.family: Theme.font
                    font.pixelSize: Theme.textBody
                }

                ListView {
                    id: list
                    visible: Tasks.items.length > 0
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.min(contentHeight, 380)
                    clip: true
                    spacing: 2
                    boundsBehavior: Flickable.StopAtBounds
                    model: win.ordered

                    delegate: Item {
                        id: row
                        required property var modelData
                        readonly property bool overdue: !modelData.done && modelData.remindAt > 0 && modelData.remindAt <= Tasks.now
                        readonly property bool editing: win.editingReminder === modelData.id
                        width: list.width
                        implicitHeight: rowCol.implicitHeight + 12

                        Rectangle {
                            anchors.fill: parent
                            radius: Theme.radiusSmall
                            color: hover.hovered || row.editing ? Theme.bgAlt : "transparent"
                        }
                        HoverHandler { id: hover }

                        ColumnLayout {
                            id: rowCol
                            x: 8
                            y: 6
                            width: parent.width - 16
                            spacing: 6

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                // concluir / reabrir
                                MouseArea {
                                    implicitWidth: 24
                                    implicitHeight: 24
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Tasks.toggle(row.modelData.id)
                                    Icon {
                                        anchors.centerIn: parent
                                        text: row.modelData.done ? Icons.taskDone : Icons.taskOpen
                                        filled: row.modelData.done
                                        color: row.modelData.done ? Theme.accent : (parent.containsMouse ? Theme.accent : Theme.fgDim)
                                        size: Theme.iconSize + 2
                                    }
                                    hoverEnabled: true
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2

                                    Text {
                                        Layout.fillWidth: true
                                        text: row.modelData.text
                                        color: row.modelData.done ? Theme.fgDim : Theme.fgBright
                                        font.family: Theme.font
                                        font.pixelSize: Theme.textBody
                                        font.strikeout: row.modelData.done
                                        wrapMode: Text.Wrap
                                    }

                                    RowLayout {
                                        visible: row.modelData.remindAt > 0
                                        spacing: 4
                                        Icon {
                                            text: Icons.alarm
                                            size: Theme.textSmall + 2
                                            color: row.overdue ? Theme.red : Theme.fgDim
                                        }
                                        Text {
                                            text: (row.overdue ? "Atrasada · " : "") + Tasks.whenText(row.modelData.remindAt)
                                            color: row.overdue ? Theme.red : Theme.fgDim
                                            font.family: Theme.font
                                            font.pixelSize: Theme.textSmall
                                        }
                                    }
                                }

                                PlainButton {
                                    visible: !row.modelData.done
                                    icon: Icons.alarm
                                    highlighted: row.editing
                                    implicitWidth: 34
                                    onClicked: win.editingReminder = row.editing ? "" : row.modelData.id
                                }

                                PlainButton {
                                    icon: Icons.trash
                                    danger: true
                                    implicitWidth: 34
                                    onClicked: Tasks.remove(row.modelData.id)
                                }
                            }

                            // atalhos de lembrete
                            Chips {
                                visible: row.editing
                                Layout.leftMargin: 34
                                model: [
                                    { label: "15 min", value: "15m" },
                                    { label: "1 h", value: "1h" },
                                    { label: "3 h", value: "3h" },
                                    { label: "Hoje 18:00", value: "evening" },
                                    { label: "Amanhã 9:00", value: "tomorrow" },
                                    { label: "Sem lembrete", value: "none" }
                                ]
                                onPicked: v => {
                                    Tasks.setReminder(row.modelData.id, v === "none" ? 0 : Tasks.preset(v))
                                    win.editingReminder = ""
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    PlainButton {
                        icon: Icons.trash
                        text: win.doneCount > 0 ? "Limpar concluídas (" + win.doneCount + ")" : "Limpar concluídas"
                        enabled: win.doneCount > 0
                        onClicked: Tasks.clearDone()
                    }

                    Item { Layout.fillWidth: true }

                    PlainButton {
                        text: "Fechar (Esc)"
                        onClicked: win.close()
                    }
                }
            }
        }
    }
}
