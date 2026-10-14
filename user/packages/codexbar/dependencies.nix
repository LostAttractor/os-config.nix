{ fetchFromGitHub }:
{
  commander = fetchFromGitHub {
    owner = "steipete";
    repo = "Commander";
    rev = "bd219c4ee9032fee3e009856f81fcc6ec09a85f4";
    hash = "sha256-ifvtIi8dazkjgNL2oP78ULNaqHYZLMxv4RGfNtMOS68=";
  };
  sweetcookiekit = fetchFromGitHub {
    owner = "steipete";
    repo = "SweetCookieKit";
    rev = "d5ea6d92298779ec0c3ddf7d3d99da186a305e14";
    hash = "sha256-Zth3/GmKdt3nlJhbpI3e5ifAsotYOAS6+s7RFc9v6Jk=";
  };
  swift-asn1 = fetchFromGitHub {
    owner = "apple";
    repo = "swift-asn1";
    rev = "d9a5b37470adc940d22c3bcd5ca6953a516b727f";
    hash = "sha256-p38YLHFz0CTctI7Xi3Apprg7sMVGknp8wlZo5Lb0xL4=";
  };
  swift-crypto = fetchFromGitHub {
    owner = "apple";
    repo = "swift-crypto";
    rev = "da9d28d69ebe3894b18376c8f2395c2f37b8448f";
    hash = "sha256-el/xcTRZhTtyoTC8njY0ygsvRvQYeiRVFGDIntcP/IU=";
  };
  swift-log = fetchFromGitHub {
    owner = "apple";
    repo = "swift-log";
    rev = "9c6fb14227f55d8f711ce3847dc2f419fb0ecacb";
    hash = "sha256-r8qF7bM+Fwbc/rdtfqUdspztztcXL8xPftn9gs43qo0=";
  };
}
