#!/usr/bin/env python3
"""
Generate Google Play Console multi-language store listing CSV (all 87 locales)
for Fruit Friends: Sort Puzzle (com.cynora.fruitfriends).

Format rules (Play Console Import Translations):
- Exact header: Language,Title,Short description,Full description
- UTF-8 WITHOUT BOM
- CRLF (\r\n) line endings
- Unicode code point limits: Title <= 30, Short description <= 80, Full description <= 4000
- en-US mandatory; Hebrew must be iw-IL (not he)
"""

import csv
import os
from pathlib import Path

LOCALES = [
    "af", "am", "ar", "az-AZ", "be", "bg", "bn-BD", "ca", "cs-CZ", "da-DK",
    "de-DE", "el-GR", "en-AU", "en-CA", "en-GB", "en-IN", "en-SG", "en-US",
    "en-ZA", "es-419", "es-ES", "es-US", "et", "eu-ES", "fa", "fa-AE",
    "fa-AF", "fa-IR", "fi-FI", "fil", "fr-CA", "fr-FR", "gl-ES", "gu",
    "hi-IN", "hr", "hu-HU", "hy-AM", "id", "is-IS", "it-IT", "iw-IL",
    "ja-JP", "ka-GE", "kk", "km-KH", "kn-IN", "ko-KR", "ky-KG", "lo-LA",
    "lt", "lv", "mk-MK", "ml-IN", "mn-MN", "mr-IN", "ms", "ms-MY", "my-MM",
    "ne-NP", "nl-NL", "no-NO", "pa", "pl-PL", "pt-BR", "pt-PT", "rm", "ro",
    "ru-RU", "si-LK", "sk", "sl", "sq", "sr", "sv-SE", "sw", "ta-IN",
    "te-IN", "th", "tr-TR", "uk", "ur", "vi", "zh-CN", "zh-HK", "zh-TW", "zu",
]

