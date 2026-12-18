{ username, ... }:

{
  # EXPLANATION: nix-ld allows prebuilt development tools that expect a
  # conventional Linux dynamic linker to run without adding Nix itself to the
  # system packages.
  programs.nix-ld.enable = true;
  virtualisation.docker.enable = true;

  services.postgresql = {
    enable = true;
    # KNOWLEDGE: Prisma resets these project schemas, so the normal user must
    # own them.
    ensureDatabases = [
      # KNOWLEDGE: ensureDBOwnership requires a database with the same name
      # as the role.
      username
      "ci_development"
      "ci_test"
    ];
    ensureUsers = [
      {
        name = username;
        ensureClauses.createdb = true;
        ensureDBOwnership = true;
      }
    ];
  };

  # KNOWLEDGE: The pinned NixOS module runs ensureDatabases and ensureUsers
  # in postgresql-setup. Manage the existing project database owners after
  # that service has created both databases and the role, using the
  # documented idempotent migration hook.
  # https://github.com/NixOS/nixpkgs/blob/8ffbc60b79e394393670d18a3c9a6b3d72aac6eb/nixos/modules/services/databases/postgresql.md#L90-L102
  systemd.services.postgresql-setup.postStart = ''
    psql --dbname postgres --command 'ALTER DATABASE "ci_development" OWNER TO "${username}";'
    psql --dbname postgres --command 'ALTER DATABASE "ci_test" OWNER TO "${username}";'
  '';
}
