import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'live_card_camera_screen.dart';
import 'collection_backup.dart';
import 'collection_csv.dart';
import 'set_progress.dart';
import 'set_missing_cards.dart';
import 'collection_statistics.dart';
import 'package:flutter/services.dart';
import 'local_card_catalog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _navy = Color(0xFF080B18);
const _panel = Color(0xFF14152B);
const _blue = Color(0xFF9B6BFF);
const _gold = Color(0xFF42C7FF);
const _white = Color(0xFFF1F3FF);
const _key = 'cardarena_collection_v1';
const _wishlistKey = 'cardarena_wishlist_v1';
const _priceCacheKey = 'cardarena_price_cache_v1';
const Map<String, Map<String, String>> _appTranslations = {"nl":{"Home":"Home","Scanner":"Scanner","Collection":"Collectie","Wishlist":"Verlanglijst","More":"Meer","SETTINGS":"BEHEER & INSTELLINGEN","BACKUP_EXPORT":"BACK-UP EN EXPORT","CARDS_PROGRESS":"KAARTEN EN VOORTGANG","CARD_LANGUAGE":"KAARTTAAL","APP_LANGUAGE":"APP-TAAL","Export backup":"Back-up exporteren","Import backup":"Back-up importeren","Export CSV":"CSV exporteren","Search card name":"Zoek kaartnaam","MIJN VERZAMELING":"MIJN VERZAMELING","MIJN VERLANGLIJST":"MIJN VERLANGLIJST","JOUW KAARTENCOLLECTIE":"JOUW KAARTENCOLLECTIE","ZOEK KAARTEN":"ZOEK KAARTEN","ZOEKOPDRACHT WISSEN":"ZOEKOPDRACHT WISSEN","Sorteren op":"Sorteren op","Nieuwste eerst":"Nieuwste eerst","Meeste exemplaren":"Meeste exemplaren","Alle talen":"Alle talen","Filters wissen":"Filters wissen","Je verzameling is nog leeg":"Je verzameling is nog leeg","Scan een kaart of zoek op naam en voeg hem toe.":"Scan een kaart of zoek op naam en voeg hem toe.","Verlanglijst leegmaken":"Verlanglijst leegmaken","Verlanglijst sorteren":"Verlanglijst sorteren","Zoek in je verzameling…":"Zoek in je verzameling…","Zoek op naam, kaartnummer of taal…":"Zoek op naam, kaartnummer of taal…","Filter op kaarttaal":"Filter op kaarttaal","Filter verlanglijst op taal":"Filter verlanglijst op taal","Verlanglijstfilters wissen":"Verlanglijstfilters wissen","Je verlanglijst is nog leeg of bevat geen resultaten.":"Je verlanglijst is nog leeg of bevat geen resultaten.","POKÉMON KAART SCANNEN":"POKÉMON KAART SCANNEN","LIVE SCANNEN":"LIVE SCANNEN","FOTO KIEZEN":"FOTO KIEZEN","SLUITEN":"SLUITEN","Toevoegen":"Toevoegen","Nog gezocht":"Nog gezocht","Kaartnummer":"Kaartnummer","Taal":"Taal","Aantal in verzameling":"Aantal in verzameling"},"en":{"Home":"Home","Scanner":"Scanner","Collection":"Collection","Wishlist":"Wishlist","More":"More","SETTINGS":"SETTINGS & MANAGEMENT","BACKUP_EXPORT":"BACKUP & EXPORT","CARDS_PROGRESS":"CARDS & PROGRESS","CARD_LANGUAGE":"CARD LANGUAGE","APP_LANGUAGE":"APP LANGUAGE","Export backup":"Export backup","Import backup":"Import backup","Export CSV":"Export CSV","Search card name":"Search card name","MIJN VERZAMELING":"MY COLLECTION","MIJN VERLANGLIJST":"MY WISHLIST","JOUW KAARTENCOLLECTIE":"YOUR CARD COLLECTION","ZOEK KAARTEN":"SEARCH CARDS","ZOEKOPDRACHT WISSEN":"CLEAR SEARCH","Sorteren op":"Sort by","Nieuwste eerst":"Newest first","Meeste exemplaren":"Most copies","Alle talen":"All languages","Filters wissen":"Clear filters","Je verzameling is nog leeg":"Your collection is empty","Scan een kaart of zoek op naam en voeg hem toe.":"Scan a card or search by name and add it.","Verlanglijst leegmaken":"Clear wishlist","Verlanglijst sorteren":"Sort wishlist","Zoek in je verzameling…":"Search your collection…","Zoek op naam, kaartnummer of taal…":"Search by name, card number or language…","Filter op kaarttaal":"Filter by card language","Filter verlanglijst op taal":"Filter wishlist by language","Verlanglijstfilters wissen":"Clear wishlist filters","Je verlanglijst is nog leeg of bevat geen resultaten.":"Your wishlist is empty or has no results.","POKÉMON KAART SCANNEN":"SCAN TRADING CARD","LIVE SCANNEN":"SCAN LIVE","FOTO KIEZEN":"CHOOSE PHOTO","SLUITEN":"CLOSE","Toevoegen":"Add","Nog gezocht":"Still wanted","Kaartnummer":"Card number","Taal":"Language","Aantal in verzameling":"Quantity in collection"},"ja":{"Home":"ホーム","Scanner":"スキャナー","Collection":"コレクション","Wishlist":"ほしい物リスト","More":"その他","SETTINGS":"設定と管理","BACKUP_EXPORT":"バックアップとエクスポート","CARDS_PROGRESS":"カードと進行状況","CARD_LANGUAGE":"カードの言語","APP_LANGUAGE":"アプリの言語","Export backup":"バックアップをエクスポート","Import backup":"バックアップをインポート","Export CSV":"CSVをエクスポート","Search card name":"カード名を検索","MIJN VERZAMELING":"私のコレクション","MIJN VERLANGLIJST":"ほしい物リスト","JOUW KAARTENCOLLECTIE":"あなたのカードコレクション","ZOEK KAARTEN":"カードを検索","ZOEKOPDRACHT WISSEN":"検索をクリア","Sorteren op":"並べ替え","Nieuwste eerst":"新しい順","Meeste exemplaren":"所持数が多い順","Alle talen":"すべての言語","Filters wissen":"フィルターをクリア","Je verzameling is nog leeg":"コレクションはまだ空です","Scan een kaart of zoek op naam en voeg hem toe.":"カードをスキャンするか名前で検索して追加してください。","Verlanglijst leegmaken":"ほしい物リストを空にする","Verlanglijst sorteren":"ほしい物リストを並べ替え","Zoek in je verzameling…":"コレクションを検索…","Zoek op naam, kaartnummer of taal…":"名前、カード番号、言語で検索…","Filter op kaarttaal":"カードの言語で絞り込む","Filter verlanglijst op taal":"言語でほしい物リストを絞り込む","Verlanglijstfilters wissen":"ほしい物リストのフィルターをクリア","Je verlanglijst is nog leeg of bevat geen resultaten.":"ほしい物リストは空か、結果がありません。","POKÉMON KAART SCANNEN":"ポケモンカードをスキャン","LIVE SCANNEN":"ライブスキャン","FOTO KIEZEN":"写真を選択","SLUITEN":"閉じる","Toevoegen":"追加","Nog gezocht":"まだ探しています","Kaartnummer":"カード番号","Taal":"言語","Aantal in verzameling":"コレクション内の枚数"},"ko":{"Home":"홈","Scanner":"스캐너","Collection":"컬렉션","Wishlist":"위시리스트","More":"더보기","SETTINGS":"설정 및 관리","BACKUP_EXPORT":"백업 및 내보내기","CARDS_PROGRESS":"카드 및 진행 상황","CARD_LANGUAGE":"카드 언어","APP_LANGUAGE":"앱 언어","Export backup":"백업 내보내기","Import backup":"백업 가져오기","Export CSV":"CSV 내보내기","Search card name":"카드 이름 검색","MIJN VERZAMELING":"내 컬렉션","MIJN VERLANGLIJST":"위시리스트","JOUW KAARTENCOLLECTIE":"나의 카드 컬렉션","ZOEK KAARTEN":"카드 검색","ZOEKOPDRACHT WISSEN":"검색 지우기","Sorteren op":"정렬 기준","Nieuwste eerst":"최신순","Meeste exemplaren":"수량 많은 순","Alle talen":"모든 언어","Filters wissen":"필터 지우기","Je verzameling is nog leeg":"컬렉션이 비어 있습니다","Scan een kaart of zoek op naam en voeg hem toe.":"카드를 스캔하거나 이름으로 검색해 추가하세요.","Verlanglijst leegmaken":"위시리스트 비우기","Verlanglijst sorteren":"위시리스트 정렬","Zoek in je verzameling…":"컬렉션 검색…","Zoek op naam, kaartnummer of taal…":"이름, 카드 번호 또는 언어로 검색…","Filter op kaarttaal":"카드 언어로 필터","Filter verlanglijst op taal":"언어별 위시리스트 필터","Verlanglijstfilters wissen":"위시리스트 필터 지우기","Je verlanglijst is nog leeg of bevat geen resultaten.":"위시리스트가 비어 있거나 결과가 없습니다.","POKÉMON KAART SCANNEN":"포켓몬 카드 스캔","LIVE SCANNEN":"실시간 스캔","FOTO KIEZEN":"사진 선택","SLUITEN":"닫기","Toevoegen":"추가","Nog gezocht":"아직 찾는 중","Kaartnummer":"카드 번호","Taal":"언어","Aantal in verzameling":"컬렉션 수량"},"zh-cn":{"Home":"首页","Scanner":"扫描器","Collection":"收藏","Wishlist":"愿望清单","More":"更多","SETTINGS":"设置与管理","BACKUP_EXPORT":"备份与导出","CARDS_PROGRESS":"卡牌与进度","CARD_LANGUAGE":"卡牌语言","APP_LANGUAGE":"应用语言","Export backup":"导出备份","Import backup":"导入备份","Export CSV":"导出 CSV","Search card name":"搜索卡牌名称","MIJN VERZAMELING":"我的收藏","MIJN VERLANGLIJST":"我的愿望清单","JOUW KAARTENCOLLECTIE":"你的卡牌收藏","ZOEK KAARTEN":"搜索卡牌","ZOEKOPDRACHT WISSEN":"清除搜索","Sorteren op":"排序方式","Nieuwste eerst":"最新优先","Meeste exemplaren":"数量最多","Alle talen":"所有语言","Filters wissen":"清除筛选","Je verzameling is nog leeg":"你的收藏还是空的","Scan een kaart of zoek op naam en voeg hem toe.":"扫描卡牌或按名称搜索并添加。","Verlanglijst leegmaken":"清空愿望清单","Verlanglijst sorteren":"排序愿望清单","Zoek in je verzameling…":"搜索你的收藏…","Zoek op naam, kaartnummer of taal…":"按名称、卡号或语言搜索…","Filter op kaarttaal":"按卡牌语言筛选","Filter verlanglijst op taal":"按语言筛选愿望清单","Verlanglijstfilters wissen":"清除愿望清单筛选","Je verlanglijst is nog leeg of bevat geen resultaten.":"愿望清单为空或没有结果。","POKÉMON KAART SCANNEN":"扫描宝可梦卡牌","LIVE SCANNEN":"实时扫描","FOTO KIEZEN":"选择照片","SLUITEN":"关闭","Toevoegen":"添加","Nog gezocht":"仍在寻找","Kaartnummer":"卡号","Taal":"语言","Aantal in verzameling":"收藏数量"},"es":{"Home":"Inicio","Scanner":"Escáner","Collection":"Colección","Wishlist":"Lista de deseos","More":"Más","SETTINGS":"AJUSTES Y GESTIÓN","BACKUP_EXPORT":"COPIA DE SEGURIDAD Y EXPORTACIÓN","CARDS_PROGRESS":"CARTAS Y PROGRESO","CARD_LANGUAGE":"IDIOMA DE LAS CARTAS","APP_LANGUAGE":"IDIOMA DE LA APLICACIÓN","Export backup":"Exportar copia de seguridad","Import backup":"Importar copia de seguridad","Export CSV":"Exportar CSV","Search card name":"Buscar nombre de carta","MIJN VERZAMELING":"MI COLECCIÓN","MIJN VERLANGLIJST":"MI LISTA DE DESEOS","JOUW KAARTENCOLLECTIE":"TU COLECCIÓN DE CARTAS","ZOEK KAARTEN":"BUSCAR CARTAS","ZOEKOPDRACHT WISSEN":"BORRAR BÚSQUEDA","Sorteren op":"Ordenar por","Nieuwste eerst":"Más recientes primero","Meeste exemplaren":"Más copias","Alle talen":"Todos los idiomas","Filters wissen":"Borrar filtros","Je verzameling is nog leeg":"Tu colección está vacía","Scan een kaart of zoek op naam en voeg hem toe.":"Escanea una carta o búscala por nombre y añádela.","Verlanglijst leegmaken":"Vaciar lista de deseos","Verlanglijst sorteren":"Ordenar lista de deseos","Zoek in je verzameling…":"Busca en tu colección…","Zoek op naam, kaartnummer of taal…":"Buscar por nombre, número o idioma…","Filter op kaarttaal":"Filtrar por idioma de carta","Filter verlanglijst op taal":"Filtrar lista por idioma","Verlanglijstfilters wissen":"Borrar filtros de lista","Je verlanglijst is nog leeg of bevat geen resultaten.":"Tu lista está vacía o no hay resultados.","POKÉMON KAART SCANNEN":"ESCANEAR CARTA","LIVE SCANNEN":"ESCANEAR EN VIVO","FOTO KIEZEN":"ELEGIR FOTO","SLUITEN":"CERRAR","Toevoegen":"Añadir","Nog gezocht":"Aún buscada","Kaartnummer":"Número de carta","Taal":"Idioma","Aantal in verzameling":"Cantidad en colección"},"de":{"Home":"Startseite","Scanner":"Scanner","Collection":"Sammlung","Wishlist":"Wunschliste","More":"Mehr","SETTINGS":"EINSTELLUNGEN & VERWALTUNG","BACKUP_EXPORT":"SICHERUNG & EXPORT","CARDS_PROGRESS":"KARTEN & FORTSCHRITT","CARD_LANGUAGE":"KARTENSPRACHE","APP_LANGUAGE":"APP-SPRACHE","Export backup":"Backup exportieren","Import backup":"Backup importieren","Export CSV":"CSV exportieren","Search card name":"Kartennamen suchen","MIJN VERZAMELING":"MEINE SAMMLUNG","MIJN VERLANGLIJST":"MEINE WUNSCHLISTE","JOUW KAARTENCOLLECTIE":"DEINE KARTENSAMMLUNG","ZOEK KAARTEN":"KARTEN SUCHEN","ZOEKOPDRACHT WISSEN":"SUCHEN LÖSCHEN","Sorteren op":"Sortieren nach","Nieuwste eerst":"Neueste zuerst","Meeste exemplaren":"Meiste Exemplare","Alle talen":"Alle Sprachen","Filters wissen":"Filter löschen","Je verzameling is nog leeg":"Deine Sammlung ist noch leer","Scan een kaart of zoek op naam en voeg hem toe.":"Scanne eine Karte oder suche nach Namen und füge sie hinzu.","Verlanglijst leegmaken":"Wunschliste leeren","Verlanglijst sorteren":"Wunschliste sortieren","Zoek in je verzameling…":"Sammlung durchsuchen…","Zoek op naam, kaartnummer of taal…":"Nach Name, Kartennummer oder Sprache suchen…","Filter op kaarttaal":"Nach Kartensprache filtern","Filter verlanglijst op taal":"Wunschliste nach Sprache filtern","Verlanglijstfilters wissen":"Wunschlistenfilter löschen","Je verlanglijst is nog leeg of bevat geen resultaten.":"Deine Wunschliste ist leer oder enthält keine Ergebnisse.","POKÉMON KAART SCANNEN":"SAMMELKARTE SCANNEN","LIVE SCANNEN":"LIVE SCANNEN","FOTO KIEZEN":"FOTO AUSWÄHLEN","SLUITEN":"SCHLIESSEN","Toevoegen":"Hinzufügen","Nog gezocht":"Noch gesucht","Kaartnummer":"Kartennummer","Taal":"Sprache","Aantal in verzameling":"Anzahl in Sammlung"},"it":{"Home":"Home","Scanner":"Scanner","Collection":"Collezione","Wishlist":"Lista dei desideri","More":"Altro","SETTINGS":"IMPOSTAZIONI E GESTIONE","BACKUP_EXPORT":"BACKUP ED ESPORTAZIONE","CARDS_PROGRESS":"CARTE E PROGRESSI","CARD_LANGUAGE":"LINGUA DELLE CARTE","APP_LANGUAGE":"LINGUA DELL'APP","Export backup":"Esporta backup","Import backup":"Importa backup","Export CSV":"Esporta CSV","Search card name":"Cerca il nome della carta","MIJN VERZAMELING":"LA MIA COLLEZIONE","MIJN VERLANGLIJST":"LA MIA LISTA DEI DESIDERI","JOUW KAARTENCOLLECTIE":"LA TUA COLLEZIONE DI CARTE","ZOEK KAARTEN":"CERCA CARTE","ZOEKOPDRACHT WISSEN":"CANCELLA RICERCA","Sorteren op":"Ordina per","Nieuwste eerst":"Più recenti","Meeste exemplaren":"Più copie","Alle talen":"Tutte le lingue","Filters wissen":"Cancella filtri","Je verzameling is nog leeg":"La tua collezione è vuota","Scan een kaart of zoek op naam en voeg hem toe.":"Scansiona una carta o cercala per nome e aggiungila.","Verlanglijst leegmaken":"Svuota lista dei desideri","Verlanglijst sorteren":"Ordina lista dei desideri","Zoek in je verzameling…":"Cerca nella tua collezione…","Zoek op naam, kaartnummer of taal…":"Cerca per nome, numero o lingua…","Filter op kaarttaal":"Filtra per lingua della carta","Filter verlanglijst op taal":"Filtra lista per lingua","Verlanglijstfilters wissen":"Cancella filtri lista","Je verlanglijst is nog leeg of bevat geen resultaten.":"La lista è vuota o non ci sono risultati.","POKÉMON KAART SCANNEN":"SCANSIONA CARTA","LIVE SCANNEN":"SCANSIONE LIVE","FOTO KIEZEN":"SCEGLI FOTO","SLUITEN":"CHIUDI","Toevoegen":"Aggiungi","Nog gezocht":"Ancora da trovare","Kaartnummer":"Numero carta","Taal":"Lingua","Aantal in verzameling":"Quantità nella collezione"},"fr":{"Home":"Accueil","Scanner":"Scanner","Collection":"Collection","Wishlist":"Liste de souhaits","More":"Plus","SETTINGS":"PARAMÈTRES ET GESTION","BACKUP_EXPORT":"SAUVEGARDE ET EXPORTATION","CARDS_PROGRESS":"CARTES ET PROGRESSION","CARD_LANGUAGE":"LANGUE DES CARTES","APP_LANGUAGE":"LANGUE DE L'APPLICATION","Export backup":"Exporter la sauvegarde","Import backup":"Importer la sauvegarde","Export CSV":"Exporter CSV","Search card name":"Rechercher le nom d'une carte","MIJN VERZAMELING":"MA COLLECTION","MIJN VERLANGLIJST":"MA LISTE DE SOUHAITS","JOUW KAARTENCOLLECTIE":"VOTRE COLLECTION DE CARTES","ZOEK KAARTEN":"RECHERCHER DES CARTES","ZOEKOPDRACHT WISSEN":"EFFACER LA RECHERCHE","Sorteren op":"Trier par","Nieuwste eerst":"Plus récents","Meeste exemplaren":"Plus d’exemplaires","Alle talen":"Toutes les langues","Filters wissen":"Effacer les filtres","Je verzameling is nog leeg":"Votre collection est vide","Scan een kaart of zoek op naam en voeg hem toe.":"Scannez une carte ou recherchez-la par nom et ajoutez-la.","Verlanglijst leegmaken":"Vider la liste de souhaits","Verlanglijst sorteren":"Trier la liste de souhaits","Zoek in je verzameling…":"Rechercher dans votre collection…","Zoek op naam, kaartnummer of taal…":"Rechercher par nom, numéro ou langue…","Filter op kaarttaal":"Filtrer par langue de carte","Filter verlanglijst op taal":"Filtrer la liste par langue","Verlanglijstfilters wissen":"Effacer les filtres de la liste","Je verlanglijst is nog leeg of bevat geen resultaten.":"Votre liste est vide ou ne contient aucun résultat.","POKÉMON KAART SCANNEN":"SCANNER UNE CARTE","LIVE SCANNEN":"SCAN EN DIRECT","FOTO KIEZEN":"CHOISIR UNE PHOTO","SLUITEN":"FERMER","Toevoegen":"Ajouter","Nog gezocht":"Encore recherchée","Kaartnummer":"Numéro de carte","Taal":"Langue","Aantal in verzameling":"Quantité dans la collection"}};

