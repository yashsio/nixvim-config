{
  # Neo-tree is a Neovim plugin to browse the file system
  # https://nix-community.github.io/nixvim/plugins/neo-tree/index.html?highlight=neo-tree#pluginsneo-treepackage
  plugins.neo-tree = {
    enable = true;

    settings = {
      # Don't write a log file (its default path may not exist, which makes
      # neo-tree warn at startup).
      log_to_file = false;

      filesystem.window.mappings = {
        "\\" = "close_window";
        # Open files in a new tab instead of replacing the buffer shown in the
        # current tab.
        "<cr>" = "open_tabnew";
      };
    };
  };

  # https://nix-community.github.io/nixvim/keymaps/index.html
  keymaps = [
    {
      key = "<leader>e";
      action = "<cmd>Neotree toggle<cr>";
      options = {
        desc = "Toggle file explorer";
      };
    }
    {
      key = "\\";
      action = "<cmd>Neotree reveal<cr>";
      options = {
        desc = "NeoTree reveal";
      };
    }
  ];
}
