[README.md](https://github.com/user-attachments/files/36253860/README.md)
```text
 _____ ____ _     _   _
|_   _/ ___| |   | | | |
  | || |  _| |   | | | |
  | || |_| | |___| |_| |
  |_| \____|_____|\___/

          I G L U !
       v1.0 — Mycelia
```

# IGLU! v1.0 — Mycelia - PORTUGUÊS | ENGLISH | РУССКИЙ (6 REPOSITÓRIOS)

`iglu-install`, `iglu-update` e `iglu-remove`: um só lugar para 5 fontes Nix e o Flathub.

[Português](#pt-br-português) | [English](#en-english) | [Русский](#ru-русский)

![Iglu logo](iglu-logo.webp)

![Iglu banner](iglu-banner.webp)

---

## [PT-BR] Português

### 1. Instalação

```bash
git clone https://github.com/nixosmadeeasier/Iglu
cd Iglu
bash iglu-install.sh
```

Não precisa de `chmod +x` nem de `sudo`. Se o instalador avisar que alterou o `PATH`, abra um novo terminal.

### 2. Os 6 repositórios integrados

| Nº | Apelido   | Origem                                  |
|----|-----------|-----------------------------------------|
| 1  | `apt`     | NixOS Oficial (nixpkgs do sistema)      |
| 2  | `dnf`     | NixOS Stable Release (`nixos-24.11`)    |
| 3  | `pacman`  | Comunidade Nix (NUR)                    |
| 4  | `yay`     | Nixpkgs Master (bleeding-edge)          |
| 5  | `paru`    | NixOS Unstable (`nixos-unstable`)       |
| 6  | `flathub` | Flathub Oficial (Flatpak)               |

Os nomes `apt`, `dnf`, `pacman`, `yay` e `paru` são **apenas apelidos**: nada de Debian, Fedora ou Arch é usado.

### 3. Comandos

| Comando | O que faz |
|---------|-----------|
| `iglu-install <pacote>` | Procura nos 6 repositórios e pergunta de qual instalar |
| `iglu-update` | Atualiza tudo o que está no perfil do Nix e no Flatpak |
| `iglu-remove <pacote>` | Remove o pacote (Nix ou Flatpak) |

Os três comandos aceitam `--version`. No menu, `0`, `q` ou Enter vazio cancelam. O idioma das mensagens segue `$LANG` (`pt`, `ru`; qualquer outro usa inglês).

### 4. Requisitos

- Bash 4.4 ou mais novo e Nix 2.20 ou mais novo (as opções `nix-command` e `flakes` são ativadas pelos próprios comandos).
- Flatpak é opcional. No NixOS: `services.flatpak.enable = true;`

### 5. Avisos importantes

- **`nixos-24.11` está sem suporte desde 30/06/2025** (sem correções de segurança). Para trocar: `export NIXHUB_REF_DNF=github:NixOS/nixpkgs/nixos-26.11`
- Os pacotes ficam no perfil do usuário (`nix profile`), não no `configuration.nix`. Depois de usar `nix profile`, o `nix-env` deixa de funcionar nesse perfil.
- O **NUR** é código de terceiros sem revisão oficial; o comando pede confirmação.
- O **master** pode não ter binário em cache e compilar do zero.
- Pacotes não-livres só são instalados depois da sua confirmação.
- A primeira busca baixa várias cópias do nixpkgs e pode demorar. O GitHub limita consultas anônimas; se um repositório aparecer como `indisponivel`, tente mais tarde.
- A busca usa o nome exato do pacote. Para procurar por palavra: `nix search nixpkgs <termo>`
- Existe no nixpkgs outra ferramenta chamada `iglu-update`. O instalador avisa se ela vier antes no `PATH`.

### 6. Desinstalar o IGLU

Apague `iglu-install`, `iglu-update`, `iglu-remove` e `iglu-common.sh` da pasta mostrada na instalação (em geral `~/.local/bin`).

---

## [EN] English

### 1. Installation

```bash
git clone https://github.com/nixosmadeeasier/Iglu
cd Iglu
bash iglu-install.sh
```

No `chmod +x` and no `sudo` needed. If the installer says it changed your `PATH`, open a new terminal.

### 2. The 6 integrated repositories

| No | Alias     | Source                                  |
|----|-----------|-----------------------------------------|
| 1  | `apt`     | Official NixOS (system nixpkgs)         |
| 2  | `dnf`     | NixOS Stable Release (`nixos-24.11`)    |
| 3  | `pacman`  | Nix Community (NUR)                     |
| 4  | `yay`     | Nixpkgs Master (bleeding-edge)          |
| 5  | `paru`    | NixOS Unstable (`nixos-unstable`)       |
| 6  | `flathub` | Official Flathub (Flatpak)              |

`apt`, `dnf`, `pacman`, `yay` and `paru` are **only aliases**: nothing from Debian, Fedora or Arch is used.

### 3. Commands

| Command | What it does |
|---------|--------------|
| `iglu-install <pkg>` | Searches all 6 repositories and asks which one to install from |
| `iglu-update` | Updates everything in the Nix profile and in Flatpak |
| `iglu-remove <pkg>` | Removes the package (Nix or Flatpak) |

All three commands accept `--version`. In menus, `0`, `q` or an empty Enter cancels. Messages follow `$LANG` (`pt`, `ru`; anything else is English).

### 4. Requirements

- Bash 4.4+ and Nix 2.20+ (`nix-command` and `flakes` are enabled by the commands themselves).
- Flatpak is optional. On NixOS: `services.flatpak.enable = true;`

### 5. Important notes

- **`nixos-24.11` has been unsupported since 2025-06-30** (no security fixes). To change it: `export NIXHUB_REF_DNF=github:NixOS/nixpkgs/nixos-26.11`
- Packages go into the user profile (`nix profile`), not `configuration.nix`. Once you use `nix profile`, `nix-env` no longer works on that profile.
- **NUR** is third-party code with no official review; you are asked to confirm.
- **master** may have no cached binary and build from source.
- Unfree packages are installed only after you confirm.
- The first search downloads several copies of nixpkgs and can be slow. GitHub limits anonymous requests; if a repository shows `unavailable`, try again later.
- Search matches the exact package name. To search by keyword: `nix search nixpkgs <term>`
- nixpkgs has another tool called `iglu-update`. The installer warns if it comes first in `PATH`.

### 6. Uninstall IGLU

Delete `iglu-install`, `iglu-update`, `iglu-remove` and `iglu-common.sh` from the folder shown during installation (usually `~/.local/bin`).

---

## [RU] Русский

### 1. Установка

```bash
git clone https://github.com/nixosmadeeasier/Iglu
cd Iglu
bash iglu-install.sh
```

`chmod +x` и `sudo` не нужны. Если установщик сообщил об изменении `PATH`, откройте новый терминал.

### 2. 6 интегрированных репозиториев

| № | Псевдоним | Источник                                |
|---|-----------|-----------------------------------------|
| 1 | `apt`     | Официальный NixOS (системный nixpkgs)   |
| 2 | `dnf`     | NixOS Stable Release (`nixos-24.11`)    |
| 3 | `pacman`  | Сообщество Nix (NUR)                    |
| 4 | `yay`     | Nixpkgs Master (bleeding-edge)          |
| 5 | `paru`    | NixOS Unstable (`nixos-unstable`)       |
| 6 | `flathub` | Официальный Flathub (Flatpak)           |

`apt`, `dnf`, `pacman`, `yay` и `paru` — **только псевдонимы**: пакеты Debian, Fedora и Arch не используются.

### 3. Команды

| Команда | Что делает |
|---------|------------|
| `iglu-install <пакет>` | Ищет в 6 репозиториях и спрашивает, откуда установить |
| `iglu-update` | Обновляет всё в профиле Nix и во Flatpak |
| `iglu-remove <пакет>` | Удаляет пакет (Nix или Flatpak) |

Все три команды принимают `--version`. В меню `0`, `q` или пустой Enter — отмена. Язык сообщений зависит от `$LANG`; русский текст в терминале выводится латиницей (только ASCII).

### 4. Требования

- Bash 4.4+ и Nix 2.20+ (`nix-command` и `flakes` включаются самими командами).
- Flatpak не обязателен. В NixOS: `services.flatpak.enable = true;`

### 5. Важно

- **`nixos-24.11` не поддерживается с 30.06.2025** (нет исправлений безопасности). Заменить: `export NIXHUB_REF_DNF=github:NixOS/nixpkgs/nixos-26.11`
- Пакеты ставятся в профиль пользователя (`nix profile`), а не в `configuration.nix`. После этого `nix-env` в этом профиле не работает.
- **NUR** — сторонний код без официальной проверки; требуется подтверждение.
- Пакеты из **master** могут собираться из исходников.
- Несвободные пакеты устанавливаются только после подтверждения.
- Первый поиск скачивает несколько копий nixpkgs и может быть долгим. GitHub ограничивает анонимные запросы.
- Поиск идёт по точному имени. Поиск по слову: `nix search nixpkgs <слово>`
- В nixpkgs есть другая утилита `iglu-update`; установщик предупредит о конфликте в `PATH`.

### 6. Удаление IGLU

Удалите `iglu-install`, `iglu-update`, `iglu-remove` и `iglu-common.sh` из папки, показанной при установке (обычно `~/.local/bin`).

---

## Licença / License / Лицензия

MIT - veja [LICENSE](LICENSE).
