# -*- coding: utf-8 -*-
"""Runde 3 (2026-12-04): temaet «Dommer og VAR» og flere spørsmål fra eksisterende maler.

Brukes av tools/make_seed.py (norsk) og tools/i18n_questions.py (oversettelser).
VAR_QUIZ: (vanskelighet, spørsmål, riktig, [gale]). Spørsmål og nye svar står som tupler
(nb, en, sv, da, de, es, fr). Svar som bare er tekst finnes allerede i i18n_questions.py.
MORE: spørsmål laget fra maler som allerede er oversatt.
"""

VAR_ERA = "Dommer og VAR"
ERA_ROW = (VAR_ERA, "Referees and VAR", "Domare och VAR", "Dommer og VAR",
           "Schiedsrichter und VAR", "Árbitros y VAR", "Arbitrage et VAR")

# svar som brukes flere ganger
ADV = ("Fordel, og gult kort ved neste stans", "Play advantage, then show yellow at the next stoppage", "Fördel, och gult kort vid nästa avbrott", "Fordel, og gult kort ved næste standsning", "Vorteil, dann Gelb bei der nächsten Unterbrechung", "Ventaja y amarilla en la siguiente interrupción", "Avantage, puis carton jaune au prochain arrêt de jeu")
GOAL = ("Målet godkjennes", "The goal is allowed", "Målet godkänns", "Målet godkendes", "Das Tor zählt",
        "El gol es válido", "Le but est accordé")
NOGOAL = ("Målet annulleres", "The goal is disallowed", "Målet underkänns", "Målet annulleres",
          "Das Tor zählt nicht", "El gol se anula", "Le but est refusé")
RETAKE = ("Sparket tas på nytt", "The kick is retaken", "Sparken slås om", "Sparket tages om",
          "Der Stoß wird wiederholt", "Se repite el lanzamiento", "Le coup de pied est rejoué")
PLAYON = ("Spillet fortsetter", "Play continues", "Spelet fortsätter", "Spillet fortsætter",
          "Weiterspielen", "El juego continúa", "Le jeu continue")