# Full native translations (Title <= 30, Short <= 80, Full <= 4000)
FULL_TRANSLATIONS = {
    "en-US": (
        "Fruit Friends: Sort Puzzle",
        "Relaxing offline fruit sorting puzzle! Sort cute fruits into boxes. No timer!",
        """Welcome to Fruit Friends: Sort Puzzle — a cute, relaxing, and brain-teasing fruit sorting game you can play anywhere, anytime, even offline with no Wi-Fi!

Tap a box, move matching fruits together, and fill each crate with 4 of the same fruit to seal it with a juicy burst! Easy to learn in seconds, yet packed with clever puzzle twists that keep your mind sharp.

WHY YOU'LL LOVE FRUIT FRIENDS:
• Satisfying Fruit Sorting Gameplay: Sort adorable lemons, strawberries, blueberries, apples, grapes, oranges, peaches, watermelons, kiwis, cherries, pineapples, and dragonfruits!
• Relaxing & Stress-Free (No Timer): Play at your own pace with zero countdown pressure. Stuck? Use Undo, Hint, Shuffle, or an Extra Box anytime!
• Clever Puzzle Mechanics: Master mystery sleepy fruits, locked crates, fruit-key locks, frozen ice boxes, picky badge boxes, exit-only boxes, and mini shelves across handcrafted levels.
• Daily Challenge, Lucky Spin & Star Chest: Play a fresh global Daily Challenge every day, spin the Lucky Wheel for coins and hints, and collect stars to unlock milestone Star Chests!
• Combos, Win Streaks & Skins: Seal boxes back-to-back for Combo bonuses, complete Missions, and unlock stylish box & background skins.
• Play Offline Anytime: No internet required — the perfect offline sorting puzzle for commutes, flights, and cozy breaks.

Download Fruit Friends: Sort Puzzle now and enjoy the cutest color & fruit organizing brain teaser on Google Play!""",
    ),
    "tr-TR": (
        "Fruit Friends: Meyve Sıralama",
        "Rahatlatıcı çevrimdışı meyve sıralama bulmacası! Sevimli meyveleri eşleştir!",
        """Fruit Friends: Meyve Sıralama, her yerde internetsiz (çevrimdışı) oynayabileceğin sevimli, rahatlatıcı ve zeka geliştirici bir meyve sıralama bulmaca oyunudur!

Bir kutuya dokun, aynı meyveleri üst üste topla ve her kutuyu 4 aynı meyveyle doldurup mühürle! Saniyeler içinde öğrenilir, ilerledikçe açılan akıllı bulmaca mekanikleriyle seni ekran başına kilitler.

NEDEN FRUIT FRIENDS?
• Tatmin Edici Meyve Sıralama: Limon, çilek, yaban mersini, elma, üzüm, portakal, şeftali, karpuz, kivi, kiraz, ananas ve ejder meyvesiyle rengârenk bulmacalar!
• Süre Baskısı Yok, Tamamen Rahatlatıcı: Kendi temponda oyna. Takıldığında Geri Al, İpucu, Karıştır veya Ekstra Kutu güçlendiricilerini kullan!
• Zengin Bulmaca Mekanikleri: Gizemli uyuyan meyveler, kilitli kutular, meyve anahtarları, buzlu kutular, seçici kutular, çıkış kutuları ve küçük raflar ile her seviyede yeni bir meydan okuma!
• Günlük Görev, Şans Çarkı ve Yıldız Sandığı: Her gün yeni Günlük Görev çöz, Şans Çarkı çevir, yıldız toplayıp Yıldız Sandığı ödüllerini aç!
• Kombo, Galibiyet Serisi ve Görünümler: Arka arkaya kutu mühürleyip Kombo bonusu kazan, görevleri tamamla ve yeni kutu & arka plan temalarını aç.
• İnternetsiz Oyna: Wi-Fi gerekmeden uçakta, otobüste veya molalarda keyifle oyna.

Hemen Fruit Friends: Meyve Sıralama'yı indir ve en sevimli sıralama bulmacasının tadını çıkar!""",
    ),
    "az-AZ": (
        "Fruit Friends: Meyvə Sıralama",
        "Rahatladıcı oflayn meyvə sıralama tapmacası! Sevimli meyvələri qutulara yığ!",
        """Fruit Friends: Meyvə Sıralama — istənilən yerdə internet olmadan (oflayn) oynaya biləcəyin sevimli, rahatladıcı və zəka inkişaf etdirən meyvə sıralama tapmaca oyunudur!

Qutuya toxun, eyni meyvələri bir yerə yığ və hər qutunu 4 eyni meyvə ilə doldurub möhürlə! Saniyələr içində öyrənilir, irəlilədikcə yeni mexanikalarla daha da maraqlı olur.

NİYƏ FRUIT FRIENDS?
• Şirin Meyvə Sıralama: Limon, çiyələk, qaragilə, alma, üzüm, portağal, şaftalı, qarpız, kivi, albalı, ananas və əjdaha meyvəsi ilə rəngarəng səviyyələr!
• Vaxt Təzyiqi Yoxdur: Öz tempində oyna. Çətinlik çəksən Geri Al, İpucu, Qarışdır və ya Əlavə Qutu istifadə et!
• Ağıllı Tapmaca Mexanikaları: Gizli yuxulu meyvələr, kilidli qutular, meyvə açarları, buzlu qutular və xüsusi rəflər!
• Gündəlik Sınaq, Şans Çarxı və Ulduz Sandığı: Hər gün yeni tapmaca həll et, çarxı fırlat və ulduz toplayıb sandıq aç!
• Oflayn Oyna: Wi-Fi olmadan hər yerdə əylən.

İndi yüklə və ən sevimli meyvə sıralama oyununa başla!""",
    ),
    "ru-RU": (
        "Fruit Friends: Сортировка",
        "Уютная головоломка с фруктами без интернета! Сортируй милые фрукты по коробкам!",
        """Fruit Friends: Сортировка — милая, расслабляющая и увлекательная головоломка для ума, в которую можно играть где угодно и даже без интернета (офлайн)!

Нажимай на коробки, перекладывай одинаковые фрукты и собирай по 4 штуки в каждом ящике, чтобы сочно запечатать его! Правила понятны за секунду, а новые механики делают каждый уровень интереснее.

ПОЧЕМУ ВАМ ПОНРАВИТСЯ FRUIT FRIENDS:
• Приятная сортировка фруктов: лимоны, клубника, черника, яблоки, виноград, апельсины, персики, арбузы, киви, вишня, ананасы и драгонфрут!
• Без таймера и стресса: играй в своём темпе. Нужна помощь? Используй Отмену, Подсказку, Перемешивание или Дополнительную коробку!
• Умные механики: сонные загадочные фрукты, закрытые ящики, ключи-фрукты, ледяные коробки и особые полки.
• Вызов дня, Колесо удачи и Звёздный сундук: проходи ежедневные задания, крути колесо и открывай сундуки за звёзды!
• Комбо, серии побед и скины: собирай комбо, выполняй миссии и открывай новые темы коробок и фонов.
• Игра офлайн: Wi-Fi не требуется — идеально для дороги и отдыха.

Скачай Fruit Friends прямо сейчас и насладись самой милой головоломкой на сортировку!""",
    ),
    "es-ES": (
        "Fruit Friends: Ordenar Frutas",
        "¡Puzle relajante sin internet! Ordena frutas adorables en cajas sin límite!",
        """¡Bienvenido a Fruit Friends: Ordenar Frutas! Un juego de puzle tierno, relajante y adictivo que puedes jugar en cualquier momento, incluso sin conexión ni Wi-Fi.

Toca una caja, junta frutas iguales y llena cada caja con 4 del mismo tipo para sellarla con una explosión jugosa. Fácil de aprender en segundos, pero lleno de giros ingeniosos para entrenar tu mente.

POR QUÉ TE ENCANTARÁ FRUIT FRIENDS:
• Clasificación satisfactoria: ordena limones, fresas, arándanos, manzanas, uvas, naranjas, melocotones, sandías, kiwis, cerezas, piñas y pitayas.
• Relajante y sin temporizador: juega a tu ritmo sin presión. ¿Atascado? Usa Deshacer, Pista, Mezclar o Caja Extra.
• Mecánicas inteligentes: frutas dormidas misteriosas, cajas cerradas, llaves de fruta, cajas heladas y estantes especiales.
• Reto Diario, Ruleta de la Suerte y Cofre Estelar: supera un nuevo reto cada día, gira la ruleta y consigue recompensas.
• Combos, rachas y temas: encadena combos, cumple misiones y desbloquea estilos de cajas y fondos.
• Juega sin internet: perfecto para viajes, vuelos y momentos de relax.

¡Descarga Fruit Friends ahora y disfruta del puzle de frutas más adorable de Google Play!""",
    ),
    "pt-BR": (
        "Fruit Friends: Ordenar Frutas",
        "Puzzle relaxante offline! Organize frutas fofas em caixas sem limite de tempo!",
        """Bem-vindo ao Fruit Friends: Ordenar Frutas — um jogo de quebra-cabeça fofo, relaxante e viciante que você pode jogar em qualquer lugar, mesmo offline e sem Wi-Fi!

Toque em uma caixa, junte frutas iguais e preencha cada caixote com 4 frutas idênticas para selá-lo! Fácil de aprender em segundos e cheio de desafios inteligentes para exercitar a mente.

POR QUE VOCÊ VAI AMAR FRUIT FRIENDS:
• Jogabilidade satisfatória: organize limões, morangos, mirtilos, maçãs, uvas, laranjas, pêssegos, melancias, kiwis, cerejas, abacaxis e pitayas!
• Relaxante e sem cronômetro: jogue no seu ritmo. Preso? Use Desfazer, Dica, Embaralhar ou Caixa Extra!
• Mecânicas criativas: frutas sonolentas misteriosas, caixas trancadas, chaves de fruta, caixas congeladas e prateleiras especiais.
• Desafio Diário, Roleta da Sorte e Baú Estelar: um novo desafio todo dia, prêmios na roleta e baús cheios de moedas!
• Combos, sequências e visuais: faça combos, conclua missões e desbloqueie temas de caixas e fundos.
• Jogue offline: sem precisar de internet, perfeito para viagens e pausas relaxantes.

Baixe Fruit Friends agora e divirta-se com o puzzle de organização mais fofo do Google Play!""",
    ),
    "de-DE": (
        "Fruit Friends: Früchte-Puzzle",
        "Entspannendes Offline-Sortierspiel! Sortiere süße Früchte ohne Zeitdruck!",
        """Willkommen bei Fruit Friends: Früchte-Puzzle — einem niedlichen, entspannenden und cleveren Sortierspiel, das du überall und sogar komplett offline ohne WLAN spielen kannst!

Tippe eine Kiste an, lege gleiche Früchte zusammen und fülle jede Kiste mit 4 identischen Früchten, um sie saftig zu versiegeln! In Sekunden gelernt und voller kniffliger Überraschungen.

WARUM DU FRUIT FRIENDS LIEBEN WIRST:
• Befriedigendes Sortieren: Sortiere Zitronen, Erdbeeren, Blaubeeren, Äpfel, Trauben, Orangen, Pfirsiche, Wassermelonen, Kiwis, Kirschen, Ananas und Drachenfrüchte!
• Ohne Timer & stressfrei: Spiele in deinem Tempo. Hilfe nötig? Nutze Rückgängig, Tipp, Mischen oder Extra-Kiste!
• Clevere Rätsel-Mechaniken: Verschlafene Geheimfrüchte, verschlossene Kisten, Frucht-Schlüssel, Eis-Kisten und Mini-Regale.
• Tagesrätsel, Glücksrad & Sternentruhe: Jeden Tag eine neue Herausforderung, tägliche Gewinne und Truhen voller Belohnungen!
• Kombos, Serien & Designs: Sammle Kombo-Boni, erfülle Missionen und schalte neue Kisten- und Hintergrund-Themes frei.
• Jederzeit offline spielbar: Ideal für Reisen, Flüge und gemütliche Pausen.

Lade Fruit Friends jetzt herunter und genieße das süßeste Sortier-Puzzle bei Google Play!""",
    ),
    "fr-FR": (
        "Fruit Friends : Tri de Fruits",
        "Puzzle relaxant hors ligne ! Triez d'adorables fruits sans chrono ni Wi-Fi !",
        """Bienvenue dans Fruit Friends : Tri de Fruits — un jeu de réflexion mignon, apaisant et malin, jouable partout et même hors ligne sans Wi-Fi !

Touchez une caisse, regroupez les fruits identiques et remplissez chaque boîte de 4 fruits pareils pour la sceller ! Simple à comprendre en quelques secondes, mais riche en astuces pour stimuler votre esprit.

POURQUOI VOUS ALLEZ ADORER FRUIT FRIENDS :
• Tri de fruits ultra satisfaisant : citrons, fraises, myrtilles, pommes, raisins, oranges, pêches, pastèques, kiwis, cerises, ananas et fruits du dragon !
• Sans chronomètre ni stress : jouez à votre rythme. Bloqué ? Utilisez Annuler, Indice, Mélanger ou Caisse Bonus !
• Mécaniques ingénieuses : fruits endormis mystères, caisses verrouillées, clés-fruits, boîtes glacées et mini-étagères.
• Défi du Jour, Roue de la Chance & Coffre d'Étoiles : un défi quotidien inédit, des tours gratuits et des coffres à débloquer !
• Combos, séries & thèmes : enchaînez les combos, complétez des missions et débloquez des apparences de caisses et de décors.
• Jouable hors ligne : parfait dans les transports, en avion ou pour une pause détente.

Téléchargez Fruit Friends dès maintenant et profitez du plus mignon des puzzles de tri sur Google Play !""",
    ),
    "it-IT": (
        "Fruit Friends: Ordina Frutta",
        "Puzzle rilassante offline! Ordina frutti carini nelle casse senza timer!",
        """Benvenuto in Fruit Friends: Ordina Frutta — un gioco rompicapo carino, rilassante e coinvolgente da giocare ovunque, anche offline senza Wi-Fi!

Tocca una cassa, sposta i frutti uguali insieme e riempi ogni cassetta con 4 frutti identici per sigillarla! Facile da imparare in pochi secondi e ricco di meccaniche intelligenti.

PERCHÉ AMERAI FRUIT FRIENDS:
• Gameplay appagante: ordina limoni, fragole, mirtilli, mele, uva, arance, pesche, angurie, kiwi, ciliegie, ananas e pitaya!
• Senza timer e zero stress: gioca con calma. Bloccato? Usa Annulla, Suggerimento, Mescola o Cassa Extra!
• Meccaniche originali: frutti assonnati misteriosi, casse bloccate, chiavi di frutta, casse ghiacciate e mensole speciali.
• Sfida Giornaliera, Ruota della Fortuna e Forziere Stellare: premi nuovi ogni giorno!
• Combo, serie di vittorie e temi: sblocca nuovi stili per casse e sfondi.
• Gioca offline: ideale in viaggio e nelle pause rilassanti.

Scarica subito Fruit Friends e divertiti con il puzzle di ordinamento più dolce di Google Play!""",
    ),
    "nl-NL": (
        "Fruit Friends: Fruit Puzzel",
        "Ontspannende offline sorteerpuzzel! Sorteer schattig fruit zonder tijdslimiet!",
        """Welkom bij Fruit Friends: Fruit Puzzel — een schattige, ontspannende hersenkraker die je overal kunt spelen, zelfs volledig offline zonder wifi!

Tik op een kist, plaats dezelfde vruchten bij elkaar en vul elke kist met 4 gelijke vruchten om hem te verzegelen. Makkelijk te leren, verrassend uitdagend!

WAAROM JE FRUIT FRIENDS GEWELDIG ZULT VINDEN:
• Heerlijk fruitsorteren: citroenen, aardbeien, bosbessen, appels, druiven, sinaasappels, perziken, watermeloenen, kiwi's, kersen, ananassen en drakenfruit!
• Geen timer, geen stress: speel op je eigen tempo met Ongedaan maken, Hint, Schudden en Extra Kist.
• Slimme puzzelmechanieken: slaperige mysterievruchten, gesloten kisten, ijskisten en speciale planken.
• Dagelijkse Uitdaging, Rad van Fortuin & Sterrenkist: elke dag nieuwe beloningen!
• Combo's, missies & thema's: ontgrendel leuke kist- en achtergrondstijlen.
• Altijd offline speelbaar: perfect voor onderweg en ontspannen pauzes.

Download Fruit Friends nu en geniet van de schattigste sorteerpuzzel op Google Play!""",
    ),
    "pl-PL": (
        "Fruit Friends: Sortuj Owoce",
        "Relaksująca łamigłówka offline! Sortuj słodkie owoce w skrzynkach bez czasu!",
        """Witaj w Fruit Friends: Sortuj Owoce — uroczej, relaksującej grze logicznej, w którą zagrasz wszędzie, nawet bez internetu i Wi-Fi!

Dotknij skrzynki, przekładaj pasujące owoce i wypełnij każdą skrzynkę 4 takimi samymi owocami, aby ją zamknąć! Proste zasady i mnóstwo sprytnych zagadek.

DLACZEGO POKOCHASZ FRUIT FRIENDS:
• Satysfakcjonujące sortowanie: cytryny, truskawki, borówki, jabłka, winogrona, pomarańcze, brzoskwinie, arbuzy, kiwi, wiśnie, ananasy i pitaje!
• Bez limitu czasu: graj spokojnie we własnym tempie. Używaj Cofnij, Podpowiedź, Tasuj lub Dodatkowa Skrzynka!
• Sprytne mechaniki: senne owoce-niespodzianki, zamknięte skrzynki, owocowe klucze i lodowe skrzynki.
• Wyzwanie Dnia, Koło Fortuny i Gwiezdna Skrzynia: codzienne nagrody i bonusy!
• Komba, serie zwycięstw i skórki: odblokowuj nowe style skrzynek i teł.
• Gra offline: idealna w podróży i w wolnej chwili.

Pobierz Fruit Friends już teraz i baw się w najsłodszej grze w sortowanie!""",
    ),
    "uk": (
        "Fruit Friends: Сортування",
        "Затишна головоломка з фруктами офлайн! Сортуй милі фрукти без таймера!",
        """Fruit Friends: Сортування — мила, розслаблююча головоломка для тренування мозку, у яку можна грати будь-де, навіть без інтернету та Wi-Fi!

Натискай на коробки, перекладай однакові фрукти та збирай по 4 в кожному ящику, щоб запечатати його! Легко навчитися за секунду й неможливо відірватися.

ЧОМУ ВАМ СПОДОБАЄТЬСЯ FRUIT FRIENDS:
• Приємне сортування фруктів: лимони, полуниця, лохина, яблука, виноград, апельсини, персики, кавуни, ківі, вишні, ананаси та драгонфрут!
• Без таймера та стресу: грай у своєму темпі з функціями Скасувати, Підказка, Перемішати та Додаткова коробка.
• Цікаві механіки: сонні загадкові фрукти, замкнені ящики, ключі-фрукти та крижані коробки.
• Щоденний виклик, Колесо фортуни та Зіркова скриня: нові нагороди щодня!
• Комбо, серії перемог і скіни: відкривай стильні теми коробок і фонів.
• Гра офлайн: ідеально для подорожей та відпочинку.

Завантажуй Fruit Friends прямо зараз і насолоджуйся наймилішою головоломкою!""",
    ),
    "ar": (
        "Fruit Friends: فرز الفواكه",
        "لعبة ألغاز فرز فواكه مريحة بدون إنترنت! رتب الفواكه اللطيفة بلا مؤقت!",
        """مرحباً بك في Fruit Friends: فرز الفواكه — لعبة ألغاز لطيفة ومريحة لتنشيط العقل يمكنك لعبها في أي وقت ومكان، حتى بدون إنترنت أو واي فاي!

اضغط على الصندوق، اجمع الفواكه المتشابهة معاً، واملأ كل صندوق بـ 4 فواكه متطابقة لإغلاقه! سهلة التعلم في ثوانٍ ومليئة بالتحديات الذكية.

لماذا ستحب Fruit Friends:
• فرز فواكه ممتع: رتب الليمون والفراولة والتوت والتفاح والعنب والبرتقال والخوخ والبطيخ والكيوي والكرز والأناناس وفاكهة التنين!
• بدون مؤقت أو توتر: العب بهدوء واستخدم التراجع أو التلميح أو الخلط أو الصندوق الإضافي عند الحاجة.
• آليات ألغاز ذكية: فواكه غامضة نائمة، صناديق مقفلة، مفاتيح فواكه، وصناديق جليدية.
• التحدي اليومي وعجلة الحظ وصندوق النجوم: مكافآت جديدة كل يوم!
• كومبو وسلاسل فوز ومظاهر رائعة للصناديق والخلفيات.
• العب أوفلاين في أي وقت بدون إنترنت.

حمّل Fruit Friends الآن واستمتع بألطف لعبة فرز فواكه على Google Play!""",
    ),
    "fa": (
        "Fruit Friends: جورچین میوه",
        "پازل آرامش‌بخش و آفلاین چیدن میوه‌ها! بدون محدودیت زمان بازی کن!",
        """به Fruit Friends: جورچین میوه خوش آمدید — یک بازی فکری بامزه و آرامش‌بخش که می‌توانید در هر زمان و مکان، حتی بدون اینترنت (آفلاین) بازی کنید!

روی جعبه ضربه بزنید، میوه‌های هم‌شکل را کنار هم بگذارید و هر جعبه را با ۴ میوه یکسان پر و بسته‌بندی کنید! یادگیری در چند ثانیه و پر از معماهای هوشمندانه.

چرا عاشق Fruit Friends می‌شوید:
• مرتب‌سازی لذت‌بخش میوه‌ها: لیمو، توت‌فرنگی، بلوبری، سیب، انگور، پرتقال، هلو، هندوانه، کیوی، گیلاس و آناناس!
• بدون تایمر و بدون استرس: با آرامش بازی کنید و از برگشت، راهنما، برزدن یا جعبه اضافه کمک بگیرید.
• مکانیک‌های جذاب: میوه‌های خواب‌آلود مرموز، جعبه‌های قفل‌شده و جعبه‌های یخی.
• چالش روزانه، گردونه شانس و صندوق ستاره با جوایز روزانه!
• کامبو، ماموریت‌ها و پوسته‌های متنوع برای جعبه‌ها و پس‌زمینه.
• بازی کاملاً آفلاین بدون نیاز به وای‌فای.

همین حالا Fruit Friends را دانلود کنید و از شیرین‌ترین پازل مرتب‌سازی لذت ببرید!""",
    ),
    "hi-IN": (
        "Fruit Friends: फ्रूट सॉर्ट",
        "आरामदायक ऑफलाइन फ्रूट सॉर्ट पज़ल! बिना टाइमर प्यारे फल बॉक्स में सजाएं!",
        """Fruit Friends: फ्रूट सॉर्ट पज़ल में आपका स्वागत है — एक प्यारा, आरामदायक और दिमाग तेज़ करने वाला फ्रूट सॉर्टिंग गेम, जिसे आप बिना इंटरनेट (ऑफलाइन) कहीं भी खेल सकते हैं!

बॉक्स पर टैप करें, एक जैसे फलों को साथ रखें और हर क्रेट को 4 एक जैसे फलों से भरकर सील करें! सेकंडों में सीखें और मज़ेदार पहेलियों का आनंद लें।

आपको Fruit Friends क्यों पसंद आएगा:
• मज़ेदार फ्रूट सॉर्टिंग: नींबू, स्ट्रॉबेरी, ब्लूबेरी, सेब, अंगूर, संतरा, आड़ू, तरबूज, कीवी, चेरी और अनानास!
• बिना टाइमर, जीरो तनाव: अपनी गति से खेलें। Undo, Hint, Shuffle या Extra Box का उपयोग करें।
• स्मार्ट पज़ल मैकेनिक्स: रहस्यमयी फल, लॉक बॉक्स, फ्रूट की और बर्फीले बॉक्स।
• डेली चैलेंज, लकी स्पिन और स्टार चेस्ट: हर दिन नए इनाम जीतें!
• कॉम्बो, मिशन और खूबसूरत बॉक्स व बैकग्राउंड स्किन्स।
• कभी भी ऑफलाइन खेलें — वाई-फाई की ज़रूरत नहीं!

अभी Fruit Friends डाउनलोड करें और सबसे प्यारे सॉर्टिंग पज़ल का मज़ा लें!""",
    ),
    "id": (
        "Fruit Friends: Sortir Buah",
        "Puzzle sortir buah santai offline! Susun buah lucu ke kotak tanpa timer!",
        """Selamat datang di Fruit Friends: Sortir Buah — game puzzle sortir buah yang lucu, santai, dan mengasah otak yang bisa dimainkan kapan saja, bahkan offline tanpa Wi-Fi!

Ketuk kotak, satukan buah yang sama, dan isi setiap peti dengan 4 buah serupa untuk menyegelnya! Mudah dipelajari dalam hitungan detik, penuh kejutan seru.

KENAPA KAMU AKAN SUKA FRUIT FRIENDS:
• Sortir Buah Memuaskan: susun lemon, stroberi, bluberi, apel, anggur, jeruk, persik, semangka, kiwi, ceri, nanas, dan buah naga!
• Santai & Tanpa Timer: main sesuai ritmemu. Gunakan Undo, Petunjuk, Acak, atau Kotak Ekstra kapan saja!
• Mekanik Cerdas: buah misteri mengantuk, kotak terkunci, kunci buah, dan kotak es.
• Tantangan Harian, Roda Keberuntungan & Peti Bintang: hadiah baru setiap hari!
• Kombo, Misi & Skin: buka tema kotak dan latar belakang keren.
• Main Offline Kapan Saja: cocok untuk perjalanan dan waktu santai.

Unduh Fruit Friends sekarang dan nikmati puzzle sortir buah paling menggemaskan di Google Play!""",
    ),
    "ms": (
        "Fruit Friends: Susun Buah",
        "Teka-teki susun buah santai luar talian! Susun buah comel tanpa pemasa!",
        """Selamat datang ke Fruit Friends: Susun Buah — permainan teka-teki comel, santai dan mengasah minda yang boleh dimainkan bila-bila masa, walaupun luar talian tanpa Wi-Fi!

Ketik kotak, kumpulkan buah yang sama dan penuhkan setiap peti dengan 4 buah serupa untuk menutupnya! Mudah dipelajari dan penuh cabaran pintar.

MENGAPA ANDA AKAN SUKA FRUIT FRIENDS:
• Susunan Buah Memuaskan: lemon, strawberi, beri biru, epal, anggur, oren, pic, tembikai, kiwi, ceri, nanas dan buah naga!
• Tanpa Pemasa & Bebas Tekanan: guna Buat Asal, Petunjuk, Kocok atau Kotak Tambahan bila perlu.
• Mekanik Pintar: buah misteri, kotak berkunci, kunci buah dan kotak ais.
• Cabaran Harian, Roda Bertuah & Peti Bintang dengan ganjaran harian!
• Kombo, Misi & Tema kotak serta latar belakang yang cantik.
• Main Luar Talian bila-bila masa.

Muat turun Fruit Friends sekarang dan nikmati teka-teki susun buah paling comel!""",
    ),
    "vi": (
        "Fruit Friends: Xếp Trái Cây",
        "Game xếp trái cây thư giãn offline! Xếp hoa quả dễ thương không giới hạn giờ!",
        """Chào mừng đến với Fruit Friends: Xếp Trái Cây — trò chơi giải đố dễ thương, thư giãn và rèn luyện trí não, chơi mọi lúc mọi nơi ngay cả khi offline không cần Wi-Fi!

Chạm vào hộp, gom các loại trái cây giống nhau và lấp đầy 4 quả cùng loại để đóng gói! Dễ học trong vài giây nhưng đầy thử thách thông minh.

TẠI SAO BẠN SẼ YÊU FRUIT FRIENDS:
• Xếp trái cây cực đã: chanh, dâu tây, việt quất, táo, nho, cam, đào, dưa hấu, kiwi, anh đào, dứa và thanh long!
• Không giới hạn thời gian: thoải mái thư giãn, dùng Hoàn tác, Gợi ý, Xáo trộn hoặc Thêm hộp bất cứ lúc nào.
• Cơ chế sáng tạo: trái cây bí ẩn, hộp khóa, chìa khóa trái cây và hộp băng.
• Thử Thách Hàng Ngày, Vòng Quay May Mắn & Rương Sao: nhận thưởng mỗi ngày!
• Combo, Nhiệm vụ & Giao diện hộp và hình nền siêu đẹp.
• Chơi offline hoàn toàn mọi lúc mọi nơi.

Tải ngay Fruit Friends và tận hưởng game xếp trái cây dễ thương nhất trên Google Play!""",
    ),
    "th": (
        "Fruit Friends: เรียงผลไม้",
        "เกมเรียงผลไม้สุดน่ารักเล่นออฟไลน์ได้! ผ่อนคลายไม่จับเวลา ฝึกสมองเพลินๆ!",
        """ยินดีต้อนรับสู่ Fruit Friends: เรียงผลไม้ — เกมปริศนาเรียงผลไม้สุดน่ารัก เล่นเพลิน ฝึกสมอง และเล่นแบบออฟไลน์ได้ทุกที่โดยไม่ต้องใช้ Wi-Fi!

แตะกล่อง ย้ายผลไม้ชนิดเดียวกันมาไว้ด้วยกัน และเติมให้ครบ 4 ลูกเพื่อปิดกล่อง! เล่นง่ายในไม่กี่วินาที แต่มีลูกเล่นสุดฉลาดรออยู่ทุกด่าน

ทำไมคุณจะหลงรัก Fruit Friends:
• เรียงผลไม้สุดเพลิน: มะนาว สตรอว์เบอร์รี บลูเบอร์รี แอปเปิล องุ่น ส้ม พีช แตงโม กีวี เชอร์รี สับปะรด และแก้วมังกร!
• ผ่อนคลาย ไม่จับเวลา: เล่นตามจังหวะของคุณ ใช้ย้อนกลับ คำใบ้ สลับ หรือเพิ่มกล่องได้ตลอด!
• กลไกปริศนาสุดสร้างสรรค์: ผลไม้ปริศนา กล่องล็อก กุญแจผลไม้ และกล่องน้ำแข็ง
• ภารกิจรายวัน วงล้อนำโชค และหีบดาว พร้อมของรางวัลทุกวัน!
• คอมโบ ภารกิจ และธีมกล่องกับพื้นหลังน่ารักมากมาย
• เล่นออฟไลน์ได้ทุกที่ทุกเวลา

ดาวน์โหลด Fruit Friends เลยตอนนี้ แล้วสนุกกับเกมเรียงผลไม้ที่น่ารักที่สุด!""",
    ),
    "ja-JP": (
        "Fruit Friends：フルーツ仕分けパズル",
        "オフラインで遊べる癒やしのフルーツ仕分けパズル！時間制限なしで脳トレ！",
        """『Fruit Friends：フルーツ仕分けパズル』へようこそ！Wi-Fiなしのオフラインでもいつでも遊べる、かわいくて癒やされる脳トレ仕分けパズルゲームです！

箱をタップして同じフルーツを集め、4つ揃えてジューシーに箱詰めしよう！数秒で覚えられる簡単ルールなのに、奥深いギミックで飽きずに楽しめます。

Fruit Friendsの魅力：
• 気持ちいいフルーツ仕分け：レモン、イチゴ、ブルーベリー、リンゴ、ブドウ、オレンジ、モモ、スイカ、キウイ、チェリー、パイナップル、ドラゴンフルーツが登場！
• 時間制限なしでリラックス：自分のペースでプレイ可能。困ったら「戻す」「ヒント」「シャッフル」「箱を追加」を使おう！
• ユニークなギミック：眠るミステリーフルーツ、鍵付きボックス、氷ボックス、特別な棚など盛りだくさん！
• デイリーチャレンジ・ラッキースピン・スター宝箱：毎日遊んで豪華報酬をゲット！
• コンボ・ミッション・着せ替えスキン：箱や背景のテーマをアンロック！
• 完全オフライン対応：通勤・フライト・休憩時間にぴったり。

今すぐFruit Friendsをダウンロードして、最高にかわいい仕分けパズルを楽しもう！""",
    ),
    "ko-KR": (
        "Fruit Friends: 과일 정렬 퍼즐",
        "오프라인 힐링 과일 정렬 퍼즐! 시간 제한 없이 귀여운 과일을 상자에 담아요!",
        """Fruit Friends: 과일 정렬 퍼즐에 오신 것을 환영합니다! 와이파이 없이 오프라인에서도 언제 어디서나 즐길 수 있는 귀엽고 힐링되는 두뇌 퍼즐 게임입니다!

상자를 탭해 같은 과일을 모으고, 한 상자에 4개를 채워 상쾌하게 포장하세요! 몇 초 만에 익히는 쉬운 규칙과 다양한 퍼즐 기믹이 기다립니다.

Fruit Friends가 특별한 이유:
• 상쾌한 과일 정렬: 레몬, 딸기, 블루베리, 사과, 포도, 오렌지, 복숭아, 수박, 키위, 체리, 파인애플, 용과까지!
• 시간 제한 없는 힐링 플레이: 되돌리기, 힌트, 섞기, 추가 상자로 부담 없이 즐기세요!
• 기발한 퍼즐 기믹: 졸린 미스터리 과일, 잠긴 상자, 과일 열쇠, 얼음 상자 등 다채로운 스테이지!
• 일일 챌린지, 럭키 스핀 & 스타 상자: 매일 새로운 보상 획득!
• 콤보, 미션 & 스킨: 멋진 상자와 배경 테마를 잠금 해제하세요.
• 완벽한 오프라인 지원: 비행기나 이동 중에도 편하게 플레이!

지금 Fruit Friends를 다운로드하고 가장 귀여운 과일 정렬 퍼즐을 시작하세요!""",
    ),
    "zh-CN": (
        "Fruit Friends：水果分类益智游戏",
        "轻松解压的离线水果分类拼图！整理可爱水果，无时间限制随时畅玩！",
        """欢迎来到《Fruit Friends：水果分类益智游戏》——一款可爱、放松又益智的水果整理游戏，无需Wi-Fi即可随时离线畅玩！

点击箱子，把相同的水果放到一起，凑齐4个即可装箱封口！几秒即可上手，还有丰富的创意机关让大脑保持活跃。

为什么你会爱上 Fruit Friends：
• 解压水果分类：整理柠檬、草莓、蓝莓、苹果、葡萄、橙子、桃子、西瓜、猕猴桃、樱桃、菠萝和火龙果！
• 无倒计时零压力：按自己的节奏畅玩，随时可使用撤销、提示、洗牌或额外箱子！
• 创意关卡机关：神秘瞌睡水果、上锁木箱、水果钥匙、冰冻箱子和迷你货架。
• 每日挑战、幸运转盘与星光宝箱：每天都有丰厚奖励！
• 连击加成、任务与主题皮肤：解锁精美箱子与背景皮肤。
• 随时离线畅玩：通勤、飞行和休闲放松的最佳伴侣。

立即下载 Fruit Friends，体验 Google Play 最可爱的水果分类益智游戏！""",
    ),
    "zh-TW": (
        "Fruit Friends：水果分類益智遊戲",
        "輕鬆療癒的離線水果分類拼圖！整理可愛水果，無時間限制隨時暢玩！",
        """歡迎來到《Fruit Friends：水果分類益智遊戲》——一款可愛、放鬆又動腦的水果整理遊戲，無需 Wi-Fi 也能隨時離線遊玩！

點擊箱子，將相同水果移在一起，集滿 4 個即可封箱！幾秒鐘就能上手，還有滿滿創意關卡等你挑戰。

你會愛上 Fruit Friends 的理由：
• 療癒水果分類：檸檬、草莓、藍莓、蘋果、葡萄、柳橙、水蜜桃、西瓜、奇異果、櫻桃、鳳梨與火龍果！
• 無計時零壓力：依照自己的節奏遊玩，隨時使用復原、提示、洗牌或額外箱子！
• 創意益智機關：神秘瞌睡水果、上鎖木箱、水果鑰匙、冰凍箱子與迷你貨架。
• 每日挑戰、幸運轉盤與星光寶箱：天天領取豐厚獎勵！
• 連擊加分、任務與主題外觀：解鎖精美箱子與背景主題。
• 隨時離線暢玩：通勤、搭機與休息時的最佳夥伴。

立即下載 Fruit Friends，享受最可愛的水果分類益智遊戲！""",
    ),
    "cs-CZ": (
        "Fruit Friends: Třídění ovoce",
        "Relaxační offline logická hra! Roztřiď roztomilé ovoce do beden bez časovače!",
        """Vítej ve Fruit Friends: Třídění ovoce — roztomilé a relaxační logické hře, kterou můžeš hrát kdykoli a kdekoli, i offline bez Wi-Fi!

Klepni na bednu, přesuň stejné ovoce k sobě a naplň každou bednu 4 stejnými kousky! Snadné na pochopení a plné chytrých hádanek.

PROČ SI ZAMILUJEŠ FRUIT FRIENDS:
• Uspokojivé třídění ovoce: citrony, jahody, borůvky, jablka, hrozny, pomeranče, broskve, melouny, kiwi, třešně a ananasy!
• Bez časovače a stresu: hraj vlastním tempem s funkcemi Zpět, Nápověda, Zamíchat a Extra bedna.
• Chytré herní prvky: ospalé tajemné ovoce, zamčené bedny, ovocné klíče a ledové bedny.
• Denní výzva, Kolo štěstí a Hvězdná truhla s odměnami každý den!
• Komba, mise a nové motivy beden i pozadí.
• Hraj kdykoli offline bez internetu.

Stáhni si Fruit Friends ještě dnes a užij si nejroztomilejší třídicí hru!""",
    ),
    "da-DK": (
        "Fruit Friends: Frugtsortering",
        "Afslappende offline puslespil! Sorter søde frugter i kasser uden tidsgrænse!",
        """Velkommen til Fruit Friends: Frugtsortering — et nuttet, afslappende og sjovt puslespil, du kan spille overalt, helt offline uden Wi-Fi!

Tryk på en kasse, saml ens frugter, og fyld hver kasse med 4 ens frugter for at lukke den! Nemt at lære og fyldt med smarte udfordringer.

DERFOR VIL DU ELSKE FRUIT FRIENDS:
• Tilfredsstillende sortering: citroner, jordbær, blåbær, æbler, druer, appelsiner, ferskner, vandmeloner, kiwi, kirsebær og ananas!
• Ingen timer, ingen stress: spil i dit eget tempo med Fortryd, Tip, Bland og Ekstra kasse.
• Sjove mekanikker: søvnige mystiske frugter, låste kasser, frugt-nøgler og iskasser.
• Daglig udfordring, Lykkehjul og Stjernekiste med daglige belønninger!
• Kombinationer, missioner og flotte temaer til kasser og baggrunde.
• Spil offline når som helst.

Download Fruit Friends nu og nyd det sødeste sorteringsspil på Google Play!""",
    ),
    "el-GR": (
        "Fruit Friends: Ταξινόμηση",
        "Χαλαρωτικό παζλ ταξινόμησης φρούτων offline! Χωρίς χρονόμετρο και χωρίς Wi-Fi!",
        """Καλώς ήρθες στο Fruit Friends — ένα χαριτωμένο, χαλαρωτικό παιχνίδι παζλ ταξινόμησης φρούτων που παίζεται παντού, ακόμα και offline χωρίς Wi-Fi!

Πάτησε ένα κουτί, μάζεψε ίδια φρούτα μαζί και γέμισε κάθε καφάσι με 4 ίδια φρούτα! Εύκολο στην εκμάθηση και γεμάτο έξυπνες προκλήσεις.

ΓΙΑΤΙ ΘΑ ΛΑΤΡΕΨΕΙΣ ΤΟ FRUIT FRIENDS:
• Απολαυστική ταξινόμηση φρούτων: λεμόνια, φράουλες, μύρτιλα, μήλα, σταφύλια, πορτοκάλια, ροδάκινα, καρπούζια, ακτινίδια, κεράσια και ανανάδες!
• Χωρίς χρονόμετρο & χωρίς άγχος: παίξε με τον ρυθμό σου με Αναίρεση, Υπόδειξη, Ανακάτεμα και Έξτρα Κουτί.
• Έξυπνοι μηχανισμοί: μυστηριώδη φρούτα, κλειδωμένα κουτιά και παγωμένα κιβώτια.
• Καθημερινή Πρόκληση, Τροχός της Τύχης & Σεντούκι Αστεριών!
• Κόμπο, αποστολές και όμορφα θέματα.
• Παίξε offline όποτε θέλεις.

Κατέβασε το Fruit Friends τώρα και απόλαυσε το πιο χαριτωμένο παζλ!""",
    ),
    "fi-FI": (
        "Fruit Friends: Hedelmäpulma",
        "Rentouttava offline-lajittelupeli! Lajittele söpöjä hedelmiä ilman aikarajaa!",
        """Tervetuloa Fruit Friends: Hedelmäpulmaan — söpöön ja rentouttavaan lajittelupeliin, jota voit pelata missä tahansa, myös offline-tilassa ilman Wi-Fiä!

Napauta laatikkoa, yhdistä samanlaiset hedelmät ja täytä jokainen laatikko 4 samalla hedelmällä! Helppo oppia sekunneissa ja täynnä kekseliäitä pulmia.

MIKSI IHASTUT FRUIT FRIENDSIIN:
• Tyydyttävä lajittelu: sitruunoita, mansikoita, mustikoita, omenoita, viinirypäleitä, appelsiineja, persikoita, vesimeloneja, kiivejä, kirsikoita ja ananaksia!
• Ei ajastinta eikä stressiä: pelaa omaan tahtiin Kumoa-, Vihje-, Sekoita- ja Lisälaatikko-avuilla.
• Nokkelia mekaniikkoja: uneliaat mysteerihedelmät, lukitut laatikot ja jäälaatikot.
• Päivän haaste, Onnenpyörä ja Tähtiarkku palkintoineen!
• Kombot, tehtävät ja upeat ulkoasut laatikoille ja taustoille.
• Pelaa offline-tilassa milloin vain.

Lataa Fruit Friends nyt ja nauti Google Playn suloisimmasta lajittelupulmapelistä!""",
    ),
    "hu-HU": (
        "Fruit Friends: Gyümölcs Puzzle",
        "Pihentető offline logikai játék! Válogass cuki gyümölcsöket időkorlát nélkül!",
        """Üdv a Fruit Friends: Gyümölcs Puzzle világában — egy aranyos, pihentető logikai játék, amelyet bárhol játszhatsz, akár offline, Wi-Fi nélkül is!

Koppints egy ládára, tedd egymás mellé az egyforma gyümölcsöket, és tölts meg minden ládát 4 azonos gyümölccsel! Másodpercek alatt megtanulható, mégis tele van okos fordulatokkal.

MIÉRT FOGOD IMÁDNI A FRUIT FRIENDST:
• Örömteli válogatás: citrom, eper, áfonya, alma, szőlő, narancs, őszibarack, dinnye, kivi, cseresznye és ananász!
• Időkorlát és stressz nélkül: játssz a saját tempódban Visszavonás, Tipp, Keverés és Extra láda segítséggel.
• Kreatív elemek: álmos rejtélyes gyümölcsök, zárt ládák és jeges ládák.
• Napi Kihívás, Szerencsekerék és Csillagláda napi jutalmakkal!
• Kombók, küldetések és gyönyörű témák.
• Játssz offline bármikor.

Töltsd le a Fruit Friendst most, és élvezd a legcukibb válogatós puzzle játékot!""",
    ),
    "iw-IL": (
        "Fruit Friends: מיון פירות",
        "פאזל מיון פירות מרגיע ללא אינטרנט! מיינו פירות חמודים לקופסאות בלי טיימר!",
        """ברוכים הבאים ל-Fruit Friends: מיון פירות — משחק פאזל חמוד, מרגיע ומאתגר שאפשר לשחק בכל מקום, גם אופליין בלי Wi-Fi!

הקישו על קופסה, סדרו פירות זהים יחד ומלאו כל ארגז ב-4 פירות דומים כדי לסגור אותו! קל ללמוד בשניות ומלא בטוויסטים חכמים.

למה תאהבו את Fruit Friends:
• מיון פירות מספק: לימונים, תותים, אוכמניות, תפוחים, ענבים, תפוזים, אפרסקים, אבטיחים, קיווי, דובדבנים ואננס!
• ללא טיימר וללא לחץ: שחקו בקצב שלכם עם ביטול, רמז, ערבוב וקופסה נוספת.
• מכניקות חכמות: פירות מסתוריים, קופסאות נעולות וקופסאות קרח.
• אתגר יומי, גלגל המזל ותיבת כוכבים עם פרסים מדי יום!
• קומבואים, משימות וערכות עיצוב לקופסאות ולרקעים.
• משחק אופליין מלא בכל זמן.

הורידו את Fruit Friends עכשיו ותיהנו ממשחק המיון הכי חמוד ב-Google Play!""",
    ),
    "no-NO": (
        "Fruit Friends: Fruktsortering",
        "Avslappende offline puslespill! Sorter søte frukter i kasser uten tidsgrense!",
        """Velkommen til Fruit Friends: Fruktsortering — et søtt, avslappende og smart puslespill du kan spille overalt, helt offline uten Wi-Fi!

Trykk på en kasse, samle like frukter og fyll hver kasse med 4 like frukter for å lukke den! Lett å lære og fullt av morsomme utfordringer.

DERFOR VIL DU ELSKE FRUIT FRIENDS:
• Tilfredsstillende sortering: sitroner, jordbær, blåbær, epler, druer, appelsiner, fersken, vannmelon, kiwi, kirsebær og ananas!
• Ingen tidtaker, null stress: spill i ditt eget tempo med Angre, Hint, Bland og Ekstra kasse.
• Smarte mekanikker: søvnige mystiske frukter, låste kasser og iskasser.
• Daglig utfordring, Lykkehjul og Stjernekiste med belønninger hver dag!
• Komboer, oppdrag og fine temaer for kasser og bakgrunner.
• Spill offline når som helst.

Last ned Fruit Friends nå og nyt det søteste sorteringsspillet på Google Play!""",
    ),
    "ro": (
        "Fruit Friends: Sortare Fructe",
        "Puzzle relaxant offline! Sortează fructe drăguțe în lăzi fără limită de timp!",
        """Bun venit la Fruit Friends: Sortare Fructe — un joc puzzle drăguț, relaxant și captivant pe care îl poți juca oriunde, chiar și offline fără Wi-Fi!

Atinge o ladă, adună fructele identice și umple fiecare ladă cu 4 fructe la fel pentru a o sigila! Ușor de învățat în câteva secunde și plin de provocări inteligente.

DE CE VEI IUBI FRUIT FRIENDS:
• Sortare satisfăcătoare: lămâi, căpșuni, afine, mere, struguri, portocale, piersici, pepeni, kiwi, cireșe și ananas!
• Fără cronometru și fără stres: joacă în ritmul tău cu Anulează, Indiciu, Amestecă și Ladă Extra.
• Mecanici ingenioase: fructe misterioase, lăzi încuiate și lăzi înghețate.
• Provocare Zilnică, Roata Norocului și Cufărul cu Stele!
• Combo-uri, misiuni și teme frumoase pentru lăzi și fundaluri.
• Joacă offline oricând.

Descarcă Fruit Friends acum și bucură-te de cel mai drăguț puzzle de sortare!""",
    ),
    "sv-SE": (
        "Fruit Friends: Fruktsortering",
        "Avkopplande offline-pussel! Sortera söta frukter i lådor utan tidsgräns!",
        """Välkommen till Fruit Friends: Fruktsortering — ett gulligt, avkopplande och smart pusselspel du kan spela överallt, även offline utan Wi-Fi!

Tryck på en låda, flytta ihop matchande frukter och fyll varje låda med 4 likadana frukter! Lätt att lära sig på sekunder och fullt av kluriga nivåer.

DÄRFÖR KOMMER DU ÄLSKA FRUIT FRIENDS:
• Tillfredsställande sortering: citroner, jordgubbar, blåbär, äpplen, vindruvor, apelsiner, persikor, vattenmeloner, kiwi, körsbär och ananas!
• Ingen timer, ingen stress: spela i din egen takt med Ångra, Tips, Blanda och Extra låda.
• Smarta mekaniker: sömniga mysteriefrukter, låsta lådor och islådor.
• Daglig utmaning, Lyckohjul och Stjärnkista med dagliga belöningar!
• Combos, uppdrag och fina teman för lådor och bakgrunder.
• Spela offline när som helst.

Ladda ner Fruit Friends nu och njut av det sötaste sorteringsspelet på Google Play!""",
    ),
    "bg": (
        "Fruit Friends: Сортиране",
        "Релаксиращ офлайн пъзел с плодове! Подреди сладки плодове без таймер!",
        """Добре дошли във Fruit Friends — сладък и релаксиращ пъзел за сортиране на плодове, който можете да играете навсякъде, дори офлайн без Wi-Fi!

Докоснете кутия, съберете еднакви плодове и напълнете всяка щайга с 4 еднакви плода! Лесна за научаване и пълна с умни предизвикателства.

ЗАЩО ЩЕ ОБИКНЕТЕ FRUIT FRIENDS:
• Приятно сортиране: лимони, ягоди, боровинки, ябълки, грозде, портокали, праскови, дини, киви, череши и ананаси!
• Без таймер и стрес: използвайте Отмяна, Подсказка, Разбъркване или Допълнителна кутия.
• Умни механики: сънливи мистериозни плодове, заключени и ледени кутии.
• Дневно предизвикателство, Колело на късмета и Звезден сандък!
• Комбота, мисии и красиви теми.
• Играйте офлайн по всяко време.

Изтеглете Fruit Friends сега и се насладете на най-сладкия пъзел!""",
    ),
    "hr": (
        "Fruit Friends: Sortiranje voća",
        "Opuštajuća offline slagalica! Razvrstaj slatko voće u kutije bez tajmera!",
        """Dobrodošli u Fruit Friends: Sortiranje voća — slatku, opuštajuću mozgalicu koju možete igrati bilo gdje, čak i offline bez Wi-Fi veze!

Dodirni kutiju, spoji isto voće i napuni svaku kutiju s 4 ista ploda! Lako za naučiti u trenu i prepuno pametnih zagonetki.

ZAŠTO ĆEŠ VOLJETI FRUIT FRIENDS:
• Zabavno sortiranje: limuni, jagode, borovnice, jabuke, grožđe, naranče, breskve, lubenice, kivi, trešnje i ananas!
• Bez tajmera i stresa: koristi Poništi, Savjet, Promiješaj ili Dodatnu kutiju.
• Pametne mehanike: tajanstveno voće, zaključane i zaleđene kutije.
• Dnevni izazov, Kolo sreće i Zvjezdana škrinja svaki dan!
• Komboi, misije i prekrasne teme.
• Igraj offline kad god poželiš.

Preuzmi Fruit Friends sada i uživaj u najslađoj igri sortiranja!""",
    ),
    "sr": (
        "Fruit Friends: Sortiranje voća",
        "Opuštajuća oflajn slagalica! Sortiraj slatko voće u kutije bez tajmera!",
        """Dobro došli u Fruit Friends: Sortiranje voća — slatku, opuštajuću mozgalicu koju možeš igrati svuda, čak i oflajn bez Wi-Fi mreže!

Dodirni kutiju, spoji isto voće i napuni svaku kutiju sa 4 ista ploda! Lako za učenje za sekundu i puno pametnih nivoa.

ZAŠTO ĆEŠ VOLETI FRUIT FRIENDS:
• Zadovoljavajuće sortiranje: limun, jagoda, borovnica, jabuka, grožđe, pomorandža, breskva, lubenica, kivi, trešnja i ananas!
• Bez tajmera i stresa: koristi Poništi, Pomoć, Promešaj ili Dodatnu kutiju.
• Pametne mehanike: misteriozno voće, zaključane i ledene kutije.
• Dnevni izazov, Točak sreće i Zvezdani kovčeg svakog dana!
• Komboi, misije i prelepe teme.
• Igraj oflajn bilo kada.

Preuzmi Fruit Friends sada i uživaj u najslađoj igri sortiranja!""",
    ),
    "fil": (
        "Fruit Friends: Sort Puzzle",
        "Nakaka-relax na offline fruit sort puzzle! Ayusin ang prutas nang walang timer!",
        """Maligayang pagdating sa Fruit Friends: Sort Puzzle — isang cute at nakaka-relax na laro ng pag-aayos ng prutas na puwedeng laruin kahit offline at walang Wi-Fi!

I-tap ang kahon, pagsamahin ang magkaparehong prutas, at punuin ang bawat kahon ng 4 na magkaparehong prutas! Madaling matutunan at masayang laruin.

BAKIT MO MAGUGUSTUHAN ANG FRUIT FRIENDS:
• Masayang pag-sort ng prutas: lemon, strawberry, blueberry, mansanas, ubas, orange, peach, pakwan, kiwi, cherry, at pinya!
• Walang timer, walang stress: gamitin ang Undo, Hint, Shuffle, o Extra Box anumang oras!
• Matalinong puzzle mechanics: mystery fruits, locked crates, at frozen boxes.
• Daily Challenge, Lucky Spin at Star Chest araw-araw!
• Combos, Missions at cute na box & background skins.
• Puwedeng laruin offline kahit saan!

I-download ang Fruit Friends ngayon at mag-enjoy sa pinaka-cute na sorting puzzle!""",
    ),
    "bn-BD": (
        "Fruit Friends: ফলের পাজল",
        "আরামদায়ক অফলাইন ফল সাজানোর পাজল! কোনো টাইমার ছাড়াই মজার খেলা!",
        """Fruit Friends: ফলের পাজল-এ স্বাগতম — একটি কিউট ও আরামদায়ক ফল সাজানোর ব্রেইন পাজল গেম, যা Wi-Fi ছাড়াই অফলাইনে যেকোনো জায়গায় খেলতে পারবেন!

বক্সে ট্যাপ করুন, একই ফল একসাথে রাখুন এবং প্রতিটি বক্সে ৪টি একই ফল ভরে সিল করুন! কয়েক সেকেন্ডেই শেখা যায়, তবুও দারুণ বুদ্ধিদীপ্ত চ্যালেঞ্জ রয়েছে।

কেন Fruit Friends আপনার ভালো লাগবে:
• মজার ফল সাজানো: লেবু, স্ট্রবেরি, ব্লুবেরি, আপেল, আঙুর, কমলা, তরমুজ, কিউই, চেরি ও আনারস!
• কোনো টাইমার নেই: নিজের মতো করে খেলুন — Undo, Hint, Shuffle ও Extra Box ব্যবহার করুন।
• স্মার্ট পাজল মেকানিক: মিস্ট্রি ফ্রুট, লক করা বক্স ও বরফের বক্স।
• ডেইলি চ্যালেঞ্জ, লাকি স্পিন ও স্টার চেস্ট প্রতিদিন!
• কম্বো, মিশন এবং সুন্দর বক্স ও ব্যাকগ্রাউন্ড থিম।
• যেকোনো সময় অফলাইনে খেলুন।

এখনই Fruit Friends ডাউনলোড করুন এবং সবচেয়ে মিষ্টি সর্টিং পাজল উপভোগ করুন!""",
    ),
    "ur": (
        "Fruit Friends: فروٹ پزل",
        "پرسکون آف لائن فروٹ سورٹ پزل! بغیر ٹائمر پیارے پھل باکس میں ترتیب دیں!",
        """Fruit Friends: فروٹ پزل میں خوش آمدید — ایک پیارا اور پرسکون ذہنی پزل گیم جسے آپ بغیر انٹرنیٹ (آف لائن) کہیں بھی کھیل سکتے ہیں!

باکس پر ٹیپ کریں، ایک جیسے پھل اکٹھے کریں اور ہر باکس میں 4 یکساں پھل بھر کر سیل کریں! سیکنڈوں میں سیکھیں اور دلچسپ مراحل سے لطف اٹھائیں۔

آپ کو Fruit Friends کیوں پسند آئے گا:
• مزیدار فروٹ سورٹنگ: لیموں، اسٹرابیری، سیب، انگور، مالٹا، تربوز، کیوی، چیری اور انناس!
• بغیر ٹائمر اور بغیر تناؤ: Undo، Hint، Shuffle اور Extra Box کسی بھی وقت استعمال کریں۔
• دلچسپ پزل میکینکس: پراسرار پھل، تالے والے باکس اور برفیلے باکس۔
• ڈیلی چیلنج، لکی اسپن اور اسٹار چیسٹ روزانہ!
• کومبوز، مشنز اور خوبصورت تھیمز۔
• ہمیشہ آف لائن کھیلیں۔

ابھی Fruit Friends ڈاؤن لوڈ کریں اور سب سے پیارے سورٹنگ پزل کا مزہ لیں!""",
    ),
}