const Map<String, Map<String, String>> _screenTranslations = {"nl":{"SETVOORTGANG":"SETVOORTGANG","Bekijk per uitbreiding hoeveel kaarten je al hebt.":"Bekijk per uitbreiding hoeveel kaarten je al hebt.","Zoek een set op naam of code…":"Zoek een set op naam of code…","Setvoortgang vernieuwen":"Setvoortgang vernieuwen","TOTALE SETVOORTGANG":"TOTALE SETVOORTGANG","Sets sorteren op":"Sets sorteren op","Meest compleet":"Meest compleet","Meeste ontbrekende kaarten":"Meeste ontbrekende kaarten","sets gevonden":"sets gevonden","kaarten nog te verzamelen":"kaarten nog te verzamelen","TOON MINDER SETS":"TOON MINDER SETS","LAAD SETOVERZICHT":"LAAD SETOVERZICHT","VERNIEUW SETOVERZICHT":"VERNIEUW SETOVERZICHT","SNEL NAAR":"SNEL NAAR","Live kaartscanner":"Live kaartscanner","Herken kaarten met je camera":"Herken kaarten met je camera","Mijn verzameling":"Mijn verzameling","Verlanglijst":"Verlanglijst","Beheer en instellingen":"Beheer en instellingen","Back-ups, catalogus en kaarttaal":"Back-ups, catalogus en kaarttaal","Herkenningstekst bekijken":"Herkenningstekst bekijken","MOGELIJKE KAARTEN":"MOGELIJKE KAARTEN","ZELFSTANDIGE BEELDHERKENNING":"ZELFSTANDIGE BEELDHERKENNING","DOWNLOAD CATALOGUS VIA WIFI":"DOWNLOAD CATALOGUS VIA WIFI","CATALOGUS LOKAAL BESCHIKBAAR":"CATALOGUS LOKAAL BESCHIKBAAR","BEKENDE CARDMARKET-WAARDE":"BEKENDE CARDMARKET-WAARDE","MARKTWAARDES COLLECTIE VERVERSEN":"MARKTWAARDES COLLECTIE VERVERSEN","Prijscontrole klaar: {priced} van {total} kaartsoorten hebben een Cardmarket-prijs.":"Prijscontrole klaar: {priced} van {total} kaartsoorten hebben een Cardmarket-prijs.","toegevoegd aan je verzameling":"toegevoegd aan je verzameling","verwijderd uit je verlanglijst":"verwijderd uit je verlanglijst","toegevoegd aan je verlanglijst":"toegevoegd aan je verlanglijst","Verlanglijst leegmaken?":"Verlanglijst leegmaken?","Weet je zeker dat je alle kaarten uit je verlanglijst wilt verwijderen? Je verzameling blijft behouden.":"Weet je zeker dat je alle kaarten uit je verlanglijst wilt verwijderen? Je verzameling blijft behouden.","ANNULEREN":"ANNULEREN","LEEGMAKEN":"LEEGMAKEN","Je verlanglijst is leeggemaakt.":"Je verlanglijst is leeggemaakt.","Kaart verwijderen?":"Kaart verwijderen?","Wil je deze kaart helemaal uit je collectie verwijderen?":"Wil je deze kaart helemaal uit je collectie verwijderen?","VERWIJDEREN":"VERWIJDEREN","Back-up als JSON naar je klembord gekopieerd.":"Back-up als JSON naar je klembord gekopieerd.","Collectie en verlanglijst als CSV naar je klembord gekopieerd.":"Collectie en verlanglijst als CSV naar je klembord gekopieerd.","Geen CardArena-back-up op het klembord gevonden.":"Geen CardArena-back-up op het klembord gevonden.","Back-up importeren?":"Back-up importeren?","Annuleren":"Annuleren","Importeren":"Importeren","De ontbrekende kaarten konden niet worden geladen.":"De ontbrekende kaarten konden niet worden geladen.","Fantastisch! Je hebt alle kaarten uit deze set.":"Fantastisch! Je hebt alle kaarten uit deze set.","Alles toevoegen":"Alles toevoegen","Naam A–Z":"Naam A–Z","Set & kaartnummer":"Set & kaartnummer","Engels":"Engels","Japans":"Japans","Koreaans":"Koreaans","Vereenvoudigd Chinees":"Vereenvoudigd Chinees","Prijs niet beschikbaar":"Prijs niet beschikbaar","Geen marktprijs beschikbaar":"Geen marktprijs beschikbaar","Live camera scant automatisch. Houd één kaart recht in het kader. Je kunt ook een scherpe foto uit je galerij kiezen; meerdere tekstregels worden gecontroleerd voor een betere match.":"Live camera scant automatisch. Houd één kaart recht in het kader. Je kunt ook een scherpe foto uit je galerij kiezen; meerdere tekstregels worden gecontroleerd voor een betere match.","Camera voorbereiden…":"Camera voorbereiden…","Camera gepauzeerd. Hervatten…":"Camera gepauzeerd. Hervatten…","Geen camera gevonden.":"Geen camera gevonden.","Richt de kaart volledig in het kader. Zet licht alleen aan als de foto te donker is.":"Richt de kaart volledig in het kader. Zet licht alleen aan als de foto te donker is.","Camera opnieuw voorbereiden…":"Camera opnieuw voorbereiden…","Scherpstelling aangepast. Houd de kaart even stil.":"Scherpstelling aangepast. Houd de kaart even stil.","Tik om scherp te stellen wordt niet ondersteund door deze camera.":"Tik om scherp te stellen wordt niet ondersteund door deze camera.","Zaklamp aan. Richt de kaart in het kader.":"Zaklamp aan. Richt de kaart in het kader.","Zaklamp uit. Richt de kaart in het kader.":"Zaklamp uit. Richt de kaart in het kader.","Zaklamp wordt niet ondersteund door deze camera.":"Zaklamp wordt niet ondersteund door deze camera.","Kaart wordt automatisch herkend…":"Kaart wordt automatisch herkend…","Nog geen kaartmatch. Houd de kaart volledig in beeld; de scanner probeert het automatisch opnieuw.":"Nog geen kaartmatch. Houd de kaart volledig in beeld; de scanner probeert het automatisch opnieuw.","Scannen opnieuw proberen…":"Scannen opnieuw proberen…","Camera niet beschikbaar":"Camera niet beschikbaar","OPNIEUW PROBEREN":"OPNIEUW PROBEREN","LICHT UIT":"LICHT UIT","LICHT AAN":"LICHT AAN","SCAN NU":"SCAN NU","BEKIJK HERKENDE SUGGESTIES":"BEKIJK HERKENDE SUGGESTIES","Setzoekopdracht wissen":"Setzoekopdracht wissen","Kaartnummer ":"Kaartnummer "," van ":" van ","kaartsoorten zichtbaar":"kaartsoorten zichtbaar","uniek • ":"uniek • "," totaal":" totaal","soorten geprijsd":"soorten geprijsd","Bezig…":"Bezig…","Kaart toevoegen aan collectie":"Kaart toevoegen aan collectie","Verwijderen uit verlanglijst":"Verwijderen uit verlanglijst","Spaans":"Spaans","Duits":"Duits","Italiaans":"Italiaans","Frans":"Frans"},"en":{"SETVOORTGANG":"SET PROGRESS","Bekijk per uitbreiding hoeveel kaarten je al hebt.":"See how many cards you own in each expansion.","Zoek een set op naam of code…":"Search sets by name or code…","Setvoortgang vernieuwen":"Refresh set progress","TOTALE SETVOORTGANG":"OVERALL SET PROGRESS","Sets sorteren op":"Sort sets by","Meest compleet":"Most complete","Meeste ontbrekende kaarten":"Most missing cards","sets gevonden":"sets found","kaarten nog te verzamelen":"cards left to collect","TOON MINDER SETS":"SHOW FEWER SETS","LAAD SETOVERZICHT":"LOAD SET OVERVIEW","VERNIEUW SETOVERZICHT":"REFRESH SET OVERVIEW","SNEL NAAR":"QUICK ACCESS","Live kaartscanner":"Live card scanner","Herken kaarten met je camera":"Recognize cards with your camera","Mijn verzameling":"My collection","Verlanglijst":"Wishlist","Beheer en instellingen":"Management and settings","Back-ups, catalogus en kaarttaal":"Backups, catalog and card language","Herkenningstekst bekijken":"View recognition text","MOGELIJKE KAARTEN":"POSSIBLE CARDS","ZELFSTANDIGE BEELDHERKENNING":"STANDALONE IMAGE RECOGNITION","DOWNLOAD CATALOGUS VIA WIFI":"DOWNLOAD CATALOG VIA WI-FI","CATALOGUS LOKAAL BESCHIKBAAR":"CATALOG AVAILABLE OFFLINE","BEKENDE CARDMARKET-WAARDE":"KNOWN CARDMARKET VALUE","MARKTWAARDES COLLECTIE VERVERSEN":"REFRESH COLLECTION MARKET VALUES","Prijscontrole klaar: {priced} van {total} kaartsoorten hebben een Cardmarket-prijs.":"Price check complete: {priced} of {total} card types have a Cardmarket price.","toegevoegd aan je verzameling":"added to your collection","verwijderd uit je verlanglijst":"removed from your wishlist","toegevoegd aan je verlanglijst":"added to your wishlist","Verlanglijst leegmaken?":"Clear wishlist?","Weet je zeker dat je alle kaarten uit je verlanglijst wilt verwijderen? Je verzameling blijft behouden.":"Are you sure you want to remove every card from your wishlist? Your collection will stay unchanged.","ANNULEREN":"CANCEL","LEEGMAKEN":"CLEAR","Je verlanglijst is leeggemaakt.":"Your wishlist has been cleared.","Kaart verwijderen?":"Remove card?","Wil je deze kaart helemaal uit je collectie verwijderen?":"Do you want to remove this card from your collection?","VERWIJDEREN":"REMOVE","Back-up als JSON naar je klembord gekopieerd.":"JSON backup copied to clipboard.","Collectie en verlanglijst als CSV naar je klembord gekopieerd.":"Collection and wishlist copied to clipboard as CSV.","Geen CardArena-back-up op het klembord gevonden.":"No CardArena backup found on the clipboard.","Back-up importeren?":"Import backup?","Annuleren":"Cancel","Importeren":"Import","De ontbrekende kaarten konden niet worden geladen.":"Could not load the missing cards.","Fantastisch! Je hebt alle kaarten uit deze set.":"Great! You own every card in this set.","Alles toevoegen":"Add all","Naam A–Z":"Name A–Z","Set & kaartnummer":"Set & card number","Engels":"English","Japans":"Japanese","Koreaans":"Korean","Vereenvoudigd Chinees":"Simplified Chinese","Prijs niet beschikbaar":"Price unavailable","Geen marktprijs beschikbaar":"No market price available","Live camera scant automatisch. Houd één kaart recht in het kader. Je kunt ook een scherpe foto uit je galerij kiezen; meerdere tekstregels worden gecontroleerd voor een betere match.":"The camera scans automatically. Hold one card straight inside the frame. You can also choose a sharp gallery photo; multiple text lines are checked for a better match.","Camera voorbereiden…":"Preparing camera…","Camera gepauzeerd. Hervatten…":"Camera paused. Resuming…","Geen camera gevonden.":"No camera found.","Richt de kaart volledig in het kader. Zet licht alleen aan als de foto te donker is.":"Fit the entire card inside the frame. Turn on the light only if the image is too dark.","Camera opnieuw voorbereiden…":"Preparing camera again…","Scherpstelling aangepast. Houd de kaart even stil.":"Focus adjusted. Hold the card still for a moment.","Tik om scherp te stellen wordt niet ondersteund door deze camera.":"Tap to focus is not supported by this camera.","Zaklamp aan. Richt de kaart in het kader.":"Flashlight on. Align the card in the frame.","Zaklamp uit. Richt de kaart in het kader.":"Flashlight off. Align the card in the frame.","Zaklamp wordt niet ondersteund door deze camera.":"Flashlight is not supported by this camera.","Kaart wordt automatisch herkend…":"Automatically recognizing card…","Nog geen kaartmatch. Houd de kaart volledig in beeld; de scanner probeert het automatisch opnieuw.":"No card match yet. Keep the entire card in view; the scanner will try again automatically.","Scannen opnieuw proberen…":"Trying to scan again…","Camera niet beschikbaar":"Camera unavailable","OPNIEUW PROBEREN":"TRY AGAIN","LICHT UIT":"LIGHT OFF","LICHT AAN":"LIGHT ON","SCAN NU":"SCAN NOW","BEKIJK HERKENDE SUGGESTIES":"VIEW RECOGNIZED SUGGESTIONS","Setzoekopdracht wissen":"Clear set search","Kaartnummer ":"Card number "," van ":" of ","kaartsoorten zichtbaar":"card types visible","uniek • ":"unique • "," totaal":" total","soorten geprijsd":"types priced","Bezig…":"Working…","Kaart toevoegen aan collectie":"Add card to collection","Verwijderen uit verlanglijst":"Remove from wishlist","Spaans":"Spanish","Duits":"German","Italiaans":"Italian","Frans":"French"},"ja":{"SETVOORTGANG":"セットの進捗","Bekijk per uitbreiding hoeveel kaarten je al hebt.":"拡張セットごとの所持カード数を確認できます。","Zoek een set op naam of code…":"セット名またはコードで検索…","Setvoortgang vernieuwen":"セットの進捗を更新","TOTALE SETVOORTGANG":"セット全体の進捗","Sets sorteren op":"セットの並べ替え","Meest compleet":"完成度が高い順","Meeste ontbrekende kaarten":"不足カードが多い順","sets gevonden":"セット見つかりました","kaarten nog te verzamelen":"枚のカードが未収集","TOON MINDER SETS":"セットを折りたたむ","LAAD SETOVERZICHT":"セット一覧を読み込む","VERNIEUW SETOVERZICHT":"セット一覧を更新","SNEL NAAR":"クイックアクセス","Live kaartscanner":"ライブカードスキャナー","Herken kaarten met je camera":"カメラでカードを認識","Mijn verzameling":"マイコレクション","Verlanglijst":"ほしい物リスト","Beheer en instellingen":"管理と設定","Back-ups, catalogus en kaarttaal":"バックアップ、カタログ、カード言語","Herkenningstekst bekijken":"認識テキストを見る","MOGELIJKE KAARTEN":"候補カード","ZELFSTANDIGE BEELDHERKENNING":"オフライン画像認識","DOWNLOAD CATALOGUS VIA WIFI":"Wi-Fiでカタログをダウンロード","CATALOGUS LOKAAL BESCHIKBAAR":"カタログをオフラインで利用可能","BEKENDE CARDMARKET-WAARDE":"確認済みCardmarket価格","MARKTWAARDES COLLECTIE VERVERSEN":"コレクション価格を更新","Prijscontrole klaar: {priced} van {total} kaartsoorten hebben een Cardmarket-prijs.":"価格確認完了：{total}種類中{priced}種類にCardmarket価格があります。","toegevoegd aan je verzameling":"コレクションに追加しました","verwijderd uit je verlanglijst":"ほしい物リストから削除しました","toegevoegd aan je verlanglijst":"ほしい物リストに追加しました","Verlanglijst leegmaken?":"ほしい物リストを空にしますか？","Weet je zeker dat je alle kaarten uit je verlanglijst wilt verwijderen? Je verzameling blijft behouden.":"ほしい物リストのカードをすべて削除しますか？コレクションは保持されます。","ANNULEREN":"キャンセル","LEEGMAKEN":"空にする","Je verlanglijst is leeggemaakt.":"ほしい物リストを空にしました。","Kaart verwijderen?":"カードを削除しますか？","Wil je deze kaart helemaal uit je collectie verwijderen?":"このカードをコレクションから削除しますか？","VERWIJDEREN":"削除","Back-up als JSON naar je klembord gekopieerd.":"JSONバックアップをクリップボードにコピーしました。","Collectie en verlanglijst als CSV naar je klembord gekopieerd.":"コレクションとほしい物リストをCSVとしてコピーしました。","Geen CardArena-back-up op het klembord gevonden.":"クリップボードにCardArenaバックアップがありません。","Back-up importeren?":"バックアップをインポートしますか？","Annuleren":"キャンセル","Importeren":"インポート","De ontbrekende kaarten konden niet worden geladen.":"不足カードを読み込めませんでした。","Fantastisch! Je hebt alle kaarten uit deze set.":"すばらしい！このセットのカードをすべて持っています。","Alles toevoegen":"すべて追加","Naam A–Z":"名前順","Set & kaartnummer":"セット・カード番号","Engels":"英語","Japans":"日本語","Koreaans":"韓国語","Vereenvoudigd Chinees":"簡体字中国語","Prijs niet beschikbaar":"価格を利用できません","Geen marktprijs beschikbaar":"市場価格がありません","Live camera scant automatisch. Houd één kaart recht in het kader. Je kunt ook een scherpe foto uit je galerij kiezen; meerdere tekstregels worden gecontroleerd voor een betere match.":"カメラが自動でスキャンします。カード1枚を枠内にまっすぐ合わせてください。鮮明な写真を選ぶこともできます。複数行の文字を確認して一致度を高めます。","Camera voorbereiden…":"カメラを準備しています…","Camera gepauzeerd. Hervatten…":"カメラを一時停止しました。再開します…","Geen camera gevonden.":"カメラが見つかりません。","Richt de kaart volledig in het kader. Zet licht alleen aan als de foto te donker is.":"カード全体が枠内に入るようにしてください。画像が暗い場合のみライトを点灯してください。","Camera opnieuw voorbereiden…":"カメラを再準備しています…","Scherpstelling aangepast. Houd de kaart even stil.":"フォーカスを調整しました。カードをしばらく動かさないでください。","Tik om scherp te stellen wordt niet ondersteund door deze camera.":"このカメラではタップによるフォーカスに対応していません。","Zaklamp aan. Richt de kaart in het kader.":"ライトが点灯しました。カードを枠内に合わせてください。","Zaklamp uit. Richt de kaart in het kader.":"ライトが消灯しました。カードを枠内に合わせてください。","Zaklamp wordt niet ondersteund door deze camera.":"このカメラはライトに対応していません。","Kaart wordt automatisch herkend…":"カードを自動認識しています…","Nog geen kaartmatch. Houd de kaart volledig in beeld; de scanner probeert het automatisch opnieuw.":"カードがまだ一致しません。カード全体を画面に入れてください。自動的に再試行します。","Scannen opnieuw proberen…":"スキャンを再試行しています…","Camera niet beschikbaar":"カメラを利用できません","OPNIEUW PROBEREN":"再試行","LICHT UIT":"ライトを消す","LICHT AAN":"ライトをつける","SCAN NU":"今すぐスキャン","BEKIJK HERKENDE SUGGESTIES":"認識候補を表示","Setzoekopdracht wissen":"セット検索をクリア","Kaartnummer ":"カード番号 "," van ":" 中 ","kaartsoorten zichtbaar":"種類のカードを表示中","uniek • ":"ユニーク • "," totaal":" 合計","soorten geprijsd":"種類に価格あり","Bezig…":"処理中…","Kaart toevoegen aan collectie":"カードをコレクションに追加","Verwijderen uit verlanglijst":"ほしい物リストから削除","Spaans":"スペイン語","Duits":"ドイツ語","Italiaans":"イタリア語","Frans":"フランス語"},"ko":{"SETVOORTGANG":"세트 진행 상황","Bekijk per uitbreiding hoeveel kaarten je al hebt.":"확장팩별 보유 카드 수를 확인하세요.","Zoek een set op naam of code…":"세트 이름 또는 코드 검색…","Setvoortgang vernieuwen":"세트 진행 상황 새로고침","TOTALE SETVOORTGANG":"전체 세트 진행 상황","Sets sorteren op":"세트 정렬 기준","Meest compleet":"완성도 높은 순","Meeste ontbrekende kaarten":"누락 카드 많은 순","sets gevonden":"개 세트 찾음","kaarten nog te verzamelen":"장 더 수집해야 함","TOON MINDER SETS":"세트 접기","LAAD SETOVERZICHT":"세트 목록 불러오기","VERNIEUW SETOVERZICHT":"세트 목록 새로고침","SNEL NAAR":"빠른 이동","Live kaartscanner":"실시간 카드 스캐너","Herken kaarten met je camera":"카메라로 카드 인식","Mijn verzameling":"내 컬렉션","Verlanglijst":"위시리스트","Beheer en instellingen":"관리 및 설정","Back-ups, catalogus en kaarttaal":"백업, 카탈로그 및 카드 언어","Herkenningstekst bekijken":"인식 텍스트 보기","MOGELIJKE KAARTEN":"가능한 카드","ZELFSTANDIGE BEELDHERKENNING":"독립형 이미지 인식","DOWNLOAD CATALOGUS VIA WIFI":"Wi-Fi로 카탈로그 다운로드","CATALOGUS LOKAAL BESCHIKBAAR":"오프라인 카탈로그 사용 가능","BEKENDE CARDMARKET-WAARDE":"확인된 Cardmarket 가치","MARKTWAARDES COLLECTIE VERVERSEN":"컬렉션 시장 가치 새로고침","Prijscontrole klaar: {priced} van {total} kaartsoorten hebben een Cardmarket-prijs.":"가격 확인 완료: {total}종 중 {priced}종에 Cardmarket 가격이 있습니다.","toegevoegd aan je verzameling":"컬렉션에 추가됨","verwijderd uit je verlanglijst":"위시리스트에서 삭제됨","toegevoegd aan je verlanglijst":"위시리스트에 추가됨","Verlanglijst leegmaken?":"위시리스트를 비울까요?","Weet je zeker dat je alle kaarten uit je verlanglijst wilt verwijderen? Je verzameling blijft behouden.":"위시리스트의 모든 카드를 삭제할까요? 컬렉션은 유지됩니다.","ANNULEREN":"취소","LEEGMAKEN":"비우기","Je verlanglijst is leeggemaakt.":"위시리스트를 비웠습니다.","Kaart verwijderen?":"카드를 삭제할까요?","Wil je deze kaart helemaal uit je collectie verwijderen?":"이 카드를 컬렉션에서 삭제할까요?","VERWIJDEREN":"삭제","Back-up als JSON naar je klembord gekopieerd.":"JSON 백업을 클립보드에 복사했습니다.","Collectie en verlanglijst als CSV naar je klembord gekopieerd.":"컬렉션과 위시리스트를 CSV로 복사했습니다.","Geen CardArena-back-up op het klembord gevonden.":"클립보드에서 CardArena 백업을 찾을 수 없습니다.","Back-up importeren?":"백업을 가져올까요?","Annuleren":"취소","Importeren":"가져오기","De ontbrekende kaarten konden niet worden geladen.":"누락된 카드를 불러오지 못했습니다.","Fantastisch! Je hebt alle kaarten uit deze set.":"좋습니다! 이 세트의 모든 카드를 보유하고 있습니다.","Alles toevoegen":"모두 추가","Naam A–Z":"이름순","Set & kaartnummer":"세트 및 카드 번호","Engels":"영어","Japans":"일본어","Koreaans":"한국어","Vereenvoudigd Chinees":"중국어 간체","Prijs niet beschikbaar":"가격을 사용할 수 없음","Geen marktprijs beschikbaar":"시장 가격 없음","Live camera scant automatisch. Houd één kaart recht in het kader. Je kunt ook een scherpe foto uit je galerij kiezen; meerdere tekstregels worden gecontroleerd voor een betere match.":"카메라가 자동으로 스캔합니다. 카드 한 장을 프레임 안에 똑바로 놓으세요. 갤러리에서 선명한 사진을 선택할 수도 있으며 더 정확한 인식을 위해 여러 텍스트 줄을 확인합니다.","Camera voorbereiden…":"카메라 준비 중…","Camera gepauzeerd. Hervatten…":"카메라가 일시 중지되었습니다. 다시 시작합니다…","Geen camera gevonden.":"카메라를 찾을 수 없습니다.","Richt de kaart volledig in het kader. Zet licht alleen aan als de foto te donker is.":"카드 전체가 프레임 안에 들어오도록 하세요. 화면이 어두울 때만 조명을 켜세요.","Camera opnieuw voorbereiden…":"카메라를 다시 준비하는 중…","Scherpstelling aangepast. Houd de kaart even stil.":"초점이 조정되었습니다. 카드를 잠시 고정하세요.","Tik om scherp te stellen wordt niet ondersteund door deze camera.":"이 카메라는 탭하여 초점을 맞추는 기능을 지원하지 않습니다.","Zaklamp aan. Richt de kaart in het kader.":"조명이 켜졌습니다. 카드를 프레임에 맞추세요.","Zaklamp uit. Richt de kaart in het kader.":"조명이 꺼졌습니다. 카드를 프레임에 맞추세요.","Zaklamp wordt niet ondersteund door deze camera.":"이 카메라는 조명을 지원하지 않습니다.","Kaart wordt automatisch herkend…":"카드를 자동으로 인식하는 중…","Nog geen kaartmatch. Houd de kaart volledig in beeld; de scanner probeert het automatisch opnieuw.":"아직 일치하는 카드가 없습니다. 카드 전체가 보이도록 하면 자동으로 다시 시도합니다.","Scannen opnieuw proberen…":"스캔 다시 시도 중…","Camera niet beschikbaar":"카메라를 사용할 수 없습니다","OPNIEUW PROBEREN":"다시 시도","LICHT UIT":"조명 끄기","LICHT AAN":"조명 켜기","SCAN NU":"지금 스캔","BEKIJK HERKENDE SUGGESTIES":"인식된 추천 보기","Setzoekopdracht wissen":"세트 검색 지우기","Kaartnummer ":"카드 번호 "," van ":" 중 ","kaartsoorten zichtbaar":"종류 카드 표시 중","uniek • ":"고유 • "," totaal":" 총","soorten geprijsd":"종 가격 확인됨","Bezig…":"처리 중…","Kaart toevoegen aan collectie":"컬렉션에 카드 추가","Verwijderen uit verlanglijst":"위시리스트에서 삭제","Spaans":"스페인어","Duits":"독일어","Italiaans":"이탈리아어","Frans":"프랑스어"},"zh-cn":{"SETVOORTGANG":"系列收集进度","Bekijk per uitbreiding hoeveel kaarten je al hebt.":"查看每个扩展系列已拥有的卡牌数量。","Zoek een set op naam of code…":"按系列名称或代码搜索…","Setvoortgang vernieuwen":"刷新系列进度","TOTALE SETVOORTGANG":"系列总进度","Sets sorteren op":"系列排序方式","Meest compleet":"完成度最高","Meeste ontbrekende kaarten":"缺失卡牌最多","sets gevonden":"个系列已找到","kaarten nog te verzamelen":"张卡牌待收集","TOON MINDER SETS":"收起系列","LAAD SETOVERZICHT":"加载系列概览","VERNIEUW SETOVERZICHT":"刷新系列概览","SNEL NAAR":"快捷入口","Live kaartscanner":"实时卡牌扫描器","Herken kaarten met je camera":"使用相机识别卡牌","Mijn verzameling":"我的收藏","Verlanglijst":"愿望清单","Beheer en instellingen":"管理与设置","Back-ups, catalogus en kaarttaal":"备份、目录和卡牌语言","Herkenningstekst bekijken":"查看识别文本","MOGELIJKE KAARTEN":"可能的卡牌","ZELFSTANDIGE BEELDHERKENNING":"独立图像识别","DOWNLOAD CATALOGUS VIA WIFI":"通过 Wi-Fi 下载目录","CATALOGUS LOKAAL BESCHIKBAAR":"目录可离线使用","BEKENDE CARDMARKET-WAARDE":"已知 Cardmarket 价值","MARKTWAARDES COLLECTIE VERVERSEN":"刷新收藏市场价值","Prijscontrole klaar: {priced} van {total} kaartsoorten hebben een Cardmarket-prijs.":"价格检查完成：{total}种卡牌中有{priced}种拥有 Cardmarket 价格。","toegevoegd aan je verzameling":"已添加到收藏","verwijderd uit je verlanglijst":"已从愿望清单移除","toegevoegd aan je verlanglijst":"已添加到愿望清单","Verlanglijst leegmaken?":"清空愿望清单？","Weet je zeker dat je alle kaarten uit je verlanglijst wilt verwijderen? Je verzameling blijft behouden.":"确定要删除愿望清单中的所有卡牌吗？你的收藏不会受到影响。","ANNULEREN":"取消","LEEGMAKEN":"清空","Je verlanglijst is leeggemaakt.":"愿望清单已清空。","Kaart verwijderen?":"删除卡牌？","Wil je deze kaart helemaal uit je collectie verwijderen?":"确定要从收藏中删除这张卡牌吗？","VERWIJDEREN":"删除","Back-up als JSON naar je klembord gekopieerd.":"JSON 备份已复制到剪贴板。","Collectie en verlanglijst als CSV naar je klembord gekopieerd.":"收藏和愿望清单已作为 CSV 复制到剪贴板。","Geen CardArena-back-up op het klembord gevonden.":"剪贴板中没有找到 CardArena 备份。","Back-up importeren?":"导入备份？","Annuleren":"取消","Importeren":"导入","De ontbrekende kaarten konden niet worden geladen.":"无法加载缺失的卡牌。","Fantastisch! Je hebt alle kaarten uit deze set.":"太棒了！你已拥有此系列的全部卡牌。","Alles toevoegen":"全部添加","Naam A–Z":"名称 A–Z","Set & kaartnummer":"系列和卡号","Engels":"英语","Japans":"日语","Koreaans":"韩语","Vereenvoudigd Chinees":"简体中文","Prijs niet beschikbaar":"价格不可用","Geen marktprijs beschikbaar":"没有市场价格","Live camera scant automatisch. Houd één kaart recht in het kader. Je kunt ook een scherpe foto uit je galerij kiezen; meerdere tekstregels worden gecontroleerd voor een betere match.":"相机会自动扫描。请将一张卡牌正对画面框。也可以从相册选择清晰照片；系统会检查多行文字以提高匹配准确度。","Camera voorbereiden…":"正在准备相机…","Camera gepauzeerd. Hervatten…":"相机已暂停，正在恢复…","Geen camera gevonden.":"未找到相机。","Richt de kaart volledig in het kader. Zet licht alleen aan als de foto te donker is.":"请将整张卡片放入取景框。只有画面太暗时才打开补光灯。","Camera opnieuw voorbereiden…":"正在重新准备相机…","Scherpstelling aangepast. Houd de kaart even stil.":"已调整对焦。请暂时保持卡片静止。","Tik om scherp te stellen wordt niet ondersteund door deze camera.":"此相机不支持点击对焦。","Zaklamp aan. Richt de kaart in het kader.":"补光灯已开启。请将卡片对准取景框。","Zaklamp uit. Richt de kaart in het kader.":"补光灯已关闭。请将卡片对准取景框。","Zaklamp wordt niet ondersteund door deze camera.":"此相机不支持补光灯。","Kaart wordt automatisch herkend…":"正在自动识别卡片…","Nog geen kaartmatch. Houd de kaart volledig in beeld; de scanner probeert het automatisch opnieuw.":"尚未匹配到卡片。请让整张卡片保持在画面中，扫描器会自动重试。","Scannen opnieuw proberen…":"正在重试扫描…","Camera niet beschikbaar":"相机不可用","OPNIEUW PROBEREN":"重试","LICHT UIT":"关闭补光灯","LICHT AAN":"打开补光灯","SCAN NU":"立即扫描","BEKIJK HERKENDE SUGGESTIES":"查看识别建议","Setzoekopdracht wissen":"清除系列搜索","Kaartnummer ":"卡牌编号 "," van ":" / ","kaartsoorten zichtbaar":"种卡牌可见","uniek • ":"种 • "," totaal":" 总计","soorten geprijsd":"种卡牌有价格","Bezig…":"处理中…","Kaart toevoegen aan collectie":"添加卡牌到收藏","Verwijderen uit verlanglijst":"从愿望清单移除","Spaans":"西班牙语","Duits":"德语","Italiaans":"意大利语","Frans":"法语"},"es":{"SETVOORTGANG":"PROGRESO DE COLECCIÓN","Bekijk per uitbreiding hoeveel kaarten je al hebt.":"Consulta cuántas cartas tienes de cada expansión.","Zoek een set op naam of code…":"Buscar expansión por nombre o código…","Setvoortgang vernieuwen":"Actualizar progreso de expansión","TOTALE SETVOORTGANG":"PROGRESO TOTAL","Sets sorteren op":"Ordenar expansiones por","Meest compleet":"Más completa","Meeste ontbrekende kaarten":"Más cartas pendientes","sets gevonden":"series encontradas","kaarten nog te verzamelen":"cartas por coleccionar","TOON MINDER SETS":"MOSTRAR MENOS EXPANSIONES","LAAD SETOVERZICHT":"CARGAR RESUMEN DE EXPANSIONES","VERNIEUW SETOVERZICHT":"ACTUALIZAR RESUMEN","SNEL NAAR":"ACCESO RÁPIDO","Live kaartscanner":"Escáner de cartas en directo","Herken kaarten met je camera":"Reconoce cartas con la cámara","Mijn verzameling":"Mi colección","Verlanglijst":"Lista de deseos","Beheer en instellingen":"Gestión y ajustes","Back-ups, catalogus en kaarttaal":"Copias de seguridad, catálogo e idioma","Herkenningstekst bekijken":"Ver texto reconocido","MOGELIJKE KAARTEN":"CARTAS POSIBLES","ZELFSTANDIGE BEELDHERKENNING":"RECONOCIMIENTO DE IMAGEN INDEPENDIENTE","DOWNLOAD CATALOGUS VIA WIFI":"DESCARGAR CATÁLOGO POR WI-FI","CATALOGUS LOKAAL BESCHIKBAAR":"CATÁLOGO DISPONIBLE SIN CONEXIÓN","BEKENDE CARDMARKET-WAARDE":"VALOR CONOCIDO EN CARDMARKET","MARKTWAARDES COLLECTIE VERVERSEN":"ACTUALIZAR VALORES DE MERCADO","Prijscontrole klaar: {priced} van {total} kaartsoorten hebben een Cardmarket-prijs.":"Comprobación de precios: {priced} de {total} tipos de cartas tienen precio en Cardmarket.","toegevoegd aan je verzameling":"añadida a tu colección","verwijderd uit je verlanglijst":"eliminada de tu lista de deseos","toegevoegd aan je verlanglijst":"añadida a tu lista de deseos","Verlanglijst leegmaken?":"¿Vaciar la lista de deseos?","Weet je zeker dat je alle kaarten uit je verlanglijst wilt verwijderen? Je verzameling blijft behouden.":"¿Seguro que quieres eliminar todas las cartas de la lista? Tu colección se conservará.","ANNULEREN":"CANCELAR","LEEGMAKEN":"VACIAR","Je verlanglijst is leeggemaakt.":"Tu lista de deseos está vacía.","Kaart verwijderen?":"¿Eliminar carta?","Wil je deze kaart helemaal uit je collectie verwijderen?":"¿Quieres eliminar esta carta de tu colección?","VERWIJDEREN":"ELIMINAR","Back-up als JSON naar je klembord gekopieerd.":"Copia JSON copiada al portapapeles.","Collectie en verlanglijst als CSV naar je klembord gekopieerd.":"Colección y lista de deseos copiadas al portapapeles como CSV.","Geen CardArena-back-up op het klembord gevonden.":"No se encontró una copia de CardArena en el portapapeles.","Back-up importeren?":"¿Importar copia de seguridad?","Annuleren":"Cancelar","Importeren":"Importar","De ontbrekende kaarten konden niet worden geladen.":"No se pudieron cargar las cartas que faltan.","Fantastisch! Je hebt alle kaarten uit deze set.":"¡Fantástico! Tienes todas las cartas de esta colección.","Alles toevoegen":"Añadir todo","Naam A–Z":"Nombre A–Z","Set & kaartnummer":"Colección y número","Engels":"Inglés","Japans":"Japonés","Koreaans":"Coreano","Vereenvoudigd Chinees":"Chino simplificado","Prijs niet beschikbaar":"Precio no disponible","Geen marktprijs beschikbaar":"No hay precio de mercado disponible","Live camera scant automatisch. Houd één kaart recht in het kader. Je kunt ook een scherpe foto uit je galerij kiezen; meerdere tekstregels worden gecontroleerd voor een betere match.":"La cámara escanea automáticamente. Mantén una carta recta dentro del marco. También puedes elegir una foto nítida de la galería; se comprueban varias líneas de texto para mejorar la coincidencia.","Camera voorbereiden…":"Preparando la cámara…","Camera gepauzeerd. Hervatten…":"Cámara en pausa. Reanudando…","Geen camera gevonden.":"No se encontró ninguna cámara.","Richt de kaart volledig in het kader. Zet licht alleen aan als de foto te donker is.":"Coloca la carta completa dentro del marco. Enciende la luz solo si la imagen está demasiado oscura.","Camera opnieuw voorbereiden…":"Preparando la cámara de nuevo…","Scherpstelling aangepast. Houd de kaart even stil.":"Enfoque ajustado. Mantén la carta quieta un momento.","Tik om scherp te stellen wordt niet ondersteund door deze camera.":"Esta cámara no admite tocar para enfocar.","Zaklamp aan. Richt de kaart in het kader.":"Linterna encendida. Alinea la carta dentro del marco.","Zaklamp uit. Richt de kaart in het kader.":"Linterna apagada. Alinea la carta dentro del marco.","Zaklamp wordt niet ondersteund door deze camera.":"Esta cámara no admite linterna.","Kaart wordt automatisch herkend…":"Reconociendo la carta automáticamente…","Nog geen kaartmatch. Houd de kaart volledig in beeld; de scanner probeert het automatisch opnieuw.":"Aún no hay coincidencias. Mantén toda la carta visible; el escáner volverá a intentarlo automáticamente.","Scannen opnieuw proberen…":"Volviendo a intentar el escaneo…","Camera niet beschikbaar":"Cámara no disponible","OPNIEUW PROBEREN":"REINTENTAR","LICHT UIT":"APAGAR LUZ","LICHT AAN":"ENCENDER LUZ","SCAN NU":"ESCANEAR AHORA","BEKIJK HERKENDE SUGGESTIES":"VER SUGERENCIAS RECONOCIDAS","Setzoekopdracht wissen":"Borrar búsqueda de series","Kaartnummer ":"Número de carta "," van ":" de ","kaartsoorten zichtbaar":"tipos de cartas visibles","uniek • ":"únicas • "," totaal":" en total","soorten geprijsd":"tipos con precio","Bezig…":"Procesando…","Kaart toevoegen aan collectie":"Añadir carta a la colección","Verwijderen uit verlanglijst":"Quitar de la lista de deseos","Spaans":"Español","Duits":"Alemán","Italiaans":"Italiano","Frans":"Francés"},"de":{"SETVOORTGANG":"SET-FORTSCHRITT","Bekijk per uitbreiding hoeveel kaarten je al hebt.":"Sieh, wie viele Karten du aus jeder Erweiterung besitzt.","Zoek een set op naam of code…":"Set nach Name oder Code suchen…","Setvoortgang vernieuwen":"Set-Fortschritt aktualisieren","TOTALE SETVOORTGANG":"GESAMTER SET-FORTSCHRITT","Sets sorteren op":"Sets sortieren nach","Meest compleet":"Am vollständigsten","Meeste ontbrekende kaarten":"Meiste fehlende Karten","sets gevonden":"Sets gefunden","kaarten nog te verzamelen":"Karten noch zu sammeln","TOON MINDER SETS":"WENIGER SETS ANZEIGEN","LAAD SETOVERZICHT":"SETÜBERSICHT LADEN","VERNIEUW SETOVERZICHT":"SETÜBERSICHT AKTUALISIEREN","SNEL NAAR":"SCHNELLZUGRIFF","Live kaartscanner":"Live-Kartenscanner","Herken kaarten met je camera":"Karten mit der Kamera erkennen","Mijn verzameling":"Meine Sammlung","Verlanglijst":"Wunschliste","Beheer en instellingen":"Verwaltung und Einstellungen","Back-ups, catalogus en kaarttaal":"Backups, Katalog und Kartensprache","Herkenningstekst bekijken":"Erkennungstext anzeigen","MOGELIJKE KAARTEN":"MÖGLICHE KARTEN","ZELFSTANDIGE BEELDHERKENNING":"EIGENSTÄNDIGE BILDERKENNUNG","DOWNLOAD CATALOGUS VIA WIFI":"KATALOG ÜBER WLAN HERUNTERLADEN","CATALOGUS LOKAAL BESCHIKBAAR":"KATALOG OFFLINE VERFÜGBAR","BEKENDE CARDMARKET-WAARDE":"BEKANNTER CARDMARKET-WERT","MARKTWAARDES COLLECTIE VERVERSEN":"MARKTWERTE DER SAMMLUNG AKTUALISIEREN","Prijscontrole klaar: {priced} van {total} kaartsoorten hebben een Cardmarket-prijs.":"Preisprüfung abgeschlossen: {priced} von {total} Kartentypen haben einen Cardmarket-Preis.","toegevoegd aan je verzameling":"zu deiner Sammlung hinzugefügt","verwijderd uit je verlanglijst":"von deiner Wunschliste entfernt","toegevoegd aan je verlanglijst":"zu deiner Wunschliste hinzugefügt","Verlanglijst leegmaken?":"Wunschliste leeren?","Weet je zeker dat je alle kaarten uit je verlanglijst wilt verwijderen? Je verzameling blijft behouden.":"Möchtest du wirklich alle Karten von deiner Wunschliste entfernen? Deine Sammlung bleibt erhalten.","ANNULEREN":"ABBRECHEN","LEEGMAKEN":"LEEREN","Je verlanglijst is leeggemaakt.":"Deine Wunschliste wurde geleert.","Kaart verwijderen?":"Karte entfernen?","Wil je deze kaart helemaal uit je collectie verwijderen?":"Möchtest du diese Karte vollständig aus deiner Sammlung entfernen?","VERWIJDEREN":"ENTFERNEN","Back-up als JSON naar je klembord gekopieerd.":"JSON-Backup in die Zwischenablage kopiert.","Collectie en verlanglijst als CSV naar je klembord gekopieerd.":"Sammlung und Wunschliste als CSV in die Zwischenablage kopiert.","Geen CardArena-back-up op het klembord gevonden.":"Kein CardArena-Backup in der Zwischenablage gefunden.","Back-up importeren?":"Backup importieren?","Annuleren":"Abbrechen","Importeren":"Importieren","De ontbrekende kaarten konden niet worden geladen.":"Die fehlenden Karten konnten nicht geladen werden.","Fantastisch! Je hebt alle kaarten uit deze set.":"Großartig! Du besitzt alle Karten aus diesem Set.","Alles toevoegen":"Alle hinzufügen","Naam A–Z":"Name A–Z","Set & kaartnummer":"Set und Kartennummer","Engels":"Englisch","Japans":"Japanisch","Koreaans":"Koreanisch","Vereenvoudigd Chinees":"Vereinfachtes Chinesisch","Prijs niet beschikbaar":"Preis nicht verfügbar","Geen marktprijs beschikbaar":"Kein Marktpreis verfügbar","Live camera scant automatisch. Houd één kaart recht in het kader. Je kunt ook een scherpe foto uit je galerij kiezen; meerdere tekstregels worden gecontroleerd voor een betere match.":"Die Kamera scannt automatisch. Halte eine Karte gerade in den Rahmen. Du kannst auch ein scharfes Galeriefoto auswählen; mehrere Textzeilen werden für einen besseren Treffer geprüft.","Camera voorbereiden…":"Kamera wird vorbereitet…","Camera gepauzeerd. Hervatten…":"Kamera pausiert. Wird fortgesetzt…","Geen camera gevonden.":"Keine Kamera gefunden.","Richt de kaart volledig in het kader. Zet licht alleen aan als de foto te donker is.":"Lege die gesamte Karte in den Rahmen. Schalte das Licht nur ein, wenn das Bild zu dunkel ist.","Camera opnieuw voorbereiden…":"Kamera wird erneut vorbereitet…","Scherpstelling aangepast. Houd de kaart even stil.":"Fokus angepasst. Halte die Karte kurz ruhig.","Tik om scherp te stellen wordt niet ondersteund door deze camera.":"Tippen zum Fokussieren wird von dieser Kamera nicht unterstützt.","Zaklamp aan. Richt de kaart in het kader.":"Taschenlampe an. Richte die Karte im Rahmen aus.","Zaklamp uit. Richt de kaart in het kader.":"Taschenlampe aus. Richte die Karte im Rahmen aus.","Zaklamp wordt niet ondersteund door deze camera.":"Diese Kamera unterstützt keine Taschenlampe.","Kaart wordt automatisch herkend…":"Karte wird automatisch erkannt…","Nog geen kaartmatch. Houd de kaart volledig in beeld; de scanner probeert het automatisch opnieuw.":"Noch kein Kartentreffer. Halte die gesamte Karte im Bild; der Scanner versucht es automatisch erneut.","Scannen opnieuw proberen…":"Scan wird erneut versucht…","Camera niet beschikbaar":"Kamera nicht verfügbar","OPNIEUW PROBEREN":"ERNEUT VERSUCHEN","LICHT UIT":"LICHT AUS","LICHT AAN":"LICHT AN","SCAN NU":"JETZT SCANNEN","BEKIJK HERKENDE SUGGESTIES":"ERKANNTE VORSCHLÄGE ANSEHEN","Setzoekopdracht wissen":"Set-Suche löschen","Kaartnummer ":"Kartennummer "," van ":" von ","kaartsoorten zichtbaar":"Kartentypen sichtbar","uniek • ":"einzigartig • "," totaal":" insgesamt","soorten geprijsd":"Arten mit Preis","Bezig…":"Wird verarbeitet…","Kaart toevoegen aan collectie":"Karte zur Sammlung hinzufügen","Verwijderen uit verlanglijst":"Von Wunschliste entfernen","Spaans":"Spanisch","Duits":"Deutsch","Italiaans":"Italienisch","Frans":"Französisch"},"it":{"SETVOORTGANG":"AVANZAMENTO SET","Bekijk per uitbreiding hoeveel kaarten je al hebt.":"Visualizza quante carte possiedi per ogni espansione.","Zoek een set op naam of code…":"Cerca un set per nome o codice…","Setvoortgang vernieuwen":"Aggiorna avanzamento set","TOTALE SETVOORTGANG":"AVANZAMENTO TOTALE","Sets sorteren op":"Ordina set per","Meest compleet":"Più completo","Meeste ontbrekende kaarten":"Più carte mancanti","sets gevonden":"set trovati","kaarten nog te verzamelen":"carte ancora da collezionare","TOON MINDER SETS":"MOSTRA MENO SET","LAAD SETOVERZICHT":"CARICA PANORAMICA SET","VERNIEUW SETOVERZICHT":"AGGIORNA PANORAMICA","SNEL NAAR":"ACCESSO RAPIDO","Live kaartscanner":"Scanner carte live","Herken kaarten met je camera":"Riconosci le carte con la fotocamera","Mijn verzameling":"La mia collezione","Verlanglijst":"Lista dei desideri","Beheer en instellingen":"Gestione e impostazioni","Back-ups, catalogus en kaarttaal":"Backup, catalogo e lingua delle carte","Herkenningstekst bekijken":"Visualizza testo riconosciuto","MOGELIJKE KAARTEN":"CARTE POSSIBILI","ZELFSTANDIGE BEELDHERKENNING":"RICONOSCIMENTO IMMAGINI AUTONOMO","DOWNLOAD CATALOGUS VIA WIFI":"SCARICA CATALOGO VIA WI-FI","CATALOGUS LOKAAL BESCHIKBAAR":"CATALOGO DISPONIBILE OFFLINE","BEKENDE CARDMARKET-WAARDE":"VALORE NOTO SU CARDMARKET","MARKTWAARDES COLLECTIE VERVERSEN":"AGGIORNA VALORI DI MERCATO","Prijscontrole klaar: {priced} van {total} kaartsoorten hebben een Cardmarket-prijs.":"Controllo prezzi completato: {priced} tipi su {total} hanno un prezzo Cardmarket.","toegevoegd aan je verzameling":"aggiunta alla collezione","verwijderd uit je verlanglijst":"rimossa dalla lista dei desideri","toegevoegd aan je verlanglijst":"aggiunta alla lista dei desideri","Verlanglijst leegmaken?":"Svuotare la lista dei desideri?","Weet je zeker dat je alle kaarten uit je verlanglijst wilt verwijderen? Je verzameling blijft behouden.":"Vuoi rimuovere tutte le carte dalla lista dei desideri? La collezione resterà invariata.","ANNULEREN":"ANNULLA","LEEGMAKEN":"SVUOTA","Je verlanglijst is leeggemaakt.":"La lista dei desideri è stata svuotata.","Kaart verwijderen?":"Rimuovere la carta?","Wil je deze kaart helemaal uit je collectie verwijderen?":"Vuoi rimuovere completamente questa carta dalla collezione?","VERWIJDEREN":"RIMUOVI","Back-up als JSON naar je klembord gekopieerd.":"Backup JSON copiato negli appunti.","Collectie en verlanglijst als CSV naar je klembord gekopieerd.":"Collezione e lista dei desideri copiate negli appunti come CSV.","Geen CardArena-back-up op het klembord gevonden.":"Nessun backup CardArena trovato negli appunti.","Back-up importeren?":"Importare il backup?","Annuleren":"Annulla","Importeren":"Importa","De ontbrekende kaarten konden niet worden geladen.":"Impossibile caricare le carte mancanti.","Fantastisch! Je hebt alle kaarten uit deze set.":"Fantastico! Possiedi tutte le carte di questo set.","Alles toevoegen":"Aggiungi tutto","Naam A–Z":"Nome A–Z","Set & kaartnummer":"Set e numero carta","Engels":"Inglese","Japans":"Giapponese","Koreaans":"Coreano","Vereenvoudigd Chinees":"Cinese semplificato","Prijs niet beschikbaar":"Prezzo non disponibile","Geen marktprijs beschikbaar":"Nessun prezzo di mercato disponibile","Live camera scant automatisch. Houd één kaart recht in het kader. Je kunt ook een scherpe foto uit je galerij kiezen; meerdere tekstregels worden gecontroleerd voor een betere match.":"La fotocamera esegue la scansione automaticamente. Tieni una carta dritta nell'inquadratura. Puoi anche scegliere una foto nitida dalla galleria; vengono controllate più righe di testo per migliorare la corrispondenza.","Camera voorbereiden…":"Preparazione della fotocamera…","Camera gepauzeerd. Hervatten…":"Fotocamera in pausa. Ripresa…","Geen camera gevonden.":"Nessuna fotocamera trovata.","Richt de kaart volledig in het kader. Zet licht alleen aan als de foto te donker is.":"Inquadra tutta la carta. Accendi la luce solo se l'immagine è troppo scura.","Camera opnieuw voorbereiden…":"Nuova preparazione della fotocamera…","Scherpstelling aangepast. Houd de kaart even stil.":"Messa a fuoco regolata. Tieni ferma la carta per un momento.","Tik om scherp te stellen wordt niet ondersteund door deze camera.":"Questa fotocamera non supporta la messa a fuoco al tocco.","Zaklamp aan. Richt de kaart in het kader.":"Torcia accesa. Allinea la carta nella cornice.","Zaklamp uit. Richt de kaart in het kader.":"Torcia spenta. Allinea la carta nella cornice.","Zaklamp wordt niet ondersteund door deze camera.":"Questa fotocamera non supporta la torcia.","Kaart wordt automatisch herkend…":"Riconoscimento automatico della carta…","Nog geen kaartmatch. Houd de kaart volledig in beeld; de scanner probeert het automatisch opnieuw.":"Nessuna corrispondenza. Mantieni tutta la carta nell'inquadratura; lo scanner riproverà automaticamente.","Scannen opnieuw proberen…":"Nuovo tentativo di scansione…","Camera niet beschikbaar":"Fotocamera non disponibile","OPNIEUW PROBEREN":"RIPROVA","LICHT UIT":"LUCE SPENTA","LICHT AAN":"LUCE ACCESA","SCAN NU":"SCANSIONA ORA","BEKIJK HERKENDE SUGGESTIES":"VEDI I SUGGERIMENTI RICONOSCIUTI","Setzoekopdracht wissen":"Cancella ricerca set","Kaartnummer ":"Numero carta "," van ":" di ","kaartsoorten zichtbaar":"tipi di carte visibili","uniek • ":"uniche • "," totaal":" in totale","soorten geprijsd":"tipi con prezzo","Bezig…":"In corso…","Kaart toevoegen aan collectie":"Aggiungi carta alla collezione","Verwijderen uit verlanglijst":"Rimuovi dalla lista dei desideri","Spaans":"Spagnolo","Duits":"Tedesco","Italiaans":"Italiano","Frans":"Francese"},"fr":{"SETVOORTGANG":"PROGRESSION DES SÉRIES","Bekijk per uitbreiding hoeveel kaarten je al hebt.":"Consultez le nombre de cartes possédées pour chaque extension.","Zoek een set op naam of code…":"Rechercher une série par nom ou code…","Setvoortgang vernieuwen":"Actualiser la progression","TOTALE SETVOORTGANG":"PROGRESSION TOTALE","Sets sorteren op":"Trier les séries par","Meest compleet":"La plus complète","Meeste ontbrekende kaarten":"Le plus de cartes manquantes","sets gevonden":"séries trouvées","kaarten nog te verzamelen":"cartes restantes à collectionner","TOON MINDER SETS":"AFFICHER MOINS DE SÉRIES","LAAD SETOVERZICHT":"CHARGER L’APERÇU DES SÉRIES","VERNIEUW SETOVERZICHT":"ACTUALISER L’APERÇU","SNEL NAAR":"ACCÈS RAPIDE","Live kaartscanner":"Scanner de cartes en direct","Herken kaarten met je camera":"Reconnaître les cartes avec l’appareil photo","Mijn verzameling":"Ma collection","Verlanglijst":"Liste de souhaits","Beheer en instellingen":"Gestion et paramètres","Back-ups, catalogus en kaarttaal":"Sauvegardes, catalogue et langue des cartes","Herkenningstekst bekijken":"Voir le texte reconnu","MOGELIJKE KAARTEN":"CARTES POSSIBLES","ZELFSTANDIGE BEELDHERKENNING":"RECONNAISSANCE D’IMAGE AUTONOME","DOWNLOAD CATALOGUS VIA WIFI":"TÉLÉCHARGER LE CATALOGUE EN WI-FI","CATALOGUS LOKAAL BESCHIKBAAR":"CATALOGUE DISPONIBLE HORS LIGNE","BEKENDE CARDMARKET-WAARDE":"VALEUR CONNUE SUR CARDMARKET","MARKTWAARDES COLLECTIE VERVERSEN":"ACTUALISER LES VALEURS DE LA COLLECTION","Prijscontrole klaar: {priced} van {total} kaartsoorten hebben een Cardmarket-prijs.":"Vérification des prix terminée : {priced} types sur {total} ont un prix Cardmarket.","toegevoegd aan je verzameling":"ajoutée à votre collection","verwijderd uit je verlanglijst":"retirée de votre liste de souhaits","toegevoegd aan je verlanglijst":"ajoutée à votre liste de souhaits","Verlanglijst leegmaken?":"Vider la liste de souhaits ?","Weet je zeker dat je alle kaarten uit je verlanglijst wilt verwijderen? Je verzameling blijft behouden.":"Voulez-vous vraiment supprimer toutes les cartes de votre liste ? Votre collection sera conservée.","ANNULEREN":"ANNULER","LEEGMAKEN":"VIDER","Je verlanglijst is leeggemaakt.":"Votre liste de souhaits a été vidée.","Kaart verwijderen?":"Supprimer la carte ?","Wil je deze kaart helemaal uit je collectie verwijderen?":"Voulez-vous supprimer complètement cette carte de votre collection ?","VERWIJDEREN":"SUPPRIMER","Back-up als JSON naar je klembord gekopieerd.":"Sauvegarde JSON copiée dans le presse-papiers.","Collectie en verlanglijst als CSV naar je klembord gekopieerd.":"Collection et liste de souhaits copiées dans le presse-papiers au format CSV.","Geen CardArena-back-up op het klembord gevonden.":"Aucune sauvegarde CardArena trouvée dans le presse-papiers.","Back-up importeren?":"Importer la sauvegarde ?","Annuleren":"Annuler","Importeren":"Importer","De ontbrekende kaarten konden niet worden geladen.":"Impossible de charger les cartes manquantes.","Fantastisch! Je hebt alle kaarten uit deze set.":"Fantastique ! Vous possédez toutes les cartes de cette série.","Alles toevoegen":"Tout ajouter","Naam A–Z":"Nom A–Z","Set & kaartnummer":"Série et numéro de carte","Engels":"Anglais","Japans":"Japonais","Koreaans":"Coréen","Vereenvoudigd Chinees":"Chinois simplifié","Prijs niet beschikbaar":"Prix indisponible","Geen marktprijs beschikbaar":"Aucun prix de marché disponible","Live camera scant automatisch. Houd één kaart recht in het kader. Je kunt ook een scherpe foto uit je galerij kiezen; meerdere tekstregels worden gecontroleerd voor een betere match.":"La caméra scanne automatiquement. Tenez une seule carte bien droite dans le cadre. Vous pouvez aussi choisir une photo nette de la galerie ; plusieurs lignes de texte sont vérifiées pour améliorer la correspondance.","Camera voorbereiden…":"Préparation de l'appareil photo…","Camera gepauzeerd. Hervatten…":"Appareil photo en pause. Reprise…","Geen camera gevonden.":"Aucun appareil photo détecté.","Richt de kaart volledig in het kader. Zet licht alleen aan als de foto te donker is.":"Placez toute la carte dans le cadre. N'allumez la lumière que si l'image est trop sombre.","Camera opnieuw voorbereiden…":"Nouvelle préparation de l'appareil photo…","Scherpstelling aangepast. Houd de kaart even stil.":"Mise au point ajustée. Gardez la carte immobile un instant.","Tik om scherp te stellen wordt niet ondersteund door deze camera.":"Cette caméra ne prend pas en charge la mise au point par toucher.","Zaklamp aan. Richt de kaart in het kader.":"Lampe allumée. Alignez la carte dans le cadre.","Zaklamp uit. Richt de kaart in het kader.":"Lampe éteinte. Alignez la carte dans le cadre.","Zaklamp wordt niet ondersteund door deze camera.":"Cette caméra ne prend pas en charge la lampe.","Kaart wordt automatisch herkend…":"Reconnaissance automatique de la carte…","Nog geen kaartmatch. Houd de kaart volledig in beeld; de scanner probeert het automatisch opnieuw.":"Aucune correspondance pour le moment. Gardez toute la carte visible ; le scanner réessaiera automatiquement.","Scannen opnieuw proberen…":"Nouvelle tentative de scan…","Camera niet beschikbaar":"Appareil photo indisponible","OPNIEUW PROBEREN":"RÉESSAYER","LICHT UIT":"ÉTEINDRE LA LUMIÈRE","LICHT AAN":"ALLUMER LA LUMIÈRE","SCAN NU":"SCANNER MAINTENANT","BEKIJK HERKENDE SUGGESTIES":"VOIR LES SUGGESTIONS RECONNUES","Setzoekopdracht wissen":"Effacer la recherche de séries","Kaartnummer ":"Numéro de carte "," van ":" sur ","kaartsoorten zichtbaar":"types de cartes visibles","uniek • ":"uniques • "," totaal":" au total","soorten geprijsd":"types avec prix","Bezig…":"En cours…","Kaart toevoegen aan collectie":"Ajouter la carte à la collection","Verwijderen uit verlanglijst":"Retirer de la liste de souhaits","Spaans":"Espagnol","Duits":"Allemand","Italiaans":"Italien","Frans":"Français"}};

