{ ... }:
{
  # OpenCode reads global instructions from its XDG configuration directory.
  # Share the same policy used by Codex, Kimi Code, and Grok Build.
  xdg.configFile."opencode/AGENTS.md".source = ../../files/AGENTS.md;
}
