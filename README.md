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

Die Erhebung erfolgt als randomisiertes **Zwei-Gruppen-Online-Experiment (Between-Subjects)** in **Unipark** (reine Zufallszuweisung über die Variable `c_0002`).

**Einleitende Coverstory (beide Gruppen identisch):**
> *«Stell dir vor, du trainierst regelmässig in einem Fitnesscenter. Gerade hast du dein übliches Training beendet, dich in der Garderobe umgezogen und deine Sachen gepackt. Auf dem Weg zum Ausgang siehst du Folgendes:»*

**Gegenüberstellung der Versuchsbedingungen (`c_0002`):**

| Bedingung | Code (`c_0002`) | Aufschrift neben dem Snackautomaten |
| :--- | :---: | :--- |
| **Kontrollgruppe (ohne Reim)** | `1` | *«Tolle Leistung! Mit deinem Training bleibst du fit & stark, hol dir jetzt als letzten Schritt eine Stärkung!»* |
| **Experimentalgruppe (mit Reim)** | `2` | *«Tolle Leistung! Mit deinem Training bleibst du stark & fit, hol dir jetzt eine Stärkung als letzten Schritt»* |

**Primäre abhängige Variable (AV):**
- *«Wie wahrscheinlich ist es, dass du dir jetzt direkt etwas Nahrhaftes am Automaten holst (z.B. einen Proteinshake oder eine andere Mahlzeit mit Eiweiss)?»*
- Kontinuierlicher **Schieberegler von 0 bis 100 %** (metrisch skaliert).

**Erhobene Kontroll- und Systemvariablen:**
- **Alter:** Offene Zahleneingabe in Jahren (metrisch)
- **Geschlecht:** Radiobuttons (nominalskaliert)
- **Höchster Ausbildungsgrad:** Radiobuttons (ordinalskaliert)
- **Monatliches Einkommen:** Radiobuttons (ordinalskaliert)
- **Psychologiestudium:** *«Bist du Psychologiestudent\*in?»* (nominal/binär: Ja/Nein)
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
│   └── synthetic_unipark_data.csv       # Synthetischer Unipark-Testdatensatz (N = 195)
├── output/                              # Zeitgestempelte Ergebnis-Bundles je Render-Lauf
│   └── YYYY-MM-DD_HH-MIN_auswertung_chili_health/
│       ├── YYYY-MM-DD_HH-MIN_auswertung_chili_health.html   # Interaktiver HTML-Bericht
│       ├── YYYY-MM-DD_HH-MIN_auswertung_chili_health.pdf    # Wissenschaftliches APA-7-PDF
│       ├── YYYY-MM-DD_HH-MIN_plots/                         # Alle 8 Abbildungen (.png 300 dpi & .pdf)
│       │   ├── YYYY-MM-DD_HH-MIN_abb01_consort_ausschlussprotokoll.png
│       │   ├── YYYY-MM-DD_HH-MIN_abb02_statistische_power_kurven.png
│       │   ├── YYYY-MM-DD_HH-MIN_abb03_gruppenvergleich_kaufwahrscheinlichkeit.png
│       │   └── ...
│       └── YYYY-MM-DD_HH-MIN_tables/                        # Alle 13 APA-7-Tabellen als .csv
│           ├── YYYY-MM-DD_HH-MIN_tab01_consort_ausschlussprotokoll.csv
│           └── ...
└── R/                                   # Modulare Hilfsskripte & Stylesheet
    ├── config.R                         # Gespiegelte zentrale Konfiguration für Hilfsskripte
    ├── setup_packages.R                 # Automatische Installation & Prüfung aller CRAN-Pakete
    ├── inspect_unipark_data.R           # Schnell-Inspektion echter Unipark-CSV-Exporte
    ├── generate_synthetic_data.R        # Reproduzierbarer Generator für Testdaten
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

## 5. Anleitung: Eigene Unipark-Echtdaten einbinden

Sobald die Datenerhebung in Unipark beendet ist, erfordert der Wechsel von den synthetischen Testdaten auf den echten Datensatz **keinerlei Änderungen am Auswertungscode** – lediglich den Eintrag der echten Spaltennamen im zentralen Einstellungsblock:

1. **CSV-Export speichern:** Lege die exportierte Unipark-CSV-Datei im Ordner `input/` ab (z. B. `input/unipark_chili_health_final.csv`).
2. **Spaltennamen & Codes inspizieren:** Führe das Diagnose-Skript aus:
   ```bash
   Rscript R/inspect_unipark_data.R input/unipark_chili_health_final.csv
   ```
   Das Skript gibt das erkannte Trennzeichen (`;` vs. `,`), sämtliche Spaltennamen, Wertebereiche, Häufigkeiten von `dispcode` und `c_0002` sowie alle Unipark-Negativcodes (`-77`, `-99`, `-66`, `-88`) übersichtlich im Terminal aus.
