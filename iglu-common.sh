# shellcheck shell=bash
# IGLU - shared functions for iglu-install, iglu-update, iglu-remove.
# This file is sourced, not executed. ASCII only.

NIXHUB_VERSION='Iglu! v1.0 - Mycelia'
REPOS=(apt dnf pacman yay paru flathub)
NIX_FLAGS=(--extra-experimental-features 'nix-command flakes')
NUR_INDEX_URL='https://raw.githubusercontent.com/nix-community/nur-search/master/data/packages.json'
FLATHUB_URL='https://dl.flathub.org/repo/flathub.flatpakrepo'
STATE_DIR=${XDG_STATE_HOME:-$HOME/.local/state}/iglu
UNFREE_FILE=$STATE_DIR/unfree
TMP_DIR=''

declare -A M

# ---------------------------------------------------------------- language

nh_load_messages() {
  local lang=${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}
  M=(
    [usage_install]='Usage: iglu-install <package>'
    [usage_remove]='Usage: iglu-remove <package>'
    [usage_update]='Usage: iglu-update'
    [prompt_pkg]='Package name: '
    [bad_name]='Invalid package name: %s'
    [one_pkg]='Only one package at a time.'
    [no_sudo]='Do not run this command with sudo: packages are installed per user.'
    [no_tools]='Neither nix nor flatpak was found. Nothing can be done.'
    [no_nix]='nix not found'
    [no_flatpak]='flatpak not found'
    [searching]='Searching the 6 repositories for "%s" (the first run may take a while)...'
    [package]='Package: %s'
    [r_apt]='Official NixOS (system)'
    [r_dnf]='NixOS Stable 24.11'
    [r_pacman]='Nix Community (NUR)'
    [r_yay]='Nixpkgs Master'
    [r_paru]='NixOS Unstable'
    [r_flathub]='Flathub (Flatpak)'
    [missing]='not found'
    [error]='unavailable (error)'
    [unfree]='unfree'
    [results]='%s result(s)'
    [cancel]='Cancel'
    [choose]='Choice [0-%s]: '
    [invalid]='Invalid option.'
    [cancelled]='Cancelled.'
    [not_available]='This repository has no such package to install.'
    [nowhere]='"%s" was not found in any repository.'
    [hint_search]='Tip: search by keyword with: nix search nixpkgs %s'
    [first_error]='Detail (%s): %s'
    [ask_unfree]='This package is unfree (proprietary license). Allow it? [y/N] '
    [ask_nur]='NUR is third-party code with no official review. Continue? [y/N] '
    [ask_replace]='"%s" is already installed. Replace it? [y/N] '
    [installing]='Installing %s from %s...'
    [installed]='Done: %s installed.'
    [install_fail]='Installation failed (see the message above).'
    [restored]='The previous version was restored.'
    [upd_nix]='Updating Nix packages (5 repositories)...'
    [upd_flat]='Updating Flatpak packages (Flathub)...'
    [upd_one]='Updating: %s'
    [upd_fail]='Failed to update: %s'
    [upd_ok]='Everything is up to date.'
    [upd_partial]='Finished with errors. See the messages above.'
    [skip]='Skipped: %s'
    [not_installed]='"%s" is not installed.'
    [similar]='Similar installed packages:'
    [removing]='Removing %s...'
    [removed]='Done: %s removed.'
    [remove_fail]='Could not remove %s.'
    [list_fail]='Could not read the Nix profile.'
  )
  case $lang in
    pt*)
      M+=(
        [usage_install]='Uso: iglu-install <pacote>'
        [usage_remove]='Uso: iglu-remove <pacote>'
        [usage_update]='Uso: iglu-update'
        [prompt_pkg]='Nome do pacote: '
        [bad_name]='Nome de pacote invalido: %s'
        [one_pkg]='Apenas um pacote por vez.'
        [no_sudo]='Nao use sudo neste comando: os pacotes sao instalados por usuario.'
        [no_tools]='Nem nix nem flatpak foram encontrados. Nada a fazer.'
        [no_nix]='nix nao encontrado'
        [no_flatpak]='flatpak nao encontrado'
        [searching]='Procurando "%s" nos 6 repositorios (a primeira vez pode demorar)...'
        [package]='Pacote: %s'
        [r_apt]='NixOS Oficial (sistema)'
        [r_pacman]='Comunidade Nix (NUR)'
        [missing]='nao encontrado'
        [error]='indisponivel (erro)'
        [unfree]='nao-livre'
        [results]='%s resultado(s)'
        [cancel]='Cancelar'
        [choose]='Escolha [0-%s]: '
        [invalid]='Opcao invalida.'
        [cancelled]='Cancelado.'
        [not_available]='Este repositorio nao tem o pacote para instalar.'
        [nowhere]='"%s" nao foi encontrado em nenhum repositorio.'
        [hint_search]='Dica: busque por palavra-chave com: nix search nixpkgs %s'
        [first_error]='Detalhe (%s): %s'
        [ask_unfree]='Este pacote e nao-livre (licenca proprietaria). Permitir? [s/N] '
        [ask_nur]='O NUR e codigo de terceiros sem revisao oficial. Continuar? [s/N] '
        [ask_replace]='"%s" ja esta instalado. Substituir? [s/N] '
        [installing]='Instalando %s de %s...'
        [installed]='Pronto: %s instalado.'
        [install_fail]='A instalacao falhou (veja a mensagem acima).'
        [restored]='A versao anterior foi restaurada.'
        [upd_nix]='Atualizando pacotes Nix (5 repositorios)...'
        [upd_flat]='Atualizando pacotes Flatpak (Flathub)...'
        [upd_one]='Atualizando: %s'
        [upd_fail]='Falha ao atualizar: %s'
        [upd_ok]='Tudo atualizado.'
        [upd_partial]='Terminado com erros. Veja as mensagens acima.'
        [skip]='Ignorado: %s'
        [not_installed]='"%s" nao esta instalado.'
        [similar]='Pacotes instalados parecidos:'
        [removing]='Removendo %s...'
        [removed]='Pronto: %s removido.'
        [remove_fail]='Nao foi possivel remover %s.'
        [list_fail]='Nao foi possivel ler o perfil do Nix.'
      ) ;;
    ru*)
      M+=(
        [usage_install]='Ispolzovanie: iglu-install <paket>'
        [usage_remove]='Ispolzovanie: iglu-remove <paket>'
        [usage_update]='Ispolzovanie: iglu-update'
        [prompt_pkg]='Imya paketa: '
        [bad_name]='Nedopustimoe imya paketa: %s'
        [one_pkg]='Tolko odin paket za raz.'
        [no_sudo]='Ne zapuskayte cherez sudo: pakety stavyatsya dlya polzovatelya.'
        [no_tools]='Ne naydeny ni nix, ni flatpak. Delat nechego.'
        [no_nix]='nix ne nayden'
        [no_flatpak]='flatpak ne nayden'
        [searching]='Poisk "%s" v 6 repozitoriyakh (pervyy raz mozhet byt dolgim)...'
        [package]='Paket: %s'
        [r_apt]='Ofitsialnyy NixOS (sistema)'
        [r_pacman]='Soobshchestvo Nix (NUR)'
        [missing]='ne nayden'
        [error]='nedostupen (oshibka)'
        [unfree]='nesvobodnyy'
        [results]='rezultatov: %s'
        [cancel]='Otmena'
        [choose]='Vybor [0-%s]: '
        [invalid]='Nevernyy variant.'
        [cancelled]='Otmeneno.'
        [not_available]='V etom repozitorii net takogo paketa.'
        [nowhere]='"%s" ne nayden ni v odnom repozitorii.'
        [hint_search]='Sovet: poisk po slovu: nix search nixpkgs %s'
        [first_error]='Podrobnosti (%s): %s'
        [ask_unfree]='Paket nesvobodnyy (proprietarnaya litsenziya). Razreshit? [y/N] '
        [ask_nur]='NUR - storonniy kod bez ofitsialnoy proverki. Prodolzhit? [y/N] '
        [ask_replace]='"%s" uzhe ustanovlen. Zamenit? [y/N] '
        [installing]='Ustanovka %s iz %s...'
        [installed]='Gotovo: %s ustanovlen.'
        [install_fail]='Ustanovka ne udalas (sm. soobshchenie vyshe).'
        [restored]='Predydushchaya versiya vosstanovlena.'
        [upd_nix]='Obnovlenie paketov Nix (5 repozitoriev)...'
        [upd_flat]='Obnovlenie paketov Flatpak (Flathub)...'
        [upd_one]='Obnovlenie: %s'
        [upd_fail]='Ne udalos obnovit: %s'
        [upd_ok]='Vse obnovleno.'
        [upd_partial]='Zaversheno s oshibkami. Sm. soobshcheniya vyshe.'
        [skip]='Propushcheno: %s'
        [not_installed]='"%s" ne ustanovlen.'
        [similar]='Pokhozhie ustanovlennye pakety:'
        [removing]='Udalenie %s...'
        [removed]='Gotovo: %s udalen.'
        [remove_fail]='Ne udalos udalit %s.'
        [list_fail]='Ne udalos prochitat profil Nix.'
      ) ;;
  esac
}

