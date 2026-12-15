{
  lib,
  fetchFromGitHub,
  stdenv,
  fetchPnpmDeps,
  nodejs-slim_24,
  pnpm_10,
  pnpmConfigHook,
  makeWrapper,
  ripgrep,
  fd,
}:

let
  # Kimi Code's native executable requires Node.js 24.15.0 or newer.
  nodejs-slim = nodejs-slim_24;
  # Upstream targets pnpm 10; the current stable pnpm_10 receives security
  # fixes without moving this build to the incompatible pnpm 12 default.
  # Override pnpm's supported slim runtime argument to avoid its legacy
  # `nodejs` compatibility warning during Home-Manager evaluation.
  pnpm = pnpm_10.override { inherit nodejs-slim; };
  src = fetchFromGitHub {
    owner = "MoonshotAI";
    repo = "kimi-code";
    rev = "914549ff404ade6c8ff5d55ad23c8d9c4fbf3e58";
    hash = "sha256-DA/n7uuGJjM6q9ZDRUqjtIXzD4xAMPHxL363NLMeOKQ=";
  };
  appPackage = builtins.fromJSON (builtins.readFile "${src}/apps/kimi-code/package.json");
  nativeTarget = "linux-x64";
  workspaceNames = [
    "@moonshot-ai/acp-server"
    "@moonshot-ai/agent-core-v2"
    "@moonshot-ai/app-client"
    "@moonshot-ai/app-components"
    "@moonshot-ai/app-composer"
    "@moonshot-ai/app-core"
    "@moonshot-ai/app-i18n"
    "@moonshot-ai/app-markdown"
    "@moonshot-ai/app-ui"
    "@moonshot-ai/core"
    "@moonshot-ai/kap-server"
    "@moonshot-ai/migration-legacy"
    "@moonshot-ai/minidb"
    "@moonshot-ai/kimi-code-sdk"
    "@moonshot-ai/kimi-code-oauth"
    "@moonshot-ai/klient"
    "@moonshot-ai/pi-tui"
    "@moonshot-ai/kimi-code-product"
    "@moonshot-ai/remote-control"
    "@moonshot-ai/session-import"
    "@moonshot-ai/kimi-telemetry"
    "@moonshot-ai/testkit"
    "@moonshot-ai/tree-sitter-bash"
    "@moonshot-ai/vite-preset"
    "kimi-code-app"
    "@moonshot-ai/kimi-code"
    "kimi-code"
    "@moonshot-ai/vis"
    "@moonshot-ai/vis-server"
    "@moonshot-ai/vis-web"
    "kimi-code-docs"
    "@moonshot-ai/scenarios"
    "@moonshot-ai/e2e"
  ];
  pnpmWorkspaces = [ "." ] ++ workspaceNames;
in

stdenv.mkDerivation {
  pname = "kimi-code";
  inherit (appPackage) version;
  inherit src;
  patches = [ ./kimi-code-refresh-managed-auth.patch ];

  pnpmDeps = fetchPnpmDeps {
    pname = "kimi-code";
    inherit (appPackage) version;
    inherit src pnpm pnpmWorkspaces;
    fetcherVersion = 5;
    hash = "sha256-NSr1GLiiro0rOIn1iA7fPi+IiQCCBKbfHDwtGDhfRcM=";
  };

  nativeBuildInputs = [
    nodejs-slim
    pnpm
    (pnpmConfigHook.override { inherit pnpm; })
    makeWrapper
  ];

  dontStrip = true;

  # no-bash-allow: Nix stdenv runs this build or wrapper phase through its shell interface.
  buildPhase = ''
    runHook preBuild
    export KIMI_CODE_BUILD_TARGET=${nativeTarget}
    node apps/kimi-code/scripts/sync-web-dist.mjs
    node apps/kimi-code/scripts/check-web-assets.mjs
    pnpm --filter=@moonshot-ai/kimi-code run build:native:sea
    runHook postBuild
  '';

  # no-bash-allow: Nix stdenv runs this build or wrapper phase through its shell interface.
  installPhase = ''
    runHook preInstall
    install -Dm755 \
      "apps/kimi-code/dist-native/bin/${nativeTarget}/kimi" \
      "$out/bin/kimi"
    runHook postInstall
  '';

  # no-bash-allow: Nix stdenv runs this build or wrapper phase through its shell interface.
  postInstall = ''
    wrapProgram $out/bin/kimi --prefix PATH : ${
      lib.makeBinPath [
        ripgrep
        fd
      ]
    }
  '';

  meta = {
    description = "Kimi Code CLI";
    homepage = "https://github.com/MoonshotAI/kimi-code";
    license = lib.licenses.mit;
    mainProgram = "kimi";
    platforms = [ "x86_64-linux" ];
  };
}
