# Logg – Ball Brain

Claude: legg til en oppføring etter hver arbeidsøkt (`## ÅÅÅÅ-MM-DD`, så punkter).

## 2026-11-22
- Flutter-prosjekt opprettet (android/ios) med flutter_riverpod og supabase_flutter.
- Lagt inn supabase/schema.sql (profiles, questions, scores med RLS). Må kjøres i Supabase SQL Editor.
- Neste: Jon oppretter Supabase-konto/prosjekt; deretter base-API (#244) og quiz-logikk (#246).

## 2026-11-22 (økt 2)
- Base-API (#244): `QuestionRepository` henter spørsmål og lagrer poeng via Supabase; faller tilbake til 3 lokale eksempelspørsmål uten Supabase-nøkler.
- Regler-quiz + scoring (#246): modeller, `Scoring` (100 × vanskelighet + tidsbonus opptil 50), Riverpod-kontroller og skjerm. 3 enhetstester grønne.
- Supabase kobles på med `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`.
- Neste: Jon oppretter Supabase-prosjekt og kjører schema.sql; så innlogging (kreves for å lagre poeng), seed-spørsmål (#247) og bildesortering (#245).

## 2026-11-22 (økt 3)
- Beslutning: utvikle videre uten Supabase; Supabase settes opp og testes med brukere når alt annet er på plass (Logica-oppskriften i docs/SUPABASE.md: eget prosjekt i Europa, schema.sql, anonym innlogging, lokal konfigfil).
- Bildesortering (#245): `ImageSortScreen` med drag-and-drop (ReorderableListView), 2 eksempeloppgaver offline. Støtter bilde-URL per element senere.
- Startskjerm med valg mellom regler-quiz og bildesortering.
- Neste: seed-spørsmål (#247) som lokal JSON, profil-side (#249), lokal highscore.

## 2026-11-22 (økt 4)
- Seed-spørsmål (#247): `tools/make_seed.py` genererer `assets/seed/questions.json` (113 spørsmål: 104 quiz, 9 sortering, kategorier Regler, VM/EM-historie, Klubbfotball, Norge, Stadioner) og `supabase/seed.sql`.
- Appen leser seed-filen offline; med Supabase kjøres `seed.sql` etter `schema.sql`.
- Rediger spørsmål i skriptet, ikke i de genererte filene. Fakta er skrevet fra hukommelsen: bør faktasjekkes før lansering (særlig Rosenborg–Milan 1996).
- Neste: profil-side (#249) med lokal highscore, deretter innlogging/Supabase.

## 2026-11-22 (økt 5)
- Profil-side (#249): `ProfileScreen` med statistikk (runder, totalpoeng, beste regler-/sorteringsrunde) og troféskap med 7 troféer (låst/opplåst).
- Statistikken lagres lokalt med shared_preferences (`lib/services/stats.dart`) og oppdateres når en runde er ferdig. Flyttes til Supabase etter innlogging.
- Merk: «visuell trofé-tilstand» er enkel nå (ikon låst/gull); bedre grafikk kan komme med Figma-design.
- Neste: innlogging (anonym) + Supabase-oppsett, lokal rangering (#248), 1v1 (#250).

## 2026-11-22 (økt 6)
- Ny fotballdesign i kode (Figma ikke tilgjengelig herfra): mørkegrønn banebakgrunn, tegnet fotball-logo, gull/grønn palett (lib/ui/).
- Troféer og prestasjoner: tegnet pokal i bronse/sølv/gull med ikon, låst tilstand grå med lås (lib/ui/trophy_badge.dart).
- Avatar og profil: spiller-avatar (hudfarge, frisyre, hårfarge, drakt, mønster, nummer), kallenavn (3–16 tegn) og land, lagret lokalt (lib/services/profile.dart, edit_profile_screen.dart). Land bruker ISO-kode som passer profiles.country_code.
- XP og nivåer: XP = totalpoeng, nivå n starter på 250·(n−1)·n XP, 10 titler fra Benkesliter til Legende. XP-bar på startskjerm, profil og resultatskjerm.
- Innstillinger: lyd av/på, vibrasjon av/på, nullstill fremgang (med bekreftelse).
- Lyder: korte effekter (riktig, feil, fulltid, trykk) generert av tools/make_sounds.py; lagt i assets/sounds/. Lyd er ikke hørt/testet av meg (kun kode og at filene finnes).
- 7 tester grønne, flutter analyze ren.
- Neste: innlogging + Supabase, lokal rangering (#248), 1v1 (#250). Kallenavn bør sjekkes mot banneordsfilter på serveren (se Logica docs/SUPABASE.md).

## 2026-11-23
- Nivåopp-feiring: fullskjerms overlay med konfetti, nivåmerke som spretter inn, tittel på nytt nivå og «Fortsett» (lib/ui/level_up.dart). Vises på resultatskjermen når runden gir et nytt nivå.
- XP-baren på resultatskjermen fylles nå opp fra gammel til ny verdi (og fra 0 ved nivåskifte).
- Egen jubellyd (levelUp.wav) spilles ved nivåopp i stedet for vanlig fulltid-lyd. `StatsController.record` returnerer om nivået økte.
- Testet i nettleser (XP satt til 499, spilte en runde): feiringen kom opp med riktig nivå. 10 tester grønne (inkl. widget-test av feiringen), flutter analyze ren.
- Ikke testet: lyden (ikke hørt), og at feiringen ser bra ut på ekte telefon.

## 2026-11-23 (økt 2)
- Beskrivelse av spillet og alle menyene for design: docs/SPILL-OG-MENYER.md (skjermer, farger, mål, regler, planlagte skjermer, hva designeren kan lage alternativer for).
- Wikimedia Commons: tools/fetch_commons.py henter stadioner (koordinater + bilde) og spillere med fritt lisensierte bilder (kun CC BY, CC BY-SA, CC0, PD; fotograf/lisens/kilde lagres). Første kjøring ga 26 stadioner og 21 spillere; 46 ble hoppet over (assets/media/skipped.txt). Mange hoppet over ser ut som nettverks-/grensefeil og ikke manglende bilder (ikke bekreftet): skriptet må få bedre feillogging og kjøres på nytt.
- Ikke bygget ennå: stadion-quiz, gjett spilleren, kart-utfordring, bildekreditering/ⓘ i appen.

## 2026-11-23 (økt 3)
- Commons-henteren (tools/fetch_commons.py) er rettet: feil logges (api_errors.txt), forsøker på nytt med Retry-After, og bruker Wikidata P18 som reservebilde. Ny kjøring: 37 stadioner og 47 spillere, 9 hoppet over, ingen API-feil.
- Kontrollert: ingen NC/ND/GFDL-lisenser (kun CC BY, CC BY-SA, CC0, public domain), alle har fotograf og kildeside, koordinatene ser riktige ut ved stikkprøve (Anfield, Camp Nou, Ullevaal, Lusail, Maracanã).
- Hoppet over (kan rettes): Mestalla, Parc des Princes, Estádio José Alvalade, La Bombonera, Estadio Centenario (mangler koordinater på Wikipedia-siden, kan hentes fra Wikidata P625 eller legges inn manuelt), Stadio Olimpico (feil sidetittel), Xavi og Luis Suárez (feil sidetittel/ingen bilde), Federico Valverde (bildet er ikke portrett).
- IKKE sjekket: at spillerbildene faktisk er tett beskårede portretter uten klubblogo/draktsponsor. Må ses på før bruk i appen. Skjermer for bildene, ⓘ-kreditering og kart er ikke bygget.

## 2026-11-23 (økt 4)
- Hovedmenyen implementert etter designbriefen «Premium Nattkamp / Stadion-gull» (eksakte farger, se docs/SPILL-OG-MENYER.md og lib/ui/theme.dart).
- Logoen (fotball + gullhjerne) er lagt inn som assets/brand/logo_mark.png (gjennomsiktig bakgrunn, laget av den leverte logoen). Originalene og mockupen ligger i design/.
- Nytt: gull nivåkort med LVL-skjold + XP-bar + % (lib/ui/level_card.dart), mørke ikonbrikker med gullkant, gress-tekstur og vignett på bakgrunnen, topplinje med avatar og tannhjul.
- Global stil: kort har radius 16, 1 px kant og skygge; knapper radius 16. Konfetti bruker bare gull/hvit/grønn.
- Mockupen viser «LVL 7» sammen med «Benkesliter» og 650/1500 XP. Det stemmer ikke med nivåkurven vår (650 XP = nivå 2, «Innbytter»). Appen viser ekte verdier.
- Ikke gjort: app-ikon i Android/iOS (kilde ligger i design/app-ikon-kilde.png), restyling av regler-quiz/profil/troféer i samme stil (briefen dekket bare hovedmenyen).
- 12 tester grønne (inkl. hovedmeny i 375x812 og eksakte farger), flutter analyze ren.

## 2026-11-23 (økt 5)
- Geografi-quiz: kart med tapp for nål, «Bekreft plassering», resultat med «Deg»/«Riktig»-nåler, stiplet sirkel, avstand og XP (0–25 km = 500 … >1500 km = 25). Zoom (klyp, +/−, dobbelttrykk), «Vis hele verden», timeren stopper aldri. Kart: Esri-satellitt farget mørkegrønt.
- «Velg din avatar»: seks ulike avatarer (2×3), spillernavn, nivåkort og «Bekreft». Vises første gang appen åpnes; kan åpnes fra profilen.
- «Min Avatar» (redigering) i samme stil, med «Lagre avatar».
- Tekst endret til «Test regelkunnskapen din». App-ikon generert (Android adaptive + iOS) fra logoen.
- Alle 20 tester grønne, analyze uten feil.
- Åpent: gull landegrenser krever Natural Earth GeoJSON (trenger Jons ok for nedlasting); klubblogoer mangler (initialer brukes); kartfliser må byttes til lisensiert leverandør (MapTiler/Stadia/Mapbox) før lansering; timer 60 s per spørsmål er en antakelse.
- Neste: bilder av stadioner/spillere med bildekreditering (ⓘ), Supabase, rangering, 1v1.

## 2026-11-23 (økt 6)
- Landegrenser: Natural Earth 110m (offentlig eiendom) lagt inn som assets/geo/countries.geojson (192 KB). Kartet er nå eget mørkt verdenskart (land + gull grenser, uten Antarktis); satellittbakgrunn tones inn først ved zoom ≥ 4,5.
- Klubblogoer brukes ikke (varemerker/opphavsrett). Spørsmålskortet viser hele klubbnavnet som tekst.
- Avatarer: kodetegnede avatarer duger ikke visuelt. Beslutning: lag ferdige avatarbilder (30 stk) med Odin og legg dem i assets/avatars/; appen kobles til bildene når de finnes.

## 2026-11-23 (økt 7)
- Kartleverandør: Esri fjernet. Bruker MapTiler «Backdrop Dark» (mørkt kart uten stedsnavn) via `--dart-define=MAP_TILE_KEY=...`. Uten nøkkel vises eget Natural Earth-kart med begrenset zoom (maks 7). Krever MapTiler-konto og betalt plan (Flex) for kommersiell bruk – Jon må opprette konto og nøkkel.
- Geografi-spørsmål viser nå typen: KLUBB/STADION/ARENA og «Hvor ligger klubben Chelsea?» med «Hjemmebane: Stamford Bridge».

## 2026-11-23 (økt 8)
- Kart uten lisens/nøkkel: byttet fra MapTiler til OpenFreeMap (OpenStreetMap-data, åpne vektorfliser, ingen konto, kommersiell bruk tillatt, krever kildehenvisning «OpenFreeMap / OpenMapTiles / OpenStreetMap» – vises i kartets ⓘ). Egen mørk stil uten stedsnavn (lib/geo/vector_map.dart). Gull landegrenser fra Natural Earth ligger oppå. Uten nett vises Natural Earth-fallback.
- Pakker: vector_map_tiles, vector_tile_renderer, http.
- Risiko: OpenFreeMap drives av én utvikler uten SLA; ved stor trafikk bør vi selv-hoste fliser (planet-fil + gratis server) eller sponse dem.

## 2026-11-23 (økt 9)
- Innebygd kart (virker uten nett): to detaljnivåer fra Natural Earth (offentlig eiendom): verdenskart 50m (424 KB) og nærkart 10m (2,2 MB, byttes inn ved zoom ≥ 3,5). Genereres med tools/make_world_maps.py → assets/geo/world_far.json / world_near.json. Maks zoom 9 (regioner og byer, ikke gater).
- Fjernet OpenFreeMap, MapTiler og Esri samt pakkene vector_map_tiles, vector_tile_renderer og http: ingen kartleverandør, ingen lisens, ingen nettavhengighet i geografi-quizen.
- Gull landegrenser er nå finere (50m/10m i stedet for 110m).

## 2026-11-23 (økt 10)
- Hjelpelag i nærkartet (Natural Earth, offentlig eiendom, uten navn): innsjøer, store elver, fylkes-/delstatsgrenser (vises fra zoom 4,5) og byer over 1 million som gule prikker. assets/geo/world_extra.json (3 MB), laget av tools/make_world_maps.py.

## 2026-11-23 (økt 11)
- Kart-ytelse: tegner bare det som er synlig (omkrets per form, viewport-utvalg), høyere forenkling og RepaintBoundary. Regiongrenser først fra zoom 5.
- «Bildesortering» omdøpt til «Sorter rekkefølgen» (ingen bilder). Kortene dras nå i hele kortet (ReorderableDragStartListener) – fikser at de ikke lot seg flytte på telefon.
- Geografi: helt feil (over 1500 km) gir 0 XP.
- Valgmeny før spill: Regler-quiz (Alt/Regler/VM/EM/Klubbfotball/Stadioner/Norge) og Geografi-quiz (Alt/Klubber/Stadioner). «Gjett spilleren» finnes ikke ennå.
- Profil bare via avataren (avatar, navn, land, rediger). Gult nivåkort åpner «Statistikk og troféer». «Profil og trofeer»-kortet fjernet.
- Tekst midtstilt i knapper/bokser (modus-kort, svar, spørsmålskort).
- Sortering uten årstall: alternativene viser ikke lenger år (VM-finaler som «Brasil – Italia», Ballon d'Or-vinnere uten år osv.), så man må kunne historien i stedet for å sortere tall. Nye oppgaver: stadionkapasitet og antall Premier League-titler (11 sorteringsoppgaver, 115 spørsmål totalt).

## 2026-11-23 (økt 12)
- «Gjett fra bilde»: valgmeny Alt / Gjett spilleren / Gjett stadionet. 10 bilder per runde, 4 alternativer, poeng etter tid, riktig/feil vises ved svar. Bilder fra Wikimedia Commons (47 spillere, 37 stadioner) hentes over nett. ⓘ på bildet viser tittel, fotograf og lisens med lenker; «Bildekreditering» i innstillinger lister alle (lib/media/, lib/ui/credited_photo.dart, lib/quiz/photo_quiz_screen.dart).
- Avatarer: appen støtter nå ferdige bilder (assets/avatars/avatar_NN.png, gullkantsirkel legges på av appen). Brief til Odin: docs/AVATAR-BRIEF.md. Bildene finnes ikke ennå – til da brukes de tegnede avatarene.
- Åpent: spillerutsnittene (beskjæring rundt ansiktet) er ikke gjennomgått for logoer/sponsorer; 9 spillere/stadioner hoppet over pga. lisens (se assets/media/skipped.txt); bildene krever nett.
- Fikset «kunne ikke laste bildet» på telefon: release-bygget manglet INTERNET-tillatelse i Android-manifestet (lagt til). Appnavnet på Android er nå «Ball Brain».
- Ansiktsutsnitt: tools/face_crops.py finner ansiktet i hvert spillerbilde (OpenCV) og lagrer utsnittet (cx, cy, s) i assets/media/players.json; appen viser nøyaktig det utsnittet. Gjennomgått på kontaktark; 5 rettet for hånd. Steven Gerrard fjernet (sponsorlogoer i bakgrunnen). Bildestørrelsene i json rettet til faktisk størrelse (960 px). 46 spillere gjenstår.
- Bilder offline: 46 spillerbilder (beskåret rundt ansiktet, 640 px) og 37 stadionbilder (900 px) ligger nå i appen (assets/media/img/, 8,9 MB) – ingen nett nødvendig. Laget med tools/bundle_media.py. Kreditering vises fortsatt via ⓘ og Bildekreditering.

## 2026-11-23 (økt 13)
- ⓘ på bilder er mindre (24 px) og ligger øverst til høyre.
- Poeng nedjustert: riktig svar = 20 × vanskelighet + tidsbonus opptil 10 (før 100 og 50). Geografi: 100/70/40/20/0 (før 500/350/200/100/0). En runde gir nå ca. 150–500 XP.
- Ny nivåkurve (levelThresholds i lib/services/levels.dart): 300, 900, 2 400, 5 400, 11 000, 21 000, 38 000, 68 000, 125 000 XP for nivå 2–10. Hvert steg blir tyngre enn forrige; Legende (nivå 10) krever 125 000 XP. Etter det kan man samle poeng uendelig; kortet viser «X XP · høyeste nivå».
- Troféterskler justert til de nye poengene (Regelekspert 400, Tidslinje-mester 300).

## 2026-11-23 (økt 14)
- Bildefeilen («Kunne ikke laste bildet»): innpakkingsskriptet kunne ikke skrive filer med æøå/aksenter i navnet (cv2 feilet stille). Rettet: ascii-filnavn og sikker skriving; appen faller tilbake til nettbildet hvis filen mangler.
- Flere spillere: 133 spillere (26 målvakter) og 37 stadioner, alle bundet inn i appen (16 MB). Nye valg i «Gjett fra bilde»: Målvakter og Hvilket land?. Fjernet bilder med synlige sponsorlogoer/dårlig utsnitt (bl.a. Gerrard, Gakpo, Cafu, Szczęsny, Raúl, Puyol, Riise, James Rodríguez, Donnarumma, Nyland). Hoppet over pga. lisens: se assets/media/skipped_extra.txt.
- Verktøy: tools/more_players.py (hent flere), tools/face_crops.py (ansiktsutsnitt, kun nye), tools/bundle_media.py (pakk inn).
- Hovedmenyen: kortene viser bare tittel. Forklaringene (f.eks. «Test regelkunnskapen din») står øverst i valgmenyen inne i hvert spill.
- Hovedmenyen: bare de fire spillknappene er gjort smalere og lavere (liten ikonbrikke, smalere bredde) så alt får plass uten scrolling på ca. 760 dp høyde. Toppstreken med avatar/tannhjul, logo, tittel og gult XP-kort er som før. Valgmenyene har også smalere knapper.
- Hovedmenyen: de fire spillknappene fyller nå hele plassen fra det gule XP-kortet og ned til bunnen av skjermen (like høye, full bredde, vanlig størrelse på ikon og tekst). Toppstrek, logo, tittel og XP-kort er uendret.
- Regler og forklaringer er flyttet fra hovedmenyen inn i menyene: boksen «Slik fungerer det» (poeng, tid, kart, kreditering) i Regler-quiz, Gjett fra bilde og Geografi-quiz. «Sorter rekkefølgen» har fått en startmeny med regler.
- Ny poengmodell: riktig svar +2, feil svar −1 (regler, bildequiz, sortering). Geografi: 0–25 km +5, 25–100 +3, 100–500 +2, 500–1500 +1, lenger unna eller ingen nål −1. Man faller aldri under starten av nivået man har nådd (applyPoints i levels.dart).
- Nivåkurven skalert til de nye poengene: 20, 60, 160, 360, 730, 1 400, 2 500, 4 500, 8 300 XP for nivå 2–10 (Legende). Poeng kan samles uendelig etter det. Troféterskler justert (Hundrelappen 100, Ballkjenner 1 000, Regelekspert 16, Tidslinje-mester 12). Forklaringene i menyene er oppdatert.
- Nivåkurve justert: nivå 2 = 50 XP, Legende (nivå 10) = 15 000 XP. Mellomtrinn: 120, 250, 500, 1 000, 2 000, 4 000, 7 500 XP (hvert steg tyngre enn forrige).

## 2026-11-23 (økt 15)
- 30 ferdige avatarer laget med ComfyUI (Krea 2 Turbo, RTX 4090) i 3D-/Pixar-stil: varierte hudtoner, frisyrer, drakter, kjønn og alder; ingen tekst eller logoer. Lagt i assets/avatars/avatar_01..30.png (512 px, 8,6 MB). Appen bruker dem automatisk i «Velg din avatar» og «Min Avatar» (gullkantsirkelen tegnes av appen). Velgeren har navn, nivå og «Bekreft» fast nederst, og avatarene i et rullbart rutenett over.
- Prompt og seeds ligger i scratchpad-skriptet gen_avatars.py (Krea 2 Turbo, seed 1000+nummer); kan flyttes til tools/ ved behov.
- 15 nye avatarer (nr. 31–45): 12 barn under 13 år (Krea 2 Turbo) og 3 familieavatarer i samme stil laget fra Jons bilder av datteren, Jon (med caps) og sønnen (Qwen Image 2.1 bilderedigering, lokalt i ComfyUI; bildene forlot ikke maskinen). Totalt 45 avatarer (13 MB). OBS: nr. 31–33 ligner ekte personer – vurder å fjerne dem fra offentlig utgivelse (assets/avatars/avatar_31–33.png).

## 2026-11-24
- Gullring (lib/ui/gold_ring.dart) lagd om etter mockupen: tynn, flat gullring med tynne delte buer utenfor og kuler i ulik størrelse. Brukes rundt alle avatarer (inkl. hovedmenyen) og trofeer (bronse/sølv/gull).
- Ny avatarvelger: karusell (blar sidelengs, valgt avatar vokser) med filter Alle/Voksne/Barn og «Tilfeldig». Brukes ved første oppstart og i «Rediger profil».
- 32 nye Pixar-lignende trofeer laget i ComfyUI (assets/trophies/), vist i ringer. Trofeskapet er delt i grupper: Generelt, Nivåer, Regler, Sortering, Bilde, Geografi og 1v1.
- Statistikk utvidet per spillmodus (runder, beste, perfekte runder) og 1v1-tellere; 5 PVP-trofeer er låst til 1v1 finnes.
- Neste: 1v1-modus (#250, Supabase Realtime) – avklar om første versjon skal være lokal/hot-seat. Avatar 31–33 ligner ekte personer: fjern før offentlig lansering.
- Nivåskjold: ti unike skjold (assets/shields/lvl_01–10), laget i ComfyUI ut fra skjold 1 – fra enkelt gult til dypt gull med stjerne, vinger, laurbær, krone, edelstener og krone med diamanter på nivå 10 (uten glød og flammer). Nivåtallet legges oppå i Flutter (LevelShield).
- Geografi-lyder: fire nye lyder etter poeng (5/3/2/1 poeng) og feil-lyd bare ved −1 (tidligere sjekket den gamle poenggrensen, derfor feil lyd). Genereres av tools/make_sounds.py.
- Kartknappene +/− ligger nå nederst midt; «Vis hele verden» øverst til venstre. Land-feltet i profilen er midtstilt.

## 2026-11-24 (økt 2)
- Personvern og vilkår: nye skjermer (lib/legal_screens.dart) som beskriver hva som lagres (kallenavn, land, avatar, poeng), hvor, hvem som ser det, barn, rettigheter og lovvalg. Åpnes fra Innstillinger, og lenkes fra «Velg din avatar» ved første oppstart.
- «Slett all min data» i Innstillinger: tømmer profil, avatar, innstillinger og statistikk lokalt, og starter onboarding på nytt. Egen «Nullstill fremgang» finnes fortsatt.
- 3 nye tester (test/legal_test.dart); alle 26 tester grønne, flutter analyze rent.
- Neste: når Supabase kommer må «Slett all min data» også slette raden på serveren, og teksten må vurderes juridisk (kontaktadresse, aldersgrense). Monetisering gjenstår under #252. Avatar 31–33 (deg og barna) avgjøres her.

## 2026-11-24 (økt 3)
- Språk etter land: appen får språk ut fra landet i profilen (NO norsk, SE svensk, DK dansk, DE/AT/CH tysk, ES/MX/AR/CO/CL spansk, FR fransk, ellers engelsk); før profilen er lagret brukes telefonens språk. Eget valg i Innstillinger → Språk (eller «Automatisk»).
- Teknikk: egen enkel løsning uten kodegenerering. `Text` i lib/l10n/l10n.dart erstatter Flutters Text og slår opp teksten (norsk er nøkkel) i assets/i18n/<språk>.json, med maler ({}) for tekster med tall/navn, og engelsk som reserve. MaterialApp får også språk (flutter_localizations) så «Tilbake» o.l. følger med.
- Alt er oversatt: menyer, innstillinger, troféer, nivåer, avatar-valg, geografi og alle 115 seed-spørsmål med svar. Navn på spillere, klubber og byer er ikke oversatt. Personvern og vilkår er bare på norsk og engelsk (øvrige språk viser engelsk).
- Oversettelsene lages i tools/i18n_ui.py og tools/i18n_questions.py; kjør `python tools/make_i18n.py` etter endringer. Ny norsk tekst i koden uten oversettelse vises på norsk.
- 31 tester grønne, flutter analyze rent. Ikke prøvd på telefonen (telefonen var ikke koblet til); APK er bygget.
- Neste: prøv språkene på telefonen (særlig lange tekster som kan bli kuttet), la morsmålsbrukere lese gjennom, og oversett juridisk tekst til de andre språkene.

## 2026-11-24 (økt 4)
- Mindre repetisjon (tilbakemelding fra testere): 618 spørsmål (før 115): 584 quiz + 34 sortering i 11 temaer. Nye temaer: Ligaer, Spillere og rekorder, Trenere, Kvinnefotball, Visste du at?. Alle oversatt til 6 språk (mange som maler i tools/i18n_questions.py). make_seed.py sjekker nå fasit, 2–4 alternativer og duplikater, og gir hvert spørsmål en fast `key`; make_i18n.py feiler hvis et spørsmål mangler oversettelse.
- Rettet faktafeil: Rosenborg slo Milan 2–1 på San Siro i 1996 (ikke Lerkendal).
- Bilder: 264 spillere (før 133), av dem 56 målvakter (før 26) og 8 kvinner; 132 stadioner (før 37). Alle CC BY/BY-SA/CC0/PD/«Attribution» fra Commons, fotograf og lisens lagret. Gått gjennom på kontaktark: 38 spillere og 12 stadioner fjernet (logoer/sponsorer, dårlig utsnitt, barn i bakgrunnen, usikker person). Hoppet over: se assets/media/skipped_extra.txt og skipped_stadiums.txt (10 spillere fikk ikke pakket inn pga. Wikimedia 429 – kan kjøres på nytt). Geografi-quizen har nå 132 steder. Assets totalt ca. 61 MB.
- Repetisjon: appen husker viste spørsmål/bilder/steder lokalt (lib/services/seen_history.dart, shared_preferences) og trekker uviste først til alt er brukt. Svaralternativene stokkes hver gang, og sorteringskortene starter i tilfeldig rekkefølge.
- Mer spenning (poeng/nivåer/troféer uendret): «Dagens utfordring» (10 spørsmål, like for alle samme dag), «3 PÅ RAD!»-merke, lett→vanskelig i hver runde, «Alt» blander temaene jevnt, nye bildespørsmål for stadioner (land og hjemmeklubb), kvinner og menn blandes ikke i svaralternativene.
- 41 tester grønne (nye i test/content_test.dart), flutter analyze rent. Ikke prøvd på telefon.
- Neste: fotballkyndig faktasjekk av nye spørsmål, hent de 10 manglende spillerbildene, vurder egen rangering for dagens utfordring når Supabase finnes.

## 2026-11-24 (økt 5)
- Beslutning: ingen kvinnefotball i spillet. Fjernet temaet «Kvinnefotball» (24 spørsmål, også ett i Norge-temaet), 8 kvinnelige spillerbilder og valget på hovedmenyen. Nå 593 spørsmål og 256 spillerbilder. analyze rent, 41 tester grønne.

## 2026-11-24 (økt 6)
- Supabase koblet til: prosjekt i London (eu-west-2), skjema kjørt (profiles, questions, scores med RLS), anonym innlogging slått på, rettigheter gitt kun til `authenticated`, slettepolicyer for egen profil/score. Kallenavn er ikke lenger unikt.
- Appen logger inn anonymt ved oppstart, lagrer kallenavn og land i `profiles` (lib/services/cloud.dart) og poeng i `scores`. «Slett all min data» sletter nå også serverraden (#243). Alt er best effort: uten nett eller nøkler virker appen som før.
- Spørsmålene leses fortsatt fra seed-filen (bryter `_serverQuestions` i question_repository.dart); seed.sql er ikke lastet opp.
- Konfig ligger lokalt i supabase.env.json (ikke i ODIN-filene). Kjør: flutter run --release --dart-define-from-file=supabase.env.json
- Verifisert mot serveren: anonym bruker kan lagre egen profil/poeng og slette dem, men ikke skrive poeng for andre.
- Neste: nasjonal rangering (#248) via view/Edge Function, vise vennenes plassering, evt. flytte statistikk til serveren.

## 2026-11-24 (økt 7)
- Rangering (#248): ny skjerm (lib/leaderboard_screen.dart) med fane for landet ditt og Verden, topp 50 etter samlet poengsum, egen plassering uthevet (og vist under listen hvis du ikke er på topp 50). Åpnes med pokalknappen ved siden av tannhjulet på hovedmenyen.
- Server: funksjonene `leaderboard` og `leaderboard_me` (kun innloggede). `scores.mode` godtar nå alle spillmoduser.
- Alle moduser (regler, sortering, bilde, geografi) sender poeng til serveren via Stats.record (Cloud.submitScore). Verifisert mot serveren med testbrukere (ryddet bort etterpå).
- Svakhet: klienten kan i prinsippet sende falske poeng. Før lansering bør poeng valideres på serveren (Edge Function) eller begrenses per runde.
- Neste: gruppe/venner med egen rangering, evt. ukentlig/daglig liste; flytte statistikk til serveren.

## 2026-11-24 (økt 8)
- Grupper med venner: fanen «Venner» i Rangering (lib/groups_view.dart). Lag en gruppe (får en seks-tegns invitasjonskode), bli med med kode, se gruppens rangering etter samlet poengsum, kopier invitasjon og forlat gruppen. Maks 10 grupper per bruker og 50 medlemmer per gruppe; tom gruppe slettes automatisk.
- Server: tabellene `groups` og `group_members` (RLS på, ingen direkte tilgang) og funksjonene create_group, join_group, leave_group, my_groups og group_leaderboard (security definer; kun medlemmer ser en gruppes rangering). Sletter du profilen din forsvinner medlemskapene automatisk.
- Verifisert mot serveren med tre testbrukere (lage, bli med, feil kode, utenforstående ser ingenting, forlate, opprydding). 41 tester grønne, analyze rent.
- Neste: dele invitasjon via telefonens delemeny (krever share_plus), «se hvor vennene ligger på alle lister» (#-vision), egen dagslister for gruppen, og server-validering av poeng.

## 2026-11-24 (økt 9)
- Poengvalidering på serveren: klienter kan ikke lenger skrive rett i `scores` (insert-rettighet og policy fjernet). Poeng sendes via funksjonen `submit_score(modus, poeng)` som sjekker: kjent spillmodus, poeng mellom 1 og makspoeng for modusen (20 for regler/sortering/bilde, 50 for geografi), minst 20 sekunder siden forrige runde og maks 150 runder per døgn.
- Verifisert mot serveren: direkte insert avvist, for høye poeng, ukjent modus, 0 poeng og for rask innsending avvist; gyldige runder lagret.
- Begrensning: serveren kjenner ikke svarene (spørsmålene ligger i appen), så en som kjenner API-et kan fortsatt sende maks poeng for hver runde, men bare ca. 3 runder i minuttet og 150 per døgn. Full sikring krever at spørsmål og fasit sjekkes på serveren (spørsmål i Supabase + Edge Function), særlig før 1v1.
- Appen sender poeng via Cloud.submitScore; gamle saveScore er fjernet.

## 2026-11-24 (økt 10)
- Serverstyrt poengberegning for regler-quiz og sortering: appen sender svarene (valgt tekst pr. spørsmålsnøkkel), og funksjonen `submit_round` på serveren regner ut poengene selv (+2 riktig, −1 feil). Valgt løsning: Postgres-funksjon i stedet for Edge Function (samme sikkerhet, atomisk lagring, ingen egen utrulling).
- Fasiten ligger som hash (10 tegn av md5(nøkkel:riktig svar)) i `quiz_answers` – klienter kan ikke lese den, og svaret står ikke i klartekst. Genereres med tools/make_answers.py (supabase/answers.compact.txt/answers.sql); skjema og funksjoner i supabase/validate_rounds.sql. Må lastes på nytt når spørsmål endres.
- Regler: ukjent spørsmål/feil modus avvises, 1–12 spørsmål unike pr. runde, samme spørsmål gir poeng bare én gang pr. døgn, minst 20 s mellom runder, maks 150 runder pr. døgn.
- Geografi og bildequiz bruker fortsatt `submit_score` med tak (20/50 pr. runde); serverstyrt sjekk av disse krever steder/medier i Supabase.
- Verifisert mot serveren: 8 riktige + 2 feil ga 14, for rask/ukjent nøkkel/feil modus avvist, sortering ga riktig poeng, fasiten kan ikke leses og direkte skriving er stengt. Engangs-lasterfunksjonen er slettet.
- Neste: geografi (steder med fasitkoordinater) og bildequiz på serveren; flytte spørsmålene til Supabase før 1v1.

## 2026-11-24 (økt 11)
- Serverstyrt poengberegning også for geografi og bildequiz. Geografi: appen sender nålen (lat/lon, eller tom når tiden går ut) pr. sted; funksjonen `submit_geo` regner avstand (haversine) mot serverens koordinater (`geo_places`) og gir 5/3/2/1/−1 poeng som i appen. Bildequiz: appen sender bilde, spørsmålstype (name/country/club) og valgt tekst; `submit_photo` sjekker mot `photo_answers` (908 svar). Begge bruker samme vakt som regler/sortering (`round_guard`: 20 s mellom runder, 150 runder pr. døgn) og gir poeng bare én gang pr. sted/bilde pr. døgn (`question_log`).
- Den gamle takbaserte `submit_score` og Cloud.submitScore er fjernet; alle poeng på serveren kommer nå fra serverberegnede runder. Verifisert mot serveren (geo 8 poeng fra 0 km/55 km/333 km/feil/tom nål, gjentatt sted 0 poeng, ukjent sted og feil modus avvist, foto 3 poeng). Fasiten kan ikke leses av klienter.
- Fasitdata lages av tools/make_media_answers.py (supabase/geo_places.tsv og photo_answers.tsv), SQL i supabase/validate_geo_photo.sql. Lastes på nytt når steder/bilder endres (engangslaster beskyttet med tilfeldig kode, slettet etterpå).
- Merk: Et forsøk på en generell «kjør SQL»-funksjon ble avslått av verktøyet (med rette); i stedet brukes smale lastere som bare fyller to tabeller.
- Neste: flytte spørsmålene til Supabase (nødvendig før 1v1), og vurdere ukentlig/daglig liste.

## 2026-11-24 (økt 12)
- Spørsmålene ligger nå i Supabase (593 rader i `questions`, unik `key`, `active`-flagg; supabase/questions.sql). Appen leser dem slik: lagret kopi fra forrige gang → ellers spørsmålene som følger med i appen; i bakgrunnen (én gang pr. oppstart) hentes oppdatert liste fra Supabase og lagres lokalt. Nye eller rettede spørsmål når brukerne uten ny apputgave, og appen virker offline.
- `submit_round` sjekker nå svarene direkte mot `questions` (fasit-hash-tabellen `quiz_answers` og tools/make_answers.py er ikke lenger nødvendig; tabellen er slettet). Gamle `submit_score` er slettet.
- Oppdatere spørsmål: kjør `python tools/make_seed.py` (lager assets/seed/questions.json og supabase/seed.sql med «on conflict (key) do update») og kjør supabase/seed.sql i Supabase SQL Editor. Fjern et spørsmål ved å sette `active = false`.
- Verifisert: 593 rader identiske med lokal seed (0 avvik), innlogget kan lese, uinnlogget ikke; regler (7 riktig + 3 feil = 11) og sortering (2 riktig + 1 feil = 3) gir riktig poeng mot den nye tabellen; engangslasteren er slettet.
- Merk: `correct` er lesbar for innloggede brukere (appen trenger den for umiddelbar tilbakemelding), så en som vil juksemessig kan lese fasiten; poengvalidering hindrer likevel at poeng sendes uten gyldige spørsmål, maks 150 runder/døgn og én poeng-gang pr. spørsmål pr. døgn. For 1v1 må serveren dele ut spørsmål uten fasit og sjekke svar selv.
- Oversettelser: spørsmål som legges til i Supabase mangler oversettelse til sv/da/de/es/fr til de legges i tools/i18n_questions.py (appen viser norsk) – egen oppgave.
- Neste: 1v1 med serverstyrte spørsmål, oversettelser for nye spørsmål fra Supabase, ukentlig/daglig liste.

## 2026-11-24 (økt 13)
- 1v1 (#250) over nett med Supabase, serverstyrt: kortet «1v1» på hovedmenyen (lib/duel/). «Finn motstander» (hurtigmatch), «Utfordre en venn» (kode på 5 tegn) og «Bli med med kode». To spillere får de samme ti regelspørsmålene (lett til vanskelig), 15 sekunder per spørsmål; riktig svar 10 poeng + opptil 5 for fart, feil/tom tid 0; høyest poeng vinner, ved likt vinner den raskeste. Nedtelling synkronisert mot serverklokka, live fremdrift og poeng for motstanderen (Supabase Realtime + polling hvert 2. sekund), seier/tap/uavgjort-skjerm, «forlat kampen» og at en kamp avsluttes 60 sekunder etter at motstanderen er ferdig og den andre har sluttet. Seier/tap teller i statistikken og låser opp 1v1-troféene.
- Server (supabase/duels.sql): tabellene duels og duel_answers (kun lesing av egne oppgjør, ingen skriving fra appen), funksjonene duel_find/create_private/join/cancel/get/questions/answer. Serveren trekker spørsmålene, regner tid og poeng og avgjør vinneren. Maks 40 oppgjør per døgn per bruker. 1v1-poeng teller ikke på rangeringslistene (hindrer juks/samarbeid).
- Ende-til-ende-test mot serveren med to testbrukere: python tools/test_duel.py (18 kontroller, alle OK; ryddes bort etterpå).
- Hovedmenyen justert så seks kort fortsatt får plass uten å rulle på 360 x 760 (mindre logo og mellomrom); tester oppdatert. 45 tester grønne, analyze rent.
- Personvernteksten rettet: tidligere sto det at alt bare lagres på enheten; nå beskriver den at kallenavn, land, poeng og 1v1-resultater lagres hos Supabase (London), at avatar/XP/nivå/troféer bare er på enheten, anonym innlogging og at «Slett all min data» sletter serverdata. Må uansett gjennom juridisk gjennomgang.
- Kjent begrensning: `correct` er lesbar for innloggede (appen trenger den i solo-modus), så en tekniker kan slå opp fasit i 1v1; samme data ligger i appen. Reell sikring krever at solo og 1v1 sjekkes uten at fasit sendes til klient.
- Neste: prøve 1v1 med to telefoner/venn, avgjøre om duell-seire skal gi XP/rangering, og oversettelse av nye spørsmål.

## 2026-11-24 (økt 14)
- «Del appen» i Innstillinger (lib/share_screen.dart): viser en QR-kode som vennene kan skanne, lenken under, og «Kopier lenke» (kopierer en invitasjonstekst med lenken). Lenken er som standard appens side i Google Play (`https://play.google.com/store/apps/details?id=no.ballbrain.ball_brain`) og kan byttes ved bygging med `--dart-define=APP_SHARE_URL=https://...` (f.eks. en nettside som sender iPhone-brukere til App Store og Android-brukere til Google Play). Pakken qr_flutter er lagt til; oversatt til alle språk; 3 nye tester.
- Merk: Lenken virker først når appen er publisert i Google Play. Det finnes ingen App Store-lenke ennå (krever eget nettsted/lenke når iOS-versjonen er ute).

## 2026-11-24 (økt 15)
- Prosjektet er lagt ut offentlig på GitHub: https://github.com/Craszus/Ball-Brain (første commit, gren main). Sjekket på forhånd at det ikke ligger nøkler, passord eller e-postadresser i filene; supabase.env.json er i .gitignore. Commit-adressen er GitHubs noreply-adresse, ikke en privat e-post.
- Åpne punkter: velg lisens (uten lisens har andre ikke lov til å gjenbruke koden), og vurder igjen avatar 31–33 (ligner deg og barna) siden repoet er offentlig.

## 2026-11-24 (økt 16)
- Varsel om ny versjon: ved oppstart (bare Android, ikke i feilsøking) spør appen GitHub om siste utgave (`releases/latest`). Står det et høyere byggnummer enn det som er installert («Bygg N» i utgavebeskrivelsen), vises dialogen «Ny versjon tilgjengelig» med «Last ned» (åpner APK-en i nettleseren; Android spør så om installasjon) og «Senere». I Innstillinger finnes «Se etter oppdatering» som også viser installert versjon. Koden: lib/services/update_check.dart og lib/update_prompt.dart; 8 nye tekster på alle språk; 5 nye tester (tolking av utgavesvaret, dialogen).
- Automatisk bygg ved push (forberedt, ikke aktivert): .github/workflows/android.yml kjører analyse og tester, bygger signert APK med byggnummer = kjøringsnummer og oppdaterer utgaven «siste-bygg» (QR-lenken /releases/latest). Krever fire GitHub-hemmeligheter (Supabase-adresse og -nøkkel, signeringsnøkkel og passord); legges inn med tools/set_github_secrets.ps1 som Jon kjører selv.
- Signering: egen nøkkel i C:\Users\jbi_2\.ballbrain-signing\ (utenfor repoet; android/key.properties er ignorert av git). Android-bygget bruker den når key.properties finnes. Sikkerhetskopier nøkkelen: mister vi den, kan ikke installerte apper oppdateres.
- OBS: telefonen har en versjon signert med debug-nøkkel. Den første versjonen signert med den nye nøkkelen kan ikke installeres over den: avinstaller først (lokal fremgang og anonym innlogging forsvinner).

## 2026-11-24 (økt 17)
- Utfordringer til venner, etter mønster fra Logica: knapp «Utfordre til 1v1» ved hver venn i en gruppe. Utfordringen spilles når det passer (innen 48 timer); begge får de samme 10 spørsmålene, serveren måler tid og avgjør vinner. 1v1-skjermen viser listen «Utfordringer»: Spill / Avslå (innkommende), Din tur / Venter på (egne), Seier/Tap/Uavgjort og avslåtte, med «Fjern»/«Avslutt».
- Varsel i appen: «Du er utfordret!» ved oppstart (Spill nå / Senere / Avslå) og banner mens appen er åpen (ny utfordring, avslag, resultat klart). Innstillinger: «Ta imot 1v1-utfordringer» (av: ingen kan utfordre deg).
- Server (supabase/challenges.sql): modus live/challenge, status declined, accepts_challenges på profilen, create_challenge / duel_start_mine / my_duels / duel_decline / duel_remove / set_accepts_challenges. Bare venner i samme gruppe kan utfordres; maks 5 åpne, én åpen pr. venn, 40 pr. døgn. python tools/test_duel.py: 38 kontroller OK mot serveren.
- Push når appen er lukket: serverkoden er forberedt etter Logica (supabase/push.sql, push_duel_trigger.sql, functions/notify-duel), men IKKE kjørt eller testet. Krever Firebase-prosjekt og tjenestekontonøkkel fra Jon (docs/PUSH.md).
- 58 tester grønne, analyze rent. Ikke prøvd på telefon.

## 2026-11-24 (økt 18)
- Utgivelser gjøres nå som i Logica: `python tools/release.py` øker byggnummeret, bygger signert APK lokalt og oppdaterer GitHub-utgaven «siste-bygg» med gh. Appen varsler om ny versjon. GitHub Actions-flyten og hemmelighetsskriptet er fjernet (ingen nøkler trenger å ligge på GitHub). Erstatter punktet om automatisk bygg ved push i økt 16.

## 2026-11-24 (økt 19)
- 1v1: ferdige utfordringer vises nå som resultatkort med farge og ikon: SEIER (gull, pokal), TAP (rødt, pil ned) og UAVGJORT (grå, håndtrykk), motstanderen under og stillingen stort til høyre (egen poengsum først).
- Analysen er uten feil og 59 tester går gjennom. Ikke sett på telefon ennå, ikke committet og ikke sendt ut.
- Neste: Jon ser kortene på telefonen; ny utgave sendes ut når Jon ber om det.

## 2026-11-24 (økt 20)
- 1v1-historikken er gjort om etter Jons valg (forslag C, men bare siste motstander): 1v1-menyen viser ett kort med stillingen mot siste motstander, formmerker og siste resultat. «Se historikken» åpner et eget vindu med alle kamper samlet per motstander (lib/duel/duel_history.dart). Erstatter resultatkortene fra økt 19.
- Server: my_duels gir nå også motstander-id og sluttidspunkt (supabase/challenges.sql, kjørt i SQL Editor), så like kallenavn ikke blandes. Historikken dekker de siste 14 dagene.
- Analyse uten feil, 60 tester og python tools/test_duel.py OK. Ikke prøvd på telefon, ikke committet eller sendt ut.

## 2026-11-24 (økt 21)
- Dagens utfordring har fått egen rangering (#281): daglig liste og ukessum (mandag–søndag), for landet, verden og venner (alle i gruppene dine). Rangert etter antall riktige, deretter kortest tid. Bare første forsøk teller; norsk døgn.
- Serveren (supabase/daily.sql, kjørt i SQL Editor) velger dagens ti spørsmål, gir ett forsøksmerke pr. dag og teller de riktige selv. python tools/test_daily.py: alle kontroller OK.
- Appen: lib/services/daily.dart, lib/daily_board_screen.dart, knapp på resultatskjermen og i Rangering. Uten nett spilles lokale spørsmål uten rangering. Personvernteksten nevner nå resultatene.
- Ikke prøvd på telefon, ikke committet eller sendt ut.

## 2026-11-24 (økt 22)
- Klubber og klubbkamp bygget: gruppene heter nå klubber, med eget skjold og farger (lib/club/). Klubbkamp 3 mot 3 eller 5 mot 5: utfordringskode, avspark, frist 3 eller 5 min, 10 sek pr. spørsmål, lagkamerater får forskjellige spørsmål, størst samlet pott vinner. Inngang fra 1v1-menyen og Rangering → Klubber.
- Server: supabase/clubs.sql kjørt. python tools/test_clubs.py (tar vel ett minutt): alle kontroller OK med to klubber à 3.
- Dagens utfordring: hver spiller får egen rekkefølge på spørsmål og svar.
- Push-varsler som i Logica: appkoden, bryteren «Varsler», push_tokens (supabase/push.sql kjørt), utvidet Edge-funksjon og SQL for klubbvarsler. IKKE aktivt: Jon må lage Firebase-app og legge inn nøkkelen selv (docs/PUSH.md); funksjonen er ikke utgitt og ikke testet.
- Analyse uten feil, 68 tester grønne, release-APK bygger. Ikke installert på telefon, ikke committet eller sendt ut.
- Rydding: noen tomme testklubber fra tidligere testkjøringer ligger igjen i databasen (uten medlemmer).
- Neste: Firebase, installere og teste med flere telefoner, deretter klubbtabell og klubbserie innad.

## 2026-11-24 (økt 23)
- Firebase-prosjektet «Ball Brain» (ball-brain) opprettet uten Analytics og Gemini, Android-appen no.ballbrain.ball_brain registrert. google-services.json ligger i android/app/ (utelatt fra git), og release-APK bygger med den.
- Gjenstår: Jon lager tjenestekontonøkkelen og legger den inn som FCM_SERVICE_ACCOUNT i Supabase. Deretter utgir Claude notify-duel, kjører utløserne og tester på telefon.
- Nøkkelen er lagt inn av Jon. Edge-funksjonen notify-duel er utgitt (JWT-krav står på). Utløser-SQL (supabase/push_triggers.sql) venter på at Jon limer inn anon-nøkkelen og kjører den.

## 2026-11-25
- 1v1-knappen heter nå «Kamper» (undertekst «1v1 og klubbkamp»); skjermen har 1v1 og Klubbkamp som to valg øverst.
- Rangeringen ligger inne i «Statistikk og troféer» (din plass i landet og verden + lister); pokalknappen åpner statistikken.
- Spillknappene på hovedmenyen er litt lavere, med mer luft mellom.
- 69 tester grønne, analyse uten feil. Ikke committet eller sendt ut. Varslene venter fortsatt på anon-nøkkelen i push_triggers.sql.
- Underteksten på «Kamper»-knappen er fjernet (ingen tekst under navnene i hovedmenyen). Installert på telefonen.

- 2026-11-25: Utløserne er på. Prøvevarsel: databasen kaller funksjonen (service_role manglet tabellrettigheter, nå gitt i supabase/push.sql), men sendingen feiler fordi FCM_SERVICE_ACCOUNT ikke inneholder nøkkelfilen. Jon må legge den inn på nytt; deretter ny test.
- 2026-11-25: Nytt prøvevarsel: hemmeligheten var oppdatert, men inneholdt kodeeksemplet fra Firebase-siden («var admin …») i stedet for nøkkelfilen. Testdata slettet. Venter på at Jon laster ned nøkkelfilen og limer inn innholdet.
- Ny push-test 25.11: FCM_SERVICE_ACCOUNT inneholdt bare private_key-feltet, ikke hele nøkkelfilen (JSON.parse feiler). Neste: legg inn hele .json-filen (starter med {) og test igjen. Testdata ryddet bort.
- Push virker (25.11): hele nøkkelfilen er lagt inn, og varselet «Du er utfordret!» kom fram til telefonen med appen lukket. Testdata slettet. #291 krysset av. Ikke testet: klubbkamp-varsler. Ikke utgitt til brukere ennå.
- Gitt ut bygg 3 (25.11) til brukerne via GitHub «siste-bygg»: kamphistorikk, daglig utfordring, klubber og klubbkamp, «Kamper»-menyen og pushvarsler. Analyse uten feil, 69 tester grønne. Kildekoden lagt på GitHub.
- Klubbtabell og klubbserie (#293) bygget: supabase/leagues.sql kjørt, python tools/test_clubs.py ALT OK. Testreklame lagt inn (lib/services/ads.dart, lib/ui/ad_flow.dart): dobbel XP på resultatskjermen. Analyse uten feil, 73 tester grønne. Installert på telefonen; ikke committet eller gitt ut. #270 står åpen (premium og ekte annonser mangler).
- App-ikonet har fått ca. 30 % større logo (assets/brand, Android og iOS regenerert). Installert på telefonen; ikke committet eller gitt ut.
- Gitt ut bygg 4 (25.11) via GitHub «siste-bygg»: klubbtabell, klubbserie, testreklame (dobbel XP) og større logo på app-ikonet. Analyse uten feil, 73 tester grønne.

- Testreklamen strammet inn: tilbys hver 3. runde med poeng, maks 3 per dag og maks 60 bonus-XP per dag; knappen viser hvor mye XP man får. 74 tester grønne. Ikke gitt ut ennå.
- Ball Brain Pro klargjort (testmodus): Pro-skjerm, ingen annonser, statistikk per tema, tren på bommene, 4 pakker à 15 spørsmål, 4 nye klubbskjold (club_set_look oppdatert i Supabase), avatarrammer og titler. 81 tester grønne, installert på telefonen. Ikke committet eller gitt ut.
- Quizkveld bygget (lib/party/, supabase/quiznight.sql kjørt, python tools/test_quiznight.py ALT OK) og prøvd på telefonen med to testdeltakere. 16 nye pokaler, «Ny pokal» og «Til hovedmenyen» på resultatskjermen, innstillinger i grupper, ryddet menyer. 87 tester grønne. Ikke committet eller gitt ut.
- Gitt ut bygg 5 (25.11) via GitHub «siste-bygg»: quizkveld, Ball Brain Pro (testmodus), strammere testreklame, nye pokaler, ryddigere innstillinger og menyer. Analyse uten feil, 87 tester grønne.
- Etter bygg 5: personvernteksten og vilkårene oppdatert (norsk og engelsk), 16 pokalbilder laget i Blender, dagens utfordring på forsiden, «Fotballquiz», varsel på «Kamper» (prøvd på telefonen med testutfordring, slettet etterpå), og appen sjekker utfordringer hvert 30. sekund. 90 tester grønne. Ikke committet eller gitt ut.
- Merk: sanntidsvarslingen ga ikke utslag da testutfordringen ble lagt inn mens appen var åpen; årsaken er ikke undersøkt.

## 2026-11-25 (utgivelse bygg 6)
- Gitt ut bygg 6 på GitHub (`siste-bygg`): oppdatert personverntekst og vilkår, 16 nye pokalbilder, dagens utfordring på forsiden, «Fotballquiz» og gult kort på «Kamper» ved utfordringer.
- Før utgivelsen: analyse uten feil, 90 tester grønne, ingen treff på nøkler eller passord i endringene.
- Ikke prøvd på telefon: personvernteksten, de nye pokalene i appen, varsel om klubbkamp og oppdatering via «Last ned».
- Neste: prøve oppdateringen på telefonen; juridisk gjennomgang og kontaktadresse før lansering (#271).

## 2026-11-25 (etter bygg 6)
- Fjernet Ball Brain-logoen fra resultatskjermen etter dagens utfordring (de andre spillmodusene har den fortsatt). 90 tester grønne. Ikke lagret på GitHub eller gitt ut.
- «Slik fungerer det» ligger nå sammenfoldet i alle modusmenyene og på 1v1-fanen i «Kamper» (lib/ui/rules_card.dart). 90 tester grønne, sett på telefonen. Ikke lagret på GitHub eller gitt ut.

## 2026-11-25 (utgivelse bygg 7)
- Bygg 7: logoen fjernet etter dagens utfordring, og «Slik fungerer det» er sammenfoldet. 90 tester grønne.
- GitHubs utgave-API ga serverfeil (500/502) i en periode. APK og beskrivelse for bygg 7 kom opp i `siste-bygg` på et senere forsøk; filen er kontrollert mot lokal bygging (samme SHA-256).

## 2026-11-25 (opprydding i oppgaver og frister)
- Krysset av det som er laget: #250, #272, #278, #279, #294, #298, #299, #304 (resten av den ligger i #305) og #306.
- Nye frister: #252 2026-12-16, #251 2026-12-17, #253 2026-12-21. MVP-målet 21. desember; målet i Odin må endres der.
- #277 står åpen: 593 spørsmål av målet «over 600».
- Senere samme dag: MVP-målet flyttet til 15. januar 2027. Odin tok med avkryssningene, men satte fristene tilbake til de gamle datoene, så mål og frister må endres i Odin.

## 2026-11-26 (gjennomgang med to Fable-agenter)
- Faktasjekk: 9 sikre feil, 11 tvilsomme og 17 småting (docs/granskning/FAKTASJEKK.md, utenfor git). Mange skyldes VM 2026.
- Kodegjennomgang: docs/granskning/KODEGJENNOMGANG.md. Kontroll mot databasen avkreftet K2, K3 og K4. Gjenstår bl.a.: SQL som mangler i repoet, GitHub-oppdateringssjekken må ut av Play-bygget, 1v1-utkasting av treg spiller, dobbelttrykk i quizen.
- Ingenting er rettet ennå. Neste: velge hva som skal rettes.
- Rettet etter gjennomgangen: 9 sikre og de fleste tvilsomme spørsmålsfeilene (23 spørsmål utgår i Supabase, 24 nye eller endrede, 593 aktive), to stadionbilder fjernet (Goodison Park og Allianz Stadium), Alfheim heter Romssa Arena (Alfheim).
- Fem spillerfeil rettet: fasit vises og dobbelttrykk teller ikke (fotballquiz og sortering), treg 1v1-spiller kastes ikke ut (kontrollert mot serveren), tilbake under «Finn motstander» rydder, tapt kvittering i 1v1 avbryter ikke kampen, varsel før man går ut av dagens utfordring. SQL i supabase/fixes_2026_11_26.sql er kjørt.
- 92 tester og supabase-testen for 1v1 grønne. Ikke gitt ut og ikke lagret på GitHub.
- Ikke gjort: småting i faktasjekken (kategorier, nesten-duplikater m.m.), Estadio Azteca, og kodefunnene utover de fem (bl.a. GitHub-oppdateringssjekken før Google Play).

## 2026-11-26 (utgivelse bygg 8)
- Bygg 8 gitt ut: rettede spørsmål og de fem spillerfeilene. `tools/release.py` virket igjen. 92 tester grønne.
- Neste: prøve oppdateringen på telefonen; fjerne GitHub-oppdateringssjekken fra Play-versjonen før lukket test.

## 2026-11-26 (liten skjerm)
- Tester med Huawei P10 Lite måtte rulle for å se fjerde svaralternativ og så tilbake for å se bildet.
- Bildequizen får nå plass på én skjerm: svarene står to og to, og bildet tilpasser seg høyden som er igjen.
- Svarknappene i Fotballquiz, 1v1, klubbkamp og quizkveld er mindre på lave skjermer.
- 95 tester grønne. Kontrollert med tegnede skjermbilder i 360 × 640, ikke på en slik telefon.
- Neste: gi ut ny utgave når Jon sier ja, og la testeren prøve.

## 2026-11-26 (nettbrett)
- Nettbrett (korteste side minst 600): hele appen tegnes større (opptil 1,5 ganger), og innholdet holdes samlet midt på skjermen (lib/ui/tablet.dart). Mobiler er uendret.
- Forsiden har to kolonner når skjermen ligger på tvers. Kartet bruker fortsatt hele bredden. Troféene står tre i bredden.
- 100 tester grønne. Kontrollert med tegnede skjermbilder, ikke på et ekte nettbrett (kartet er ikke tegnet).
- Ikke gitt ut ennå (sammen med rettingen for små skjermer).
- Justert etter ønske: mer luft mot kantene på stående nettbrett og litt lavere knapper på forsiden der. 100 tester grønne.
- Forsiden på stående nettbrett: større logo, tittel og gult nivåkort, og dermed lavere grønne knapper. 100 tester grønne.

## 2026-11-26 (ny tidsplan)
- Alle frister flyttet til 1. kvartal 2027. Forslag: #252 29. januar, #251 26. februar, #253 og MVP-mål 31. mars. Ført i PROJECT.md; må endres i Odin.

## 2026-11-26 (Pro i menyene og fotballskole)
- Pro har fått av/på-bryter i Innstillinger. «Tren på bommene» og spørsmålspakkene ligger nå i Fotballquiz-menyen, statistikk per tema under Statistikk, tittel og ramme på profilen (#305).
- 101 tester grønne. Ikke prøvd på telefon og ikke gitt ut.
- Fotballskolen er ført som fire nye oppgaver. Neste: lage en liten prøveleksjon (offside på banen) som Jon kan se på.
- PRO-merke øverst til høyre på det gule nivåkortet (forsiden og profilen) når Pro er på. 102 tester grønne.
- Fotballskolen vurdert av en Fable-agent: forslag i docs/FOTBALLSKOLE.md (fem leksjoner, banen som scene for alle oppgaver, «Du er dommeren», prøveleksjon om offside). Ikke vedtatt ennå.

## 2026-11-26 (dagens utfordring)
- Feil: nye forsøk på dagens utfordring ga XP, så man kunne få full pott etter å ha sett fasiten. Nå er alle forsøk etter det første bare øving: ingen XP, rekorder, pokaler eller poeng til serveren.
- Regnes som spilt når man har svart på ett spørsmål, eller når serveren ikke gir nytt forsøk. Gamle appversjoner har fortsatt feilen til de oppdateres.

## 2026-11-26 (bygg 9)
- Gitt ut bygg 9: rettingen for dagens utfordring, Pro-bryter og PRO-merke, nettbrett og små skjermer. 103 tester grønne, ingen nøkler funnet i endringene.
- Neste: testeren med P10 Lite prøver igjen, et nettbrett prøves, og eventuelt prøveleksjonen i Fotballskolen.

## 2026-11-26 (Fotballskolen)
- Laget «Fotballskolen – Forstå spillet»: fem leksjoner (Banen, Ute eller inne?, Offside, Frispark/straffe/kort, Dommerteamet og VAR) med bane sett ovenfra, trykk på spiller, sett merke og velg svar. Ingen XP; stempel og fløytemerke lagres på telefonen.
- Nytt fra 2026/27 (nedtelling ved innkast/målspark, VAR på andre gule kort og valgfritt hjørnespark) kontrollert mot theifab.com. Resten av reglene bør leses av en regelkyndig.
- 110 tester grønne. Ikke prøvd på telefon, ikke gitt ut. Leksjonene finnes foreløpig bare på norsk.

## 2026-11-27 (Fotballskolen på forsiden)
- Flyttet Fotballskolen til et rundt symbol øverst, ved siden av pokalen. «Kamper» har full bredde igjen. 110 tester grønne.
- Gjort de tre symbolene øverst på forsiden mindre (44 px) og tettere.
- Avataren på forsiden er 20 % større (62 til 74).
- Stripen bak symbolene øverst på forsiden er 25 % lavere.
- Installert på telefonen (2026-11-27). Forsiden og Fotballskolen (meny og første oppgave i «Ute eller inne?») kontrollert med skjermbilder.

## 2026-11-27 (mer i Fotballskolen)
- Seks nye leksjoner: Keeperen, Hands, Posisjoner, Tabell og turnering, Fotballspråket og Store øyeblikk (nå 11 i alt).
- Pasningen spilles av som animasjon etter svaret (trykk på banen for å se den igjen).
- «Dagens tre»: tre gamle oppgaver, bom først. Lagres bare på telefonen.
- Etter en quizrunde med bom på et regelspørsmål: «Lær dette i Fotballskolen».
- Svarene stokkes nå (riktig svar sto ofte øverst). 113 tester grønne. Ikke installert eller gitt ut, ikke oversatt, og regler og historiske fakta er ikke kontrollert av en fagkyndig.

## 2026-11-27 (tegneserieprøve)
- Prøve på tegneserieanimasjon: Maradonas raid i 1986 (lib/school/moment_scene.dart), vises etter svaret i «Store øyeblikk». Generiske figurer uten ansiktslikhet eller merker. Ikke vedtatt, ikke installert, teksten i scenen bare på norsk.
- Installert på telefonen med tegneserieprøven (2026-11-27).
- Stilprøve (2026-11-27): én tegneserierute (mellom humorstripe og superheltstil), vist som bilde. Ikke lagt inn i appen.
- Fire tegneserieruter av Maradona-raidet laget lokalt med ComfyUI (Qwen Image Edit 2511, forbilde fra Jon), lagret i docs/tegneserie/. Ikke lagt inn i appen ennå.
- Samme fire ruter laget på nytt med Krea 2 Turbo, med fartsstreker (docs/tegneserie/maradona_krea_*.webp). Jon har ikke valgt mellom Qwen og Krea ennå.
- Krea-rutene laget på nytt med bare lette bevegelsesstreker (erstatter de forrige maradona_krea_*.webp).

## 2026-11-27 (levende tegneserie)
- Maradona-raidet satt sammen til en tegneserie i fire ruter (lib/school/comic_screen.dart, assets/comics/): rutene smeller inn, kameraet zoomer sakte, med tekstrute, snakkebobler og lydord på 7 språk. Åpnes etter svaret i «Store øyeblikk».
- Den tidligere tegnede animasjonen er fjernet. 115 tester grønne. Ikke installert eller gitt ut.
- Tegneserien vises nå som en stripe: alle fire rutene på én side på «avispapir», trykk på en rute for å se den stor. 115 tester grønne.
- Knappen «Se den virkelige spilleren» under tegneserien viser Maradona-bildet fra Gjett spilleren, med kreditering. Bildet er merket «Public domain» med ukjent fotograf på Commons: kontroller dette i den juridiske gjennomgangen. 115 tester grønne, ikke installert.
- Rettet: bildet av den virkelige spilleren ble kuttet på sidene (halve ansiktet). Vinduet viser nå hele det kvadratiske bildet. 115 tester grønne.
- Installert på telefonen (2026-11-27) med tegneseriestripen, bildeknappen og Fotballskolen.
- Laget de fem andre tegneseriene i «Store øyeblikk» (Norge–Brasil 1998, CL-finalen 1999, Panenka 1976, Iniesta 2010, Brasil–Tyskland 2014), fire ruter hver, så alle seks historiske spørsmål har sin egen (lib/school/comics.dart). Tekster på 7 språk. Ekte bilde lenkes for Maradona, Flo, Solskjær og Iniesta (bildene fulgte allerede med appen). 118 tester grønne. Ikke installert eller gitt ut.
- Neste: Jon ser over rutene og tekstene; faktasjekk (#385) og juridisk vurdering av likhet med virkelige spillere.

- Annonsetilbudet kommer nå som eget popup-vindu på resultatskjermen (etter eventuell nivåfeiring). «Ikke nå» lukker vinduet, og knappen blir liggende. Hyppigheten er uendret (hver tredje runde). Fortsatt bare testannonse. 120 tester grønne; ikke testet på telefonen.
- Installert på telefonen 2026-11-27 (popup-annonse og de fem nye tegneseriene). Ikke gitt ut.
- Fotballskolen (#385): leksjonstekstene oversatt til en, sv, da, de, es og fr (tools/i18n_school.py). Faktasjekk gjort av Claude: ingen feil funnet; 2026/27-endringene sjekket mot søk, resten mot egen kunnskap. Gjenstår: fotballkyndig og morsmålsbrukere. 123 tester grønne, også tysk og fransk på liten skjerm.
- Tegneseriene: foreløpig vurdering av rettigheter i docs/granskning/ (ikke i git). Ikke avgjort om de skal med i neste utgave.
- Beslutning: tegneseriene tas med i neste utgave. Ikke gitt ut ennå.
- Byttet sju spillerbilder med ukjent fotograf eller tvilsom «public domain»-merking (Maradona, Pelé, Gerd Müller, Beckenbauer, Eusébio, Bobby Moore, Chilavert) til CC-lisensierte bilder fra Wikimedia Commons med oppgitt fotograf. Utsnitt satt for hånd. Ikke kjør tools/fetch_commons.py uten å ta vare på disse (den skriver players.json på nytt).
- Installert på telefonen med oversatt Fotballskole og de nye spillerbildene. Ikke gitt ut.
- Gitt ut som bygg 10 (2026-11-27): Fotballskolen med oversettelser og tegneserier, annonsevindu og nye spillerbilder. 123 tester grønne.
- Strøm: nettsjekkene på tidtaker (1v1, klubb, quizkveld, forsiden) hoppes over når appen ligger i bakgrunnen, og pulseringen på «Kamper» stopper etter fem pulser. 125 tester grønne. Ikke installert eller gitt ut. Målt før endringen: ca. 0,5 % av én kjerne på forsiden i ro, nær null i bakgrunnen.
- Strømendringene installert på telefonen. Ikke gitt ut.
- Gitt ut som bygg 11 (2026-11-27): strømendringene. 125 tester grønne.
- Sikkerhetskopi av signeringsmappen lagt på en annen disk i samme PC og kontrollert. Gjenstår: en kopi utenfor PC-en.
- Sikkerhetskopi av signeringsmappen også lagt på ekstern USB-disk og kontrollert.
- Fristene flyttet fire uker; notert som beslutning i PROJECT.md.

## 2026-11-28
- iPhone i testrunden, samme opplegg som Logica: nettversjon av appen (web/), råd i Safari om å lagre på Hjem-skjermen, «Del appen» med Android- og iPhone-faner, tools/release_web.py (legger ut på grenen gh-pages).
- Nettversjonen har ikke pushvarsler eller oppdateringssjekk. 125 tester grønne. Prøvd lokalt uten databasekobling: avatarvalg, forside, Fotballskolen med tegneserie og geografikartet.
- Ikke publisert. Ikke prøvd: pålogging, rangering og 1v1 i nettleser, og ingen ekte iPhone.
- Neste: publisere etter ja, slå på GitHub Pages og prøve på en iPhone.
- Publisert 2026-11-28: nettversjonen på https://craszus.github.io/Ball-Brain/ (GitHub Pages, grenen gh-pages) og APK bygg 12 med iPhone-fanen i «Del appen».

## 2026-11-30
- Rettet feil: på en mottatt utfordring (og «Din tur») syntes bare avslå-knappen, fordi knappene i raden fikk uendelig bredde. Test lagt til.
- Trykk på et navn (klubbrangering, klubbserien, pågående kamper, historikk) åpner utfordring og «Legg til som venn». Ny venneliste i Duell-fanen (supabase/friends.sql).
- Utfordringer vises som gult banner på forsiden, eget vindu når de kommer, stort kort øverst i Duell og antall i fanene. Klubbutfordringer vises øverst i Klubber.
- Ny Duell-meny (tilfeldig motstander, spill mot en venn, jeg har en kode), forklaring i venterommet, felles kodefelt for duell og quizkveld, to tydelige roller i Quizkveld. Vennelisten nevnt i personvernteksten.
- Ikke gjort: friends.sql er ikke kjørt, ikke installert på telefonen og ikke gitt ut. Neste: kjøre SQL etter ja og prøve med to enheter.
- Pokalfeiring (lib/ui/trophy_celebration.dart): nye pokaler vises ett kort om gangen etter runden/kampen, med glimt, trykkbølge, konfetti, fyrverkeri, solstråler, lyd og vibrasjon. Kommer aldri midt i en kamp. 1v1-pokaler vises nå også (før ble de aldri vist). Rekkefølge på resultatskjermen: nivåopp, pokaler, annonsetilbud. 131 tester grønne. Ikke prøvd på telefon.
- Sorter rekkefølgen: etter «Sjekk rekkefølge» vises riktig rekkefølge med grønne kort der man hadde riktig plass og røde der man hadde feil («Du hadde den som nr. X»). Poengene er uendret. 131 tester grønne.
- friends.sql kjørt i Supabase og kontrollert med en prøve som ble rullet tilbake (venner begge veier etter kode-kamp, utfordring uten felles klubb, fjerne/legge til, ingen tilgang for utenforstående).
- Gitt ut som bygg 13 (APK) og ny nettversjon: ny Kamper-meny og venneliste, pokalfeiring, grønt/rødt i sorteringen. Ikke prøvd på telefon.
- Spillerkort (supabase/player_cards.sql, lib/services/player_card.dart): trykk på en spiller i rangering, dagens rangering, klubb eller venneliste viser avatar, nivå, troféer, rangeringspoeng og 1v1-seiere. 136 tester grønne. SQL-en er ikke kjørt, og ikke gitt ut.
- player_cards.sql kjørt i Supabase og kontrollert med en prøve som ble rullet tilbake (bare eget kort kan endres, for store kort avvises, ingen tilgang uten innlogging). Gitt ut som bygg 14 (APK og nettversjon). Ikke prøvd på telefon.
- Spillerbilder: fem hadde feil utsnitt (fire fikk standardutsnittet fordi ansiktet ikke ble funnet, ett traff skjortekragen). Kuttet på nytt fra samme Commons-bilder. Alle 256 er sett gjennom. Ikke gitt ut. Merk: tools/bundle_media.py --alle vil bruke utsnittene i players.json.
- Lange overskrifter (f.eks. «Gjett spilleren») krympes nå til de får plass, i stedet for å klippes. 137 tester grønne. Ikke gitt ut.
- Gitt ut som bygg 15 (APK og nettversjon): fem rettede spillerbilder og overskrifter som ikke klippes.

## 2026-11-30 (felles start på utfordringer)
- Mottakeren av en utfordring kan velge «Godta og spill sammen» eller «Spill alene nå». Utfordreren kan velge det samme på «Spill».
- Ventesal: den andre får dialog/banner i appen og pushvarsel («… er klar!»), og trykker «Bli med nå». Begge får samme start 5 sekunder frem.
- Nytt: supabase/duel_together.sql, hendelsen «ready» i notify-duel, 15 tekster på alle språk, test/together_test.dart. 144 tester grønne, analyse uten feil.
- supabase/duel_together.sql er kjørt og kontrollert mot serveren (tilbakerullet test: venting, felles start 5 s frem, utløpt venting, «motstanderen har startet», ingen tilgang for fremmede). notify-duel er utgitt på nytt og svarer. Gitt ut som bygg 16 (APK og nett).
- Ikke prøvd: selve flyten og push-varselet «… er klar!» mellom to telefoner. Nettversjonen har ikke push.

## 2026-11-30 (lettere sortering)
- Valg før sorteringsrunden: «3 kort» (lett) eller «4–5 kort» (som før). De tre kortene tas fra start, midt og slutt av en vanlig oppgave.
- 3 kort: +1/−1 poeng, XP lokalt, ikke i rangeringen (serveren kontrollerer bare hele rekkefølgen), ingen sorteringstroféer. Teller for «Allrounder».
- 147 tester grønne, analyse uten feil. Gitt ut som bygg 17 (APK og nett). Ikke prøvd på telefon.

## 2026-11-30 (ukas quiz)
- Bygget: supabase/weekly.sql, «Ukas quiz» på hovedmenyen (skjult til den er på), spilleskjerm og rangering, tools/make_weekly.py, docs/UKASQUIZ.md. Personvernteksten nevner ukas quiz. ukasquiz/ utelatt fra GitHub.
- 151 tester grønne, analyse uten feil. SQL er IKKE kjørt eller prøvd mot serveren. Ikke committet eller gitt ut. Ingen spørsmål laget ennå.

## 2026-11-30 (meldinger og utfordringsvindu)
- Småmeldingene (tidligere hvite) er grønne med gullkant, svevende og sentrert. Utfordringsvarsler er gull med boksehanske og «Se»-knapp.
- Nytt utfordringsvindu (lib/duel/challenge_card.dart): gullfelt, avatarene mot hverandre med «VS» og innsprett-animasjon, sentrerte knapper. Brukes også når motstanderen er klar.
- 151 tester grønne, analyse uten feil. Ikke committet, gitt ut eller prøvd på telefon (ukas quiz venter også).

## 2026-11-30 (grafikk og animasjon på utfordringskortene)
- To bilder laget lokalt i ComfyUI (Krea 2 Turbo): boksehansker mot ball, og ball med fløyte (assets/art/, ca. 90 KB).
- Animasjon: kortet spretter inn, bildet zoomer med blink og gnister, spillerne glir inn, «VS» spretter, hovedknappen pulserer. Gullvarselet har rund bildebrikke som rister. Av ved redusert bevegelse.
- 151 tester grønne, analyse uten feil. Ikke committet, gitt ut eller prøvd på telefon.

## 2026-11-30 (bygg 18)
- supabase/weekly.sql kjørt og kontrollert med tilbakerullet test (av/på, ingen fasit til telefonen, for sent svar, ett forsøk, rangering, rettigheter). Ukas quiz står AVSLÅTT, ingen quiz lagt inn.
- Gitt ut som bygg 18 (APK og nett): ukas quiz (skjult), nye småmeldinger og utfordringskort med grafikk og animasjon.
- Ikke prøvd på ekte telefon.

## 2026-11-30 (første ukesquiz, forslag)
- 15 spørsmål om 23.–29. november med kilder, lagret i ukasquiz/ (utenfor GitHub). Venter på at Jon velger ti og faktasjekker. Ikke lagt inn i databasen, quizen er avslått.

## 2026-11-30 (ukas quiz slått på)
- Jon valgte 11 spørsmål (én nyhet er fra 5. november). Lagt inn på serveren og slått på; åpnet med en gang, stenger søndag 6. desember kl. 23.59.
- Kontrollert: enabled = true, 11 spørsmål, quizen regnes som åpen. Ikke prøvd i appen på telefon.
- Neste: nye spørsmål mandag 7. desember.

## 2026-11-30 (spillerkortet)
- Ryddet: avatar, navn og nivå på én rad, egne bokser for tallene og «Dere to» (seier/uavgjort/tap), tre pokaler med pil ned for alle, «Fjern fra venner» som diskret tekstknapp.
- 152 tester grønne, analyse uten feil. Ikke committet eller gitt ut.

## 2026-11-30 (oppdatering inne i appen)
- «Oppdater» henter APK-en til appens mellomlager, kontrollerer sjekksummen og åpner Androids installasjonsvindu. Ber om tillatelse ved behov, rydder gamle filer, og har nettleseren som reserve.
- Ny tillatelse REQUEST_INSTALL_PACKAGES og egen FileProvider; docs/PLAY.md sier hva som må fjernes før Google Play.
- 156 tester grønne, analyse uten feil, release-APK bygger. Ikke prøvd på telefon, ikke committet eller gitt ut.
- Jon prøvde den på telefonen (testbygg 17 → utgitt bygg 18): det virket.

## 2026-11-30 (bygg 19 gitt ut)
- Jon sa «Ja, gi ut». Bygg 19 til Android og nett: oppdatering inne i appen og det ryddede spillerkortet.
- 156 tester grønne, analyse uten feil. Testerne oppdaterer på gamlemåten en siste gang; senere bygg hentes med «Oppdater» i appen.
- Neste: nye spørsmål til ukas quiz mandag 7. desember.

## 2026-12-01 (to ruter på hovedmenyen)
- Jon valgte forslag A: «Dagens utfordring» og «Ukas quiz» står som to ruter side om side. Uspilt lyser i gull, spilt får hake.
- Er ukas quiz skjult, blir dagens utfordring en lav stripe i full bredde, så spillknappene beholder størrelsen.
- 157 tester grønne, analyse uten feil. Ikke prøvd på telefon, ikke committet eller gitt ut.

## 2026-12-01 (bygg 20 gitt ut)
- Jon sa «Ja, gi ut». Bygg 20 til Android og nett: de to rutene på hovedmenyen. 157 tester grønne, analyse uten feil.
- Odin hadde nummerert de nye oppgavene og samtidig fjernet kryssene; kryssene for ferdige oppgaver er satt inn igjen (numrene er urørt).

## 2026-12-01 (testmodus og enklere ruter)
- «Spill ›» er fjernet fra de uspilte rutene; gullgløden viser at de venter.
- Testmodus: 15 trykk på ballen på hovedmenyen. Alle svar blir riktige i fotballquiz, sortering, bildequiz og geografi, og ingenting sendes til rangeringene. Gjelder ikke 1v1, klubbkamp, ukas quiz og quizkveld.
- Finnes bare i testbygg (--dart-define=TEST_MODE=true), ikke i utgitte versjoner.
- 160 tester grønne, analyse uten feil. Ikke installert, committet eller gitt ut.

## 2026-12-02 (bildekreditering røpet svaret)
- Jon oppdaget at ⓘ på bildet viste bildetittelen (med spillerens navn) og lenke til bildesiden, så det virket som en fasit.
- Nå viser ⓘ før man har svart bare at fotograf og lisens kommer etter svaret. Etter svaret vises alt som før. Alle bildene står fortsatt under Bildekreditering i innstillingene (uten bilder, så ingen kobling til svar).
- 160 tester grønne. Ikke gitt ut.

## 2026-12-02 (bygg 21 gitt ut)
- Jon sa «Ja, gi ut». Bygg 21 til Android og nett: rutene uten «Spill», ⓘ i bildequizen røper ikke lenger svaret, og testmodus i kodebasen (bare i testbygg, ikke i utgitte versjoner). 160 tester grønne.

## 2026-12-02 (laget av)
- Nederst i Innstillinger står logo, «BALL BRAIN» og «Laget av Jon Bjørgvin Ingolfsson · Craszus Design» (samme tekst som i Odin), oversatt til alle språk. 161 tester grønne. Ikke gitt ut.

## 2026-12-02 (bygg 22 gitt ut)
- Jon sa «Gi ut». Bygg 22 til Android og nett: «Laget av» nederst i Innstillinger. 161 tester grønne.

## 2026-12-04
- Mot repetisjon (#277), utgitt i bygg 23: 107 nye spørsmål (700 totalt), 11. tema «Dommer og VAR» (40 spørsmål) i regler-quiz og spill sammen, oversatt til alle språkene.
- 139 nye spillerbilder (395 totalt) og 41 nye stadionbilder (171 totalt) fra Wikimedia Commons, kontrollert for utsnitt, logoer og navn som røper svaret.
- Serverdata i supabase/content_2026_12_04.sql (kjøres i Supabase sammen med utgivelsen). Rekkefølgen på gamle sorteringsspørsmål er låst, så poengberegningen stemmer.
- Dommer/VAR-spørsmålene er skrevet fra IFAB-reglene etter hukommelsen og bør faktasjekkes.
- SQL-en er kjørt i Supabase og kontrollert: 700 aktive spørsmål (40 i «Dommer og VAR»), 1309 bildesvar, 173 steder.
- Neste: faktasjekk av dommer/VAR-spørsmålene.
- Faktasjekk gjort mot theifab.com: ingen feil fasitsvar funnet i de 40. Foreslått presisering av nr. 8 (fordel) og nr. 40 (dommerball). Nr. 39 (fløyte ved straffespark) er ikke bekreftet, fordi fløyteveiledningen ikke lot seg hente. Spørsmålene er ikke endret.

## 2026-12-05
- Spørsmål 8 (fordel) og 40 (dommerball) i «Dommer og VAR» er presisert og oversatt. Databaseendringen ligger i supabase/content_2026_12_05.sql. 
- Jon sa ja: bygg 24 gitt ut for Android og nett. 161 tester grønne.
- SQL-en er ikke kjørt ennå (Supabase var logget ut i nettleserpanelet).
- Neste: kjør supabase/content_2026_12_05.sql og kontroller.

## 2026-12-07
- supabase/content_2026_12_05.sql er kjørt og kontrollert: 700 aktive spørsmål, 40 i «Dommer og VAR», de to nye aktive og de to gamle slått av.
- Ukas quiz (#500) for uka 30. november – 6. desember lagt inn (10 spørsmål), kontrollert og åpen til søndag 13. desember kl. 23.59. Ikke spilt i appen.
- Neste: nye spørsmål mandag 14. desember.
