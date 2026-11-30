

# ========================== CLI UTILITIES ==========================

function vimex() {
    local temp_file=$(mktemp)
    vim "$temp_file"
    if [ -s "$temp_file" ]; then # Check if the file is not empty
        chmod +x "$temp_file" # Make it executable
        "$temp_file"
    else
        echo "No content to execute."
    fi
    rm "$temp_file"
}

function cursorex() {
    local temp_file=$(mktemp)
    cursor "$temp_file"
    # Wait for changes to file
    fswatch -o "$temp_file" | while read; do
      if [ -s "$temp_file" ]; then # Check if the file is not empty
          chmod +x "$temp_file" # Make it executable
          "$temp_file"
          break
      else
          echo "No content to execute."
      fi
    done
    rm "$temp_file"
}

# ==================== PERSONAL PROJECTS =====================

alias dotfiles='clone-and-cd-personal georgegillams dotfiles'
alias dotfiles-nuke='cd ~/Documents/github.com/georgegillams/ && sudo rm -rf dotfiles && git clone git@github.com:georgegillams/dotfiles.git'
alias dotfiles-save-tmux-conf='dotfiles && cp ~/.tmux.conf ./ && gaa && gcmpchore "Update TMUX conf"'
alias dotfiles-save-zshrc='dotfiles && gd && sleep 2 && gaa && gcmpchore "Update ZSHRC"'
alias dotfiles-pull-zshrc='dotfiles && gml'
alias dotfiles-save-launchd='dotfiles && cp /Library/LaunchDaemons/uk.co.georgergillams.* ./resources/Launch/LaunchDaemons && cp /Users/george.gillams/Library/LaunchAgents/uk.co.georgergillams.* ./resources/Launch/LaunchAgents/ && gd && sleep 2 && gaa && gcmpchore "Update launchd"'
alias dotfiles-save-cron='dotfiles && crontab -l > ./resources/crontab && sleep 2 && gaa && gcmpchore "Update crontab"'
alias dotfiles-save-vimrc='dotfiles && cp ~/.vimrc ./ && gaa && gcmpchore "Update VIMRC"'
alias dotfiles-edit-install-script='(dotfiles && cd system-install && c)'
alias brew-edit-install-script='dotfiles-edit-install-script'
alias dotfiles-commit-brew-script='dotfiles && gaa && gcmpchore "Update brew install script"'
alias dotfiles-save-vscode-settings='dotfiles && cp ~/Library/Application\ Support/Code/User/*.json ./vscode/ && gaa && gcmpchore "Update vscode settings"'

alias browser-scripts='clone-and-cd-personal georgegillams browser-scripts'

alias software-factory='clone-and-cd-personal georgegillams software-factory'

