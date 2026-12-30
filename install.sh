#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$REPO_DIR/files"
DRY_RUN=0
MONITOR=""

usage() {
  cat <<'EOF'
Uso: ./install.sh [--dry-run] [--monitor NOME]

  --dry-run     mostra o que seria feito sem alterar o sistema
  --monitor     força o nome do monitor no hyprland.conf
  -h, --help    mostra esta ajuda
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --monitor) MONITOR="${2:-}"; shift 2 ;;
    --monitor=*) MONITOR="${1#--monitor=}"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "opção desconhecida: $1" >&2; usage >&2; exit 1 ;;
  esac
done

if [[ $EUID -eq 0 ]]; then
  echo "Não rode como root. Execute como seu usuário normal; o script usa sudo só para o apt." >&2
  exit 1
fi

if [[ ! -d "$SRC_DIR" ]]; then
  echo "Pasta 'files' não encontrada em $REPO_DIR" >&2
  exit 1
fi

if [[ -r /etc/os-release ]]; then
  # shellcheck disable=SC1091
  . /etc/os-release
fi
OS_ID="${ID:-}"
CODENAME="${VERSION_CODENAME:-}"

PACKAGES=(
  hyprland
  hyprpaper
  hypridle
  hyprlock
  hyprpolkitagent
  xdg-desktop-portal
  xdg-desktop-portal-hyprland
  xdg-desktop-portal-gtk
  waybar
  kitty
  nautilus
  dunst
  wlogout
  wofi
  fuzzel
  grim
  slurp
  swappy
  brightnessctl
  wl-clipboard
  cliphist
  pipewire
  pipewire-pulse
  pipewire-alsa
  libspa-0.2-bluetooth
  wireplumber
  bluez
  pavucontrol
  upower
  network-manager
  network-manager-gnome
  fonts-hack
  fonts-jetbrains-mono
  fonts-noto-mono
  fonts-noto-color-emoji
  adwaita-icon-theme
  hyprland-backgrounds
)

sudo_run() {
  if [[ $DRY_RUN -eq 1 ]]; then
    printf '[dry-run] sudo'
    printf ' %q' "$@"
    printf '\n'
  else
    sudo "$@"
  fi
}

ensure_backports() {
  [[ "$OS_ID" == "debian" && -n "$CODENAME" ]] || return 0
  if grep -Rqs "${CODENAME}-backports" /etc/apt/sources.list /etc/apt/sources.list.d 2>/dev/null; then
    return 0
  fi
  local line="deb http://deb.debian.org/debian ${CODENAME}-backports main contrib non-free non-free-firmware"
  if [[ $DRY_RUN -eq 1 ]]; then
    printf '[dry-run] echo %q | sudo tee -a /etc/apt/sources.list\n' "$line"
  else
    echo "$line" | sudo tee -a /etc/apt/sources.list >/dev/null
    echo "Backports ${CODENAME}-backports adicionado."
  fi
}

install_packages() {
  if [[ "$OS_ID" != "debian" ]]; then
    echo "Aviso: este script foi feito para Debian. Continuando mesmo assim." >&2
  fi
  if [[ "$CODENAME" != "trixie" && "$OS_ID" == "debian" ]]; then
    echo "Aviso: testado no Debian 13 (trixie). No $CODENAME o Hyprland pode vir mais antigo." >&2
  fi

  ensure_backports
  sudo_run apt-get update
  sudo_run env DEBIAN_FRONTEND=noninteractive apt-get install -y "${PACKAGES[@]}"
}

copy_files() {
  if [[ $DRY_RUN -eq 1 ]]; then
    echo "[dry-run] copiaria $SRC_DIR/. para $HOME/"
    return 0
  fi
  mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/.local/share/fonts"
  cp -a "$SRC_DIR/." "$HOME/"
  chmod +x "$HOME/.local/bin/appmenu" "$HOME/.local/bin/nightmode" "$HOME/.local/bin/clipmenu" 2>/dev/null || true
  fc-cache -fv >/dev/null 2>&1 || true
}