# say <key> [printf args]
say() { local key=$1; shift; printf "${M[$key]}\n" "$@"; }
err() { say "$@" >&2; }
die() { err "$@"; exit 1; }

# ---------------------------------------------------------------- helpers

have() { command -v "$1" >/dev/null 2>&1; }

# Appends the usual Nix directories when nix is not in PATH.
nh_fix_path() {
  have nix && return 0
  local d
  for d in ${NIXHUB_EXTRA_PATH-/run/current-system/sw/bin /nix/var/nix/profiles/default/bin "$HOME/.nix-profile/bin"}; do
    [[ -x $d/nix ]] && { PATH=$PATH:$d; return 0; }
  done
  return 0
}

nh_version() { printf 'IGLU %s\n' "$NIXHUB_VERSION"; }

nh_cleanup() {
  local pids
  pids=$(jobs -p)
  # shellcheck disable=SC2086
  [[ -n $pids ]] && kill $pids 2>/dev/null
  [[ -n $TMP_DIR ]] && rm -rf -- "$TMP_DIR"
}

# Common start-up of the three commands.
nh_init() {
  nh_load_messages
  [[ $EUID -eq 0 && -n ${SUDO_USER:-} ]] && die no_sudo
  nh_fix_path
  TMP_DIR=$(mktemp -d) || exit 1
  trap nh_cleanup EXIT
  trap 'exit 130' INT TERM
}