VAR_QUIZ = [
    (2, ("En forsvarer holder en angriper i trøya inne i eget straffefelt. Hva dømmes?", "A defender holds an attacker’s shirt inside their own penalty area. What is given?", "En försvarare håller i en anfallares tröja i det egna straffområdet. Vad döms?", "En forsvarsspiller holder i en angribers trøje i eget straffesparksfelt. Hvad dømmes?", "Ein Verteidiger hält im eigenen Strafraum einen Angreifer am Trikot fest. Was gibt es?", "Un defensor agarra la camiseta de un atacante dentro de su área. ¿Qué se señala?", "Un défenseur retient le maillot d’un attaquant dans sa surface. Que siffle-t-on ?"),
     "Straffespark", ["Indirekte frispark", "Direkte frispark", "Dommerball"]),
    (3, ("Keeperen rører ballen igjen med hånden etter å ha sluppet den, før noen andre har rørt den. Hva dømmes?", "The keeper handles the ball again after releasing it, before anyone else has touched it. What is given?", "Målvakten tar bollen med handen igen efter att ha släppt den, innan någon annan rört den. Vad döms?", "Målmanden tager bolden med hånden igen efter at have sluppet den, før andre har rørt den. Hvad dømmes?", "Der Torwart nimmt den freigegebenen Ball wieder in die Hand, bevor ihn jemand anderes berührt hat. Was gibt es?", "El portero vuelve a coger el balón con la mano tras soltarlo, antes de que otro lo toque. ¿Qué se señala?", "Le gardien reprend le ballon à la main après l’avoir relâché, avant qu’un autre joueur ne l’ait touché. Que siffle-t-on ?"),
     "Indirekte frispark", ["Straffespark", "Hjørnespark", "Dommerball"]),
    (2, ("En angriper står i offside-posisjon, men rører ikke ballen og påvirker ingen. Hva skjer?", "An attacker is in an offside position but neither touches the ball nor affects anyone. What happens?", "En anfallare står i offsideposition men rör inte bollen och påverkar ingen. Vad händer?", "En angriber står i offsideposition, men rører ikke bolden og påvirker ingen. Hvad sker der?", "Ein Angreifer steht im Abseits, berührt den Ball nicht und beeinflusst niemanden. Was passiert?", "Un atacante está en fuera de juego pero no toca el balón ni afecta a nadie. ¿Qué ocurre?", "Un attaquant est en position de hors-jeu mais ne touche pas le ballon et ne gêne personne. Que se passe-t-il ?"),
     PLAYON, ["Indirekte frispark", "Gult kort", "Dommerball"]),
    (3, ("En angriper i offside-posisjon står rett foran keeperen og sperrer sikten når det blir scoret. Hva skjer?", "An attacker in an offside position blocks the keeper’s view as a goal is scored. What happens?", "En anfallare i offsideposition skymmer målvaktens sikt när det blir mål. Vad händer?", "En angriber i offsideposition blokerer målmandens udsyn, da der scores. Hvad sker der?", "Ein Angreifer im Abseits verdeckt dem Torwart beim Torschuss die Sicht. Was passiert?", "Un atacante en fuera de juego tapa la visión del portero cuando se marca. ¿Qué ocurre?", "Un attaquant hors-jeu masque la vue du gardien au moment du but. Que se passe-t-il ?"),
     NOGOAL, [GOAL, RETAKE]),
    (3, ("En angriper er helt på linje med nest siste motspiller idet ballen spilles. Er det offside?", "An attacker is exactly level with the second-last opponent when the ball is played. Is it offside?", "En anfallare är exakt i linje med näst sista motspelaren när bollen spelas. Är det offside?", "En angriber er helt på linje med næstsidste modspiller, da bolden spilles. Er det offside?", "Ein Angreifer steht beim Abspiel auf gleicher Höhe mit dem vorletzten Gegner. Ist das Abseits?", "Un atacante está en línea con el penúltimo rival cuando se juega el balón. ¿Es fuera de juego?", "Un attaquant est à la hauteur de l’avant-dernier adversaire au départ du ballon. Est-il hors-jeu ?"),
     "Nei", ["Ja"]),
    (2, ("En angriper får ballen bak alle forsvarerne etter en pasning bakover fra en medspiller. Er det offside?", "An attacker receives the ball behind all defenders from a backward pass by a team-mate. Is it offside?", "En anfallare får bollen bakom alla försvarare efter en passning bakåt från en medspelare. Är det offside?", "En angriber modtager bolden bag alle forsvarere efter en aflevering bagud fra en medspiller. Er det offside?", "Ein Angreifer erhält hinter allen Verteidigern einen Rückpass eines Mitspielers. Ist das Abseits?", "Un atacante recibe tras todos los defensas un pase hacia atrás de un compañero. ¿Es fuera de juego?", "Un attaquant reçoit derrière tous les défenseurs une passe en retrait d’un coéquipier. Est-il hors-jeu ?"),
     "Nei", ["Ja"]),
    (4, ("En forsvarer spiller ballen bevisst og kontrollert til en angriper som sto i offside-posisjon. Hva skjer?", "A defender deliberately and in control plays the ball to an attacker who was in an offside position. What happens?", "En försvarare spelar medvetet och kontrollerat bollen till en anfallare som stod i offsideposition. Vad händer?", "En forsvarsspiller spiller bevidst og kontrolleret bolden til en angriber i offsideposition. Hvad sker der?", "Ein Verteidiger spielt den Ball absichtlich und kontrolliert zu einem Angreifer, der im Abseits stand. Was passiert?", "Un defensor juega deliberadamente y con control el balón a un atacante que estaba adelantado. ¿Qué ocurre?", "Un défenseur joue délibérément et en maîtrise le ballon vers un attaquant en position de hors-jeu. Que se passe-t-il ?"),
     PLAYON, ["Indirekte frispark", "Direkte frispark", "Dommerball"]),
    (2, ("Dommeren ser en takling til gult kort, men det angrepne laget har en stor sjanse. Hva er riktig?", "The referee sees a tackle worth a yellow card, but the fouled team has a great chance. What is right?", "Domaren ser en tackling värd gult kort, men det utsatta laget har ett jätteläge. Vad är rätt?", "Dommeren ser en tackling til gult kort, men det forulempede hold har en stor chance. Hvad er rigtigt?", "Der Schiedsrichter sieht ein gelbwürdiges Foul, doch das gefoulte Team hat eine Großchance. Was ist richtig?", "El árbitro ve una entrada de amarilla, pero el equipo agredido tiene una gran ocasión. ¿Qué es correcto?", "L’arbitre voit un tacle passible d’un jaune, mais l’équipe victime a une grosse occasion. Que faire ?"),
     ADV, [("Alltid blåse med en gang", "Always stop play at once", "Alltid blåsa direkt", "Altid fløjte med det samme", "Immer sofort pfeifen", "Pitar siempre de inmediato", "Toujours siffler immédiatement"), ("Se bort fra taklingen", "Ignore the tackle", "Bortse från tacklingen", "Se bort fra tacklingen", "Das Foul ignorieren", "Ignorar la entrada", "Ignorer le tacle"), "Dommerball"]),
    (2, ("En spiller går hardt inn med strake bein og setter motstanderens helse i fare. Hva er straffen?", "A player lunges in with a straight leg, endangering the opponent’s safety. What is the sanction?", "En spelare går in hårt med sträckt ben och äventyrar motståndarens säkerhet. Vad blir straffet?", "En spiller går hårdt ind med strakt ben og bringer modstanderens sikkerhed i fare. Hvad er straffen?", "Ein Spieler grätscht mit gestrecktem Bein und gefährdet die Gesundheit des Gegners. Was ist die Strafe?", "Un jugador entra con la pierna estirada y pone en peligro al rival. ¿Cuál es la sanción?", "Un joueur tacle jambe tendue et met l’adversaire en danger. Quelle est la sanction ?"),
     "Rødt kort", ["Gult kort", "Ingenting"]),
    (2, ("En spiller stopper bevisst et lovende angrep ved å holde igjen motstanderen på midtbanen. Hva er riktig?", "A player deliberately stops a promising attack by holding an opponent in midfield. What is right?", "En spelare stoppar medvetet ett lovande anfall genom att hålla fast en motståndare på mittfältet. Vad är rätt?", "En spiller stopper bevidst et lovende angreb ved at holde en modstander på midtbanen. Hvad er rigtigt?", "Ein Spieler unterbindet im Mittelfeld durch Festhalten absichtlich einen aussichtsreichen Angriff. Was ist richtig?", "Un jugador corta un ataque prometedor agarrando a un rival en el centro del campo. ¿Qué corresponde?", "Un joueur stoppe une attaque prometteuse en retenant un adversaire au milieu. Que faut-il donner ?"),
     "Gult kort", ["Rødt kort", "Ingenting"]),
    (3, ("En spiller protesterer høylytt og viftende mot dommerens avgjørelse. Hva kan dommeren gi?", "A player protests loudly and with gestures against a decision. What can the referee give?", "En spelare protesterar högljutt och med gester mot ett domslut. Vad kan domaren ge?", "En spiller protesterer højlydt og med fagter mod en kendelse. Hvad kan dommeren give?", "Ein Spieler protestiert lautstark und gestikulierend gegen eine Entscheidung. Was kann der Schiedsrichter geben?", "Un jugador protesta a gritos y con gestos una decisión. ¿Qué puede mostrar el árbitro?", "Un joueur conteste bruyamment avec de grands gestes. Que peut donner l’arbitre ?"),
     "Gult kort", [("Straffespark", "Penalty kick", "Straffspark", "Straffespark", "Elfmeter", "Penalti", "Penalty"), "Ingenting"]),
    (3, ("En spiller skjeller ut dommeren med grove ord. Hva er straffen?", "A player uses offensive, abusive language at the referee. What is the sanction?", "En spelare skäller ut domaren med grova ord. Vad blir straffet?", "En spiller skælder dommeren ud med grove ord. Hvad er straffen?", "Ein Spieler beleidigt den Schiedsrichter grob. Was ist die Strafe?", "Un jugador insulta gravemente al árbitro. ¿Cuál es la sanción?", "Un joueur insulte grossièrement l’arbitre. Quelle est la sanction ?"),
     "Rødt kort", ["Gult kort", "Ingenting"]),
    (3, ("Et rødt kort for å ødelegge en klar målsjanse: kan VAR se på det?", "A red card for denying a clear goal-scoring chance: can VAR review it?", "Rött kort för att ha förstört en klar målchans: kan VAR granska det?", "Rødt kort for at have ødelagt en oplagt målchance: kan VAR se på det?", "Rote Karte wegen Verhinderung einer klaren Torchance: Darf der VAR das prüfen?", "Roja por impedir una ocasión manifiesta de gol: ¿puede revisarlo el VAR?", "Carton rouge pour avoir annihilé une occasion nette : la VAR peut-elle intervenir ?"),
     "Ja", ["Nei"]),
    (3, ("Dommeren har gitt gult kort til feil spiller. Kan VAR rette det?", "The referee has booked the wrong player. Can VAR correct it?", "Domaren har gett gult kort till fel spelare. Kan VAR rätta det?", "Dommeren har givet gult kort til den forkerte spiller. Kan VAR rette det?", "Der Schiedsrichter hat den falschen Spieler verwarnt. Kann der VAR das korrigieren?", "El árbitro amonesta al jugador equivocado. ¿Puede corregirlo el VAR?", "L’arbitre avertit le mauvais joueur. La VAR peut-elle corriger ?"),
     "Ja", ["Nei"]),
    (2, ("Det scores etter at ballen var ute over sidelinjen tidligere i samme angrep. Hva kan VAR føre til?", "A goal is scored after the ball had gone out over the touchline earlier in the same attack. What can VAR lead to?", "Ett mål görs efter att bollen varit över sidlinjen tidigare i samma anfall. Vad kan VAR leda till?", "Der scores, efter at bolden var ude over sidelinjen tidligere i samme angreb. Hvad kan VAR føre til?", "Ein Tor fällt, nachdem der Ball im selben Angriff vorher im Seitenaus war. Wozu kann der VAR führen?", "Se marca después de que el balón hubiera salido por la banda en la misma jugada. ¿Qué puede provocar el VAR?", "Un but est marqué alors que le ballon était sorti en touche plus tôt dans la même action. Que peut entraîner la VAR ?"),
     NOGOAL, [GOAL, "Straffespark"]),
    (4, ("Hvem kan se videoen og anbefale en endring til hoveddommeren?", "Who watches the video and can recommend a change to the referee?", "Vem tittar på videon och kan rekommendera en ändring till huvuddomaren?", "Hvem ser videoen og kan anbefale en ændring til hoveddommeren?", "Wer sieht sich die Bilder an und kann dem Schiedsrichter eine Änderung empfehlen?", "¿Quién ve el vídeo y puede recomendar un cambio al árbitro?", "Qui visionne la vidéo et peut recommander un changement à l’arbitre ?"),
     ("Videodommeren (VAR)", "The video assistant referee (VAR)", "Videodomaren (VAR)", "Videodommeren (VAR)", "Der Video-Assistent (VAR)", "El árbitro asistente de vídeo (VAR)", "L’arbitre assistant vidéo (VAR)"),
     [("Lagkapteinen", "The captain", "Lagkaptenen", "Anføreren", "Der Kapitän", "El capitán", "Le capitaine"), ("Treneren", "The coach", "Tränaren", "Træneren", "Der Trainer", "El entrenador", "L’entraîneur"), ("Kampdelegaten", "The match delegate", "Matchdelegaten", "Kampdelegaten", "Der Spielbeobachter", "El delegado del partido", "Le délégué du match")]),
    (2, ("Et mål skal sjekkes av VAR, men spillet er allerede startet igjen med avspark. Kan målet annulleres for offside?", "A goal should be checked by VAR, but play has already restarted with the kick-off. Can it be disallowed for offside?", "Ett mål borde kontrolleras av VAR, men spelet har redan startat igen med avspark. Kan det underkännas för offside?", "Et mål skulle tjekkes af VAR, men spillet er allerede sat i gang med afspark. Kan det annulleres for offside?", "Ein Tor hätte geprüft werden sollen, doch der Anstoß ist schon ausgeführt. Kann es noch wegen Abseits aberkannt werden?", "Un gol debía revisarse, pero ya se ha sacado de centro. ¿Puede anularse por fuera de juego?", "Un but devait être vérifié, mais le coup d’envoi a déjà été donné. Peut-on le refuser pour hors-jeu ?"),
     "Nei", ["Ja"]),
    (3, ("En spiller tar straffesparket og stopper opp helt for å lure keeperen etter at tilløpet er ferdig. Hva dømmes?", "A penalty taker feints to kick after completing the run-up to fool the keeper. What is given?", "En straffläggare gör en skottfint efter avslutad ansats för att lura målvakten. Vad döms?", "En straffesparksskytte laver en skudfinte efter afsluttet tilløb. Hvad dømmes?", "Ein Elfmeterschütze täuscht nach beendetem Anlauf den Schuss an. Was gibt es?", "El lanzador de un penalti amaga el disparo una vez terminada la carrera. ¿Qué se señala?", "Un tireur de penalty feinte de frapper une fois sa course terminée. Que siffle-t-on ?"),
     "Indirekte frispark", [RETAKE, GOAL, "Dommerball"]),
    (3, ("Ved straffespark sparkes ballen mot mål av en annen spiller enn den dommeren har fått oppgitt. Hva skjer?", "A penalty is taken by a different player from the one identified to the referee. What happens?", "En straff slås av en annan spelare än den domaren fått besked om. Vad händer?", "Et straffespark tages af en anden spiller end den, dommeren har fået oplyst. Hvad sker der?", "Ein anderer als der benannte Spieler führt den Elfmeter aus. Was passiert?", "Un penalti lo lanza un jugador distinto del identificado ante el árbitro. ¿Qué ocurre?", "Un penalty est tiré par un autre joueur que celui désigné à l’arbitre. Que se passe-t-il ?"),
     "Indirekte frispark", [RETAKE, GOAL, PLAYON]),
    (2, ("Ved et direkte frispark sparkes ballen rett i motstanderens mål. Hva dømmes?", "A direct free kick goes straight into the opponents’ goal. What is awarded?", "En direkt frispark går rakt i motståndarnas mål. Vad döms?", "Et direkte frispark går direkte i modstandernes mål. Hvad dømmes?", "Ein direkter Freistoß geht direkt ins gegnerische Tor. Was wird gegeben?", "Un tiro libre directo entra en la portería rival. ¿Qué se señala?", "Un coup franc direct entre dans le but adverse. Que se passe-t-il ?"),
     GOAL, [RETAKE, "Målspark"]),
    (3, ("Et indirekte frispark skytes rett i motstanderens mål uten at noen rører ballen. Hva dømmes?", "An indirect free kick goes straight into the opponents’ goal untouched. What is awarded?", "En indirekt frispark går rakt i motståndarnas mål utan att någon rör bollen. Vad döms?", "Et indirekte frispark går direkte i modstandernes mål, uden at nogen rører bolden. Hvad dømmes?", "Ein indirekter Freistoß geht unberührt ins gegnerische Tor. Was wird gegeben?", "Un tiro libre indirecto entra sin que nadie lo toque. ¿Qué se señala?", "Un coup franc indirect entre sans que personne ne touche le ballon. Que siffle-t-on ?"),
     "Målspark", [GOAL, RETAKE, "Hjørnespark"]),
    (4, ("Et hjørnespark skrus rett i eget mål uten å berøre noen. Hva dømmes?", "A corner kick goes directly into the kicker’s own goal untouched. What is awarded?", "En hörna går direkt i eget mål utan att någon rör bollen. Vad döms?", "Et hjørnespark går direkte i eget mål uberørt. Hvad dømmes?", "Ein Eckstoß geht unberührt direkt ins eigene Tor. Was wird gegeben?", "Un saque de esquina entra directamente en la propia portería. ¿Qué se señala?", "Un corner entre directement dans son propre but. Que siffle-t-on ?"),
     "Hjørnespark", [GOAL, "Målspark", "Dommerball"]),
    (3, ("En motspiller stiller seg tett på et innkast og forstyrrer. Hva er minste tillatte avstand?", "An opponent stands close to a throw-in and hinders the thrower. What is the minimum allowed distance?", "En motståndare står nära ett inkast och stör kastaren. Vilket är minsta tillåtna avstånd?", "En modstander står tæt på et indkast og generer kasteren. Hvad er den mindste tilladte afstand?", "Ein Gegner steht dicht am Einwurf und behindert den Werfer. Welcher Mindestabstand gilt?", "Un rival se coloca junto a un saque de banda y estorba. ¿Cuál es la distancia mínima?", "Un adversaire gêne le joueur qui fait la touche. Quelle est la distance minimale ?"),
     "2 meter", ["1 meter", "5 meter", "9,15 meter"]),
    (3, ("En spiller tar et frispark og rører ballen igjen før noen andre har rørt den. Hva dømmes?", "A player takes a free kick and touches the ball again before anyone else has. What is given?", "En spelare slår en frispark och rör bollen igen innan någon annan gjort det. Vad döms?", "En spiller tager et frispark og rører bolden igen, før andre har rørt den. Hvad dømmes?", "Ein Spieler führt einen Freistoß aus und berührt den Ball erneut, bevor ihn ein anderer berührt. Was gibt es?", "Un jugador saca una falta y vuelve a tocar el balón antes que nadie. ¿Qué se señala?", "Un joueur tire un coup franc et retouche le ballon avant tout autre. Que siffle-t-on ?"),
     "Indirekte frispark", [RETAKE, PLAYON, "Dommerball"]),
    (4, ("En ekstra ball på banen forstyrrer spillet. Hva gjør dommeren?", "An extra ball on the pitch interferes with play. What does the referee do?", "En extra boll på planen stör spelet. Vad gör domaren?", "En ekstra bold på banen forstyrrer spillet. Hvad gør dommeren?", "Ein zweiter Ball auf dem Feld stört das Spiel. Was macht der Schiedsrichter?", "Un segundo balón en el campo interfiere en el juego. ¿Qué hace el árbitro?", "Un second ballon sur le terrain perturbe le jeu. Que fait l’arbitre ?"),
     ("Stanser spillet", "Stops play", "Stoppar spelet", "Stopper spillet", "Er unterbricht das Spiel", "Detiene el juego", "Il arrête le jeu"),
     [("Lar alltid spillet gå", "Always lets play go on", "Låter alltid spelet fortsätta", "Lader altid spillet fortsætte", "Er lässt immer weiterspielen", "Siempre deja seguir", "Il laisse toujours jouer"), ("Avblåser kampen", "Abandons the match", "Bryter matchen", "Afbryder kampen", "Er bricht das Spiel ab", "Suspende el partido", "Il arrête définitivement le match"), "Straffespark"]),
    (3, ("Ballen sprekker mens spillet pågår. Hvordan settes spillet i gang igjen?", "The ball bursts during play. How is play restarted?", "Bollen går sönder under spelet. Hur återupptas spelet?", "Bolden punkterer under spillet. Hvordan genoptages spillet?", "Der Ball platzt während des Spiels. Wie geht es weiter?", "El balón revienta durante el juego. ¿Cómo se reanuda?", "Le ballon éclate en cours de jeu. Comment reprend-on ?"),
     "Dommerball", ["Indirekte frispark", "Innkast", "Målspark"]),
    (2, ("En spiller blør. Hva må skje?", "A player is bleeding. What must happen?", "En spelare blöder. Vad måste hända?", "En spiller bløder. Hvad skal der ske?", "Ein Spieler blutet. Was muss geschehen?", "Un jugador sangra. ¿Qué debe ocurrir?", "Un joueur saigne. Que doit-il se passer ?"),
     ("Spilleren må forlate banen til blødningen er stoppet", "The player must leave until the bleeding has stopped", "Spelaren måste lämna planen tills blödningen stoppats", "Spilleren skal forlade banen, til blødningen er standset", "Er muss das Feld verlassen, bis die Blutung gestillt ist", "Debe salir hasta que deje de sangrar", "Il doit sortir jusqu’à l’arrêt du saignement"),
     [("Spilleren kan fortsette hvis han vil", "The player may carry on if they wish", "Spelaren får fortsätta om han vill", "Spilleren må fortsætte, hvis han vil", "Er darf weiterspielen, wenn er will", "Puede seguir si quiere", "Il peut continuer s’il le souhaite"), ("Spilleren må byttes ut", "The player must be substituted", "Spelaren måste bytas ut", "Spilleren skal udskiftes", "Er muss ausgewechselt werden", "Debe ser sustituido", "Il doit être remplacé"), "Gult kort"]),
    (3, ("En innbytter går inn på banen uten tillatelse og stopper ballen. Hva får innbytteren?", "A substitute enters without permission and interferes with the ball. What does the substitute risk at least?", "En avbytare går in utan tillstånd och rör bollen. Vad får avbytaren minst?", "En indskifter går ind uden tilladelse og rører bolden. Hvad får indskifteren mindst?", "Ein Auswechselspieler betritt unerlaubt das Feld und greift ins Spiel ein. Was bekommt er mindestens?", "Un suplente entra sin permiso e interviene en el juego. ¿Qué recibe como mínimo?", "Un remplaçant entre sans autorisation et touche le ballon. Que reçoit-il au minimum ?"),
     "Gult kort", ["Ingenting", ("Karantene i en hel sesong", "A season-long ban", "Avstängning en hel säsong", "Karantæne en hel sæson", "Eine Sperre für die ganze Saison", "Una sanción de toda la temporada", "Une suspension d’une saison")]),
    (4, ("Hvor mange røde kort må til før kampen avbrytes fordi ett lag har for få spillere?", "How many sendings-off leave one team with too few players to continue?", "Hur många utvisningar krävs för att ett lag ska ha för få spelare för att fortsätta?", "Hvor mange udvisninger skal der til, før et hold har for få spillere til at fortsætte?", "Nach wie vielen Platzverweisen hat eine Mannschaft zu wenige Spieler?", "¿Cuántas expulsiones dejan a un equipo sin jugadores suficientes?", "Combien d’expulsions laissent une équipe avec trop peu de joueurs ?"),
     "5", ["3", "4", "6"]),
    (2, ("Hvem bestemmer hvor mye tid som legges til?", "Who decides how much time is added?", "Vem bestämmer hur mycket tid som läggs till?", "Hvem bestemmer, hvor meget tid der lægges til?", "Wer bestimmt die Nachspielzeit?", "¿Quién decide el tiempo añadido?", "Qui décide du temps additionnel ?"),
     ("Hoveddommeren", "The referee", "Huvuddomaren", "Hoveddommeren", "Der Schiedsrichter", "El árbitro principal", "L’arbitre central"),
     [("Fjerdedommeren", "The fourth official", "Fjärdedomaren", "Fjerdedommeren", "Der vierte Offizielle", "El cuarto árbitro", "Le quatrième arbitre"), "Videodommeren (VAR)", "Kampdelegaten"]),
    (2, ("Hva skjer hvis det må tas et straffespark helt på slutten av omgangen?", "What happens if a penalty has to be taken right at the end of a half?", "Vad händer om en straff ska slås precis i slutet av en halvlek?", "Hvad sker der, hvis et straffespark skal tages lige ved slutningen af en halvleg?", "Was passiert, wenn kurz vor Ende der Halbzeit ein Elfmeter fällig ist?", "¿Qué ocurre si hay que lanzar un penalti justo al final de un tiempo?", "Que se passe-t-il si un penalty doit être tiré à la fin d’une mi-temps ?"),
     ("Omgangen forlenges til straffesparket er ferdig", "The half is extended until the penalty is completed", "Halvleken förlängs tills straffen är klar", "Halvlegen forlænges, til straffesparket er afviklet", "Die Halbzeit wird bis zum Abschluss des Elfmeters verlängert", "El tiempo se prolonga hasta que se complete el penalti", "La mi-temps est prolongée jusqu’à la fin du penalty"),
     [("Straffesparket faller bort", "The penalty is cancelled", "Straffen faller bort", "Straffesparket bortfalder", "Der Elfmeter verfällt", "El penalti se anula", "Le penalty est annulé"), ("Det tas i neste omgang", "It is taken in the next half", "Den slås i nästa halvlek", "Det tages i næste halvleg", "Er wird in der nächsten Halbzeit ausgeführt", "Se lanza en el siguiente tiempo", "Il est tiré à la mi-temps suivante"), ("Laget får et hjørnespark i stedet", "The team gets a corner instead", "Laget får en hörna i stället", "Holdet får et hjørnespark i stedet", "Es gibt stattdessen eine Ecke", "El equipo recibe un córner", "L’équipe obtient un corner à la place")]),
    (3, ("Hvilken spiller har et visst ansvar for lagets oppførsel overfor dommeren?", "Which player has a certain responsibility for the team’s behaviour towards the referee?", "Vilken spelare har ett särskilt ansvar för lagets uppförande mot domaren?", "Hvilken spiller har et særligt ansvar for holdets opførsel over for dommeren?", "Welcher Spieler trägt besondere Verantwortung für das Verhalten der Mannschaft?", "¿Qué jugador tiene cierta responsabilidad por la conducta de su equipo?", "Quel joueur a une responsabilité particulière pour la conduite de son équipe ?"),
     "Lagkapteinen", [("Keeperen", "The goalkeeper", "Målvakten", "Målmanden", "Der Torwart", "El portero", "Le gardien"), ("Den eldste spilleren", "The oldest player", "Den äldsta spelaren", "Den ældste spiller", "Der älteste Spieler", "El jugador de más edad", "Le joueur le plus âgé"), ("Toppscoreren", "The top scorer", "Skyttekungen", "Topscoreren", "Der beste Torschütze", "El máximo goleador", "Le meilleur buteur")]),
    (3, ("Ballen treffer hjørneflagget og går tilbake på banen. Hva skjer?", "The ball hits the corner flag and rebounds into play. What happens?", "Bollen träffar hörnflaggan och studsar tillbaka in på planen. Vad händer?", "Bolden rammer hjørneflaget og går tilbage på banen. Hvad sker der?", "Der Ball prallt von der Eckfahne ins Feld zurück. Was passiert?", "El balón golpea el banderín de esquina y vuelve al campo. ¿Qué ocurre?", "Le ballon touche le drapeau de coin et revient en jeu. Que se passe-t-il ?"),
     PLAYON, ["Hjørnespark", "Innkast", "Målspark"]),
    (4, ("Spilles det dommerball i eget straffefelt: hvem får ballen?", "A dropped ball is needed inside the penalty area: who gets the ball?", "Domarboll inne i straffområdet: vem får bollen?", "Dommerbold inde i straffesparksfeltet: hvem får bolden?", "Schiedsrichterball im Strafraum: Wer bekommt den Ball?", "Balón a tierra dentro del área: ¿para quién es?", "Balle à terre dans la surface : à qui revient le ballon ?"),
     "Keeperen", [("Angriperen", "The attacker", "Anfallaren", "Angriberen", "Der Angreifer", "El atacante", "L’attaquant"), ("En spiller fra hvert lag", "One player from each team", "En spelare från varje lag", "En spiller fra hvert hold", "Je ein Spieler beider Teams", "Un jugador de cada equipo", "Un joueur de chaque équipe"), "Lagkapteinen"]),
    (2, ("Kan en spiller bruke ringer og halskjeder hvis de er teipet over?", "May a player wear rings and necklaces if they are taped over?", "Får en spelare bära ringar och halsband om de tejpas över?", "Må en spiller bære ringe og halskæder, hvis de tapes til?", "Darf ein Spieler abgeklebte Ringe und Ketten tragen?", "¿Puede un jugador llevar anillos y cadenas si los tapa con cinta?", "Un joueur peut-il porter bagues et colliers s’ils sont recouverts de ruban ?"),
     "Nei", ["Ja"]),
    (3, ("En spiller sparker etter en motstander uten å treffe. Kan det likevel straffes?", "A player kicks at an opponent but misses. Can it still be punished?", "En spelare sparkar mot en motståndare men missar. Kan det ändå bestraffas?", "En spiller sparker ud efter en modstander uden at ramme. Kan det alligevel straffes?", "Ein Spieler tritt nach einem Gegner, trifft aber nicht. Ist das trotzdem strafbar?", "Un jugador lanza una patada a un rival y falla. ¿Se puede sancionar?", "Un joueur tente de donner un coup de pied et rate. Est-ce tout de même sanctionnable ?"),
     "Ja", ["Nei"]),
    (4, ("To medspillere krangler og den ene slår den andre på banen. Hva dømmes når spillet stanses?", "A player strikes a team-mate on the pitch. What is the restart when play is stopped?", "En spelare slår en medspelare på planen. Hur återupptas spelet?", "En spiller slår en medspiller på banen. Hvordan genoptages spillet?", "Ein Spieler schlägt auf dem Feld einen Mitspieler. Wie wird das Spiel fortgesetzt?", "Un jugador golpea a un compañero en el campo. ¿Cómo se reanuda?", "Un joueur frappe un coéquipier sur le terrain. Comment reprend-on ?"),
     "Direkte frispark", ["Indirekte frispark", "Dommerball", "Innkast"]),
    (3, ("Keeperen kaster ballen rett i motstanderens mål. Hva skjer?", "The keeper throws the ball directly into the opponents’ goal. What happens?", "Målvakten kastar bollen direkt i motståndarnas mål. Vad händer?", "Målmanden kaster bolden direkte i modstandernes mål. Hvad sker der?", "Der Torwart wirft den Ball direkt ins gegnerische Tor. Was passiert?", "El portero lanza el balón con la mano a la portería rival. ¿Qué ocurre?", "Le gardien lance le ballon directement dans le but adverse. Que se passe-t-il ?"),
     "Målspark", [GOAL, "Direkte frispark", "Dommerball"]),
    (2, ("Må dommeren fløyte for at et straffespark skal kunne tas?", "Must the referee blow the whistle before a penalty can be taken?", "Måste domaren blåsa innan en straff får slås?", "Skal dommeren fløjte, før et straffespark må tages?", "Muss der Schiedsrichter pfeifen, bevor ein Elfmeter ausgeführt wird?", "¿Debe pitar el árbitro antes de lanzar un penalti?", "L’arbitre doit-il siffler avant un penalty ?"),
     "Ja", ["Nei"]),
    (4, ("En dommerball går i mål uten å ha berørt minst to spillere. Blir det mål?", "A dropped ball goes into the goal without touching at least two players. Is it a goal?", "En domarboll går i mål utan att ha rört minst två spelare. Blir det mål?", "En dommerbold går i mål uden at have rørt mindst to spillere. Bliver der mål?", "Ein Schiedsrichterball geht ins Tor, ohne mindestens zwei Spieler berührt zu haben. Zählt das Tor?", "Un balón a tierra entra en la portería sin haber tocado al menos a dos jugadores. ¿Es gol?", "Une balle à terre entre dans le but sans avoir touché au moins deux joueurs. Le but compte-t-il ?"),
     "Nei", ["Ja"]),
]


