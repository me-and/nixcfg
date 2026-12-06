final: prev:
let
  patch = final.mypkgs.fetchGitHubPR {
    owner = "OfflineIMAP";
    repo = "offlineimap3";
    pr = 251;
    version = 2;
    hash = "sha256-0Px5AeyjXVutYKqhxblJqyh68ahGspPfBrIu42K9qak=";
  };
in
{
  offlineimap = prev.offlineimap.overrideAttrs (prevAttrs: {
    patches = prevAttrs.patches or [ ] ++ [ patch ];
  });
}
