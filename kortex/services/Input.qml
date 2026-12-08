pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Mouse e touchpad (Configurações › Mouse e Touchpad). Os ajustes ficam em Settings.data.input e
// chegam ao Hyprland pelo HyprSync, em Lua (hyprctl eval): na hora e de novo a cada reload. Nada é
// gravado no hyprland.lua; uma chave ausente no mapa é o valor que o hyprland.lua já define, e
// "Restaurar" apaga o mapa e recarrega o Hyprland para os valores dele voltarem.
//
// Os valores mostrados na tela vêm do próprio Hyprland (hyprctl getoption), lidos ao abrir a página
// e depois de cada mudança: assim a página mostra o que está valendo, venha de onde vier.
Singleton {
    id: root

    // key: chave em Settings.data.input · option: nome no hyprctl getoption · lua: caminho no hl.config
    readonly property var options: [
        { key: "sensitivity",   option: "input:sensitivity",                     lua: ["sensitivity"] },
        { key: "accelProfile",  option: "input:accel_profile",                   lua: ["accel_profile"] },
        { key: "naturalScroll", option: "input:natural_scroll",                  lua: ["natural_scroll"] },
        { key: "scrollFactor",  option: "input:scroll_factor",                   lua: ["scroll_factor"] },
        { key: "leftHanded",    option: "input:left_handed",                     lua: ["left_handed"] },
        { key: "tpNatural",     option: "input:touchpad:natural_scroll",         lua: ["touchpad", "natural_scroll"] },
        { key: "tpTap",         option: "input:touchpad:tap-to-click",           lua: ["touchpad", "tap_to_click"] },
        { key: "tpDrag",        option: "input:touchpad:tap-and-drag",           lua: ["touchpad", "tap_and_drag"] },
        { key: "tpDwt",         option: "input:touchpad:disable_while_typing",   lua: ["touchpad", "disable_while_typing"] },
        { key: "tpScroll",      option: "input:touchpad:scroll_factor",          lua: ["touchpad", "scroll_factor"] },
        { key: "tpClickfinger", option: "input:touchpad:clickfinger_behavior",   lua: ["touchpad", "clickfinger_behavior"] }
    ]

    property var live: ({})            // { sensitivity: 0, tpTap: true, ... } como o Hyprland tem agora
    property bool hasTouchpad: false
    readonly property var overrides: Settings.data.input || ({})
    readonly property bool customized: Object.keys(overrides).length > 0

    // O valor em uso: o escolhido aqui ou, sem escolha, o do Hyprland (fallback enquanto não leu)
    function value(key, fallback) {
        if (overrides[key] !== undefined) return overrides[key]
        return live[key] !== undefined ? live[key] : fallback
    }

    function set(key, v) {
        const m = Object.assign({}, overrides)
        m[key] = v
        Settings.data.input = m
        refreshSoon.restart()
    }

    function reset() {
        Settings.data.input = ({})
        refreshSoon.restart()
    }

    // hl.config com só as chaves escolhidas; "" sem nenhuma
    function luaConfig() {
        const top = []
        const touchpad = []
        for (const o of options) {
            const v = overrides[o.key]
            if (v === undefined) continue
            const lit = typeof v === "string" ? HyprSync.lua(v)
                      : typeof v === "boolean" ? (v ? "true" : "false")
                      : Number(v).toFixed(2)
            if (o.lua.length === 2) touchpad.push(o.lua[1] + " = " + lit)
            else top.push(o.lua[0] + " = " + lit)
        }
        if (touchpad.length > 0) top.push("touchpad = { " + touchpad.join(", ") + " }")
        return top.length === 0 ? "" : "hl.config({ input = { " + top.join(", ") + " } })"
    }

    function refresh() {
        if (!reader.running) reader.running = true
    }

    // depois de uma mudança: o HyprSync aplica em ~350 ms, então lê um pouco depois
    Timer {
        id: refreshSoon
        interval: 700
        onTriggered: root.refresh()
    }

    Process {
        id: reader
        command: ["sh", "-c",
            "hyprctl devices -j; echo '#'; for o in " + root.options.map(o => o.option).join(" ") + "; do hyprctl getoption -j \"$o\"; echo; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const cut = text.indexOf("\n#")
                try {
                    const dev = JSON.parse(text.slice(0, cut))
                    root.hasTouchpad = (dev.mice || []).some(m => /touchpad|trackpad/i.test(m.name || ""))
                } catch (e) {}
                const vals = {}
                for (const line of text.slice(cut + 2).split("\n")) {
                    const t = line.trim()
                    if (!t.startsWith("{")) continue
                    try {
                        const j = JSON.parse(t)
                        const o = root.options.find(x => x.option === j.option)
                        if (!o) continue
                        if (j.bool !== undefined) vals[o.key] = j.bool
                        else if (j.float !== undefined) vals[o.key] = j.float
                        else if (j.int !== undefined) vals[o.key] = o.key === "tpClickfinger" ? j.int !== 0 : j.int
                        else if (j.str !== undefined) vals[o.key] = j.str === "[[EMPTY]]" ? "" : j.str
                    } catch (e) {}
                }
                root.live = vals
            }
        }
    }

    Component.onCompleted: refresh()
}
