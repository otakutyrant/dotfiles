{
  config,
  lib,
  tyrantSkills,
  ...
}:

let
  relativeRoot = "agents/skills";
  sharedRoot = "${config.xdg.dataHome}/${relativeRoot}";
  entries = builtins.readDir tyrantSkills;
  names = builtins.filter (
    name: entries.${name} == "directory" && builtins.pathExists "${tyrantSkills}/${name}/SKILL.md"
  ) (builtins.attrNames entries);
  # Link complete skill directories so clients can resolve supporting assets.
  discoveryLinks =
    root:
    lib.genAttrs (map (name: "${root}/${name}") names) (target: {
      source = config.lib.file.mkOutOfStoreSymlink "${sharedRoot}/${baseNameOf target}";
    });
in
{
  xdg.dataFile = lib.genAttrs (map (name: "${relativeRoot}/${name}") names) (target: {
    source = "${tyrantSkills}/${baseNameOf target}";
  });

  xdg.configFile =
    discoveryLinks "codex/skills"
    // discoveryLinks "kimi-code/skills"
    // discoveryLinks "grok/skills"
    // discoveryLinks "opencode/skills";

  # Cindy's cross-engine host catalog still searches this legacy path.
  home.file = discoveryLinks ".agents/skills";
}
