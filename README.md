# Mumble Gastro – Updates

Nur Auslieferung des Themes für mumblegastro.de. Die Seite liest hier `mumblegastro-version.json` und `mumblegastro-theme.zip`.

Seit 0.1.7: Der Speicher ist öffentlich lesbar; die Seite braucht keinen GitHub-Schlüssel mehr. Jedes Paket muss mit `php signieren.php <version>` signiert sein (geheimer Schlüssel nur außerhalb des Speichers), sonst spielt die Seite es nicht ein.
