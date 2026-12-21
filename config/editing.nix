{ pkgs, lib, ... }: {

  imports = [
    ./plugins/whitespace.nix
    ./plugins/conform.nix
    ./plugins/suda.nix
    ./plugins/treejs.nix
  ];

  config = lib.mkMerge [ {
    plugins = {
      # Work with several variants of a word at once
      # crc camelCase
      # crp PascalCase
      # crm MixedCase (aka PascalCase)
      # cr_ snake_case
      # crs snake_case
      # cru SNAKE_UPPERCASE
      # crU SNAKE_UPPERCASE
      # crk kebab-case (not usually reversible; see |abolish-coercion-reversible|)
      # cr- dash-case (aka kebab-case)
      # cr. dot.case (not usually reversible; see |abolish-coercion-reversible|)
      #
      # https://nix-community.github.io/nixvim/plugins/abolish/index.html
      # https://github.com/tpope/vim-abolish/
      abolish.enable = true;

      # Comments. Supports treesitter, dot repeat, left-right/up-down motions,
      # hooks, and more.
      # https://nix-community.github.io/nixvim/plugins/comment/index.html
      # https://github.com/numtostr/comment.nvim/
      comment.enable = true;

      # Enable repeating supported plugin maps with the '.' command.
      # https://nix-community.github.io/nixvim/plugins/repeat/index.html
      repeat.enable = true;

      # Better Around/Inside textobjects
      #
      # Examples:
      #  - va)  - [V]isually select [A]round [)]paren
      #  - yinq - [Y]ank [I]nside [N]ext [Q]uote
      #  - ci'  - [C]hange [I]nside [']quote
      #
      # https://nix-community.github.io/nixvim/plugins/mini-ai/index.html
      # https://github.com/nvim-mini/mini.ai/
      mini-ai = {
        enable = true;
        settings.n_line = 500;
      };

      # Auto-close brackets, quotes, etc. while typing (what LazyVim's
      # mini.pairs provides).
      # https://nix-community.github.io/nixvim/plugins/mini-pairs/index.html
      # https://github.com/nvim-mini/mini.pairs/
      mini-pairs.enable = true;

      # Move lines and visual selections up/down.
      #
      # Bound to Ctrl+Shift+j/k because plain <C-j>/<C-k> are window-focus
      # binds (see config/interface.nix). Distinguishing Shift relies on
      # kitty's keyboard protocol; in a plain terminal these keys no-op.
      # Horizontal moves are disabled to keep the binding focused on up/down.
      #
      # https://nix-community.github.io/nixvim/plugins/mini-move/index.html
      # https://github.com/nvim-mini/mini.move/
      mini-move = {
        enable = true;
        settings.mappings = {
          down = "<C-S-j>";
          up = "<C-S-k>";
          line_down = "<C-S-j>";
          line_up = "<C-S-k>";
          left = "";
          right = "";
          line_left = "";
          line_right = "";
        };
      };

      # Align text interactively (`ga` to align, `gA` to align with preview),
      # in both normal (with a motion/textobject) and visual mode.
      # https://nix-community.github.io/nixvim/plugins/mini-align/index.html
      # https://github.com/nvim-mini/mini.align/
      mini-align.enable = true;

      # Add/delete/replace surroundings (brackets, quotes, tags, etc.).
      #
      # Keeps vim-surround's ys/ds/cs mappings (so muscle memory carries over)
      # while adding target highlighting and easy custom surrounds.
      #
      # Examples:
      #  - ysiw) - [Y]ou [S]urround [I]nner [W]ord with [)]
      #  - ds"   - [D]elete [S]urrounding [")]
      #  - cs)'  - [C]hange [S]urrounding [)] to [']
      #  - (visual) S) - surround the selection with [)]
      #
      # https://nix-community.github.io/nixvim/plugins/nvim-surround/index.html
      # https://github.com/kylechui/nvim-surround/
      nvim-surround.enable = true;

      # Preview colors in Vim.
      # https://nix-community.github.io/nixvim/plugins/colorizer/index.html
      # https://github.com/catgoose/nvim-colorizer.lua/
      colorizer = {
        enable = true;
        settings.user_default_options = {
          names = false;
        };
      };

      # Adds indentation guides
      # https://nix-community.github.io/nixvim/plugins/indent-blankline/index.html
      indent-blankline = {
        enable = true;
        settings.scope = {
          show_end = false;
          show_start = false;
        };
      };

      # Automatically opens files at your last edit position
      # https://nix-community.github.io/nixvim/plugins/lastplace/settings.html?highlight=lastpl#pluginslastplacesettings
      lastplace.enable = true;

    };

    opts = {
      # Enable break indent
      breakindent = true;

      # Show matching brackets when text indicator is over them
      showmatch = true;

      # Don't wrap lines
      wrap = false;

      # Use spaces instead of tabs
      expandtab = true;
      tabstop = 4;
      softtabstop = 4;
      shiftwidth = 4;
      smartindent = true;

      # Default textwidth
      textwidth = 80;

      # Don't fold by default
      foldenable = false;

      formatoptions = "tcroqnjp";

    };

    keymaps = [
      # Reselect on indent/unindented in visual mode.
      { mode = "v"; key = ">"; action = ">gv"; }
      { mode = "v"; key = "<"; action = "<gv"; }
    ];

    # Tread hyphenated words as words.
    extraConfigLua = ''
      vim.opt.iskeyword:append("-")
    '';
  }

  { # Move over wrapped lines like single lines by default.
    keymaps = [
      { mode = ["n" "v"]; key = "j"; action = "gj"; }
      { mode = ["n" "v"]; key = "k"; action = "gk"; }
    ];
  }

  { # Clipboard

    # Yank and paste through the system clipboard by default (`+` register).
    opts.clipboard = "unnamedplus";

    # Neovim shells out to a clipboard tool for the `+` register; on Wayland
    # (foot) that is wl-copy/wl-paste. macOS has pbcopy/pbpaste built in.
    extraPackages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.wl-clipboard ];

    keymaps = [ {
      key = "<leader>pp";
      action = ":setlocal paste!";
      options.desc ="Toggle paste mode";
    } ];

    # Disable paste mode when leaving insert mode
    autoCmdGroup.paste.autoCmds = [{
      desc = "Disable paste mode when leaving insert mode";
      event = [ "InsertLeave" ];
      callback.__raw = ''
        function()
          vim.opt.paste = false
        end
      '';
    }];

    autoCmdGroup.highlight-yank.autoCmds = [{
      # Highlight when yanking (copying) text. See `:help vim.hl.on_yank()`.
      desc = "Highlight when yanking text";
      event = [ "TextYankPost" ];
      callback.__raw = ''
        function()
          vim.hl.on_yank({ higroup = 'IncSearch' })
        end
      '';
    }];
  }

  { # Help/redirect inefficent keyboard usage

    # https://nix-community.github.io/nixvim/plugins/hardtime/index.html
    # https://github.com/m4xshen/hardtime.nvim/
    plugins.hardtime = {
      enable = true;
      settings = {
        restriction_mode = "hint";
        disable_mouse = false;
      };
    };

    # hardtime deep-merges its defaults at setup, so empty `disabled_keys`
    # entries in Nix can't remove its default arrow-key restrictions. Delete
    # the arrow mappings it created and forget those entries instead.
    extraConfigLua = ''
      local hardtime_config = require("hardtime.config").config
      for key, modes in pairs(hardtime_config.disabled_keys) do
        for _, mode in ipairs(modes) do
          pcall(vim.keymap.del, mode, key)
        end
      end
      hardtime_config.disabled_keys = {}
    '';

  } ];
}
