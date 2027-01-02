# https://github.com/NixOS/nixpkgs/pull/609177
final: prev: {
  quodlibet-without-gst-plugins = prev.quodlibet-without-gst-plugins.overridePythonAttrs {
    dontCheckPythonMetadata = true;
  };
}
