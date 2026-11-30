# CardArena TCG Collector — release checklist

## Automated checks

- [x] Flutter static analysis
- [x] Flutter unit and widget tests
- [x] Android release APK build
- [x] APK uploaded as GitHub Actions artifact

## Manual Android acceptance tests

Run these checks on the target Android phone using the release APK. Record the Android version and device model with the test results.

### Install and launch
- [ ] Download the `cardarena-tcg-collector-apk` artifact ZIP from the successful GitHub Actions run and extract the APK.
- [ ] Install the APK; confirm Android does not report a package or signature error.
- [ ] Launch the app and confirm the main screen renders without a crash.
- [ ] Close and reopen the app; confirm saved collection data remains present.

### Collection and wishlist
- [ ] Search for a card and add it to the collection.
- [ ] Add the same card again; confirm its quantity increases instead of creating a duplicate row.
- [ ] Increase and decrease quantity; confirm the final-copy removal asks for confirmation.
- [ ] Add a card to the wishlist, move it to the collection, and confirm it is removed from the wishlist.
- [ ] Restart the app and confirm collection quantities and wishlist entries persist.
- [ ] Search, sort, and filter collection and wishlist entries.

### Scanner and catalog
- [ ] Grant camera permission and open the live scanner.
- [ ] Capture a card in good lighting; check whether the suggested match is correct.
- [ ] Try a card in each supported script/language that is available for testing.
- [ ] Import a card photo from the gallery.
- [ ] Download or update the visual catalog on Wi-Fi; confirm progress and completion feedback.
- [ ] With the catalog already downloaded, test a scan with network access disabled.
- [ ] Deny camera permission and confirm the app handles the denial without crashing.

### Sets and pricing
- [ ] Load set progress and verify counts against a known small sample collection.
- [ ] Open a set's missing-card list and check the missing cards.
- [ ] Search, sort, and expand the set list.
- [ ] Load a Cardmarket price where available; verify the displayed currency and quantity total.
- [ ] Refresh collection prices and confirm progress and completion feedback.
- [ ] Restart the app and confirm cached price data and update time are restored.

### Backup and export
- [ ] Export a JSON backup containing both collection and wishlist.
- [ ] Clear test data only after saving the backup, then import it and verify restored quantities and wishlist.
- [ ] Export CSV and open it in a spreadsheet; verify Dutch/English card names, commas, quotes, and Cardmarket columns.
- [ ] Test malformed backup input; confirm it is rejected safely without losing existing collection data.

## Release decision

Do not mark the app as fully release-ready until all applicable manual checks above pass on a real Android device. A green CI workflow confirms analysis, automated tests, APK build, and artifact upload; it does not replace device testing.
