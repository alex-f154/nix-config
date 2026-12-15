# Workaround: TeamViewer 15.84 ships launcher scripts that exec "_.<own name>".
# nixpkgs' wrapProgram renames them to ".<name>-wrapped", so the launcher looks for
# "_.<name>-wrapped" and teamviewerd dies with exit 127. Add the missing links.
# Remove once nixpkgs fixes the package.
{
  nixpkgs.overlays = [
    (final: prev: {
      teamviewer = prev.teamviewer.overrideAttrs (old: {
        postFixup = (old.postFixup or "") + ''
          tv=$out/share/teamviewer/tv_bin
          for f in teamviewerd TeamViewer_Desktop teamviewer-config TeamViewer; do
            if [ -e "$tv/_.$f" ] && [ ! -e "$tv/_.$f-wrapped" ]; then
              ln -s "_.$f" "$tv/_.$f-wrapped"   # launcher finds the real binary again
            fi
          done
        '';
      });
    })
  ];
}
