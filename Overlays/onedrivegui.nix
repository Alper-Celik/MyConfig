inputs: final: prev: {
  # nixpkgs' onedrivegui derivation uses pname = "onedrivegui", but the
  # project's own metadata calls itself "onedrive_gui" (PEP 503 normalizes
  # that to "onedrive-gui", which is not "onedrivegui"). Since the
  # pythonMetadataCheckHook was added the build fails at
  # pythonMetadataCheckPhase with "No package metadata was found for
  # onedrivegui". Use the normalized name so the lookup matches; the installed
  # files and the postFixup rename of the binary are unaffected.
  onedrivegui = prev.onedrivegui.overridePythonAttrs (oldAttrs: {
    pname = "onedrive-gui";
  });
}