class CollectorLanguage {
  const CollectorLanguage(this.code, this.label, this.nativeLabel);
  final String code, label, nativeLabel;
}
const collectorLanguages = <CollectorLanguage>[
  CollectorLanguage('en', 'Engels', 'English'),
  CollectorLanguage('ja', 'Japans', '日本語'),
  CollectorLanguage('ko', 'Koreaans', '한국어'),
  CollectorLanguage('zh-cn', 'Vereenvoudigd Chinees', '简体中文'),
  CollectorLanguage('es', 'Spaans', 'Español'),
  CollectorLanguage('de', 'Duits', 'Deutsch'),
  CollectorLanguage('it', 'Italiaans', 'Italiano'),
  CollectorLanguage('fr', 'Frans', 'Français'),
];


/// Crops the centered camera guide to a trading-card shape and enlarges it
/// before OCR. This removes much of the tabletop/background and gives small
/// card titles more pixels, while leaving the original photo untouched.
img.Image cropCardImageForOcr(img.Image source, {int targetWidth = 1200}) {
  final oriented = img.bakeOrientation(source);
  const cardRatio = 0.714;
  final sourceRatio = oriented.width / oriented.height;
  late final img.Image crop;
  if (sourceRatio > cardRatio) {
    final width = (oriented.height * cardRatio).round().clamp(1, oriented.width);
    crop = img.copyCrop(
      oriented,
      x: (oriented.width - width) ~/ 2,
      y: 0,
      width: width,
      height: oriented.height,
    );
  } else {
    final height = (oriented.width / cardRatio).round().clamp(1, oriented.height);
    crop = img.copyCrop(
      oriented,
      x: 0,
      y: (oriented.height - height) ~/ 2,
      width: oriented.width,
      height: height,
    );
  }
  final safeWidth = targetWidth.clamp(320, 2400);
  return img.copyResize(
    crop,
    width: safeWidth,
    height: (safeWidth / cardRatio).round(),
    interpolation: img.Interpolation.cubic,
  );
}

