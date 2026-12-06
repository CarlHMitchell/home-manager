{...}: {
  flake.modules.homeManager.zellij = {
    config,
    lib,
    pkgs,
    ...
  }: {
    programs.zellij = {
      enable = true;
      # The native window (`zellij terminal`) dlopens Wayland/X11/EGL/Vulkan, which the nix
      # binary can't find on a non-NixOS host. Provide them from nixpkgs (mesa = software/GPU
      # drivers from nix; the host's NVIDIA driver can't be mixed into a nix-glibc process).
      package = let
        gfxLibs = lib.makeLibraryPath [
          pkgs.wayland
          pkgs.libxkbcommon
          pkgs.libGL
          pkgs.vulkan-loader
          pkgs.libx11
          pkgs.libxcursor
          pkgs.libxi
          pkgs.libxrandr
          pkgs.mesa
        ];
      in
        pkgs.symlinkJoin {
          name = "zellij-wrapped";
          inherit (pkgs.zellij) version meta;
          paths = [pkgs.zellij];
          nativeBuildInputs = [pkgs.makeWrapper];
          postBuild = ''
            wrapProgram $out/bin/zellij \
              --prefix LD_LIBRARY_PATH : ${gfxLibs} \
              --set-default __EGL_VENDOR_LIBRARY_DIRS ${pkgs.mesa}/share/glvnd/egl_vendor.d \
              --set-default VK_ICD_FILENAMES ${pkgs.mesa}/share/vulkan/icd.d/lvp_icd.x86_64.json
          '';
        };
      enableBashIntegration = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
      settings = {
        # copy_on_select = false;
        copy_command = "wl-copy";
        default_shell = "${pkgs.zsh}/bin/zsh";
        show_startup_tips = false;
      };
    };

    programs.plasma.configFile = {
      kdeglobals.General.TerminalApplication="${pkgs.zellij.outPath}/bin/zellij terminal";
      kdeglobals.General.TerminalService="dev.zellij.Zellij.desktop";
    };

    # Default layout (mirrors the built-in one) plus swap layouts for deterministic pane placement:
    #   2 panes: left | right
    #   3 panes: left | (right top / right bottom)
    #   4+ panes: (left top / left bottom) | (right top / right bottom ...)
    xdg.configFile."zellij/layouts/default.kdl".text = ''
      layout {
          default_tab_template {
              pane size=1 borderless=true {
                  plugin location="zellij:tab-bar"
              }
              children
              pane size=2 borderless=true {
                  plugin location="zellij:status-bar"
              }
          }
          tab
          swap_tiled_layout name="two" {
              tab max_panes=2 {
                  pane split_direction="vertical" {
                      pane
                      pane
                  }
              }
          }
          swap_tiled_layout name="three" {
              tab max_panes=3 {
                  pane split_direction="vertical" {
                      pane
                      pane split_direction="horizontal" {
                          pane
                          pane
                      }
                  }
              }
          }
          swap_tiled_layout name="four" {
              tab min_panes=4 {
                  pane split_direction="vertical" {
                      pane split_direction="horizontal" {
                          pane
                          pane
                      }
                      pane split_direction="horizontal" {
                          pane
                          pane
                      }
                  }
              }
          }
      }
    '';
  };
}