# Native Title (<=30) & Short description (<=80) for remaining locales + fallback full text key
SHORT_OVERRIDES = {
    "af": ("Fruit Friends: Vrugte-legkaart", "Ontspannende vanlyn vrugtesorteer-speletjie! Sorteer oulike vrugte sonder tyd!", "en-US"),
    "am": ("Fruit Friends: የፍራፍሬ ጨዋታ", "ዘና የሚያደርግ ኦፍላይን የፍራፍሬ መደርደር ጨዋታ! ያለ ሰዓት ገደብ ይጫወቱ!", "en-US"),
    "be": ("Fruit Friends: Сартаванне", "Утульная галаваломка з садавіной афлайн! Сартуй мілыя фрукты без таймера!", "ru-RU"),
    "ca": ("Fruit Friends: Ordenar Fruites", "Puzle relaxant fora de línia! Ordena fruites adorables en caixes sense límit!", "es-ES"),
    "en-AU": ("Fruit Friends: Sort Puzzle", "Relaxing offline fruit sorting puzzle! Sort cute fruits into boxes. No timer!", "en-US"),
    "en-CA": ("Fruit Friends: Sort Puzzle", "Relaxing offline fruit sorting puzzle! Sort cute fruits into boxes. No timer!", "en-US"),
    "en-GB": ("Fruit Friends: Sort Puzzle", "Relaxing offline fruit sorting puzzle! Sort cute fruits into boxes. No timer!", "en-US"),
    "en-IN": ("Fruit Friends: Sort Puzzle", "Relaxing offline fruit sorting puzzle! Sort cute fruits into boxes. No timer!", "en-US"),
    "en-SG": ("Fruit Friends: Sort Puzzle", "Relaxing offline fruit sorting puzzle! Sort cute fruits into boxes. No timer!", "en-US"),
    "en-ZA": ("Fruit Friends: Sort Puzzle", "Relaxing offline fruit sorting puzzle! Sort cute fruits into boxes. No timer!", "en-US"),
    "es-419": ("Fruit Friends: Ordenar Frutas", "¡Rompecabezas relajante sin internet! Ordena frutas adorables sin límite!", "es-ES"),
    "es-US": ("Fruit Friends: Ordenar Frutas", "¡Rompecabezas relajante sin internet! Ordena frutas adorables sin límite!", "es-ES"),
    "et": ("Fruit Friends: Puuviljamäng", "Lõõgastav võrguühenduseta sorteerimismäng! Sorteeri armsaid puuvilju ajata!", "en-US"),
    "eu-ES": ("Fruit Friends: Fruta Puzzlea", "Lineaz kanpoko fruta-sailkapen puzzle lasaigarria! Denbora mugarik gabe!", "es-ES"),
    "fa-AE": ("Fruit Friends: جورچین میوه", "پازل آرامش‌بخش و آفلاین چیدن میوه‌ها! بدون محدودیت زمان بازی کن!", "fa"),
    "fa-AF": ("Fruit Friends: جورچین میوه", "پازل آرامش‌بخش و آفلاین چیدن میوه‌ها! بدون محدودیت زمان بازی کن!", "fa"),
    "fa-IR": ("Fruit Friends: جورچین میوه", "پازل آرامش‌بخش و آفلاین چیدن میوه‌ها! بدون محدودیت زمان بازی کن!", "fa"),
    "fr-CA": ("Fruit Friends : Tri de Fruits", "Casse-tête relaxant hors ligne ! Triez d'adorables fruits sans chrono !", "fr-FR"),
    "gl-ES": ("Fruit Friends: Ordenar Froitas", "Crebacabezas relaxante sen internet! Ordena froitas adorables sen límite!", "es-ES"),
    "gu": ("Fruit Friends: ફ્રૂટ પઝલ", "આરામદાયક ઓફલાઇન ફળ સૉર્ટિંગ પઝલ! ટાઈમર વગર સુંદર ફળો ગોઠવો!", "hi-IN"),
    "hy-AM": ("Fruit Friends: Մրգերի Խաղ", "Հանգստացնող օֆլայն մրգերի դասավորման գլուխկոտրուկ առանց ժամաչափի:", "ru-RU"),
    "is-IS": ("Fruit Friends: Ávaxtaþraut", "Afslappandi ótengdur ávaxtasortunarleikur! Raðaðu ávöxtum án tímamarka!", "en-US"),
    "ka-GE": ("Fruit Friends: ხილის ფაზლი", "დამამშვიდებელი ოფლაინ ხილის დახარისხების ფაზლი ტაიმერის გარეშე!", "en-US"),
    "kk": ("Fruit Friends: Жеміс сұрыптау", "Интернетсіз жайлы жеміс сұрыптау басқатырғышы! Таймерсіз ойна!", "ru-RU"),
    "km-KH": ("Fruit Friends: ល្បែងរៀបផ្លែឈើ", "ល្បែងផ្គុំរូបរៀបផ្លែឈើអុហ្វឡាញដ៏រីករាយ! លេងដោយគ្មានកំណត់ពេល!", "en-US"),
    "kn-IN": ("Fruit Friends: ಹಣ್ಣಿನ ಪಜಲ್", "ಆರಾಮದಾಯಕ ಆಫ್‌ಲೈನ್ ಹಣ್ಣು ವಿಂಗಡಣೆ ಪಜಲ್! ಟೈಮರ್ ಇಲ್ಲದೆ ಆನಂದಿಸಿ!", "hi-IN"),
    "ky-KG": ("Fruit Friends: Жемиш сорттоо", "Интернетсиз жайлуу жемиш сорттоо баш катырмасы! Таймерсиз ойно!", "ru-RU"),
    "lo-LA": ("Fruit Friends: ຈັດລຽງໝາກໄມ້", "ເກມຈັດລຽງໝາກໄມ້ແບບອອບໄລນ໌ສຸດຜ່ອນຄາຍ! ຫຼິ້ນໄດ້ບໍ່ຈຳກັດເວລາ!", "th"),
    "lt": ("Fruit Friends: Vaisių dėlionė", "Atpalaiduojantis vaisių rūšiavimo žaidimas neprisijungus! Be laikmačio!", "en-US"),
    "lv": ("Fruit Friends: Augļu mīkla", "Relaksējoša augļu šķirošanas spēle bezsaistē! Kārto augļus bez taimera!", "en-US"),
    "mk-MK": ("Fruit Friends: Сортирање", "Релаксирачка офлајн сложувалка! Подреди слатко овошје без тајмер!", "sr"),
    "ml-IN": ("Fruit Friends: ഫ്രൂട്ട് പസിൽ", "റിലാക്സിംഗ് ഓഫ്‌ലൈൻ ഫ്രൂട്ട് സോർട്ട് പസിൽ! ടൈമർ ഇല്ലാതെ കളിക്കൂ!", "hi-IN"),
    "mn-MN": ("Fruit Friends: Жимс ангилах", "Интернэтгүй тайвшруулах жимс ангилах оньсого! Цагийн хязгааргүй!", "ru-RU"),
    "mr-IN": ("Fruit Friends: फ्रूट सॉर्ट", "आरामदायी ऑफलाइन फळ सॉर्टिंग कोडे! टायमरशिवाय गोंडस फळे लावा!", "hi-IN"),
    "ms-MY": ("Fruit Friends: Susun Buah", "Teka-teki susun buah santai luar talian! Susun buah comel tanpa pemasa!", "ms"),
    "my-MM": ("Fruit Friends: သစ်သီးစီဂိမ်း", "အော့ဖ်လိုင်းကစားနိုင်တဲ့ အပန်းဖြေ သစ်သီးစီ ပဟေဠိဂိမ်း! အချိန်ကန့်သတ်ချက်မရှိ!", "en-US"),
    "ne-NP": ("Fruit Friends: फलफूल पजल", "आरामदायी अफलाइन फलफूल क्रमबद्ध पजल! टाइमर बिना प्यारा फलफूल मिलाउनुहोस्!", "hi-IN"),
    "pa": ("Fruit Friends: ਫ਼ਲ ਪਹੇਲੀ", "ਆਰਾਮਦਾਇਕ ਆਫ਼ਲਾਈਨ ਫ਼ਲ ਸੌਰਟ ਪਹੇਲੀ! ਬਿਨਾਂ ਟਾਈਮਰ ਪਿਆਰੇ ਫ਼ਲ ਸਜਾਓ!", "hi-IN"),
    "pt-PT": ("Fruit Friends: Ordenar Frutas", "Puzzle relaxante offline! Organiza frutas fofas em caixas sem limite de tempo!", "pt-BR"),
    "rm": ("Fruit Friends: Sortir Fritgs", "Gieu da puzzle offline relaxant! Sortescha fritgs dultschs senza timer!", "de-DE"),
    "si-LK": ("Fruit Friends: පළතුරු ගේම්", "විවේකී ඕෆ්ලයින් පළතුරු වර්ග කිරීමේ ක්‍රීඩාව! කාල සීමාවක් නැත!", "en-US"),
    "sk": ("Fruit Friends: Ovocie Puzzle", "Relaxačná offline logická hra! Roztrieď roztomilé ovocie bez časovača!", "cs-CZ"),
    "sl": ("Fruit Friends: Razvrsti sadje", "Sproščujoča offline uganka! Razvrsti ljubko sadje v škatle brez časovnika!", "hr"),
    "sq": ("Fruit Friends: Rendit Frutat", "Lojë relaksuese offline! Rendit frutat e lezetshme në kuti pa kohëmatës!", "en-US"),
    "sw": ("Fruit Friends: Panga Matunda", "Mchezo tulivu wa kupanga matunda nje ya mtandao! Bila kikomo cha muda!", "en-US"),
    "ta-IN": ("Fruit Friends: பழம் புதிர்", "அமைதியான ஆஃப்லைன் பழம் வரிசைப்படுத்தும் புதிர்! நேரக் கட்டுப்பாடு இல்லை!", "en-US"),
    "te-IN": ("Fruit Friends: ఫ్రూట్ పజిల్", "ఆఫ్‌లైన్ రిలాక్సింగ్ ఫ్రూట్ సార్ట్ పజిల్! టైమర్ లేకుండా ఆడండి!", "en-US"),
    "zh-HK": ("Fruit Friends：水果分類益智遊戲", "輕鬆療癒的離線水果分類拼圖！整理可愛水果，無時間限制隨時暢玩！", "zh-TW"),
    "zu": ("Fruit Friends: Hlela Izithelo", "Umdlalo wokuphumula wezithelo ungaxhunyiwe ku-inthanethi! Azikho izikhathi!", "en-US"),
}