def _series(template, rows, era):
    return [(template.format(v), right, wrong, diff, era) for v, right, wrong, diff in rows]


MORE = (
    _series("Hvem vant Ballon d'Or i {}?", [
        (1996, "Matthias Sammer", ["Ronaldo", "Alan Shearer", "Alessandro Del Piero"], 4),
        (1994, "Hristo Stoichkov", ["Roberto Baggio", "Romário", "Paolo Maldini"], 3),
        (1993, "Roberto Baggio", ["Dennis Bergkamp", "Eric Cantona", "Franco Baresi"], 3),
        (1991, "Jean-Pierre Papin", ["Lothar Matthäus", "Marco van Basten", "Darko Pančev"], 4),
        (1990, "Lothar Matthäus", ["Salvatore Schillaci", "Andreas Brehme", "Paul Gascoigne"], 3),
        (1987, "Ruud Gullit", ["Paulo Futre", "Emilio Butragueño", "Marco van Basten"], 4),
        (1986, "Igor Belanov", ["Gary Lineker", "Diego Maradona", "Emilio Butragueño"], 5),
        (1982, "Paolo Rossi", ["Alain Giresse", "Zbigniew Boniek", "Zico"], 4),
        (1966, "Bobby Charlton", ["Eusébio", "Franz Beckenbauer", "Bobby Moore"], 4),
    ], "Spillere og rekorder")
    + _series("Hvilket land arrangerte VM i {}?", [
        (1930, "Uruguay", ["Argentina", "Brasil", "Italia"], 3),
        (1938, "Frankrike", ["Italia", "Sveits", "Brasil"], 4),
        (1966, "England", ["Vest-Tyskland", "Spania", "Sverige"], 2),
        (1986, "Mexico", ["Spania", "Italia", "Argentina"], 2),
    ], "VM-historie")
    + _series("Hvem ble toppscorer i VM {}?", [
        (1978, "Mario Kempes", ["Teófilo Cubillas", "Rob Rensenbrink", "Hans Krankl"], 4),
        (1974, "Grzegorz Lato", ["Gerd Müller", "Johan Neeskens", "Andrzej Szarmach"], 5),
        (1958, "Just Fontaine", ["Pelé", "Helmut Rahn", "Vavá"], 3),
        (1954, "Sándor Kocsis", ["Ferenc Puskás", "Max Morlock", "Josef Hügi"], 5),
    ], "VM-historie")
    + _series("Hvem scoret vinnermålet i VM-finalen {}?", [
        (1974, "Gerd Müller", ["Paul Breitner", "Franz Beckenbauer", "Johan Cruyff"], 4),
        (1954, "Helmut Rahn", ["Fritz Walter", "Max Morlock", "Ferenc Puskás"], 5),
    ], "VM-historie")
    + _series("Hvilket land arrangerte EM i {}?", [
        (1960, "Frankrike", ["Spania", "Sovjetunionen", "Italia"], 5),
        (1968, "Italia", ["England", "Frankrike", "Jugoslavia"], 4),
        (1972, "Belgia", ["Vest-Tyskland", "Nederland", "England"], 4),
        (1980, "Italia", ["Spania", "Vest-Tyskland", "Frankrike"], 3),
    ], "EM-historie")
    + _series("Hvem vant Champions League i {}?", [
        (1996, "Juventus", ["Ajax", "AC Milan", "Borussia Dortmund"], 3),
        (1998, "Real Madrid", ["Juventus", "Dynamo Kyiv", "AS Monaco"], 3),
        (1999, "Manchester United", ["Bayern München", "Juventus", "Dynamo Kyiv"], 1),
        (2001, "Bayern München", ["Valencia", "Real Madrid", "Leeds United"], 3),
        (2005, "Liverpool", ["AC Milan", "Chelsea", "PSV Eindhoven"], 1),
        (2007, "AC Milan", ["Liverpool", "Manchester United", "Chelsea"], 2),
        (2009, "Barcelona", ["Manchester United", "Chelsea", "Arsenal"], 1),
        (2011, "Barcelona", ["Manchester United", "Real Madrid", "Schalke 04"], 2),
    ], "Klubbfotball")
    + _series("Hvem vant Europa League i {}?", [
        (2023, "Sevilla", ["Roma", "Juventus", "Bayer Leverkusen"], 2),
        (2022, "Eintracht Frankfurt", ["Rangers", "RB Leipzig", "West Ham"], 3),
        (2021, "Villarreal", ["Manchester United", "Arsenal", "Roma"], 3),
        (2019, "Chelsea", ["Arsenal", "Valencia", "Eintracht Frankfurt"], 2),
        (2018, "Atlético Madrid", ["Marseille", "Arsenal", "RB Salzburg"], 3),
        (2017, "Manchester United", ["Ajax", "Lyon", "Celta Vigo"], 2),
    ], "Klubbfotball")
    + _series("Hvem vant Premier League i sesongen {}?", [
        ("1995–96", "Manchester United", ["Newcastle United", "Liverpool", "Blackburn Rovers"], 3),
        ("2003–04", "Arsenal", ["Chelsea", "Manchester United", "Liverpool"], 1),
        ("2015–16", "Leicester City", ["Arsenal", "Tottenham", "Manchester City"], 1),
        ("2017–18", "Manchester City", ["Manchester United", "Tottenham", "Liverpool"], 1),
    ], "Ligaer")
    + _series("Hvem vant La Liga i sesongen {}?", [
        ("2001–02", "Valencia", ["Real Madrid", "Barcelona", "Deportivo La Coruña"], 4),
        ("2006–07", "Real Madrid", ["Barcelona", "Sevilla", "Valencia"], 3),
        ("2019–20", "Real Madrid", ["Barcelona", "Atlético Madrid", "Sevilla"], 2),
    ], "Ligaer")
    + _series("Hvem vant Serie A i sesongen {}?", [
        ("2003–04", "AC Milan", ["Roma", "Juventus", "Inter"], 3),
        ("2020–21", "Inter", ["AC Milan", "Juventus", "Atalanta"], 2),
    ], "Ligaer")
    + _series("Hvem vant Bundesliga i sesongen {}?", [
        ("1991–92", "VfB Stuttgart", ["Borussia Dortmund", "Eintracht Frankfurt", "Bayern München"], 5),
        ("2001–02", "Borussia Dortmund", ["Bayer Leverkusen", "Bayern München", "Schalke 04"], 3),
    ], "Ligaer")
    + _series("Hvem ble norsk seriemester for herrer i {}?", [
        (2021, "Bodø/Glimt", ["Molde", "Rosenborg", "Viking"], 1),
        (2019, "Molde", ["Bodø/Glimt", "Rosenborg", "Odd"], 2),
        (2014, "Molde", ["Rosenborg", "Odd", "Strømsgodset"], 3),
        (2012, "Molde", ["Strømsgodset", "Rosenborg", "Viking"], 3),
    ], "Norge")
    + _series("Hvilken klubb spiller på {}?", [
        ("Hillsborough", "Sheffield Wednesday", ["Sheffield United", "Leeds United", "Barnsley"], 3),
        ("Bramall Lane", "Sheffield United", ["Sheffield Wednesday", "Rotherham", "Derby County"], 3),
        ("Portman Road", "Ipswich Town", ["Norwich City", "Portsmouth", "Southampton"], 3),
        ("Carrow Road", "Norwich City", ["Ipswich Town", "Cardiff City", "Watford"], 3),
        ("Ewood Park", "Blackburn Rovers", ["Bolton Wanderers", "Burnley", "Preston North End"], 4),
        ("Vicarage Road", "Watford", ["Luton Town", "Brentford", "Reading"], 4),
        ("An der Alten Försterei", "Union Berlin", ["Hertha Berlin", "St. Pauli", "Hansa Rostock"], 4),
        ("Åråsen stadion", "Lillestrøm", ["Strømsgodset", "Sarpsborg 08", "HamKam"], 2),
        ("Color Line Stadion", "Aalesund", ["Molde", "Kristiansund", "Sogndal"], 3),
    ], "Stadioner")
    + _series("I hvilket land spiller klubben {}?", [
        ("Anderlecht", "Belgia", ["Nederland", "Frankrike", "Sveits"], 2),
        ("River Plate", "Argentina", ["Uruguay", "Chile", "Paraguay"], 2),
        ("Fenerbahçe", "Tyrkia", ["Hellas", "Bulgaria", "Romania"], 1),
        ("RB Salzburg", "Østerrike", ["Tyskland", "Sveits", "Ungarn"], 1),
        ("Legia Warszawa", "Polen", ["Tsjekkia", "Hellas", "Ungarn"], 1),
        ("Santos", "Brasil", ["Argentina", "Colombia", "Portugal"], 2),
    ], "Klubbfotball")
)


def _nb(x):
    return x if isinstance(x, str) else x[0]


def seed_rows():
    """På samme form som QUIZ i make_seed.py."""
    return [(_nb(p), _nb(r), [_nb(w) for w in wrong], d, VAR_ERA)
            for d, p, r, wrong in VAR_QUIZ] + MORE


def i18n_rows(have):
    """Oversettelsesrader som ikke finnes fra før (have = norske nøkler)."""
    out, seen = [], set(have)
    cells = [ERA_ROW]
    for _, prompt, right, wrong in VAR_QUIZ:
        cells += [prompt, right, *wrong]
    for c in cells:
        if not isinstance(c, str) and c[0] not in seen:
            seen.add(c[0])
            out.append(c)
    return out
