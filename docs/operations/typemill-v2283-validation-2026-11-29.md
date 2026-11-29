# Typemill v2.28.3 / Chart 2.4.3 – PR-Validierung

## Umfang und Quellen

Ergänzung des bestehenden [PR #48](https://github.com/CodeOpsMS/typemill-helm-chart/pull/48)
auf `chore/update-typemill-v2.28.3`, ausgehend vom veröffentlichten Chart 2.4.2.
Release und OCI-Paket werden durch den vorhandenen Release-Workflow nach dem
Merge erstellt.

Quellen: [Upstream-Release](https://github.com/typemill/typemill/releases/tag/v2.28.3),
[Quellvergleich](https://github.com/typemill/typemill/compare/v2.28.2...v2.28.3),
[Docker-Hub-Metadaten](https://hub.docker.com/v2/repositories/kixote/typemill/tags/v2.28.3).
Upstream umfasst die Commits `02b19bb87ab285172f6cb5dc70cb022d7f1f0534`
und `20deac7183caea7bd0f7552dfe79e5afb55afa11` mit Änderungen in Dockerfile,
Composer-/npm-Lockdateien und der Versionsangabe in `defaults.yaml`.

## Sicherheitsupdate und Kompatibilität

Der Upstream-Dockerfile verwendet jetzt `php:8.5-apache-trixie`, um das
PHP-Sicherheitsupdate vom 19. November einzuschließen. Das geprüfte Image enthält
PHP 8.5.13; der Chart pinnt weiterhin einen unveränderlichen Digest. Die
Artifact-Hub-Metadaten kennzeichnen den Release deshalb als Sicherheitsupdate.

Die geprüften Anwendungsschichten und die installierten Composer-Metadaten
bestätigen PHPMailer 7.2.0, Slim PSR-7 1.8.1 und Laravel Serializable Closure
2.2.0. Auch npm-Abhängigkeiten wurden upstream aktualisiert.

Die nativen Klassen bleiben unverändert:

| Datei | SHA-256 |
|---|---|
| `Models/Settings.php` | `8c5530b58d44676fb03c609652d32cb9f7a641cbba9b4a0cf385a9fd2aafad4c` |
| `Models/User.php` | `adce2bb0bf8a48a410b18a62aaf05b43cf5842374487c51b4a74c48e4baeec7d` |

Cyanine 2.5.1 und die drei für die historische Migration geprüften Theme-Dateien
haben dieselben Hashes wie in v2.28.2. Startskript, Port 80 und alle sieben
persistenten Pfade bleiben kompatibel. Daher sind keine neuen Migrationen oder
Anwendungspatches erforderlich. Explizite Image-Pins beim Upgrade prüfen und
das PVC vorher sichern. Bereits fehlende Passwort-Hashes müssen weiterhin über
Backup oder konfigurierte Wiederherstellung repariert werden; deren
FQDN-Anforderung bleibt bestehen. Der separate yq-PR #47 bleibt unabhängig.

## Image-Pins

Alle vier Pins wurden mit `scripts/verify-image-digests.sh` gegen Docker Hub geprüft.

| Container | Tag | OCI-Index-Digest |
|---|---|---|
| Typemill | `v2.28.3` | `sha256:09fb12d4cb50e481ceb087886f04b39ce1028bbf7bd485a1e99657995a2ee7ba` |
| Historische Migration | `v2.26.0` | `sha256:628f79a08cc75bc07777ae4b95312fb9770a531645789e698f12f96de6624156` |
| AI-Bootstrap | `4.54.1` | `sha256:4b3d9475d65571d28cbb19544d3820ec2945e4c8b2f18279394282b8dc3a592e` |
| Helm-Test | `1.38.0` | `sha256:a46257e06c82ad85242d0d38077d0a52d9896389ca60a1a59d3463db586e5fa4` |

Das Linux/amd64-Manifest von Typemill ist
`sha256:6ce5de90910e9e9fa4f4bbeaa95f16aed11037b1924197494b7b3d9ac8f3d248`.

## Prüfungen

Lokal bestanden mit Helm 4.3.2 alle 156 Unit-Tests, striktes Helm-Linting,
repräsentative AI-Renderings, Bash-Syntax, ShellCheck, die Image-Digest-Prüfung
und die Paketierung als `typemill-2.4.3.tgz`.

`scripts/test-v2283-runtime.sh` verwendet die gemeinsame Auth-/Persistenzregression
mit explizit geprüfter Version, PHP-Version, Image-Digests und Upgrade-Basis
`typemill-2.4.2`. Der Aufruf für v2.28.2 bleibt mit seinen bisherigen Erwartungen
erhalten. Die Tests verweigern Nicht-kind-Kontexte und verwenden ausschließlich
einen zufälligen, UID-geprüften Test-Namespace mit anschließender Bereinigung.

Die vier Helm-CI-Jobs prüfen:

- Upgrade von 2.28.2 mit gültigem Administratorkonto, Login und Neustart;
- echte HTTP-Ersteinrichtung, Setup-Auto-Login, frische Login-Session und Ablehnung
  eines falschen Passworts;
- Erhalt des Passwort-Hashes bei Benutzeränderungen, Upgrade und Neustart;
- PHP 8.5.13, die aktualisierten Composer-Bibliotheken und native Anwendungsklassen;
- unveränderte PVC-Identität, sieben Datenpfade, Einstellungen und Themes;
- Cyanine-Initialisierung, strikten Neustart und Schutz angepasster Dateien;
- Installation ohne Persistenz, AI-Bootstrap, Service-Verbindungstests und Bereinigung.

Die Authentifizierungs-Fixture verwendet ausschließlich lokale HTTP-Ziele und
ein synthetisches Konto mit zufälligem Passwort über stdin. Externe
Authentifizierungsanbieter, SMTP und AI-Dienste werden nicht aufgerufen.
Die CI-Ergebnisse stehen in den [PR-Prüfungen](https://github.com/CodeOpsMS/typemill-helm-chart/pull/48/checks).