/// Isolates the top title band of a card. Card names are printed near the top;
/// reading this region separately reduces interference from rules text and
/// small metadata elsewhere on the card.
img.Image cropCardTitleForOcr(
  img.Image source, {
  int targetWidth = 1600,
  double titleRegion = 0.34,
}) {
  final oriented = img.bakeOrientation(source);
  const cardRatio = 0.714;
  final sourceRatio = oriented.width / oriented.height;
  late final img.Image cardCrop;
  if (sourceRatio > cardRatio) {
    final width = (oriented.height * cardRatio).round().clamp(1, oriented.width);
    cardCrop = img.copyCrop(
      oriented,
      x: (oriented.width - width) ~/ 2,
      y: 0,
      width: width,
      height: oriented.height,
    );
  } else {
    final height = (oriented.width / cardRatio).round().clamp(1, oriented.height);
    cardCrop = img.copyCrop(
      oriented,
      x: 0,
      y: (oriented.height - height) ~/ 2,
      width: oriented.width,
      height: height,
    );
  }
  final safeRegion = titleRegion.clamp(0.18, 0.55);
  final titleHeight = (cardCrop.height * safeRegion).round().clamp(1, cardCrop.height);
  final titleCrop = img.copyCrop(
    cardCrop,
    x: 0,
    y: 0,
    width: cardCrop.width,
    height: titleHeight,
  );
  final safeWidth = targetWidth.clamp(320, 2400);
  return img.copyResize(
    titleCrop,
    width: safeWidth,
    height: (titleCrop.height * safeWidth / titleCrop.width).round().clamp(1, 2400),
    interpolation: img.Interpolation.cubic,
  );
}

