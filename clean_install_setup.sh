#!/bin/bash

exec_step() {
    local step_title="$1"
    echo "=== $step_title ==="
    shift

    for command in "$@"; do
        bash -c "$command" || return $?
    done

    echo "Done!"
    sleep 1
    clear
}

exec_step "INSTALL PACKAGES (PACMAN)" \
          "sudo pacman -S hyprland \
                          qt5-wayland \
                          qt6-wayland \
                          xdg-desktop-portal-hyprland \
                          mako \
                          hyprpolkitagent \
                          git \
                          base-devel \
                          make \
                          cmake \
                          less \
                          emacs-wayland \
                          rustup \
                          rust-analyzer"

exec_step "SETUP YAY" \
	  "git clone https://aur.archlinux.org/yay.git" \
	  "makepkg -siD yay/" \
	  "rm -rf yay/"
exec_step "INSTALL PACKAGE (YAY)" \
	  "yay -S waytator"

exec_step "SETUP WAYTATOR" \
	  "mkdir \"$HOME\"/.config/waytator" \
	  "cp ./waytator/settings.ini \"$HOME\"/.config/waytator/"

exec_step "SETUP RUST" \
          "rustup default stable" \
          "rustup component add rust-src rustfmt clippy"

exec_step "SETUP EMACS" \
          "emacs -nw --init-directory=\"$HOME\"/.config/emacs --eval \"(kill-emacs)\"" \
          "cp ./emacs/init.el \"$HOME\"/.config/emacs/"

exec_step "SETUP HYPRLAND" \
	  "mkdir \"$HOME\"/.config/hypr" \
          "cp ./hyprland/hyprland.lua \"$HOME\"/.config/hypr/"
