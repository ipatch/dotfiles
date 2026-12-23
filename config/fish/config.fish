# NOTE: ipatch, current (2024 to present) global config.fish - single file
#--
# NOTE: ipatch, editing this file in neovim is less than ideal
# ie. most vim navigation does not work ie. [[ or ]]
# i blame you 😑 tree-sitter
# https://github.com/ram02z/tree-sitter-fish
#--
# old non tree-sitter vim syntax file
# https://github.com/dag/vim-fish
#--
# - [x] TODO: fix the below setup errors for init setup
# cat: /home/brewer/.config/fish/right_prompt_state: No such file or directory
# abbr: Unknown option “--set-cursor=%”
# abbr: Unknown option “--set-cursor=%”
#---------------------
# - [ ] TODO: attempt to group all homebrew related entries
# - [x] TODO: get code folds working for the love of GOD
    # - i think setting the ft to fish has helped some
# - [x] TODO: properly highlight the word `NOTE:`
    # - installed a ts parser designed for keywords such as NOTE: and TODO:
# - [ ] TODO: look at ruby related tree-sitter files for inspiration
# - [ ] TODO: update `pthrm` func to rm path entries based the number index ie.
# ... `pathrm 1,2,3` instead of copypastaing the entire path entries
# - [ ] TODO: make little shell alias / abbr to rm homebrew from PATH

