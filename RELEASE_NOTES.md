# CardArena TCG Collector — voorlopige releasenotities

## Buildstatus

De GitHub Actions-build van 29 november 2026 (run 46307104598) is geslaagd:
- Flutter static analysis
- Geautomatiseerde tests
- Android release-APK gebouwd
- APK-artifact geüpload

Dit is een testbuild voor releasevalidatie. De build is nog niet hetzelfde als een definitieve publieke release.

## Functies in deze build

- Kaarten zoeken en toevoegen aan een persoonlijke verzameling.
- Aantallen per kaart beheren, inclusief bevestiging bij verwijderen van de laatste kopie.
- Verlanglijst met zoeken, sorteren en taalfilter.
- Camera- en galerijscan met OCR-ondersteuning voor meerdere schriften.
- Lokale visuele kaartcatalogus voor kaartmatching.
- Setvoortgang, ontbrekende kaarten en voortgangsfilters.
- Verzamelingstatistieken.
- Indicatieve Cardmarket-prijsgegevens en lokale prijscache.
- JSON-back-up en herstel van verzameling en verlanglijst.
- CSV-export met kaartgegevens en beschikbare prijsinformatie.

## APK ophalen

1. Open de [geslaagde GitHub Actions-build](https://github.com/hamjordy/ardarena-tcg-collector/actions/runs/46307104598).
2. Zoek onderaan bij **Artifacts** naar `cardarena-tcg-collector-apk`.
3. Download het ZIP-bestand en pak het uit.
4. Installeer de APK op een Android-testtoestel. Android kan vragen om installatie vanuit deze bron toe te staan; doe dit alleen als je bewust de APK uit deze eigen repository gebruikt.

## Bekende releasebeperking

De automatische build en tests zijn geslaagd, maar er zijn nog geen vastgelegde resultaten van een volledige handmatige test op een echt Android-toestel. Controleer daarom eerst de stappen in [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md). Deel eventuele foutmeldingen en screenshots om problemen gericht te kunnen oplossen.

## Releasebesluit

Publiceer de app pas nadat installatie, scanner, opslag, collectie, sets, prijzen en back-up/herstel op een echt toestel zijn gecontroleerd. De huidige build is een kandidaat voor praktijktest, geen verklaring dat alle functies al op hardware zijn gevalideerd.
