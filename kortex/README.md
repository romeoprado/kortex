# Kortex

Shell para **Hyprland** feito em **Quickshell**. Versão **0.4**.

Inclui barra superior, lançador estilo Rofi, central de notificações, controles de teclado e idioma, Bluetooth, Wi‑Fi, som e tela, energia (modo de energia e bateria), menu de sessão, calendário, previsão do tempo, estatísticas de hardware, mídia tocando, bandeja, atualizações pendentes, captura e gravação de tela e um seletor de temas e papéis de parede. O tema também chega ao Kitty, ao btop, ao Firefox, à tela de login e aos apps do GNOME.

## 0. Instalação em um Arch Linux limpo (recomendado)

Se você acabou de instalar o Arch (sistema base, um usuário com `sudo` e internet), o `arch-setup.sh` faz tudo: Hyprland, Quickshell, drivers de vídeo (Intel, AMD ou NVIDIA), PipeWire, NetworkManager, Bluetooth, modos de energia (`power-profiles-daemon`), fontes, utilitários, o Firefox, o Nautilus (explorador de arquivos padrão), o Kortex e uma configuração inicial do Hyprland com atalhos.

```bash
# como seu usuário, não como root
tar xzf kortex.tar.gz
cd kortex
./arch-setup.sh
sudo reboot
```

Opções úteis: `--yes` (sem perguntas), `--login sddm|tty|none` (o padrão é `sddm`, uma tela de login gráfica com as cores do tema; `tty` inicia o Hyprland direto ao entrar no tty1 e `none` não mexe em nada; se você já usa outro gerenciador de login, ele é mantido, a menos que peça `--login sddm`), `--terminal kitty|alacritty|ghostty|foot` (o padrão é o `kitty`, e só ele tem as cores do tema aplicadas automaticamente; em máquina virtual o padrão vira `foot`, que funciona sem aceleração 3D), `--no-drivers`, `--no-hypr-config`, `--quickshell-git` (usa o `quickshell-git` do AUR em vez do pacote oficial), `--extras LISTA`. Veja `./arch-setup.sh --help`. **Programas adicionais:** no modo interativo, o instalador oferece num menu (nenhum vem marcado) o `yay` (ajudante do AUR), o Discos, a Calculadora e o Editor de Texto do GNOME, o HyprMod (configura o Hyprland numa janela) e o Tailscale. Para instalar sem perguntas, use `--extras yay,disks,calculator,editor,hyprmod,tailscale` (ou `todos`, ou `nenhum`); com `--yes` e sem `--extras`, nenhum adicional é instalado. O HyprMod, o `yay` e os ícones `yaru-icon-theme` (sempre instalados, para os temas) vêm do AUR: sem um ajudante do AUR, o instalador instala o `yay` para buscá-los; se já houver `yay` ou `paru`, ele é usado e o `yay` não é reinstalado. O Tailscale ganha o serviço `tailscaled` ativado, e depois você entra na sua rede com `sudo tailscale up --operator=$USER` (o `--operator` deixa o painel de rede ligar e desligar o Tailscale sem pedir senha). Os apps do GNOME recebem o tema do Kortex (veja a seção 6). O log fica em `~/kortex-setup.log`, e o script pode ser rodado de novo com segurança.

Se você já tem Hyprland configurado, pule para as seções 1 e 2.

## 1. Dependências (Arch Linux)

```bash
# Repositórios oficiais
sudo pacman -S --needed quickshell qt6-declarative qt6-svg qt6-imageformats qt6-wayland ttf-jetbrains-mono-nerd ttc-iosevka \
    networkmanager bluez bluez-utils python-dbus python-gobject pipewire wireplumber pipewire-pulse \
    brightnessctl hyprsunset curl pavucontrol btop pciutils xdg-utils power-profiles-daemon grim slurp jq \
    gpu-screen-recorder pacman-contrib wl-clipboard libnotify

# Opcional, no lugar do quickshell: a versão em desenvolvimento, do AUR (com yay ou paru)
yay -S quickshell-git
```

Serviços necessários:

```bash
sudo systemctl enable --now NetworkManager bluetooth power-profiles-daemon
```

O `power-profiles-daemon` dá os modos de energia do widget *Energia*. Ele conflita com o TLP e o tuned: se você já usa um deles, deixe-o de fora (com o `tuned-ppd` os modos funcionam do mesmo jeito; com o TLP o widget mostra só a bateria).

Opcionais: `matugen` (gera as cores do tema a partir do papel de parede; veja *Cores do papel de parede*, na seção 4), `firefox` (navegador; as cores do tema são aplicadas por `scripts/firefox-setup.sh`), `nautilus` (explorador de arquivos, com o tema aplicado por `scripts/gnome-setup.sh`), `adw-gtk-theme` (leva as cores do tema aos apps GTK3 e aos GTK4 sem libadwaita; veja *Apps do GNOME*, na seção 4), `hyprlock` (bloquear tela), `hyprpolkitagent` (pede a senha ao gravar o teclado ou o idioma no sistema), `sddm` (tela de login gráfica com as cores do tema; veja a seção 6), `nm-connection-editor` (configurações avançadas de rede), um terminal (`kitty` é o padrão do Kortex e o único com o tema aplicado automaticamente; ghostty, alacritty e foot também funcionam), `yaru-icon-theme` (do AUR; os ícones dos apps que cada tema escolhe no `icons.theme`, veja *Formato dos temas*, na seção 4).

## 2. Instalação

```bash
tar xzf kortex.tar.gz
cd kortex            # a pasta do pacote; o código do shell fica em kortex/kortex
./install.sh
```

Ou manualmente (dentro da pasta do pacote):

```bash
mkdir -p ~/.config/quickshell
cp -r kortex ~/.config/quickshell/kortex
chmod +x ~/.config/quickshell/kortex/scripts/*.sh
```

Teste sem reiniciar a sessão:

```bash
qs -c kortex
```

Para ter também a tela de login com as cores do tema (opcional, pede a senha de administrador): `bash ~/.config/quickshell/kortex/scripts/sddm-setup.sh` (detalhes na seção 6).

## 3. Integração com o Hyprland

O Kortex usa a configuração do Hyprland em Lua (`~/.config/hypr/hyprland.lua`), que existe desde o Hyprland 0.55; a partir do 0.57 o `hyprland.conf` não é mais lido. Com os dois arquivos na pasta, o Hyprland carrega o `hyprland.lua`. Ele só escolhe ao iniciar, então a troca vale a partir do próximo login. Enquanto o Hyprland ainda usar o `hyprland.conf`, o Kortex abre normalmente, mas as opções que ele aplica ao vivo (animações, atalhos das áreas 6 a 10, bordas, teclado e tela) são recusadas, e um aviso explica a migração.

