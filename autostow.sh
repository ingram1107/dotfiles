#!/bin/sh

## stow .config files
cd dot-config/
stow -t "$HOME/.config/" --adopt -v .

cd ..

## stow .local files
cd dot-local/
stow -t "$HOME/.local/" --adopt -v .
