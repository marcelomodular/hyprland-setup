# Atalhos — Hyprland

`SUPER` = tecla Windows/Command

## Apps

| Atalho | Ação |
|---|---|
| `SUPER + Q` | Abrir terminal (kitty) |
| `SUPER + E` | Abrir gerenciador de arquivos (nautilus) |
| `SUPER + D` | Abrir launcher (wofi) |
| `SUPER + V` | Alternar janela flutuante |
| `SUPER + F` | Tela cheia |
| `SUPER + M` | Sair do Hyprland |

## Fechar janela

| Atalho | Ação |
|---|---|
| `SUPER + SHIFT + Q` | Matar janela ativa |

## Sistema

| Atalho | Ação |
|---|---|
| `SUPER + L` | Bloquear tela (hyprlock) |
| `SUPER + N` | Alternar modo noturno monocromático |
| `SUPER + SHIFT + M` | Menu logout/reboot/suspend (wlogout) |
| `SUPER + M` | Sair direto do Hyprland |
| `SUPER + SHIFT + V` | Histórico de clipboard |

## Screenshots

| Atalho | Ação |
|---|---|
| `SUPER + PRINT` | Screenshot da área → anotar (swappy) |
| `SUPER + SHIFT + PRINT` | Screenshot da tela toda → anotar |

## Mídia e brilho (teclas dedicadas)

| Tecla | Ação |
|---|---|
| `Vol+` / `Vol-` | Volume cima/baixo |
| `Mute` | Mutar/desmutar |
| `Fn + brilho` | Brilho da tela |

## Workspaces

| Atalho | Ação |
|---|---|
| `SUPER + 1` a `SUPER + 0` | Ir para workspace 1–10 |
| `SUPER + SHIFT + 1` a `SUPER + SHIFT + 0` | Mover janela ativa para workspace 1–10 |

> Workspaces não "fecham" — ficam vazias e somem. Feche as janelas dentro delas ou mova as janelas para fora.

## Navegação entre janelas

| Atalho | Ação |
|---|---|
| `SUPER + ALT + ←` | Focar janela à esquerda |
| `SUPER + ALT + →` | Focar janela à direita |
| `SUPER + ALT + ↑` | Focar janela acima |
| `SUPER + ALT + ↓` | Focar janela abaixo |
| `SUPER + SHIFT + ALT + ←` | Mover janela ativa para a esquerda |
| `SUPER + SHIFT + ALT + →` | Mover janela ativa para a direita |

## Mouse

| Atalho | Ação |
|---|---|
| `SUPER + arrastar` (botão esquerdo) | Mover janela |
| `SUPER + arrastar` (botão direito) | Redimensionar janela |
| Scroll do mouse na waybar | Trocar de workspace |
| `SUPER + botão do meio` (terminal) | Colar |

## Configuração

- Arquivo principal: `~/.config/hypr/hyprland.conf`
- Barra (waybar): `~/.config/waybar/config` + `style.css`
- Recarregar após editar: `hyprctl reload`
