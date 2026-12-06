# Typemill v2.29.0 mit Chart 2.5.0

Ausgangspunkt für den Upgrade-Test ist das veröffentlichte Chart `typemill-2.4.3`
mit Typemill v2.28.3. Bei aktiviertem `hiderestrictedpageslive` erben Unterseiten
die Zugriffsregeln ihrer Ordner. Installierte Versionen von BetterSearch, AskTheDocs
und MCP müssen beim Upgrade mit berücksichtigt werden. [Versionshinweise von Typemill](https://typemill.net/news/typemill-2-29-0-second-brain-with-claude-and-typemill).

## Image und Theme

| Prüfpunkt | Ergebnis |
|---|---|
| OCI-Index | `sha256:01c8223476b9c23017a4e38bdcdd5ed75d6d6086f31d16dc352477fc54a471e3` |
| Linux/amd64-Manifest | `sha256:ee8d29373681a22a6bbce3f0f16f4fcfe3b145fd5c9e391bce71ec674dbec124` |
| Laufzeit | Apache auf Port 80, PHP 8.5.13, PHPMailer 7.3.0 |
| Mitgeliefertes Theme | Cyanine 2.6.0 |
| SHA-256 der neuen `cyanine.yaml` | `d6020a19b09fb5363d77e0041ca3ea72e0c2046f919512810990930f37bb7eec` |

Die Metadaten und Anwendungsschichten wurden anhand der Digests geprüft.
Gegenüber 2.5.1 ergänzt die Theme-Konfiguration den optionalen Button zum
Seitenanfang. Die historische Cyanine-Migration erkennt die neue Originaldatei
anhand von Pfad und Prüfsumme. Bereits installierte Themes behalten ihre Version.
[Upstream-Vergleich](https://github.com/typemill/typemill/compare/v2.28.3...v2.29.0)
und [Docker-Hub-Tag](https://hub.docker.com/v2/repositories/kixote/typemill/tags/v2.29.0).

## Prüfungen wiederholen

```bash
helm lint charts/typemill --strict
helm unittest charts/typemill
scripts/verify-image-digests.sh
bash scripts/test-auth-runtime.sh 2.29.0
```

Der Laufzeittest verwendet einen eigenen Namespace auf einem kind-Cluster.
Er vergleicht PVC-Identität, Konfiguration, Administrator-Passwort und bearbeitete
Dateien vor und nach Upgrade und Neustart. Weitere Installationen prüfen das
Setup über HTTP, das neue Theme im strikten Migrationsmodus, den Betrieb ohne
Persistenz sowie das erste Login mit aktivierter KI auf neuen und zuvor nur
teilweise eingerichteten Volumes.
