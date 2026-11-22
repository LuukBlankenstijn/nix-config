{
  runCommand,
  writeShellApplication,
  coreutils,
  gawk,
  libnotify,
  xdg-terminal-exec,
  nix-index,
}:
let
  index =
    runCommand "noctalia-comma-index.tsv"
      {
        nativeBuildInputs = [
          nix-index
          gawk
        ];
      }
      ''
        nix-locate --at-root --color never --regex '/share/applications/[^/]+\.desktop$' > desktop-entries
        nix-locate --at-root --color never --type x --type s --regex '/bin/[^/]+' > binaries
        awk -f ${./index.awk} desktop-entries binaries | LC_ALL=C sort -u > $out
      '';
in
writeShellApplication {
  name = "noctalia-comma";
  runtimeInputs = [
    coreutils
    gawk
    libnotify
    xdg-terminal-exec
  ];
  runtimeEnv.NOCTALIA_COMMA_INDEX = index;
  text = builtins.readFile ./noctalia-comma.sh;
}
