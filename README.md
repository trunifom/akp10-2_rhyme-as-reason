# Reimt sich Erfolg? – Empirische Evaluation des «Rhyme-as-Reason»-Nudges für Chili Health

> **Hochschulmodul:** AKP10-2 – *Application of Behavioral Insights*  
> **Praxispartner:** Chili Health (Fitnessstudio)  
> **Auswertung & Reporting:** Vollständig reproduzierbare R- & Quarto-Pipeline nach **APA-7-Standard** (Interaktives HTML & Wissenschaftliches PDF)

---

## Inhaltsverzeichnis

1. [Projektkontext und Forschungsfrage](#1-projektkontext-und-forschungsfrage)
2. [Experimentelles Design und Stimuli](#2-experimentelles-design-und-stimuli)
3. [Ordnerstruktur und Zeitstempel-Namenskonvention](#3-ordnerstruktur-und-zeitstempel-namenskonvention)
4. [Voraussetzungen und Schnellstart](#4-voraussetzungen-und-schnellstart)
5. [Anleitung: Eigene Unipark-Echtdaten einbinden](#5-anleitung-eigene-unipark-echtdaten-einbinden)
6. [Zentrale Einstellungen (`SETTINGS`) und Filterkaskade](#6-zentrale-einstellungen-settings-und-filterkaskade)
7. [Vergleich der Ausgabeformate: Interaktives HTML vs. APA-7-PDF](#7-vergleich-der-ausgabeformate-interaktives-html-vs-apa-7-pdf)
8. [Überblick über die statistische Auswertungspipeline](#8-überblick-über-die-statistische-auswertungspipeline)
9. [Checkliste für den Abschluss mit den echten Unipark-Daten](#9-checkliste-für-den-abschluss-mit-den-echten-unipark-daten-mastermodul-akp10-2)

---

## 1. Projektkontext und Forschungsfrage

Im Rahmen des Moduls **AKP10-2 (Application of Behavioral Insights)** wurde für das Fitnessstudio **Chili Health** untersucht, ob eine subtile sprachliche Anpassung der Entscheidungsarchitektur (*Nudge*) am Snackautomaten beim Studioausgang die Kaufbereitschaft für eiweisshaltige Regenerationsprodukte steigert.

Geprüft wird der **«Rhyme-as-Reason»-Effekt** (Reim-als-Grund-Effekt): Gereimte Botschaften weisen eine höhere kognitive Verarbeitungsflüssigkeit (*Processing Fluency*) auf als inhaltsgleiche ungereimte Aussagen und werden dadurch als eingängiger, stimmiger und überzeugender wahrgenommen.

- **Forschungsfrage:** *Erhöht ein gereimter Hinweis neben dem Snackautomaten am Ausgang des Fitnessraums die angegebene Kaufwahrscheinlichkeit für ein eiweisshaltiges Produkt im Vergleich zu einem inhaltsgleichen ungereimten Hinweis?*
- **Hypothesen:**
  - **$H_0$:** $\mu_{\text{Reim}} \le \mu_{\text{Kontrolle}}$ (ungerichtet: $\mu_{\text{Reim}} = \mu_{\text{Kontrolle}}$)
  - **$H_1$:** $\mu_{\text{Reim}} > \mu_{\text{Kontrolle}}$ (ungerichtet: $\mu_{\text{Reim}} \neq \mu_{\text{Kontrolle}}$)

---

## 2. Experimentelles Design und Stimuli

Die Erhebung erfolgt als randomisiertes **Online-Experiment (Between-Subjects)** in **Unipark** (Zufallszuweisung über die Variable `c_0002`). Der Chili-Food-Zweig umfasst **drei Bedingungen**; die Auswertung gliedert sich in drei Bereiche:

| Bereich | Vergleich | Status |
| :--- | :--- | :--- |
| **A** | Rhyme-as-Reason (Gruppe 2, `c_0002 = 2`, `v_100`) vs. Kontrolle (`c_0002 = 1`, `v_99`) | a priori, bestätigend (gerichtete Hypothese) |
| **B** | Anthropomorphismus (Gruppe 6: Chili-Figur mit Gesicht, `c_0002 = 3`, `v_101`) vs. dieselbe Kontrolle | explorativ (Stimulus im Codebuch nicht dokumentiert) |
| **C** | Gemeinsame Darstellung, paarweise Kontraste (Holm), explorative Sensitivitätsanalyse ohne `0 %`-Antworten | explorativ |

> **Gruppenzuordnung:** Gruppe 6 wird ausschliesslich über **`c_0002 = 3`** identifiziert. Die Variable `c_0006` ist keine Gruppenvariable (im Export bei allen Personen der Filtercode `-66`). Jede Person beantwortet genau **eine** Kaufwahrscheinlichkeitsfrage (`v_99` / `v_100` / `v_101`); die übrigen tragen `-66` und werden nie als `0 %` gewertet. Die Kontrollgruppe ist für beide Nudges dieselbe und wird in der Gesamtstichprobe nur einmal gezählt.

**Einleitende Coverstory (beide Gruppen identisch):**
> *«Stell dir vor, du trainierst regelmässig in einem Fitnesscenter. Gerade hast du dein übliches Training beendet, dich in der Garderobe umgezogen und deine Sachen gepackt. Auf dem Weg zum Ausgang siehst du Folgendes:»*

**Gegenüberstellung der Versuchsbedingungen (`c_0002`):**

| Bedingung | Code (`c_0002`) | Aufschrift neben dem Snackautomaten |
| :--- | :---: | :--- |
| **Kontrollgruppe (ohne Reim)** | `1` | *«Tolle Leistung! Mit deinem Training bleibst du fit & stark, hol dir jetzt als letzten Schritt eine Stärkung!»* |
| **Experimentalgruppe (mit Reim; Gruppe 2)** | `2` | *«Tolle Leistung! Mit deinem Training bleibst du stark & fit, hol dir jetzt eine Stärkung als letzten Schritt»* |
| **Anthropomorphismus (Gruppe 6)** | `3` | *Chili-Figur mit Gesicht (Angabe der Projektgruppe; Wortlaut/Bild nicht im Codebuch)* |

Der Wortlaut der Schilder stammt aus der Projektdokumentation, nicht aus dem Codebuch.

**Primäre abhängige Variable (AV):**
- *«Wie wahrscheinlich ist es, dass du dir jetzt direkt etwas Nahrhaftes am Automaten holst (z.B. einen Proteinshake oder eine andere Mahlzeit mit Eiweiss)?»*
- Kontinuierlicher **Schieberegler von 0 bis 100 %** (metrisch skaliert).

**Erhobene Kontroll- und Systemvariablen:**
- **Alter:** Offene Zahleneingabe in Jahren (metrisch)
- **Geschlecht:** Radiobuttons (nominalskaliert)
- **Höchster Ausbildungsgrad:** Radiobuttons (ordinalskaliert)
- **Monatliches Einkommen:** Radiobuttons (ordinalskaliert)
- **Hochschulimmatrikulation:** aktuell an einer Schweizer Hochschule immatrikuliert (nominal/binär: Ja/Nein)
- **Unipark-Systemvariablen:** `lfdn` (ID), `dispcode` (Abschlussstatus), `duration` (Bearbeitungsdauer in Sekunden)

---

## 3. Ordnerstruktur und Zeitstempel-Namenskonvention

Sämtliche generierten Ausgabeordner sowie alle gerenderten Berichte, Abbildungen und Tabellen erhalten automatisch einen konsistenten Zeitstempel-Präfix im Format **`YYYY-MM-DD_HH-MIN_[Name]`** (Zeitzone `Europe/Zurich`), gesteuert über die Quarto-Hooks `R/pre_render_timestamp.R` und `R/post_render_organize.R`:

```text
akp10-2_rhyme-as-reason/
├── auswertung_chili_health.qmd          # Hauptdokument (R & Quarto, APA-7-konform)
├── _quarto.yml                          # Quarto-Projektdatei mit Pre-/Post-Render-Hooks
├── README.md                            # Projektdokumentation
├── input/                               # Eingabeordner für Unipark-Rohdatensätze
│   ├── Codebuch.pdf                      # Codebuch des aktuellen Unipark-Exports
│   ├── FinaleDatenZurAuswertung.csv      # Aktueller Auswertungsdatensatz
│   └── synthetic_unipark_data.csv       # Synthetischer Testdatensatz (optional; mit generate_synthetic_data.R erzeugt)
├── output/                              # Zeitgestempelte Ergebnis-Bundles je Render-Lauf
│   └── YYYY-MM-DD_HH-MIN_auswertung_chili_health/
│       ├── YYYY-MM-DD_HH-MIN_auswertung_chili_health.html   # Interaktiver HTML-Bericht
│       ├── YYYY-MM-DD_HH-MIN_auswertung_chili_health.pdf    # Wissenschaftliches APA-7-PDF
│       ├── YYYY-MM-DD_HH-MIN_plots/                         # Alle Abbildungen (.png 300 dpi & .pdf)
│       │   ├── YYYY-MM-DD_HH-MIN_abb01_consort_ausschlussprotokoll.png
│       │   ├── YYYY-MM-DD_HH-MIN_abb02_statistische_power_kurven.png
│       │   ├── YYYY-MM-DD_HH-MIN_abb03_gruppenvergleich_kaufwahrscheinlichkeit.png
│       │   └── ...
│       └── YYYY-MM-DD_HH-MIN_tables/                        # Alle APA-7-Tabellen als .csv
│           ├── YYYY-MM-DD_HH-MIN_tab01_consort_ausschlussprotokoll.csv
│           └── ...
├── tests/
│   └── test_analysis_helpers.R          # Prüffälle (Outcome-Zuordnung, Missings, 0-%-Ausschluss, Vergleiche)
└── R/                                   # Modulare Hilfsskripte & Stylesheet
    ├── config.R                         # Gespiegelte zentrale Konfiguration für Hilfsskripte
    ├── analysis_helpers.R               # Getestete Hilfsfunktionen (Outcome-Mapping, Vergleiche, 0-%-Sensitivität)
    ├── setup_packages.R                 # Automatische Installation & Prüfung aller CRAN-Pakete
    ├── inspect_unipark_data.R           # Schnell-Inspektion echter Unipark-CSV-Exporte
    ├── generate_synthetic_data.R        # Generator für Testdaten (gleiche Variablenstruktur wie der echte Export; schreibt nie in den echten Datensatz)
    ├── pre_render_timestamp.R           # Erzeugt gemeinsamen Lauf-Zeitstempel vor dem Rendern
    ├── post_render_organize.R           # Verschiebt & benennt HTML/PDF mit Zeitstempel-Präfix
    └── styles.css                       # Stylesheet für den interaktiven HTML-Bericht
```

---

## 4. Voraussetzungen und Schnellstart

### Software-Voraussetzungen
- **R** (ab Version 4.2, empfohlen $\ge$ 4.3)
- **Quarto CLI** (ab Version 1.4)
- **LaTeX-Umgebung mit `xelatex`** für den PDF-Export (z. B. `quarto install tinytex` oder lokales TeX Live / MacTeX)

### 1. CRAN-Pakete installieren
Einmalig im Projektverzeichnis ausführen, um alle 14 benötigten Pakete (`tidyverse`, `car`, `pwr`, `effectsize`, `broom`, `e1071`, `janitor`, `knitr`, `kableExtra`, `scales`, `patchwork`, `plotly`, `DT`, `htmltools`) automatisch zu prüfen und fehlende Pakete nachzuinstallieren:

```bash
Rscript R/setup_packages.R
```

### 2. Kompletten Bericht rendern (HTML + PDF + Grafiken + Tabellen)

```bash
quarto render
```
*(Alternativ auch über den **Render**-Button direkt in RStudio, Positron oder VS Code ausführbar.)*

---

## 5. Aktueller Unipark-Datensatz

Der aktuelle Export und sein Codebuch liegen unter `input/FinaleDatenZurAuswertung.csv` und `input/Codebuch.pdf`. Die Zuordnung ist in `auswertung_chili_health.qmd` hinterlegt:

1. **Daten prüfen:** `Rscript R/inspect_unipark_data.R input/FinaleDatenZurAuswertung.csv`
2. **Analysepopulation:** Die Filterkaskade läuft gemeinsam über alle drei Bedingungen (`c_0002 ∈ {1, 2, 3}`; Kontrolle nur einmal gezählt). Daraus entstehen Bereich A (`df_clean`: Kontrolle + Gruppe 2) und Bereich B (`df_clean_g6`: Kontrolle + Gruppe 6).
3. **Tests ausführen:** `Rscript tests/test_analysis_helpers.R` (inkl. unabhängigem Basis-R-Recount der Fallzahlen am echten Datensatz, falls vorhanden)
4. **Bericht rendern:** `quarto render`

> **Hinweis zum Render-Hook:** `R/post_render_organize.R` verschiebt die gerenderten Dateien `auswertung_chili_health.html/.pdf` aus dem Projektstamm in den Zeitstempel-Ordner und löscht sie dort. Liegen im Projektstamm eigene Dateien gleichen Namens, empfiehlt sich ein Testlauf in einer Projektkopie.

---

## 6. Zentrale Einstellungen (`SETTINGS`) und Filterkaskade

Im ersten Codeblock (**Kapitel 3.1**) lassen sich sämtliche Projektparameter zentral steuern:

### Variablen-Mapping (`SETTINGS$vars`)

| Interner Schlüssel | Beschreibung | Aktueller Wert | Hinweis für Echtdaten |
| :--- | :--- | :--- | :--- |
| `id` | Laufende Teilnehmernummer | `"lfdn"` | Unipark-Systemspalte prüfen |
| `dispcode` | Teilnahmestatus / Dispositionscode | `"dispcode"` | `31` & `32` = regulär abgeschlossen |
| `duration` | Bearbeitungsdauer in Sekunden | `"duration"` | Unipark-Systemspalte prüfen |
| `group` | Chili-Food-Bedingung | `"c_0002"` | `1` = Kontrolle, `2` = Gruppe 2 (Rhyme-as-Reason), `3` = Gruppe 6 (Anthropomorphismus); `c_0006` ist **keine** Gruppenvariable |
| `purchase_prob_control` | Kaufwahrscheinlichkeit, Kontrollbedingung | `"v_99"` | ausgewählt bei `c_0002 = 1` |
| `purchase_prob_group2` | Kaufwahrscheinlichkeit, Gruppe 2 | `"v_100"` | ausgewählt bei `c_0002 = 2` |
| `purchase_prob_group6` | Kaufwahrscheinlichkeit, Gruppe 6 | `"v_101"` | ausgewählt bei `c_0002 = 3` |
| `age` | Alter in Jahren | `"dupl1_Alter"` | offene Zahleneingabe |
| `education` | Höchster Ausbildungsgrad | `"dupl1_Bildung"` | Codes 7/8 sind keine ordinalen Stufen und gelten als fehlend |
| `income` | Monatliches Bruttoeinkommen | `"dupl1_Einkommen"` | Code 7 = keine Angabe |
| `university_enrollment` | Hochschulimmatrikulation | `"v_immatrik"` | `1=Ja`, `2=Nein`; keine Fachrichtung erfasst |
| `gender` | Geschlecht | `"dupl1_Geschlecht"` | Codebuch-Codierung |

> **Defensiver Schutz für Radiobuttons:** Sollte der echte Datensatz mehr oder andere Antwortcodes enthalten als in `SETTINGS$coding` hinterlegt, übernimmt die Funktion `recode_radio_factor()` diese automatisch als eigene Kategorien, statt sie als `NA` zu verwerfen.

### Konfigurierbare Filterkaskade (`SETTINGS$filters`)

Alle Bereinigungsschritte werden im **Consort-Ausschlussprotokoll** (Tabelle 1 & Abbildung 1) einzeln ausgewiesen:

| Schritt | Filterparameter | Default | Methodische Begründung |
| :---: | :--- | :--- | :--- |
| **1** | `filter_incomplete = TRUE` | `dispcode` $\in \{31, 32\}$ | Ausschluss unvollständiger Fragebogenabbrüche |
| **2** | Zuordnung zu den Bedingungen | `c_0002` $\in \{1, 2, 3\}$ | Kontrolle, Gruppe 2 und Gruppe 6 werden mit identischen Qualitätskriterien bereinigt; Fluss je Bedingung in Tabelle 2 |
| **3** | `filter_missing_core = TRUE` | `UV != NA & AV != NA` | Ausschluss fehlender Gruppenzuweisung oder Zielvariable |
| **4** | `filter_dv_range = TRUE` | `[0 %, 100 %]` | Ausschluss unplausibler Skalenwerte ausserhalb 0–100 % *(ergibt `df_pre`)* |
| **5** | `filter_age = TRUE` | `min_age = 18`, `max_age = 99` | Ausschluss Minderjähriger bzw. unplausibler Alterswerte |
| **6** | `filter_speeders = TRUE` | `min_duration_sec = 45` | Ausschluss unaufmerksamer Durchklicker (unter 45 Sekunden) |
| **7** | `filter_slow_outliers = TRUE` | `max_duration_sec = 3600` | Ausschluss stundenlang offen gelassener Browser-Tabs (`> 60` Min.) |
| **8** | `exclude_enrolled_students` | **`FALSE`** | Optionaler Ausschluss immatrikulierter Personen |

### Explorative Sensitivitätsanalyse (`SETTINGS$sensitivity`)

| Parameter | Default | Bedeutung |
| :--- | :--- | :--- |
| `run_zero_exclusion` | `TRUE` | Sensitivitätsanalyse ohne `0 %`-Antworten (Hauptanalyse behält gültige `0 %`) |
| `zero_value` | `0` | Als Ausschlusswert verwendeter Skalenwert |

Regel: Aus der regulär bereinigten Stichprobe werden Personen entfernt, deren Antwort auf die **zugewiesene** Chili-Food-Frage (`v_99` / `v_100` / `v_101`) exakt `0 %` beträgt. Nicht angezeigte Fragen und Unipark-Missing-Codes zählen nie als `0 %`. Andere Chili-Fragen (App, Clean, Workshop, Bewegungsraum) werden nicht einbezogen.

---

## 7. Vergleich der Ausgabeformate: Interaktives HTML vs. APA-7-PDF

Aus derselben Quelldatei (`auswertung_chili_health.qmd`) erzeugt Quarto zwei gezielt auf ihren Einsatzzweck abgestimmte Berichte:

| Merkmal | Interaktiver HTML-Bericht (`.html`) | Wissenschaftliches PDF-Paper (`.pdf`) |
| :--- | :--- | :--- |
| **Zielsetzung** | Explorative Datenprüfung, Code-Nachvollziehbarkeit & Präsentation | Abgabefertiges wissenschaftliches Paper im APA-7-Stil |
| **R-Quellcode** | Sichtbar & einzeln oder global ein-/ausklappbar (`code-fold: show`) | Ausgeblendet (`echo: false`) für optimalen Lesefluss |
| **Ausführungsprotokolle** | Detaillierte Schritt-Protokolle (`log_step`) unter jedem Codeblock | Unterdrückt – ausschliesslich relevante Tabellen, Plots & Texte |
| **Tabellen** | Interaktive `DT`-Tabellen mit Volltextsuche, Sortierung & Spaltenfiltern | Dreilinige APA-7-`booktabs`-Tabellen mit kursivem Titel & *Anmerkung.* |
| **Grafiken** | Interaktiver `Plotly`-Explorer (Farbe & Filter per Dropdown wählbar) + Hover | Hochauflösende Vektorgrafiken im APA-7-Layout |
| **Navigation** | Fixiertes Seitenleisten-Inhaltsverzeichnis + Reiter-Ansichten (*Tabsets*) | Eigenständiges Titelblatt, separates Inhaltsverzeichnis & PDF-Lesezeichen |

---

## 8. Überblick über die statistische Auswertungspipeline

- **Kapitel 3.1 – Setup & Settings:** Paketinitialisierung, Zeitstempel-Management, zentrale `SETTINGS` inkl. automatischer Eingabeprüfung (`validate_settings()`), APA-7-Helfer.
- **Kapitel 3.2 – Datenimport & Bereinigung:** Automatische Trennzeichenerkennung, Konvertierung von Unipark-Missings (`-77`, `-66`, `-99`, `-88`), defensive Faktor-Kodierung.
- **Kapitel 3.3 – Filterkaskade (Stichprobenfluss):** Achtstufiges Ausschlussprotokoll (Tabelle 1, Abbildung 1a) und **jede Filterstufe als eigener Datensatz** (`STAGES_ALL`, `STAGES_A` = Kontrolle + Gruppe 2, `STAGES_B` = Kontrolle + Gruppe 6; Zugriff z. B. `STAGES_A[["5"]]`). Stichprobenfluss je Vergleich mit umschaltbaren Reitern (Tabellen 2a–c, Abbildungen 1a–c). Weiterhin gespeichert: `df_pre`, `df_clean`, `df_not_enrolled` (je A und B).
- **Kapitel 3.4 – Hilfsfunktionen & Selbstprüfung:** Gemeinsame Format-/Plot-Helfer und unabhängiger Basis-R-Recount der Fallzahlen (bricht bei Abweichung ab).
- **Kapitel 3.5 – Deskriptive Statistik:** Alter, Geschlecht, Ausbildungsgrad, Einkommen, Hochschulimmatrikulation, Bearbeitungsdauer und Kaufwahrscheinlichkeit als Tabellen (Tabellen 3–5) und Grafiken (Abbildungen 2–8) in **drei umschaltbaren Sichten**: Gesamtstichprobe, Gruppe 2 vs. Kontrolle, Gruppe 6 vs. Kontrolle (Suffix a/b/c). Dazu ein interaktiver Einzeldaten-Explorer.
- **Kapitel 3.6 – Randomisierungscheck & Voraussetzungsprüfung:** Balance-Check und Voraussetzungen (Shapiro-Wilk, Schiefe, Kurtosis, Q-Q, Levene, Boden-/Deckeneffekte) für Bereich A und B.
- **Kapitel 3.7 – Inferenzstatistik I (einfache Tests):** Bereich A (Welch-$t$, Student-$t$, Mann-Whitney-$U$, Bootstrap, TOST, Effektstärken), Bereich B (explorativ), Bereich C (Drei-Gruppen-Grafik, Forest-Plot, paarweise Kontraste mit Holm, Welch-ANOVA, Kruskal-Wallis), Sensitivitätsanalyse ohne `0 %`-Antworten und **Tests auf jeder Filterstufe** (t-Tests und ANOVA je Stufe; Tabellen 16a–c).
- **Kapitel 3.8 – Power- & Sensitivitätsanalyse:** A-priori-Stichprobenplanung, Post-hoc-Power, MDES, Power-Kurven sowie Prä-Post-Bereinigungsvergleich.
- **Kapitel 3.9 – Vertiefende & explorative Analysen:** Publikationsgrafiken mit interaktivem Grafik-Explorer, Spearman-Korrelationen und Rundungsanalyse am Schieberegler.
- **Kapitel 3.10 – Inferenzstatistik II (Regression, Moderation, ANCOVA) – am Schluss:** OLS-Regressionen (Modell 1–3 inkl. `VIF` und Cook's Distanz, Subgruppenanalyse) für Bereich A und B sowie ANCOVA (Typ II, HC3) mit Alter, Ausbildungsgrad und Geschlecht, Zwei-Komponenten-Modell der `0 %`-Antworten, Median-Regression, Permutationstest und Robustheitsübersicht.
- **Übersicht & Interaktivität:** Der Resultate-Teil beginnt mit **«Kernaussagen auf einen Blick»** (Kennzahl-Karten, Kurzfazit, Übersichtsgrafik; alles dynamisch). Zwischenfazit-Boxen schliessen Deskriptive, einfache Tests und Regression ab. Neue Grafiken mit Hover/Zoom-Reiter (Plotly) und statischer Druckansicht: kumulative Verteilung (ECDF), Balance-Grafik (SMD), Effekt je Filterstufe, Subgruppen-Forest-Plot, ANCOVA-Koeffizienten.
- **Kapitel 3.11, 4 & 5 – Vollautomatische APA-7-Resultate & Diskussion:** Null hartcodierte Zahlen; sämtliche Kennwerte und Schlussfolgerungen werden dynamisch über die Berichtsobjekte `RPT`, `RPT_B`, `RPT_C`, `RPT_S` und `RPT_D` in klar gegliederte Absätze eingespeist.

---

## 9. Checkliste für den Abschluss mit den echten Unipark-Daten (Mastermodul AKP10-2)

1. **Filter vorab festlegen:** Schwellenwerte für Mindestalter (`min_age`), Speeder-Dauer (`min_duration_sec`) und optionalen Ausschluss immatrikulierter Personen (`exclude_enrolled_students`) vor der Ergebnisinterpretation festlegen.
2. **Codebuch beachten:** Der aktuelle Export nutzt Schiebereglerwerte von 0 bis 100 und `v_immatrik` für Hochschulimmatrikulation (`1=Ja`, `2=Nein`). Gruppe 6 (`c_0002=3`, `v_101`) wird eigenständig und explorativ ausgewertet (Bereich B); `c_0006` ist keine Gruppenvariable.
3. **Autorennamen eintragen:** Im YAML-Header von `auswertung_chili_health.qmd` unter `author:` die Namen aller Gruppenmitglieder eintragen.
4. **Offene Angabe ergänzen:** Der genaue Stimulus von Gruppe 6 (Chili-Figur mit Gesicht, Anthropomorphismus) ist im Codebuch nicht dokumentiert; Bildbeschrieb bzw. Wortlaut sollten im Methodenteil (Abschnitt «Versuchsablauf und experimentelle Stimuli») ergänzt werden.
5. **Bericht neu rendern (`quarto render`):** Sowohl HTML als auch APA-7-PDF im neu erzeugten Zeitstempel-Ordner unter `output/` kurz auf Ausreisser und Stichprobengrösse prüfen.

