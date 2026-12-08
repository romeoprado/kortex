pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Preferências persistidas em ~/.local/state/kortex/settings.json
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || home + "/.local/state") + "/kortex"
    readonly property string dataDir: (Quickshell.env("XDG_DATA_HOME") || home + "/.local/share") + "/kortex"
    readonly property string scripts: Quickshell.shellDir + "/scripts"

    property alias data: adapter

    // blockWrites: cada gravação termina antes de a atribuição que a causou devolver o controle. Sem
    // isso a gravação roda em outra thread, e uma segunda chave mudada antes de ela acabar faz o
    // FileView esperar a primeira e reler dela o estado (a segunda chave volta ao valor antigo na
    // memória até a própria gravação terminar). Uma terceira chave na mesma volta gravava esse estado
    // incompleto: de três mudanças seguidas, a do meio se perdia (excluir o tema em uso, por exemplo,
    // deixava o tema apagado como o tema atual). O arquivo é pequeno, então a espera não se nota.
    FileView {
        path: root.stateDir + "/settings.json"
        watchChanges: true
        blockWrites: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) writeAdapter()
        }

        JsonAdapter {
            id: adapter

            // Aparência
            property string theme: "morello"
            property string wallpaper: ""
            property var themeWallpapers: ({})
            property string wallpaperDir: "~/Pictures/Wallpapers"
            property bool wallpaperEnabled: true
            property string matugenMode: "dark"                   // cores geradas do papel de parede: "dark" | "light"
            property string matugenScheme: "scheme-tonal-spot"    // variante do Matugen (--type)
            property bool hyprBorders: true
            property string mainFont: ""       // fonte principal; vazio = JetBrainsMono Nerd Font
            property int fontSize: 13          // 10…16 (a tela oferece 12, 13 e 14)
            property int radius: 6             // raio dos cantos arredondados dos painéis, 0…20 px
            property real borderWidth: 2       // espessura da borda dos painéis, inteiro de 0 a 5 px
            property bool hyprSyncAppearance: false   // aplica raio e borda também às janelas do Hyprland
            property int panelOpacity: 100            // opacidade do fundo da barra, dos painéis e dos avisos, 60…100 %
            property bool panelBlur: true             // desfoque do que aparece por trás deles (só abaixo de 100 %)
            property int terminalOpacity: 85          // opacidade do fundo do terminal, 30…100 %
            property bool terminalBlur: true          // desfoque do que aparece por trás do terminal

            // Animações (ver services/Motion.qml)
            property bool animations: true             // desligado = nada se anima (Hyprland e Kortex)
            property string animIntensity: "elegant"   // "subtle" | "elegant" | "intense"
            property string animSpeed: "normal"        // "slow" | "normal" | "fast"
            property string animWindows: "popin"       // abertura das janelas: "popin" | "slide" | "gnomed"
            property string animWorkspaces: "horizontal"   // troca de área de trabalho: "horizontal" | "vertical" | "fade"
            property string wallpaperTransition: "iris"    // troca do papel de parede: "fade" | "circle" | "iris" | "ink" | "tiles" | "scan" | "glitch"
            property bool animEcoOff: true             // no modo de energia Economia, as animações ficam pausadas

            // Barra
            property string barPosition: "top"      // "top" | "bottom"
            property string barStyle: "full"        // "full" (de ponta a ponta, colada à borda) | "floating" (centralizada, solta e arredondada)
            property bool barBorder: true           // borda na barra flutuante (a espessura é a dos painéis)
            property int workspaceCount: 5          // 1…10
            property var barItems: ({})             // { stats: false, ... }: item ausente = visível
            property var barLayout: ({})            // ordem dos itens: { left: [...], center: [...], right: [...] }; vazio = padrão
            property var barFloatingOrder: []       // ordem na barra flutuante (uma fileira só); vazio = a da barra inteira
            property var powerActions: ({})         // { lock: false, ... }: botão ausente = visível
            property bool powerConfirm: true        // sair/reiniciar/desligar pedem um segundo clique
            property int toastSeconds: 6            // tempo dos avisos flutuantes
            property bool use24h: true
            property int clockFormat: 0       // formato do relógio da barra (clique do meio alterna): 0…4
            property string weatherCity: ""   // vazio = detecta pela rede
            property string screenshotDir: ""      // última pasta em que uma captura foi salva; vazio = ~/Pictures/Screenshots
            property string screenshotFormat: "png"   // último formato usado: "png" | "jpeg"
            property string recordDir: ""          // última pasta em que uma gravação foi salva; vazio = Screencasts na pasta de vídeos
            property string recordFormat: "mp4"    // último formato usado: "mp4" | "mkv"
            property bool recordSystemAudio: true  // gravação de tela: som do computador
            property bool recordMicrophone: false  // gravação de tela: microfone (com o som do sistema, misturados)

            // Painel de rede: o cartão da conexão em uso e a lista de redes Wi-Fi abertos ou recolhidos
            // (o cabeçalho de cada um continua à vista)
            property bool netInfoExpanded: true
            property bool netListExpanded: true

            // Widget Recursos: o que aparece na barra
            property bool statsCpu: true
            property bool statsMem: true
            property bool statsGpu: false
            property bool statsVram: false
            property bool statsDisk: false
            property string statsDiskMount: "/"     // armazenamento mostrado na barra

            // Sistema
            property bool dnd: false
            property bool nightLight: false
            property int nightLightTemp: 4500
            property string terminal: ""      // vazio = detecta automaticamente
            property string fileManager: ""   // id do .desktop, sem o sufixo; vazio = o padrão do sistema
            property string browser: ""       // idem
            property string titleFont: ""     // fonte dos títulos dos painéis; vazio = Iosevka Fixed SmBd Ex
            property int titleWeight: 700     // peso dos títulos: 400 regular, 500 médio, 600 seminegrito, 700 negrito
            property string audioApp: "pavucontrol"
            property string lockCommand: "pidof hyprlock || hyprlock"
            property var monitorRules: ({})   // { "DP-1": "2560x1440@165,0x0,1.6[,bitdepth,10,…]" }, confirmadas no widget de tela; os pares extras são preservados (ver Monitors.qml)
            property var keyboard: ({})       // { layouts: [{ layout, variant }], options }; vazio = o que o Hyprland já usa
            property var input: ({})          // mouse e touchpad (ver services/Input.qml); chave ausente = o valor do hyprland.lua

            // Lançador
            property var appUsage: ({})
            property var favoriteApps: []          // ids (.desktop) dos aplicativos favoritos
            property bool launcherFavoritesOnly: true    // o lançador abre listando só os favoritos

            // Gerenciador de Processos
            property string processSort: "cpu"     // ordem da lista: "cpu" | "mem" | "name"
        }
    }

    // Itens da barra e botões de sessão: ausentes no mapa = visíveis
    function barItemVisible(id) { return (adapter.barItems || {})[id] !== false }

    // Ordem dos itens da barra, por grupo (o lançador e as áreas de trabalho ficam fixos no começo
    // da esquerda). A ordem gravada é conferida: ids desconhecidos ou repetidos saem e um item que
    // falte volta ao fim do seu grupo padrão.
    readonly property var barDefaultLayout: ({
        left: ["stats", "updates"],
        center: ["clock", "weather"],
        right: ["media", "tray", "keyboard", "bluetooth", "network", "audio", "display", "notifications", "energy", "quick", "power"]
    })
    function barLayout() {
        const saved = adapter.barLayout || {}
        const groups = ["left", "center", "right"]
        const known = []
        for (const g of groups) for (const id of barDefaultLayout[g]) known.push(id)
        const seen = {}
        const out = { left: [], center: [], right: [] }
        for (const g of groups)
            for (const id of (saved[g] || []))
                if (known.includes(id) && !seen[id]) { seen[id] = true; out[g].push(id) }
        for (const g of groups)
            for (const id of barDefaultLayout[g])
                if (!seen[id]) { seen[id] = true; out[g].push(id) }
        return out
    }
    function barLayoutIsDefault() {
        const cur = barLayout()
        return ["left", "center", "right"].every(g => cur[g].join() === barDefaultLayout[g].join())
            && (adapter.barFloatingOrder || []).length === 0
    }
    // Barra flutuante: os itens numa fileira só. Sem ordem própria gravada, segue a da barra
    // inteira (esquerda, centro e direita em sequência); a gravada é conferida como a outra.
    function barFloatingLayout() {
        const full = barLayout()
        const base = full.left.concat(full.center, full.right)
        const seen = {}
        const out = []
        const saved = adapter.barFloatingOrder || []
        for (let i = 0; i < saved.length; i++) {
            const id = saved[i]
            if (base.includes(id) && !seen[id]) { seen[id] = true; out.push(id) }
        }
        for (const id of base) if (!seen[id]) out.push(id)
        return out
    }
    function moveFloatingItem(id, index) {
        const cur = barFloatingLayout().filter(x => x !== id)
        cur.splice(Math.max(0, Math.min(index, cur.length)), 0, id)
        adapter.barFloatingOrder = cur
    }
    function resetBarOrder() {
        adapter.barLayout = ({})
        adapter.barFloatingOrder = []
    }
    // Põe `id` no grupo `group`, na posição `index` da lista desse grupo já sem ele
    function moveBarItem(id, group, index) {
        const cur = barLayout()
        for (const g of ["left", "center", "right"]) cur[g] = cur[g].filter(x => x !== id)
        cur[group].splice(Math.max(0, Math.min(index, cur[group].length)), 0, id)
        adapter.barLayout = cur
    }
    function powerActionEnabled(id) { return (adapter.powerActions || {})[id] !== false }

    // Grava uma chave dentro de um mapa (barItems, powerActions), sem mexer nas outras
    function setFlag(map, key, value) {
        const m = Object.assign({}, adapter[map] || {})
        m[key] = value
        adapter[map] = m
    }

    // Aplica várias chaves em sequência, com uma pausa entre elas. Vem de quando as gravações eram
    // assíncronas e várias mudanças na mesma volta do laço faziam algumas voltar ao valor antigo (ver
    // o blockWrites acima). Continua útil para o que precisa esperar outra coisa acontecer primeiro,
    // como a pasta de um tema mudar de nome, e espalha o trabalho de uma restauração completa.
    property var _queue: []

    function applyBatch(pairs) {
        _queue = _queue.concat(pairs)
        if (!batch.running) batch.start()
    }

    Timer {
        id: batch
        interval: 90
        repeat: true
        onTriggered: {
            const q = root._queue.slice()
            const p = q.shift()
            root._queue = q
            if (p) adapter[p[0]] = p[1]
            else stop()
        }
    }

    // Volta aos padrões o que a janela de Configurações controla (menos tema, papel de parede e aplicativos)
    function resetAppearance() {
        applyBatch([
            ["mainFont", ""], ["titleFont", ""], ["titleWeight", 700], ["fontSize", 13], ["radius", 6], ["borderWidth", 2],
            ["hyprSyncAppearance", false], ["panelOpacity", 100], ["panelBlur", true], ["terminalOpacity", 85], ["terminalBlur", true], ["barPosition", "top"], ["barStyle", "full"], ["barBorder", true],
            ["animations", true], ["animIntensity", "elegant"], ["animSpeed", "normal"], ["animWindows", "popin"],
            ["animWorkspaces", "horizontal"], ["wallpaperTransition", "iris"], ["animEcoOff", true],
            ["workspaceCount", 5],
            ["barItems", ({})], ["barLayout", ({})], ["barFloatingOrder", []], ["use24h", true], ["powerActions", ({})], ["powerConfirm", true], ["toastSeconds", 6]
        ])
    }

    function runInTerminal(cmd) {
        Quickshell.execDetached(["bash", scripts + "/term.sh", adapter.terminal].concat(cmd))
    }

    function shell(cmd) {
        Quickshell.execDetached(["sh", "-c", cmd])
    }
}
