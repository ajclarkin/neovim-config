# Neovim Configuration

I'm ashamed that I came to vim late. I tried it briefly a couple of times at university and couldn't see the benefit so abandoned it, and stuck with nano and vscode. Amateur. I've seen the light and moved to Neovim which is an updated, modern fork of Vim. This is my config. I've moved through other variants but this is the current, simple version.

## Why Neovim

If you don't know why vim is so good, or powerful, then start with the YouTube content from [@ThePrimeagen](https://github.com/ThePrimeagen). He's an absolute master and a entertaining to watch. Here's a good tutorial to start: [tutorial series](https://youtube.com/playlist?list=PLm323Lc7iSW_wuxqmKx_xxNtJC_hJbQ7R&si=R6dQ_K0zt_8B9lM7).

There are two great sets of tutorials on youtube for configuring Neovim.
- [Typecraft - Neovim for Newbs](https://www.youtube.com/watch?v=zHTeCSVAFNY&list=PLsz00TDipIffreIaUNk64KxTIkQaGguqn) is my goto and really explains the whole process in some detail. The corresponding configuration on github is [here](https://github.com/cpow/neovim-for-newbs/).
 - [Vyrrho](https://www.youtube.com/watch?v=87AXw9Quy9U&list=PLx2ksyallYzW4WNYHD9xOFrPRYGlntAft) started doing a really detailed and accessible series, but it does not appear to have continued. Very comprehensive and worth a watch too, but there's probably more mileage in Typecraft.

Otherwise, install vim or neovim and type `:tutor<Enter>`.


## Config Rationale

I have kept this relatively minimal and easy to adjust. At the moment it's a single file (init.lua).

There are a few plugins which I install and configure in init.lua and there were many options for each. I have chosen the lightweight, minimal install options rather than those which might do more, or look better, or require additional binaries. As far as possible I have tried to keep close to base vim so that if working on another system without the plugins I can still function.

### Plugins

- Catppuccin: a nice colour scheme.
- Lualine: Styles the status line at the bottom of the page.
- Toggleterm: Creates a pop-up terminal, with nicer key bindings, configured to run a python script directly with a keybinding.
- Fzf-lua: Pop-up pickers built on fzf (does the same as Telescope seen in other configs).
- Treesitter: Provides better syntax highlights, and syntax parsing which can be used for editing.
- Nvim-Lspconfig: integrates language server protocol servers for completion, references, linting, and formatting.
- Mini.completion: Lightweight enhancement for completion when typing.
- Mini.pairs: Another lightweight plugin to automatically complete pairs of brackets, quotes, braces and so on.
- Neotab: Use tab key to move to the outside of brackets, quotes, and so forth.


## Installation

Just install the init.lua file into the config directory and run nvim. It will offer to download all the plugins required.

If you don't know where that is then neovim will tell you:
 - Inside neovim ensure you are in normal mode by pressing Esc
 - Type `:echo stdpath("config")` and press enter
 - The full path to the config folder will be displayed.

On linux the default is ~/.config/nvim



## Dependencies
There are a few things that need to be installed for this configuration to work. It's probably best to read the docs for each of these to check, and use the appropriate package manager.

#### Treesitter
This needs tree-sitter-cli installed on the machine. At least on my system this can come from the package manager. [Homepage](https://github.com/nvim-treesitter/nvim-treesitter)

#### fzf-lua
This is a plugin for finding things within the documents and filesystem. You need [fzf](https://github.com/junegunn/fzf) installed. [Homepage](https://github.com/ibhagwan/fzf-lua)

#### LSP File Watching
I previously wrote that this requires fswatch. I don't know if that still holds true, but I'll keep it here.


#### Ruff (Python Linter)

An LSP and linter for python. Works alongside pyright. The following line ensures that ruff is installed for the correct user. [Ruff Homepage](https://docs.astral.sh/ruff/)

#### Ty (Python LSP)

This is the main language server provider for python. At the time of writing it's still experimental, but it works fine for me. It looks for a set of files to identify if it's in a python project (root marker) and I don't routinely use those, so there's a work around built into the config. [Homepage](https://docs.astral.sh/ty/)

#### Python
There's a section in the neovim manual on getting python working. In addition to the *python3-venv* installation, you also need to install the
neovim packages for python. It does work without so I'm not sure what this adds, other than removing an error from :checkhealth
```
pip install neovim
```
After installation, pyright should be installed on the next run of neovim.
