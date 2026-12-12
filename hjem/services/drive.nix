{pkgs, ...}: {
  packages = [
    # fix update popup grabbing input
    (pkgs.pcloud.overrideAttrs (old: {
      postFixup =
        (old.postFixup or "")
        + ''
          substituteInPlace "$out/bin/pcloud" \
            --replace-fail \
              "exec \"$out/app/pcloud\"" \
              "exec \"$out/app/pcloud\" --ozone-platform=wayland \"\$@\""
        '';
    }))
  ];
}
