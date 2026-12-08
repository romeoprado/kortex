import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.widgets

// Configurações gerais do Kortex: aparência, animações, barra, mouse e touchpad, aplicativos padrão,
// sessão e outras opções. Abre pelo lançador (botão de engrenagem ou digitando "config") ou por
//   qs -c kortex ipc call settings toggle
// Vive numa janela com foco exclusivo, como as outras (popups da barra não recebem o teclado).
//   Esc fecha (com uma busca digitada, primeiro limpa a busca)
//   Ctrl+F ou / vai para a busca; ↑ ↓ escolhem o resultado e Enter abre
//   qs -c kortex ipc call settings search <texto>   abre já com a busca digitada
//
// Busca: percorre as linhas de todas as páginas (SettingRow, ToggleRow e SettingsSection expõem
// searchTitle/searchText), sem um índice escrito à mão, então uma opção nova já entra na busca.
// Acentos e maiúsculas não importam, e cada palavra digitada precisa aparecer em algum lugar.
LazyLoader {
    active: Popups.settingsOpen

    OverlayPanel {
        id: win

        layerNamespace: "kortex-settings"
        panelWidth: Math.min(940, (win.screen?.width ?? 1280) - 80)
        panelHeight: Math.min(680, (win.screen?.height ?? 800) - 100)
        onDismissed: close()

        // A ordem é a do StackLayout abaixo
        readonly property var pages: [
            { id: "appearance", icon: Icons.brush, text: "Aparência" },
            { id: "animations", icon: Icons.animation, text: "Animações" },
            { id: "bar", icon: Icons.bars, text: "Barra" },
            { id: "input", icon: Icons.mouse, text: "Mouse e Touchpad" },
            { id: "apps", icon: Icons.apps, text: "Aplicativos" },
            { id: "power", icon: Icons.session, text: "Sessão" },
            { id: "general", icon: Icons.sliders, text: "Geral" },
            { id: "about", icon: Icons.info, text: "Sobre" }
        ]
        readonly property int pageIndex: Math.max(0, pages.findIndex(p => p.id === Popups.settingsPage))

        function close() { Popups.settingsOpen = false }

        // busca pedida de fora (qs -c kortex ipc call settings search <texto>)
        Component.onCompleted: {
            if (Popups.settingsQuery === "") return
            searchField.text = Popups.settingsQuery
            Popups.settingsQuery = ""
            searchField.focusInput()
        }

        // ── Busca ──────────────────────────────────────────────────────
        property string query: ""
        readonly property bool searching: query.trim() !== ""
        property var results: []
        property int selected: 0

        // (calcula aqui: o `searching` acima ainda pode ter o valor antigo neste momento)
        onQueryChanged: {
            results = query.trim() !== "" ? search(query) : []
            selected = 0
        }

        // minúsculas e sem acentos ("Animações" → "animacoes")
        function norm(s) {
            let t = String(s || "").toLowerCase()
            try { t = t.normalize("NFD").replace(/[̀-ͯ]/g, "") } catch (e) {}
            return t
        }

        // linhas pesquisáveis dentro de `item` (não desce dentro de uma linha)
        function collect(item, out) {
            if (!item) return
            const kids = item.children
            for (let i = 0; i < kids.length; i++) {
                const c = kids[i]
                if (c.searchTitle !== undefined) {
                    if (c.searchTitle !== "") out.push(c)
                    continue
                }
                collect(c, out)
            }
        }

        function search(q) {
            const words = norm(q).split(/\s+/).filter(w => w !== "")
            const out = []
            for (let i = 0; i < pages.length; i++) {
                const p = pages[i]
                const pageItem = stack.children[i]
                const pageName = norm(p.text)
                // a própria página
                if (words.every(w => pageName.includes(w)))
                    out.push({ page: p.id, index: i, icon: p.icon, pageText: p.text, title: p.text,
                               item: null, score: 5 })
                const rows = []
                collect(pageItem ? pageItem.contentColumn : null, rows)
                let section = ""   // a seção em que a linha está (as linhas vêm na ordem da página)
                for (const row of rows) {
                    if (row.searchSection) section = row.searchTitle
                    const title = norm(row.searchTitle)
                    const rest = norm(row.searchText) + " " + pageName
                    if (!words.every(w => title.includes(w) || rest.includes(w))) continue
                    let score = 0
                    for (const w of words)
                        score += title.startsWith(w) ? 3 : title.includes(" " + w) ? 2.5 : title.includes(w) ? 2 : 0.5
                    if (row.searchSection) score -= 0.5
                    out.push({ page: p.id, index: i, icon: p.icon, item: row, score: score, title: row.searchTitle,
                               pageText: p.text + (section !== "" && !row.searchSection ? " › " + section : "") })
                }
            }
            out.sort((a, b) => b.score - a.score)
            return out.slice(0, 40)
        }

        function openResult(r) {
            if (!r) return
            searchField.text = ""
            Popups.settingsPage = r.page
            const pageItem = stack.children[r.index]
            if (r.item && pageItem && pageItem.highlight) pageItem.highlight(r.item)
            frame.forceActiveFocus()
        }

        GradientFrame {
            id: frame
            anchors.fill: parent
            radius: Theme.radius
            focus: true
            Keys.onEscapePressed: win.close()
            Keys.onPressed: event => {
                if ((event.key === Qt.Key_F && (event.modifiers & Qt.ControlModifier)) || event.key === Qt.Key_Slash) {
                    searchField.focusInput()
                    event.accepted = true
                }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 14

                PopupTitle {
                    icon: Icons.sliders
                    text: "Configurações do Kortex"

                    PlainButton {
                        icon: Icons.close
                        implicitWidth: 34
                        onClicked: win.close()
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 18

                    ColumnLayout {
                        Layout.preferredWidth: 200
                        Layout.maximumWidth: 200
                        Layout.fillHeight: true
                        spacing: 6

                        Field {
                            id: searchField
                            Layout.bottomMargin: 4
                            icon: Icons.search
                            placeholder: "Buscar  (Ctrl+F)"
                            onTextChanged: win.query = text
                            onAccepted: win.openResult(win.results[win.selected])
                            onKeyPressed: event => {
                                if (event.key === Qt.Key_Escape) {
                                    if (text !== "") text = ""
                                    else win.close()
                                    event.accepted = true
                                } else if (event.key === Qt.Key_Down && win.results.length > 0) {
                                    win.selected = Math.min(win.results.length - 1, win.selected + 1)
                                    event.accepted = true
                                } else if (event.key === Qt.Key_Up && win.results.length > 0) {
                                    win.selected = Math.max(0, win.selected - 1)
                                    event.accepted = true
                                }
                            }
                        }

                        Repeater {
                            model: win.pages.filter(p => p.id !== "about")

                            PlainButton {
                                required property var modelData
                                Layout.fillWidth: true
                                implicitHeight: 38
                                alignLeft: true
                                icon: modelData.icon
                                text: modelData.text
                                highlighted: !win.searching && Popups.settingsPage === modelData.id
                                onClicked: {
                                    searchField.text = ""
                                    Popups.settingsPage = modelData.id
                                }
                            }
                        }

                        Item { Layout.fillHeight: true }

                        // "Sobre" fica separado, no pé da lista
                        PlainButton {
                            Layout.fillWidth: true
                            implicitHeight: 38
                            alignLeft: true
                            icon: Icons.info
                            text: "Sobre"
                            highlighted: !win.searching && Popups.settingsPage === "about"
                            onClicked: {
                                searchField.text = ""
                                Popups.settingsPage = "about"
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillHeight: true
                        implicitWidth: 1
                        color: Theme.muted
                        opacity: 0.5
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        StackLayout {
                            id: stack
                            anchors.fill: parent
                            visible: !win.searching
                            currentIndex: win.pageIndex

                            AppearancePage {}
                            AnimationsPage {}
                            BarPage {}
                            InputPage {}
                            AppsPage {}
                            PowerPage {}
                            GeneralPage {}
                            AboutPage {}
                        }

                        // resultados da busca, no lugar da página
                        ColumnLayout {
                            anchors.fill: parent
                            visible: win.searching
                            spacing: 8

                            Text {
                                text: win.results.length === 0 ? "Nada encontrado para “" + win.query.trim() + "”."
                                    : win.results.length === 1 ? "1 resultado" : win.results.length + " resultados"
                                color: Theme.fgDim
                                font.family: Theme.font
                                font.pixelSize: Theme.textSmall
                            }

                            ListView {
                                id: resultList
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                clip: true
                                spacing: 2
                                model: win.results
                                currentIndex: win.selected
                                boundsBehavior: Flickable.StopAtBounds
                                onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)

                                delegate: MouseArea {
                                    id: res
                                    required property var modelData
                                    required property int index
                                    readonly property bool current: index === win.selected
                                    width: resultList.width - 12
                                    implicitHeight: resCol.implicitHeight + 16
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onEntered: win.selected = index
                                    onClicked: win.openResult(modelData)

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: Theme.radiusSmall
                                        color: res.current ? Qt.tint(Theme.bgAlt, Qt.alpha(Theme.accent, 0.18)) : "transparent"
                                    }

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 10
                                        spacing: 12

                                        Icon {
                                            text: res.modelData.icon
                                            color: res.current ? Theme.accent : Theme.fgDim
                                            size: Theme.iconSize
                                        }

                                        ColumnLayout {
                                            id: resCol
                                            Layout.fillWidth: true
                                            Layout.alignment: Qt.AlignVCenter
                                            spacing: 2

                                            Text {
                                                Layout.fillWidth: true
                                                text: res.modelData.title
                                                color: Theme.fgBright
                                                font.family: Theme.font
                                                font.pixelSize: Theme.textBody
                                                elide: Text.ElideRight
                                            }

                                            Text {
                                                Layout.fillWidth: true
                                                text: res.modelData.item === null ? "Página"
                                                    : res.modelData.pageText
                                                color: Theme.fgDim
                                                font.family: Theme.font
                                                font.pixelSize: Theme.textSmall
                                                elide: Text.ElideRight
                                            }
                                        }

                                        Icon {
                                            visible: res.current
                                            text: Icons.right
                                            color: Theme.accent
                                            size: Theme.iconSize
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
