# Oh My Zsh
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
plugins=(git)
source "$ZSH/oh-my-zsh.sh"

# Prompt and paths
eval "$(starship init zsh)"
export PATH="$HOME/.local/bin:$PATH"
export PATH="/usr/local/opt/postgresql@18/bin:$PATH"
export PATH="/opt/homebrew/bin:$PATH"

alias ros='apptainer run -B /run/user/$UID $HOME/Downloads/itr.sif'