# Reads the package name from $1 or asks for it. Sets PKG.
nh_get_package() {
  local usage=$1; shift
  case ${1:-} in
    -h|--help) say "$usage"; exit 0 ;;
    -V|--version) nh_version; exit 0 ;;
  esac
  (( $# > 1 )) && die one_pkg
  PKG=${1:-}
  if [[ -z $PKG && -t 0 ]]; then
    read -r -p "${M[prompt_pkg]}" PKG || PKG=''
  fi
  [[ -n $PKG ]] || { err "$usage"; exit 2; }
  [[ $PKG =~ ^[A-Za-z0-9_][A-Za-z0-9_.+-]*$ ]] || die bad_name "$PKG"
}

# Numbered menu input. Sets CHOICE. Returns 1 on 0, q, empty line or EOF.
nh_choose() {
  local max=$1
  while true; do
    printf "${M[choose]}" "$max"
    read -r CHOICE || { echo; return 1; }
    case $CHOICE in ''|0|q|Q) return 1 ;; esac
    [[ $CHOICE =~ ^[1-9][0-9]?$ ]] && (( CHOICE <= max )) && return 0
    say invalid
  done
}

# Yes/no question, default no. Accepts y (en, ru) and s (pt).
nh_confirm() {
  local key=$1 answer; shift
  printf "${M[$key]}" "$@"
  read -r answer || { echo; return 1; }
  [[ $answer == [yYsS]* ]]
}

# ---------------------------------------------------------------- nix

nh_nix() { nix "${NIX_FLAGS[@]}" "$@"; }

# nh_profile <subcommand> [args]; NIXHUB_PROFILE selects another profile.
nh_profile() {
  local sub=$1; shift
  nh_nix profile "$sub" ${NIXHUB_PROFILE:+--profile "$NIXHUB_PROFILE"} "$@"
}

# "nix profile add" replaced "install" in newer releases.
nh_add_verb() {
  if nh_nix profile add --help </dev/null >/dev/null 2>&1; then echo add; else echo install; fi
}