/// Picks a plausible card-title line from OCR output.
/// Card names are normally near the top; long rules text is avoided.
List<String> extractCardSearchCandidates(String recognizedText) {
  const ignored = {
    'pokemon', 'pokémon', 'basic', 'stage 1', 'stage 2', 'hp', 'weakness',
    'resistance', 'retreat', 'illustrator', 'rule', 'ability', 'attack',
    'trainer', 'supporter', 'item', 'stadium', 'energy', 'evolves from',
  };
  final seen = <String>{};
  final lines = recognizedText
      .split(RegExp(r'[\r\n]+'))
      .map((line) => line.replaceAll(RegExp(r'\s+'), ' ').trim())
      .where((line) => line.length >= 2 && line.length <= 32)
      .where((line) => RegExp(r'[A-Za-z\u00C0-\u024F\u3040-\u30FF\u3400-\u9FFF\uAC00-\uD7AF]').hasMatch(line))
      .where((line) => !RegExp(r'[.!?。！？]').hasMatch(line))
      .where((line) => !RegExp(r'^\d+[\s/.-]*\d*$').hasMatch(line))
      .where((line) => !RegExp(r'^(?:hp\s*)?\d{1,4}\s*(?:hp)?$').hasMatch(line.toLowerCase()))
      .where((line) => !ignored.contains(line.toLowerCase()))
      .where((line) => seen.add(line.toLowerCase()))
      .toList();
  return lines.take(8).toList();
}

/// Returns a normalized edit-distance similarity from 0.0 to 1.0.
double _ocrNameSimilarity(String left, String right) {
  final a = left.runes.toList();
  final b = right.runes.toList();
  if (a.isEmpty || b.isEmpty) return 0;
  if (a.length < b.length) return _ocrNameSimilarity(right, left);
  var previous = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final current = List<int>.filled(b.length + 1, 0);
    current[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      current[j] = [
        current[j - 1] + 1,
        previous[j] + 1,
        previous[j - 1] + cost,
      ].reduce((x, y) => x < y ? x : y);
    }
    previous = current;
  }
  final length = a.length > b.length ? a.length : b.length;
  return 1 - previous[b.length] / length;
}

/// Scores catalog names against OCR lines. Small OCR spelling errors are
/// tolerated, while short fragments are prevented from matching everything.
/// A live scan should stop only for a near-certain title match. Partial OCR
/// fragments remain visible as suggestions but must not end the camera scan.
bool isConfidentScannerMatch(int score) => score >= 90;

int scoreCardNameMatch(String cardName, List<String> ocrCandidates) {
  String normalize(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9\u00C0-\u024F\u3040-\u30FF\u3400-\u9FFF\uAC00-\uD7AF]'), '');
  final name = normalize(cardName);
  if (name.isEmpty) return 0;
  var best = 0;
  for (final candidate in ocrCandidates) {
    final text = normalize(candidate);
    if (text.isEmpty) continue;
    if (text == name) {
      best = 100;
    } else if (text.length >= 4 &&
        (text.contains(name) || name.contains(text))) {
      final shorterLength = text.length < name.length ? text.length : name.length;
      final longerLength = text.length > name.length ? text.length : name.length;
      if (shorterLength * 5 >= longerLength * 3 && best < 70) best = 70;
    } else {
      final similarity = _ocrNameSimilarity(name, text);
      if (name.runes.length >= 5 && text.runes.length >= 5 && similarity >= 0.78) {
        // Scale near-exact OCR matches to the same 0–100 confidence range as
        // exact matches, so a single misread character can still auto-confirm.
        final score = (similarity * 100).round();
        if (score > best) best = score;
      }
      final nameParts = cardName.toLowerCase().split(RegExp(r'\s+')).where((part) => part.length > 2);
      final hits = nameParts.where((part) => candidate.toLowerCase().contains(part)).length;
      final tokenScore = nameParts.isEmpty ? 0 : (hits * 50 ~/ nameParts.length);
      if (tokenScore > best) best = tokenScore;
    }
  }
  return best;
}

String extractCardSearchCandidate(String recognizedText) {
  final candidates = extractCardSearchCandidates(recognizedText);
  return candidates.isEmpty ? '' : candidates.first;
}

class CollectorCard {
  const CollectorCard({required this.id, required this.name, required this.language,
    required this.localId, required this.image, this.quantity = 1});
  final String id, name, language, localId;
  final String? image;
  final int quantity;
  CollectorCard copyWith({int? quantity}) => CollectorCard(id: id, name: name,
    language: language, localId: localId, image: image, quantity: quantity ?? this.quantity);
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'language': language,
    'localId': localId, 'image': image, 'quantity': quantity};
  factory CollectorCard.fromJson(Map<String, dynamic> j) => CollectorCard(
    id: j['id'] as String, name: j['name'] as String, language: j['language'] as String,
    localId: j['localId'] as String? ?? '', image: j['image'] as String?,
    quantity: j['quantity'] as int? ?? 1);
}

/// Restores saved collection entries defensively and merges duplicate card keys.
/// Older or partially corrupted preference entries are skipped independently.
List<CollectorCard> restoreCollectorCards(List<String> savedEntries) {
  final restored = <CollectorCard>[];
  final positions = <String, int>{};
  for (final raw in savedEntries) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) continue;
      final card = CollectorCard.fromJson(decoded);
      if (card.id.isEmpty || card.name.isEmpty || card.language.isEmpty ||
          card.quantity < 1) continue;
      final key = '${card.language}:${card.id}';
      final existingIndex = positions[key];
      if (existingIndex == null) {
        positions[key] = restored.length;
        restored.add(card);
      } else {
        final existing = restored[existingIndex];
        restored[existingIndex] = existing.copyWith(
          quantity: existing.quantity + card.quantity,
        );
      }
    } catch (_) {
      // Ignore one damaged entry without losing the rest of the collection.
    }
  }
  return restored;
}

/// Filters the saved collection by card name, set/card id, or language.
List<CollectorCard> filterCollectorCards(
  List<CollectorCard> cards,
  String query,
) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return List<CollectorCard>.of(cards);
  return cards.where((card) =>
    card.name.toLowerCase().contains(needle) ||
    card.id.toLowerCase().contains(needle) ||
    card.localId.toLowerCase().contains(needle) ||
    card.language.toLowerCase().contains(needle)
  ).toList();
}