3. **`SETTINGS` in Kapitel 3.1 anpassen:** Öffne `auswertung_chili_health.qmd` und trage im ersten Codeblock (`setup-settings`) den neuen Dateinamen unter `SETTINGS$paths$input_file` sowie die tatsächlichen Spaltennamen unter `SETTINGS$vars` ein.
4. **Neu rendern:** Starte `quarto render`. Sämtliche Analysen, Grafiken sowie **alle Zahlen und Signifikanzaussagen im Fliesstext** (Kapitel 4 & 5) aktualisieren sich vollautomatisch.

---

## 6. Zentrale Einstellungen (`SETTINGS`) und Filterkaskade

Im ersten Codeblock (**Kapitel 3.1**) lassen sich sämtliche Projektparameter zentral steuern:

### Variablen-Mapping (`SETTINGS$vars`)

| Interner Schlüssel | Beschreibung | Standardwert (Testdaten) | Hinweis für Echtdaten |
| :--- | :--- | :--- | :--- |
| `id` | Laufende Teilnehmernummer | `"lfdn"` | Unipark-Systemspalte prüfen |
| `dispcode` | Teilnahmestatus / Dispositionscode | `"dispcode"` | `31` & `32` = regulär abgeschlossen |
| `duration` | Bearbeitungsdauer in Sekunden | `"duration"` | Unipark-Systemspalte prüfen |
| `group` | Zufällige Versuchsgruppe (UV) | **`"c_0002"`** | **Bestätigt** (`1` = Kontrolle, `2` = Reim) |
| `purchase_prob` | Kaufwahrscheinlichkeit 0–100 % (AV) | `"v_0001"` | Echten Spaltennamen eintragen |
| `age` | Alter in Jahren (offene Zahleneingabe) | `"v_0002"` | Echten Spaltennamen eintragen |
| `education` | Höchster Ausbildungsgrad (Radiobutton) | `"v_0003"` | Echten Spaltennamen & `education_levels` prüfen |
| `income` | Monatliches Einkommen (Radiobutton) | `"v_0004"` | Echten Spaltennamen & `income_levels` prüfen |
| `psych_student` | Psychologiestudium Ja/Nein (Radiobutton) | `"v_0005"` | Spaltennamen & Polung (`1=Ja, 2=Nein`) prüfen |
| `gender` | Geschlecht (Radiobutton, optional) | `"v_0006"` | Spaltennamen eintragen oder auf `NULL` setzen |

> **Defensiver Schutz für Radiobuttons:** Sollte der echte Datensatz mehr oder andere Antwortcodes enthalten als in `SETTINGS$coding` hinterlegt, übernimmt die Funktion `recode_radio_factor()` diese automatisch als eigene Kategorien, statt sie als `NA` zu verwerfen.

### Konfigurierbare Filterkaskade (`SETTINGS$filters`)

Alle sieben Bereinigungsschritte werden im **Consort-Ausschlussprotokoll** (Tabelle 1 & Abbildung 1) einzeln ausgewiesen und lassen sich in `SETTINGS$filters` ein-/ausschalten oder im Schwellenwert anpassen:

