pragma Singleton

import QtQuick
import Quickshell

// Ícones do Google (Material Symbols, estilo Outlined), de fonts.google.com/icons. A fonte vai dentro
// do Kortex (fonts/, licença Apache-2.0) e é carregada aqui, então não precisa instalar nada. Cada
// ícone é escrito pelo NOME que aparece no site do Google: a fonte transforma o texto ("wifi") no
// desenho (ligadura). Para trocar um ícone, ponha outro nome do catálogo. Desenhe com o componente
// `Icon` (widgets/Icon.qml), que usa esta família; só a marca do Arch é um logo da Nerd Font.
Singleton {
    readonly property var _loader: FontLoader { source: Qt.resolvedUrl("../fonts/MaterialSymbolsOutlined.ttf") }
    readonly property string family: _loader.name !== "" ? _loader.name : "Material Symbols Outlined"
    readonly property int weight: 400   // 100 a 700

    readonly property string arch: ""   // logo (Nerd Font), não é ícone do Google

    readonly property string cpu: "memory"
    readonly property string ram: "memory_alt"
    readonly property string gpu: "developer_board"
    readonly property string vram: "database"
    readonly property string disk: "hard_drive"
    readonly property string bluetooth: "bluetooth"
    readonly property string wifi: "wifi"
    readonly property string wifiFind: "wifi_find"   // cabeçalho da lista de redes Wi-Fi
    readonly property string ethernet: "lan"
    readonly property string audio: "headphones"        // widget Som (barra e painel)
    readonly property string audioOff: "headset_off"    // widget Som no mudo
    readonly property string volHigh: "volume_up"
    readonly property string volLow: "volume_mute"
    readonly property string volMute: "no_sound"
    readonly property string capsLock: "keyboard_capslock"
    readonly property string numLock: "dialpad"
    readonly property string mic: "mic"
    readonly property string micOff: "mic_off"
    readonly property string headphones: "headphones"
    readonly property string sun: "light_mode"
    readonly property string moon: "bedtime"
    readonly property string bell: "notifications"
    readonly property string bellOff: "notifications_off"
    readonly property string power: "power_settings_new"
    readonly property string bolt: "bolt"        // widget Energia sem bateria (computador de mesa)
    // Widget Energia: modos e alerta de carga baixa. O ícone da bateria na barra muda com a carga
    // (battery_N_bar, battery_charging_N; ver Energy.batteryIcon)
    readonly property string eco: "eco"
    readonly property string balanced: "balance"
    readonly property string performance: "speed"
    readonly property string batteryAlert: "battery_alert"
    readonly property string keepAwake: "coffee"   // Manter Acordado (aviso ao ligar e desligar)
    readonly property string session: "account_circle"   // widget Sessão (barra, painel e Configurações)
    readonly property string lock: "lock"
    readonly property string lockOpen: "lock_open_right"   // rede Wi-Fi sem senha
    // Dados da conexão em uso (painel de rede)
    readonly property string ipAddress: "tag"
    readonly property string gateway: "router"
    readonly property string dns: "dns"
    readonly property string ipv6: "public"
    readonly property string mac: "fingerprint"
    readonly property string received: "arrow_downward"   // dados recebidos na sessão
    readonly property string sent: "arrow_upward"         // dados enviados na sessão
    readonly property string logout: "logout"
    readonly property string reboot: "restart_alt"
    readonly property string firmware: "developer_board"   // reiniciar direto na BIOS/UEFI
    readonly property string refresh: "refresh"
    readonly property string close: "close"
    readonly property string check: "check"
    readonly property string trash: "delete"
    readonly property string left: "chevron_left"
    readonly property string right: "chevron_right"
    readonly property string search: "search"
    readonly property string cloud: "cloud"
    readonly property string rain: "rainy"
    readonly property string drizzle: "cloudy_snowing"
    readonly property string storm: "thunderstorm"
    readonly property string snow: "weather_snowy"
    readonly property string fog: "foggy"
    readonly property string rainChance: "water_drop"   // chance de chuva na previsão
    readonly property string feelsLike: "thermostat"            // clima: sensação térmica
    readonly property string humidity: "humidity_percentage"    // clima: umidade
    readonly property string wind: "air"                        // clima: vento
    readonly property string brush: "brush"
    readonly property string image: "image"
    readonly property string download: "download"
    readonly property string save: "save"
    readonly property string edit: "edit"
    readonly property string shuffle: "shuffle"
    readonly property string folder: "folder"
    readonly property string parentFolder: "drive_folder_upload"   // subir para a pasta de cima
    readonly property string screenshot: "screenshot_region"       // captura de tela (título e avisos)
    readonly property string shotScreen: "fullscreen"              // captura: tela inteira
    readonly property string shotWindow: "select_window"           // captura: janela
    readonly property string shotArea: "highlight_alt"             // captura: área
    readonly property string record: "screen_record"               // gravação de tela (título e avisos)
    readonly property string recording: "radio_button_checked"     // gravando (barra; clique para parar)
    readonly property string systemAudio: "volume_up"              // gravação: som do sistema
    readonly property string microphone: "mic"                     // gravação: microfone
    readonly property string cog: "settings"
    readonly property string terminal: "terminal"
    readonly property string display: "monitor"
    readonly property string calendar: "calendar_month"
    readonly property string chart: "bar_chart"
    readonly property string sliders: "tune"
    readonly property string animation: "animation"
    // Mídia tocando (barra e painel)
    readonly property string music: "music_note"
    readonly property string play: "play_arrow"
    readonly property string pause: "pause"
    readonly property string skipNext: "skip_next"
    readonly property string skipPrevious: "skip_previous"
    readonly property string updates: "deployed_code_update"   // atualizações pendentes do sistema
    readonly property string apps: "apps"
    readonly property string bars: "menu"
    readonly property string minus: "remove"
    readonly property string undo: "undo"
    readonly property string info: "info"
    readonly property string location: "location_on"
    readonly property string battery: "battery_full"
    readonly property string warning: "warning"
    readonly property string keyboard: "keyboard"
    readonly property string star: "star"        // cheio: Icon { filled: true }; vazado: filled: false
    readonly property string starOff: "star"
    readonly property string globe: "language"
    readonly property string plus: "add"
    readonly property string up: "expand_less"
    readonly property string down: "expand_more"
    // Gerenciador de Processos
    readonly property string processes: "browse_activity"   // título, botão no painel Recursos
    readonly property string background: "settings_applications"   // grupo sem janela (serviço de fundo)
    readonly property string endTask: "cancel"                      // encerrar
    readonly property string focusWindow: "open_in_new"             // ir para a janela do aplicativo
    readonly property string sortUp: "arrow_upward"
    readonly property string sortDown: "arrow_downward"
    // Mouse e Touchpad (Configurações)
    readonly property string mouse: "mouse"
    readonly property string touchpad: "touchpad_mouse"
    // Painel Rápido (barra) e Tarefas
    readonly property string quick: "widgets"
    readonly property string nightLight: "nightlight"
    readonly property string tasks: "checklist"
    readonly property string alarm: "alarm"
    readonly property string alarmOff: "alarm_off"
    readonly property string taskOpen: "radio_button_unchecked"
    readonly property string taskDone: "check_circle"
    // Tailscale (painel de rede)
    readonly property string tailscale: "vpn_lock"
    readonly property string computer: "desktop_windows"   // dispositivo da tailnet: computador ou servidor
    readonly property string phone: "phone_iphone"         // dispositivo da tailnet: celular
    readonly property string tablet: "tablet_mac"          // dispositivo da tailnet: tablet
    readonly property string copy: "content_copy"
}
