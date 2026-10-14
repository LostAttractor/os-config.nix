{
  lib,
  buildNpmPackage,
  fetchzip,
  nodejs_24,
  autoPatchelfHook,
  stdenv,
  jq,
}:
buildNpmPackage (finalAttrs: {
  pname = "rea-agents";
  version = "6.4.0";

  # The npm release includes the compiled CLI and MCP server.
  src = fetchzip {
    url = "https://registry.npmjs.org/rea-agents/-/rea-agents-${finalAttrs.version}.tgz";
    hash = "sha256-aJTYn9CZchdwJLBMn9no4C2EGBO6XemsH3J0GU1DqWM=";
  };

  nodejs = nodejs_24;
  npmDepsHash = "sha256-swbjGsWX/zoQXgR2F5R22Ff8qedS4ZHCz67QBf7phaE=";
  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];

  # Runtime-only lock from the npm release's gitHead:
  # a56f7bb668ab23fec8d33f7af353ac7ed2fe1895.
  postPatch = ''
    cp ${./package-lock.json} package-lock.json
    ${lib.getExe jq} 'del(.devDependencies)' package.json > package.json.tmp
    mv package.json.tmp package.json
  '';

  dontNpmBuild = true;
  dontNpmPrune = true;
  npmFlags = [
    "--ignore-scripts"
    "--omit=dev"
  ];
  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ nodejs_24 ])
  ];

  meta = {
    description = "Reverse engineering CLI and MCP server for agents";
    homepage = "https://github.com/morluto/rea";
    license = lib.licenses.mit;
    mainProgram = "rea";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
