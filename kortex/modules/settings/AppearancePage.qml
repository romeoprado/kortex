import QtQuick
import QtQuick.Layouts
import qs.services
import qs.widgets

// Configurações › Aparência: fontes, tamanho do texto, cantos e bordas, opacidade e desfoque dos
// painéis e do terminal
SettingsPage {
    id: page

    property string picking: ""    // "" | "main" | "title": qual seletor de fonte está aberto

    SettingsSection { text: "Fontes" }

    SettingRow {
        title: "Fonte principal"
        Text {
            Layout.maximumWidth: Theme.fontSize * 16   // cabe "JetBrainsMono Nerd Font" em qualquer tamanho
            text: Theme.font
            color: Theme.fgBright
            font.family: Theme.font
            font.pixelSize: Theme.textBody
            elide: Text.ElideRight
        }
        PlainButton {
            text: page.picking === "main" ? "Fechar" : "Alterar…"
            onClicked: page.picking = page.picking === "main" ? "" : "main"
        }
        PlainButton {
            text: "Padrão"
            enabled: Settings.data.mainFont !== ""
            onClicked: Settings.data.mainFont = ""
        }
    }

    Loader {
        active: page.picking === "main"
        visible: active
        Layout.fillWidth: true
        sourceComponent: FontPicker {
            current: Settings.data.mainFont
            fallback: Theme.font   // sem escolha, a marcada é a que está em uso (a primeira instalada da lista do Theme)
            onPicked: family => Settings.data.mainFont = family
            onCloseRequested: page.picking = ""
        }
    }

    SettingRow {
        title: "Fonte dos títulos"
        Text {
            Layout.maximumWidth: Theme.fontSize * 16   // cabe "JetBrainsMono Nerd Font" em qualquer tamanho
            text: Theme.titleFont
            color: Theme.fgBright
            font.family: Theme.titleFont
            font.pixelSize: Theme.textBody
            font.weight: Theme.titleWeight   // a prévia já mostra o peso escolhido logo abaixo
            elide: Text.ElideRight
        }
        PlainButton {
            text: page.picking === "title" ? "Fechar" : "Alterar…"
            onClicked: page.picking = page.picking === "title" ? "" : "title"
        }
        PlainButton {
            text: "Padrão"
            enabled: Settings.data.titleFont !== ""
            onClicked: Settings.data.titleFont = ""
        }
    }

    Loader {
        active: page.picking === "title"
        visible: active
        Layout.fillWidth: true
        sourceComponent: FontPicker {
            current: Settings.data.titleFont
            fallback: Theme.titleFont
            onPicked: family => Settings.data.titleFont = family
            onCloseRequested: page.picking = ""
        }
    }

    // Peso dos títulos: as fontes de título mais desenhadas (Gabarito, Rubik…) ficam pesadas em negrito;
    // os pesos intermediários as deixam mais leves sem perder o destaque sobre o texto comum
    SettingRow {
        title: "Peso dos títulos"
        Segmented {
            current: Theme.titleWeight
            model: [
                { label: "Regular", value: 400 },
                { label: "Médio", value: 500 },
                { label: "Seminegrito", value: 600 },
                { label: "Negrito", value: 700 }
            ]
            onPicked: v => Settings.data.titleWeight = v
        }
    }

    SettingRow {
        title: "Tamanho do texto"
        Segmented {
            current: Settings.data.fontSize
            model: [
                { label: "Pequeno", value: 12 },
                { label: "Normal", value: 13 },
                { label: "Grande", value: 14 }
            ]
            onPicked: v => Settings.data.fontSize = v
        }
    }

    SettingsSection { text: "Cantos e Bordas" }

    SettingRow {
        title: "Raio dos cantos"
        SliderBar {
            Layout.fillWidth: false
            Layout.preferredWidth: 260
            value: Settings.data.radius / 20
            valueText: Settings.data.radius + " px"
            step: 1 / 20
            onMoved: v => Settings.data.radius = Math.round(v * 20)
        }
    }

    SettingRow {
        title: "Espessura das bordas"
        SliderBar {
            Layout.fillWidth: false
            Layout.preferredWidth: 260
            value: Theme.border / 5
            valueText: Theme.border + " px"
            step: 1 / 5
            onMoved: v => Settings.data.borderWidth = Math.round(v * 5)
        }
    }

    SettingRow {
        title: "Aplicar às janelas do Hyprland"
        Toggle {
            checked: Settings.data.hyprSyncAppearance
            onToggled: v => Settings.data.hyprSyncAppearance = v
        }
    }

    SettingsSection { text: "Painéis" }

    SettingRow {
        title: "Opacidade dos painéis"
        SliderBar {
            Layout.fillWidth: false
            Layout.preferredWidth: 260
            value: (Theme.panelOpacity - 60) / 40
            valueText: Theme.panelOpacity + "%"
            step: 1 / 8
            onMoved: v => Settings.data.panelOpacity = 60 + Math.round(v * 8) * 5
        }
    }

    SettingRow {
        title: "Desfoque dos painéis"
        dimmed: Theme.panelOpacity >= 100
        Toggle {
            checked: Settings.data.panelBlur
            onToggled: v => Settings.data.panelBlur = v
        }
    }

    SettingsSection { text: "Terminal" }

    SettingRow {
        title: "Opacidade do terminal"
        SliderBar {
            Layout.fillWidth: false
            Layout.preferredWidth: 260
            value: (TerminalStyle.percent - 30) / 70
            valueText: TerminalStyle.percent + "%"
            step: 1 / 14
            onMoved: v => Settings.data.terminalOpacity = 30 + Math.round(v * 14) * 5
        }
    }

    SettingRow {
        title: "Desfoque do terminal"
        dimmed: TerminalStyle.percent >= 100
        Toggle {
            checked: Settings.data.terminalBlur
            onToggled: v => Settings.data.terminalBlur = v
        }
    }

    SettingsSection { text: "Tema" }

    RowLayout {
        Layout.fillWidth: true
        Layout.minimumHeight: 38
        spacing: 8

        PlainButton {
            icon: Icons.brush
            text: "Temas"
            onClicked: Popups.openPicker("themes")
        }
        PlainButton {
            icon: Icons.image
            text: "Papéis de Parede"
            onClicked: Popups.openPicker("wallpapers")
        }
        Item { Layout.fillWidth: true }
    }
}
