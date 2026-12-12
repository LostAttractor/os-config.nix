{ config, ... }: {
  programs.lazygit = {
    enable = true;
    settings = {
      git = {
        overrideGpg = true;
        diffRenderers = [
          {
            command = "${config.programs.git.settings.pager.diff} --color always";
            type = "extDiff";
          }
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
