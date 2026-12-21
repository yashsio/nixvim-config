{ ... }:
{
  imports = [
    ./filetypes
    ./search.nix
    ./editing.nix
    ./interface.nix
    ./gui.nix
    ./navigation.nix
    ./session.nix
    ./git.nix
    ./lsp.nix
    ./completion.nix
    ./spelling.nix
    ./diagnostic.nix
    ./debugging.nix
  ];

  # https://nix-community.github.io/nixvim/NeovimOptions/index.html#globals
  globals = rec {
    # Set <space> as the leader key
    # See `:help mapleader`
    mapleader = " ";
    maplocalleader = mapleader;
  };

  editorconfig.enable = true;

  # nixvim (26.11) tracks a different release than our nixos-unstable nixpkgs
  # (26.05). The mismatch is expected for this setup; silence the release-check
  # warning so `nix flake check` (whose test fails on any warning) passes.
  version.enableNixpkgsReleaseCheck = false;

  # firenvim is disabled for now; see issue #9 -- it wants its own dedicated
  # config that sets a firenvim-specific theme/options without fighting the main
  # colorscheme.

  # https://nix-community.github.io/nixvim/NeovimOptions/index.html#opts
  opts = {

    # Save undo history
    undofile = true;

    # Decrease update time
    # updatetime = 250;

    # Decrease mapped sequence wait time
    # timeoutlen = 300;

    # if performing an operation that would fail due to unsaved changes in the
    # buffer (like `:q`), instead raise a dialog asking if you wish to save the
    # current file(s) See `:help 'confirm'`
    confirm = true;

    # Command-line completion: complete the longest common match and show the
    # wildmenu, then cycle through full matches on subsequent presses.
    wildmode = "longest:full,full";

    # Patterns to skip in command-line file completion. (Telescope/fd handle
    # fuzzy file finding separately and are unaffected by this.)
    wildignore = "*.o,*.obj,*.pyc,*.class,*/.git/*,*/node_modules/*,*/target/*,*/result/*,*/.direnv/*,*.DS_Store";
  };

  # Exit terminal mode in the builtin terminal with a shortcut that is a bit
  # easier for people to discover. Otherwise, you normally need to press
  # <C-\><C-n>, which is not what someone will guess without a bit more
  # experience.
  #
  # NOTE: This won't work in all terminal emulators/tmux/etc. Try your own
  # mapping or just use <C-\><C-n> to exit terminal mode.
  keymaps = [
    {
      mode = "t";
      key = "<Esc><Esc>";
      action = "<C-\\><C-n>";
      options.desc = "Exit terminal mode";
    }
    # Open a terminal in a split (NvChad-style <A-h>/<A-v>).
    {
      mode = "n";
      key = "<A-h>";
      action = "<cmd>split | terminal<CR>";
      options.desc = "Terminal (horizontal split)";
    }
    {
      mode = "n";
      key = "<A-v>";
      action = "<cmd>vsplit | terminal<CR>";
      options.desc = "Terminal (vertical split)";
    }

    # Tab management (LazyVim-style <leader><tab> group).
    { mode = "n"; key = "<leader><tab><tab>"; action = "<cmd>tabnew<cr>"; options.desc = "New tab"; }
    { mode = "n"; key = "<leader><tab>]"; action = "<cmd>tabnext<cr>"; options.desc = "Next tab"; }
    { mode = "n"; key = "<leader><tab>["; action = "<cmd>tabprevious<cr>"; options.desc = "Previous tab"; }
    { mode = "n"; key = "<leader><tab>f"; action = "<cmd>tabfirst<cr>"; options.desc = "First tab"; }
    { mode = "n"; key = "<leader><tab>l"; action = "<cmd>tablast<cr>"; options.desc = "Last tab"; }
    { mode = "n"; key = "<leader><tab>d"; action = "<cmd>tabclose<cr>"; options.desc = "Close tab"; }
    { mode = "n"; key = "<leader><tab>o"; action = "<cmd>tabonly<cr>"; options.desc = "Close other tabs"; }

    # Jump straight to tab N (Alt+N), like a window manager's workspace switch.
    { mode = "n"; key = "<A-1>"; action = "1gt"; options.desc = "Go to tab 1"; }
    { mode = "n"; key = "<A-2>"; action = "2gt"; options.desc = "Go to tab 2"; }
    { mode = "n"; key = "<A-3>"; action = "3gt"; options.desc = "Go to tab 3"; }
    { mode = "n"; key = "<A-4>"; action = "4gt"; options.desc = "Go to tab 4"; }
    { mode = "n"; key = "<A-5>"; action = "5gt"; options.desc = "Go to tab 5"; }
    { mode = "n"; key = "<A-6>"; action = "6gt"; options.desc = "Go to tab 6"; }
    { mode = "n"; key = "<A-7>"; action = "7gt"; options.desc = "Go to tab 7"; }
    { mode = "n"; key = "<A-8>"; action = "8gt"; options.desc = "Go to tab 8"; }
    { mode = "n"; key = "<A-9>"; action = "9gt"; options.desc = "Go to tab 9"; }
    # Cycle beyond the first nine tabs.
    { mode = "n"; key = "<A-n>"; action = "<cmd>tabnext<cr>"; options.desc = "Next tab"; }
    { mode = "n"; key = "<A-p>"; action = "<cmd>tabprevious<cr>"; options.desc = "Previous tab"; }
  ];

  userCommands.Preview = {
    desc = "Open buffer (or given path) in default application";
    nargs = "?";
    command.__raw = ''
      function(opts)
        -- `opts.args` is "" (not nil) when no argument is given, so fall back
        -- to the current buffer's name explicitly.
        local target = (opts.args ~= "") and opts.args
          or vim.api.nvim_buf_get_name(0)
        vim.ui.open(target)
      end
    '';
    # TODO: option to open in a specific application (e.g. Marked 2 via
    # `open -b com.brettterpstra.marked2`). Tracked in #13.
  };
}
