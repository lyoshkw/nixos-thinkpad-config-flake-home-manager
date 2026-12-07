{ config, pkgs, ... }:

let
  treesitterGrammars = pkgs.symlinkJoin {
    name = "nvim-treesitter-grammars";

    paths =
      (pkgs.vimPlugins.nvim-treesitter.withPlugins (
        p: with p; [
          bash
          c
          diff
          html
          javascript
          jsdoc
          json
          lua
          luadoc
          luap
          markdown
          markdown_inline
          printf
          python
          query
          regex
          toml
          tsx
          typescript
          vim
          vimdoc
          xml
          yaml
        ]
      )).dependencies;
  };
in
{
  home.packages = [
    pkgs.neovim
    treesitterGrammars
  ];


home.sessionVariables.NVIM_TREESITTER_PARSER_DIR =
  "${treesitterGrammars}";

}