| Schritt | Filterparameter | Default | Methodische Begründung |
| :---: | :--- | :--- | :--- |
| **1** | `filter_incomplete = TRUE` | `dispcode` $\in \{31, 32\}$ | Ausschluss unvollständiger Fragebogenabbrüche |
| **2** | `filter_missing_core = TRUE` | `UV != NA & AV != NA` | Ausschluss fehlender Gruppenzuweisung oder Zielvariable |
| **3** | `filter_dv_range = TRUE` | `[0 %, 100 %]` | Ausschluss unplausibler Skalenwerte ausserhalb 0–100 % *(ergibt `df_pre`)* |
| **4** | `filter_age = TRUE` | `min_age = 18`, `max_age = 99` | Ausschluss Minderjähriger (`< 18` J.; auf `19` setzbar für strikt `> 18`) |
| **5** | `filter_speeders = TRUE` | `min_duration_sec = 45` | Ausschluss unaufmerksamer Durchklicker (unter 45 Sekunden) |
| **6** | `filter_slow_outliers = TRUE` | `max_duration_sec = 3600` | Ausschluss stundenlang offen gelassener Browser-Tabs (`> 60` Min.) |
| **7** | `exclude_psych_students` | **`FALSE`** | Standardmässig `FALSE`, damit Psychologiestudierende im Moderationsmodell (Modell 3) geprüft werden können; jederzeit auf `TRUE` umschaltbar |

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
- **Kapitel 3.3 – Filterkaskade (Stichprobenfluss):** Siebenstufiges Ausschlussprotokoll inkl. Wasserfall-Grafik (Abbildung 1) und Speicherung von `df_pre`, `df_clean` und `df_no_psych`.
- **Kapitel 3.4 – Power- & Sensitivitätsanalyse:** A-priori-Stichprobenplanung ($d = 0.20, 0.50, 0.80$), Post-hoc-Power, MDES und Power-Kurven (Abbildung 2) sowie direkter Prä-Post-Bereinigungsvergleich (Tabelle 3).
- **Kapitel 3.5 – Deskriptivstatistik & Randomisierungscheck:** Metrische und kategoriale Stichprobenkennwerte, interaktiver Einzeldaten-Explorer sowie statistischer Balance Check über alle Kontrollvariablen.
- **Kapitel 3.6 – Voraussetzungsprüfung:** Shapiro-Wilk-Tests, Schiefe, Kurtosis, Q-Q-Diagramme (Abbildung 3), Median-zentrierter Levene-Test (Brown-Forsythe) sowie Analyse von Boden- (`0 %`) und Deckeneffekten (`100 %`).
- **Kapitel 3.7 – Inferenzstatistik I:** Unabhängiger Welch-$t$-Test (Haupttest), Student-$t$-Test, Mann-Whitney-$U$-Test, **verteilungsfreies Perzentil-Bootstrapping ($B = 2\,000$)** sowie **Äquivalenztest (TOST gegen $\text{SESOI} = \pm 5$ Prozentpunkte)** inkl. Cohen's $d$, Hedges' $g$ und rang-biserialer Korrelation $r_{\text{rb}}$.
- **Kapitel 3.8 – Inferenzstatistik II (OLS-Regressionen):** Modell 1 (`AV ~ Gruppe`), Modell 2 (`AV ~ Gruppe + Alter + Ausbildung + Einkommen + Psychologiestudium` inkl. `VIF`- und **Cook's-Distanz-$D_i$-Diagnostik**) und Modell 3 (`AV ~ Gruppe * Psychologiestudium`).
- **Kapitel 3.9 – Vertiefende & explorative Analysen:** Publikationsgrafiken (Violin-Boxplot-KI mit Gesamtmittelwert & Kerndichte, Abbildungen 4 & 5) samt interaktivem Grafik-Explorer, farbenblindfreundlicher Subgruppen-Interaktionsplot (Petrol/Violett mit Formkodierung, Abbildung 6), Spearman-Rangkorrelationsmatrix (Abbildung 7) sowie Binomialtest auf Rundungspräferenzen am Schieberegler (Abbildung 8).
- **Kapitel 3.10, 4 & 5 – Vollautomatische APA-7-Resultate & Diskussion:** Null hartcodierte Zahlen; sämtliche Kennwerte und Schlussfolgerungen werden dynamisch über das `RPT`-Berichtsobjekt in klar gegliederte Absätze eingespeist.

---

## 9. Checkliste für den Abschluss mit den echten Unipark-Daten (Mastermodul AKP10-2)

1. **Präregistrierung / Festlegung vor Datenexport:** Schwellenwerte für Mindestalter (`min_age`), Speeder-Dauer (`min_duration_sec`) und Umgang mit Psychologiestudierenden (`exclude_psych_students`) idealerweise *vor* Sichtung der Echtdaten im Team festlegen, um Auswertungsfreiheitsgrade (*Researcher Degrees of Freedom*) zu vermeiden.
2. **Unipark-Export & Codebook abgleichen:** Nach Ende der Feldphase CSV-Datei in `input/` legen, `Rscript R/inspect_unipark_data.R input/DATEI.csv` ausführen und im Codebook prüfen, ob der Schieberegler `0–100` oder `1–101` (`slider_offset = -1`) exportiert hat und wie `Ja`/`Nein` bei Psychologiestudium gepolt ist.
3. **Autorennamen eintragen:** Im YAML-Header von `auswertung_chili_health.qmd` unter `author:` die Namen aller Gruppenmitglieder eintragen.
4. **Bericht neu rendern (`quarto render`):** Sowohl HTML als auch APA-7-PDF im neu erzeugten Zeitstempel-Ordner unter `output/` kurz auf Ausreisser und Stichprobengrösse prüfen.