/// Sorts a filtered collection without changing the saved collection order.
List<CollectorCard> sortCollectorCards(
  List<CollectorCard> cards,
  String sort,
) {
  final sorted = List<CollectorCard>.of(cards);
  if (sort == 'name') {
    sorted.sort((a, b) {
      final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      return byName != 0 ? byName : a.language.compareTo(b.language);
    });
  } else if (sort == 'quantity') {
    sorted.sort((a, b) {
      final byQuantity = b.quantity.compareTo(a.quantity);
      return byQuantity != 0
          ? byQuantity
          : a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
  } else if (sort == 'set') {
    String setId(CollectorCard card) {
      final separator = card.id.lastIndexOf('-');
      return separator > 0 ? card.id.substring(0, separator) : card.id;
    }

    sorted.sort((a, b) {
      final bySet = setId(a).toLowerCase().compareTo(setId(b).toLowerCase());
      if (bySet != 0) return bySet;
      final aNumber = int.tryParse(a.localId);
      final bNumber = int.tryParse(b.localId);
      if (aNumber != null && bNumber != null) {
        final byNumber = aNumber.compareTo(bNumber);
        if (byNumber != 0) return byNumber;
      } else {
        final byNumber = a.localId.toLowerCase().compareTo(b.localId.toLowerCase());
        if (byNumber != 0) return byNumber;
      }
      return a.language.compareTo(b.language);
    });
  }
  // The default order is newest first, matching the collection's insert order.
  return sorted;
}

class CollectorScreen extends StatefulWidget {
  const CollectorScreen({super.key});
  @override
  State<CollectorScreen> createState() => _CollectorScreenState();
}

class _CollectorScreenState extends State<CollectorScreen> {
  final _search = TextEditingController();
  final _collectionSearch = TextEditingController();
  final _wishlistSearch = TextEditingController();
  final _picker = ImagePicker();
  final List<CollectorCard> _collection = [];
  final List<CollectorCard> _wishlist = [];
  String _collectionQuery = '';
  String _collectionSort = 'recent';
  String _wishlistQuery = '';
  String _wishlistSort = 'recent';
  String _wishlistLanguageFilter = 'all';
  String _collectionLanguageFilter = 'all';
  List<CollectorCard> _results = [];
  String _language = 'en'; // language of card data/search
  String _uiLanguage = 'nl'; // language of the app interface
  String? _message, _ocrText;

  static const _uiLanguages = <String, String>{
    'nl': 'Nederlands', 'en': 'English', 'ja': '日本語',
    'ko': '한국어', 'zh-cn': '简体中文', 'es': 'Español',
    'de': 'Deutsch', 'it': 'Italiano', 'fr': 'Français',
  };

  String _t(String key) => _screenTranslations[_uiLanguage]?[key] ??
      _appTranslations[_uiLanguage]?[key] ?? _screenTranslations['en']?[key] ??
      _appTranslations['en']?[key] ?? key;

  Future<void> _setUiLanguage(String code) async {
    setState(() => _uiLanguage = code);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cardarena_ui_language_v1', code);
  }
  File? _photo;
  bool _busy = false;
  final Map<String, String> _prices = {};
  final Map<String, num> _cardmarketPrices = {};
  final Map<String, DateTime> _priceUpdatedAt = {};
  final Set<String> _priceLoading = {};
  bool _collectionPricesBusy = false;
  int _collectionPriceProgress = 0;
  int _collectionPriceTotal = 0;
  final _visualCatalog = LocalCardCatalog.instance;
  bool _catalogBusy = false;
  double _catalogProgress = 0;
  int _catalogCount = 0;
  String? _catalogStatus;
  List<CollectorSetProgress> _setProgress = [];
  List<dynamic> _rawSets = [];
  bool _setsBusy = false;
  String? _setsLanguage;
  String? _setsMessage;
  String _setProgressSort = 'completion';
  String _setProgressQuery = '';
  bool _showAllSetProgress = false;

  @override
  void initState() { super.initState(); _load(); _loadVisualCatalog(); }
  @override
  void dispose() { _search.dispose(); _collectionSearch.dispose(); _wishlistSearch.dispose(); super.dispose(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _uiLanguage = _uiLanguages.containsKey(prefs.getString('cardarena_ui_language_v1'))
        ? prefs.getString('cardarena_ui_language_v1')! : 'nl';
    final saved = prefs.getStringList(_key) ?? [];
    final restored = restoreCollectorCards(saved);
    final cachedPrices = prefs.getString(_priceCacheKey);
    Map<String, String> restoredPriceLabels = {};
    Map<String, num> restoredCardmarketPrices = {};
    Map<String, DateTime> restoredPriceUpdatedAt = {};
    if (cachedPrices != null) {
      try {
        final decoded = jsonDecode(cachedPrices);
        if (decoded is Map<String, dynamic>) {
          final labels = decoded['labels'];
          final values = decoded['cardmarket'];
          final updated = decoded['updatedAt'];
          if (labels is Map) {
            restoredPriceLabels = labels.map((key, value) =>
              MapEntry(key.toString(), value.toString()));
          }
          if (values is Map) {
            restoredCardmarketPrices = values.entries.where((entry) =>
              entry.value is num).fold<Map<String, num>>({}, (result, entry) {
                result[entry.key.toString()] = entry.value as num;
                return result;
              });
          }
          if (updated is Map) {
            restoredPriceUpdatedAt = updated.entries.where((entry) => entry.value is String)
                .fold<Map<String, DateTime>>({}, (result, entry) {
                  final parsed = DateTime.tryParse(entry.value as String);
                  if (parsed != null) result[entry.key.toString()] = parsed;
                  return result;
                });
          }
        }
      } catch (_) {
        // Ignore a damaged price cache; collection data remains unaffected.
      }
    }
    final restoredWishlist = filterWishlistAgainstCollection(
      restored.map((card) => card.toJson()).toList(),
      restoreCollectorCards(prefs.getStringList(_wishlistKey) ?? [])
          .map((card) => card.toJson())
          .toList(),
    ).map(CollectorCard.fromJson).toList();
    if (!mounted) return;
    setState(() {
      _collection.addAll(restored);
      _wishlist.addAll(restoredWishlist);
      _prices.addAll(restoredPriceLabels);
      _cardmarketPrices.addAll(restoredCardmarketPrices);
      _priceUpdatedAt.addAll(restoredPriceUpdatedAt);
    });
    // Automatically fill missing market values for cards already in the collection.
    unawaited(Future.wait(restored.map((card) => _loadPrice(card))));
  }
  Future<void> _savePriceCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_priceCacheKey, jsonEncode({
      'labels': _prices,
      'cardmarket': _cardmarketPrices,
      'updatedAt': _priceUpdatedAt.map((key, value) => MapEntry(key, value.toIso8601String())),
    }));
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _collection.map((c) => jsonEncode(c.toJson())).toList());
  }

  Future<void> _loadSetProgress() async {
    if (_setsBusy) return;
    setState(() {
      _setsBusy = true;
      _setsMessage = null;
    });
    try {
      final uri = Uri.https('api.tcgdex.net', '/v2/$_language/sets');
      final response = await http.get(uri).timeout(const Duration(seconds: 25));
      if (response.statusCode != 200) {
        throw Exception('Setdatabase: HTTP ${response.statusCode}');
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! List) throw const FormatException('Ongeldige setdatabase.');
      final progress = buildCollectorSetProgress(
        decoded,
        _collection.map((card) => card.toJson()).toList(),
        language: _language,
      );
      if (!mounted) return;
      setState(() {
        _rawSets = List<dynamic>.from(decoded);
        _setProgress = progress;
        _setsLanguage = _language;
        _setsMessage = progress.isEmpty
            ? 'Geen sets gevonden voor deze taal.'
            : '${progress.length} sets geladen. Voortgang wordt automatisch bijgewerkt.';
      });
    } catch (error) {
      if (mounted) setState(() => _setsMessage = 'Setoverzicht laden mislukt: $error');
    } finally {
      if (mounted) setState(() => _setsBusy = false);
    }
  }

  Future<void> _loadVisualCatalog() async {
    await _visualCatalog.load();
    if (!mounted) return;
    setState(() => _catalogCount = _visualCatalog.cardCount);
  }

  Future<void> _downloadVisualCatalog() async {
    if (_catalogBusy) return;
    setState(() {
      _catalogBusy = true;
      _catalogProgress = 0;
      _catalogStatus = 'Wifi controleren…';
    });
    try {
      final count = await _visualCatalog.downloadCatalog(
        onProgress: (value) {
          if (mounted) setState(() => _catalogProgress = value);
        },
        onStatus: (value) {
          if (mounted) setState(() => _catalogStatus = value);
        },
      );
      if (!mounted) return;
      setState(() {
        _catalogCount = count;
        _catalogStatus = 'Klaar: $count kaarten lokaal beschikbaar.';
      });
    } catch (error) {
      if (mounted) setState(() => _catalogStatus = error.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) setState(() => _catalogBusy = false);
    }
  }

  Future<void> _searchCards([String? value]) async {
    final query = (value ?? _search.text).trim();
    if (query.isEmpty) { setState(() => _message = 'Vul een kaartnaam in of scan een kaart.'); return; }
    setState(() { _busy = true; _message = null; });
    try {
      final uri = Uri.https('api.tcgdex.net', '/v2/' + _language + '/cards', {'name': query});
      final response = await http.get(uri).timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) throw Exception('Kaartdatabase: HTTP ' + response.statusCode.toString());
      final data = jsonDecode(response.body) as List<dynamic>;
      final cards = data.take(40).map((raw) {
        final item = raw as Map<String, dynamic>;
        final base = item['image'] as String?;
        return CollectorCard(id: item['id'] as String, name: item['name'] as String? ?? 'Onbekend',
          language: _language, localId: item['localId']?.toString() ?? '',
          image: base == null ? null : base + '/low.webp');
      }).toList();
      if (!mounted) return;
      setState(() { _results = cards; _busy = false;
        _message = cards.isEmpty ? 'Geen kaarten gevonden. Probeer een andere schrijfwijze.'
          : 'Controleer de kaartafbeelding en voeg de juiste druk toe.'; });
      if (cards.isNotEmpty) {
        unawaited(Future.wait(cards.take(12).map(_loadPrice)));
      }
    } catch (error) {
      if (!mounted) return;
      setState(() { _busy = false; _message = 'Zoeken mislukt: ' + error.toString(); });
    }
  }

  Future<void> _scan(ImageSource source) async {
    if (source == ImageSource.camera) {
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => LiveCardCameraScreen(onFrame: _processScanPath, translate: _t),
      ));
      return;
    }
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 100, maxWidth: 3000);
      if (picked == null || !mounted) return;
      await _processScanPath(picked.path);
    } catch (error) {
      if (!mounted) return;
      debugPrint('CardArena scan failed: $error');
      setState(() { _busy = false; _message = 'Scannen is niet gelukt. Probeer een scherpere foto of kies een andere taal. Je collectie is niet aangepast.'; });
    }
  }

  Future<List<String>> _identifyWithCardSight(String path) async {
    try {
      final client = Supabase.instance.client;
      var session = client.auth.currentSession;
      if (session == null) {
        final auth = await client.auth.signInAnonymously();
        session = auth.session;
      }
      if (session == null) {
        debugPrint('CardSight skipped: no authenticated Supabase session');
        return [];
      }

      // Keep mobile uploads compact while retaining enough detail for card text.
      final source = img.decodeImage(await File(path).readAsBytes());
      if (source == null) return [];
      final resized = source.width > 2000 || source.height > 2000
          ? img.copyResize(
              source,
              width: source.width >= source.height ? 2000 : null,
              height: source.height > source.width ? 2000 : null,
              interpolation: img.Interpolation.average,
            )
          : source;
      final bytes = img.encodeJpg(resized, quality: 90);
      final uri = Uri.parse('https://xnxpzaaccasemqiytlih.supabase.co/functions/v1/identify-card');
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer ${session.accessToken}',
          'apikey': 'sb_publishable_pjq_DrRTVYnX0SKsZ22r3A_V_w0Hcwa',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'imageBase64': base64Encode(bytes),
          'filename': 'cardarena-scan.jpg',
        }),
      ).timeout(const Duration(seconds: 35));
      if (response.statusCode != 200) {
        debugPrint('CardSight request failed: HTTP ${response.statusCode} ${response.body}');
        return [];
      }
      final payload = jsonDecode(response.body);
      if (payload is! Map || payload['success'] != true) return [];
      final detections = payload['detections'];
      if (detections is! List) return [];
      final names = <String>[];
      for (final detection in detections) {
        if (detection is! Map || detection['card'] is! Map) continue;
        final card = detection['card'] as Map;
        final name = card['name']?.toString().trim() ?? '';
        if (name.isNotEmpty && !names.contains(name)) names.add(name);
        final number = card['number']?.toString().trim() ?? '';
        if (name.isNotEmpty && number.isNotEmpty) names.add('$name $number');
      }
      debugPrint('CardSight identified ${names.length} search terms');
      return names;
    } catch (error) {
      // CardSight is an additional recognition signal; local OCR remains usable.
      debugPrint('CardSight unavailable: $error');
      return [];
    }
  }

  Future<bool> _processScanPath(String path) async {
    if (!mounted) return false;
    Directory? ocrTempDirectory;
    String? titleOcrPath;
    setState(() {
      _busy = true;
      _photo = File(path);
      _message = 'Kaart wordt met AI en tekstherkenning geanalyseerd…';
      _results = [];
    });
    try {
      // OCR the card-shaped center crop at a larger resolution. Keep visual
      // matching on the untouched original photo because it uses its own
      // multi-scale crop and orientation search.
      var ocrPath = path;
      try {
        final sourceImage = img.decodeImage(await File(path).readAsBytes());
        if (sourceImage != null) {
          final ocrImage = cropCardImageForOcr(sourceImage);
          ocrTempDirectory = await Directory.systemTemp.createTemp('cardarena_ocr_');
          final ocrFile = File('${ocrTempDirectory.path}/card-ocr.jpg');
          await ocrFile.writeAsBytes(img.encodeJpg(ocrImage, quality: 92), flush: true);
          ocrPath = ocrFile.path;
          final titleImage = cropCardTitleForOcr(sourceImage);
          final titleFile = File('${ocrTempDirectory.path}/card-title-ocr.jpg');
          await titleFile.writeAsBytes(img.encodeJpg(titleImage, quality: 94), flush: true);
          titleOcrPath = titleFile.path;
        }
      } catch (_) {
        // If preprocessing fails, retain the original image as a safe fallback.
      }

      // Start with the script matching the selected card language. Most scans
      // need only one OCR pass; try the remaining scripts only when it finds
      // no plausible title candidates. This avoids four expensive OCR passes
      // for every camera frame while retaining multilingual fallback.
      final preferredScript = switch (_language) {
        'ja' => TextRecognitionScript.japanese,
        'ko' => TextRecognitionScript.korean,
        'zh-cn' => TextRecognitionScript.chinese,
        _ => TextRecognitionScript.latin,
      };
      final scripts = <TextRecognitionScript>[
        preferredScript,
        if (preferredScript != TextRecognitionScript.latin) TextRecognitionScript.latin,
        if (preferredScript != TextRecognitionScript.japanese) TextRecognitionScript.japanese,
        if (preferredScript != TextRecognitionScript.korean) TextRecognitionScript.korean,
        if (preferredScript != TextRecognitionScript.chinese) TextRecognitionScript.chinese,
      ];
      final allLines = <String>[];
      final textBlocks = <String>[];
      // Read the title band first, then the full card. This is more reliable
      // than asking OCR to choose a name from the card's small rules text.
      final ocrPaths = <String>[
        if (titleOcrPath != null) titleOcrPath,
        ocrPath,
      ];
      scriptLoop:
      for (final script in scripts) {
        for (final imagePath in ocrPaths) {
          TextRecognizer? recognizer;
          try {
            // Keep construction, native processing and disposal inside the same
            // guarded block. Some Android/Play-services combinations can throw a
            // PlatformException while a recognizer is being initialized or closed.
            recognizer = TextRecognizer(script: script);
            final result = await recognizer.processImage(InputImage.fromFilePath(imagePath));
            if (result.text.trim().isNotEmpty) {
              textBlocks.add(result.text);
              final extracted = extractCardSearchCandidates(result.text);
              allLines.addAll(extracted);
              // Stop once we have enough candidate lines; otherwise try the
              // other crop and script before declaring the scan unsuccessful.
              if (allLines.toSet().length >= 3) break scriptLoop;
            }
          } catch (error) {
            // A language model may be unavailable on this device. Continue with
            // the remaining scripts instead of aborting the complete card scan.
            debugPrint('CardArena OCR failed for script: $error');
          } finally {
            try {
              await recognizer?.close();
            } catch (error) {
              // Native recognizer cleanup must never turn a valid scan into a crash.
              debugPrint('CardArena OCR cleanup failed: $error');
            }
          }
        }
      }

      _ocrText = textBlocks.join('\n\n--- volgende taalherkenning ---\n\n');
      final candidates = allLines.toSet().toList();
      final aiCandidates = await _identifyWithCardSight(path);
      for (final candidate in aiCandidates.reversed) {
        if (!candidates.contains(candidate)) candidates.insert(0, candidate);
      }
      // Compare the tightly cropped, orientation-corrected card image first.
      // The raw camera frame often contains the table and background; hashing
      // that full frame against isolated catalog artwork weakens every match.
      var visualMatches = await _visualCatalog.findMatches(ocrPath, limit: 30);
      if (visualMatches.isEmpty && ocrPath != path) {
        // Retain a fallback for photos where the card is not centered.
        visualMatches = await _visualCatalog.findMatches(path, limit: 30);
      }
      if (!mounted) return false;

      if (candidates.isEmpty) {
        final confident = isConfidentVisualMatch(visualMatches)
            ? visualMatches.where((match) => match.distance <= 14).toList()
            : <LocalCardMatch>[];
        final matchesToShow = confident.isNotEmpty ? confident : visualMatches.take(10).toList();
        final visualCards = matchesToShow.map((match) => CollectorCard(
          id: match.id, name: match.name, language: match.language,
          localId: match.localId, image: match.image,
        )).toList();
        setState(() {
          _results = visualCards;
          _busy = false;
          _message = confident.isNotEmpty
              ? 'Lokale beeldherkenning heeft mogelijke kaarten gevonden. Controleer de afbeelding en het kaartnummer.'
              : visualMatches.isNotEmpty
                  ? 'Beeldherkenning heeft enkele visuele overeenkomsten gevonden, maar is niet zeker. Controleer de kaart handmatig.'
                  : 'Geen tekst of lokale beeldmatch gevonden. Probeer een scherpere foto.';
        });
        unawaited(Future.wait(visualCards.take(12).map(_loadPrice)));
        return confident.isNotEmpty;
      }

      _search.text = candidates.first;
      final foundByOcr = await _searchAcrossAllLanguages(candidates);
      if (!mounted) return false;
      final visualCards = visualMatches.take(15).map((match) => CollectorCard(
        id: match.id, name: match.name, language: match.language,
        localId: match.localId, image: match.image,
      )).toList();
      final merged = <String, CollectorCard>{};
      for (final card in visualCards) {
        merged['${card.language}:${card.id}'] = card;
      }
      for (final card in _results) {
        merged['${card.language}:${card.id}'] = card;
      }
      final combined = merged.values.toList()
        ..sort((a, b) {
          final aOcr = scoreCardNameMatch(a.name, candidates);
          final bOcr = scoreCardNameMatch(b.name, candidates);
          if (aOcr != bOcr) return bOcr.compareTo(aOcr);
          final aVisual = visualMatches.indexWhere((m) => m.id == a.id && m.language == a.language);
          final bVisual = visualMatches.indexWhere((m) => m.id == b.id && m.language == b.language);
          return aVisual.compareTo(bVisual);
        });
      setState(() {
        _results = combined.take(60).toList();
        _busy = false;
        _message = foundByOcr || visualMatches.isNotEmpty
            ? 'OCR en lokale beeldvergelijking zijn gecombineerd. Controleer kaart, set en kaartnummer voordat je toevoegt.'
            : 'Geen match gevonden. Je kunt de kaartnaam handmatig invoeren.';
      });
      unawaited(Future.wait(combined.take(12).map(_loadPrice)));
      return foundByOcr || isConfidentVisualMatch(visualMatches);
    } catch (error) {
      if (!mounted) return false;
      setState(() { _busy = false; _message = 'Scannen mislukt: ' + error.toString(); });
      return false;
    } finally {
      try {
        await ocrTempDirectory?.delete(recursive: true);
      } catch (_) {
        // Temporary OCR files are best-effort cleanup only.
      }
    }
  }

  Future<bool> _searchAcrossAllLanguages(List<String> candidates) async {
    final unique = <String>{};
    final cards = <CollectorCard>[];
    const languages = ['en', 'ja', 'ko', 'zh-cn', 'es', 'de', 'it', 'fr'];

    // Run the supported language lookups together. OCR often produces many
    // lines, so limit network lookups to the four strongest title candidates.
    final languageResults = await Future.wait(languages.map((language) async {
      final batches = await Future.wait(candidates.take(4).map((term) async {
        try {
          final uri = Uri.https(
            'api.tcgdex.net',
            '/v2/$language/cards',
            {'name': term},
          );
          final response = await http.get(uri).timeout(
            const Duration(seconds: 12),
          );
          if (response.statusCode != 200) return <CollectorCard>[];
          final data = jsonDecode(response.body) as List<dynamic>;
          return data.take(15).map((raw) {
            final item = raw as Map<String, dynamic>;
            final id = item['id'] as String?;
            if (id == null) return null;
            final base = item['image'] as String?;
            return CollectorCard(
              id: id,
              name: item['name'] as String? ?? 'Unknown',
              language: language,
              localId: item['localId']?.toString() ?? '',
              image: base == null ? null : base + '/high.webp',
            );
          }).whereType<CollectorCard>().toList();
        } catch (_) {
          // A language endpoint or individual OCR query may fail independently.
          return <CollectorCard>[];
        }
      }));
      return batches.expand((batch) => batch).toList();
    }));

    for (final languageCards in languageResults) {
      for (final card in languageCards) {
        if (unique.add('${card.language}:${card.id}')) cards.add(card);
      }
    }

    if (!mounted) return false;
    cards.sort((a, b) =>
        scoreCardNameMatch(b.name, candidates).compareTo(
            scoreCardNameMatch(a.name, candidates)));
    setState(() { _results = cards.take(60).toList(); });
    // Fetch market values automatically for the first visible candidates.
    unawaited(Future.wait(cards.take(12).map(_loadPrice)));
    // A broad OCR query must not stop the live camera unless its title match
    // is strong enough to be useful.
    return cards.any((card) => isConfidentScannerMatch(scoreCardNameMatch(card.name, candidates)));
  }

  String _priceKey(CollectorCard card) => '${card.language}:${card.id}';

  Future<void> _loadCollectionPrices() async {
    if (_collectionPricesBusy || _collection.isEmpty) return;
    final cards = List<CollectorCard>.of(_collection);
    setState(() {
      _collectionPricesBusy = true;
      _collectionPriceProgress = 0;
      _collectionPriceTotal = cards.length;
    });
    try {
      for (final card in cards) {
        if (!mounted) return;
        await _loadPrice(card, forceRefresh: true);
        if (mounted) setState(() => _collectionPriceProgress++);
      }
      if (!mounted) return;
      final priced = cards.where((card) => _cardmarketPrices.containsKey(_priceKey(card))).length;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_t('Prijscontrole klaar: {priced} van {total} kaartsoorten hebben een Cardmarket-prijs.').replaceAll('{priced}', '$priced').replaceAll('{total}', '${cards.length}')),
      ));
    } finally {
      if (mounted) setState(() => _collectionPricesBusy = false);
    }
  }

  Future<void> _loadPrice(CollectorCard card, {bool forceRefresh = false}) async {
    final key = _priceKey(card);
    if (!mounted || _priceLoading.contains(key) ||
        (_prices.containsKey(key) && !forceRefresh)) return;
    setState(() => _priceLoading.add(key));
    try {
      final uri = Uri.https('api.tcgdex.net', '/v2/' + card.language + '/cards/' + card.id);
      final response = await http.get(uri).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) throw Exception('Prijsinformatie niet beschikbaar');
      final detail = jsonDecode(response.body) as Map<String, dynamic>;
      // TCGdex can publish prices on the card itself or on individual print variants.
      final rootPricing = detail['pricing'] as Map<String, dynamic>?;
      final detailedVariants = detail['variants_detailed'];
      final pricingCandidates = <Map<String, dynamic>>[
        if (rootPricing != null) rootPricing,
        if (detailedVariants is List)
          for (final variant in detailedVariants)
            if (variant is Map && variant['pricing'] is Map)
              Map<String, dynamic>.from(variant['pricing'] as Map),
      ];
      num? eur;
      num? usd;
      for (final candidate in pricingCandidates) {
        final market = candidate['cardmarket'] as Map<String, dynamic>?;
        final marketValue = market?['trend'] ?? market?['avg'] ??
            market?['avg30'] ?? market?['low'];
        if (marketValue is num && (eur == null || marketValue > eur)) eur = marketValue;
        final player = candidate['tcgplayer'] as Map<String, dynamic>?;
        if (player != null) {
          for (final variant in ['normal', 'holofoil', 'reverse-holofoil',
              'reverse', '1st-edition', 'unlimited']) {
            final data = player[variant] as Map<String, dynamic>?;
            final value = data?['marketPrice'] ?? data?['midPrice'] ?? data?['lowPrice'];
            if (value is num && (usd == null || value > usd)) usd = value;
          }
        }
      }
      final trend = eur;
      final String label = eur != null
          ? '€${eur.toStringAsFixed(2)} • Cardmarket'
          : usd != null
              ? '\${usd.toStringAsFixed(2)} • TCGplayer'
              : 'Geen marktprijs beschikbaar';
      if (mounted) setState(() {
        _prices[key] = label;
        if (trend is num) {
          _cardmarketPrices[key] = trend;
        } else {
          // Remove an older Cardmarket value when a fresh response has none.
          _cardmarketPrices.remove(key);
        }
        _priceUpdatedAt[key] = DateTime.now();
      });
      await _savePriceCache();
    } catch (_) {
      if (mounted) setState(() => _prices[key] = 'Prijs niet beschikbaar');
    } finally {
      if (mounted) setState(() => _priceLoading.remove(key));
    }
  }

  Future<void> _add(CollectorCard card) async {
    final i = _collection.indexWhere((c) => c.id == card.id && c.language == card.language);
    setState(() {
      if (i < 0) { _collection.insert(0, card); }
      else { _collection[i] = _collection[i].copyWith(quantity: _collection[i].quantity + 1); }
    });
    await _save();
    // Fetch the market value as soon as a card enters the collection.
    unawaited(_loadPrice(card));
    final removedFromWishlist = _wishlist.any(
      (item) => item.id == card.id && item.language == card.language,
    );
    _wishlist.removeWhere(
      (item) => item.id == card.id && item.language == card.language,
    );
    if (removedFromWishlist) await _saveWishlist();
    _refreshSetProgress();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(card.name + ' ' + _t('toegevoegd aan je verzameling'))));
  }
  Future<void> _saveWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_wishlistKey, _wishlist.map((c) => jsonEncode(c.toJson())).toList());
  }

  bool _isWishlisted(CollectorCard card) => _wishlist.any(
    (item) => item.id == card.id && item.language == card.language,
  );

  Future<void> _toggleWishlist(CollectorCard card) async {
    final index = _wishlist.indexWhere((item) => item.id == card.id && item.language == card.language);
    setState(() {
      if (index >= 0) { _wishlist.removeAt(index); }
      else { _wishlist.insert(0, card.copyWith(quantity: 1)); }
    });
    await _saveWishlist();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
      index >= 0 ? '${card.name} ' + _t('verwijderd uit je verlanglijst') : '${card.name} ' + _t('toegevoegd aan je verlanglijst'),
    )));
  }

  Future<void> _clearWishlist() async {
    if (_wishlist.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _panel,
        title: Text(_t('Verlanglijst leegmaken?'), style: TextStyle(color: _white)),
        content: Text(_t('Weet je zeker dat je alle kaarten uit je verlanglijst wilt verwijderen? Je verzameling blijft behouden.')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(_t('ANNULEREN')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(_t('LEEGMAKEN')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _wishlist.clear();
      _wishlistQuery = '';
      _wishlistLanguageFilter = 'all';
      _wishlistSearch.clear();
    });
    await _saveWishlist();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_t('Je verlanglijst is leeggemaakt.'))),
    );
  }

  Future<void> _moveWishlistToCollection(CollectorCard card) async {
    await _add(card);
  }

  Future<void> _quantity(CollectorCard card, int change) async {
    var i = _collection.indexWhere((c) => c.id == card.id && c.language == card.language);
    if (i < 0) return;
    final nextQuantity = _collection[i].quantity + change;
    if (nextQuantity <= 0) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: _panel,
          title: Text(_t('Kaart verwijderen?'), style: TextStyle(color: _white)),
          content: Text(_t('Wil je deze kaart helemaal uit je collectie verwijderen?')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(_t('ANNULEREN'), style: const TextStyle(color: Colors.white70)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(_t('VERWIJDEREN'), style: const TextStyle(color: Colors.redAccent)),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      i = _collection.indexWhere((c) => c.id == card.id && c.language == card.language);
      if (i < 0) return;
    }
    setState(() {
      final q = _collection[i].quantity + change;
      if (q <= 0) {
        _collection.removeAt(i);
      } else {
        _collection[i] = _collection[i].copyWith(quantity: q);
      }
    });
    await _save();
    _refreshSetProgress();
  }

  void _refreshSetProgress() {
    if (_setsLanguage == null || _setsLanguage != _language || _rawSets.isEmpty) return;
    final progress = buildCollectorSetProgress(
      _rawSets,
      _collection.map((card) => card.toJson()).toList(),
      language: _setsLanguage!,
    );
    if (mounted) setState(() => _setProgress = progress);
  }

  Future<void> _exportCollection() async {
    if (_collection.isEmpty && _wishlist.isEmpty) return;
    final backup = encodeCollectionBackup(
      _collection.map((card) => card.toJson()).toList(),
      wishlist: _wishlist.map((card) => card.toJson()).toList(),
    );
    await Clipboard.setData(ClipboardData(text: backup));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_t('Back-up als JSON naar je klembord gekopieerd.'))),
    );
  }

  Future<void> _exportCollectionCsv() async {
    if (_collection.isEmpty && _wishlist.isEmpty) return;
    final csv = encodeCollectorCsv(
      cards: _collection.map((card) => card.toJson()).toList(),
      wishlist: _wishlist.map((card) => card.toJson()).toList(),
      cardmarketPrices: _cardmarketPrices,
    );
    await Clipboard.setData(ClipboardData(text: csv));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_t('Collectie en verlanglijst als CSV naar je klembord gekopieerd.'))),
    );
  }

  Future<void> _importCollection() async {
    final clipboard = await Clipboard.getData('text/plain');
    if (!mounted) return;
    final source = clipboard?.text;
    if (source == null || source.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t('Geen CardArena-back-up op het klembord gevonden.'))),
      );
      return;
    }
    try {
      final imported = decodeCollectionBackupData(source);
      final count = imported.cards.length;
      final wishlistCount = imported.wishlist.length;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(_t('Back-up importeren?')),
          content: Text('$count kaartsoort(en) en $wishlistCount verlanglijstkaart(en) gevonden. De kaarten worden samengevoegd met je verzameling en verlanglijst.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(_t('Annuleren')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(_t('Importeren')),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      setState(() {
        for (final data in imported.cards) {
          final card = CollectorCard.fromJson(data);
          final index = _collection.indexWhere(
            (existing) => existing.id == card.id && existing.language == card.language,
          );
          if (index < 0) {
            _collection.add(card);
          } else {
            _collection[index] = _collection[index].copyWith(
              quantity: _collection[index].quantity + card.quantity,
            );
          }
        }
        final collectionKeys = _collection
            .map((card) => '${card.language}:${card.id}')
            .toSet();
        _wishlist.removeWhere(
          (card) => collectionKeys.contains('${card.language}:${card.id}'),
        );
        for (final data in imported.wishlist) {
          final card = CollectorCard.fromJson(data).copyWith(quantity: 1);
          final key = '${card.language}:${card.id}';
          if (collectionKeys.contains(key) ||
              _wishlist.any((item) => item.language == card.language && item.id == card.id)) {
            continue;
          }
          _wishlist.add(card);
        }
      });
      await _save();
      await _saveWishlist();
      _refreshSetProgress();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$count kaartsoorten en $wishlistCount verlanglijstkaarten uit de back-up verwerkt.')),
      );
    } on FormatException catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }
  Future<void> _showMissingCards(CollectorSetProgress set) async {
    if (!mounted || _setsLanguage != _language) return;
    final future = () async {
      final uri = Uri(scheme: 'https', host: 'api.tcgdex.net',
        pathSegments: ['v2', _language, 'sets', set.id]);
      final response = await http.get(uri).timeout(const Duration(seconds: 25));
      if (response.statusCode != 200) {
        throw Exception('Kaartenlijst niet beschikbaar (HTTP ${response.statusCode}).');
      }
      final decoded = jsonDecode(response.body);
      return buildMissingCollectorCards(decoded,
        _collection.map((card) => card.toJson()).toList(), language: _language);
    }();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
        backgroundColor: _panel,
        title: Text(set.name, style: const TextStyle(color: _white, fontWeight: FontWeight.w900)),
        content: SizedBox(width: 460, height: 440,
          child: FutureBuilder<List<CollectorMissingCard>>(
            future: future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator(color: _gold));
              }
              if (snapshot.hasError) {
                return Center(child: Text('De ontbrekende kaarten konden niet worden geladen. ${snapshot.error}',
                  style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center));
              }
              final missing = snapshot.data ?? const <CollectorMissingCard>[];
              if (missing.isEmpty) {
                return const Center(child: Text('Fantastisch! Je hebt alle kaarten uit deze set.',
                  style: TextStyle(color: _gold, fontWeight: FontWeight.w800), textAlign: TextAlign.center));
              }
              final notWishlisted = missing.where((card) => !_isWishlisted(CollectorCard(
                id: card.id, name: card.name, language: _language,
                localId: card.localId, image: card.image == null ? null :
                  (card.image!.endsWith('/') ? card.image!.substring(0, card.image!.length - 1) : card.image!) + '/low.webp',
              ))).length;
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text('${missing.length} ${_t('kaarten nog te verzamelen')}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12))),
                  TextButton.icon(
                    onPressed: notWishlisted == 0 ? null : () async {
                      final additions = missing.map((card) {
                        final imageUrl = card.image == null ? null :
                          (card.image!.endsWith('/') ? card.image!.substring(0, card.image!.length - 1) : card.image!) + '/low.webp';
                        return CollectorCard(id: card.id, name: card.name, language: _language,
                          localId: card.localId, image: imageUrl);
                      }).where((card) => !_isWishlisted(card)).toList();
                      setState(() {
                        _wishlist.addAll(additions.map((card) => card.copyWith(quantity: 1)));
                      });
                      await _saveWishlist();
                      if (!mounted) return;
                      setDialogState(() {});
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('${additions.length} ontbrekende kaarten toegevoegd aan je verlanglijst.'),
                      ));
                    },
                    icon: const Icon(Icons.favorite_rounded, size: 16),
                    label: Text(_t('Alles toevoegen')),
                  ),
                ]),
                const SizedBox(height: 10),
                Expanded(child: ListView.separated(
                  itemCount: missing.length,
                  separatorBuilder: (_, __) => const Divider(color: Color(0xFF303149), height: 1),
                  itemBuilder: (context, index) {
                    final card = missing[index];
                    final imageUrl = card.image == null ? null :
                      (card.image!.endsWith('/') ? card.image!.substring(0, card.image!.length - 1) : card.image!) + '/low.webp';
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
                      leading: ClipRRect(borderRadius: BorderRadius.circular(5),
                        child: SizedBox(width: 43, height: 61,
                          child: imageUrl == null
                            ? const ColoredBox(color: _navy, child: Icon(Icons.style, color: Colors.white38))
                            : Image.network(imageUrl, fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) => const ColoredBox(color: _navy, child: Icon(Icons.style, color: Colors.white38))))),
                      title: Text(card.name, style: const TextStyle(color: _white, fontSize: 12, fontWeight: FontWeight.w700)),
                      subtitle: Text('${_t('Kaartnummer ')}${card.localId}', style: const TextStyle(color: Colors.white54, fontSize: 10)),
                      trailing: IconButton(
                        tooltip: _isWishlisted(CollectorCard(
                          id: card.id,
                          name: card.name,
                          language: _language,
                          localId: card.localId,
                          image: imageUrl,
                        )) ? 'Van verlanglijst verwijderen' : 'Op verlanglijst zetten',
                        icon: Icon(
                          _isWishlisted(CollectorCard(
                            id: card.id,
                            name: card.name,
                            language: _language,
                            localId: card.localId,
                            image: imageUrl,
                          )) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: _isWishlisted(CollectorCard(
                            id: card.id,
                            name: card.name,
                            language: _language,
                            localId: card.localId,
                            image: imageUrl,
                          )) ? Colors.pinkAccent : _gold,
                        ),
                        onPressed: () async {
                          await _toggleWishlist(CollectorCard(
                            id: card.id,
                            name: card.name,
                            language: _language,
                            localId: card.localId,
                            image: imageUrl,
                          ));
                          setDialogState(() {});
                        },
                      ),
                    );
                  },
                )),
              ]);
            },
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(dialogContext),
          child: Text(_t('SLUITEN'), style: TextStyle(color: _gold)))],
      ),
      ),
    );
  }
  Widget _setProgressPanel() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(_t('SETVOORTGANG'),
          style: TextStyle(color: _white, fontWeight: FontWeight.w900))),
        if (_setsLanguage != null)
          Text(_setsLanguage!.toUpperCase(),
            style: const TextStyle(color: Colors.white54, fontSize: 10)),
        IconButton(
          onPressed: _setsBusy ? null : _loadSetProgress,
          tooltip: _t('Setvoortgang vernieuwen'),
          icon: Icon(_setsBusy ? Icons.sync : Icons.refresh_rounded, color: _gold),
        ),
      ]),
      if (_setProgress.isEmpty && !_setsBusy)
        Text(_t('Bekijk per uitbreiding hoeveel kaarten je al hebt.'),
          style: TextStyle(color: Colors.white60, fontSize: 12)),
      if (_setsBusy)
        const Padding(padding: EdgeInsets.symmetric(vertical: 10),
          child: Center(child: CircularProgressIndicator(color: _gold))),
      if (_setProgress.isNotEmpty) ...[
        TextField(
          style: const TextStyle(color: _white, fontSize: 12),
          decoration: InputDecoration(
            hintText: _t('Zoek een set op naam of code…'),
            hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
            prefixIcon: const Icon(Icons.search_rounded, color: _gold),
            suffixIcon: _setProgressQuery.isEmpty ? null : IconButton(
              tooltip: _t('Setzoekopdracht wissen'),
              onPressed: () => setState(() => _setProgressQuery = ''),
              icon: const Icon(Icons.close_rounded, color: Colors.white60),
            ),
            filled: true,
            fillColor: _navy,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onChanged: (value) => setState(() => _setProgressQuery = value),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _navy,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _gold.withValues(alpha: .3)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(_t('TOTALE SETVOORTGANG'),
                style: TextStyle(color: Colors.white70, fontSize: 10,
                  fontWeight: FontWeight.w800))),
              Text('${_overallSetPercent}%',
                style: const TextStyle(color: _gold, fontSize: 16,
                  fontWeight: FontWeight.w900)),
            ]),
            const SizedBox(height: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _overallSetProgress,
                minHeight: 9,
                backgroundColor: const Color(0xFF292A42),
                color: _gold,
              ),
            ),
            const SizedBox(height: 6),
            Text('${_totalOwnedSetCards} van ${_totalSetCards} kaarten • ${_totalMissingSetCards} nog te verzamelen',
              style: const TextStyle(color: Colors.white60, fontSize: 10)),
          ]),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: _setProgressSort,
          dropdownColor: _panel,
          decoration: InputDecoration(
            labelText: _t('Sets sorteren op'),
            labelStyle: const TextStyle(color: Colors.white60),
            filled: true,
            fillColor: _navy,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: [
            DropdownMenuItem(value: 'completion', child: Text(_t('Meest compleet'))),
            DropdownMenuItem(value: 'missing', child: Text(_t('Meeste ontbrekende kaarten'))),
            DropdownMenuItem(value: 'name', child: Text(_t('Naam A–Z'))),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _setProgressSort = value);
          },
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text('${_visibleSetProgress.length} ${_t('sets gevonden')}',
            style: const TextStyle(color: Colors.white54, fontSize: 10)),
        ),
        ..._visibleSetProgress.take(_showAllSetProgress ? _visibleSetProgress.length : 20).map((set) => InkWell(
          onTap: () => _showMissingCards(set),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
          padding: const EdgeInsets.only(bottom: 13),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(set.name,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _white, fontSize: 12, fontWeight: FontWeight.w800))),
              Text('${set.ownedCards}/${set.totalCards}',
                style: const TextStyle(color: _gold, fontSize: 11, fontWeight: FontWeight.w800)),
              const SizedBox(width: 8),
              Text('${set.completionPercent}%',
                style: const TextStyle(color: Colors.white60, fontSize: 10)),
            ]),
            const SizedBox(height: 5),
            ClipRRect(borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: set.progress,
                minHeight: 7,
                backgroundColor: const Color(0xFF292A42),
                color: _gold,
              )),
            const SizedBox(height: 3),
            Text('${set.missingCards} kaarten nog te verzamelen',
              style: const TextStyle(color: Colors.white38, fontSize: 10)),
          ]),
        ))),
        if (_visibleSetProgress.length > 20)
          Align(
            alignment: Alignment.center,
            child: TextButton.icon(
              onPressed: () => setState(() => _showAllSetProgress = !_showAllSetProgress),
              icon: Icon(_showAllSetProgress ? Icons.expand_less : Icons.expand_more,
                color: _gold),
              label: Text(
                _showAllSetProgress
                    ? _t('TOON MINDER SETS')
                    : 'TOON ALLE ${_visibleSetProgress.length} SETS',
                style: const TextStyle(color: _gold, fontWeight: FontWeight.w800),
              ),
            ),
          ),
      ],
      if (_setsMessage != null)
        Padding(padding: const EdgeInsets.only(top: 6),
          child: Text(_setsMessage!, style: const TextStyle(color: Colors.white54, fontSize: 10))),
      const SizedBox(height: 8),
      SizedBox(width: double.infinity, child: OutlinedButton.icon(
        onPressed: _setsBusy ? null : _loadSetProgress,
        icon: const Icon(Icons.auto_graph_rounded),
        label: Text(_setProgress.isEmpty ? _t('LAAD SETOVERZICHT') : _t('VERNIEUW SETOVERZICHT')),
        style: OutlinedButton.styleFrom(foregroundColor: _gold,
          side: const BorderSide(color: _gold)),
      )),
    ]),
  );

  List<CollectorSetProgress> get _visibleSetProgress {
    final needle = _setProgressQuery.trim().toLowerCase();
    final sets = _setProgress.where((set) => needle.isEmpty ||
      set.name.toLowerCase().contains(needle) || set.id.toLowerCase().contains(needle)).toList();
    if (_setProgressSort == 'name') {
      sets.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    } else if (_setProgressSort == 'missing') {
      sets.sort((a, b) {
        final byMissing = b.missingCards.compareTo(a.missingCards);
        return byMissing != 0 ? byMissing : a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    } else {
      sets.sort((a, b) {
        final byCompletion = b.completionPercent.compareTo(a.completionPercent);
        return byCompletion != 0 ? byCompletion : a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    }
    return sets;
  }

  int get _totalSetCards => _setProgress.fold(0, (sum, set) => sum + set.totalCards);
  int get _totalOwnedSetCards => _setProgress.fold(0, (sum, set) => sum + set.ownedCards);
  int get _totalMissingSetCards => _setProgress.fold(0, (sum, set) => sum + set.missingCards);
  double get _overallSetProgress => _totalSetCards == 0
      ? 0
      : (_totalOwnedSetCards / _totalSetCards).clamp(0.0, 1.0);
  int get _overallSetPercent => (_overallSetProgress * 100).round();

  int get _total => _collection.fold(0, (n, c) => n + c.quantity);
  double get _knownCardmarketValue => _collection.fold<double>(
    0,
    (sum, card) => sum + (_cardmarketPrices[_priceKey(card)]?.toDouble() ?? 0) * card.quantity,
  );
  int get _pricedCardCount => _collection.where((card) => _cardmarketPrices.containsKey(_priceKey(card))).length;
  DateTime? get _latestPriceUpdate => _priceUpdatedAt.values.isEmpty
      ? null
      : _priceUpdatedAt.values.reduce((a, b) => a.isAfter(b) ? a : b);
  String get _priceUpdateLabel {
    final updated = _latestPriceUpdate;
    if (updated == null) return '';
    final local = updated.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return 'Prijsgegevens bijgewerkt: $day-$month-${local.year} om $hour:$minute';
  }
  CollectorStatistics get _statistics => buildCollectorStatistics(
    _collection.map((card) => card.toJson()).toList(),
  );
  List<CollectorCard> get _visibleCollection => sortCollectorCards(
      filterCollectorCards(_collection, _collectionQuery)
          .where((card) => _collectionLanguageFilter == 'all' || card.language == _collectionLanguageFilter)
          .toList(),
      _collectionSort);
  List<CollectorCard> get _visibleWishlist => sortCollectorCards(
      filterCollectorCards(_wishlist, _wishlistQuery)
          .where((card) => _wishlistLanguageFilter == 'all' || card.language == _wishlistLanguageFilter)
          .toList(),
      _wishlistSort);

  int _selectedPage = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _navy,
    appBar: AppBar(
      backgroundColor: _navy,
      title: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('CARD ARENA', style: TextStyle(color: _white, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
          Text('TCG COLLECTOR', style: TextStyle(color: _gold, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 2)),
        ],
      ),
    ),
    body: SafeArea(child: IndexedStack(
      index: _selectedPage,
      children: [
        _dashboardPage(),
        _scannerPage(),
        _collectionPage(),
        _wishlistPage(),
        _settingsPage(),
      ],
    )),
    bottomNavigationBar: NavigationBar(
      backgroundColor: const Color(0xFF101329),
      indicatorColor: _blue.withValues(alpha: .24),
      selectedIndex: _selectedPage,
      onDestinationSelected: (index) => setState(() => _selectedPage = index),
      destinations: [
        NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard_rounded), label: _t('Home')),
        NavigationDestination(icon: Icon(Icons.document_scanner_outlined), selectedIcon: Icon(Icons.document_scanner_rounded), label: _t('Scanner')),
        NavigationDestination(icon: Icon(Icons.collections_bookmark_outlined), selectedIcon: Icon(Icons.collections_bookmark_rounded), label: _t('Collection')),
        NavigationDestination(icon: Icon(Icons.favorite_border_rounded), selectedIcon: Icon(Icons.favorite_rounded), label: _t('Wishlist')),
        NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings_rounded), label: _t('More')),
      ],
    ),
  );

  Widget _pageList(List<Widget> children) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
    children: children,
  );

  Widget _dashboardPage() => _pageList([
    _summary(),
    const SizedBox(height: 14),
    _setProgressPanel(),
    const SizedBox(height: 18),
    Text(_t('SNEL NAAR'), style: TextStyle(color: _gold, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
    const SizedBox(height: 10),
    _dashboardAction(Icons.document_scanner_rounded, _t('Live kaartscanner'), _t('Herken kaarten met je camera'), 1),
    _dashboardAction(Icons.collections_bookmark_rounded, _t('Mijn verzameling'), '${_collection.length} unieke kaartsoorten', 2),
    _dashboardAction(Icons.favorite_rounded, _t('Verlanglijst'), '${_wishlist.length} kaarten op je lijst', 3),
    _dashboardAction(Icons.settings_rounded, _t('Beheer en instellingen'), _t('Back-ups, catalogus en kaarttaal'), 4),
  ]);

  Widget _dashboardAction(IconData icon, String title, String subtitle, int page) => Card(
    color: _panel,
    margin: const EdgeInsets.only(bottom: 9),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    child: ListTile(
      leading: Icon(icon, color: _gold, size: 27),
      title: Text(title, style: const TextStyle(color: _white, fontWeight: FontWeight.w800)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white60, fontSize: 11)),
      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.white54),
      onTap: () => setState(() => _selectedPage = page),
    ),
  );

  Widget _scannerPage() => _pageList([
    _scannerPanel(),
    const SizedBox(height: 12),
    _visualCatalogPanel(),
    const SizedBox(height: 14),
    _searchPanel(),
    if (_busy) const Padding(
      padding: EdgeInsets.all(20),
      child: Center(child: CircularProgressIndicator(color: _gold)),
    ),
    if (_message != null) Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(_message!, style: const TextStyle(color: Colors.white70, fontSize: 12)),
    ),
    if (_photo != null) Container(
      height: 180,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(14),
        image: DecorationImage(image: FileImage(_photo!), fit: BoxFit.contain),
      ),
    ),
    if (_ocrText != null && _ocrText!.isNotEmpty) ExpansionTile(
      title: Text(_t('Herkenningstekst bekijken'), style: TextStyle(color: Colors.white70, fontSize: 12)),
      children: [SelectableText(_ocrText!, style: const TextStyle(color: Colors.white60, fontSize: 11))],
    ),
    if (_results.isNotEmpty) ...[
      const SizedBox(height: 8),
      Text(_t('MOGELIJKE KAARTEN'), style: TextStyle(color: _gold, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      ..._results.map(_resultCard),
    ],
  ]);

  Widget _collectionPage() => _pageList([
    Row(children: [
      Expanded(child: Text(_t('MIJN VERZAMELING'), style: TextStyle(color: _white, fontWeight: FontWeight.w900))),
      Text('${_collection.length} ${_t('uniek • ')}$_total${_t(' totaal')}', style: const TextStyle(color: Colors.white60, fontSize: 11)),
    ]),
    const SizedBox(height: 12),
    if (_collection.isNotEmpty) ...[
      TextField(
        style: const TextStyle(color: _white),
        decoration: InputDecoration(
          hintText: _t('Zoek in je verzameling…'),
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: _collectionQuery.isEmpty ? null : IconButton(
            onPressed: () { _collectionSearch.clear(); setState(() => _collectionQuery = ''); },
            icon: const Icon(Icons.close_rounded),
            tooltip: _t('ZOEKOPDRACHT WISSEN'),
          ),
          filled: true, fillColor: _panel,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        controller: _collectionSearch,
        onChanged: (value) => setState(() => _collectionQuery = value),
      ),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(
        initialValue: _collectionSort,
        dropdownColor: _panel,
        decoration: InputDecoration(labelText: _t('Sorteren op'), filled: true, border: OutlineInputBorder()),
        items: [
          DropdownMenuItem(value: 'recent', child: Text(_t('Nieuwste eerst'))),
          DropdownMenuItem(value: 'name', child: Text('Naam A–Z')),
          DropdownMenuItem(value: 'quantity', child: Text(_t('Meeste exemplaren'))),
          DropdownMenuItem(value: 'set', child: Text(_t('Set & kaartnummer'))),
        ],
        onChanged: (value) { if (value != null) setState(() => _collectionSort = value); },
      ),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(
        initialValue: _collectionLanguageFilter,
        dropdownColor: _panel,
        decoration: InputDecoration(labelText: _t('Filter op kaarttaal'), filled: true, border: OutlineInputBorder()),
        items: [
          DropdownMenuItem(value: 'all', child: Text(_t('Alle talen'))),
          DropdownMenuItem(value: 'en', child: Text(_t('Engels'))),
          DropdownMenuItem(value: 'ja', child: Text(_t('Japans'))),
          DropdownMenuItem(value: 'ko', child: Text(_t('Koreaans'))),
          DropdownMenuItem(value: 'zh-cn', child: Text(_t('Vereenvoudigd Chinees'))),
        ],
        onChanged: (value) { if (value != null) setState(() => _collectionLanguageFilter = value); },
      ),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: Text('${_visibleCollection.length}${_t(' van ')}${_collection.length} ${_t('kaartsoorten zichtbaar')}', style: const TextStyle(color: Colors.white54, fontSize: 11))),
        if (_collectionQuery.isNotEmpty || _collectionLanguageFilter != 'all')
          TextButton(
            onPressed: () {
              _collectionSearch.clear();
              setState(() { _collectionQuery = ''; _collectionLanguageFilter = 'all'; });
            },
            child: Text(_t('Filters wissen')),
          ),
      ]),
      const SizedBox(height: 8),
      ..._visibleCollection.map(_collectionCard),
    ] else Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18)),
      child: Column(children: [
        Icon(Icons.collections_bookmark_rounded, color: _gold, size: 42),
        SizedBox(height: 10),
        Text(_t('Je verzameling is nog leeg'), style: TextStyle(color: _white, fontWeight: FontWeight.w800)),
        Text(_t('Scan een kaart of zoek op naam en voeg hem toe.'), textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 12)),
      ]),
    ),
  ]);

  Widget _wishlistPage() => _pageList([
    Row(children: [
      Expanded(child: Text(_t('MIJN VERLANGLIJST'), style: TextStyle(color: _white, fontWeight: FontWeight.w900))),
      Text('${_visibleWishlist.length} van ${_wishlist.length}', style: const TextStyle(color: Colors.white60, fontSize: 11)),
      IconButton(
        tooltip: _t('Verlanglijst leegmaken'),
        onPressed: _wishlist.isEmpty ? null : _clearWishlist,
        icon: const Icon(Icons.delete_sweep_rounded, color: Colors.white60),
      ),
    ]),
    const SizedBox(height: 10),
    TextField(
      controller: _wishlistSearch,
      style: const TextStyle(color: _white),
      decoration: InputDecoration(
        hintText: _t('Zoek op naam, kaartnummer of taal…'),
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _wishlistQuery.isEmpty ? null : IconButton(
          onPressed: () { _wishlistSearch.clear(); setState(() => _wishlistQuery = ''); },
          icon: const Icon(Icons.close_rounded),
        ),
        filled: true, fillColor: _panel,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onChanged: (value) => setState(() => _wishlistQuery = value),
    ),
    const SizedBox(height: 8),
    DropdownButtonFormField<String>(
      initialValue: _wishlistSort,
      dropdownColor: _panel,
      decoration: InputDecoration(labelText: _t('Verlanglijst sorteren'), filled: true, border: OutlineInputBorder()),
      items: [
        DropdownMenuItem(value: 'recent', child: Text(_t('Nieuwste eerst'))),
        DropdownMenuItem(value: 'name', child: Text('Naam A–Z')),
        DropdownMenuItem(value: 'set', child: Text('Set & kaartnummer')),
      ],
      onChanged: (value) { if (value != null) setState(() => _wishlistSort = value); },
    ),
    const SizedBox(height: 8),
    DropdownButtonFormField<String>(
      initialValue: _wishlistLanguageFilter,
      dropdownColor: _panel,
      decoration: InputDecoration(labelText: _t('Filter verlanglijst op taal'), filled: true, border: OutlineInputBorder()),
      items: [
        DropdownMenuItem(value: 'all', child: Text(_t('Alle talen'))),
        DropdownMenuItem(value: 'en', child: Text('Engels')),
        DropdownMenuItem(value: 'ja', child: Text('Japans')),
        DropdownMenuItem(value: 'ko', child: Text('Koreaans')),
        DropdownMenuItem(value: 'zh-cn', child: Text('Vereenvoudigd Chinees')),
      ],
      onChanged: (value) { if (value != null) setState(() => _wishlistLanguageFilter = value); },
    ),
    if (_wishlistQuery.isNotEmpty || _wishlistLanguageFilter != 'all')
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: () {
            _wishlistSearch.clear();
            setState(() { _wishlistQuery = ''; _wishlistLanguageFilter = 'all'; });
          },
          child: Text(_t('Verlanglijstfilters wissen')),
        ),
      ),
    const SizedBox(height: 10),
    if (_visibleWishlist.isEmpty)
      Padding(
        padding: const EdgeInsets.all(18),
        child: Text(_t('Je verlanglijst is nog leeg of bevat geen resultaten.'), textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 12)),
      )
    else
      ..._visibleWishlist.map(_wishlistCard),
  ]);

  Widget _settingsPage() => _pageList([
    Text(_t('SETTINGS'), style: TextStyle(color: _white, fontWeight: FontWeight.w900)),
    const SizedBox(height: 12),
    Text(_t('APP_LANGUAGE'), style: const TextStyle(color: _gold, fontSize: 11, fontWeight: FontWeight.w900)),
    const SizedBox(height: 7),
    DropdownButtonFormField<String>(
      initialValue: _uiLanguage,
      dropdownColor: _panel,
      decoration: InputDecoration(filled: true, fillColor: _navy,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
      items: _uiLanguages.entries.map((entry) => DropdownMenuItem(
        value: entry.key, child: Text(entry.value, style: const TextStyle(color: _white)),
      )).toList(),
      onChanged: (value) { if (value != null) _setUiLanguage(value); },
    ),
    const SizedBox(height: 14),
    _visualCatalogPanel(),
    const SizedBox(height: 14),
    _searchPanel(),
    const SizedBox(height: 14),
    Text(_t('BACKUP_EXPORT'), style: TextStyle(color: _gold, fontSize: 11, fontWeight: FontWeight.w900)),
    const SizedBox(height: 8),
    Wrap(spacing: 8, runSpacing: 8, children: [
      OutlinedButton.icon(
        onPressed: _collection.isEmpty && _wishlist.isEmpty ? null : _exportCollection,
        icon: const Icon(Icons.upload_rounded), label: Text(_t('Export backup')),
      ),
      OutlinedButton.icon(
        onPressed: _importCollection,
        icon: const Icon(Icons.download_rounded), label: Text(_t('Import backup')),
      ),
      OutlinedButton.icon(
        onPressed: _collection.isEmpty && _wishlist.isEmpty ? null : _exportCollectionCsv,
        icon: const Icon(Icons.table_view_rounded), label: Text(_t('Export CSV')),
      ),
    ]),
    const SizedBox(height: 18),
    Text(_t('CARDS_PROGRESS'), style: TextStyle(color: _gold, fontSize: 11, fontWeight: FontWeight.w900)),
    const SizedBox(height: 8),
    _setProgressPanel(),
  ]);

  Widget _summary() => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(
        colors: [Color(0xFF102B52), Color(0xFF087FE1)],
      ),
      border: Border.all(color: _gold.withValues(alpha: .6)),
    ),
    child: Column(children: [
      Row(children: [
        const Icon(Icons.style_rounded, color: _gold, size: 38),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_t('JOUW KAARTENCOLLECTIE'),
              style: TextStyle(color: Colors.white70, fontSize: 10,
                fontWeight: FontWeight.w800)),
            Text('$_total kaarten',
              style: const TextStyle(color: Colors.white, fontSize: 25,
                fontWeight: FontWeight.w900)),
          ],
        )),
        Text('${_collection.length} soorten',
          style: const TextStyle(color: Colors.white, fontSize: 11)),
      ]),
      const SizedBox(height: 14),
      Row(children: [
        _statTile(Icons.copy_all_rounded, '${_statistics.totalCopies}', 'Exemplaren'),
        const SizedBox(width: 8),
        _statTile(Icons.layers_rounded, '${_statistics.setCount}', 'Sets'),
        const SizedBox(width: 8),
        _statTile(Icons.language_rounded, '${_statistics.languageCount}', 'Talen'),
      ]),
      if (_pricedCardCount > 0) ...[
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: _panel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _gold.withValues(alpha: .35)),
          ),
          child: Row(children: [
            const Icon(Icons.euro_rounded, color: _gold, size: 20),
            const SizedBox(width: 9),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_t('BEKENDE CARDMARKET-WAARDE'),
                  style: TextStyle(color: Colors.white60, fontSize: 9, fontWeight: FontWeight.w800)),
                Text('€${_knownCardmarketValue.toStringAsFixed(2)}',
                  style: const TextStyle(color: _white, fontSize: 18, fontWeight: FontWeight.w900)),
              ],
            )),
            Text('$_pricedCardCount/${_collection.length} ${_t('soorten geprijsd')}',
              style: const TextStyle(color: Colors.white54, fontSize: 9)),
          ]),
        ),
        if (_priceUpdateLabel.isNotEmpty) ...[
          const SizedBox(height: 5),
          Align(alignment: Alignment.centerLeft,
            child: Text(_priceUpdateLabel,
              style: const TextStyle(color: Colors.white54, fontSize: 10))),
        ],
      ],
      if (_collectionPricesBusy) ...[
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: _collectionPriceTotal == 0 ? null
              : _collectionPriceProgress / _collectionPriceTotal,
          backgroundColor: _navy,
          color: _gold,
        ),
      ],
      if (_collection.isNotEmpty) ...[
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _collectionPricesBusy ? null : _loadCollectionPrices,
            icon: _collectionPricesBusy
                ? const SizedBox(width: 16, height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: _gold))
                : const Icon(Icons.price_check_rounded),
            label: Text(_collectionPricesBusy
                ? 'PRIJZEN OPHALEN $_collectionPriceProgress/$_collectionPriceTotal…'
                : _t('MARKTWAARDES COLLECTIE VERVERSEN')),
            style: OutlinedButton.styleFrom(
              foregroundColor: _gold,
              side: const BorderSide(color: _gold),
            ),
          ),
        ),
      ],
    ]),
  );

  Widget _statTile(IconData icon, String value, String label) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _blue.withValues(alpha: .35)),
      ),
      child: Column(children: [
        Icon(icon, color: _gold, size: 18),
        const SizedBox(height: 5),
        Text(value, style: const TextStyle(
          color: _white, fontSize: 17, fontWeight: FontWeight.w900)),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10)),
      ]),
    ),
  );

  Widget _scannerPanel() => Container(padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(20),
      border: Border.all(color: _blue.withValues(alpha: .6))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(Icons.document_scanner_rounded, color: _gold),
        const SizedBox(width: 9), Text(_t('POKÉMON KAART SCANNEN'),
          style: TextStyle(color: _white, fontWeight: FontWeight.w900))]),
      const SizedBox(height: 8),
      const Text('Live camera scant automatisch. Houd één kaart recht in het kader. Je kunt ook een scherpe foto uit je galerij kiezen; meerdere tekstregels worden gecontroleerd voor een betere match.',
        style: TextStyle(color: Colors.white60, fontSize: 12, height: 1.4)),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: ElevatedButton.icon(onPressed: _busy ? null : () => _scan(ImageSource.camera),
          icon: const Icon(Icons.camera_alt_rounded), label: Text(_t('LIVE SCANNEN')),
          style: ElevatedButton.styleFrom(backgroundColor: _gold, foregroundColor: _navy))),
        const SizedBox(width: 10),
        Expanded(child: OutlinedButton.icon(onPressed: _busy ? null : () => _scan(ImageSource.gallery),
          icon: const Icon(Icons.photo_library_rounded), label: Text(_t('FOTO KIEZEN')),
          style: OutlinedButton.styleFrom(foregroundColor: _white, side: const BorderSide(color: _blue)))),
      ]),
    ]));

  Widget _visualCatalogPanel() => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18),
      border: Border.all(color: _gold.withValues(alpha: .45))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(Icons.offline_bolt_rounded, color: _gold),
        SizedBox(width: 9), Expanded(child: Text(_t('ZELFSTANDIGE BEELDHERKENNING'),
          style: TextStyle(color: _white, fontWeight: FontWeight.w900, fontSize: 12)))]),
      const SizedBox(height: 7),
      Text(_catalogCount > 0
          ? '$_catalogCount lokale visuele kaartkenmerken opgeslagen. Beeldvergelijking werkt daarna offline.'
          : 'Download een compacte lokale beeldcatalogus via wifi. Daarna kan de scanner afbeeldingen vergelijken zonder betaalde AI.',
        style: const TextStyle(color: Colors.white60, fontSize: 11, height: 1.4)),
      if (_catalogBusy) ...[
        const SizedBox(height: 12),
        LinearProgressIndicator(value: _catalogProgress, color: _gold, backgroundColor: _navy),
        const SizedBox(height: 7),
        Text('${(_catalogProgress * 100).round()}% • ${_catalogStatus ?? _t('Bezig…')}',
          style: const TextStyle(color: _gold, fontSize: 10)),
      ] else if (_catalogStatus != null) ...[
        const SizedBox(height: 8),
        Text(_catalogStatus!, style: const TextStyle(color: Colors.white70, fontSize: 10)),
      ],
      const SizedBox(height: 10),
      SizedBox(width: double.infinity, child: OutlinedButton.icon(
        // Keep this action available after an interrupted or partial download.
        // The catalog service checks existing entries and resumes/reindexes where possible.
        onPressed: _catalogBusy ? null : _downloadVisualCatalog,
        icon: Icon(_catalogCount > 0 ? Icons.refresh_rounded : Icons.download_rounded),
        label: Text(_catalogCount > 0
            ? _t('CONTROLEER / HERSTEL CATALOGUS')
            : _t('DOWNLOAD CATALOGUS VIA WIFI')),
        style: OutlinedButton.styleFrom(foregroundColor: _gold, side: const BorderSide(color: _gold)),
      )),
    ]),
  );
  Widget _searchPanel() => Container(padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(20)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(_t('CARD_LANGUAGE'), style: TextStyle(color: _gold, fontSize: 10, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      DropdownButtonFormField<String>(
        initialValue: _language, dropdownColor: _panel,
        decoration: const InputDecoration(filled: true, border: OutlineInputBorder()),
        items: collectorLanguages.map((l) => DropdownMenuItem(value: l.code,
          child: Text(l.label + ' • ' + l.nativeLabel, style: const TextStyle(color: _white, fontSize: 13)))).toList(),
        onChanged: _busy ? null : (v) { if (v != null) setState(() {
          _language = v; _results = []; _ocrText = null; _setProgress = []; _rawSets = []; _setsLanguage = null; _setsMessage = null;
        }); },
      ),
      const SizedBox(height: 12),
      TextField(controller: _search, style: const TextStyle(color: _white),
        decoration: InputDecoration(hintText: _t('Search card name'),
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: IconButton(onPressed: _search.clear, icon: const Icon(Icons.close_rounded))),
        onSubmitted: (_) => _searchCards()),
      const SizedBox(height: 10),
      SizedBox(width: double.infinity, child: FilledButton.icon(
        onPressed: _busy ? null : () => _searchCards(),
        icon: const Icon(Icons.search_rounded), label: Text(_t('ZOEK KAARTEN')))),
    ]));

  Widget _resultCard(CollectorCard c) => _cardRow(c, true);
  Widget _collectionCard(CollectorCard c) => _cardRow(c, false);
  Widget _wishlistCard(CollectorCard c) => Container(
    margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(15),
      border: Border.all(color: const Color(0xFF29486B))),
    child: Row(children: [
      ClipRRect(borderRadius: BorderRadius.circular(7), child: Container(width: 58, height: 80,
        color: _navy, child: c.image == null ? const Icon(Icons.style, color: Colors.white38)
          : Image.network(c.image!, fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(Icons.style, color: Colors.white38)))),
      const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(c.name, style: const TextStyle(color: _white, fontWeight: FontWeight.w900)),
        Text('${c.language.toUpperCase()} • ${c.id}', style: const TextStyle(color: Colors.white54, fontSize: 10)),
        Text(_t('Nog gezocht'), style: TextStyle(color: _gold, fontSize: 11, fontWeight: FontWeight.w800)),
      ])),
      IconButton(onPressed: () => _moveWishlistToCollection(c),
        tooltip: _t('Kaart toevoegen aan collectie'),
        icon: const Icon(Icons.add_circle_rounded, color: _gold)),
      IconButton(onPressed: () => _toggleWishlist(c),
        tooltip: _t('Verwijderen uit verlanglijst'),
        icon: const Icon(Icons.favorite_rounded, color: Colors.pinkAccent)),
    ]),
  );
  Future<void> _showCardDetails(CollectorCard card) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _panel,
        title: Text(card.name, style: const TextStyle(color: _white)),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (card.image != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(card.image!, height: 260, fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const SizedBox(height: 120,
                    child: Icon(Icons.style_rounded, color: Colors.white38, size: 48))),
              )
            else
              const SizedBox(height: 120,
                child: Icon(Icons.style_rounded, color: Colors.white38, size: 48)),
            const SizedBox(height: 16),
            _detailRow('Kaart-ID', card.id),
            _detailRow('Kaartnummer', card.localId.isEmpty ? 'Onbekend' : card.localId),
            _detailRow('Taal', card.language.toUpperCase()),
            _detailRow('Aantal in verzameling', card.quantity.toString()),
          ]),
        ),
        actions: [TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(_t('SLUITEN'), style: TextStyle(color: _gold)),
        )],
      ),
    );
  }

  Widget _detailRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      Expanded(child: Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12))),
      const SizedBox(width: 12),
      Flexible(child: Text(value, textAlign: TextAlign.end,
        style: const TextStyle(color: _white, fontSize: 12, fontWeight: FontWeight.w700))),
    ]),
  );

  Widget _cardRow(CollectorCard c, bool result) => Container(
    margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(15),
      border: Border.all(color: const Color(0xFF29486B))),
    child: Row(children: [
      GestureDetector(
        onTap: () => _showCardDetails(c),
        child: ClipRRect(borderRadius: BorderRadius.circular(7), child: Container(width: 58, height: 80,
          color: _navy, child: c.image == null ? const Icon(Icons.style, color: Colors.white38)
            : Image.network(c.image!, fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(Icons.style, color: Colors.white38)))),
      ),
      const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        InkWell(
          onTap: () => _showCardDetails(c),
          child: Text(c.name, style: const TextStyle(color: _white, fontWeight: FontWeight.w900)),
        ),
        Text(c.language.toUpperCase() + ' • ' + c.id, style: const TextStyle(color: Colors.white54, fontSize: 10)),
        TextButton(
          onPressed: _priceLoading.contains(_priceKey(c)) ? null : () => _loadPrice(c),
          style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
          child: Text(
            _priceLoading.contains(_priceKey(c))
                ? 'Prijs ophalen…'
                : (_prices[_priceKey(c)] ?? 'Bekijk marktwaarde'),
            style: const TextStyle(color: _gold, fontSize: 11, fontWeight: FontWeight.w800),
          ),
        ),
        if (!result) Text('Aantal: ' + c.quantity.toString(),
          style: const TextStyle(color: _gold, fontSize: 11, fontWeight: FontWeight.w800)),
      ])),
      if (result) ...[
        IconButton(
          onPressed: () => _toggleWishlist(c),
          tooltip: _isWishlisted(c) ? 'Verlanglijst verwijderen' : 'Op verlanglijst zetten',
          icon: Icon(_isWishlisted(c) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            color: _isWishlisted(c) ? Colors.pinkAccent : Colors.white70),
        ),
        IconButton.filled(onPressed: () => _add(c),
          style: IconButton.styleFrom(backgroundColor: _gold, foregroundColor: _navy),
          icon: const Icon(Icons.add_rounded), tooltip: 'Toevoegen'),
      ] else ...[
        IconButton(onPressed: () => _quantity(c, -1),
          icon: const Icon(Icons.remove_circle_outline, color: Colors.white70), tooltip: 'Eén verwijderen'),
        IconButton(onPressed: () => _quantity(c, 1),
          icon: const Icon(Icons.add_circle_outline, color: _gold), tooltip: 'Exemplaar toevoegen'),
      ],
    ]));
}
