// Englische Oberfläche: übersetzt alle sichtbaren Texte, wenn „English“ gewählt ist.
(function () {
  if (window.APP_LANG !== 'en') return;
  const EN = {
    // Navigation & allgemeine Texte
    'Heute': 'Today', 'Bibel': 'Bible', 'Kalender': 'Calendar', 'Beten': 'Pray', 'Wachsen': 'Grow', 'Bibel-KI': 'Bible AI', 'Sprüche': 'Quotes', 'Töne': 'Sounds', 'Garten': 'Garden', '‹ Mehr': '‹ More', '‹ Heute': '‹ Today', '‹ Bibel': '‹ Bible', '‹ Kalender': '‹ Calendar', '‹ Töne': '‹ Sounds', '‹ Sprüche': '‹ Quotes', '‹ Wallpaper': '‹ Wallpapers',
    'Wallpaper': 'Wallpapers', 'Mehr': 'More', 'Spiele': 'Games', 'Belohnungen': 'Rewards', 'Bibel & Verse': 'Bible & Verses', 'Jesus – Bibel & Verse': 'Jesus – Bible & Verses',
    'Guten Morgen': 'Good morning', 'Schönen Tag': 'Have a good day', 'Guten Abend': 'Good evening',
    'Vers des Tages': 'Verse of the day', '✝ Vers des Tages': '✝ Verse of the day', 'Im Kontext lesen': 'Read in context', 'Nächstes Fest': 'Next feast',
    'Gebet für jetzt': 'Prayer for now', 'Spruch des Tages': 'Quote of the day', 'Frag mich etwas zur Bibel, zum Glauben oder zu deinen Sorgen': 'Ask me about the Bible, faith or your worries',
    'Näher zu Jesus finden': 'Closer to Jesus', 'NÄHER ZU JESUS FINDEN': 'CLOSER TO JESUS', 'Schließen': 'Close', 'Zurück': 'Back', 'Zurück (Esc)': 'Back (Esc)', 'Öffnen': 'Open',
    'Weiter': 'Next', 'Weiter ›': 'Next ›', 'Neue Runde': 'New round', 'Lade …': 'Loading …', 'Suche …': 'Searching …', 'Nichts gefunden': 'Nothing found',
    'Nichts gefunden. Tipp: weniger oder andere Wörter versuchen.': 'Nothing found. Tip: try fewer or different words.',
    '‹ Beten': '‹ Pray', '‹ Wachsen': '‹ Grow', '‹ Zurück': '‹ Back', '‹ Zurück zu den Spielen': '‹ Back to games', '(Esc)': '(Esc)',
    'Mini-Widget': 'Mini widget', 'Immer im Vordergrund': 'Always on top', 'Minimieren': 'Minimize', 'Maximieren': 'Maximize', '⤢ Groß': '⤢ Large',
    'Zurück zur ganzen App (Esc)': 'Back to the full app (Esc)', 'Nächster Vers': 'Next verse', 'Gute Nacht 🙏': 'Good night 🙏',
    // Bibel
    'Altes Testament': 'Old Testament', 'Neues Testament': 'New Testament', 'Buch wählen': 'Choose a book', 'Kapitel wählen': 'Choose a chapter',
    'Suchen: „Joh 3,16“, „Psalm 23“ oder Wörter wie „Licht Welt“': 'Search: “John 3:16”, “Psalm 23” or words like “light world”',
    'Zurück zum Lesen': 'Back to reading', 'In der Bibel weiterlesen': 'Keep reading in the Bible', '📖 Nachlesen': '📖 Read', 'Nachlesen': 'Read',
    'Luther 1912': 'Luther 1912 (German)', 'Elberfelder 1905': 'Elberfelder 1905 (German)', 'Schlachter 1951': 'Schlachter 1951 (German)', 'King James': 'King James',
    // Beten
    'Durch den Tag': 'Through the day', 'Anliegen': 'Concerns', 'Lob & Glaube': 'Praise & faith', 'Grundgebete': 'Basic prayers', 'Gebet suchen …': 'Search prayers …',
    'Morgen': 'Morning', 'Mittag': 'Midday', 'Abend': 'Evening', 'Tischgebete': 'Grace at meals', 'Sorgen': 'Worries', 'Krankheit': 'Illness', 'Trauer': 'Grief',
    'Kraft': 'Strength', 'Vergebung': 'Forgiveness', 'Dank': 'Thanks', 'Weitere': 'More prayers',
    'Für den Start in den Tag': 'To start the day', 'Kurz innehalten': 'Pause for a moment', 'Den Tag in Gottes Hand legen': 'Place the day in God’s hands',
    'Vor und nach dem Essen': 'Before and after meals', 'Wenn das Herz schwer ist': 'When the heart is heavy', 'Für Kranke und Heilung': 'For the sick and for healing',
    'Trost im Verlust': 'Comfort in loss', 'Mut und Stärke': 'Courage and strength', 'Schuld loslassen': 'Letting go of guilt', 'Danke sagen': 'Saying thank you',
    'Vaterunser, Glaubensbekenntnis …': 'Lord’s Prayer, Creed …', 'Frieden, Segen …': 'Peace, blessing …', 'Amen 🙏': 'Amen 🙏', 'Amen – Gott segne dich.': 'Amen – God bless you.',
    '📖 Quelle': '📖 Source', '„Betet ohne Unterlaß.“ – 1. Thessalonicher 5,17': '“Pray without ceasing.” – 1 Thessalonians 5:17',
    'Alle Gebete sind echt und mit Quelle: Bibel (Luther 1912), Martin Luther, Augustinus, Teresa von Ávila, Niklaus von Flüe, Dietrich Bonhoeffer u. a.': 'All prayers are genuine and sourced: the Bible (KJV), Martin Luther, Augustine, Teresa of Ávila, Nicholas of Flüe, Dietrich Bonhoeffer and others.',
    // Sprüche
    'Echte Zitate und Bibelverse – immer mit Quelle': 'Real quotes and Bible verses – always with a source', 'Über 500 Zitate und Bibelverse mit Quelle': 'More than 500 quotes and Bible verses with a source',
    'Glaube': 'Faith', 'Hoffnung': 'Hope', 'Liebe': 'Love', 'Mut': 'Courage', 'Trost': 'Comfort', 'Gebet': 'Prayer', 'Alltag': 'Everyday life',
    // KI
    'Willkommen bei der Bibel-KI': 'Welcome to the Bible AI', 'Frage stellen …': 'Ask a question …', 'Frag die Bibel-KI …': 'Ask the Bible AI …',
    'Ich beantworte deine Fragen zur Bibel, zum Glauben und zum Leben – freundlich, ehrlich und mit Bibelstelle zum Nachlesen.': 'I answer your questions about the Bible, faith and life – kindly, honestly and with a Bible reference to read.',
    'Liebt Jesus mich?': 'Does Jesus love me?', 'Was bedeutet Ostern?': 'What does Easter mean?', 'Wie kann ich beten lernen?': 'How can I learn to pray?',
    'Was hat es mit dem brennenden Dornbusch auf sich?': 'What is the burning bush about?', 'Google Gemini – Antworten können Fehler enthalten. Bitte Bibelstellen nachlesen.': 'Google Gemini – answers may contain mistakes. Please check the Bible references.',
    'Die KI antwortet gerade nicht.': 'The AI is not answering right now.', 'Keine Internetverbindung.': 'No internet connection.', 'Keine Antwort erhalten': 'No answer received',
    'Gerade sind zu viele Anfragen unterwegs – warte kurz und frag noch einmal.': 'Too many requests right now – wait a moment and ask again.', 'Der KI-Schlüssel scheint ungültig zu sein.': 'The AI key seems to be invalid.',
    // Kalender
    'Kalender': 'Calendar', 'Fest': 'Feast', 'Gedenktag': 'Memorial day', 'Als Nächstes': 'Coming up', 'Adventsruf': 'Advent call', 'ADVENTSRUF': 'ADVENT CALL', 'Ort': 'Place',
    '✨ Von der Bibel-KI genauer erklären lassen': '✨ Let the Bible AI explain it in more detail', 'Kein besonderes Fest an diesem Tag. Wähle einen Tag mit Punkt oder Kreuz.': 'No special feast on this day. Choose a day with a dot or cross.',
    'Kein besonderer Tag – ein ganz normaler Tag mit Gott.': 'No special day – an ordinary day with God.', 'Kirchengeschichte': 'Church history',
    'Advent': 'Advent', 'Weihnachtszeit': 'Christmas season', 'Passionszeit': 'Lent', 'Osterzeit': 'Easter season', 'Pfingstzeit': 'Pentecost season', 'Epiphaniaszeit': 'Epiphany season', 'Trinitatiszeit': 'Trinity season',
    'Zeit der Erwartung.': 'A time of waiting.', 'Gott ist Mensch geworden.': 'God became man.', 'Auf dem Weg zum Kreuz.': 'On the way to the cross.', 'Christus lebt.': 'Christ lives.',
    'Gottes Geist bewegt.': 'God’s Spirit moves.', 'Christus, das Licht für alle.': 'Christ, the light for all.', 'Zeit zum Wachsen im Glauben.': 'A time to grow in faith.',
    'Heiligabend': 'Christmas Eve', 'Christfest': 'Christmas Day', 'Stephanus': 'St. Stephen’s Day', 'Apostel Johannes': 'St. John the Apostle', 'Tag der unschuldigen Kinder': 'Holy Innocents',
    'Altjahrsabend': 'New Year’s Eve', 'Neujahr': 'New Year’s Day', 'Epiphanias': 'Epiphany', 'Darstellung des Herrn': 'Presentation of the Lord', 'Ankündigung der Geburt des Herrn': 'Annunciation',
    'Aschermittwoch': 'Ash Wednesday', 'Palmsonntag': 'Palm Sunday', 'Gründonnerstag': 'Maundy Thursday', 'Karfreitag': 'Good Friday', 'Ostersonntag': 'Easter Sunday', 'Ostermontag': 'Easter Monday',
    'Christi Himmelfahrt': 'Ascension Day', 'Pfingstsonntag': 'Pentecost Sunday', 'Pfingstmontag': 'Pentecost Monday', 'Trinitatis': 'Trinity Sunday', 'Johannistag': 'St. John the Baptist',
    'Michaelis': 'Michaelmas', 'Erntedankfest': 'Harvest Thanksgiving', 'Reformationstag': 'Reformation Day', 'Martinstag': 'St. Martin’s Day', 'Buß- und Bettag': 'Day of Repentance and Prayer',
    'Ewigkeitssonntag': 'Sunday of Eternity', 'Nikolaus': 'St. Nicholas', 'Lucia': 'St. Lucy',
    '1. Weihnachtstag: Gott wird Mensch.': 'Christmas Day: God becomes man.', '2. Weihnachtstag – Gedenken an den ersten Märtyrer.': 'December 26 – remembering the first martyr.',
    '1517 veröffentlichte Martin Luther seine 95 Thesen.': 'In 1517 Martin Luther published his 95 Theses.', 'Christus ist auferstanden!': 'Christ is risen!', 'Christus ist geboren!': 'Christ is born!',
    'Dank für das vergangene Jahr.': 'Thanks for the past year.', 'Danke für Brot, Arbeit und alles, was wächst.': 'Thanks for bread, work and everything that grows.',
    'Der Engel Gabriel kommt zu Maria.': 'The angel Gabriel comes to Mary.', 'Der Heilige Geist kommt – Geburtstag der Kirche.': 'The Holy Spirit comes – the birthday of the church.',
    'Die Jünger auf dem Weg nach Emmaus.': 'The disciples on the road to Emmaus.', 'Die Passionszeit beginnt: 40 Tage auf dem Weg zum Kreuz.': 'Lent begins: 40 days on the way to the cross.',
    'Die Weisen aus dem Morgenland finden das Kind.': 'The wise men from the East find the child.', 'Ein Tag zum Innehalten, Umkehren und Beten.': 'A day to pause, turn around and pray.',
    'Eine Kerze mehr: Wir warten auf das Kommen Christi.': 'One more candle: we wait for the coming of Christ.', 'Fest der Dreieinigkeit: Vater, Sohn und Heiliger Geist.': 'Feast of the Trinity: Father, Son and Holy Spirit.',
    'Geburt Johannes des Täufers.': 'Birth of John the Baptist.', 'Gedenken an die Kinder von Bethlehem.': 'Remembering the children of Bethlehem.', 'Gedenktag der Lichtträgerin Lucia.': 'Memorial of Lucy, the bearer of light.',
    'Gedenktag des Apostels und Evangelisten Johannes.': 'Memorial of John, apostle and evangelist.', 'Gedenktag des Bischofs Nikolaus von Myra, der Armen und Kindern half.': 'Memorial of Bishop Nicholas of Myra, who helped the poor and children.',
    'Im Namen Jesu beginnt das neue Jahr.': 'The new year begins in the name of Jesus.', 'Jesus feiert das letzte Abendmahl mit seinen Jüngern.': 'Jesus celebrates the Last Supper with his disciples.',
    'Jesus kehrt zum Vater zurück.': 'Jesus returns to the Father.', 'Jesus stirbt am Kreuz.': 'Jesus dies on the cross.', 'Jesus zieht in Jerusalem ein.': 'Jesus enters Jerusalem.',
    'Martin teilte seinen Mantel mit einem Bettler.': 'Martin shared his cloak with a beggar.', 'Simeon erkennt in Jesus das Licht für die Völker.': 'Simeon recognizes Jesus as the light for the nations.',
    'Tag des Erzengels Michael und aller Engel.': 'Day of the Archangel Michael and all angels.', 'Wir denken an die Verstorbenen und an Gottes neue Welt.': 'We remember the departed and God’s new world.',
    'Zweiter Tag des Pfingstfestes.': 'Second day of Pentecost.', 'O-Antiphonen: Bis zum 23.12. wird der kommende Christus jeden Abend mit einem alten Namen aus der Bibel angerufen.': 'O Antiphons: until 23 December, the coming Christ is called on each evening with an ancient biblical name.',
    'Das Augsburger Bekenntnis wird verlesen': 'The Augsburg Confession is read', 'Dietrich Bonhoeffer wird geboren': 'Dietrich Bonhoeffer is born', 'Dietrich Bonhoeffer wird hingerichtet': 'Dietrich Bonhoeffer is executed',
    'Johann Sebastian Bach stirbt': 'Johann Sebastian Bach dies', 'Martin Luther stirbt in Eisleben': 'Martin Luther dies in Eisleben', 'Martin Luther wird in Eisleben geboren': 'Martin Luther is born in Eisleben',
    'Paul Gerhardt stirbt – Dichter von „Befiehl du deine Wege“': 'Paul Gerhardt dies – author of “Commit thou all thy griefs”', 'Philipp Melanchthon stirbt': 'Philip Melanchthon dies', 'Philipp Melanchthon wird geboren': 'Philip Melanchthon is born',
    '„O Adonai“ – Herr': '“O Adonai” – Lord', '„O Immanuel“ – Gott mit uns': '“O Emmanuel” – God with us', '„O König der Völker“': '“O King of the Nations”', '„O Morgenstern“': '“O Morning Star”',
    '„O Schlüssel Davids“': '“O Key of David”', '„O Weisheit“': '“O Wisdom”', '„O Wurzel Jesse“': '“O Root of Jesse”',
    // Wachsen
    'Aufgaben für heute': 'Today’s tasks', 'Aufgabe für heute': 'Today’s task', 'Antippen, lesen oder tun – dann gedrückt halten zum Abhaken.': 'Tap, read or do it – then press and hold to tick it off.',
    'Gedrückt halten: Erledigt': 'Press and hold: done', '✓ Schon erledigt': '✓ Already done', 'Quiz des Tages': 'Quiz of the day', 'Puzzle, Bücher, Kerzen': 'Puzzle, books, candles',
    'Alle 40 Ränge': 'All 40 ranks', '⛰ Alle 40 Ränge': '⛰ All 40 ranks', 'Mit biblischen Vorbildern': 'With biblical role models', 'Abzeichen & Kerzen': 'Badges & candles',
    'Antippen für Bedeutung und biblisches Vorbild': 'Tap for meaning and biblical role model', 'Was bedeutet das?': 'What does it mean?', 'Biblisches Vorbild': 'Biblical role model',
    'Du bist hier': 'You are here', 'erreicht': 'reached', '✓ erreicht': '✓ reached', 'Höchster Rang erreicht': 'Highest rank reached', 'in Folge': 'in a row', 'Tage.': 'days.',
    'Heute geschafft ✓': 'Done today ✓', 'Heute schon geschafft – morgen gibt es neue Fragen.': 'Already done today – new questions tomorrow.', 'Deine Antwort': 'Your answer',
    'Lies die Auflösung in Ruhe – tippe auf „Nachlesen“, um die Stelle in der Bibel zu öffnen.': 'Read the answers calmly – tap “Read” to open the passage in the Bible.',
    'Ich habe alles gelesen – Quest abschließen': 'I have read everything – complete the quest', 'Stille starten': 'Start silence', 'Werde ruhig. Atme tief. Sei einfach da – vor Gott.': 'Be still. Breathe deeply. Simply be there – before God.',
    'Die Flamme zählt, an wie vielen Tagen hintereinander du etwas mit Gott erlebt hast – eine Aufgabe, ein Gebet, das Quiz oder die Bibel-KI. Bester Wert': 'The flame counts how many days in a row you have spent time with God – a task, a prayer, the quiz or the Bible AI. Best',
    'Quizfrage': 'Quiz question', '5 Fragen · +5 richtig, −3 falsch': '5 questions · +5 right, −3 wrong', 'Nächste Frage': 'Next question',
    // Spiele
    'Spielerisch die Bibel kennenlernen – je gewonnenem Spiel 1–2 Senfkörner (je nach Schwierigkeit), bis zu 10 am Tag.': 'Get to know the Bible playfully – 1–2 mustard seeds per win depending on difficulty, up to 10 a day.',
    'Vers-Puzzle': 'Verse puzzle', 'Setze einen Bibelvers Wort für Wort zusammen': 'Put a Bible verse together word by word', 'Tippe die Wörter in der richtigen Reihenfolge …': 'Tap the words in the right order …',
    'Bücher der Bibel ordnen': 'Order the books of the Bible', 'Bücher ordnen': 'Order the books', 'Tippe die Bücher in der richtigen Reihenfolge an': 'Tap the books in the right order',
    'Tippe diese 6 Bücher in der Reihenfolge an, in der sie in der Bibel stehen.': 'Tap these 6 books in the order they appear in the Bible.', '✔ Alles in der richtigen Reihenfolge!': '✔ All in the right order!',
    '✔ Richtig! Gut gemacht.': '✔ Correct! Well done.', 'Bibel-Memory': 'Bible memory', 'Finde die Paare: Person und was zu ihr gehört': 'Find the pairs: a person and what belongs to them',
    'Wer bin ich?': 'Who am I?', 'Errate die biblische Person – mit möglichst wenig Hinweisen': 'Guess the biblical person – with as few hints as possible', 'Noch ein Hinweis': 'Another hint',
    'Je weniger Hinweise du brauchst, desto mehr Punkte.': 'The fewer hints you need, the more points.', 'Lückentext': 'Fill the gap', 'Welches Wort fehlt im Bibelvers?': 'Which word is missing from the verse?',
    'Stimmt\'s?': 'True or false?', 'Richtig oder falsch – mit Bibelstelle zum Nachlesen': 'True or false – with a passage to read', '✔ Stimmt': '✔ True', '✘ Stimmt nicht': '✘ False',
    '✔ Richtig!': '✔ Correct!', '✘ Leider falsch.': '✘ Sorry, wrong.', 'Das stimmt.': 'That is true.', 'Das stimmt nicht.': 'That is not true.',
    'Licht der Welt': 'Light of the world', 'Zünde Kerzen an – jede zehnte bringt einen Vers ans Licht': 'Light candles – every tenth reveals a verse', 'Kerzen angezündet': 'candles lit',
    'Noah': 'Noah', 'Mose': 'Moses', 'Jona': 'Jonah', 'Josef': 'Joseph', 'Zachäus': 'Zacchaeus', 'Elia': 'Elijah', 'Paulus': 'Paul', 'Petrus': 'Peter', 'Johannes der Täufer': 'John the Baptist',
    'Rut': 'Ruth', 'Maria': 'Mary', 'Arche': 'Ark', 'Zehn Gebote': 'Ten Commandments', 'Goliat': 'Goliath', 'Löwengrube': 'Lions’ den', 'Großer Fisch': 'Great fish', 'Bunter Rock': 'Coat of many colors',
    'Maulbeerbaum': 'Sycamore tree', 'Feuriger Wagen': 'Chariot of fire', 'Sterne zählen': 'Counting the stars', 'Aus dem Grab': 'Out of the tomb', 'Hahnenschrei': 'Rooster’s crow', 'Jordan': 'Jordan', 'Ährenfeld': 'Barley field',
    'Ich wurde als Baby in einem Körbchen am Nil gefunden.': 'As a baby I was found in a basket on the Nile.', 'Gott sprach aus einem brennenden Dornbusch zu mir.': 'God spoke to me from a burning bush.',
    'Ich führte das Volk Israel aus Ägypten.': 'I led the people of Israel out of Egypt.', 'Ich war Hirte und spielte Harfe.': 'I was a shepherd and played the harp.',
    'Ich besiegte einen Riesen mit einer Schleuder.': 'I defeated a giant with a sling.', 'Später wurde ich König von Israel.': 'Later I became king of Israel.',
    'Ich lebte in einer Zeit voller Gewalt.': 'I lived in a time full of violence.', 'Gott gab mir den Auftrag, ein großes Schiff zu bauen.': 'God told me to build a large ship.',
    'Nach der Flut sah ich den Regenbogen.': 'After the flood I saw the rainbow.', 'Ich war Fischer am See Genezareth.': 'I was a fisherman on the Sea of Galilee.',
    'Ich ging Jesus auf dem Wasser entgegen.': 'I walked towards Jesus on the water.', 'Ich verleugnete Jesus dreimal, bevor der Hahn krähte.': 'I denied Jesus three times before the rooster crowed.',
    'Zuerst verfolgte ich die Christen.': 'At first I persecuted the Christians.', 'Auf dem Weg nach Damaskus begegnete mir Jesus.': 'On the road to Damascus I met Jesus.',
    'Ich schrieb viele Briefe, zum Beispiel an die Römer.': 'I wrote many letters, for example to the Romans.', 'Gott schickte mich nach Ninive.': 'God sent me to Nineveh.',
    'Ich floh mit einem Schiff in die andere Richtung.': 'I fled on a ship in the other direction.', 'Ein großer Fisch verschluckte mich.': 'A great fish swallowed me.',
    'Ich lebte als junger Mann in Babylon.': 'As a young man I lived in Babylon.', 'Ich deutete die Träume des Königs.': 'I interpreted the king’s dreams.', 'Gott bewahrte mich in der Löwengrube.': 'God kept me safe in the lions’ den.',
    'Ich hatte elf Brüder.': 'I had eleven brothers.', 'Meine Brüder verkauften mich nach Ägypten.': 'My brothers sold me to Egypt.', 'Später wurde ich ein mächtiger Mann beim Pharao.': 'Later I became a powerful man at Pharaoh’s court.',
    'Ich war Oberzöllner in Jericho.': 'I was a chief tax collector in Jericho.', 'Ich war klein und stieg auf einen Baum.': 'I was short and climbed a tree.', 'Jesus kehrte in meinem Haus ein.': 'Jesus stayed at my house.',
    'Ich stammte aus Moab.': 'I came from Moab.', 'Ich sagte: Wo du hingehst, da will ich auch hingehen.': 'I said: Whither thou goest, I will go.', 'Ich wurde die Urgroßmutter von König David.': 'I became the great-grandmother of King David.',
    'Der Engel Gabriel besuchte mich.': 'The angel Gabriel visited me.', 'Ich war mit Josef verlobt.': 'I was engaged to Joseph.', 'Ich brachte Jesus in Bethlehem zur Welt.': 'I gave birth to Jesus in Bethlehem.',
    'Gott rief mich, meine Heimat zu verlassen.': 'God called me to leave my homeland.', 'Gott versprach mir Nachkommen so zahlreich wie die Sterne.': 'God promised me descendants as numerous as the stars.', 'Mein Sohn hieß Isaak.': 'My son was called Isaac.',
    'Raben brachten mir Brot und Fleisch.': 'Ravens brought me bread and meat.', 'Auf dem Berg Karmel fiel Feuer vom Himmel.': 'On Mount Carmel fire fell from heaven.', 'Ich fuhr in einem feurigen Wagen zum Himmel.': 'I went up to heaven in a chariot of fire.',
    'Ich trug ein Gewand aus Kamelhaaren.': 'I wore clothing of camel’s hair.', 'Ich aß Heuschrecken und wilden Honig.': 'I ate locusts and wild honey.', 'Ich taufte Jesus im Jordan.': 'I baptized Jesus in the Jordan.',
    'Jesus wurde in Nazareth geboren.': 'Jesus was born in Nazareth.', 'Er wurde in Bethlehem geboren und wuchs in Nazareth auf.': 'He was born in Bethlehem and grew up in Nazareth.',
    'Mose führte das Volk Israel durch das Rote Meer.': 'Moses led the people of Israel through the Red Sea.', 'Gott teilte das Meer, und Israel ging trockenen Fußes hindurch.': 'God parted the sea and Israel crossed on dry ground.',
    'Jesus berief zwölf Jünger.': 'Jesus called twelve disciples.', 'Er wählte zwölf aus, die bei ihm sein sollten.': 'He chose twelve to be with him.', 'Jona wurde von einem Löwen verschluckt.': 'Jonah was swallowed by a lion.',
    'Es war ein großer Fisch.': 'It was a great fish.', 'David war der erste König Israels.': 'David was the first king of Israel.', 'Der erste König war Saul.': 'The first king was Saul.',
    'Bei der Hochzeit in Kana verwandelte Jesus Wasser in Wein.': 'At the wedding in Cana Jesus turned water into wine.', 'Das war sein erstes Zeichen.': 'That was his first sign.',
    'Petrus verleugnete Jesus zweimal.': 'Peter denied Jesus twice.', 'Es war dreimal, bevor der Hahn krähte.': 'It was three times, before the rooster crowed.', 'Jesus fastete 40 Tage in der Wüste.': 'Jesus fasted 40 days in the desert.',
    'Danach wurde er vom Teufel versucht.': 'Afterwards he was tempted by the devil.', 'Abraham baute die Arche.': 'Abraham built the ark.', 'Die Arche baute Noah.': 'Noah built the ark.',
    'Lazarus war der Bruder von Maria und Marta.': 'Lazarus was the brother of Mary and Martha.', 'Jesus weckte ihn in Betanien vom Tod auf.': 'Jesus raised him from the dead in Bethany.',
    'Zachäus war Fischer.': 'Zacchaeus was a fisherman.', 'Er war Oberzöllner in Jericho.': 'He was a chief tax collector in Jericho.', 'Die Offenbarung ist das letzte Buch der Bibel.': 'Revelation is the last book of the Bible.',
    'Sie steht ganz am Ende des Neuen Testaments.': 'It is at the very end of the New Testament.', 'Goliat war ein Philister.': 'Goliath was a Philistine.', 'Er war der Riese aus Gat im Heer der Philister.': 'He was the giant of Gath in the Philistine army.',
    'Paulus schrieb einen Brief an die Römer.': 'Paul wrote a letter to the Romans.', 'Der Römerbrief ist einer seiner bekanntesten Briefe.': 'Romans is one of his best-known letters.',
    'Psalm 23 beginnt mit „Der HERR ist mein Hirte“.': 'Psalm 23 begins with “The LORD is my shepherd”.', 'Der bekannte Hirtenpsalm stammt von David.': 'The well-known shepherd psalm was written by David.',
    'Die Zehn Gebote empfing Mose auf dem Berg Karmel.': 'Moses received the Ten Commandments on Mount Carmel.', 'Er empfing sie auf dem Berg Sinai.': 'He received them on Mount Sinai.',
    // Belohnungen
    'Abzeichen': 'Badges', 'Kerzen für „Licht der Welt“': 'Candles for “Light of the world”', 'Abzeichen und Kerzenfarben': 'Badges and candle colors', 'Prophet erreicht': 'Prophet reached', 'Schreiber erreicht': 'Scribe reached',
    'Farben, Schriften und Darstellung sind kostenlos – unter Mehr → Darstellung.': 'Colors, fonts and appearance are free – under More → Appearance.', 'Weiß': 'White', 'Rot': 'Red', 'Blau': 'Blue', 'Grün': 'Green', 'Lila': 'Purple', 'Gold': 'Gold',
    // Wallpaper
    'Echte Gemälde (gemeinfrei) und Farben – mit Vers des Tages als Hintergrundbild speichern.': 'Real paintings (public domain) and colors – save them with the verse of the day as a wallpaper.',
    'Echte Gemälde und Farben mit Vers': 'Real paintings and colors with a verse', 'Gemälde werden geladen …': 'Loading paintings …', 'Gemälde konnten nicht geladen werden – mit Internet erneut öffnen.': 'paintings could not be loaded – open again with internet.',
    'Anderer Vers': 'Another verse', 'Vers aus/an': 'Verse on/off', 'Für PC (quer)': 'For PC (landscape)', 'Fürs Handy (hoch)': 'For phone (portrait)', 'Als Bild speichern': 'Save as image', 'Bild gespeichert': 'Image saved',
    'Gethsemane': 'Gethsemane', 'Bergpredigt': 'Sermon on the Mount', 'Verklärung': 'Transfiguration', 'Am Kreuz': 'At the cross', 'Grablegung': 'Burial', 'Auferstehung': 'Resurrection', 'Ölberg': 'Mount of Olives', 'Garten Gethsemane': 'Garden of Gethsemane',
    'Farbverlauf': 'Gradient', 'Nacht': 'Night', 'Morgenrot': 'Dawn', 'Ozean': 'Ocean', 'Salbei': 'Sage', 'Lavendel': 'Lavender', 'Schwarz & Gold': 'Black & gold', 'Pergament': 'Parchment',
    // Mehr / Einstellungen
    'Inhalte': 'Content', 'Darstellung': 'Appearance', 'Hell': 'Light mode', 'Glas-Optik': 'Glass look', 'Schriftgröße': 'Font size', 'Schriftgröße der Bibel': 'Bible font size',
    'Ziehen und loslassen – erst dann wird übernommen.': 'Drag and release – it is applied when you let go.', 'Schrift der Bibel': 'Bible font', 'Schriftart der App': 'App font', 'Farbthema': 'Color theme',
    'Fenster': 'Window', 'Deckkraft': 'Opacity', 'Mit Windows starten': 'Start with Windows', 'Beim Mac-Start öffnen': 'Open at Mac login', 'Als Mini-Widget starten': 'Start as mini widget', 'Mini-Widget öffnen': 'Open mini widget',
    'App': 'App', 'Version': 'Version', 'Über die App & Quellen': 'About the app & sources', 'Erweitert': 'Advanced', 'Passwort eingeben': 'Enter password', 'Falsches Passwort': 'Wrong password', 'KI-Schlüssel': 'AI key',
    'Zuletzt genutztes Modell': 'Last model used', 'Systemschrift': 'System font', 'Klassisch (Serif)': 'Classic (serif)', 'Sprache': 'Language', 'Update': 'Update', '🔄 Nach Updates suchen': '🔄 Check for updates',
    'Bibeltexte (gemeinfrei, offline': 'Bible texts (public domain, offline', 'Luther 1912 · Elberfelder 1905 · Schlachter 1951 · King James Version': 'Luther 1912 · Elberfelder 1905 · Schlachter 1951 · King James Version',
    'Mit ❤️ und Gebet gemacht · github.com/Bddha0/jesus-bibel-verse': 'Made with ❤️ and prayer · github.com/Bddha0/jesus-bibel-verse',
    'Nutzungshinweise: Die Bibel-KI ist ein Hilfsmittel und ersetzt weder Bibel noch Seelsorge. Bibeltexte gemeinfrei. Erweiterte Einstellungen (eigener KI-Schlüssel) sind mit Passwort geschützt – das Passwort gibt es auf Anfrage über GitHub.': 'Note: the Bible AI is a tool and replaces neither the Bible nor pastoral care. Bible texts are public domain. Advanced settings (own AI key) are password-protected – the password is available on request via GitHub.',
    'Rosé': 'Rosé', 'Himmel': 'Sky', 'Glut': 'Ember', 'Purpur': 'Purple', 'Türkis': 'Turquoise', 'Smaragd': 'Emerald', 'Rubin': 'Ruby', 'Kupfer': 'Copper', 'Silber': 'Silver',
    '✝ Heute': '✝ Today', '📖 Bibel': '📖 Bible', '📅 Kalender': '📅 Calendar', '🙏 Beten': '🙏 Pray', '🌱 Näher zu Jesus': '🌱 Closer to Jesus', 'Montag': 'Monday'
  };
  Object.assign(EN, { '7 Tage am Stück': '7 days in a row', '10 Kapitel gelesen': '10 chapters read', '100 Kapitel gelesen': '100 chapters read', '20-mal gebetet': 'Prayed 20 times', '30 Aufgaben': '30 tasks', '5-mal Stille Zeit': '5 quiet times',
    '10 Quizze geschafft': '10 quizzes done', '10 Fragen an die Bibel-KI': '10 questions to the Bible AI', '10 Spiele gewonnen': '10 games won' });
  Object.assign(EN, { 'Die Flamme zählt, an wie vielen Tagen hintereinander du etwas mit Gott erlebt hast – eine Aufgabe, ein Gebet, das Quiz oder die Bibel-KI. Bester Wert:': 'The flame counts how many days in a row you have spent time with God – a task, a prayer, the quiz or the Bible AI. Best:' });
  const RX = [
    [/^([+−-]?[\d.,]+) Senfkörner$/, '$1 mustard seeds'], [/^🎉 Neuer Rang: (.+)!$/, (m, a) => '🎉 New rank: ' + (EN[a] || a) + '!'],
    [/^Schriftart der App \((\d+)\)$/, 'App font ($1)'],
    [/^(.+?) (\d+) · \+(\d+)$/, (m, b, c, n) => { const k = BOOKS_DE.indexOf(b); return k >= 0 ? BOOKS_EN[k] + ' ' + c + ' · +' + n : m; }],
    [/^(.+) · aktiv$/, (m, a) => (EN[a] || a) + ' · active'], [/^(.+) · ab Rang (\d+)$/, (m, a, n) => (EN[a] || a) + ' · from rank ' + n],
    [/^Rang (\d+) von (\d+)$/, 'Rank $1 of $2'], [/^RANG (\d+) VON (\d+)$/, 'RANK $1 OF $2'], [/^Rang (\d+)$/, 'Rank $1'], [/^noch ([\d.,]+) bis (.+)$/, '$1 more to $2'],
    [/^(?:🌱 )?([\d.,]+) Senfkörner$/, '$1 mustard seeds'], [/^([\d.,]+) Senfkörner · Rang (\d+)$/, '$1 mustard seeds · rank $2'], [/^(\d+)\/3 Aufgaben heute erledigt$/, '$1/3 tasks done today'],
    [/^ab ([\d.,]+) Senfkörnern$/, 'from $1 mustard seeds'], [/^Du bist Rang (\d+) · (.+)$/, 'You are rank $1 · $2'], [/^(.+) · ab ([\d.,]+) Senfkörnern$/, '$1 · from $2 mustard seeds'],
    [/^in (\d+) Tagen$/, 'in $1 days'], [/^morgen$/, 'tomorrow'], [/^heute$/, 'today'], [/^(\d+)\. Advent$/, (m, n) => ['', '1st', '2nd', '3rd', '4th'][+n] + ' Sunday of Advent'],
    [/^Heute vor (\d+) Jahren \((\d+)\)\.$/, '$1 years ago today ($2).'], [/^Frage (\d+) von (\d+)$/, 'Question $1 of $2'], [/^(\d+) von (\d+) richtig$/, '$1 of $2 correct'],
    [/^Person (\d+) von (\d+) · (\d+) Punkte$/, 'Person $1 of $2 · $3 points'], [/^Fertig – (\d+) von (\d+) Punkten$/, 'Done – $1 of $2 points'],
    [/^Vers (\d+) von (\d+) · Welches Wort fehlt\?$/, 'Verse $1 of $2 · Which word is missing?'], [/^Aussage (\d+) von (\d+) · (\d+) richtig$/, 'Statement $1 of $2 · $3 correct'],
    [/^Finde die Paare: Person und was zu ihr gehört\. (\d+) Versuche$/, 'Find the pairs: a person and what belongs to them. $1 tries'], [/^✔ Alle Paare gefunden – in (\d+) Versuchen!$/, '✔ All pairs found – in $1 tries!'],
    [/^(🔥 )?(\d+) (?:Tag|Tage) in Folge$/, (m, f, n) => (f || '') + n + (n === '1' ? ' day' : ' days') + ' in a row'], [/^Aufgaben für heute \((\d)\/3\)$/, 'Today’s tasks ($1/3)'], [/^(\d+) Gebete$/, '$1 prayers'],
    [/^(.+) · (\d+) Gebete$/, (m, a, n) => (EN[a] || a) + ' · ' + n + ' prayers'], [/^Lies: (.+)$/, 'Read: $1'], [/^Nachlesen: (.+)$/, 'Read: $1'], [/^📖 Nachlesen: (.+)$/, '📖 Read: $1'],
    [/^(\d+) Gemälde konnten nicht geladen werden – mit Internet erneut öffnen\.$/, '$1 paintings could not be loaded – open again with internet.'], [/^Gespeichert in „(.+)“.*$/, 'Saved in “$1”'],
    [/^(.+) erreicht$/, (m, a) => (EN[a] || a) + ' reached'], [/^(\d+) Kerzen angezündet$/, '$1 candles lit'], [/^([+−-]?\d+) Senfkörner \((\d+) richtig, (\d+) falsch\)$/, '$1 mustard seeds ($2 right, $3 wrong)'],
    [/^(.+) · ([\d.,]+) Senfkörner$/, (m, a, n) => (EN[a] || a) + ' · ' + n + ' mustard seeds'], [/^(.+) · (\d+)$/, (m, a, n) => EN[a] ? EN[a] + ' · ' + n : m],
    [/^(\d+)\. (.+)$/, (m, n, a) => EN[a] ? n + '. ' + EN[a] : m],
    [/^— (.+?) (\d+),(\d+(?:-\d+)?) \(Luther 1912\)$/, (m, b, c, v) => { const k = BOOKS_DE.indexOf(b); return '— ' + (k >= 0 ? BOOKS_EN[k] : b) + ' ' + c + ':' + v + ' (KJV)'; }],
    [/^(.+?) (\d+),(\d+(?:-\d+)?) \(Luther 1912\)$/, (m, b, c, v) => { const k = BOOKS_DE.indexOf(b); return (k >= 0 ? BOOKS_EN[k] : b) + ' ' + c + ':' + v + ' (KJV)'; }],
    [/^— (.+)$/, (m, a) => EN[a] ? '— ' + EN[a] : m]
  ];
  const tr = s => {
    const k = s.trim(); if (!k) return s;
    let out = EN[k];
    if (out === undefined) for (const [re, rep] of RX) { if (re.test(k)) { out = k.replace(re, rep); break; } }
    return out === undefined ? s : s.replace(k, out);
  };
  window.T = tr;
  const walk = root => {
    if (root.nodeType === 3) { const n = tr(root.nodeValue); if (n !== root.nodeValue) root.nodeValue = n; return; }
    if (root.nodeType !== 1 || /^(SCRIPT|STYLE|TEXTAREA)$/.test(root.tagName)) return;
    if (root.classList && (root.classList.contains('verses') || root.classList.contains('prayer-text') || root.classList.contains('bubble'))) return;
    for (const a of ['placeholder', 'title', 'aria-label']) if (root.hasAttribute && root.hasAttribute(a)) { const v = root.getAttribute(a), n = tr(v); if (n !== v) root.setAttribute(a, n); }
    if (root.tagName === 'OPTION') { const n = tr(root.textContent); if (n !== root.textContent) root.textContent = n; return; }
    for (const c of root.childNodes) walk(c);
  };
  const start = () => {
    walk(document.body);
    new MutationObserver(ms => { for (const m of ms) { if (m.type === 'characterData') walk(m.target); else m.addedNodes.forEach(walk); } })
      .observe(document.body, { childList: true, subtree: true, characterData: true });
    document.documentElement.lang = 'en'; document.title = 'Jesus – Bible & Verses';
  };
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start); else start();
})();
