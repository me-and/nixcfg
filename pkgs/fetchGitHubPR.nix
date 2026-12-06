# TODO Add warnings if version != 2
{ fetchpatch, fetchpatch2 }:
{
  owner,
  repo,
  pr,
  version ? 1,
  ...
}@args:
let
  fetchpatch' =
    if version == 1 then
      fetchpatch
    else if version == 2 then
      fetchpatch2
    else
      throw "fetchGitHubPR `version` argument should be `1` or `2`";
in
fetchpatch' (
  {
    name = "${toString pr}.patch";
    url = "https://github.com/${owner}/${repo}/pull/${toString pr}.patch?full_index=1";
  }
  // removeAttrs args [
    "owner"
    "repo"
    "pr"
    "version"
  ]
)
