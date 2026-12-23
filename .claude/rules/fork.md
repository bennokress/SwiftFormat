# Wo Entschiedenes hingehört

Die Trennlinie verläuft zwischen **Vorgang** und **Zustand**, nicht zwischen dauerhaft und flüchtig.
Was einen Abschluss hat, bleibt ein Issue. Was keinen hat, steht im Wiki.

| | Ort |
| --- | --- |
| Architekturentscheidungen (ADRs) und ihr Verzeichnis | Wiki, Klon unter `Wiki/` |
| Tasks, Recherche-Aufträge, Entscheidungs-Tickets, Specs, Wayfinder-Maps | GitHub-Issue |
| Begriffsglossar | `GLOSSARY.md` im Wurzelverzeichnis, versioniert |
| Recherche-Befunde | Auflösungs-Kommentar am jeweiligen Recherche-Ticket |

**Das Wiki beschreibt ausschließlich den heute gültigen Zustand.** Ein Recherche-Befund ist dagegen
eine Momentaufnahme mit Datum: Er sagt, wie die Welt zum Zeitpunkt der Erhebung aussah, und gehört
deshalb an sein Ticket und nicht ins Wiki. Wird ein Befund für eine Entscheidung maßgeblich, zitiert
ihn die ADR über ihr Feld `Herkunft`.

Der Klon liegt unter `Wiki/` im Wurzelverzeichnis, ist über `.gitignore` ausgeschlossen und ist ein
eigenes Repository mit eigenem Remote. Eine ADR liest man dort als `Wiki/ADR-NNNN.md`, das
Verzeichnis ist `Wiki/ADR-Verzeichnis.md`.

Eine neue ADR heißt: eine neue Seite im Klon, eine Zeile im Verzeichnis und ein Push am selben Tag,
sonst meckert der Repo-Abgleich. Lies vor der ersten ADR `Wiki/Home.md`. Dort stehen die Regeln für
Aufbau, Benennung und Verweise, und die Eigenheiten des Wikis (flacher Namensraum, Branch, tote Links
ohne Meldung) lassen sich nicht erraten.

**Im Code wird eine ADR nur bei ihrer Kennung genannt, nie verlinkt.** Also „ADR 0014" im Klartext,
ohne Issue-Nummer und ohne URL. Die Nummer ist die dauerhafte Kennung, eine URL auf ein privates
Wiki wäre für jeden ohne Zugang eine Sackgasse.

**Das Glossar ist versioniert.** `GLOSSARY.md` liegt im Repo wie jede andere Datei. Die vereinbarten
Begriffe werden überall benutzt, in Issues, ADRs und Code-Kommentaren.

# Committen und pushen

Committet wird über den Skill `/commit`. Er gilt ab der ersten Änderung, nicht erst beim
Commit: Steht in `.claude/commit.json` unter `branching` `"work": "feature"`, legt die Session
ihren Branch an, bevor sie die erste Datei ändert. Wie ein Branch heißt, wie er zurückkommt und wie
ein Issue endet, steht dort unter `branching` und im Skill `commit-workflow`.

## Agent skills

### Issue tracker

Issues, Specs und Wayfinder-Maps liegen als GitHub-Issues in `bennokress/SwiftFormat`. Siehe
`docs/agents/issue-tracker.md`. Bevor `/to-spec` oder `/to-tickets` etwas veröffentlicht, prüft
ein `Requirements Reviewer` den Entwurf, wie dort unter „Review before publishing“ beschrieben.

### Triage labels

Die fünf Standard-Labels von `/triage`, jeder Name gleich seiner Rolle. Siehe
`docs/agents/triage-labels.md`.

### Domain docs

Single-context: `GLOSSARY.md` im Wurzelverzeichnis, die ADRs im Wiki-Klon unter `Wiki/`. Siehe
`docs/agents/domain.md`.
