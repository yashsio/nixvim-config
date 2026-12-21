{ pkgs, lib, config, ... }: {

  imports = [
    ./plugins/which-key.nix
  ];

  extraPlugins = [
    pkgs.vimPlugins.readline-vim
  ];

  # Adds icons for plugins to utilize in ui
  plugins.web-devicons.enable = config.hasNerdFont;

  # https://nix-community.github.io/nixvim/plugins/lualine/index.html
  # https://github.com/nvim-lualine/lualine.nvim
  plugins.lualine = {
    enable = true;
    settings = {
      options = {
        # Show icons only when the terminal font is a Nerd Font; otherwise fall
        # back to plain text labels. Set `hasNerdFont = false` if your font
        # (e.g. foot's "monospace") doesn't have Nerd Font glyphs.
        icons_enabled = config.hasNerdFont;
        theme = "auto";
        # Disable seperators
        section_separators = "";
        component_separators = "";
        always_show_tabline = true;
      };

      sections = {
        lualine_a = [ "mode" ];
        lualine_b = [ "branch" ];
        lualine_c = [
          {
            # Working directory, shown before the file name. Colors come from
            # the theme's Directory group so it matches the rest of the UI.
            __unkeyed-1.__raw = ''
              function()
                local cwd = vim.fn.fnamemodify(vim.fn.getcwd(), ":~")
                if vim.g.has_nerd_font then
                  return vim.fn.nr2char(0xF07C) .. "  " .. cwd
                end
                return cwd
              end
            '';
            color.__raw = ''
              function()
                local fg = vim.api.nvim_get_hl(0, { name = "Directory", link = false }).fg
                return { fg = fg and string.format("#%06x", fg) or nil }
              end
            '';
            # Vertical line between the directory and the file name.
            separator = "│";
          }
          {
            __unkeyed-1 = "filetype";
            # Show only the language icon; lualine falls back to the filetype
            # name when icons are disabled. `colored` stays on so the icon uses
            # its DevIcon highlight, which is re-tinted to the theme palette
            # (see the recolor_devicons block below).
            icon_only = true;
            # The icon already carries a trailing space; drop the right padding
            # so it sits closer to the file name.
            padding = {
              left = 1;
              right = 0;
            };
          }
          {
            __unkeyed-1 = "filename";
            # Draw the file name in bold; fg/bg still come from the theme.
            color.gui = "bold";
            padding = {
              left = 1;
              right = 1;
            };
          }
          "searchcount"
        ];
        lualine_x = [
          {
            __unkeyed-1.__raw = ''
              function()
                return require("auto-session.lib").current_session_name(true)
              end
            '';
          }
          {
            __unkeyed-1 = "diagnostics";
            # Divider between diagnostics and diff.
            separator = "│";
          }
          {
            __unkeyed-1 = "diff";
            # Same glyphs LazyVim uses; fall back to ASCII without a Nerd Font.
            # nr2char keeps the private-use glyphs out of the Nix source, and
            # the trailing space separates each icon from its count.
            symbols =
              if config.hasNerdFont then {
                added.__raw = ''vim.fn.nr2char(0xF0FE) .. " "''; # plus-square
                modified.__raw = ''vim.fn.nr2char(0xF14B) .. " "''; # pencil-square
                removed.__raw = ''vim.fn.nr2char(0xF146) .. " "''; # minus-square
                # added.__raw = ''vim.fn.nr2char(0xF457) .. " "''; # plus-square
                # modified.__raw = ''vim.fn.nr2char(0xF459) .. " "''; # pencil-square
                # removed.__raw = ''vim.fn.nr2char(0xF458) .. " "''; # minus-square

              } else {
                added = "+ ";
                modified = "~ ";
                removed = "- ";
              };
            # Read the hunk counts from gitsigns (already enabled) instead of
            # having lualine shell out to `git diff` on every update.
            source.__raw = ''
              function()
                local gitsigns = vim.b.gitsigns_status_dict
                if gitsigns then
                  return {
                    added = gitsigns.added,
                    modified = gitsigns.changed,
                    removed = gitsigns.removed,
                  }
                end
              end
            '';
          }
        ];
        lualine_y = [
          {
            __unkeyed-1 = "fileformat";
            # OS icon when icons are enabled, readable line-ending label
            # otherwise.
            fmt.__raw = ''
              function(str, self)
                if self.options.icons_enabled then
                  return str
                end
                return ({ unix = "LF", dos = "CRLF", mac = "CR" })[str] or str
              end
            '';
          }
          "encoding"
        ];
        lualine_z = [ "location" ];
      };
      inactive_sections = {
        lualine_a = [ ];
        lualine_b = [ ];
        lualine_c = [ "filename" ];
        lualine_x = [ "location" ];
        lualine_y = [ ];
        lualine_z = [ ];
      };
      extensions = let
        cfgp = config.plugins;
      in (
           lib.optional cfgp.fugitive.enable "fugitive"
        ++ lib.optional cfgp.oil.enable "oil"
        ++ lib.optional cfgp.neo-tree.enable "neo-tree"
      );
    };
  };

  extraConfigLua = ''
    --  Don't give the intro message when starting.
    vim.opt.shortmess:append("I")

    -- Tint nvim-web-devicons with the active colorscheme: build a palette from
    -- the theme's syntax highlights, then snap every DevIcon* color to the
    -- nearest palette entry. Icons keep their hue (red logos stay red) but use
    -- colors the theme actually defines.
    local function hex_to_hsl(hex)
      local r, g, b = tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16)
      r, g, b = r / 255, g / 255, b / 255
      local max, min = math.max(r, g, b), math.min(r, g, b)
      local h, s, l = 0, 0, (max + min) / 2
      if max ~= min then
        local d = max - min
        s = l > 0.5 and d / (2 - max - min) or d / (max + min)
        if max == r then
          h = (g - b) / d + (g < b and 6 or 0)
        elseif max == g then
          h = (b - r) / d + 2
        else
          h = (r - g) / d + 4
        end
        h = h / 6
      end
      return h * 360, s, l
    end

    local function to_hex(color)
      return type(color) == "string" and color or string.format("#%06x", color)
    end

    local function recolor_devicons()
      local palette, seen = {}, {}
      for _, group in ipairs({
        "Constant", "String", "Identifier", "Function", "Statement", "PreProc",
        "Type", "Special", "Underlined", "Directory", "Title",
        "DiagnosticError", "DiagnosticWarn", "DiagnosticInfo", "DiagnosticHint",
      }) do
        local fg = vim.api.nvim_get_hl(0, { name = group, link = false }).fg
        if fg then
          local hex = to_hex(fg)
          local h, s, l = hex_to_hsl(hex)
          if s >= 0.15 and l >= 0.2 and l <= 0.85 and not seen[hex] then
            seen[hex] = true
            palette[#palette + 1] = { hex = hex, h = h, s = s, l = l }
          end
        end
      end
      if #palette == 0 then
        return
      end
      local neutral = vim.api.nvim_get_hl(0, { name = "Comment", link = false }).fg

      for name, hl in pairs(vim.api.nvim_get_hl(0, {})) do
        if name:match("^DevIcon") and hl.fg then
          local h, s, l = hex_to_hsl(to_hex(hl.fg))
          local target
          if s < 0.12 and neutral then
            -- Nearly gray icons (e.g. markdown) stay neutral instead of
            -- snapping to a random hue.
            target = to_hex(neutral)
          else
            local best, best_score
            for _, color in ipairs(palette) do
              local dh = math.abs(h - color.h)
              dh = math.min(dh, 360 - dh)
              local score = dh + math.abs(l - color.l) * 40 + math.abs(s - color.s) * 20
              if not best_score or score < best_score then
                best, best_score = color, score
              end
            end
            target = best and best.hex
          end
          if target then
            vim.api.nvim_set_hl(0, name, { fg = target })
          end
        end
      end
    end

    recolor_devicons()
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("ThemeDevIcons", { clear = true }),
      callback = recolor_devicons,
    })

    -- Tabline: one entry per tab showing that tab's current buffer, e.g.
    -- " 1  file.nix". The active tab uses TabLineSel.
    _G.Tabline = function()
      local current = vim.fn.tabpagenr()
      local parts = {}
      local ok, devicons = pcall(require, "nvim-web-devicons")
      for i, tab in ipairs(vim.api.nvim_list_tabpages()) do
        local buf = vim.api.nvim_win_get_buf(vim.api.nvim_tabpage_get_win(tab))
        local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":t")
        if name == "" then
          name = "[No Name]"
        end
        local icon = ""
        if ok and vim.g.has_nerd_font then
          icon = devicons.get_icon(name, nil, { default = true }) or ""
          if icon ~= "" then
            icon = icon .. "  "
          end
        end
        local modified = vim.bo[buf].modified and " ●" or ""
        local group = (i == current) and "TabLineSel" or "TabLine"
        -- Escape % so a file name can't inject tabline items.
        name = name:gsub("%%", "%%%%")
        parts[#parts + 1] = string.format("%%%dT%%#%s# %d %s%s%s %%T", i, group, i, icon, name, modified)
      end
      return "%#TabLineFill#" .. table.concat(parts) .. "%#TabLineFill#"
    end
  '';

  opts = {
    # Display certain whitespace characters in the editor.
    list = true;
    listchars = {
      tab = "▸ ";
      trail = "·";
      nbsp = "⎵";
      extends = "▸";
      precedes = "◂";
    };

    showbreak = "↪";

    # Show line numbers
    number = true;
    #relativenumber = true;

    # Splits below
    splitbelow = true;

    # Show which line your cursor is on.
    cursorline = true;

    # Don't show the mode in the comandline since it's already in the
    # statusline.
    showmode = false;

    # Keep signcolumn on by default
    signcolumn = "yes";

    # Sharp corners for floating windows that don't pick their own border
    # (LSP hover/signature, neo-tree popups, ...). Telescope sets its own
    # borderchars, configured in plugins/telescope.nix.
    winborder = "single";

    # Set `equalalways` to only horizontally match windows, don't adjust
    # vertical window size.
    eadirection = "hor";

    # Always show tabs
    showtabline = 2;

    # Custom tabline: one entry per tab showing its current buffer. See the
    # Tabline() function below.
    tabline = "%!v:lua.Tabline()";
  };

  keymaps = [
    # Use CTRL+<hjkl> to switch between windows
    # See `:help wincmd` for a list of all window commands
    { mode = "n"; key = "<C-h>"; action = "<C-w><C-h>"; options.desc = "Move focus to the left window"; }
    { mode = "n"; key = "<C-l>"; action = "<C-w><C-l>"; options.desc = "Move focus to the right window"; }
    { mode = "n"; key = "<C-j>"; action = "<C-w><C-j>"; options.desc = "Move focus to the lower window"; }
    { mode = "n"; key = "<C-k>"; action = "<C-w><C-k>"; options.desc = "Move focus to the upper window"; }

    # Resize the current window with CTRL+arrow keys.
    { mode = "n"; key = "<C-Up>"; action = "<cmd>resize +2<cr>"; options.desc = "Increase window height"; }
    { mode = "n"; key = "<C-Down>"; action = "<cmd>resize -2<cr>"; options.desc = "Decrease window height"; }
    { mode = "n"; key = "<C-Left>"; action = "<cmd>vertical resize -2<cr>"; options.desc = "Decrease window width"; }
    { mode = "n"; key = "<C-Right>"; action = "<cmd>vertical resize +2<cr>"; options.desc = "Increase window width"; }
  ];

  autoCmdGroup.scrolloff.autoCmds = [{
    # Set scrolloff to 1/10 of the window height dynamically
    # https://stackoverflow.com/a/47154088/1202754
    event = [ "VimEnter" "WinEnter" "VimResized" ];
    desc = "Set scrolloff to a 10th of the window height dynamically";
    callback.__raw = ''
      function()
        vim.opt.scrolloff = math.min(math.floor(vim.fn.winheight(0) / 10), 15)
      end
    '';
  }];

  # To see what colorschemes are already installed run `:Telescope colorscheme`.
  # https://nix-community.github.io/nixvim/colorschemes/gruvbox-material/index.html
  # https://github.com/sainnhe/gruvbox-material/
  colorschemes.gruvbox-material = {
    enable = true;
    settings = {
      background = "hard";
      disable_italic_comment = 1;
    };
  };

  # Highlight current window separators
  # https://nix-community.github.io/nixvim/plugins/colorful-winsep/index.html
  # https://github.com/nvim-zh/colorful-winsep.nvim/
  plugins.colorful-winsep = {
    enable = true;
    settings = {
      highlight = "#7daea3";
      animate.enabled = false;
    };
  };

}