**Vindo do `hyprland.conf`.** Rodar o `arch-setup.sh` de novo grava o `hyprland.lua` (com backup do que existir) e deixa o `hyprland.conf` onde está. O conteúdo do `user.conf` vai, comentado, para o `user.lua`, para você reescrever em Lua; os atalhos e regras da [documentação do Hyprland](https://wiki.hypr.land/Configuring/Start/) mostram a sintaxe nova. O `hypridle.conf` que o instalador criou é corrigido no lugar (o comando de desligar a tela mudou), e a resolução confirmada no widget de tela é convertida do `monitors.conf` para o `monitors.lua` (o `install.sh` também faz essa conversão). Se você usa o HyprMod, o `require("hyprland-gui")` que ele põe no fim do `hyprland.lua` é mantido quando o instalador regrava o arquivo.

O Kortex substitui barra, notificações e papel de parede. **Desative** no `hyprland.lua` qualquer programa de início (`hl.exec_cmd`) como `waybar`, `mako`, `dunst`, `swaync`, `hyprpaper` ou `swaybg`: dois servidores de notificação não podem rodar ao mesmo tempo.

Adicione em `~/.config/hypr/hyprland.lua`:

```lua
-- Arquivos que o Kortex grava em ~/.local/state/kortex (um que ainda não existe é ignorado)
local state = os.getenv("HOME") .. "/.local/state/kortex"
local function kortex_load(name)
    local ok, ret = pcall(dofile, state .. "/" .. name)
    if ok then return ret end
end

hl.on("hyprland.start", function()
    hl.exec_cmd("qs -c kortex")
end)

-- Cores do tema atual: uma tabela com accent, accent2, bg, bg_alt, fg, fg_bright, fg_dim, muted, red e yellow,
-- mais as bordas das janelas prontas (active_border e inactive_border, esta translúcida) e `borders`,
-- que é false quando as bordas não seguem o tema (hyprBorders desligado)
local colors = kortex_load("hyprland-colors.lua")
if colors and colors.borders ~= false then
    hl.config({ general = { col = { active_border = colors.active_border, inactive_border = colors.inactive_border } } })
end

-- Resolução, taxa e escala confirmadas no widget de tela (ver seção 4)
kortex_load("monitors.lua")

-- Desfoque do terminal, escolhido em Configurações › Aparência › Terminal (ver seção 4)
kortex_load("hyprland-terminal.lua")

local kortex = "qs -c kortex ipc call "
hl.bind("SUPER + SPACE", hl.dsp.exec_cmd(kortex .. "launcher toggle"))
hl.bind("SUPER + SHIFT + T", hl.dsp.exec_cmd(kortex .. "themes toggle"))
hl.bind("SUPER + SHIFT + W", hl.dsp.exec_cmd(kortex .. "themes carousel"))
hl.bind("SUPER + CTRL + W", hl.dsp.exec_cmd(kortex .. "themes randomWallpaper"))
hl.bind("SUPER + N", hl.dsp.exec_cmd(kortex .. "notifications toggleDnd"))
hl.bind("SUPER + SHIFT + N", hl.dsp.exec_cmd(kortex .. "notifications clear"))
hl.bind("SUPER + comma", hl.dsp.exec_cmd(kortex .. "settings toggle"))
hl.bind("SUPER + SHIFT + A", hl.dsp.exec_cmd(kortex .. "keepAwake toggle"))
hl.bind("Print", hl.dsp.exec_cmd(kortex .. "screenshot toggle"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(kortex .. "record toggle"))
hl.bind("CTRL + SHIFT + Escape", hl.dsp.exec_cmd(kortex .. "processes toggle"))

-- Terminal, explorador de arquivos e navegador: o open-app.sh abre o que foi escolhido em
-- Configurações › Aplicativos (ele não depende do shell estar rodando)
local open_app = os.getenv("HOME") .. "/.config/quickshell/kortex/scripts/open-app.sh "
hl.bind("SUPER + RETURN", hl.dsp.exec_cmd(open_app .. "terminal"))
hl.bind("SUPER + E", hl.dsp.exec_cmd(open_app .. "files"))
hl.bind("SUPER + W", hl.dsp.exec_cmd(open_app .. "browser"))

-- Opcional: alternar o layout do teclado (a barra também faz isso com o clique do meio)
hl.bind("SUPER + K", hl.dsp.exec_cmd(kortex .. "keyboard next"))

-- Abrem como janela flutuante: Calculadora, Discos, HyprMod, Visualizador de Imagens e Controle de Volume
hl.window_rule({
    name  = "kortex-float",
    match = { class = [[^(org\.gnome\.Calculator|org\.gnome\.DiskUtility|io\.github\.bluemancz\.hyprmod|org\.gnome\.Loupe|org\.pulseaudio\.pavucontrol)$]] },
    float = true,
})
```

O `hyprland.lua` que o `arch-setup.sh` cria já traz tudo isso. Para incluir outro programa entre os flutuantes, acrescente a classe dele (veja com `hyprctl clients`) numa regra igual no `user.lua`, com outro `name`. Depois de editar, `Hyprland --verify-config` confere o arquivo sem mexer na sessão, e `hyprctl configerrors` mostra os erros da configuração carregada.

Se um arquivo carregado depois (como o de uma ferramenta gráfica de configuração do Hyprland) redefine um desses atalhos, o dele prevalece: o `SUPER+E` pode continuar abrindo um explorador fixo, por exemplo.

**Manter Acordado.** `SUPER+SHIFT+A` liga e desliga (IPC: `qs -c kortex ipc call keepAwake toggle`); um aviso rápido no canto confirma (ele não entra no histórico e aparece mesmo com o Não Perturbe). Ligado, o computador não bloqueia, não apaga a tela e não suspende por inatividade: o Kortex faz o pedido de inibição de ociosidade do Wayland, que o `hypridle` respeita (a menos que o `hypridle.conf` tenha `ignore_wayland_inhibit = true`). Fechar a tampa, suspender pelo menu de sessão e `SUPER+CTRL+L` continuam funcionando. A escolha não é salva: ao reiniciar o shell ou a sessão, volta a desligado.

**Avisos de volume, brilho e travas (OSD).** Ao mudar o volume ou o brilho pelas teclas do teclado ou por atalhos, e ao ligar ou desligar o Caps Lock ou o Num Lock, aparece por 1,5 s um aviso discreto no centro, embaixo da tela (acima da barra, se ela estiver embaixo), no monitor em foco: ícone, barra e porcentagem para volume e brilho; ícone e "ativado"/"desativado" para as travas. Ele não recebe cliques. O volume é o da saída de som padrão (também vale para a roda do mouse no ícone de som da barra e para outros programas; esmaecido quando está no mudo) e não aparece com o painel de Som aberto; o brilho vem da luz de fundo (o kernel avisa cada mudança, lida pelo `udevadm monitor`) e não aparece com o painel da Tela aberto. As travas usam dois atalhos do Hyprland que não consomem a tecla (`non_consuming` em `Caps_Lock` e `Num_Lock`), criados pelo Kortex ao vivo pelo `hyprctl eval`, sem gravar no `hyprland.lua`, e refeitos quando o Hyprland recarrega; eles chamam `qs -c kortex ipc call osd locks`, que lê o estado do teclado principal (`hyprctl devices`).

**Mover e redimensionar com o mouse.** O `hyprland.lua` que o `arch-setup.sh` cria traz `hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })` e o mesmo com `mouse:273` e `hl.dsp.window.resize()`: **SUPER + botão esquerdo** arrastando move a janela e **SUPER + botão direito** arrastando a redimensiona pelo canto mais próximo do ponteiro. Para mudar só a largura, clique (com o direito) perto da borda da esquerda ou da direita e arraste só para o lado; para mudar só a altura, perto da borda de cima ou de baixo e arraste só para cima ou para baixo. Com o SUPER apertado o botão esquerdo sempre move, mesmo sobre a borda. Para redimensionar puxando a borda sem tecla nenhuma, ligue `resize_on_border = true` na tabela `general` (vem desligado).

> Os arquivos `hyprland-colors.lua`, `monitors.lua` e `hyprland-terminal.lua` só existem depois do primeiro tema aplicado, da primeira configuração de tela confirmada e da primeira abertura do shell. Até lá o `kortex_load` acima os ignora.

## 4. Uso

**Barra.** Esquerda: lançador (clique direito abre temas), áreas de trabalho (5 por padrão, até 10 nas Configurações; a roda do mouse alterna; na barra inteira, a atual tem uma linha em cima do número e as que têm janela aberta, uma linha embaixo, idêntica, e a atual com janelas mostra as duas; na flutuante, cada número fica numa bolinha de largura fixa: a atual com fundo na cor de acento, as que têm janela aberta com fundo discreto e as vazias sem fundo), o widget **Recursos** (por padrão CPU e memória; GPU, memória de vídeo e armazenamento se ligam na engrenagem do painel; clique abre o painel, clique direito abre o `btop`) e as **Atualizações** (ícone de pacote e quantos pacotes dos repositórios oficiais têm versão nova, conferidos pelo `checkupdates`, do pacote `pacman-contrib`, ao iniciar e a cada 10 minutos, sem senha; sem o `checkupdates` o item não aparece; clique abre a lista com a versão nova de cada pacote, o botão de conferir de novo e *Atualizar no Terminal*, que roda `sudo pacman -Syu` no terminal; clique direito vai direto ao terminal; a contagem também é conferida de novo assim que termina qualquer transação do pacman, seja essa atualização, seja um `pacman` ou `yay` rodado à mão). Centro: relógio → calendário (o **clique do meio** no relógio alterna o formato dele: `Sábado 11:46`, `Sáb 19 set 11:46`, `19/09/2026 11:46`, `Sáb 19 set` ou só `11:46`; a escolha fica salva);  clima → previsão de 7 dias; o botão *Cidade* abre uma janela para digitar o local (`Enter` salva, `Esc` cancela, vazio = automático). Direita: mídia, bandeja, teclado, Bluetooth, Wi‑Fi, som (roda ajusta o volume), tela (brilho e luz noturna), notificações, energia e sessão. A **Mídia** só aparece com algum player aberto (Spotify, navegador, mpv com o plugin MPRIS…; com vários, vale o que está tocando ou o último que tocou): ▶ e *Artista – Título* (até 35 letras, depois "…"); pausado, o ícone vira ⏸ e o texto fica apagado. Clique abre o painel com capa, título, artista, álbum, barra de andamento com os tempos (clicar nela pula para aquele ponto, se o player permitir) e os botões anterior, tocar/pausar e próxima; clique do meio ou direito toca/pausa; a roda troca de faixa. A **Bandeja** mostra os ícones que os programas põem na barra (Discord, Steam, Nextcloud…) e só aparece quando há algum: clique abre o programa (ou o menu, se ele só tiver menu), clique direito abre o menu dele, clique do meio faz a ação secundária; para arrastá-la, segure nas pontas, fora dos ícones. O widget **Energia** mostra na barra só o ícone da bateria, sem a porcentagem (o ícone acompanha a carga e fica vermelho com 15% ou menos fora da tomada; sem bateria, é um raio); o painel tem os modos de energia *Economia*, *Equilibrado* e *Desempenho*, em três botões só com o ícone (folha, balança e velocímetro) que dividem a largura do painel; uma etiqueta à direita do título *Energia* mostra o nome do modo em uso, na cor de acento, e o do modo sob o mouse (o botão do modo em uso fica destacado; *Desempenho* só aparece se a máquina tiver esse modo, e um aviso amarelo diz quando ele está limitado por temperatura) e a ficha da bateria: estado (carregando, na bateria, na tomada sem carregar, carga completa), carga, tempo restante ou até completar, consumo, energia atual, capacidade atual e de fábrica, saúde (capacidade atual ÷ de fábrica), ciclos de carga, tensão, temperatura, tecnologia, fabricante, modelo e data de fabricação; o que a bateria não informa fica de fora. Os modos vêm do `power-profiles-daemon` (seção 1) e os dados da bateria, de `/sys/class/power_supply`. O menu de sessão mostra Bloquear, Suspender, Sair, Reiniciar, UEFI (reinicia direto no utilitário de configuração UEFI da placa-mãe) e Desligar em botões pequenos só com o ícone (cadeado, lua, porta com seta, seta circular, placa e botão de ligar), numa linha; ao passar o mouse, o nome da ação aparece numa etiqueta à direita do título *Sessão*. Sair, reiniciar, UEFI e desligar pedem um segundo clique para confirmar: o botão fica vermelho, uma barrinha mostra os 3 s restantes e a etiqueta, também vermelha, diz *Confirmar?*

**Reordenar a barra.** Segure qualquer item da barra (menos o lançador e as áreas de trabalho, que ficam fixos no começo) por meio segundo e arraste: uma cópia dele acompanha o cursor, o lugar de origem fica apagado e um traço na cor de acento mostra onde ele vai cair. Soltando, a ordem é gravada na hora, em todos os monitores. Na barra inteira, o item pode mudar de grupo (esquerda, centro ou direita) e um grupo pode ficar vazio; na flutuante, que é uma fileira só, ele vai para qualquer posição dela. As duas guardam ordens separadas: a flutuante começa com a ordem da barra inteira (esquerda, centro e direita em sequência) e passa a ter a sua assim que você arrasta algo nela. Soltar longe da barra (mais de 40 px acima ou abaixo dela) cancela. Segurar o botão faz o clique não acontecer, então um clique demorado não abre o painel. Para voltar à ordem original, use *Restaurar ordem padrão* em *Configurações › Barra* (ou *Restaurar padrões*, na aba Geral).

**Configurações do Kortex.** Uma janela única reúne as opções de aparência e comportamento. Abra pela engrenagem ao lado da estrela no lançador, digitando `config`, `kortex`, `ajustes` ou `fonte` na busca do lançador, com `SUPER+,` (se você adicionou o atalho da seção 3) ou por `qs -c kortex ipc call settings toggle` (`... settings open bar` abre direto uma página). Tudo vale na hora e fica salvo em `settings.json`. No alto da lista de páginas há uma **busca** (`Ctrl+F` ou `/`): ela procura em todas as opções de todas as páginas, sem ligar para acentos e maiúsculas, `↑`/`↓` escolhem o resultado e `Enter` (ou um clique) abre a página com a opção realçada; `qs -c kortex ipc call settings search <texto>` abre já com a busca digitada. A página **Mouse e Touchpad** ajusta velocidade e aceleração do ponteiro, rolagem natural e velocidade da rolagem (do mouse e do touchpad, separadas), mão esquerda, tocar para clicar, tocar e arrastar, desativar ao digitar e clique pelo número de dedos; a seção do touchpad só aparece quando há um. Os ajustes vão ao Hyprland ao vivo pelo `hyprctl eval` (e de novo a cada reload), sem gravar no `hyprland.lua`; só as opções mexidas são mandadas, e *Restaurar padrões* recarrega o Hyprland para voltar aos valores dele.

- *Aparência*: **fonte principal** e **fonte dos títulos** (lista das famílias instaladas, com busca, cada uma mostrada na própria fonte; o padrão volta pelo botão *Padrão*), **peso dos títulos** (regular 400, médio 500, seminegrito 600 ou negrito 700, o padrão; vale para os cabeçalhos dos painéis, as seções das Configurações e os números dos cartões, e as fontes variáveis como Gabarito, Rubik e Google Sans Flex desenham cada peso, enquanto uma família de peso único, como a Iosevka Fixed SmBd Ex, fica igual), tamanho do texto (pequeno 12, normal 13 ou grande 14), **raio dos cantos** (0 a 20 px), **espessura das bordas** (valores inteiros, de 0 a 5 px; em 0 as bordas somem) e a opção de aplicar as duas também às janelas do Hyprland (a espessura é contada em pixels lógicos, como o Hyprland conta a das janelas: a 1.6×, 1 px vira 2 pixels da tela e 2 px viram 3, na barra, nos painéis e nas janelas). Essa opção usa o `hyprctl eval` ao vivo, não grava no `hyprland.lua` e se reaplica quando o Hyprland recarrega; ao desligar, voltam os seus valores. A seção **Painéis** ajusta a **opacidade dos painéis** (de 60% a 100%, de 5 em 5; o padrão é 100%, opaco) e liga ou desliga o **desfoque** atrás deles; veja *Painéis translúcidos e com desfoque*. A seção **Terminal** ajusta a **opacidade do terminal** (de 30% a 100%, de 5 em 5; o padrão é 85%) e liga ou desliga o **desfoque** (ligado por padrão); veja *Terminal (Kitty)*. Os ícones não dependem da fonte principal: vêm da fonte Material Symbols empacotada no Kortex (veja *Ícones*).
- *Animações*: liga ou desliga **todas as animações** (do Hyprland e do Kortex), a **intensidade** (*Sóbria*, sem efeito de mola e com movimentos curtos; *Elegante*, o padrão; *Intensa*, com mola mais forte e movimentos maiores), a **velocidade** (*Lenta*, *Normal* ou *Rápida*), a **abertura das janelas** (*Crescer* a partir do centro, *Deslizar* da borda mais próxima ou *Desdobrar* de uma linha, como no GNOME), a **troca de área de trabalho** (*Horizontal*, *Vertical* ou *Esmaecer*), a **troca do papel de parede** (*Esmaecer*, *Círculo*, *Íris*, o padrão, *Tinta*, *Ladrilhos*, *Varredura* ou *Falha*, com o botão *Trocar ao acaso* para ver o efeito), um botão que mostra um **aviso de exemplo** e **pausar no modo Economia** (ligado por padrão: com o modo de energia em *Economia*, nada se anima). Tudo vale na hora, inclusive para as janelas já abertas.
- *Barra*: **estilo** (*Inteira*, o padrão, de ponta a ponta e colada à borda da tela; ou *Flutuante*, solta da borda e das laterais por 8 px (10 px na escala 1.6×, para começar num pixel inteiro da tela e não sair borrada; a largura cresce de 10 em 10 px pelo mesmo motivo), centralizada, só da largura do conteúdo, com o raio e a borda dos painéis e sem seções: o lançador, as áreas de trabalho e todos os itens numa fileira só, com o mesmo espaço entre eles), **borda da barra flutuante** (ligada por padrão; desligada, a barra flutuante fica sem contorno, sem mudar a borda dos painéis), **posição** (topo ou fundo; no fundo os painéis abrem para cima), **quantidade de áreas de trabalho** (1 a 10; os atalhos `SUPER+6…0` e `SUPER+SHIFT+6…0` além da quinta área são criados pelo Kortex ao vivo, os de 1 a 5 vêm do seu `hyprland.lua`), relógio de 24 horas, **Restaurar ordem padrão** (desfaz a ordem dos itens mudada arrastando na barra, nos dois estilos) e **quais itens aparecem** (Recursos, Atualizações, Clima, Mídia, Bandeja, Teclado, Bluetooth, Rede, Som, Tela, Notificações, Energia, Painel Rápido e Sessão).
- *Aplicativos*: **terminal**, **explorador de arquivos** e **navegador**, escolhidos entre os instalados (o Kortex lê as categorias dos `.desktop`). O terminal vale para o shell e para o `SUPER+ENTER`; o explorador e o navegador viram também o padrão do sistema (`xdg-mime`, gravado em `~/.config/mimeapps.list`), o que decide, por exemplo, o que abre ao clicar em "mostrar na pasta". A tela avisa quando o padrão atual para pastas não é um explorador de arquivos (é o caso do `kitty-open`, que abre pastas num terminal).
- *Sessão*: quais botões o widget de sessão mostra (Bloquear, Suspender, Sair, Reiniciar, UEFI, Desligar) e se sair, reiniciar, UEFI e desligar pedem confirmação.
- *Sobre*: créditos do desenvolvimento e dos projetos em que o Kortex se apoia: Arch Linux, Wayland, Hyprland e Quickshell (botão no pé da lista de páginas).
- *Geral*: Não Perturbe, duração dos avisos (3 a 15 s), abrir o lançador só com os favoritos e **Restaurar padrões**, que desfaz a aparência (fontes, cantos, bordas, painéis e terminal), as animações e a barra, inclusive a ordem dos itens (não mexe no tema, no papel de parede nem nos aplicativos).

**Teclado e idioma.** O ícone de teclado mostra o layout ativo (`US`, `BR`…). O clique abre a troca rápida entre os layouts configurados, o clique do meio passa para o próximo e o clique direito abre a janela de **Teclado** e **Idioma**.

- *Teclado*: adicione layouts buscando por nome ou código (ex.: `portuguese`, `br`, `dvorak`; `Enter` adiciona o primeiro resultado), reordene, remova (até 4, limite do XKB) e escolha o atalho para alternar (Alt+Shift, Ctrl+Shift, Alt+Espaço ou Caps Lock; Super+Espaço não entra porque o Hyprland o usa para o lançador). Um campo de teste ajuda a conferir o resultado. As mudanças valem na hora, ficam em `settings.json` e são reaplicadas quando o shell inicia e quando o Hyprland recarrega a configuração, então prevalecem sobre o `kb_layout` do `hyprland.lua`. Esses layouts valem na sessão do Hyprland; *Gravar no Sistema* (`localectl set-x11-keymap`) estende a escolha ao console (TTY) e à tela de login e pede a senha de administrador. Os nomes dos layouts vêm do xkeyboard-config, em inglês.
- *Idioma*: mostra o idioma do sistema (`LANG` em `/etc/locale.conf`) e lista os idiomas do `/etc/locale.gen`. Um idioma já gerado é definido com `localectl set-locale`; um que ainda não foi gerado é habilitado no `locale.gen`, gerado com `locale-gen` e definido, tudo num só passo com a senha pedida pelo polkit (`hyprpolkitagent`). Só vale a partir do próximo login. A aba também tem a opção de relógio de 24 horas.

**Tela.** O painel do ícone de monitor (amarelo com a luz noturna ligada) controla brilho, luz noturna e, para o monitor daquela barra, **resolução**, **taxa de atualização** e **escala** (1×, 1,25×, 1,6×; edite `Monitors.scales` em `services/Monitors.qml` para outros valores). Escolha e clique em *Aplicar*: a nova configuração fica em teste por 15 s e volta sozinha ao modo anterior se você não confirmar (`Enter` mantém, `Esc` reverte), o que evita ficar preso numa tela preta. Só o que foi confirmado é gravado em `~/.local/state/kortex/monitors.lua`, que o `hyprland.lua` carrega (veja o `kortex_load` na seção 3), então vale também após reload e relogin.

**Rede.** O painel do ícone de rede mostra, logo abaixo do título, um cartão com a conexão em uso (no topo, o nome da rede, a interface e, no Wi‑Fi, o sinal; embaixo, os dados **recebidos** e **enviados** na sessão dessa conexão, atualizados a cada segundo, um bloco para IP (sem o prefixo de rede), gateway, DNS e MAC, e outro de largura inteira para o IPv6 quando há um endereço global; com cabo e Wi‑Fi ao mesmo tempo, vale a que tem o gateway, e o cabo em caso de empate) e depois lista as redes Wi‑Fi. Clicar num endereço do cartão (IP, gateway, DNS, MAC ou uma linha do IPv6) o copia para a área de transferência, e o nome do bloco vira *Copiado* por um instante. O cartão e a lista se recolhem pela seta do cabeçalho de cada um (o cartão continua mostrando a rede, a interface e o sinal; a lista, quantas redes há), e o painel lembra como você os deixou. A lista mostra as redes com um cadeado fechado nas que pedem senha e aberto nas abertas (clique conecta; numa rede nova pede a senha numa janela própria e só fecha se conectar; se falhar, mostra o motivo). *Configurações de Rede*, o clique direito no ícone ou o clique na linha do cabo abrem o **editor de conexões**, que substitui o `nm-connection-editor`: escolha uma conexão salva (Wi‑Fi ou cabo) e edite conectar automaticamente, senha do Wi‑Fi, IPv4 (DHCP ou manual, com endereço, máscara ou prefixo e gateway), servidores DNS e IPv6. `Tab` troca de campo, `Enter` aplica, `Esc` fecha. *Aplicar* reconecta a rede se ela estiver ativa. As entradas são validadas antes de chegar ao NetworkManager. Rede que não responde em 30 s falha com mensagem em vez de travar. Dá para *Conectar*, *Desconectar* e *Esquecer* (pede confirmação) por lá. A sessão começa quando a conexão é ativada (trocar de rede ou reconectar começa outra) e não zera se o shell reiniciar; a conexão feita no boot, antes do login, conta desde que a interface subiu. O ponto de partida de cada sessão fica em `~/.local/state/kortex/network-sessions.json`.

**Tailscale.** Com o Tailscale instalado, o painel de rede ganha uma seção própria embaixo das redes Wi‑Fi, com o estado (*Conectado* e quantos dispositivos estão online, *Desligado*, *Serviço parado* ou *É preciso entrar na conta*) e um interruptor que liga e desliga a conexão (`tailscale up` e `tailscale down`, que não mexem nas outras opções; se o serviço `tailscaled` estiver parado, ligar também o inicia). Conectado, um clique no cabeçalho da seção abre a lista (ela começa recolhida sempre que o painel abre, para ele não ficar alto demais) com este computador e os outros dispositivos da sua tailnet, os online primeiro, com o nome MagicDNS, o IPv4 do Tailscale e o sistema; dos que estão offline, aparece há quanto tempo foram vistos. Clique numa linha para copiar o IP. Por padrão, o `tailscaled` só aceita ligar e desligar do root, então o Kortex pede a senha (pelo polkit) a cada vez; para não pedir mais, rode uma vez `sudo tailscale set --operator=$USER`. Se a conta ainda não estiver conectada, *Entrar* abre a página de login do Tailscale no navegador. Os dados vêm de `tailscale status --json` a cada 3 s, só com o painel aberto.

**Lançador.** Digite para buscar (busca aproximada, aplicativos mais usados sobem). `↑ ↓`, `Tab`, `Ctrl+J/K` navegam; `Enter` abre; `Esc` fecha. **Favoritos:** a estrela na linha do aplicativo (ou `Ctrl+D` no selecionado) marca e desmarca (na lista só de favoritos ela aparece na linha selecionada ou sob o mouse, já que todas seriam favoritas; na lista de todos os aplicativos, também nas favoritas); o botão de estrela ao lado da busca (ou `Ctrl+F`) alterna entre só os favoritos e todos os aplicativos. O lançador **abre nos favoritos por padrão** (sem nenhum favorito ele avisa e mostra como marcar; clique na estrela ou use `Ctrl+F` para ver tudo), e a última escolha fica salva. Comece com `>` para executar um comando no shell, por exemplo `> firefox --private-window`.

**Temas.** Temas embutidos: Gilmour, Hendrix, Knopfler, Morello (o padrão), Santana, Van Halen, Vaughan e Matugen (cores geradas do papel de parede; veja abaixo). Os temas que você salva do Matugen ficam em `~/.local/share/kortex/themes/`. No seletor, o Matugen vem sempre primeiro e os demais em ordem alfabética; cada cartão mostra o nome do tema e as suas 16 cores em duas linhas de oito: fundo, fundo alternativo, fundo escuro, texto, texto forte, texto fraco, acento e acento 2; depois apagado, seleção, vermelho, verde, amarelo, azul, magenta e ciano (as que o tema não define aparecem como o Kortex as calcula). O cartão do Matugen mostra as mesmas 16 cores por cima do papel de parede.

**Formato dos temas.** Todo tema é uma pasta com dois arquivos e uma pasta: `colors.toml` (as cores: `accent`, `foreground`, `background`, `cursor`, `selection_foreground`, `selection_background` e `color0` a `color15`; também valem chaves como `muted`, `selection`, `dark_background`, `lighter_background`, `bright_foreground`, `red` ou `blue`, e um tema claro leva `mode = "light"`), `icons.theme` (uma linha com o nome do tema de ícones, como `Yaru-blue`) e `backgrounds/` (os papéis de parede). Os temas embutidos, o Matugen e os temas salvos dele já vêm com o `icons.theme`, que o Kortex escolhe pela variante do **Yaru** com a tonalidade mais próxima do acento (a versão `-dark` em tema escuro); o mesmo vale para uma pasta de tema sem esse arquivo. Ao aplicar um tema, o tema de ícones vai para os apps GTK (`gsettings` e o `gtk-icon-theme-name` dos `settings.ini` do GTK 3 e 4 que existirem), se estiver instalado (pacote `yaru-icon-theme`, do AUR, que o `arch-setup.sh` instala); se não estiver, os ícones atuais ficam.

Por segurança, **nada dentro do tema é executado**: só são lidos o `colors.toml`, o nome no `icons.theme` e as imagens de `backgrounds/`.

**Contraste garantido.** Na interface do Kortex, algumas cores do tema são ajustadas só o necessário para ficarem legíveis (regras de contraste WCAG): o texto apagado chega a 4,5:1 sobre o fundo e os cartões; o vermelho, o verde e o amarelo, a 4,5:1 sobre o fundo; o contorno de botões, campos e cartões, a 3:1; e o acento, a 4,5:1 sobre o fundo (no Morello e no Vaughan ele fica um pouco mais claro). O texto sobre o acento (botões e opções escolhidas) e sobre o vermelho (confirmações) é a cor do tema que mais contrasta, ou preto ou branco. A linha escolhida de uma lista (dispositivo de som em uso, fonte, layout, aplicativo selecionado) tem o fundo do cartão com um toque do acento. Nada disso muda o arquivo do tema nem as cores que vão para o Kitty, o Hyprland, a tela de bloqueio e a de login. Os números usam vírgula decimal (`46,3 W`, `1,25×`) e os nomes dos layouts de teclado vêm traduzidos (a tradução oficial do `xkeyboard-config`, lida com o `msgunfmt` do `gettext`).

**Teclado nas janelas.** Nas janelas do Kortex (Configurações, temas, rede, idioma, captura de tela e as outras que recebem o teclado), `Tab` e `Shift+Tab` passam por botões, opções, interruptores e campos; o que está com o foco ganha um contorno no acento, e `Espaço` ou `Enter` o aciona. Os painéis da barra são só de mouse (o Wayland não entrega o teclado a eles).

**Cores do papel de parede (Matugen).** O tema **Matugen** gera a paleta a partir do papel de parede em uso, com o [Matugen](https://github.com/InioX/matugen) (Material You; pacote `matugen`, já incluído no `arch-setup.sh`). Ele aparece no seletor de temas como um cartão com o papel de parede e as cores geradas por cima, e as opções dele ficam no próprio cartão, no alto da imagem: **lua ou sol** (modo Escuro ou Claro) e o botão do **Estilo**, que abre a lista das variantes (`qs -c kortex ipc call themes matugen` abre o seletor na aba Temas). Escolher o cartão Matugen na aba Temas ou `qs -c kortex ipc call themes set matugen` liga o tema dinâmico: gera as cores da imagem atual, sem trocá-la (para trocar de papel de parede, use a aba Papéis de Parede). Enquanto o tema estiver ativo, **cada troca de papel de parede gera as cores de novo** (escolher uma imagem, o papel de parede aleatório do `SUPER+CTRL+W` ou excluir a atual), e tudo o que segue o tema acompanha: barra e painéis, bordas do Hyprland, tela de bloqueio e de login, Kitty, btop, Firefox e apps do GNOME. O **Estilo** é a variante do Matugen: Tonal (o padrão), Vibrante, Expressivo, Neutro, Fiel, Conteúdo, Monocromático, Arco-íris, Salada de frutas e Automático. **Com o tema ativo, trocar o modo ou o estilo regera as cores na hora e tudo acompanha**; com ele desligado, só as cores do cartão mudam, para mostrar o resultado, e o tema em uso continua o mesmo (clicar no cartão liga o Matugen já com essas escolhas). O acento, os fundos, o texto e a seleção vêm da imagem; vermelho, verde, amarelo, azul, magenta e ciano têm tons fixos (`kortex/matugen/semantic-dark.json` e `semantic-light.json`, editáveis), iguais em qualquer imagem e estilo, porque alguns estilos do Matugen girariam o matiz (o vermelho viraria lilás) ou tirariam toda a cor (Monocromático). O resultado é gravado em `~/.local/share/kortex/themes/matugen/colors.toml` (com o `icons.theme` escolhido pelo acento gerado) e a correspondência entre as cores do Matugen e as do Kortex está no modelo `kortex/matugen/colors.toml`, que pode ser editado. O Kortex chama o Matugen só com um config temporário: a sua configuração pessoal (`~/.config/matugen`) não é lida nem alterada. Sem o Matugen instalado, o tema avisa como instalar e nada muda; se a geração falhar (imagem ilegível), o tema em uso é mantido. Excluir o tema Matugen gerado faz voltar o tema-base embutido, até gerar de novo. O ícone de **disquete** no rodapé do cartão abre um campo para o nome (`Enter` salva, `Esc` cancela): as cores atuais (papel de parede, modo e estilo escolhidos) são gravadas como um **tema novo e independente**, com esse nome, e ele **passa a ser o tema em uso**. Ele existe como qualquer outro tema no seletor (com o papel de parede usado como capa) e não muda mais quando o Matugen gerar de novo ou você trocar de papel de parede.

**Renomear um tema.** Os temas da sua pasta (`~/.local/share/kortex/themes/`: os salvos do Matugen) têm um lápis no rodapé do cartão (ou `F2` no tema selecionado): ele abre um campo com o nome atual; `Enter` renomeia e `Esc` cancela. O nome vira o da pasta do tema, como ao salvar (minúsculas, sem acento, espaços viram hífen; o cartão mostra cada palavra com inicial maiúscula). Se for o tema em uso, ele continua em uso com o nome novo, e o papel de parede lembrado acompanha. Os temas embutidos não podem ser renomeados (voltariam com o nome antigo ao reinstalar o Kortex), nem o Matugen, cujo nome é reservado.

**Excluir um tema.** Cada tema das pastas do Kortex (embutidos e os da sua pasta) tem uma lixeira discreta no cartão. Ela pede confirmação: o primeiro clique mostra *Excluir?* (em vermelho, por 3 s) e o segundo exclui. Também dá para usar o **clique direito** no cartão ou a tecla **Delete** (navegue até o cartão com ↓). Se o tema estava ativo, o Kortex troca para outro antes de apagar e, se o papel de parede em uso estava dentro da pasta dele, passa para um que você já usou. Os temas embutidos voltam ao reinstalar o Kortex. O último tema restante fica protegido contra exclusão.

**Painéis translúcidos e com desfoque.** Em *Configurações › Aparência › Painéis*, a opacidade abaixo de 100% deixa translúcido o fundo da barra, dos painéis, do lançador, das janelas do Kortex, dos avisos e do aviso de volume e brilho; o que fica dentro deles (cartões, campos, botões) e as bordas continuam opacos. Com o desfoque ligado, o Hyprland desfoca o que aparece por trás, como faz com o terminal: o Kortex manda uma regra de camada ao vivo (`blur`, `blur_popups` e `ignore_alpha`, pelo `hyprctl eval`) e a reaplica quando o Hyprland recarrega, sem gravar nada no `hyprland.lua`. O desfoque em si (força e passadas) é o do seu Hyprland (`decoration.blur`, ligado no `hyprland.lua` que o instalador cria). As cores do texto são calculadas para o fundo cheio do tema: sobre um papel de parede muito claro ou muito colorido, prefira 80% ou mais, ou deixe o desfoque ligado. O seletor rápido de papel de parede tem fundo próprio e não muda.

**Borda dos painéis.** A borda da barra flutuante, de todos os painéis (popups da barra, lançador, janelas de temas, teclado, rede…) e dos avisos flutuantes é igual à das janelas do Hyprland: cor sólida, o acento do tema exatamente como está no `colors.toml` (a mesma cor que o Kortex dá à borda das janelas ativas), e espessura de *Espessura das bordas* (0 a 5 px, em Configurações → Aparência) contada em pixels lógicos, como o Hyprland conta a das janelas: a 1.6×, 1 px vira 2 pixels da tela e 2 px viram 3 (com *aplicar às janelas* ligado, as duas bordas ficam idênticas). Avisos críticos seguem em vermelho. A espessura é levada a um número inteiro de pixels da tela e, com escala fracionária (como 1.6×), o tamanho das janelas dos painéis e dos avisos é ajustado a múltiplos que caibam num número inteiro de pixels físicos (a 1.6×, de 5 em 5 px lógicos; por isso um painel pode ganhar até 4 px de altura), e a barra flutuante e os avisos ficam a uma distância da borda que também cai num pixel inteiro (10 px a 1.6×), para a borda ter a mesma largura e ficar nítida em todos os lados. As caixas com borda fina têm 1 pixel real em qualquer escala (campos de texto, botões, chips, interruptores, cartões de tema e as notificações do histórico): o componente `widgets/GradientBorder.qml` desenha contorno e preenchimento juntos, alinhados à grade de pixels da janela. A segunda cor do tema, `accent2` (a do `colors.toml` ou, sem ela, o acento 45% mais escuro), não entra nos painéis: só compõe o contorno em degradê do `hyprlock` e da tela de login.

**Ícones.** Todos os ícones de interface são os do Google (**Material Symbols**, estilo *Outlined*, peso 400, de [fonts.google.com/icons](https://fonts.google.com/icons)). A fonte vai dentro do Kortex (`kortex/fonts/`, licença Apache-2.0 incluída), então não precisa instalar nada. Cada ícone é escrito pelo nome do catálogo em `services/Icons.qml` (por exemplo `wifi`, `notifications`): para trocar um, ponha outro nome; o peso está em `Icons.weight`. Os ícones são desenhados pelo componente `widgets/Icon.qml`. Só o logo do Arch, no botão do lançador, vem da Nerd Font, porque é uma marca e o Google não a tem.

**Animações.** O Kortex aplica ao vivo um conjunto próprio de animações do Hyprland (`services/Motion.qml` e `services/HyprSync.qml`, pelo `hyprctl eval`, sem gravar no `hyprland.lua`, e de novo a cada recarga do Hyprland), com as mesmas curvas em tudo: o que entra chega depressa e assenta devagar, o que sai parte devagar e some depressa. No padrão (intensidade *Elegante*, velocidade *Normal*), as **janelas** abrem crescendo de 80% com um leve efeito de mola (cerca de 450 ms) e fecham encolhendo e esmaecendo, mais depressa; mover e redimensionar desliza suavemente, assim como a troca de cor da borda e o escurecimento das janelas inativas. As **áreas de trabalho** deslizam 20% esmaecendo, e a área especial vem de baixo. O seletor de temas, as Configurações e as janelas de rede, cidade, idioma, confirmação de tela, captura e gravação de tela crescem do centro com a mesma mola; a barra e o carrossel de papéis de parede deslizam da borda em que estão. O **lançador** abre em cascata: o painel cresce, a busca desce, as primeiras linhas entram uma depois da outra com um quique leve e a dica aparece por último (só na abertura; as buscas trocam a lista na hora). O **aviso de volume, brilho, Caps Lock e Num Lock** surge como uma gota com o ícone, abre em pílula com a barra subindo até o nível e, a cada passo seguinte, o ícone dá um pulo e a barra brilha; ao sumir, fecha de volta em gota. Nas **áreas de trabalho** da barra, a marca da área atual desliza de uma para a outra e se estica no caminho (a ponta da frente sai na hora e a de trás alcança depois). A **troca do papel de parede** usa o efeito escolhido em *Configurações › Animações* (um shader; *Esmaecer* é a troca simples de antes) e é mais curta no carrossel. O que ainda está carregando também se mexe: a busca de redes e a procura de atualizações mostram uma faixa que desliza sob o título, a senha do Wi‑Fi mostra um anel enquanto conecta e o painel do clima, antes da primeira leitura, mostra o desenho dele em blocos que respiram em onda. Os **painéis da barra** crescem a partir da barra, descendo e surgindo, e ao fechar recolhem em direção a ela; os **avisos** entram deslizando da direita, os que já estavam abrem espaço com suavidade e, ao sair (por tempo, clique ou fechados pelo app), deslizam de volta e esmaecem enquanto os de baixo sobem. Uma barrinha no pé de cada aviso mostra o tempo que falta; com o mouse por cima, a contagem pausa e continua de onde parou ao sair (os críticos não expiram). Os painéis, os avisos, o lançador e o aviso de volume são animados pelo próprio Kortex (Qt), porque o Hyprland só sabe esmaecer popups e camadas inteiras. As camadas e os popups de outros programas só esmaecem, na mesma velocidade. Nas Configurações, cada página surge subindo alguns pixels ao ser escolhida. A velocidade escolhida vale para tudo, até para os realces de botões, interruptores e itens da barra; com as animações desligadas, tudo isso muda na hora, e só os indicadores de carregamento e as contagens regressivas (do aviso, da confirmação de sessão e do teste de tela) continuam se mexendo, porque são informação. Intensidade, velocidade, estilos e o desligamento geral ficam em *Configurações › Animações* (veja acima). As curvas são Bézier (o Hyprland em Lua também tem molas, ainda não usadas pelo Kortex). Se você configurar animações no seu `hyprland.lua`, o Kortex as sobrescreve (com as animações desligadas no Kortex, o Hyprland também fica sem animações).

**Cabeçalho dos painéis.** Os painéis da barra e as janelas de cidade do clima, rede (senha e conexões), confirmação de tela e captura de tela começam com o mesmo cabeçalho: um ícone (na cor de acento, sem fundo nem contorno, alinhado ao título principal e não à legenda), o título em fonte maior e numa fonte secundária, a Iosevka Fixed SmBd Ex (pacote `ttc-iosevka`, que o `arch-setup.sh` instala; troque pela chave `titleFont` do `settings.json`, e sem ela o Noto Sans assume), os controles à direita e um filete sólido embaixo, na cor de acento. O título, o ícone e os controles da direita ficam sempre à mesma distância da borda de cima (uma faixa de 38 px de referência), com ou sem legenda: a legenda fica embaixo e só aumenta a altura do painel. Quando há um estado útil, ele aparece numa segunda linha sob o título: o Bluetooth mostra *Desligado* ou quantos dispositivos estão conectados, a Rede mostra o estado (*Conectado*, *Desconectado* ou *Desligado*) e as Notificações avisam quando o *Não Perturbe* está ligado. O ícone do Clima é um pino de localização, o do painel Tela é um monitor, o do Som é um fone de ouvido (riscado no mudo) e o do painel Notificações fica preenchido quando há notificações e troca para o sino cortado no *Não Perturbe*.

**Seletor rápido de papel de parede.** `SUPER+SHIFT+W`, um clique duplo no papel de parede da área de trabalho ou `qs -c kortex ipc call themes carousel` mostra embaixo um carrossel com as mesmas imagens da aba *Papéis de Parede* (do tema atual e da sua pasta), começando pela que está em uso (marcada *Em uso*). Se a área de trabalho atual tiver janelas, ele leva a uma área vazia do mesmo monitor, para ver o papel de parede de verdade, e volta à anterior ao fechar. As setas, a roda do mouse, arrastar ou clicar numa imagem trocam o papel de parede na hora, com um esmaecimento suave, como prévia; `Enter` ou um clique na imagem do centro aplica; `Esc` ou um clique fora do carrossel cancela e volta ao papel de parede anterior. Nada é gravado antes de aplicar; no tema Matugen, as cores só são geradas ao aplicar. O carrossel dá a volta: depois da última imagem vem a primeira.

**Papéis de Parede.** A aba mostra os fundos do tema atual e os da sua pasta (padrão `~/Pictures/Wallpapers`, alterável na própria aba). Com o tema Matugen ativo, escolher uma imagem aqui já gera as cores dela e troca tudo na hora (veja acima). Para excluir um papel de parede, use o ícone de lixeira no canto da imagem (aparece ao passar o mouse e na imagem selecionada), o clique direito ou a tecla `Delete`: o primeiro toque pede confirmação e o segundo **move o arquivo para a Lixeira** (dá para recuperar pelo gerenciador de arquivos; se a Lixeira falhar, nada é apagado). Só podem ser excluídos arquivos da sua pasta de papéis de parede, de `~/.local/share/kortex/backgrounds` e dos temas do próprio Kortex. Se o papel de parede em uso for excluído, o Kortex passa para o vizinho na lista.

**Recursos.** O painel tem um bloco por componente, com o que a máquina informa (linhas sem dado somem) e a temperatura sempre na primeira linha: *CPU* (temperatura, carga média e threads), *RAM* (temperatura dos módulos e quanto está em uso), *GPU* (temperatura, consumo e memória de vídeo) e *Armazenamento* (temperatura do disco, usado e livre). Havendo mais de uma GPU ou disco, os demais aparecem como subseções do mesmo bloco. A **engrenagem** do painel abre a tela *Exibição*, com interruptores para o que aparece na barra (CPU, RAM, GPU, memória de vídeo e armazenamento; por padrão, só CPU e RAM) e, havendo mais de um disco, qual deles vai para a barra. A barra mostra sempre a porcentagem, e um item fica vermelho a partir de 90%. Detalhes: a NVIDIA é lida com o `nvidia-smi` e a AMD pelo sysfs; a Intel não informa uso sem root, então mostra só a frequência (e fica fora da barra). Numa GPU dedicada em repouso (notebooks híbridos) o Kortex não a consulta, para não acordá-la e gastar bateria: ela aparece como *em repouso*. O consumo da CPU não é exibido porque o kernel restringe o RAPL ao root. A temperatura do disco só aparece para NVMe ou SATA com o módulo `drivetemp`. O armazenamento junta subvolumes do mesmo disco (btrfs) num só e omite `/boot`. GPU e armazenamento só são consultados quando a barra os mostra ou o painel está aberto; as temperaturas, só com o painel aberto. No pé do painel, *Processos* abre o Gerenciador de Processos e *Monitor do Sistema* abre o `btop` no terminal (o mesmo que o clique direito no widget).

**Gerenciador de Processos.** `CTRL+SHIFT+Esc` (se você adicionou o atalho da seção 3), o botão *Processos* no painel Recursos ou `qs -c kortex ipc call processes toggle` abre uma janela com o que está rodando na sua sessão, **agrupado por aplicativo**: em *Aplicativos* ficam os programas com janela aberta (com o ícone e o título da janela) e em *Em segundo plano* os serviços sem janela (som, portais, chaveiro…), com nomes legíveis para os mais comuns. No alto ficam o uso total de CPU e de memória, com barras. Cada grupo soma a CPU (em porcentagem da máquina inteira, como na barra) e a memória dos seus processos, e o título da janela aparece sem o nome do aplicativo repetido no fim; clique num grupo com mais de um processo para ver cada um (o Firefox, por exemplo, mostra as abas, as extensões e o processo principal). A memória é só a parte própria de cada processo, sem contar várias vezes as bibliotecas compartilhadas, então a soma de um grupo é realista. Clique nos títulos *Nome*, *CPU* ou *Memória* para ordenar (a escolha fica salva); com o mouse sobre a lista, a ordem fica parada e só os números mudam, para a linha não fugir do clique. Clique no título de uma seção para recolhê-la (numa busca, ela abre de novo). Digite para filtrar por nome, comando ou PID; `↑`/`↓` escolhem a linha, `Enter` abre ou fecha o grupo, `Delete` encerra (de novo para confirmar) e `Esc` limpa a busca e, vazia, fecha. Na linha sob o mouse (ou escolhida com as setas) aparecem, por cima do fim do nome, **Encerrar** (pede um segundo clique para confirmar e então pede ao programa para fechar, que pode salvar o que precisa; num grupo, basta o processo principal) e, nos aplicativos, o botão que **vai para a janela**. Se o programa não fechar em 3 s, a linha fica vermelha com *Não respondeu* e o botão vira **Forçar**, que o encerra na hora com todos os seus processos. Hyprland, Kortex, systemd, D-Bus e Xwayland aparecem com um cadeado ao lado do nome e sem botão, porque fechá-los derruba a sessão. Só entram os processos do seu usuário (os do sistema exigiriam senha para encerrar). O botão *Monitor do Sistema*, no rodapé, abre o `btop`. A lista é lida de `/proc` a cada 2 s, e só enquanto a janela está aberta.

**Painel Rápido.** O item com ícone de blocos, na direita da barra (ou `qs -c kortex ipc call quick toggle`, no monitor em foco), reúne num painel só o que mais se liga e desliga: Wi-Fi, Bluetooth, Não Perturbe, luz noturna, Manter Acordado e microfone, cada um com o estado embaixo do nome; o clique alterna e a seta à direita (ou o clique direito no bloco) abre o painel completo daquilo. Embaixo ficam o volume, o brilho, o modo de energia e as três próximas tarefas. Um número ao lado do ícone conta os lembretes de tarefas que já venceram. O clique direito no ícone abre as Tarefas.

**Tarefas.** Uma lista com lembretes, aberta pelo Painel Rápido, pelo clique direito no ícone dele ou por `qs -c kortex ipc call tasks toggle` (`... tasks add "texto"` adiciona sem abrir). Digite e `Enter` adiciona; um lembrete pode vir no fim do texto, depois de `@`: `@15:30` (hoje, ou amanhã se já passou), `@20m`, `@2h`, `@1d` ou `@amanhã 9h`, e a linha embaixo do campo mostra o que foi entendido. O despertador de cada tarefa oferece atalhos (15 min, 1 h, 3 h, hoje 18:00, amanhã 9:00 ou sem lembrete). Na hora, sai uma notificação urgente (aparece mesmo com o Não Perturbe e fica até ser fechada) com os botões **Concluir** e **Adiar 10 min**; um lembrete que venceu com o shell fechado sai assim que ele abre. A lista fica em `~/.local/state/kortex/tasks.json`.

**Animações no modo Economia.** Com o modo de energia em *Economia*, as animações ficam pausadas (Hyprland e Kortex) e voltam ao sair dele. Desligue em *Configurações › Animações › Pausar no modo Economia*.

**Captura de tela.** A tecla `Print` (ou `qs -c kortex ipc call screenshot toggle`) abre o menu *Captura de Tela* com três opções: **Tela Inteira** (o monitor em que o menu abriu), **Janela** (as janelas visíveis ganham um contorno; clique na que quer capturar) e **Área** (arraste um retângulo; o tamanho aparece durante a seleção). As teclas `1`, `2` e `3` também escolhem, e `Esc` no menu ou durante a seleção cancela sem salvar nada. O menu some antes da captura, então ele não sai na imagem, e nem o cursor nem a marcação da seleção saem (com o cursor desenhado por software, o padrão do Hyprland em máquinas com NVIDIA, o Kortex o passa para o plano de hardware só durante a captura; e a marcação do `slurp` fica sem animação de saída). Em seguida abre a janela *Salvar Captura*, com a prévia e o tamanho em pixels, o **nome** (sugerido com a data e a hora; a extensão é posta sozinha), o **formato** (*PNG*, sem perda, ou *JPEG*, menor, com qualidade 90) e a **pasta**: atalhos para *Capturas* (`~/Pictures/Screenshots`), *Imagens* (a pasta do `xdg-user-dirs`, quando existe) e *Pasta Pessoal*, e embaixo a pasta atual com as subpastas dela (clique para entrar; o botão à esquerda do caminho sobe uma pasta). `Enter` salva e um aviso no canto mostra onde; se a pasta não existir, ela é criada. Se já houver um arquivo com o mesmo nome, a janela avisa e o botão vira *Substituir*. *Descartar* ou `Esc` jogam a captura fora; clicar fora da janela não a descarta. A pasta e o formato usados ficam salvos para a próxima vez. A captura usa o `grim` e o `slurp` (o JPEG sai do `cjpeg`, que vem com o `grim`), e enquanto não é salva fica só em `$XDG_RUNTIME_DIR/kortex`. A captura de uma janela grava o retângulo dela como está na tela: o que estiver por cima dela também sai.

**Gravação de tela.** `SHIFT+Print` (ou `qs -c kortex ipc call record toggle`) abre o menu *Gravação de Tela*, igual ao da captura: **Tela Inteira**, **Janela** e **Área** (teclas `1`, `2` e `3`; `Esc` fecha), e embaixo o áudio: **Áudio do Sistema** (o som do computador; ligado no padrão) e **Microfone** (desligado no padrão), cada um com o seu interruptor e lembrados para a próxima vez; com os dois ligados, saem misturados numa faixa só. A gravação começa assim que você escolhe (depois de escolher a janela ou a área, como na captura) e a barra mostra um ponto e o tempo gravado, na cor vermelha do tema; para parar, clique no tempo ou repita `SHIFT+Print`. Em seguida abre a janela *Salvar Gravação*, igual à da captura: um quadro do vídeo com a duração no canto, o tamanho em pixels, o **nome**, o **formato** (*MP4*, o mais compatível, ou *MKV*; nos dois o vídeo é o mesmo, H.264 a 60 quadros por segundo com áudio AAC, sem recodificar ao salvar) e a **pasta**: atalhos para *Gravações* (`Screencasts` dentro da pasta de vídeos, como no GNOME), *Vídeos* e *Pasta Pessoal*. A gravação usa o `gpu-screen-recorder`, que codifica na placa de vídeo e quase não usa a CPU, e enquanto não é salva fica só em `$XDG_RUNTIME_DIR/kortex`. A gravação de uma janela grava o retângulo dela no momento em que você a escolhe: se ela mudar de lugar, a gravação não acompanha. A barra e os avisos que aparecerem na tela também saem no vídeo. Às vezes o gravador leva cerca de um segundo para começar, com a placa de vídeo ociosa; e uma área com menos de 128 pixels de lado sai ampliada por ele. Reiniciar o shell durante uma gravação a interrompe e a descarta.

## 5. Configuração

As preferências ficam em `~/.local/state/kortex/settings.json` e são recarregadas ao vivo. Campos úteis:

| Campo | Padrão | Função |
|---|---|---|
| `use24h` | `true` | Relógio em 24 h |
| `clockFormat` | `0` | Formato do relógio na barra, de `0` a `4` (na ordem acima); o clique do meio no relógio troca |
| `weatherCity` | `""` | Cidade do clima: `Cidade` ou `Cidade, Estado` (vazio = detecta pelo IP) |
| `mainFont` | `""` | Fonte principal (vazio = JetBrainsMono Nerd Font) |
| `titleFont` | `""` | Fonte dos títulos dos painéis (vazio = Iosevka Fixed SmBd Ex; se não estiver instalada, o Noto Sans) |
| `titleWeight` | `700` | Peso dos títulos: 400 regular, 500 médio, 600 seminegrito, 700 negrito |
| `fontSize` | `13` | Tamanho do texto, de 10 a 16 (a tela oferece 12, 13 e 14) |
| `radius` | `6` | Raio dos cantos arredondados, de 0 a 20 px |
| `borderWidth` | `2` | Espessura da borda da barra flutuante, dos painéis e dos avisos (e das janelas, com `hyprSyncAppearance`), inteiro de 0 a 5 px lógicos (um valor fracionário antigo é arredondado) |
| `hyprSyncAppearance` | `false` | Aplica também `borderWidth` e `radius` às janelas do Hyprland (via `hyprctl eval`, sem gravar no `hyprland.lua`) |
| `panelOpacity`, `panelBlur` | `100`, `true` | Opacidade do fundo da barra, dos painéis, das janelas e dos avisos, de 60 a 100 (%), e o desfoque do que aparece por trás deles (só abaixo de 100) |
| `terminalOpacity`, `terminalBlur` | `85`, `true` | Opacidade do fundo do Kitty, de 30 a 100 (%), e o desfoque do que aparece por trás dele |
| `animations` | `true` | Liga as animações (do Hyprland e do Kortex); `false` desliga todas, inclusive os realces de botões e a troca do papel de parede. Só continuam os indicadores de carregamento e as contagens regressivas |
| `animIntensity` | `"elegant"` | Intensidade das animações: `"subtle"`, `"elegant"` ou `"intense"` |
| `animSpeed` | `"normal"` | Velocidade das animações: `"slow"`, `"normal"` ou `"fast"` |
| `animWindows` | `"popin"` | Abertura das janelas: `"popin"` (crescer), `"slide"` (deslizar) ou `"gnomed"` (desdobrar) |
| `animWorkspaces` | `"horizontal"` | Troca de área de trabalho: `"horizontal"`, `"vertical"` ou `"fade"` (esmaecer) |
| `wallpaperTransition` | `"iris"` | Troca do papel de parede: `"fade"` (esmaecer), `"circle"` (círculo), `"iris"` (íris), `"ink"` (tinta), `"tiles"` (ladrilhos), `"scan"` (varredura) ou `"glitch"` (falha). Com as animações desligadas, a troca é imediata |
| `animEcoOff` | `true` | Pausa as animações (Hyprland e Kortex) com o modo de energia em *Economia*; ao sair dele, voltam |
| `barPosition` | `"top"` | `"top"` ou `"bottom"` |
| `barStyle` | `"full"` | Estilo da barra: `"full"` (inteira, de ponta a ponta, com esquerda, centro e direita) ou `"floating"` (flutuante, centralizada, arredondada e numa fileira só) |
| `barBorder` | `true` | Borda na barra flutuante (a espessura é a de `borderWidth`); `false` deixa só a barra sem contorno |
| `workspaceCount` | `5` | Áreas de trabalho mostradas na barra (1 a 10) |
| `barItems` | `{}` | Itens escondidos da barra, por exemplo `{ "weather": false }`; ausente = visível (`stats`, `updates`, `weather`, `media`, `tray`, `keyboard`, `bluetooth`, `network`, `audio`, `display`, `notifications`, `energy`, `quick`, `power`) |
| `barLayout` | `{}` | Ordem dos itens da barra por grupo, por exemplo `{ "left": ["stats", "updates"], "center": ["clock", "weather"], "right": ["media", "tray", "keyboard", …] }`; vazio = ordem padrão. Ids desconhecidos ou repetidos são ignorados e um item que falte volta ao fim do seu grupo padrão (inclui `clock`) |
| `barFloatingOrder` | `[]` | Ordem dos itens na barra flutuante (uma lista só), por exemplo `["clock", "weather", "stats", …]`; vazio = a ordem da barra inteira em sequência |
| `powerActions` | `{}` | Botões de sessão escondidos, por exemplo `{ "suspend": false }` (`lock`, `suspend`, `logout`, `reboot`, `firmware`, `shutdown`) |
| `powerConfirm` | `true` | Sair, reiniciar, UEFI e desligar pedem um segundo clique |
| `toastSeconds` | `6` | Segundos que um aviso flutuante fica na tela |
| `screenshotDir`, `screenshotFormat` | `""`, `"png"` | Pasta e formato (`png` ou `jpeg`) da última captura de tela salva, que a janela de salvar sugere na próxima (vazio = `~/Pictures/Screenshots`) |
| `recordDir`, `recordFormat` | `""`, `"mp4"` | Pasta e formato (`mp4` ou `mkv`) da última gravação de tela salva (vazio = `Screencasts` na pasta de vídeos) |
| `recordSystemAudio`, `recordMicrophone` | `true`, `false` | Áudio da gravação de tela: som do sistema e microfone (os interruptores do menu) |
| `netInfoExpanded`, `netListExpanded` | `true`, `true` | Painel de rede: o cartão da conexão em uso e a lista de redes Wi-Fi abertos ou recolhidos |
| `terminal` | `""` | Terminal usado pelo shell, por exemplo ao abrir o `btop` (vazio = detecta, começando pelo `kitty`) |
| `fileManager`, `browser` | `""` | Ids dos `.desktop` (sem o sufixo) escolhidos em Configurações › Aplicativos; vazio = o padrão do sistema |
| `theme` | `"morello"` | Tema ativo (nome da pasta do tema; o seletor de temas escreve aqui) |
| `wallpaper`, `wallpaperDir` | `""`, `"~/Pictures/Wallpapers"` | Papel de parede atual e a pasta de onde vêm os papéis de parede |
| `matugenMode`, `matugenScheme` | `"dark"`, `"scheme-tonal-spot"` | Modo (`dark` ou `light`) e variante do Matugen (`scheme-…`) das cores geradas do papel de parede; o seletor de temas escreve aqui |
| `dnd` | `false` | Não Perturbe (silencia os avisos flutuantes) |
| `wallpaperEnabled` | `true` | `false` se preferir outro programa de papel de parede |
| `hyprBorders` | `true` | Pinta as bordas das janelas com a cor do tema (a mudança vale na próxima troca de tema; desligado, as bordas voltam às cores padrão do Hyprland no próximo login ou `hyprctl reload`) |
| `favoriteApps` | `[]` | Aplicativos favoritos do lançador (ids dos `.desktop`, ex.: `firefox`) |
| `launcherFavoritesOnly` | `true` | O lançador abre listando só os favoritos (`false` = todos os aplicativos) |
| `lockCommand` | `pidof hyprlock \|\| hyprlock` | Comando de bloqueio |
| `audioApp` | `pavucontrol` | App de configuração avançada de som |
| `nightLight` | `false` | Luz noturna ligada (o clique do meio no ícone de tela também alterna) |
| `nightLightTemp` | `4500` | Temperatura da luz noturna (K) |
| `statsCpu`, `statsMem`, `statsGpu`, `statsVram`, `statsDisk` | `true`, `true`, `false`, `false`, `false` | O que o widget Recursos mostra na barra (também na engrenagem do painel) |
| `statsDiskMount` | `"/"` | Armazenamento mostrado na barra, pelo ponto de montagem |
| `processSort` | `"cpu"` | Ordem do Gerenciador de Processos: `cpu`, `mem` ou `name` (os títulos das colunas escrevem aqui) |
| `keyboard` | `{}` | Layouts e atalho de alternância escolhidos na janela de teclado (vazio = usa o que o Hyprland já tem) |
| `input` | `{}` | Mouse e touchpad escolhidos nas Configurações, por exemplo `{ "sensitivity": 0.3, "tpTap": true }`; chave ausente = o valor do `hyprland.lua` |

O arquivo guarda ainda `themeWallpapers` (o papel de parede de cada tema), `monitorRules` (as telas confirmadas no widget de tela) e `appUsage` (o uso do lançador). O próprio shell os mantém; não é preciso editá-los.

**Opções extras de uma tela.** Cada regra de `monitorRules` tem o modo, a posição e a escala (`"DP-1": "2560x1440@165,0x0,1.25"`). Para ligar algo que o widget de tela não oferece, acrescente pares `chave,valor` depois da escala, como na sintaxe antiga do Hyprland: `"2560x1440@165,0x0,1.25,bitdepth,10"` liga a cor em 10 bits e `,vrr,2` o VRR só em tela cheia. As chaves aceitas são os campos do `hl.monitor`: `bitdepth`, `vrr`, `cm`, `icc`, `transform`, `sdr_eotf`, `sdrbrightness`, `sdrsaturation`, `sdr_min_luminance`, `sdr_max_luminance`, `min_luminance`, `max_luminance`, `max_avg_luminance`, `supports_hdr` e `supports_wide_color`; outras são ignoradas. O widget mantém esses pares quando você troca a resolução, a taxa ou a escala. Eles passam a valer na próxima confirmação no widget ou depois de copiar a regra para o `monitors.lua` e recarregar o Hyprland.

## 6. Levando o tema a outros programas

A cada troca de tema são gerados em `~/.local/state/kortex/`:

- `colors.sh` — variáveis de shell (`source` em scripts)
- `colors.css` — `@define-color` para GTK/wofi etc.
- `hyprland-colors.conf` — variáveis (`$kortex_accent`, `$kortex_accent2`, `$kortex_bg`, `$kortex_bg_alt`, `$kortex_fg`, `$kortex_fg_bright`, `$kortex_fg_dim`, `$kortex_muted`, `$kortex_red`, `$kortex_yellow`), lidas pelo `hyprlock`
- `hyprland-colors.lua`: a mesma paleta como uma tabela do Lua (`accent`, `accent2`, `bg`, `bg_alt`, `fg`, `fg_bright`, `fg_dim`, `muted`, `red`, `yellow`, no formato `rgb(rrggbb)`), lida pelo `hyprland.lua`
- `kitty-theme.conf` — cores do Kitty (veja *Terminal* abaixo)
- `current-theme` — link para a pasta do tema (útil para ler o `colors.toml` ou o `icons.theme` do tema)

**Tela de bloqueio.** O `hyprlock` usa as cores do tema ativo: o `~/.config/hypr/hyprlock.conf` que o `arch-setup.sh` cria começa com valores padrão (Morello) e depois faz `source = ~/.local/state/kortex/hyprland-colors.conf`, então cada troca de tema vale no próximo bloqueio (fundo, relógio, campo de senha, contorno em degradê e as cores de verificação e erro). Se você já tinha um `hyprlock.conf` (o instalador não sobrescreve), use as variáveis nele:

```ini
# valores padrão: valem se o arquivo do tema ainda não existir
$kortex_accent = rgb(686868)
$kortex_accent2 = rgb(393939)
$kortex_bg = rgb(222222)
$kortex_bg_alt = rgb(343434)
$kortex_fg_bright = rgb(ffffff)
$kortex_red = rgb(7c7c7c)
$kortex_yellow = rgb(a0a0a0)
source = ~/.local/state/kortex/hyprland-colors.conf

background {
    color = $kortex_bg
}
label {
    color = $kortex_fg_bright
}
input-field {
    outer_color = $kortex_accent $kortex_accent2 45deg
    inner_color = $kortex_bg_alt
    font_color = $kortex_fg_bright
    check_color = $kortex_yellow
    fail_color = $kortex_red
}
```

Os valores padrão vêm antes do `source`, que os sobrescreve com os do tema. Sem o arquivo do tema, o `hyprlock` só registra um aviso e usa os padrões. (Exemplo resumido: o modelo completo, com relógio e tamanhos, é o que o `arch-setup.sh` grava.)

**Terminal (Kitty).** O Kitty é o terminal padrão e acompanha o tema: a cada troca, o shell grava `~/.local/state/kortex/kitty-theme.conf` (`scripts/kitty-theme.sh`, chamado pelo `theme-apply.sh`) e manda os Kitty abertos recarregarem a configuração, então as janelas já abertas mudam de cor na hora. O `~/.config/kitty/kitty.conf` que o `arch-setup.sh` cria termina com `include ~/.local/state/kortex/kitty-theme.conf`; se você já tinha um `kitty.conf`, o instalador só acrescenta essa linha (com backup) e, se você usa o `install.sh`, acrescente-a você mesmo, **por último**, para o tema prevalecer sobre outras cores. Sem a linha, ou antes de o shell gerar o arquivo, o Kitty usa as cores dele e não dá erro.

A paleta vem das cores do tema: fundo, texto, seleção, cursor no acento, vermelho, verde, amarelo, azul, magenta e ciano nas 16 cores ANSI (as versões "brilhantes" repetem as cores normais, exceto preto e branco). Em tema claro, "preto" e "branco" se invertem para continuarem legíveis. Se o `colors.toml` do tema traz as cores de terminal (`color0` a `color15`, `cursor`, `selection_foreground` e `selection_background`), elas valem por cima da paleta gerada. Para mudar outra coisa (fonte, atalhos), edite o `kitty.conf` **antes** da linha `include`; o `kitty-theme.conf` é reescrito a cada troca.

**Terminal translúcido e com desfoque.** O Kitty vem com o fundo a 85% de opacidade e com desfoque, igual em qualquer tema; mude em *Configurações › Aparência › Terminal* (opacidade de 30% a 100% e desfoque ligado ou desligado; vale na hora, inclusive nos Kitty abertos). A opacidade vai para o `~/.local/state/kortex/kitty-window.conf` (`background_opacity`), que o `kitty-theme.conf` inclui, então a linha `include` do `kitty.conf` é a mesma de antes. O desfoque é do Hyprland, não do Kitty: ele desfoca o que aparece por trás de qualquer janela translúcida (`decoration.blur.enabled`, ligado no `hyprland.lua` que o instalador cria). Desligar o desfoque grava uma regra `no_blur` para a classe `kitty` em `~/.local/state/kortex/hyprland-terminal.lua`, que o `hyprland.lua` carrega, e o Kortex manda o Hyprland recarregar a configuração para valer nas janelas abertas. Um `background_opacity` escrito no seu `kitty.conf` **depois** da linha `include` prevalece sobre o das Configurações; antes dela, o das Configurações vale. Só o Kitty é tratado.

Outros terminais não são tocados automaticamente; use o gancho do tema (abaixo). Para abrir um comando no terminal, o shell usa `scripts/term.sh`, que já trata a diferença do Kitty (ele não tem `-e`: o comando vem direto depois das opções).

Se existir o executável `~/.config/kortex/hooks/theme-set`, ele é chamado com `<nome> <pasta-do-tema> <pasta-de-estado>`. Exemplo para o Alacritty (o Kitty já é tratado pelo shell):

```bash
#!/usr/bin/env bash
# no alacritty.toml:  [general]  import = ["~/.config/alacritty/theme.toml"]
. "$3/colors.sh"
printf '[colors.primary]\nbackground = "%s"\nforeground = "%s"\n' "$KORTEX_BG" "$KORTEX_FG" \
    > ~/.config/alacritty/theme.toml
```

**Monitor do sistema (btop).** O `btop` acompanha o tema: a cada troca, `scripts/btop-theme.sh` (chamado pelo `theme-apply.sh`) grava `~/.config/btop/themes/kortex.theme` com as cores do tema (texto, acento nos destaques, na linha selecionada e nos nomes dos processos, contornos na cor apagada, degradês de CPU e temperatura até o vermelho, memória em verde, azul, amarelo e vermelho, rede em ciano e magenta) e manda os `btop` abertos recarregarem (`SIGUSR2`), então eles mudam de cor na hora. O fundo fica vazio de propósito: o `btop` usa o do terminal, que já tem a cor do tema e a opacidade das Configurações. O tema `kortex` só é escolhido no `~/.config/btop/btop.conf` se nenhum outro foi (sem o arquivo, sem a linha `color_theme` ou com o `Default`); se você escolheu outro tema no menu do `btop`, ele é respeitado, e para voltar ao do Kortex basta escolher `kortex` lá. Não edite o `kortex.theme`, que é reescrito a cada troca: copie-o com outro nome e escolha a cópia.

**Navegador (Firefox).** O Firefox acompanha o tema na interface (abas, barras, campo de endereço, menus e painéis) e nas páginas internas (nova aba, `about:…`, configurações); os sites ficam como estão. Ele não aceita um tema de extensão sem assinatura da Mozilla nem lê as cores do tema GTK, então o Kortex usa o `userChrome.css` e o `userContent.css` do perfil: `scripts/firefox-setup.sh` instala `chrome/kortex-chrome.css` e `chrome/kortex-content.css` no perfil padrão (o do bloco `[Install…]` do `profiles.ini`, em `~/.mozilla/firefox` ou `~/.config/mozilla/firefox`), põe um `@import` no início do `userChrome.css` e do `userContent.css` (criando-os ou preservando o que já existe, com cópia `.bak-kortex-…`) e liga `toolkit.legacyUserProfileCustomizations.stylesheets` no `user.js` (o `prefs.js` não é tocado). A cada troca de tema o `theme-apply.sh` chama `scripts/firefox-theme.sh`, que regrava `chrome/kortex-colors.css` (as cores e se o tema é claro ou escuro). **O Firefox só lê esses arquivos ao abrir: a troca vale na próxima vez que ele iniciar** (o Kortex não o fecha). O `arch-setup.sh` roda o `firefox-setup.sh` se o Firefox já estiver instalado. Num Arch limpo o perfil só existe depois que o Firefox abre pela primeira vez; por isso o `theme-apply.sh` também roda `firefox-setup.sh --auto`, que configura o perfil padrão que ainda não tem o Kortex. Assim, depois da primeira abertura do Firefox, basta trocar de tema ou reiniciar o shell (e então reabrir o Firefox). Para desfazer: `firefox-setup.sh --remove`, que anota o perfil em `~/.local/state/kortex/firefox-off` para o Kortex não o religar sozinho; rodar `firefox-setup.sh` de novo religa e apaga a anotação. Se um update do Firefox mudar o nome das variáveis, o arquivo a ajustar é `kortex/firefox/kortex-chrome.css`.

**Apps do GNOME (GTK4/libadwaita e GTK3).** Nautilus, Calculadora, Editor de Texto e os demais apps GTK4/libadwaita acompanham o tema. Com o `adw-gtk-theme` instalado (`sudo pacman -S adw-gtk-theme`, já incluído no `arch-setup.sh`), os apps GTK3 (Visualizador de Documentos, Discos, `nwg-look`…) e os GTK4 sem libadwaita (Controle de Volume) também acompanham: o Kortex escolhe o tema GTK `adw-gtk3-dark` ou `adw-gtk3` (`gsettings` `gtk-theme`, conforme o tema seja escuro ou claro), que dá a esses apps o visual do libadwaita e lê as mesmas cores. Os temas embutidos do GTK usam cores fixas, por isso sem o `adw-gtk-theme` esses apps ficam no Adwaita padrão. `scripts/gnome-setup.sh` põe um `@import` no início de `~/.config/gtk-4.0/gtk.css` e de `~/.config/gtk-3.0/gtk.css` (criando-os ou preservando os seus, com cópia `.bak-kortex-…`) e escolhe o esquema de cores `kortex` no Editor de Texto; a cada troca de tema o `theme-apply.sh` chama `scripts/gnome-theme.sh`, que regrava `~/.config/gtk-4.0/kortex-colors.css` (as variáveis de cor do libadwaita: janela, barra de título, barras laterais, cartões, menus, acento, sucesso, aviso e erro) e `~/.config/gtk-3.0/kortex-colors.css` (as mesmas cores como `@define-color`, que é o que o adw-gtk3 lê no GTK3), gera o esquema `~/.local/share/gtksourceview-5/styles/kortex.xml` (fundo, seleção e a sintaxe com as cores da paleta do tema) e ajusta o **esquema claro/escuro do sistema** (`gsettings` `color-scheme`), o tema GTK (`gtk-theme`, só com o `adw-gtk-theme`) e o `style-variant` do editor. O libadwaita só respeita as variáveis do `:root` (o `@define-color` sozinho dá cores erradas). Os valores anteriores do `gsettings` ficam em `~/.local/state/kortex/gnome-original.txt`, e `gnome-setup.sh --remove` desfaz tudo. Apps já abertos só mudam ao serem reabertos, exceto o claro/escuro, que o libadwaita segue ao vivo. Como o `color-scheme` é do sistema, ele também vale para outros programas (por exemplo, o Firefox informa aos sites que você prefere o escuro). Se você ligou essa integração antes de o Kortex cobrir o GTK3, rode `gnome-setup.sh` de novo: ele só acrescenta o que falta e guarda o `gtk-theme` que você usava. Se outro programa trocar o tema GTK (o `nwg-look`, por exemplo), os apps GTK3 deixam de seguir o Kortex até a próxima troca de tema. Apps Qt e Electron (VLC, Obsidian, Spotify) não são cobertos.

**Tela de login (SDDM).** O `arch-setup.sh` instala o SDDM com o tema próprio do Kortex (`kortex/sddm/`, copiado para `/usr/share/sddm/themes/kortex`): relógio, data, campo de senha com contorno em degradê (o mesmo desenho do `hyprlock`), escolha de usuário e de sessão, layout do teclado, aviso de Caps Lock e botões de suspender, reiniciar e desligar. As cores são as do tema ativo: a cada troca de tema o shell grava o `theme.conf.user` do tema do SDDM (`scripts/sddm-colors.sh`, chamado pelo `theme-apply.sh`), e a tela de login usa essas cores no próximo boot ou logout. O arquivo pertence ao seu usuário, então isso não pede senha. O tamanho da interface acompanha a altura da tela, sem configurar escala. Sem o arquivo, valem as cores do Morello.

Para instalar ou reinstalar só a tela de login (por exemplo, se você usou `install.sh` em vez do `arch-setup.sh`):

```bash
bash ~/.config/quickshell/kortex/scripts/sddm-setup.sh
```

O script instala o pacote `sddm` se faltar, copia o tema, ativa o serviço (`systemctl enable --force sddm`, sem `--now`: vale a partir do próximo boot), pré-seleciona a sessão *Hyprland* e remove do `~/.bash_profile`/`~/.zprofile` o bloco `kortex-autostart` que iniciava o Hyprland no tty1 (com backup ao lado; `--keep-tty-autostart` mantém). Ele pode ser rodado de novo com segurança. O papel de parede não aparece na tela de login: o SDDM roda como outro usuário e não lê a sua pasta pessoal.

Para voltar ao início direto pelo tty1: `sudo systemctl disable sddm` e recoloque no `~/.bash_profile`:

```bash
# >>> kortex-autostart >>>
if [ -z "${WAYLAND_DISPLAY:-}" ] && [ -z "${DISPLAY:-}" ] && [ "${XDG_VTNR:-0}" -eq 1 ]; then
    if command -v start-hyprland >/dev/null; then exec start-hyprland; else exec Hyprland; fi
fi
# <<< kortex-autostart <<<
```

## 7. Solução de problemas

```bash
qs -c kortex log          # log da instância em execução
qs -c kortex --no-duplicate   # inicia só se não houver outra instância rodando
qs -c kortex kill; qs -c kortex  # reiniciar por completo
```

- **Palavras como `wifi` ou `settings` no lugar dos ícones:** os ícones são a fonte Material Symbols, carregada da pasta `fonts/` do Kortex. Confira se `~/.config/quickshell/kortex/fonts/MaterialSymbolsOutlined.ttf` existe (rode o `install.sh` de novo, se não existir) e **reinicie o shell por completo** (`qs -c kortex kill` e depois `qs -c kortex`): arquivos novos só são reconhecidos ao iniciar, não numa recarga. Um quadrado no botão do Arch (lançador) significa que falta `ttf-jetbrains-mono-nerd`: instale e rode `fc-cache -f`.
- **O Firefox ou os apps do GNOME não mudaram de cor:** eles só leem as cores ao abrir, então feche e abra de novo. Se ainda assim não mudar, rode `bash ~/.config/quickshell/kortex/scripts/firefox-setup.sh` (o Firefox precisa ter sido aberto uma vez; o Kortex já tenta isso sozinho a cada troca de tema, exceto num perfil desligado com `--remove`) ou `.../gnome-setup.sh`; ambos aceitam `--remove` para desfazer. O Firefox é configurado no perfil padrão; num perfil extra, passe a pasta dele: `firefox-setup.sh ~/.mozilla/firefox/<perfil>`. Se só os apps GTK3 ou o Controle de Volume ficaram sem o tema, confira se o `adw-gtk-theme` está instalado e se `gsettings get org.gnome.desktop.interface gtk-theme` mostra `adw-gtk3-dark` ou `adw-gtk3`. O Firefox é configurado no perfil padrão; num perfil extra, passe a pasta dele: `firefox-setup.sh ~/.mozilla/firefox/<perfil>`.
- **O tema Matugen diz que o Matugen não está instalado, ou as cores não mudam:** instale com `sudo pacman -S matugen` (o shell só percebe ao reabrir o seletor de temas). Para ver o motivo de uma falha, rode `bash ~/.config/quickshell/kortex/scripts/matugen-generate.sh <imagem> dark scheme-tonal-spot -` (o `-` no fim é o modo de prévia, que não grava nada): ele imprime a paleta ou uma linha com o erro.
- **Excluir um papel de parede diz que não foi possível:** a exclusão usa a Lixeira (`gio trash`); se ela falhar (por exemplo, numa pasta sem lixeira disponível), o arquivo não é apagado.
- **O terminal não ficou translúcido ou desfocado:** a opacidade precisa do `include` do `kitty-theme.conf` no `kitty.conf` (seção 4, *Terminal*) e de nenhum `background_opacity` depois dele; o desfoque precisa do `kortex_load("hyprland-terminal.lua")` no `hyprland.lua` (seção 3; o instalador já o põe) e de `decoration.blur.enabled` ligado no Hyprland. Ao desligar o desfoque, o Hyprland recarrega a configuração: se houver erro, `hyprctl configerrors` mostra.
- **Os painéis ficaram translúcidos, mas sem desfoque:** o desfoque é do Hyprland e precisa de `decoration.blur.enabled` ligado na sua configuração (o `hyprland.lua` do instalador já traz) e da opção *Desfoque dos painéis* ligada. `hyprctl layers` mostra as camadas `kortex-…`; `qs -c kortex log` mostra a recusa, se o Hyprland não aceitar a regra.
- **Brilho não aparece:** seu usuário precisa estar no grupo `video` (`sudo usermod -aG video $USER`) ou o monitor é externo sem suporte a DDC.
- **Notificações não chegam:** outro daemon (mako/dunst/swaync) ainda está rodando.
- **Clima vazio ou com erro:** a previsão vem do Open-Meteo (`api.open-meteo.com`) e, no modo automático, a localização vem de `ipinfo.io`. Se a detecção falhar (VPN, rede restrita), defina a cidade no botão *Cidade* do clima. Quando o serviço não responde (o Open-Meteo às vezes fica sobrecarregado), o Kortex tenta de novo sozinho em 1, 2, 5 e 10 minutos e depois a cada 15, até conseguir, e o painel mostra a hora da próxima tentativa; o botão de atualizar no painel tenta na hora. Para nomes repetidos use `Cidade, Estado` (estado/país em português).
- **Um dispositivo Bluetooth não pareia (o painel volta para *Clique para parear* ou mostra *Falha ao parear*):** o pareamento passa pelo agente do Kortex (`scripts/bt-agent.py`, que precisa de `python-dbus` e `python-gobject`; sem eles, o painel avisa). Coloque o dispositivo em modo de pareamento e clique nele no painel: mouses e fones são aceitos sozinhos; quando o dispositivo mostra um código, o painel pede para conferir e aceitar, e num teclado ele mostra o código para digitar. Um pedido de pareamento que você não iniciou abre o painel e só é aceito com o seu clique. O motivo de uma falha aparece em `journalctl -u bluetooth -b` (`No agent available` = o agente não está rodando: confira `qs -c kortex log`).
- **Não consigo digitar num campo dentro de um popup da barra:** popups não recebem o teclado do Wayland. Campos de texto ficam em janelas próprias (lançador, temas, cidade do clima, senha e configurações de rede, teclado e idioma).
- **Definir o idioma ou gravar o teclado no sistema não faz nada:** essas ações precisam de um agente do polkit rodando para pedir a senha (`systemctl --user start hyprpolkitagent`). Sem ele, o comando falha e a janela mostra o motivo.
- **O Hyprland acusou erro de teclado ou o layout ficou em `US`:** o `arch-setup.sh` grava o `kb_layout` e o `kb_variant` da tabela `input` do `hyprland.lua` a partir do layout X11 do `localectl` (se não houver, do `KEYMAP` do console) e só aceita códigos que existem no xkeyboard-config; um código desconhecido é ignorado, com aviso no resumo final, e o padrão é `us`. Corrija na janela de *Teclado* (vale já e se repete a cada início do shell) ou edite essa tabela `input`; para valer também no console e na tela de login, use *Gravar no Sistema* na mesma janela.
- **A tela de login não aparece depois de ativar o SDDM:** use `Ctrl+Alt+F3`, entre com seu usuário e rode `start-hyprland` (ou `sudo systemctl disable sddm` para voltar ao início pelo tty). O log do SDDM está em `journalctl -b -u sddm`. O greeter roda no Xorg, que o pacote `sddm` já traz como dependência.
- **A tela de login não muda de cor com o tema:** confira se `/usr/share/sddm/themes/kortex/theme.conf.user` pertence ao seu usuário (`ls -l`) e se `/etc/sddm.conf.d/` não tem outro arquivo com `Current=` escolhendo outro tema. Rodar `sddm-setup.sh` de novo corrige a posse do arquivo.
- **Escolhi um explorador ou terminal e o atalho abre outro:** um arquivo do Hyprland carregado depois do `hyprland.lua` (por exemplo o de uma ferramenta gráfica) pode redefinir o atalho, e o dele prevalece. Confira com `hyprctl binds | grep -i -A2 "key: E"`.
- **Os atalhos das áreas 6 a 10 sumiram:** um `hyprctl reload` apaga o que foi criado ao vivo; o Kortex os recria em instantes. Se não voltarem, confira `qs -c kortex log`.
- **O layout volta ao anterior depois de um `hyprctl reload`:** o shell reaplica a sua escolha em instantes; se não reaplicar, confira `qs -c kortex log`.
- **O widget Energia diz que os modos estão indisponíveis:** instale e ative o serviço (`sudo pacman -S power-profiles-daemon && sudo systemctl enable --now power-profiles-daemon`) e abra o painel de novo. Se o TLP estiver instalado, os dois conflitam: fique com um só.
- **O botão UEFI reinicia normalmente, sem abrir o utilitário:** esse botão pede ao firmware (`systemctl reboot --firmware-setup`) que abra o utilitário de configuração UEFI no próximo boot; em máquinas antigas sem UEFI (BIOS legado) ou sem esse suporte do firmware, o `systemd` ignora o pedido e reinicia do jeito normal. Confira com `busctl call org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager CanRebootToFirmwareSetup` (`"yes"` = suportado).

## Estrutura

```
kortex/
├── shell.qml            ponto de entrada
├── services/            singletons: tema, animações, rede, brilho, clima, notificações…
├── widgets/             componentes reutilizáveis
├── fonts/               fonte dos ícones (Material Symbols) e licença
├── modules/bar          barra e seus popups
├── modules/launcher     lançador
├── modules/themes       seletor de temas e papéis de parede
├── modules/language     janela de teclado e idioma
├── modules/settings     janela de Configurações do Kortex (páginas de aparência, animações, barra, aplicativos, sessão, geral e sobre)
├── modules/network      editor de conexões e janela de senha do Wi‑Fi
├── modules/weather      janela da cidade do clima
├── modules/display      janela de teste da resolução, taxa e escala
├── modules/screenshot   menus e janelas de salvar da captura e da gravação de tela
├── modules/clickaway    camada que fecha os popups ao clicar fora
├── modules/processes    Gerenciador de Processos
├── modules/notifications
├── modules/osd          aviso rápido de volume, brilho, Caps Lock e Num Lock
├── modules/wallpaper
├── firefox/             CSS do Firefox (interface e páginas internas)
├── matugen/             modelo do Matugen (correspondência das cores Material com as do Kortex) e as cores fixas de cada modo
├── sddm/                tema da tela de login (SDDM)
├── shaders/             efeitos da troca do papel de parede (o .frag e o .qsb compilado, que é o que o Quickshell carrega)
├── scripts/             auxiliares em bash e o agente de pareamento Bluetooth, bt-agent.py (inclui theme-apply.sh, icon-theme.sh, open-app.sh, apps-apply.sh, kitty-theme.sh, btop-theme.sh, terminal-apply.sh, firefox-setup.sh, firefox-theme.sh, gnome-setup.sh, gnome-theme.sh, matugen-generate.sh, screenshot.sh, screenrecord.sh, sddm-setup.sh e sddm-colors.sh)
└── themes/              temas embutidos
```

## Desenvolvimento

Para mexer no código: a arquitetura, as convenções e como verificar uma mudança estão em `CLAUDE.md` e na pasta `docs/`, na raiz do repositório (elas não vão para a pasta instalada).

## Licença

O Kortex é software livre, distribuído sob a **GNU General Public License, versão 3** (GPL-3.0); o texto completo está em [`LICENSE`](LICENSE). A fonte dos ícones (Material Symbols, do Google) tem licença própria, Apache-2.0, em `kortex/fonts/LICENSE-MaterialSymbols.txt`. Algumas animações (o aviso de volume em pílula, a marca das áreas de trabalho, a contagem dos avisos, a troca do papel de parede por shader, a cascata do lançador e os indicadores de carregamento) foram adaptadas de ideias do [dhrruvsharma/shell](https://github.com/dhrruvsharma/shell), também GPL-3.0; cada arquivo diz de onde veio a ideia.