def main() -> None:
    repo_root = Path(__file__).resolve().parent.parent
    out_dir = repo_root / "store_listing"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / "google_play_exact_match_all.csv"

    assert len(LOCALES) == 87, f"Expected 87 locales, got {len(LOCALES)}"
    assert "en-US" in LOCALES, "en-US is mandatory"
    assert "iw-IL" in LOCALES and "he" not in LOCALES, "Hebrew must be iw-IL"

    rows = []
    for loc in LOCALES:
        if loc in FULL_TRANSLATIONS:
            title, short_desc, full_desc = FULL_TRANSLATIONS[loc]
        elif loc in SHORT_OVERRIDES:
            title, short_desc, fallback_key = SHORT_OVERRIDES[loc]
            full_desc = FULL_TRANSLATIONS[fallback_key][2]
        else:
            raise ValueError(f"Missing translation entry for locale: {loc}")

        # Validate Unicode code point limits strictly
        assert 1 <= len(title) <= 30, f"[{loc}] Title too long ({len(title)}/30): {title!r}"
        assert 1 <= len(short_desc) <= 80, f"[{loc}] Short too long ({len(short_desc)}/80): {short_desc!r}"
        assert 1 <= len(full_desc) <= 4000, f"[{loc}] Full too long ({len(full_desc)}/4000)"

        rows.append((loc, title, short_desc, full_desc))

    # Write UTF-8 WITHOUT BOM and CRLF line endings
    with open(out_path, "w", encoding="utf-8", newline="") as f:
        writer = csv.writer(f, lineterminator="\r\n", quoting=csv.QUOTE_MINIMAL)
        writer.writerow(["Language", "Title", "Short description", "Full description"])
        writer.writerows(rows)

    # Final binary verification
    raw = out_path.read_bytes()
    assert not raw.startswith(b"\xef\xbb\xbf"), "File must NOT have UTF-8 BOM!"
    assert b"\r\n" in raw, "File must use CRLF line endings!"

    print(f"OK: Generated {out_path} ({len(rows)} locales, {len(raw):,} bytes, UTF-8 no-BOM, CRLF)")
    max_t = max(len(r[1]) for r in rows)
    max_s = max(len(r[2]) for r in rows)
    max_f = max(len(r[3]) for r in rows)
    print(f"Max lengths -> Title: {max_t}/30 | Short: {max_s}/80 | Full: {max_f}/4000")


if __name__ == "__main__":
    main()
