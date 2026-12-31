#!/usr/bin/env bash
# macOS settings, mirrored from the current Mac (Dec 2026).
# Only settings that were explicitly set are listed; everything else stays at the macOS default.
# chezmoi runs this on `apply` whenever this file changes.
# Run by hand: bash "$(chezmoi source-path)/run_onchange_after_macos.sh"
set -euo pipefail

# Close System Settings so it doesn't overwrite these values
osascript -e 'tell application "System Settings" to quit' 2>/dev/null || true

# --- Appearance ---
defaults write NSGlobalDomain AppleInterfaceStyle -string "Dark"        # dark mode (may need logout)

# --- General & text ---
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool true
defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool true
defaults write NSGlobalDomain AppleMiniaturizeOnDoubleClick -bool false

# --- Trackpad & mouse ---
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool false           # tap to click off
defaults write com.apple.AppleMultitouchTrackpad TrackpadThreeFingerDrag -bool false
defaults write com.apple.AppleMultitouchTrackpad TrackpadRightClick -bool false  # two-finger secondary click off
defaults write NSGlobalDomain com.apple.trackpad.scaling -float 0.875
defaults write NSGlobalDomain com.apple.trackpad.forceClick -bool false   # force click off
defaults write NSGlobalDomain com.apple.mouse.scaling -float 1.5

# --- Finder ---
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder FXPreferredViewStyle -string "icnv"      # icon view
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"     # search this Mac
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write com.apple.finder _FXSortFoldersFirst -bool true
defaults write com.apple.finder NewWindowTarget -string "PfLo"           # new window opens the folder below
defaults write com.apple.finder NewWindowTargetPath -string "file://$HOME/Code/"  # $HOME: not synced by macsync
defaults write com.apple.finder FXRemoveOldTrashItems -bool true         # empty Trash after 30 days
defaults write com.apple.finder WarnOnEmptyTrash -bool false             # no warning before emptying Trash
defaults write com.apple.finder ShowHardDrivesOnDesktop -bool false
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool false

# --- Dock ---
defaults write com.apple.dock orientation -string "left"
defaults write com.apple.dock tilesize -int 46
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock wvous-br-corner -int 1                     # bottom-right hot corner: no action
defaults write com.apple.dock wvous-br-modifier -int 0
defaults write com.apple.dock showMissionControlGestureEnabled -bool false  # Mission Control trackpad gesture off
defaults write com.apple.dock showDesktopGestureEnabled -bool false      # Show Desktop trackpad gesture off

# --- Windows ---
defaults write com.apple.WindowManager GloballyEnabled -bool false       # Stage Manager off
defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false

# --- Menu bar clock ---
defaults write com.apple.menuextra.clock ShowSeconds -bool true
defaults write com.apple.menuextra.clock ShowDate -int 1                 # date: when space allows
defaults write com.apple.menuextra.clock ShowDayOfWeek -bool false

# --- Menu bar items ---
defaults write com.apple.TextInputMenu visible -bool false               # input menu hidden
defaults -currentHost write com.apple.Spotlight MenuItemHidden -bool true  # Spotlight icon hidden
defaults -currentHost write com.apple.controlcenter Weather -int 2

# --- Rex (terminal) ---
mkdir -p "$HOME/Code"
defaults write com.superlogical.rex Workspace.darkThemeID -string "basalt-shore"
defaults write com.superlogical.rex Workspace.lightThemeID -string "merino-light"
defaults write com.superlogical.rex Workspace.terminalFontName -string "JetBrains Mono"
defaults write com.superlogical.rex Workspace.terminalFontPointSize -float 13
defaults write com.superlogical.rex Workspace.terminalCellHeightPercent -float 5
defaults write com.superlogical.rex Workspace.terminalFontSmoothing -bool true
defaults write com.superlogical.rex Workspace.animationStyle -string "snappy"
defaults write com.superlogical.rex Workspace.appIcon -string "shell"
defaults write com.superlogical.rex Workspace.appIconVisibility -string "dockOnly"
defaults write com.superlogical.rex Workspace.tabStyle -string "vertical"
defaults write com.superlogical.rex Workspace.tabBarEdge -string "bottom"
defaults write com.superlogical.rex Workspace.tabIconTintMode -string "off"
defaults write com.superlogical.rex Workspace.sidebarPosition -string "left"
defaults write com.superlogical.rex Workspace.activityGrouping -string "priority"
defaults write com.superlogical.rex Workspace.newSessionDirectory -string "~/Code"
defaults write com.superlogical.rex Workspace.terminalCursorStyle -string "block"
defaults write com.superlogical.rex Workspace.terminalCursorRounded -bool false
defaults write com.superlogical.rex Workspace.terminalCursorThickness -float 1
defaults write com.superlogical.rex Workspace.terminalSmoothScrolling -bool true
defaults write com.superlogical.rex rex.agents.names-sessions -bool true

# --- Apply ---
for app in Finder Dock SystemUIServer; do
  killall "$app" >/dev/null 2>&1 || true
done
echo "macOS settings applied. Some take effect after logging out and back in."
