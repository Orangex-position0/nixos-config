{ pkgs, ... }:

{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";

    fcitx5 = {
      # 使用 Wayland 输入法前端，适用于 Niri
      waylandFrontend = true;

      addons = with pkgs; [
        # GTK 应用程序输入法支持
        fcitx5-gtk

        # Rime 输入法引擎及输入方案
        (fcitx5-rime.override {
          rimeDataPkgs = [
            rime-data  # Rime 基础数据及默认方案
            rime-ice   # 雾凇拼音
          ];
        })
      ];
    };
  };
}
