#!/bin/sh
# Einmalig (14.12.2026): auf mumble-imbiss.de nur die Update-Datei 1.5.5 -> 1.5.6 ersetzen.
# (Die alte Fassung liegt zusätzlich unverändert in der Git-Geschichte dieses Speichers.)
# Ersetzt nur, wenn die vorhandene Datei genau 1.5.5 ist und Paket und Datei die geprüften Prüfsummen haben.
F=/var/www/k19617-1/apps/mumbleimbiss/wp-content/themes/mumble/inc/update.php
[ -f "$F" ] || F=$(find /var/www/k19617-1 -path '*mumbleimbiss*/themes/mumble/inc/update.php' 2>/dev/null | head -1)
[ -n "$F" ] && [ -f "$F" ] || { echo "NICHTS GETAN: Datei nicht gefunden"; exit 0; }
A=$(sha256sum "$F" | cut -c1-64)
NEU=2bc3a59e0dba0910c5f644dbdc7af02f82bd1e86b3a1873f057747cf8997b3ee
[ "$A" = "$NEU" ] && { echo "SCHON ERSETZT $F"; exit 0; }
[ "$A" = "84d3bd477b2415eeaa02b47514eccf2bc71e3b770373473e495e0637bc1bd8a5" ] || { echo "NICHTS GETAN: unbekannter Stand $A $F"; exit 0; }
T=$(mktemp -d) || exit 0
curl -fsSL https://raw.githubusercontent.com/mumblegastro-erika/mumble-gastro-update/main/mumble-imbiss-theme.zip -o "$T/z.zip" \
 && [ "$(sha256sum "$T/z.zip" | cut -c1-64)" = "f35d147a52afd9104b1127c761dadd0bd3f755b5d70b0710343cbbb00a0190a4" ] \
 && unzip -q -o "$T/z.zip" mumble/inc/update.php -d "$T" \
 && [ "$(sha256sum "$T/mumble/inc/update.php" | cut -c1-64)" = "$NEU" ] \
 && cp -p "$F" /tmp/sicherung-imbiss-update-1.5.5.php.txt \
 && cp "$T/mumble/inc/update.php" "$F" \
 && [ "$(sha256sum "$F" | cut -c1-64)" = "$NEU" ] && echo "ERSETZT $F" || echo "NICHTS GETAN: Prüfung fehlgeschlagen"
rm -rf "$T"
