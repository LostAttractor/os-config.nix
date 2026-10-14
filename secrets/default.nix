{ lib, user, ... }:
{
  imports = [ ./cert ];
  sops.defaultSopsFile = ./secrets.yaml;

  sops.secrets = lib.genAttrs [
    "chromium/api-key"
    "chromium/client-id"
    "chromium/client-secret"
    "llm/api-base"
    "llm/api-key"
  ] (_: {
    owner = user;
    mode = "0400";
  });
}
