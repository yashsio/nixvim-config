{ pkgs, ... }:
{
  # Preview markdown side-by-side in a diff-style split.
  # https://github.com/yashsio/mdpreview.nvim
  extraPlugins = [ pkgs.vimPlugins.mdpreview-nvim ];

  keymaps = [
    {
      mode = "n";
      key = "<leader>mp";
      action = "<cmd>MarkdownPreview<cr>";
      options.desc = "Markdown preview";
    }
    {
      mode = "n";
      key = "<leader>mc";
      action = "<cmd>MarkdownPreviewClose<cr>";
      options.desc = "Close markdown preview";
    }
    {
      mode = "n";
      key = "<leader>mt";
      action = "<cmd>MarkdownPreviewToggle<cr>";
      options.desc = "Toggle markdown preview";
    }
  ];

  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>m";
      group = "[M]arkdown";
    }
  ];
}