if [[ $setup_type == "PERSONAL_SETUP_PROFILE_1" ]]; then
  alias 1p-personal='op signin --account my || { red "If this is not working, Check: System Settings > Privacy & Security > Files and Folders > iTerm.app > Data Shared by 1Password"; false; }'

  alias gg-aws='clone-and-cd-personal georgegillams aws'

  alias on-this-day='open "https://www.timeanddate.com/on-this-day/$(date +%B| tr "[:upper:]" "[:lower:]")/$(date +%e | xargs)"'

  alias sort-phone-photos='clone-and-cd-personal georgegillams image-meta-fixer && [[ -d node_modules ]] || yarn && yarn action "$MY_PERSONAL_DRIVE/2_Areas/Photography/Camera Uploads/" "$MY_PERSONAL_DRIVE/2_Areas/Photography/iPhone photos" --fix --move'

  alias browser-scriptss='browser-scripts && yarn setup'
  alias browser-scripts-commit='browser-scripts && browser-scripts-build-readme && gaa && gcmpfeat "Update scripts"'
  alias browser-scripts-nuke='cd ~/Documents/github.com/georgegillams/ && sudo rm -rf browser-scripts && git clone git@github.com:georgegillams/browser-scripts.git'
  alias browser-scripts-build-readme='browser-scripts && yarn build:readme'
  alias browser-scripts-extension='browser-scripts && cd src/Notion\ Sidebar\ Expander/'
  alias browser-scripts-extensiono='browser-scripts-extension && npx web-ext run --firefox=/Applications/Firefox\ Developer\ Edition.app/Contents/MacOS/firefox-bin'

  alias bt='clone-and-cd-personal georgegillams backpack-transpiled'
  alias bt-nuke='cd ~/Documents/github.com/georgegillams/ && sudo rm -rf backpack-transpiled && git clone git@github.com:georgegillams/backpack-transpiled.git'
  alias bts='bt && yarn install'
  alias bt-fix-permissions='sudo chown -R $(whoami) ./'
  alias bt-pull-backpack='yarn pull-backpack:clean && git clone https://github.com/Skyscanner/backpack.git && yarn pull-backpack:changelog && (cd backpack && yarn install && yarn build && (find packages -name "node_modules" -exec rm -rf {} \; || true))'
  alias bt-ship='bts && bt-fix-permissions && bt-pull-backpack && yellow "Ready to release, Please run $(blue "yarn release:TYPE")"'

  alias r2d2-ssh-ec2='ssh ubuntu@ec2-35-178-235-11.eu-west-2.compute.amazonaws.com'
  alias zendog-ssh-ec2='ssh ubuntu@ec2-13-40-134-151.eu-west-2.compute.amazonaws.com'

  alias tgi='clone-and-cd-personal georgegillams tg-intervals'
  alias tgis='tgi'
  alias tgio='tgi && make dev'

  alias gwa='clone-and-cd-personal georgegillams webapp-boilerplate'
  alias gwa-nuke='cd ~/Documents/github.com/georgegillams/ && sudo rm -rf webapp-boilerplate && git clone git@github.com:georgegillams/webapp-boilerplate.git'
  function gwa-start-transpile-watch-in-new-tab() {
    if [[ -n "$REX_BLOCK" ]]; then
      # Keep focus here so that the caller's next command (e.g. yarn dev) stays in view
      local block
      block=$(rex window new --focus=false --json | jq -er '.block_ids[0]') || return 1
      # Give the new shell time to start before typing into it
      sleep 1
      rex send -b "$block" 'gwa && yarn gg-webapp-transpile:watch' && rex send-key -b "$block" enter
      return
    fi
    osascript -e 'tell application "iTerm" to activate' -e 'tell application "System Events" to tell process "iTerm" to keystroke "t" using command down' -e 'tell application "System Events" to tell process "iTerm" to keystroke "gwa && yarn gg-webapp-transpile:watch"' -e 'tell application "System Events" to tell process "iTerm" to key code 52'
  }
  alias gwa-start='gwa && gwa-start-transpile-watch-in-new-tab && yarn dev'
  alias gwas='gwa && PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true yarn gg-webapp-install && PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true yarn install && yarn prebuild'
  alias gwa-live-build='gwa && yarn gg-webapp-transpile && yarn gg-webapp-transpile:live'
  alias gwao='gwa && yarn dev'
  alias gwa-deploy='gwa && yarn build && zip -r build build && scp -o "StrictHostKeyChecking=no" -r ./build.zip ubuntu@www.georgegillams.co.uk:/home/ubuntu/webapp-boilerplate/'
  alias gwa-docker-build-image='gwa && docker build -t webapp-boilerplate-test -f Dockerfile.backstopjstest .'
  alias gwa-update-snapshots='gwa && ./scripts/docker/prepare.sh && ./scripts/docker/run-tests.sh --update --tty && ./scripts/docker/clean-up.sh'
  alias gwa-update-snapshots-skip-npm='gwa && ./scripts/docker/prepare.sh && ./scripts/docker/run-tests.sh --update --tty --skip-npm && ./scripts/docker/clean-up.sh'
  alias gwa-link-live-to-this-project='yellow "Ensure you are already running gwa-live-build alongside this app" && (gwa && cd gg-webapp/dist && yarn link) && yarn link @george-gillams/webapp'
  alias gwa-fix-all='gwa && run-concurrently -n test,lint,browserlist "yarn test:update" "yarn lint" "zsh -ci npx-update-browserlist-db"'

  alias cl='clone-and-cd-personal georgegillams contentful-links'
  alias cls='cl && echo "No setup required"'
  alias clo='cl && yarn dev'
  alias clbuild='cl && yarn build'

  alias cardc='clone-and-cd-personal georgegillams card-challenge'
  alias cardc-nuke='cd ~/Documents/github.com/georgegillams/ && sudo rm -rf card-challenge && git clone git@github.com:georgegillams/card-challenge.git'
  alias cardcs='cardc && PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true yarn install && yarn prebuild'
  alias cardc-deploy='cardc && yarn build && zip -r build build && scp -o "StrictHostKeyChecking=no" -r ./build.zip ubuntu@www.georgegillams.co.uk:/home/ubuntu/card-challenge/'

  alias ge='clone-and-cd-personal georgegillams georgegillams.co.uk'
  alias ge-nuke='cd ~/Documents/github.com/georgegillams/ && sudo rm -rf georgegillams.co.uk && git clone git@github.com:georgegillams/georgegillams.co.uk.git'
  alias ges='ge && PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true yarn install && yarn prebuild'
  alias geo='ge && yarn dev'
  alias ge-backup='ge && 1p-personal && node scripts/backup-production-data.js --apiKey $(op item get "AWS Private REST API Key" --vault Personal --field password --reveal --cache) --backupsLocation "$MY_PERSONAL_DRIVE/1_Projects/georgegillams.co.uk/backups"'
  alias ge-deploy='ge && yarn build && zip -r build build && scp -o "StrictHostKeyChecking=no" -r ./build.zip ubuntu@www.georgegillams.co.uk:/home/ubuntu/georgegillams.co.uk/'
  alias ge-update-snapshots='ge && ./scripts/docker/prepare.sh && ./scripts/docker/run-tests.sh --update --tty && ./scripts/docker/clean-up.sh'
  alias ge-update-snapshots-skip-npm='ge && ./scripts/docker/prepare.sh && ./scripts/docker/run-tests.sh --update --tty --skip-npm && ./scripts/docker/clean-up.sh'
  alias ge-fix-all='ge && run-concurrently -n test,lint,browserlist "yarn test -u" "yarn lint" "zsh -ci npx-update-browserlist-db"'

  alias ihh='clone-and-cd-personal georgegillams isithappyhour.net'
  alias ihhs='ihh && PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true yarn install && yarn prebuild'
  alias ihho='ihh && yarn dev'
  alias ihh-fix-all='ihh && run-concurrently -n test,lint,browserlist "yarn test -u" "yarn lint" "zsh -ci npx-update-browserlist-db"'

  alias hrp='clone-and-cd-personal georgegillams hyroxrelayplanner.com'
  alias hrps='hrp && PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true yarn install && yarn prebuild'
  alias hrpo='hrp && yarn dev'
  alias hrp-fix-all='hrp && run-concurrently -n test,lint,browserlist "yarn test -u" "yarn lint" "zsh -ci npx-update-browserlist-db"'
  alias hrp-backup='hrp && 1p-personal && node scripts/backup-production-data.js --apiKey $(op item get "AWS Private REST API Key" --vault Personal --field password --reveal --cache) --backupsLocation "$MY_PERSONAL_DRIVE/1_Projects/Hyrox Relay Planner/backups"'

  alias ggc='clone-and-cd-personal georgegillams components'
  alias ggc-nuke='cd ~/Documents/github.com/georgegillams/ && sudo rm -rf components && git clone git@github.com:georgegillams/components.git'
  alias ggcs='ggc && PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true yarn'
  alias ggco='ggc && yarn dev'
  alias ggc-update-snapshots='ggc && ./scripts/docker/snapshot-test/prepare.sh && ./scripts/docker/snapshot-test/run-tests.sh --update --tty && ./scripts/docker/snapshot-test/clean-up.sh'
  alias ggc-live-build='ggc && yarn transpile && yarn transpile:js:live'
  alias ggc-link-live-to-this-project='yellow "Ensure you are already running ggc-live-build alongside this app" && (cd node_modules/react && yarn link) && (cd node_modules/react-dom && yarn link) && (ggc && yarn link react && yarn link react-dom && cd dist && yarn link) && yarn link @george-gillams/components'
  alias ggc-fix-all='ggc && run-concurrently -n test,lint,browserlist "yarn test -u" "yarn lint:fix" "zsh -ci npx-update-browserlist-db"'

  alias sra='clone-and-cd-personal georgegillams screen-reader-adventures'
  alias sra-nuke='cd ~/Documents/github.com/georgegillams/ && sudo rm -rf screen-reader-adventures && git clone git@github.com:georgegillams/screen-reader-adventures.git'
  alias sras='sra && PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true yarn install'
  alias sra-update-snapshots='sra && ./scripts/docker/prepare.sh && ./scripts/docker/run-tests.sh --update --tty && ./scripts/docker/clean-up.sh'
  alias sra-update-snapshots-skip-npm='sra && ./scripts/docker/prepare.sh && ./scripts/docker/run-tests.sh --update --tty --skip-npm && ./scripts/docker/clean-up.sh'

  alias contraster='clone-and-cd-personal georgegillams contraster'
  alias contrasters='contraster && echo "No setup required"'
  alias contrastero='contraster && open Contraster.xcodeproj'

  alias meg='clone-and-cd-personal georgegillams my-event-guide'
  alias megs='meg && echo "No setup required"'
  alias mego='meg && open MyEventGuide.xcodeproj'

  alias boiler='clone-and-cd-personal georgegillams boiler-ai'
  alias boilers='boiler && yarn'
  alias boilero='boiler && (sleep 1 && open http://localhost:8080/logs) & yarn start'
  alias boiler-deploy='boiler && yarn build && rsync -avr -e "ssh -l pi" --exclude ".git" --exclude "node_modules" ./* pi@192.168.1.104:/home/pi/Documents/github.com/georgegillams/boiler-ai'

  alias ant='clone-and-cd-personal georgegillams ant-ics'
  alias ants='ant && yarn'
  alias anto='ant && (sleep 1 && open http://localhost:8080/logs) & yarn start'
  alias ant-deploy='ant && rsync -avr -e "ssh -l pi" --exclude ".git" --exclude "node_modules" ./* pi@192.168.0.98:/home/pi/Documents/github.com/georgegillams/ant-ics'

  alias netmon='clone-and-cd-personal georgegillams network-monitor'
  alias netmons='netmon && PUPPETEER_SKIP_DOWNLOAD=true yarn'
  alias netmono='netmon && (sleep 1 && open http://localhost:8080/logs) & yarn start'
  alias netmon-deploy='netmon && rsync -avr -e "ssh -l pi" --exclude ".git" --exclude "node_modules" ./* pi@192.168.1.96:/home/pi/Documents/github.com/georgegillams/network-monitor'
  alias netmon-backup='curl http://192.168.1.96:3001/logs-raw > "$MY_PERSONAL_DRIVE/2_Areas/Network/Network logs/$(date).txt" && curl http://192.168.1.96:3001/ips > "$MY_PERSONAL_DRIVE/2_Areas/Network/Network logs/$(date)-ips.txt"'

  alias petkit='clone-and-cd-personal georgegillams homebridge-petkit-platform'
  alias petkits='petkit && npm install'
  alias petkit-sync-master-with-original-repo='petkit && git fetch git@github.com:jubepue/homebridge-petkit-platform.git master && git checkout master && git reset --hard FETCH_HEAD'
  alias petkit-fork-deploy='1p-personal && node ~/Documents/github.com/georgegillams/dotfiles/scripts/deploy-homebridge-plugin.js \
    --source ~/Documents/github.com/georgegillams/homebridge-petkit-platform \
    --plugin-dir /var/lib/homebridge/local-plugins/homebridge-petkit-platform \
    --identifier homebridge-petkit-platform \
    --display-name-suffix "(george.gillams FORK)" \
    --name homebridge-petkit-platform'
  
  alias ecovacs='clone-and-cd-personal georgegillams homebridge-ecovacs'
  alias ecovacs-sync-master-with-original-repo='ecovacs && git fetch git@github.com:homebridge-plugins/homebridge-ecovacs.git latest && git checkout latest && git reset --hard FETCH_HEAD'
  alias ecovacs-fork-deploy='1p-personal && node ~/Documents/github.com/georgegillams/dotfiles/scripts/deploy-homebridge-plugin.js \
    --source ~/Documents/github.com/georgegillams/homebridge-ecovacs \
    --plugin-dir /var/lib/homebridge/local-plugins/@homebridge-plugins/homebridge-ecovacs \
    --identifier @homebridge-plugins/homebridge-ecovacs \
    --display-name-suffix "(george.gillams FORK)" \
    --build "npm run build" \
    --name homebridge-ecovacs'
  
  alias eufy-robovac-js='clone-and-cd-personal georgegillams eufy-robovac-js'
  alias eufy-robovac-js-sync-master-with-original-repo='eufy-robovac-js && git fetch git@github.com:gtalusan/eufy-robovac-js.git main && git checkout main && git reset --hard FETCH_HEAD'
  
  alias robovac='clone-and-cd-personal georgegillams homebridge-eufy-robovac'
  alias robovac-sync-master-with-original-repo='robovac && git fetch git@github.com:gtalusan/homebridge-eufy-robovac.git latest && git checkout latest && git reset --hard FETCH_HEAD'
  # Point homebridge-eufy-robovac at the sibling local copy (not the published package).
  function robovac-ensure-local-eufy-dep() {
    local pkg_json="${1:?homebridge-eufy-robovac dir}/package.json"
    node -e '
      const fs = require("fs");
      const pkgPath = process.argv[1];
      const key = "@george.talusan/eufy-robovac-js";
      const wanted = "file:../eufy-robovac-js";
      const original = fs.readFileSync(pkgPath, "utf8");
      const pkg = JSON.parse(original);
      if (!pkg.dependencies) pkg.dependencies = {};
      const current = pkg.dependencies[key];
      if (current === wanted) {
        console.log(`→ ${key} already ${wanted}`);
        process.exit(0);
      }
      console.log(`→ ${key}: ${current || "(missing)"} → ${wanted}`);
      pkg.dependencies[key] = wanted;
      const trailingNewline = original.endsWith("\n") ? "\n" : "";
      fs.writeFileSync(pkgPath, `${JSON.stringify(pkg, null, 2)}${trailingNewline}`);
    ' "$pkg_json"
  }
  # Sibling @george.talusan/ dirs so package.json file:../eufy-robovac-js resolves on the Pi.
  alias robovac-fork-deploy='1p-personal && \
    robovac-ensure-local-eufy-dep ~/Documents/github.com/georgegillams/homebridge-eufy-robovac && \
    node ~/Documents/github.com/georgegillams/dotfiles/scripts/deploy-homebridge-plugin.js \
      --source ~/Documents/github.com/georgegillams/eufy-robovac-js \
      --plugin-dir /var/lib/homebridge/local-plugins/@george.talusan/eufy-robovac-js \
      --name eufy-robovac-js \
      --no-hb-install \
      --no-restart && \
    node ~/Documents/github.com/georgegillams/dotfiles/scripts/deploy-homebridge-plugin.js \
      --source ~/Documents/github.com/georgegillams/homebridge-eufy-robovac \
      --plugin-dir /var/lib/homebridge/local-plugins/@george.talusan/homebridge-eufy-robovac \
      --identifier @george.talusan/homebridge-eufy-robovac \
      --display-name-suffix "(george.gillams FORK)" \
      --build "npm run build" \
      --name homebridge-eufy-robovac'

  alias petkit-deploy='1p-personal && node ~/Documents/github.com/georgegillams/dotfiles/scripts/deploy-homebridge-plugin.js \
    --source ~/Documents/github.com/jubepue/homebridge-petkit-platform \
    --plugin-dir /var/lib/homebridge/local-plugins/homebridge-petkit-platform \
    --identifier homebridge-petkit-platform \
    --display-name-suffix "(george.gillams modified)" \
    --name homebridge-petkit-platform'
  alias ecovacs-deploy='1p-personal && node ~/Documents/github.com/georgegillams/dotfiles/scripts/deploy-homebridge-plugin.js \
    --source ~/Documents/github.com/homebridge-plugins/homebridge-ecovacs \
    --plugin-dir /var/lib/homebridge/local-plugins/@homebridge-plugins/homebridge-ecovacs \
    --identifier @homebridge-plugins/homebridge-ecovacs \
    --display-name-suffix "(george.gillams modified)" \
    --build "npm run build" \
    --name homebridge-ecovacs'
  alias switchbot-deploy='1p-personal && node ~/Documents/github.com/georgegillams/dotfiles/scripts/deploy-homebridge-plugin.js \
    --source ~/Documents/github.com/OpenWonderLabs/homebridge-switchbot \
    --plugin-dir /var/lib/homebridge/local-plugins/@switchbot/homebridge-switchbot \
    --build "npm run build" \
    --name homebridge-switchbot'
  # Sibling local-plugins dirs so package.json file:../eufy-robovac-js resolves on the Pi.
  alias robovac-deploy='1p-personal && \
    robovac-ensure-local-eufy-dep ~/Documents/github.com/gtalusan/homebridge-eufy-robovac && \
    node ~/Documents/github.com/georgegillams/dotfiles/scripts/deploy-homebridge-plugin.js \
      --source ~/Documents/github.com/gtalusan/eufy-robovac-js \
      --plugin-dir /var/lib/homebridge/local-plugins/@george.talusan/eufy-robovac-js \
      --name eufy-robovac-js \
      --no-hb-install \
      --no-restart && \
    node ~/Documents/github.com/georgegillams/dotfiles/scripts/deploy-homebridge-plugin.js \
      --source ~/Documents/github.com/gtalusan/homebridge-eufy-robovac \
      --plugin-dir /var/lib/homebridge/local-plugins/@george.talusan/homebridge-eufy-robovac \
      --identifier @george.talusan/homebridge-eufy-robovac \
      --display-name-suffix "(george.gillams modified)" \
      --build "npm run build" \
      --name homebridge-eufy-robovac'

  alias sck='clone-and-cd-personal georgegillams chorder'
  alias scks='sck'
  alias scko='sck && open Chorder.xcodeproj'

  alias gl='clone-and-cd-personal georgegillams merge-request-monitor'
  alias gls='gl'
  alias glo='gl && open MergeRequestMonitor.xcodeproj'

  alias dsc='clone-and-cd-personal georgegillams ai-hero-deepsearch-course && cd ./courses/01-deepsearch-in-typescript/00-apps/01-day-1-app'
  alias dscs='dsc && yarn'
  alias dsco='./start-database.sh && ./start-redis.sh && yarn dev'

  alias goals-and-dreams='run-raycast-script goals'

  alias sd='clone-and-cd-personal georgegillams stream-deck-script-state'
  alias sds='sd && yarn'
  alias sdo='sd && sd-link && yarn watch'
  alias sd-link='rm -rf ~/Library/Application\ Support/com.elgato.StreamDeck/Plugins/uk.co.georgegillams* || true && streamdeck dev && (cd uk.co.georgegillams.script-state.sdPlugin && streamdeck link)'

  alias tracksweep='clone-and-cd-personal georgegillams track-sweep'
  alias tracksweepo='tracksweep && cargo run --release'