# Flake reference that matches the running system ("apt").
nh_system_ref() {
  local version
  if grep -qs '"id": *"nixpkgs"' /etc/nix/registry.json; then
    echo nixpkgs
    return
  fi
  if have nixos-version; then
    version=$(nixos-version)
    if [[ $version == *pre* ]]; then
      echo github:NixOS/nixpkgs/nixos-unstable
      return
    elif [[ $version =~ ^([0-9]{2}\.[0-9]{2}) ]]; then
      echo "github:NixOS/nixpkgs/nixos-${BASH_REMATCH[1]}"
      return
    fi
  fi
  echo nixpkgs
}

nh_ref() {
  case $1 in
    apt)    echo "${NIXHUB_REF_APT:-$(nh_system_ref)}" ;;
    dnf)    echo "${NIXHUB_REF_DNF:-github:NixOS/nixpkgs/nixos-24.11}" ;;
    pacman) echo "${NIXHUB_REF_PACMAN:-github:nix-community/NUR}" ;;
    yay)    echo "${NIXHUB_REF_YAY:-github:NixOS/nixpkgs/master}" ;;
    paru)   echo "${NIXHUB_REF_PARU:-github:NixOS/nixpkgs/nixos-unstable}" ;;
  esac
}

# Prints "name<TAB>attrPath" for every element of the profile.
nh_profile_elements() {
  local file=$TMP_DIR/profile.json
  nh_profile list --json >"$file" || return 1
  NIXHUB_FILE=$file nh_nix eval --impure --raw --expr '
    let e = (builtins.fromJSON (builtins.readFile (builtins.getEnv "NIXHUB_FILE"))).elements;
    in builtins.concatStringsSep ""
      (map (n: "${n}\t${e.${n}.attrPath or ""}\n") (builtins.attrNames e))'
}

# ---------------------------------------------------------------- lookups
# Each lookup writes "<status>\t<info>" to $TMP_DIR/<repo>.

nh_put() { printf '%s\t%s\n' "$2" "${3:-}" >"$TMP_DIR/$1"; }

nh_eval_failed() {
  local repo=$1 log=$TMP_DIR/$1.err
  if grep -qE 'does not provide attribute|NIXHUB_NOTPKG' "$log"; then
    nh_put "$repo" missing
  else
    nh_put "$repo" error "$(grep -E 'error:' "$log" | tail -n 1 | tr '\t' ' ')"
  fi
}

# nh_lookup_attr <repo> <attribute>
nh_lookup_attr() {
  local repo=$1 attr=$2 out apply
  apply='p: if (p.type or "") != "derivation" then throw "NIXHUB_NOTPKG"
         else "${p.version or ""} ${if (p.meta.unfree or false) then "unfree" else "free"}"'
  if out=$(nh_nix eval --raw --no-write-lock-file "$(nh_ref "$repo")#$attr" \
             --apply "$apply" 2>"$TMP_DIR/$repo.err"); then
    local version=${out% *}
    nh_put "$repo" ok "${version:-?} ${out##* }"
  else
    nh_eval_failed "$repo"
  fi
}

# NUR packages live under repos.<author>.<name>, so search the public index.
# Matches are saved to $TMP_DIR/pacman.list as "attr<TAB>version license".
nh_lookup_nur() {
  local pkg=$1 list=$TMP_DIR/pacman.list
  if [[ $pkg == repos.*.* ]]; then
    nh_lookup_attr pacman "$pkg"
    if [[ $(<"$TMP_DIR/pacman") == ok* ]]; then
      printf '%s\t%s\n' "$pkg" "$(cut -f2 "$TMP_DIR/pacman")" >"$list"
      nh_put pacman ok "$(printf "${M[results]}" 1)"
    fi
    return
  fi
  if NIXHUB_PKG=$pkg NIXHUB_URL=$NUR_INDEX_URL NIXHUB_INDEX=${NIXHUB_NUR_INDEX:-} \
     nh_nix eval --impure --raw --option tarball-ttl 86400 --expr '
      let
        file = builtins.getEnv "NIXHUB_INDEX";
        src = if file != "" then file else builtins.fetchurl (builtins.getEnv "NIXHUB_URL");
        all = builtins.fromJSON (builtins.readFile src);
        want = builtins.getEnv "NIXHUB_PKG";
        last = k: let p = builtins.split "[.]" k; in builtins.elemAt p (builtins.length p - 1);
        hit = k: (all.${k}.pname or "") == want || last k == want;
        line = k: "${builtins.substring 4 (builtins.stringLength k) k}\t"
          + "${all.${k}.version or "?"} ${if (all.${k}.meta.unfree or false) then "unfree" else "free"}\n";
      in builtins.concatStringsSep "" (map line (builtins.filter hit (builtins.attrNames all)))
     ' >"$list" 2>"$TMP_DIR/pacman.err"; then
    local count
    count=$(wc -l <"$list")
    if (( count > 0 )); then
      nh_put pacman ok "$(printf "${M[results]}" "$((count))")"
    else
      nh_put pacman missing
    fi
  else
    nh_eval_failed pacman
  fi
}

