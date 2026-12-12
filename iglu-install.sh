#!/usr/bin/env bash
# IGLU - installer. Run with: bash iglu-install.sh
# No chmod is needed. Environment: NIXHUB_BINDIR=<dir> forces the target.
set -euo pipefail

SRC_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
COMMANDS=(iglu-install iglu-update iglu-remove)
FILES=(iglu-common.sh "${COMMANDS[@]}")
MARKER='# iglu'
WORK_DIR=''

trap '[[ -z $WORK_DIR ]] || rm -rf -- "$WORK_DIR"' EXIT

lang=${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}
# t <english> <portuguese> <russian>
t() {
  case $lang in
    pt*) printf '%s\n' "$2" ;;
    ru*) printf '%s\n' "$3" ;;
    *)   printf '%s\n' "$1" ;;
  esac
}
die() { t "$@" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

extract() {
  local archive=$1 out=$2 tool
  for tool in 7z 7zz 7za 7zr; do
    have "$tool" && { "$tool" x -y "-o$out" "$archive" >/dev/null; return; }
  done
  have bsdtar && { bsdtar -xf "$archive" -C "$out"; return; }
  have nix && {
    nix --extra-experimental-features 'nix-command flakes' \
      shell nixpkgs#p7zip -c 7z x -y "-o$out" "$archive" >/dev/null
    return
  }
  return 1
}

# Uses the files next to this script, or unpacks Iglu.zip when they are absent.
locate_sources() {
  local f
  for f in "${FILES[@]}"; do
    [[ -s $SRC_DIR/$f ]] && continue
    [[ -f $SRC_DIR/Iglu.zip ]] || die \
      "Missing file: $f (and no Iglu.zip next to the installer)." \
      "Arquivo ausente: $f (e nao ha Iglu.zip junto do instalador)." \
      "Net fayla: $f (i ryadom net Iglu.zip)."
    WORK_DIR=$(mktemp -d)
    extract "$SRC_DIR/Iglu.zip" "$WORK_DIR" || die \
      "Could not extract Iglu.zip. Install 7z (p7zip)." \
      "Nao foi possivel extrair Iglu.zip. Instale o 7z (p7zip)." \
      "Ne udalos raspakovat Iglu.zip. Ustanovite 7z (p7zip)."
    SRC_DIR=$WORK_DIR
    return
  done
}

check_syntax() {
  local dir=$1 f
  for f in "${FILES[@]}"; do
    bash -n "$dir/$f" || die \
      "Syntax check failed: $f" "Erro de sintaxe: $f" "Oshibka sintaksisa: $f"
  done
}

in_path() { [[ :$PATH: == *":$1:"* ]]; }

# Order: NIXHUB_BINDIR, ~/.local/bin if in PATH, a writable /usr/local/bin
# that is in PATH, and finally ~/.local/bin (added to PATH afterwards).
choose_bindir() {
  local user_bin=$HOME/.local/bin system_bin=/usr/local/bin
  if [[ -n ${NIXHUB_BINDIR:-} ]]; then
    BINDIR=$NIXHUB_BINDIR
  elif in_path "$user_bin" && [[ -z ${SUDO_USER:-} ]]; then
    BINDIR=$user_bin
  elif in_path "$system_bin" && [[ -d $system_bin && -w $system_bin ]]; then
    BINDIR=$system_bin
  else
    [[ -z ${SUDO_USER:-} ]] || die \
      "Run the installer without sudo." "Rode o instalador sem sudo." "Zapustite ustanovku bez sudo."
    BINDIR=$user_bin
  fi
  mkdir -p -- "$BINDIR" 2>/dev/null && [[ -w $BINDIR ]] || die \
    "Cannot write to $BINDIR" "Sem permissao para escrever em $BINDIR" "Net prav na zapis v $BINDIR"
  BINDIR=$(cd -- "$BINDIR" && pwd)
}

install_files() {
  local f target mode
  for f in "${FILES[@]}"; do
    target=$BINDIR/$f
    # Keep a copy of a foreign file that has the same name.
    if [[ -e $target ]] && ! grep -q 'IGLU' "$target" 2>/dev/null; then
      mv -- "$target" "$target.bak"
      t "Backup: $target.bak" "Copia de seguranca: $target.bak" "Rezervnaya kopiya: $target.bak"
    fi
    mode=755
    [[ $f == *.sh ]] && mode=644
    install -m "$mode" -- "$SRC_DIR/$f" "$target"
  done
}

# add_line <file> <line>: idempotent; a read-only file (home-manager) is reported.
add_line() {
  local file=$1 line=$2
  grep -qxF -- "$line" "$file" 2>/dev/null && return 0
  mkdir -p -- "$(dirname -- "$file")" 2>/dev/null || true
  if { printf '\n%s\n' "$line" >>"$file"; } 2>/dev/null; then
    t "PATH added to $file" "PATH adicionado em $file" "PATH dobavlen v $file"
  else
    t "Could not edit $file. Add this line yourself: $line" \
      "Nao foi possivel editar $file. Adicione esta linha: $line" \
      "Ne udalos izmenit $file. Dobavte stroku: $line"
  fi
}

update_path() {
  in_path "$BINDIR" && return 0
  local dir line login=$HOME/.profile
  if [[ $BINDIR == "$HOME"/* ]]; then
    dir="\$HOME/$(printf '%q' "${BINDIR#"$HOME"/}")"
  else
    dir=$(printf '%q' "$BINDIR")
  fi
  line="export PATH=\"$dir:\$PATH\"  $MARKER"

  [[ -f $HOME/.bash_profile ]] && login=$HOME/.bash_profile
  add_line "$login" "$line"
  add_line "$HOME/.bashrc" "$line"
  if [[ -f $HOME/.zshrc || ${SHELL:-} == */zsh ]]; then
    add_line "${ZDOTDIR:-$HOME}/.zshrc" "$line"
  fi
  if [[ ${SHELL:-} == */fish ]]; then
    add_line "${XDG_CONFIG_HOME:-$HOME/.config}/fish/conf.d/iglu.fish" \
      "set -gx PATH \"$BINDIR\" \$PATH  $MARKER"
  fi
  t "Open a new terminal, or run now: $line" \
    "Abra um novo terminal ou rode agora: $line" \
    "Otkroyte novyy terminal ili vypolnite: $line"
}

check_environment() {
  have nix || t "Warning: nix not found. Only Flathub will work until Nix is installed." \
    "Aviso: nix nao encontrado. So o Flathub funcionara ate instalar o Nix." \
    "Vnimanie: nix ne nayden. Do ustanovki Nix rabotaet tolko Flathub."
  if have flatpak; then
    flatpak remote-add --user --if-not-exists flathub \
      https://dl.flathub.org/repo/flathub.flatpakrepo >/dev/null 2>&1 || true
  else
    t "Warning: flatpak not found. On NixOS set: services.flatpak.enable = true;" \
      "Aviso: flatpak nao encontrado. No NixOS use: services.flatpak.enable = true;" \
      "Vnimanie: flatpak ne nayden. V NixOS: services.flatpak.enable = true;"
  fi
  local c found
  for c in "${COMMANDS[@]}"; do
    found=$(PATH=$BINDIR:$PATH; command -v "$c")
    in_path "$BINDIR" && found=$(command -v "$c")
    [[ $found == "$BINDIR/$c" ]] || t "Warning: another '$c' comes first in PATH: $found" \
      "Aviso: outro '$c' vem antes no PATH: $found" \
      "Vnimanie: drugoy '$c' stoit ranshe v PATH: $found"
  done
}

main() {
  locate_sources
  check_syntax "$SRC_DIR"
  choose_bindir
  install_files
  check_syntax "$BINDIR"
  local version
  version=$(sed -n "s/^NIXHUB_VERSION='\(.*\)'$/\1/p" "$BINDIR/iglu-common.sh")
  t "IGLU $version installed in $BINDIR: ${COMMANDS[*]}" \
    "IGLU $version instalado em $BINDIR: ${COMMANDS[*]}" \
    "IGLU $version ustanovlen v $BINDIR: ${COMMANDS[*]}"
  check_environment
  update_path
}

main "$@"
