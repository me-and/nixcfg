# TODO Add warnings if version != 2
{ fetchpatch, fetchpatch2 }:
{
  owner,
  repo,
  commit,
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
      throw "fetchGitHubPatch `version` argument should be `1` or `2`";
in
fetchpatch' (
  {
    name = "${commit}.patch";
    url = "https://github.com/${owner}/${repo}/commit/${commit}.patch?full_index=1";
  }
  // removeAttrs args [
    "owner"
    "repo"
    "commit"
    "version"
  ]
)
