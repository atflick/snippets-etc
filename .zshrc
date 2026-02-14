# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# PATHS
# export HOME=/mnt/c/Users/AndyFlickinger
export PATH=$HOME/bin:$HOME/usr/local/bin:$PATH
# export PATH="$HOME/opt/git/bin:$PATH"
export PATH=$HOME/usr/bin:$PATH
export PATH=$HOME/home/aflickinger:$PATH
# export PATH="$PATH:$HOME/AppData/Local/Programs/Microsoft VS Code/bin"

# export PATH="$PATH:/mnt/c/Windows/System32"
export PATH="$PATH:/mnt/c/Program Files (x86)/Microsoft Visual Studio/2019/Professional/MSBuild/Current/Bin"
export PATH="$PATH:/mnt/c/Program Files/dotnet"
export PATH="$PATH:/mnt/c/Users/AndyFlickinger/.dotnet"
alias dotnet=dotnet.exe
export PATH="$PATH:/mnt/c/Program Files/Microsoft Visual Studio/2022/Professional/Common7/IDE/Extensions/Microsoft/Azure Storage Emulator"
alias az=azurite.exe
# export PATH="$PATH:/mnt/c/php"
# Python
alias python=/usr/bin/python3.9
export PATH="$PATH:/mnt/c/Users/AndyFlickinger/.pydrivers"
# dbup
export PATH="$PATH:/mnt/c/Code/navigator/db"
alias dbup=db.Update.exe
# NVM
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
# ZSH stuff
export ZSH=$HOME/.oh-my-zsh
ZSH_THEME="powerlevel10k/powerlevel10k"
plugins=(
    docker
    git
    pyenv
)
ZSH_DISABLE_COMPFIX=true
source $ZSH/oh-my-zsh.sh

# ALIASES
alias editzsh="cd ~ && code .zshrc"
alias sourcezsh="source $HOME/.zshrc"
alias ..='cd ../'
alias ...='cd ../../'
alias ....='cd ../../../'
alias .....='cd ../../../../'
alias ls='ls -hF --color=tty'

# PROJECT STUFF
alias c='cd /mnt/c'
alias gocode='c && cd code'
alias benefits='gocode && cd applications && code benefits.code-workspace'
alias navigator='gocode && cd navigator && code .'
alias public='gocode && cd applications && code public-site.code-workspace'
alias msbuild='MSBuild.exe'

# GIT STUFF
alias commit='git add . && git commit -m'
alias gitrecent="git for-each-ref --count=10 --sort=-committerdate refs/heads/ --format='%(refname:short)'"
alias pull='git pull --rebase'
alias push='git push'
alias co='git checkout'
alias gm='git merge'
alias pullmain='git fetch origin main:main'
alias pullnext='git fetch origin next:next'
alias gr='git reset --hard head'
alias gc='git clean -f'

gitrecentco() {
    if ! [ -x "$(command -v fzf)" ]; then
        branches=()
        git for-each-ref --shell --count=10 --sort=-committerdate refs/heads/ --format='ref=%(refname:short)'| \
        while read entry
        do
            eval "$entry"
            branches+=("$ref")
        done
        PS3='Enter # to checkout branch: '
        select opt in $branches
        do

            branch=$opt
            break
        done
    else
        branch=$(git for-each-ref --count=10 --sort=-committerdate refs/heads/ --format='%(refname:short)'| fzf --header 'Checkout recent branch')
    fi
    echo "Checking out $branch"
    git checkout $branch && git pull
}
alias grc=gitrecentco

copull() {
    if [ -z "$1" ]; then
        echo "Must provide branch name"
        return 1
    fi

    local branch_name="$1"

    # Checkout the specified branch
    git checkout "$branch_name"
    if [ $? -ne 0 ]; then
        echo "Failed to checkout branch $branch_name"
        return 1
    fi

    # Pull latest changes from the remote repository
    git pull
    if [ $? -ne 0 ]; then
        echo "Failed to pull latest changes for branch $branch_name"
        return 1
    fi

    echo "Checked out branch $branch_name and pulled latest changes"
}

# create branch from a navigator tag, e.g.  branchtag 560 feature/my-thing
branchtag() {
    local tag="navigator-$1.0.0"
    local branch_name="$2"
    git checkout -b $branch_name tags/$tag
}

# for manual conflict resolution between source branch and target branch, e.g. resolve my-branch next
resolve() {
    co $2
    pull
    gm --no-ff --no-commit $1
}

# Docker
alias dc='docker-compose'
# alias dd='docker container kill $(docker ps -q)'

# DB UP

db_up() {
    install=$1
    current_directory=$(pwd);
    cd /mnt/c/Code/navigator/db
    chmod +x db.Update.exe
    ./db.Update.exe "installs/benefits_$install.sql"
    cd "$current_directory";
}

# dbup that will search for an install file given a string
dbupf() {
    current_directory=$(pwd);
    install=$(find /mnt/c/code/navigator/db/installs -type f -regex ".*$1.*.sql" | fzf --header Install | grep -o -E "installs\/[ -~]*")
    echo $install
    cd /mnt/c/Code/navigator/db
    chmod +x db.Update.exe
    ./db.Update.exe "$install"
    cd "$current_directory"
}

# RUNNING APPS

function run_benefits {
    rm -rf $HOME/kestrel/benefits.pid
    local arg="${1:-run}"
    cd /mnt/c/code/navigator/applications/benefits/app.benefits
    dotnet $arg --launch-profile Kestrel --property WarningLevel=0
}

function run_employee {
    rm -rf $HOME/kestrel/employee.pid
    local arg="${1:-run}"
    cd /mnt/c/code/navigator/applications/employee
    dotnet $arg --launch-profile Kestrel --property WarningLevel=0
}

function run_exports {
    rm -rf $HOME/kestrel/exports.pid
    local arg="${1:-run}"
    cd /mnt/c/code/navigator/applications/exports
    dotnet $arg --launch-profile Kestrel --property WarningLevel=0
}

# run identity in the background
function run_identity {
    rm -rf $HOME/kestrel/identity.pid
    local arg="${1:-run}"
    cd /mnt/c/code/navigator/applications/en.identityserver/En.IdentityServer
    dotnet $arg --launch-profile Kestrel > $HOME/kestrel/identity.log 2>&1 &
    echo $! > $HOME/kestrel/identity.pid
    echo 'Identity Server now running'
    tail -f $HOME/kestrel/identity.log
}

function kill_identity {
    kill $( < $HOME/kestrel/identity.pid )
    echo killed identity kestrel server
}

function kill_benefits {
    kill $( < $HOME/kestrel/benefits.pid )
    echo killed benefits kestrel server
}

alias rb=run_benefits
alias ree=run_employee
alias rexp=run_exports
alias kb=kill_benefits
alias rkb="kb && rb"
alias tkb="tail -f $HOME/kestrel/benefits.log"

function start_emulator() (

    cd $HOME/azurite_storage

    emulator > emulator.log 2>&1 &
    echo $! > emulator.pid
    echo fired up emulator
)

# install fzf: sudo apt install fzf
# fuzzy finder sourcing for zsh
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
# echo 'Sourced correct file'
