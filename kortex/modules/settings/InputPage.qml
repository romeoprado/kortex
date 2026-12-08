import QtQuick
import QtQuick.Layouts
import qs.services
import qs.widgets

// Configurações › Mouse e Touchpad: velocidade, aceleração, rolagem e cliques. Vale na hora, pelo
// HyprSync (ver services/Input.qml); o hyprland.lua não é alterado. A seção Touchpad só aparece
// quando há um touchpad.
SettingsPage {
    id: page

    onVisibleChanged: if (visible) Input.refresh()

    // controles deslizantes trabalham de 0 a 1; estas funções levam à faixa de cada opção
    function toUnit(v, lo, hi) { return (v - lo) / (hi - lo) }
    function fromUnit(u, lo, hi, step) { return Math.round((lo + u * (hi - lo)) / step) * step }

    SettingsSection { text: "Mouse" }

    SettingRow {
        title: "Velocidade do ponteiro"
        keywords: "sensibilidade cursor ponteiro rapidez"
        SliderBar {
            Layout.preferredWidth: 240
            icon: Icons.mouse
            step: 0.05
            property real drag: -1   // posição durante o arraste (grava só ao soltar)
            value: drag >= 0 ? drag : page.toUnit(Input.value("sensitivity", 0), -1, 1)
            onMoved: v => drag = v
            valueText: {
                const s = page.fromUnit(value, -1, 1, 0.1)
                return s === 0 ? "Padrão" : (s > 0 ? "+" : "") + s.toFixed(1)
            }
            onCommitted: v => { drag = -1; Input.set("sensitivity", page.fromUnit(v, -1, 1, 0.1)) }
        }
    }

    SettingRow {
        title: "Aceleração do ponteiro"
        keywords: "acceleration accel perfil flat"
        Segmented {
            current: Input.value("accelProfile", "") === "flat" ? "flat" : "adaptive"
            model: [{ label: "Adaptativa", value: "adaptive" }, { label: "Plana", value: "flat" }]
            onPicked: v => Input.set("accelProfile", v)
        }
    }

    SettingRow {
        title: "Rolagem natural"
        keywords: "inverter rolagem roda scroll"
        Toggle {
            checked: Input.value("naturalScroll", false)
            onToggled: v => Input.set("naturalScroll", v)
        }
    }

    SettingRow {
        title: "Velocidade da rolagem"
        keywords: "scroll roda"
        SliderBar {
            Layout.preferredWidth: 240
            icon: Icons.mouse
            step: 0.05
            property real drag: -1
            value: drag >= 0 ? drag : page.toUnit(Input.value("scrollFactor", 1), 0.2, 3)
            onMoved: v => drag = v
            valueText: page.fromUnit(value, 0.2, 3, 0.1).toFixed(1) + "×"
            onCommitted: v => { drag = -1; Input.set("scrollFactor", page.fromUnit(v, 0.2, 3, 0.1)) }
        }
    }

    SettingRow {
        title: "Mão esquerda"
        keywords: "canhoto botões inverter"
        Toggle {
            checked: Input.value("leftHanded", false)
            onToggled: v => Input.set("leftHanded", v)
        }
    }

    SettingsSection {
        visible: Input.hasTouchpad
        text: "Touchpad"
    }

    SettingRow {
        visible: Input.hasTouchpad
        title: "Tocar para clicar"
        keywords: "tap toque touchpad"
        Toggle {
            checked: Input.value("tpTap", true)
            onToggled: v => Input.set("tpTap", v)
        }
    }

    SettingRow {
        visible: Input.hasTouchpad
        title: "Tocar e arrastar"
        keywords: "drag touchpad arrastar"
        dimmed: !Input.value("tpTap", true)
        Toggle {
            checked: Input.value("tpDrag", true)
            onToggled: v => Input.set("tpDrag", v)
        }
    }

    SettingRow {
        visible: Input.hasTouchpad
        title: "Rolagem natural"
        keywords: "touchpad inverter scroll dois dedos"
        Toggle {
            checked: Input.value("tpNatural", false)
            onToggled: v => Input.set("tpNatural", v)
        }
    }

    SettingRow {
        visible: Input.hasTouchpad
        title: "Velocidade da rolagem"
        keywords: "touchpad scroll dois dedos"
        SliderBar {
            Layout.preferredWidth: 240
            icon: Icons.touchpad
            step: 0.05
            property real drag: -1
            value: drag >= 0 ? drag : page.toUnit(Input.value("tpScroll", 1), 0.2, 3)
            onMoved: v => drag = v
            valueText: page.fromUnit(value, 0.2, 3, 0.1).toFixed(1) + "×"
            onCommitted: v => { drag = -1; Input.set("tpScroll", page.fromUnit(v, 0.2, 3, 0.1)) }
        }
    }

    SettingRow {
        visible: Input.hasTouchpad
        title: "Desativar ao digitar"
        keywords: "palma digitando teclado touchpad"
        Toggle {
            checked: Input.value("tpDwt", true)
            onToggled: v => Input.set("tpDwt", v)
        }
    }

    SettingRow {
        visible: Input.hasTouchpad
        title: "Clique pelo número de dedos"
        keywords: "clickfinger botão direito dedos touchpad"
        Toggle {
            checked: Input.value("tpClickfinger", false)
            onToggled: v => Input.set("tpClickfinger", v)
        }
    }

    SettingsSection { text: "Padrões" }

    SettingRow {
        title: "Restaurar"
        dimmed: !Input.customized
        PlainButton {
            icon: Icons.undo
            text: "Restaurar padrões"
            enabled: Input.customized
            onClicked: Input.reset()
        }
    }
}