# Prints --user or --system for the Flathub remote, adding it when absent.
nh_flathub_scope() {
  local scope
  for scope in --user --system; do
    if flatpak remotes "$scope" --columns=name 2>/dev/null | grep -qx flathub; then
      echo "$scope"
      return 0
    fi
  done
  flatpak remote-add --user --if-not-exists flathub "$FLATHUB_URL" >&2 || return 1
  flatpak update --user --appstream flathub >&2 || true
  echo --user
}

# Matches are saved to $TMP_DIR/flathub.list as "app-id<TAB>version".
nh_lookup_flathub() {
  local pkg=${1,,} list=$TMP_DIR/flathub.list line id name version remotes last
  local exact=() partial=()
  if ! have flatpak; then nh_put flathub error "${M[no_flatpak]}"; return; fi
  if ! nh_flathub_scope >"$TMP_DIR/flathub.scope" 2>"$TMP_DIR/flathub.err" ||
     ! flatpak search --columns=application,name,version,remotes "$pkg" \
         >"$TMP_DIR/flathub.raw" 2>>"$TMP_DIR/flathub.err"; then
    nh_put flathub error "$(tail -n 1 "$TMP_DIR/flathub.err")"
    return
  fi
  while IFS= read -r line; do
    [[ $line == *$'\t'* ]] || continue          # "No matches found" has no tab
    line=${line//$'\t'/$'\x1f'}                 # keeps empty columns in place
    IFS=$'\x1f' read -r id name version remotes <<<"$line"
    [[ $remotes == *flathub* ]] || continue
    last=${id##*.}
    if [[ ${id,,} == "$pkg" || ${last,,} == "$pkg" || ${name,,} == "$pkg" ]]; then
      exact+=("$id"$'\t'"${version:-?}")
    else
      partial+=("$id"$'\t'"${version:-?}")
    fi
  done <"$TMP_DIR/flathub.raw"
  local all=("${exact[@]}" "${partial[@]}")
  if (( ${#all[@]} )); then
    printf '%s\n' "${all[@]:0:8}" >"$list"
    nh_put flathub ok "$(printf "${M[results]}" "$(wc -l <"$list")")"
  else
    nh_put flathub missing
  fi
}

# Runs the 6 lookups in parallel.
nh_search_all() {
  local pkg=$1 repo
  if have nix; then
    for repo in apt dnf yay paru; do nh_lookup_attr "$repo" "$pkg" & done
    nh_lookup_nur "$pkg" &
  else
    for repo in apt dnf pacman yay paru; do nh_put "$repo" error "${M[no_nix]}"; done
  fi
  nh_lookup_flathub "$pkg" &
  wait
}

# ---------------------------------------------------------------- unfree list

nh_unfree_add() {
  mkdir -p -- "$STATE_DIR" && { grep -qxF -- "$1" "$UNFREE_FILE" 2>/dev/null || echo "$1" >>"$UNFREE_FILE"; }
}

# True for "name" or "name-N" of a recorded unfree package.
nh_is_unfree() {
  [[ -f $UNFREE_FILE ]] || return 1
  grep -qxF -- "$1" "$UNFREE_FILE" || { [[ $1 =~ ^(.+)-[0-9]+$ ]] && grep -qxF -- "${BASH_REMATCH[1]}" "$UNFREE_FILE"; }
}
