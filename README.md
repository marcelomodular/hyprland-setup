# hyprland-setup

Instalação pronta do setup Hyprland para Debian, clonada deste repositório.

## Uso

```bash
git clone <url-do-repo> hyprland-setup
cd hyprland-setup
./install.sh
```

Se o repositório ainda estiver só local:

```bash
git clone /home/warlock/Documentos/hyprland-setup hyprland-setup
cd hyprland-setup
./install.sh
```

O script:

- ativa `trixie-backports` no Debian 13;
- instala Hyprland, Waybar, Fuzzel, Wofi, Kitty, Nautilus, Dunst, Wlogout e dependências;
- copia as configs para `~/.config` e `~/.local`;
- instala a fonte `Symbols Nerd Font Mono`;
- ajusta automaticamente monitor/backlight quando possível.

## Opções

```bash
./install.sh --dry-run     # mostra o que faria, sem alterar nada
./install.sh --monitor eDP-1
./install.sh --help
```

## Depois de instalar

1. Saia da sessão atual.
2. No gerenciador de login, escolha **Hyprland**.
3. Se algo não subir:

```bash
hyprctl configerrors
waybar
```

## O que é copiado

```text
files/.config/hypr/       hyprland.conf, hypridle.conf, hyprlock.conf, hyprpaper.conf
files/.config/waybar/     barra e estilos dia/noite
files/.config/fuzzel/     launcher principal
files/.config/wofi/       estilos do clipboard
files/.local/bin/         appmenu, nightmode, clipmenu
files/.local/share/fonts/ SymbolsNerdFontMono-Regular.ttf
```

Atalhos principais: `SUPER+Q` terminal, `SUPER+D` launcher, `SUPER+M` sair, `SUPER+SHIFT+M` menu de sessão.
