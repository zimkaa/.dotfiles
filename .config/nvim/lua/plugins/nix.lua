return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        nil_ls = {
          settings = {
            ["nil"] = {
              nix = { flake = { autoArchive = true } }, -- false = не качать и не спрашивать
            },
          },
        },
      },
    },
  },
}
