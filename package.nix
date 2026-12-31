# SPDX-License-Identifier: AGPL-3.0-or-later
# Football with Sona. Copyright (C) 2026 Carol and Josh (jhdrummer3).
{ lib, stdenv, gjs, gtk3, gobject-introspection, wrapGAppsHook3, gst_all_1, at-spi2-core
, gsettings-desktop-schemas, python3, espeak-ng, procps, nodejs, flac }:

stdenv.mkDerivation {
  pname = "football-with-sona";
  version = "1.7.0";
  src = lib.fileset.toSource { root = ./.; fileset = lib.fileset.unions [ ./www ./linux ./data ./tests ./scripts/unpack-voices.sh ]; };
  nativeBuildInputs = [ wrapGAppsHook3 gobject-introspection nodejs flac ];
  buildInputs = [ gjs gtk3 at-spi2-core gsettings-desktop-schemas gst_all_1.gstreamer gst_all_1.gst-plugins-base gst_all_1.gst-plugins-good ];
  dontBuild = true;
  doCheck = true;
  checkPhase = ''
    runHook preCheck
    node tests/test_football.js 8
    runHook postCheck
  '';
  installPhase = ''
    runHook preInstall
    d=$out/share/football-with-sona
    mkdir -p $d/www $d/linux $out/bin
    cp -r www/lines.js www/world.js www/football.js www/saves.js www/voices www/sfx $d/www/
    chmod -R u+w $d/www/voices
    bash scripts/unpack-voices.sh $d/www/voices   # the voices are uncompressed on Linux
    cp linux/main.js linux/speak_helper.py linux/app_voices.py $d/linux/
    cat > $out/bin/football-with-sona <<SH
    #!${stdenv.shell}
    exec ${gjs}/bin/gjs $d/linux/main.js "\$@"
    SH
    chmod +x $out/bin/football-with-sona
    install -Dm644 data/org.sona.FootballWithSona.desktop $out/share/applications/org.sona.FootballWithSona.desktop
    install -Dm644 data/org.sona.FootballWithSona.svg $out/share/icons/hicolor/scalable/apps/org.sona.FootballWithSona.svg
    runHook postInstall
  '';
  preFixup = ''
    gappsWrapperArgs+=(--prefix PATH : ${lib.makeBinPath [ python3 espeak-ng procps ]})
  '';
  meta = {
    description = "Football with Sona: American football for blind and sighted players";
    license = lib.licenses.agpl3Plus;
    mainProgram = "football-with-sona";
    platforms = lib.platforms.linux;
  };
}
