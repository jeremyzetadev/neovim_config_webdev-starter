# To Start (LINUX/WSL)
## Install nvim first using
sudo add-apt-repository ppa:neovim-ppa/unstable <br>
sudo apt-get update <br>
sudo apt-get install neovim <br>

## Install dependencies
Install ripgrep <br>
Install fdfind <br>
Install git <br>
Install curl

## Install kickstarter
from [https://github.com/nvim-lua/kickstart.nvim] <br>
git clone https://github.com/nvim-lua/kickstart.nvim.git "${XDG_CONFIG_HOME:-$HOME/.config}"/nvim

## Install custom neovim setup
git clone https://github.com/jeremyzetadev/neovim_config_webdev-starter.git ~/.config/nvim

# Add nerd-fonts to have icons

.ttf install (prefer JetBrainsMono)
![image](https://github.com/user-attachments/assets/20c30055-e9ec-41a2-b872-82bc59d12250)
[Windows after restart uninstall font fix]<br>
https://learn.microsoft.com/en-us/answers/questions/3783618/solution-installed-fonts-disappearing-after-restar

# To run node in wsl
sudo apt install npm****

# LSP Configs
check init.lua if server names match mason
:checkhealth mason     -> for diagnostic of mason <br>
:LspInfo   -> check active lsp

---at nvim 0.11+ DEPRECATED--
[setting up LSP]  <br>
:help lspconfig-all
||for ts_ls||  <br>
<br>
npm install -g typescript typescript-language-server <br>
at lsp.lua or 'neovim/nvim-lspconfig'  <br>
require('lspconfig').ts_ls.setup{  <br>
  init_options = {  <br>
    plugins = {  <br>
      {  <br>
        name = "@vue/typescript-plugin",  <br>
        location = "/usr/local/lib/node_modules/@vue/typescript-plugin",  <br>
        languages = {"javascript", "typescript", "vue"},  <br>
      },  <br>
    },  <br>
  },  <br>
---at nvim 0.11+ DEPRECATED--
for latest check branch lsp-javascript2026

## Tree Sitter
npm install -g tree-sitter-cli
:TSInstall lua
:TSInstall vimdoc

:TSInstall <language_to_install> <br>
:TSInstallInfo

## For faster telescope and complete-setup
:checkhealth telescope<br>
Install ripgrep and fdfind

## Need to fix refactor(some areas work/ some doesnt)

## For dotnet C# reference
1. Install the .NET SDK, e.g. sudo apt install dotnet-sdk-8.0.
2. Install the server with dotnet tool install -g csharp-ls and make sure ~/.dotnet/tools is on your PATH. Or run :MasonInstall csharp-language-server in Neovim instead.
3. Open a .cs file inside a folder that has a .sln or .csproj. csharp-ls won't start for a loose .cs file. The breadcrumb then shows up through navic like the other languages.





