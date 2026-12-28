# Dotfiles

Mes fichiers de configuration, gérés avec [chezmoi](https://www.chezmoi.io/), pour :

- **Linux/WSL** (Ubuntu) : `.bashrc`, `.tmux.conf`/`.tmux-18.conf`, `.vimrc`, `.inputrc`, config nvim complète
- **Windows** : VS Code (`settings.json`, `keybindings.json`, snippets, css) et Windows Terminal
- **Git Bash** (sur Windows) : `.bashrc`, `.vimrc` (les mêmes fichiers que Linux/WSL, voir plus bas)
- **Devcontainers / Codespaces** : appliqué automatiquement au démarrage, voir plus bas

## Structure du repo

Le *source state* chezmoi vit dans `home/` (déclaré par le fichier `.chezmoiroot`), pour garder ce `README.md` et `install.sh` hors de `$HOME`. Dans `home/` :

- `home/.chezmoi.toml.tmpl` : génère la config chezmoi et détecte/demande le type de machine (`chassis`) : `wsl`, `linux`, `windows-gitbash` ou `devcontainer`.
- `home/.chezmoiignore` : exclut les fichiers non pertinents pour le `chassis` détecté (ex. pas de tmux sous Git Bash, pas les configs Windows sous WSL).
- `dot_*` → fichiers `~/.xxx` classiques (bashrc, vimrc, inputrc, tmux).
- `dot_config/nvim/...` → config nvim **complète et autonome** (`init.lua`, `lua/config`, `lua/plugins`, `lazy-lock.json`), basée sur lazy.nvim (plus de base LazyVim). Thème tokyonight transparent, notes style Foam (`lua/config/notes.lua`, lit les templates du vault `.foam/templates`), marksman pour le LSP markdown (installé via mise).
- `dot_config/vscode-dotfiles/` et `dot_config/windows-terminal/` : copies canoniques des configs Windows, gérées par chezmoi sous `$HOME` puis liées vers leur emplacement réel (`%APPDATA%\Code\User`, le dossier `LocalState` de Windows Terminal) par `run_link-windows-files.sh` — ces emplacements sont hors de `$HOME`, donc hors de portée directe de chezmoi.
  - **Script en bash, pas en PowerShell** : certains postes pro bloquent les scripts PowerShell. `run_link-windows-files.sh` tourne dans Git Bash, grâce à `[interpreters.sh] command = "bash"` ajouté par `.chezmoi.toml.tmpl` sous Windows.
  - **Lien physique (hard link)** : aucun droit particulier requis sur NTFS (même disque), tout changement est vu des deux côtés. **Sinon**, le script fait une **copie** : à chaque `chezmoi apply`, le fichier modifié le plus récemment écrase l'autre — une édition faite dans VS Code est donc récupérée dans le repo (visible via `chezmoi diff`, à committer) au lieu d'être écrasée. Dans ce mode, une modif faite dans VS Code n'est prise en compte par chezmoi qu'après un `chezmoi apply`.
  - `.gitattributes` force les fins de ligne LF pour les `.sh` et `dot_bashrc` (sinon `autocrlf` sous Windows casse bash avec des `\r`).
- `dot_wslconfig` → `~/.wslconfig` (réglages WSL2 globaux).

## Installation sur une nouvelle machine

```sh
git clone git@github.com:issamsisbane/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

`install.sh` installe `chezmoi` si besoin (vers `~/.local/bin`), puis lance `chezmoi init --apply`. Le type de machine est détecté automatiquement (WSL via le noyau, Windows via l'OS) ; si l'environnement ne peut pas être détecté, il te sera demandé une seule fois.

Sur Windows natif (pour Git Bash + VS Code + Windows Terminal), lancer la même commande depuis PowerShell ou Git Bash avec le binaire chezmoi natif Windows.

Une fois initialisé, les mises à jour se font avec :

```sh
chezmoi update   # git pull + apply
# ou, après avoir édité un fichier directement dans ~/dotfiles/home :
chezmoi apply
```

**Sous Windows (Git Bash)**, si `.chezmoi.toml.tmpl` a changé (c'est le cas quand l'interpréteur `.sh` est ajouté), lancer `chezmoi init` avant `apply` pour régénérer la config chezmoi :

```sh
cd ~/dotfiles && git pull
chezmoi init
chezmoi apply
```

## Usage au quotidien

- `link-windows-files.sh` est un script `run_` simple (pas `run_once_`/`run_onchange_`) : il n'a **aucun état "déjà appliqué" mémorisé**, exprès, pour se relancer à *chaque* `chezmoi apply` et refaire la vérification hardlink/sync à chaque fois (voir ci-dessus). Du coup `chezmoi diff`/`chezmoi apply` l'affichent systématiquement, même quand il n'y a rien de nouveau à faire — ce n'est pas un signe de problème. Pour un diff plus lisible qui ne montre que les vrais fichiers :
  ```sh
  chezmoi diff --exclude=scripts
  ```
- Au tout premier `apply` sur une machine qui a déjà des dotfiles existants (cas normal), chezmoi demande confirmation avant d'écraser chaque fichier (`.bashrc has changed since chezmoi last wrote it?`) : c'est sa protection standard contre l'écrasement accidentel, pas une erreur. Répondre `a` (all-overwrite) accepte le remplacement pour ce fichier et les suivants sans redemander. Une fois ce premier `apply` passé, les `apply` suivants n'ont plus besoin de `--force`.

## Cohérence nvim / VS Code / terminal

- **Thème** : tokyonight (variante moon) dans nvim, transparent pour laisser voir le fond du terminal. Dans VS Code, extension `enkia.tokyo-night` (thème actif « Tokyo Night Storm ») plus des surcharges dans `settings.json` pour reprendre les couleurs de nvim : syntaxe du code (`editor.tokenColorCustomizations`, valables pour tous les thèmes), fonds de l'interface (`workbench.colorCustomizations`, limités à « Tokyo Night Storm »). Une variante plus claire est appliquée à **tous les thèmes clairs** via la clé `[*Light*]` (tout thème dont le nom contient « Light »).
- **Windows Terminal** : thème One Half Dark (fourni avec Windows Terminal, fond `#282C34`).
- **Raccourcis** : leader `Espace` des deux côtés. `Espace Espace` (fichiers), `Espace /` (grep), `Espace f b/r/c`, `Espace n d/n/l` (notes), `Espace r n`, `Espace t m`, `Espace g g`, `gd`/`gr`/`K`. Dans nvim : `Alt+e` oil, `Alt+g` lazygit, `Espace n w/m` (notes semaine/mois). Dans VS Code : `Ctrl+j/k` pour naviguer dans Ctrl+P, la palette et les suggestions. Les raccourcis `Espace …` de VS Code ne marchent que dans un éditeur en mode normal ; leurs équivalents **globaux** (partout : explorateur, terminal, panneaux) sont sur `Alt` : `Alt+o` fichiers, `Alt+/` grep, `Alt+b` buffers, `Alt+r` récents, `Alt+t` thème, `Alt+d` note du jour, `Alt+n` nouvelle note, `Alt+m` aperçu markdown (en plus de `Alt+e` explorateur, `Alt+g` git, `Alt+x` extensions).
- **Profils Windows Terminal portables** : WSL utilise `wsl.exe ~` (distribution par défaut), Git Bash utilise `"source": "Git"` (détection automatique de Windows Terminal) : pas de chemin ni de paquet propre à une machine.

## Dépannage

- **`chezmoi apply` échoue sur un poste où PowerShell est bloqué** : ce dépôt n'utilise plus de script PowerShell. Vérifier que `chezmoi init` a été relancé après le `git pull` (voir plus haut).
- **`mise` introuvable sous Git Bash** : le `.bashrc` l'active seulement s'il existe dans `~/.local/bin` (ou le PATH). Sans installeur PowerShell, télécharger `mise-<version>-windows-x64.zip` depuis les releases GitHub et copier `mise.exe` dans `~/.local/bin`.
- **Thème / extensions VS Code absents sur une machine** : les extensions s'installent par machine (utilisateur), pas par dossier. `extensions.json` ne fait que les recommander ; sous Windows, `chezmoi apply` les installe (script `install-vscode-extensions.sh`, relancé quand `extensions.json` change). À la main : `code --install-extension <id>` (ex. `enkia.tokyo-night`, qui contient Tokyo Night, Storm et Light).
- **Couleurs ou profils Windows Terminal par défaut** : la copie de `~/.config/windows-terminal/settings.json` a probablement été écrasée par une version plus récente générée par Windows Terminal (règle « le plus récent gagne »). La restaurer :
  ```sh
  cd ~/dotfiles && git checkout home/dot_config/windows-terminal/settings.json && git pull
  chezmoi apply --force ~/.config/windows-terminal/settings.json
  chezmoi apply
  ```

## Devcontainers / Codespaces

Pas de configuration à faire par projet : les réglages `dotfiles.repository` / `dotfiles.targetPath` / `dotfiles.installCommand` dans les settings VS Code (gérés ici dans `home/dot_config/vscode-dotfiles/settings.json`) font que VS Code clone automatiquement ce repo dans `~/dotfiles` et exécute `install.sh` à chaque création de devcontainer/Codespace, sans prompt (le chassis `devcontainer` est forcé non-interactivement).

## Hors scope

- `obsidian/` : config du vault Obsidian, toujours gérée manuellement (pas de chezmoi).
- `.gitconfig` : non versionné ici (diffère entre machines perso/pro).
