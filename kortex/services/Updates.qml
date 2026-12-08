pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Atualizações pendentes dos repositórios oficiais, pelo `checkupdates` (pacote pacman-contrib), que
// consulta uma cópia do banco do pacman sem precisar de senha. Confere ao iniciar, a cada 10 minutos e
// logo depois de cada transação do pacman (a atualização aberta pela barra, um pacman ou yay rodado à
// mão), que é notada pelo log do pacman. Sem o checkupdates, o item não aparece.
Singleton {
    id: root

    property bool available: false
    property bool checking: false
    property var packages: []          // [{ name, from, to }]
    property double lastCheck: 0       // ms
    readonly property int count: packages.length
    property bool _again: false        // pedido chegou com a consulta em andamento: repete ao terminar

    function check() {
        if (!available) return
        if (proc.running) { _again = true; return }
        checking = true
        proc.running = true
    }

    // Abre o terminal com a atualização completa; o terminal espera Enter para fechar
    function upgrade() {
        Settings.runInTerminal(["bash", "-c", "sudo pacman -Syu; echo; read -rp 'Pressione Enter para fechar.'"])
    }

    Process {
        running: true
        command: ["sh", "-c", "command -v checkupdates"]
        onExited: code => {
            root.available = code === 0
            if (root.available) root.check()
        }
    }

    Process {
        id: proc
        command: ["checkupdates"]
        // Só a lista que chegou substitui a anterior: num erro a saída vem vazia e a última lista fica
        stdout: StdioCollector {
            onStreamFinished: {
                const out = []
                for (const line of text.split("\n")) {
                    // "nome versão-velha -> versão-nova"
                    const m = line.trim().match(/^(\S+)\s+(\S+)\s+->\s+(\S+)/)
                    if (m) out.push({ name: m[1], from: m[2], to: m[3] })
                }
                if (out.length > 0) root.packages = out
            }
        }
        // 0 = há atualizações, 2 = nenhuma, 1 = erro (sem rede, etc.: mantém a última lista)
        onExited: code => {
            root.checking = false
            if (code === 2) root.packages = []
            if (code !== 1) root.lastCheck = Date.now()
            if (root._again) {
                root._again = false
                root.check()
            }
        }
    }

    Timer {
        running: root.available
        interval: 10 * 60 * 1000
        repeat: true
        onTriggered: root.check()
    }

    // O pacman escreve no log a cada transação (inclusive o -Sy e as do yay/paru, que passam por ele);
    // o checkupdates usa --logfile /dev/null, então a própria consulta não dispara outra. O arquivo
    // não é lido (preload: false): só a notificação de mudança interessa.
    FileView {
        path: "/var/log/pacman.log"
        preload: false
        printErrors: false
        watchChanges: root.available
        onFileChanged: settle.restart()
    }

    // Uma atualização escreve no log por minutos: espera ele ficar quieto e o pacman soltar a trava
    // do banco antes de conferir, senão a lista sairia pela metade. Uma trava esquecida (pacman que
    // caiu no meio) não segura a consulta por mais de 10 minutos.
    Timer {
        id: settle
        property int waits: 0
        interval: 3000
        onTriggered: if (!lock.running) lock.running = true
    }

    Process {
        id: lock
        command: ["test", "-e", "/var/lib/pacman/db.lck"]
        onExited: code => {
            if (code === 0 && ++settle.waits < 200) {
                settle.restart()
                return
            }
            settle.waits = 0
            root.check()
        }
    }
}
