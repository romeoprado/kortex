pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Tarefas com lembrete, gravadas em ~/.local/state/kortex/tasks.json. A janela fica em
// modules/tasks/TasksWindow.qml e um resumo aparece no Painel Rápido da barra.
//
// Lembretes: quando chega a hora, sai uma notificação de verdade (notify-send, que o próprio
// Kortex recebe), urgente para aparecer mesmo com o Não Perturbe e ficar até ser fechada, com os
// botões Concluir e Adiar 10 min. Um lembrete que venceu com o shell fechado sai assim que ele abre.
//
//   qs -c kortex ipc call tasks toggle
//   qs -c kortex ipc call tasks add "Ligar para o banco @15:30"
Singleton {
    id: root

    // [{ id, text, done, remindAt (ms; 0 = sem lembrete), notified, created }]
    readonly property var items: adapter.items || []
    readonly property var pending: items.filter(t => !t.done)
    readonly property int pendingCount: pending.length
    // lembretes que já venceram e a tarefa segue aberta
    readonly property int overdueCount: pending.filter(t => t.remindAt > 0 && t.remindAt <= now).length
    property real now: Date.now()

    FileView {
        path: Settings.stateDir + "/tasks.json"
        watchChanges: true
        blockWrites: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) writeAdapter()
        }

        JsonAdapter {
            id: adapter
            property var items: []
        }
    }

    function _save(list) { adapter.items = list }
    function _newId() { return Date.now().toString(36) + Math.floor(Math.random() * 1296).toString(36) }

    // Lê um lembrete no fim do texto, depois de "@":
    //   @15:30 ou @15h30 ou @15h  → hoje nesse horário (amanhã, se já passou)
    //   @20m, @2h, @1d            → daqui a tanto tempo
    //   @amanhã 9:00 / @amanha    → amanhã nesse horário (sem horário: 9:00)
    // Devolve { text, remindAt } (remindAt 0 sem lembrete).
    function parse(input) {
        const raw = String(input || "").trim()
        const at = raw.lastIndexOf("@")
        if (at < 0) return { text: raw, remindAt: 0 }
        const spec = raw.slice(at + 1).trim().toLowerCase()
        const text = raw.slice(0, at).trim()
        const when = whenFrom(spec)
        if (when === 0 || text === "") return { text: raw, remindAt: 0 }
        return { text: text, remindAt: when }
    }

    function whenFrom(spec) {
        const nowD = new Date()
        let m = spec.match(/^(\d+)\s*(m|min|h|d)$/)
        if (m) {
            const n = parseInt(m[1])
            const unit = m[2] === "d" ? 86400000 : m[2] === "h" ? 3600000 : 60000
            return n > 0 ? Date.now() + n * unit : 0
        }
        let tomorrow = false
        let rest = spec
        m = spec.match(/^amanh[aã]\s*(.*)$/)
        if (m) { tomorrow = true; rest = m[1].trim() }
        let hh = 9, mm = 0
        if (rest !== "") {
            m = rest.match(/^(\d{1,2})(?:[:h](\d{2})?)?$/)
            if (!m) return 0
            hh = parseInt(m[1])
            mm = m[2] ? parseInt(m[2]) : 0
            if (hh > 23 || mm > 59) return 0
        } else if (!tomorrow) {
            return 0
        }
        const d = new Date(nowD.getFullYear(), nowD.getMonth(), nowD.getDate(), hh, mm, 0, 0)
        if (tomorrow) d.setDate(d.getDate() + 1)
        else if (d.getTime() <= Date.now()) d.setDate(d.getDate() + 1)
        return d.getTime()
    }

    function add(input) {
        const p = parse(input)
        if (p.text === "") return
        _save([{ id: _newId(), text: p.text, done: false, remindAt: p.remindAt, notified: false, created: Date.now() }]
              .concat(items))
    }

    function _update(id, patch) {
        _save(items.map(t => t.id === id ? Object.assign({}, t, patch) : t))
    }

    function toggle(id) {
        const t = items.find(x => x.id === id)
        if (t) _update(id, { done: !t.done })
    }
    function rename(id, text) {
        const s = String(text || "").trim()
        if (s !== "") _update(id, { text: s })
    }
    function remove(id) { _save(items.filter(t => t.id !== id)) }
    function clearDone() { _save(items.filter(t => !t.done)) }
    // ms = 0 tira o lembrete
    function setReminder(id, ms) { _update(id, { remindAt: ms, notified: false }) }
    function snooze(id, minutes) { setReminder(id, Date.now() + minutes * 60000) }

    // Atalhos de lembrete da janela
    function preset(kind) {
        const d = new Date()
        switch (kind) {
        case "15m": return Date.now() + 15 * 60000
        case "1h": return Date.now() + 3600000
        case "3h": return Date.now() + 3 * 3600000
        case "evening":
            d.setHours(18, 0, 0, 0)
            if (d.getTime() <= Date.now()) d.setDate(d.getDate() + 1)
            return d.getTime()
        case "tomorrow":
            d.setDate(d.getDate() + 1)
            d.setHours(9, 0, 0, 0)
            return d.getTime()
        }
        return 0
    }

    // "15:30", "amanhã 09:00", "sex 14:00", "12/12 10:00"
    function whenText(ms) {
        if (!ms) return ""
        const d = new Date(ms)
        const today = new Date()
        const time = d.toLocaleTimeString(Qt.locale(), "HH:mm")
        const dayDiff = Math.round((new Date(d.getFullYear(), d.getMonth(), d.getDate())
                                    - new Date(today.getFullYear(), today.getMonth(), today.getDate())) / 86400000)
        if (dayDiff === 0) return time
        if (dayDiff === 1) return "amanhã " + time
        if (dayDiff === -1) return "ontem " + time
        if (dayDiff > 1 && dayDiff < 7) return d.toLocaleDateString(Qt.locale(), "ddd") + " " + time
        return d.toLocaleDateString(Qt.locale(), "dd/MM") + " " + time
    }

    // ── Lembretes ──────────────────────────────────────────────────────
    function _check() {
        now = Date.now()
        const due = items.filter(t => !t.done && !t.notified && t.remindAt > 0 && t.remindAt <= now)
        if (due.length === 0) return
        _save(items.map(t => due.some(d => d.id === t.id) ? Object.assign({}, t, { notified: true }) : t))
        for (const t of due) _notify(t)
    }

    // ícone colorido do Adwaita (o "alarm-symbolic" é preto e some no fundo escuro)
    readonly property string icon: "/usr/share/icons/AdwaitaLegacy/48x48/legacy/appointment-soon.png"

    // Se o Kortex recarregar a config (editar um arquivo dele) com um lembrete na tela, os botões
    // daquele cartão deixam de funcionar: o processo que esperava a resposta acaba junto.
    function _notify(t) {
        const late = now - t.remindAt > 120000
        notifier.createObject(root, {
            taskId: t.id,
            command: ["notify-send", "--app-name=Tarefas", "--urgency=critical", "--icon=" + root.icon,
                      "--action=done=Concluir", "--action=snooze=Adiar 10 min",
                      late ? "Lembrete atrasado (" + whenText(t.remindAt) + ")" : "Lembrete", t.text]
        })
    }

    // Um processo por lembrete: o notify-send com --action espera a resposta e imprime a escolhida
    Component {
        id: notifier
        Process {
            id: proc
            property string taskId: ""
            running: true
            // a saída termina quando a notificação é respondida ou fechada (ou o processo falha)
            stdout: StdioCollector {
                onStreamFinished: {
                    const choice = text.trim()
                    if (choice === "done") root._update(proc.taskId, { done: true })
                    else if (choice === "snooze") root.snooze(proc.taskId, 10)
                    Qt.callLater(proc.destroy)
                }
            }
        }
    }

    Timer {
        interval: 15000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root._check()
    }

    // uma mudança na lista (lembrete novo para daqui a 1 min, por exemplo) confere logo
    onItemsChanged: checkSoon.restart()
    Timer {
        id: checkSoon
        interval: 500
        onTriggered: root._check()
    }
}