fix_monitor() {
  local conf="$HOME/.config/hypr/hyprland.conf"
  [[ -f "$conf" ]] || return 0

  if [[ -n "$MONITOR" ]]; then
    if [[ $DRY_RUN -eq 1 ]]; then
      echo "[dry-run] ajustaria monitor para $MONITOR"
    else
      sed -i "s|^monitor = .*|monitor = ${MONITOR}, preferred, 0x0, 1|" "$conf"
      echo "Monitor definido como $MONITOR."
    fi
    return 0
  fi

  [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]] || return 0
  command -v hyprctl >/dev/null 2>&1 || return 0

  local count detected
  count="$(hyprctl monitors 2>/dev/null | grep -c '^Monitor ' || true)"
  if [[ "$count" == "1" ]]; then
    detected="$(hyprctl monitors 2>/dev/null | awk '/^Monitor /{print $2; exit}')"
    [[ -n "$detected" ]] || return 0
    if [[ $DRY_RUN -eq 1 ]]; then
      echo "[dry-run] ajustaria monitor para $detected"
    else
      sed -i "s|^monitor = .*|monitor = ${detected}, preferred, 0x0, 1|" "$conf"
      echo "Monitor ajustado automaticamente para $detected."
    fi
  elif [[ "$count" -gt 1 ]]; then
    echo "Mais de um monitor detectado; revise manualmente a linha 'monitor =' em ~/.config/hypr/hyprland.conf."
    hyprctl monitors 2>/dev/null | awk '/^Monitor /{print "  - " $2}' || true
  fi
}

pick_backlight() {
  local d n
  local found=()
  for d in /sys/class/backlight/*; do
    [[ -d "$d" ]] || continue
    n="$(basename "$d")"
    case "$n" in acpi_video*) continue ;; esac
    found+=("$n")
  done
  if [[ ${#found[@]} -eq 0 ]]; then
    for d in /sys/class/backlight/*; do
      [[ -d "$d" ]] || continue
      found+=("$(basename "$d")")
    done
  fi
  if [[ ${#found[@]} -eq 1 ]]; then
    printf '%s\n' "${found[0]}"
  fi
}

fix_waybar_backlight() {
  local conf="$HOME/.config/waybar/config"
  [[ -f "$conf" ]] || return 0
  grep -q '"device": "intel_backlight"' "$conf" || return 0
  [[ -e /sys/class/backlight/intel_backlight ]] && return 0

  local dev
  dev="$(pick_backlight || true)"
  if [[ -n "$dev" && "$dev" != "intel_backlight" ]]; then
    if [[ $DRY_RUN -eq 1 ]]; then
      echo "[dry-run] ajustaria waybar backlight para $dev"
    else
      sed -i "s/\"device\": \"intel_backlight\"/\"device\": \"${dev}\"/" "$conf"
      echo "Backlight da waybar ajustado para $dev."
    fi
  else
    echo "Backlight da waybar não ajustado; revise 'device' em ~/.config/waybar/config."
  fi
}

fix_hypridle_keyboard_backlight() {
  local conf="$HOME/.config/hypr/hypridle.conf"
  [[ -f "$conf" ]] || return 0
  command -v brightnessctl >/dev/null 2>&1 || return 0
  brightnessctl -l 2>/dev/null | grep -q 'rgb:kbd_backlight' && return 0
  grep -q 'rgb:kbd_backlight' "$conf" || return 0

  if [[ $DRY_RUN -eq 1 ]]; then
    echo "[dry-run] comentaria bloco rgb:kbd_backlight em hypridle.conf"
  else
    sed -i '/# turn off keyboard backlight/,/^}/ s/^/# /' "$conf"
    echo "Bloco de backlight do teclado comentado em hypridle.conf."
  fi
}

main() {
  echo "== hyprland-setup =="
  if [[ $DRY_RUN -eq 1 ]]; then
    echo "Modo dry-run: nada será alterado."
  fi

  install_packages
  copy_files
  fix_monitor
  fix_waybar_backlight
  fix_hypridle_keyboard_backlight

  if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]] && command -v hyprctl >/dev/null 2>&1; then
    hyprctl reload >/dev/null 2>&1 || true
  fi

  cat <<'EOF'

Pronto. Próximos passos:
1. Saia da sessão atual e entre em 'Hyprland' no gerenciador de login.
2. Se algo não subir, rode: hyprctl configerrors
3. Se a barra não aparecer, rode: waybar
4. Teclas principais: SUPER+Q terminal, SUPER+D launcher, SUPER+M sair.
EOF
}

main