if status is-interactive

  set current_user (id -un)
  # NOTE: ipatch, local var for defining OS specific settings
  if [ "$current_user" = "mobile" ]
	  set -gx os (/var/jb/usr/bin/uname)
	  set -gx LANG en_US.UTF-8
	  set -gx LC_ALL en_US.UTF-8
  else
	  set -gx os (/usr/bin/uname)  
  end

  # interactive commands can go here
  alias gs='git status'
  alias l='ls -lah'
  alias ffprobe='ffprobe -hide_banner'
  alias ffmpeg='ffmpeg -hide_banner'
  alias pgrep='pgrep -i'
  alias pthrm='fish.rm.path'

  # $USER tooling / homebrew / set local env var `bp`
  if [ -d $HOME/homebrew ]
    set -gx bp "$HOME/homebrew"
    eval ($bp/bin/brew shellenv)
  else if [ -d /home/linuxbrew/.linuxbrew ]
    set -gx bp "/home/linuxbrew/.linuxbrew"
    eval ($bp/bin/brew shellenv)
  else if [ -d /usr/local/Homebrew ]
    set -gx bp "/usr/local"
    eval ($bp/bin/brew shellenv)
  else if [ -d /opt/homebrew ]
    set -gx bp "/opt/homebrew"
    eval ($bp/bin/brew shellenv)
  end

  # $USER tooling / homebrew / homebrew specific aliases
  alias bp312="$bp/opt/python@3.12/bin/python3.12"
  alias bp312pip="$bp/opt/python@3.12/bin/pip3.12"
  #---
  alias bp313="$bp/opt/python@3.13/bin/python3.13"
  alias p313="$bp/opt/python@3.13/bin/pip3.13"
  alias bp313p="$bp/opt/python@3.13/bin/pip3.13"
  #---
  alias bp314="$bp/opt/python@3.14/bin/python3.14"

  abbr -a -- bp312sp "cd $bp/lib/python3.12/site-packages"

  # fish specific env vars
  set -gx fish_greeting ""
  set -gx fish_emoji_width 2 # NOT COMPATIBLE with fish <= 2.7.1

  # NOTE: ipatch, below env var will break fuzzy match for `git add`
  # set -gx fish_complete_path show_matching

  #------------------------------------------------------------
  # Load the right prompt state
  # TODO: requires theme-neolambda
  # TODO: conditionally set var if fish theme is neolambda
  set -gx display_right_prompt (cat ~/.config/fish/right_prompt_state)

  # *nix & macos env vars
  set -gx XDG_CONFIG_HOME $HOME/.config
  # GPG key signing
  set -gx GPG_TTY (tty)
  # start ssh agent
  if not set -q SSH_AUTH_SOCK
    eval (ssh-agent -c) > /dev/null
  end

  # $USER tooling / sre / ghidra
  # TO BAD! https://github.com/NationalSecurityAgency/ghidra/pull/2529
  # /opt/ghidra/support/launch.properties
  # set -gx GHIDRA_ROOT "$XDG_CONFIG_HOME/.ghidra"

  # $USER tooling / gnu-coreutils / ls colors, set after XDG_CONFIG_HOME
  if test -f $XDG_CONFIG_HOME/dir_colors/.dir_colors
    eval (dircolors $XDG_CONFIG_HOME/dir_colors/.dir_colors | head -n 1 | sed 's/^LS_COLORS=/set -x LS_COLORS /;s/;$//')
  end

  # $USER tooling / js / node / nvm
  set -gx NVM_DIR "$HOME/.config/nvm"
  # .. / rust / deno
  set -gx DENO_INSTALL "$HOME/.deno"

  # $USER tooling / python / venv / fish shell related
  # NOTE: ipatch, TODO: only disable this if fish theme is setup to print the prompt
  set -gx VIRTUAL_ENV_DISABLE_PROMPT 1

  # $USER tooling / ruby / rvm
  # NOTE: ipatch, not sure if env var is compat with rvm, rbenv, homebrew etc etc
  set -gx GEM_HOME "$HOME/.gem"

  # $USER tooling / ruby / rbenv
  # i manually add $HOME/.rbenv/{shims,bin} to my local $paths var below
  # JUST SAY NO!
  #----------------------------
  # rbenv init -
  # eval "$(rbenv init -)"

  # $USER env vars
  # TODO: ipatch, set vars based different system setups
  if test -w /opt/code
    set -gx code "/opt/code"
  end

  if test (id -un) = capin
    if test -d /opt/code/dotfiles
      set -gx dots "/opt/code/dotfiles"
    else if test -d /opt/code/dotfiles-capin
      set -gx dots "/opt/code/dotfiles"
    end
  else if test (id -un) = brewer
    set -gx dots "/opt/code/dotfiles-brewer"
  else
    set -gx code "$HOME/code"
    # NOTE: ipatch, this dir differs on various systems
    set -gx dots "$HOME/code/dotfiles-ipatch"
  end

  set -gx archdots "$dots/jobs/Linux/arch"
  set -gx github "$code/git/github"
  set -gx ghforks "$code/git/github/forks"
  set -gx ltmp "$HOME/ltmp"
  set -gx hb "$HOME/homebrew"

  # determine homebrew prefix
  if test -d /usr/local/Homebrew
    set hb_prefix /usr/local/Homebrew
  else if test -d "$HOME/homebrew"
    set hb_prefix "$HOME/homebrew"
  end

  if set -q hb_prefix
    set -gx hbfc "$hb_prefix/Library/Taps/freecad/homebrew-freecad"
    set -gx us05 "$hb_prefix/Library/Taps/ipatch/homebrew-us-05"
  end

  set -gx nvims "$HOME/.config/nvim/sessions"
  set -gx nsesh "$HOME/.config/nvim/sessions"
  set -gx nses  "$HOME/.config/nvim/sessions"

  # app env vars / homebrew
  # $bp/Library/Homebrew/env_config.rb
  set -gx HOMEBREW_EDITOR "nvim"
  set -gx HOMEBREW_DEVELOPER 1
  set -gx HOMEBREW_NO_ANALYTICS 1
  set -gx HOMEBREW_NO_AUTO_UPDATE 1
  set -gx HOMEBREW_NO_AUTOREMOVE 1
  set -gx HOMEBREW_NO_GITHUB_API 1
  # set -gx HOMEBREW_NO_INSTALLED_DEPENDENTS_CHECK 0
  set -gx HOMEBREW_NO_INSTALL_CLEANUP 1
  set -gx HOMEBREW_NO_INSTALL_FROM_API 1
  set -gx HOMEBREW_DISPLAY_INSTALL_TIMES 1
  set -gx HOMEBREW_VERBOSE 1
  set -gx HOMEBREW_DOWNLOAD_CONCURRENCY 8
  # NOTE: ipatch, my custom homebrew env var using my custom branch of homebrew/brew
  set -gx HOMEBREW_KEEP_TMP 1
  set -gx HOMEBREW_USE_TMP  1
  # HOMEBREW_NO_VERIFY_ATTESTATIONS=1

  # TODO: need to adjust this for asahi linux m1
  set -gx HOMEBREW_CACHE "$bp/cache"
  set -gx hbc "$bp/cache"

  # TODO: possibly getting a false positive
  # Warning: Homebrew's share was not found in your XDG_DATA_DIRS but you have
  # this variable set to include other locations.
  # Some programs like `vapigen` may not work correctly.
  # Consider adding Homebrew's share directory to XDG_DATA_DIRS like so:
  # echo 'export XDG_DATA_DIRS="/home/capin/homebrew/share:$XDG_DATA_DIRS"' >> ~/.config/fish/config.fish

  # below is required to run `brew update`
  # NOTE: the below file contains a list of env vars that can be set.
  # $bp/Library/Homebrew/env_config.rb
  if uname -a | grep -q "asahi"
    set -gx HOMEBREW_USE_RUBY_FROM_PATH 1
    # below env var breaks `brew install` now
    # set -gx HOMEBREW_NO_SANDBOX_LINUX 1 # seems to have been deprecated and possibly obsolete now
    set -gx HOMEBREW_NO_ASK 1
    export DBUS_SESSION_BUS_ADDRESS='unix:abstract=/tmp/custom_dbus_name,guid=5fe0907d81e722390f1ce02d6033ad76'
    set -gx EDITOR "nvim"
  end

  # NOTE: ipatch, for reasons above my pay grade the /tmp dir was running out of space on m1 mini running asahi
  #---
  # Check if /opt/tmp is writable
  if test -w /opt/tmp
    # If /opt/tmp is writable, set to /opt/tmp
    set -gx HOMEBREW_TEMP "/opt/tmp/homebrew"
  else if test -w /Volumes/STORAGE/ipatch/
    # NOTE: ipatch, will run out of space on cfarm104, ie. mac mini m1 ue large storage path
    set -gx HOMEBREW_TEMP "/Volumes/STORAGE/ipatch/tmp"
    # NOTE: it seems setting the cache env var will overwrite/update the prev value
    set -gx HOMEBREW_CACHE "/Volumes/STORAGE/ipatch/homebrew/cache"
    set -gx code "/Volumes/STORAGE/ipatch/code"
    set -gx dots "$code/dotfiles-ipatch"
    set -gx archdots "$dots/jobs/Linux/arch"
    set -gx github "$code/git/github"
    set -gx ghforks "$code/git/github/forks"
    set -gx ltmp "$HOME/ltmp"
    set -gx hb "$HOME/homebrew"
    set -gx hbfc "$HOME/homebrew/Library/Taps/freecad/homebrew-freecad"
  else
    # If /opt/tmp is not writable, set to $HOME/tmp
    set -gx HOMEBREW_TEMP "$HOME/tmp/homebrew"
  end

  # $USER fish abbreviations
  abbr -a -- sr 'exec fish'
  abbr -a -- fr 'exec fish'
  abbr -a -- pp 'string join \n $PATH | nl  '
  abbr -a -- lr 'ls -lrtha'
  abbr -a -- dots 'cd $dots'
  abbr -a -- gitc 'git commit -m'
  abbr -a -- gsd 'git submodule deinit -f --all'
  abbr -a -- gsu 'git submodule update --init --recursive'
  abbr -a -- gp 'git push -q'
  abbr -a -- cpv 'rsync -a --no-o --no-g -h --info=progress2 --partial'
  abbr -a -- mkdir 'mkdir -p'
  abbr -a -- d 'docker'
  abbr -a -- dkc 'docker-compose'
  abbr -a -- rmd 'rm -rf'
  abbr -a -- youdl 'yt-dlp'
  abbr -a -- ydl 'yt-dlp'
  abbr -a -- ksong 'open https://www.kntu.com/last-7-days-of-music-on-kntu/'
  abbr -a -- the.ticket  'mpv --no-video --no-resume-playback "https://playerservices.streamtheworld.com/api/livestream-redirect/KTCKAMAAC.aac"'
  abbr -a -- e 'echo'
  abbr -a -- df 'df -h'

  abbr -a -- be 'bundle exec'
  abbr -a -- sh2 'sha256sum'
  abbr -a -- htp 'http'

  # $USER / macos vm tooling / helpful
  # Split version string into major, minor, and patch components
  set fish_major (echo $FISH_VERSION | cut -d. -f1)
  set fish_minor (echo $FISH_VERSION | cut -d. -f2)
  set fish_patch (echo $FISH_VERSION | cut -d. -f3)

  # is fish shell version 3.7.0 or greater
  # NOTE: ipatch, fish on iOS prints the version ie., version 26383c63
  if test "$current_user" != "mobile"
	  if test $fish_major -ge 3; and test $fish_minor -ge 7; and test $fish_patch -ge 0
	    abbr -a --set-cursor='%' -- mpb '/opt/local/bin/%'
	  end  
  end

  # fish shell abbr / gnu+linux specific
  # NOTE: ipatch, the below cmd will nuke the $DISPLAY env var  🤷‍♂️
  #--------
  # TODO: do not load abbrs on macos systems, thinking it may be related to the below warn/err msgs
  # sudo: gid=4294967295: invalid value
  # sudo: error initializing audit plugin sudoers_audit
  #--------
  if test $os = Linux
    abbr -a -- hlp.group.reload 'echo "exec su -l $USER"'
    # NOTE: ipatch, spread below cmd across multiple lines
    abbr -a -- hlp.mnt.smb.share 'echo "sudo mount -t cifs //192.168.1.666/guest_share -o username=ozzie,password=changes,iocharset=utf8,uid=(whoami),gid=users,dir_mode=0755,file_mode=0644 /some/path/on/local/fs"'
    abbr -a -- hlp.mount.fat32 'echo "sudo mount -t vfat /dev/sdb1 ~/mnt/usb.drv/ -o rw,umask=0000"'
    abbr -a -- hlp.clear.journal 'sudo journalctl --rotate; sudo journalctl --vacuum-time=1s'

    abbr -a -- scu 'systemctl --user'
    abbr -a -- sc 'sudo systemctl'
    abbr -a -- sc.clear.journal 'sudo journalctl --rotate; sudo journalctl --vacuum-time=1s'
    abbr -a -- clear.journal 'sudo journalctl --rotate; sudo journalctl --vacuum-time=1s'
    # TODO: ipatch, below abbr probably better served as a function that can take arg for custom msgs
    abbr -a -- alert 'notify-send -t 0 doitlive'
  end

  # NOTE: ipatch, arch linux specifics
  if [ "$os" = Linux ]; and [ -x /usr/bin/pacman ]
    # TODO: only set this on gnu+linux distros
    abbr -a -- pbcopy 'xclip -selection clipboard'
    abbr -a -- pbpaste "xclip -selection clipboard -o"
    abbr -a -- yay.up.zfs 'yay -Sa --nodeps zfs-dkms zfs-utils'
    abbr -a -- ys 'yay -S'
    abbr -a -- yss 'yay -Ss'
    abbr -a -- nmc 'nmcli'

    # TODO: set more robustly
    # possible fix could be to test if the dir exists
    set -gx bp "$HOME/homebrew"

	  if test $fish_major -ge 3; and test $fish_minor -ge 7; and test $fish_patch -ge 0
      abbr -a --set-cursor='%' -- nrd 'npm run dev%'
      abbr -a --set-cursor='%' -- rnd 'npm run dev%'
    end
    abbr -a -- nrdh 'npm run dev:hot'
    abbr -a -- nr 'npm run'

    set -gx THEOS "$HOME/theos"

    # Launching VS code with code --enable-proposed-api jeanp413.open-remote-ssh allows me to use the plugin.
    alias code='code --enable-proposed-api jeanp413.open-remote-ssh'
  end


  # nice things
  if which zoxide >/dev/null
    zoxide init fish | source
  end

  # NOTE: ipatch, yay on archlinux failed to install solvespace with hb_bins first in PATH
  #--
  # REF: https://github.com/fish-shell/fish-shell/issues/2090#issuecomment-149990142
  #--
  # NOTE: ipatch, fish does not play nice with `~` use $HOME env var instead
  # NOTE: ipatch, $USER lang tooling $PATHs
  # NOTE: path entries will persist and require manual removal!!!
  #--

  # TODO: tree-sitter, query stops once a comment is reached 👻boo
  set -l paths \
    $HOME/homebrew/bin \
    $HOME/homebrew/sbin \
    $HOME/.pixi/bin \
    /opt/cross/apl/bin \
    $HOME/.local/bin \
    $HOME/.rvm/bin \
    $HOME/.rbenv/bin \
    $HOME/.rbenv/shims \
    $HOME/.bun/bin \
    $HOME/go/bin \
    # install path using the go.pkg installer on macos 10.15
    /usr/local/go/bin \
    $HOME/.cargo/bin \
    $DENO_INSTALL/bin \
    $HOME/.rvm/gems/default/wrappers \
    $HOME/.local/share/gem/ruby/3.4.0/bin \
    $HOME/.gem/ruby/3.3.0/bin \
    $HOME/.gem/ruby/3.4.0/bin \
    $code/git/local/bin \
    $code/git/local/sbin \
    $HOME/.docker/bin \
    $HOME/.local/share/nvim/mason/bin \
    # below entry should NOT be added
    $HOME/wtf/bin \
    /opt/homebrew/bin \
    /opt/homebrew/sbin \

    # nowork solargraph
    # $HOME/.gem/ruby/3.0.0/bin \
    # WARNING:  You don't have /Users/chris/.gem/ruby/3.3.0/bin in your PATH,

  if [ (whoami) != "brewmaster" ]
    set -a paths $paths /usr/local/sbin /usr/local/bin
  end

  # add below path entry if $USER is not capin
  if [ (whoami) != "capin" ]
    set -a paths $paths $bp/Homebrew/Library/Homebrew/vendor/portable-ruby/current/bin
    set -a paths $paths $bp/Library/Homebrew/vendor/portable-ruby/current/bin
  end

  for p in $paths
    if not contains $p $PATH; and test -d $p
      # append PATH entries, ie. top entry appears first in PATH
      # set -gx PATH $PATH $p

      # prepend PATH entries, so that `/usr/sbin:/usr/bin:/sbin:/bin` are the last 4 entries in the PATH
      # NOTE: the path entry order can be tested w/ the fish shell abbr `pp`
      set -gx PATH $p $PATH
    end
  end

  # NOTE: ipatch, remove entries from the PATH env var
  if [ (whoami) = "chris" ]
    # define paths to exclude
    set -l exclude_paths "/usr/local/bin" "."

    # Filter the PATH variable, excluding $exclude_paths
    set -gx PATH (for p in $PATH
      # if test $p != "/usr/local/bin"
      if not contains $p $exclude_paths
        echo $p
      end
    end)
  end
  
  # set created & updated files & directories to 664 & 775
  umask 002

  # if file exists, then load it
  if test -f $dots/config/fish/private-env-vars.fish
    source $dots/config/fish/private-env-vars.fish
  end

  # $USER functions
  function fish.rm.path --description 'remove PATH entries from $PATH'
    for arg in $argv
      if set -l index (contains -i $arg $PATH)
        set --erase PATH[$index]
      else
        echo "$arg not found in PATH:"
      end
    end
    echo "Updated PATH:"; string join \n $PATH | nl 
  end

  # TOOD: ipatch, fix, this func breaks homebrew functionality for brewmaster @ vmmojave
  function brew --description "catch common misspelling & add some goodies"
    # Check if /usr/local/bin/brew exists and is executable
    if test -x /usr/local/bin/brew && test "$USER" != "brewmaster"
      /usr/local/bin/brew $argv
      return
    end
    # NOTE: ipatch, `$bp` is an env var defined when setting up `$PATH`
    if test -f "$bp/bin/brew"
      # REF: https://stackoverflow.com/a/60607145/708807
      # thank you @faho
      switch "$argv[1]"
        case tap.ls
          echo "the $argv[2] tap provides the following formula";
          echo "---------------------------------"
          # echo "$argv[2]" # DEBUG
          if type -q jq
            # TODO: split line across multiple lines more gracefully
            command brew tap-info "$argv[2]" --json | jq -r '.[]|(.formula_names[],.cask_tokens[])'
          else
            echo "`jq` is required to output the list of formula provided the tap, install it with `brew install jq`"
            return
          end
          return;
      end

      switch "$argv[2]"
        # TODO: could be implemented better, the 2nd arg `--greddy` seems to still issue an error with brew
      case outdated --greddy
        echo "greedy NOT greddy";
        echo "---------------------------------"
        command brew outdated --greedy
        return # required, or else orig misspelling will be passed to brew
        set_color -d; printf '\n%s' 'use '; set_color -o green; echo "brew outdated --greedy"; set_color normal
      end #switch

      switch "$argv[3]"
        case cask outdated --greddy
          echo "greedy NOT greddy";
          echo "---------------------------------"
          set_color -d red; echo "`brew cask outdated --greedy obsolete`"; set_color normal
          printf "use "; set_color -o green; echo "brew outdated --greedy"; set_color normal
          command brew outdated --greedy
          set_color -d; printf '\n%s' 'use '; set_color -o green; echo "brew outdated --greedy"; set_color normal
        case "*"
          command brew $argv
      end #switch
    else
      echo "brew not found"
    end # if  test /usr/local/bin/brew
  end #function

  # TODO: function should be isolated to systems where yay is installed
  function yay --description "add a `remove` arg for yay and possibly some other goodies"
    if test "$argv[1]" = "remove"
      set -l args $argv[2..-1]
      command yay -Rns $args
    else
      command yay $argv
    end
  end

  function mkcd --description '`mkdir` then `cd` into it'
    mkdir -p $argv; and cd $argv
  end

  function omf.ensure_installed --description 'check if Oh My Fish is installed, prompt to install if not'
    set -l omf_skip_file "$XDG_CONFIG_HOME/fish/.omf_skip"

    if functions -q omf
      return
    end

    if test -f $omf_skip_file
      return
    end

    echo "Oh My Fish (omf) does not appear to be installed."
    read -l -P "Install Oh My Fish now? [y/N/never] " omf_confirm
    switch $omf_confirm
      case y Y yes Yes
        curl -L https://raw.githubusercontent.com/oh-my-fish/oh-my-fish/master/bin/install | fish
      case n N no No ''
        echo "Skipping Oh My Fish install for this session."
      case '*'
        touch $omf_skip_file
        echo "Got it, won't ask again. Remove $omf_skip_file to re-enable this prompt."
    end
  end

  omf.ensure_installed

  function vman --wraps man --description 'use vim / nvim for reading man pages'
    # col `-b` flag = don't output any backspaces
    # col `-p` flag = force uknown control sequences
    # ---
    # iconv -convert between character encodings
    # --
    # iconv `-c` flag = characters that can't be converter are
    # ...silently discarded
    # ---
    # nvim `-c` flag = run argument / command after executing nvim
    # nvim `-R` flag = open "file" in read-only mode
    # ---
    # NOTE: not loading `.vimrc` won't work because i want some bells and whistles provided by my `.vimrc`, ie. syntax highlighting.
    man $argv | col -bp | iconv -c | nvim -c 'set ft=man nomod nolist' -;
  end

  function run_posix_func
    bash -c '
      function posix_func() {
        if [ $(whoami) == 'capin' ]; then
          echo "hello capin";
        else
          echo "nope";
        fi
      }
      posix_func
      '
  end

  # func to calc sha256sum of remote file via curl
  function sharm
    if test -z "$argv[1]"
      echo "Usage: download_and_verify <url>"
      return 1
    end

    set url $argv[1]
    set filename (basename $url)
    set sha256sum_file "$filename.sha256"

    echo "Downloading file from $url..."
    curl -sSL "$url" -o "$filename"

    if test $status -ne 0
      echo "Failed to download file."
      return 1
    end

    echo "Calculating SHA256 checksum..."
    set calculated_sha256sum (shasum -a 256 "$filename" | awk '{print $1}')

    echo "SHA256 checksum: $calculated_sha256sum"

    # TODO: autocopy shasum to clipboard based on environment, ie. xclip or pbcopy

    echo "Cleaning up..."
    rm -f "$filename"

    return 0
  end

  #----------------------------------------------------------------------
  # exp setup dynamic env var for working with git branches
  #-------------
  # Function to update the current branch variable
  function update_current_branch
    if test -d .git
      set -g gcb (git rev-parse --abbrev-ref HEAD)
    else
      set -e gcb
    end
  end

  # Trigger the update when changing directories
  function on_cd --on-variable PWD
    update_current_branch
  end

  # Set up event listeners for Git commands
  function git_checkout_event --on-event fish_preexecd
    set -l cmd (commandline -opc)
    if test $cmd[1] = "git"; and test $cmd[2] = "checkout"
      update_current_branch
    end
  end

  function git_pull_event --on-event fish_preexecd
    set -l cmd (commandline -opc)
    if test $cmd[1] = "git"; and test $cmd[2] = "pull"
      update_current_branch
    end
  end

  function git_branch_event --on-event fish_preexecd
    set -l cmd (commandline -opc)
    if test $cmd[1] = "git"; and test $cmd[2] = "branch"
      update_current_branch
    end
  end
end

