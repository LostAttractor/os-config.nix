_: {
  programs.lazygit = {
    enable = true;
    settings = {
      git = {
        overrideGpg = true;
        diffRenderers = [
          {
            command = "difft";
            type = "extDiff";
          }
        ];
      };
      gui = {
        mouseEvents = false;
        showNumstatInFilesView = true;
        showDivergenceFromBaseBranch = "arrowAndNumber";
        filterMode = "fuzzy";
      };
    };
  };
}