fi

# ========================== PHOTOGRAPHY ==========================

if [[ $setup_type == "PERSONAL_SETUP_PROFILE_1" ]]; then
  function repeat-until-success() {
    local max_tries=24
    local try=1
    while [ $try -le $max_tries ]; do
      if eval "$@"; then
        break
      else
        sleep 5
      fi
    done
  }

  function eject-SD-card() {
    if [[ -d /Volumes/$@ ]]; then
      repeat-until-success "diskutil eject $@"
    fi
  }

  function try-eject-SD-cards() {
    eject-SD-card "EOS_DIGITAL"
    eject-SD-card "DJI_DIGITAL"
    eject-SD-card "SD_Card"
    eject-SD-card "disk4s1"
  }

  function copy-images-from-SD-given-directory() {
    if [[ -d $@ ]]; then
      open "$MY_PERSONAL_DRIVE/2_Areas/Photography/Pictures/import/"
      mkdir -p $@/GOT
      echo "Copying photos..."
      find $@ -type f -maxdepth 1 -execdir cp -p "{}" "$MY_PERSONAL_DRIVE/2_Areas/Photography/Pictures/import/" ";"
      echo "Move copied files to GOT..."
      find $@ -type f -maxdepth 1 -execdir mv "{}" $@/GOT/ ";"
      open $@/
      echo "Press any key when done"
      read
      echo "Ejecting card..."
      try-eject-SD-cards
    fi
  }

  function copy-SD-card-images() {
    copy-images-from-SD-given-directory "/Volumes/EOS_DIGITAL/DCIM/100EOS_R"
    copy-images-from-SD-given-directory "/Volumes/EOS_DIGITAL/DCIM/101EOS_R"
    copy-images-from-SD-given-directory "/Volumes/DJI_DIGITAL/DCIM/100MEDIA"
    copy-images-from-SD-given-directory "/Volumes/DJI_DIGITAL/DCIM/101MEDIA"
    copy-images-from-SD-given-directory "/Volumes/SD_Card/DCIM/DJI_001"
    copy-images-from-SD-given-directory "/Volumes/Untitled/Movies"
  }

  function cursor-backup() {
    . ~/Documents/github.com/georgegillams/dotfiles/system-install/00-setup-type.sh
    if [[ $setup_type == "WORK" ]]; then
      rsync -av --exclude='History' ~/Library/Application\ Support/Cursor/User/* $MY_PERSONAL_DRIVE/2_Areas/Apps/Cursor/User/ && cursor --list-extensions > $MY_PERSONAL_DRIVE/2_Areas/Apps/Cursor/extensions.txt
    fi
  }
fi

function firefox-backup() {
  if [[ ! -d "$HS_DRIVE" ]]; then
    return
  fi
  local dest="$HS_DRIVE/02_Areas/Apps/Firefox"
  if [[ ! -d "$dest" ]]; then
    warn "Firefox backup directory not found: $dest"
    return
  fi

  local ff_base="$HOME/Library/Application Support/Firefox/Profiles"
  local profile_dir
  profile_dir="$(find "$ff_base" -maxdepth 1 -name '*.default-release' -type d 2>/dev/null | head -1)"

  if [[ -z "$profile_dir" ]]; then
    warn "No Firefox default-release profile found in $ff_base"
    return
  fi

  local stamp dest_dir
  stamp="$(date +%Y%m%dT%H%M)"
  dest_dir="$dest/$stamp"
  mkdir -p "$dest_dir"

  local copied=0
  if [[ -f "$profile_dir/prefs.js" ]]; then
    cp -p "$profile_dir/prefs.js" "$dest_dir/prefs.js"
    copied=1
  fi
  if [[ -f "$profile_dir/places.sqlite" ]]; then
    cp -p "$profile_dir/places.sqlite" "$dest_dir/places.sqlite"
    copied=1
  fi
  if [[ -d "$profile_dir/bookmarkbackups" ]]; then
    cp -Rp "$profile_dir/bookmarkbackups" "$dest_dir/bookmarkbackups"
    copied=1
  fi

  if [[ $copied -eq 1 ]]; then
    success "Backed up Firefox profile to $dest_dir"
  else
    warn "No Firefox settings or bookmarks found in $profile_dir"
  fi
}

function claude-backup() {
  if [[ -d "/Users/george.gillams/.claude" ]]; then
    cp /Users/george.gillams/.claude/settings.json $HS_DRIVE/02_Areas/Apps/Claude/
    cp /Users/george.gillams/.claude/CLAUDE.md $HS_DRIVE/02_Areas/Apps/Claude/
    cp /Users/george.gillams/.claude/RTK.md $HS_DRIVE/02_Areas/Apps/Claude/
  fi
}

function opencode-backup() {
  local src="/Users/george.gillams/.config/opencode"
  local dest="$HS_DRIVE/02_Areas/Apps/OpenCode"
  if [[ -d "$src" ]]; then
    mkdir -p "$dest/plugins"
    cp "$src/opencode.jsonc" "$src/AGENTS.md" "$src/tui.jsonc" "$dest/"
    cp "$src/plugins/sounds.js" "$dest/plugins/"
  fi
}

LAST_UPDATE_FILE="/Users/george.gillams/.update-timestamp"

function get-last-update() {
  if [[ -f "$LAST_UPDATE_FILE" ]]; then
    cat "$LAST_UPDATE_FILE"
  fi
}

function set-last-update() {
  date +%s > "$LAST_UPDATE_FILE"
}

LAST_BACKUP_FILE="/Users/george.gillams/.daily-backup-timestamp"

function get-last-backup() {
  if [[ -f "$LAST_BACKUP_FILE" ]]; then
    cat "$LAST_BACKUP_FILE"
  fi
}

function set-last-backup() {
  date +%s > "$LAST_BACKUP_FILE"
}

function daily-backup() {
  if [[ -d "$MY_PERSONAL_DRIVE" ]]; then
    ge-backup && hrp-backup && netmon-backup
  fi
  vscode-backup
  firefox-backup
  claude-backup
  opencode-backup
  set-last-backup
}

