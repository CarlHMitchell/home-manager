{...}: {
  flake.modules.homeManager.claude = {pkgs, ...}: let
    blockGit = pkgs.writeShellApplication {
      name = "claude-block-git";
      runtimeInputs = [pkgs.jq pkgs.gnugrep];
      text = builtins.readFile ./block-git.sh;
    };
  in {
    # Referenced from a repo's .claude/settings.local.json as
    #   "command": "$HOME/.claude/hooks/block-git.sh"
    # See the PreToolUse/Bash hook config in that repo.
    home.file.".claude/hooks/block-git.sh" = {
      source = "${blockGit}/bin/claude-block-git";
      executable = true;
    };
  };
}
