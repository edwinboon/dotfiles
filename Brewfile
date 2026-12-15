# ---- Taps ----
tap "ankitpokhrel/jira-cli"
tap "azure/functions"
tap "carvel-dev/carvel"
tap "evangelischeomroep/eo-cli", "https://github.com/evangelischeomroep/eo-cli"
tap "microsoft/mssql-release"
tap "supabase/tap"

# ---- Shell & terminal ----
brew "direnv"
brew "eza"
brew "fzf"
brew "powerlevel10k"
brew "ripgrep"
brew "tmux"
brew "zoxide"
brew "zsh-autosuggestions"
brew "zsh-syntax-highlighting"
brew "tree"
cask "font-fira-code-nerd-font"
cask "wezterm"

# ---- Editor & git ----
brew "lazygit"
brew "neovim"
brew "gh"

# ---- Languages & package managers ----
brew "go"
brew "golangci-lint"
brew "fnm" # Node versions; see node-update in .zshrc
brew "pnpm"
cask "zulu@17" # JDK 17, picked up as JAVA_HOME in .zshrc

# ---- Databases ----
brew "microsoft/mssql-release/msodbcsql", link: false
brew "microsoft/mssql-release/mssql-tools"

# ---- Cloud & infra ----
cask "azure-cli" # moved from a formula to a cask in Homebrew
brew "azure/functions/azure-functions-core-tools@4"
brew "kapp"
brew "minikube"
brew "supabase/tap/supabase"

# ---- Work (EO) ----
brew "ankitpokhrel/jira-cli/jira-cli"
# Disabled: on Homebrew 7 the eo cask's binary is killed while Homebrew
# generates completions, so the install rolls back. install.sh installs eo
# from the GitHub release instead. Re-enable once eo-cli fixes the cask.
# cask "evangelischeomroep/eo-cli/eo"

# ---- Misc ----
brew "mkcert"
brew "pandoc"
cask "1password-cli@beta"
