import SwiftUI

// MARK: - Fragen

struct QuizQuestion: Identifiable, Hashable {
    let id: Int
    let de: String
    let en: String
    let optDe: [String]
    let optEn: [String]
    let correct: Int
    /// Wo man die Antwort findet (wird nach der Antwort gezeigt)
    var whereDe: String = ""
    var whereEn: String = ""
    func q(_ en: Bool) -> String { en ? self.en : de }
    func options(_ en: Bool) -> [String] { en ? optEn : optDe }
    func source(_ en: Bool) -> String { en ? whereEn : whereDe }
}

enum QuizBank {
    static func questions(_ faith: FaithMode) -> [QuizQuestion] { faith == .islam ? islam : christ }

    static let christ: [QuizQuestion] = [
        QuizQuestion(id: 1, de: "Wann ist Jesus ungefähr gestorben?", en: "Roughly when did Jesus die?",
                     optDe: ["um 30–33 n. Chr.", "um 70 n. Chr.", "um 4 v. Chr.", "um 120 n. Chr."], optEn: ["around AD 30–33", "around AD 70", "around 4 BC", "around AD 120"], correct: 0,
                     whereDe: "Unter Pontius Pilatus, Statthalter 26–36 n. Chr.", whereEn: "Under Pontius Pilate, governor AD 26–36."),
        QuizQuestion(id: 2, de: "Wo wurde Jesus gekreuzigt?", en: "Where was Jesus crucified?",
                     optDe: ["Golgatha bei Jerusalem", "Am See Genezareth", "In Nazareth", "In Bethlehem"], optEn: ["Golgotha near Jerusalem", "At the Sea of Galilee", "In Nazareth", "In Bethlehem"], correct: 0,
                     whereDe: "Johannes 19,17", whereEn: "John 19:17"),
        QuizQuestion(id: 3, de: "Wie hieß die Mutter von Jesus?", en: "What was the name of Jesus' mother?",
                     optDe: ["Maria", "Martha", "Elisabeth", "Sara"], optEn: ["Mary", "Martha", "Elizabeth", "Sarah"], correct: 0,
                     whereDe: "Lukas 1–2", whereEn: "Luke 1–2"),
        QuizQuestion(id: 4, de: "In welcher Stadt wurde Jesus geboren?", en: "In which town was Jesus born?",
                     optDe: ["Bethlehem", "Nazareth", "Jerusalem", "Kapernaum"], optEn: ["Bethlehem", "Nazareth", "Jerusalem", "Capernaum"], correct: 0,
                     whereDe: "Lukas 2", whereEn: "Luke 2"),
        QuizQuestion(id: 5, de: "In welchem Ort wuchs Jesus auf?", en: "Where did Jesus grow up?",
                     optDe: ["Nazareth", "Bethlehem", "Rom", "Jericho"], optEn: ["Nazareth", "Bethlehem", "Rome", "Jericho"], correct: 0,
                     whereDe: "Lukas 2,39–40", whereEn: "Luke 2:39–40"),
        QuizQuestion(id: 6, de: "Wer taufte Jesus im Jordan?", en: "Who baptised Jesus in the Jordan?",
                     optDe: ["Johannes der Täufer", "Petrus", "Paulus", "Elia"], optEn: ["John the Baptist", "Peter", "Paul", "Elijah"], correct: 0,
                     whereDe: "Matthäus 3", whereEn: "Matthew 3"),
        QuizQuestion(id: 7, de: "Wie viele Apostel berief Jesus?", en: "How many apostles did Jesus call?",
                     optDe: ["12", "7", "10", "40"], optEn: ["12", "7", "10", "40"], correct: 0,
                     whereDe: "Markus 3,14", whereEn: "Mark 3:14"),
        QuizQuestion(id: 8, de: "Wer verriet Jesus?", en: "Who betrayed Jesus?",
                     optDe: ["Judas Iskariot", "Thomas", "Petrus", "Johannes"], optEn: ["Judas Iscariot", "Thomas", "Peter", "John"], correct: 0,
                     whereDe: "Matthäus 26", whereEn: "Matthew 26"),
        QuizQuestion(id: 9, de: "Wie oft verleugnete Petrus Jesus?", en: "How many times did Peter deny Jesus?",
                     optDe: ["Dreimal", "Einmal", "Siebenmal", "Nie"], optEn: ["Three times", "Once", "Seven times", "Never"], correct: 0,
                     whereDe: "Lukas 22", whereEn: "Luke 22"),
        QuizQuestion(id: 10, de: "Was war das erste Wunder Jesu im Johannesevangelium?", en: "What was Jesus' first sign in John's gospel?",
                     optDe: ["Wasser zu Wein in Kana", "Die Brotvermehrung", "Lazarus auferweckt", "Sturm gestillt"], optEn: ["Water into wine at Cana", "Feeding the crowd", "Raising Lazarus", "Calming the storm"], correct: 0,
                     whereDe: "Johannes 2", whereEn: "John 2"),
        QuizQuestion(id: 11, de: "Wo steht das Vaterunser?", en: "Where is the Lord's Prayer found?",
                     optDe: ["Matthäus 6", "Psalm 23", "Johannes 3", "Römer 8"], optEn: ["Matthew 6", "Psalm 23", "John 3", "Romans 8"], correct: 0,
                     whereDe: "Matthäus 6,9–13", whereEn: "Matthew 6:9–13"),
        QuizQuestion(id: 12, de: "Am wievielten Tag ist Jesus auferstanden?", en: "On which day did Jesus rise again?",
                     optDe: ["Am dritten Tag", "Am ersten Tag", "Am siebten Tag", "Nach 40 Tagen"], optEn: ["On the third day", "On the first day", "On the seventh day", "After 40 days"], correct: 0,
                     whereDe: "1. Korinther 15,4", whereEn: "1 Corinthians 15:4"),
        QuizQuestion(id: 13, de: "Was geschah an Pfingsten?", en: "What happened at Pentecost?",
                     optDe: ["Der Heilige Geist kam", "Jesus wurde geboren", "Mose bekam die Gebote", "Jesus wurde getauft"], optEn: ["The Holy Spirit came", "Jesus was born", "Moses received the law", "Jesus was baptised"], correct: 0,
                     whereDe: "Apostelgeschichte 2", whereEn: "Acts 2"),
        QuizQuestion(id: 14, de: "Wer half dem Verletzten im Gleichnis vom Samariter?", en: "Who helped the injured man in the parable?",
                     optDe: ["Ein Samariter", "Ein Priester", "Ein Levit", "Ein Soldat"], optEn: ["A Samaritan", "A priest", "A Levite", "A soldier"], correct: 0,
                     whereDe: "Lukas 10", whereEn: "Luke 10"),
        QuizQuestion(id: 15, de: "Wie beginnt Psalm 23?", en: "How does Psalm 23 begin?",
                     optDe: ["Der Herr ist mein Hirte", "Lobe den Herrn, meine Seele", "Ein feste Burg", "Wohl dem"], optEn: ["The Lord is my shepherd", "Bless the Lord, my soul", "A mighty fortress", "Blessed is the man"], correct: 0,
                     whereDe: "Psalm 23,1", whereEn: "Psalm 23:1"),
        QuizQuestion(id: 16, de: "Wo steht die Bergpredigt?", en: "Where is the Sermon on the Mount?",
                     optDe: ["Matthäus 5–7", "Lukas 15", "Johannes 1", "Markus 16"], optEn: ["Matthew 5–7", "Luke 15", "John 1", "Mark 16"], correct: 0,
                     whereDe: "Matthäus 5–7", whereEn: "Matthew 5–7"),
        QuizQuestion(id: 17, de: "Wie hieß Paulus vor seiner Bekehrung?", en: "What was Paul's name before his conversion?",
                     optDe: ["Saulus", "Simon", "Silas", "Stephanus"], optEn: ["Saul", "Simon", "Silas", "Stephen"], correct: 0,
                     whereDe: "Apostelgeschichte 9", whereEn: "Acts 9"),
        QuizQuestion(id: 18, de: "Wen weckte Jesus in Betanien vom Tod auf?", en: "Whom did Jesus raise from the dead in Bethany?",
                     optDe: ["Lazarus", "Zachäus", "Nikodemus", "Bartimäus"], optEn: ["Lazarus", "Zacchaeus", "Nicodemus", "Bartimaeus"], correct: 0,
                     whereDe: "Johannes 11", whereEn: "John 11"),
        QuizQuestion(id: 19, de: "Wie viele Evangelien gibt es im Neuen Testament?", en: "How many gospels are in the New Testament?",
                     optDe: ["Vier", "Drei", "Zwölf", "Zwei"], optEn: ["Four", "Three", "Twelve", "Two"], correct: 0,
                     whereDe: "Matthäus, Markus, Lukas, Johannes", whereEn: "Matthew, Mark, Luke, John"),
        QuizQuestion(id: 20, de: "Worauf kletterte Zachäus, um Jesus zu sehen?", en: "What did Zacchaeus climb to see Jesus?",
                     optDe: ["Einen Maulbeerfeigenbaum", "Eine Mauer", "Einen Berg", "Ein Dach"], optEn: ["A sycamore tree", "A wall", "A mountain", "A roof"], correct: 0,
                     whereDe: "Lukas 19", whereEn: "Luke 19"),
        QuizQuestion(id: 21, de: "Was ist das erste Buch der Bibel?", en: "What is the first book of the Bible?",
                     optDe: ["1. Mose (Genesis)", "Psalmen", "Matthäus", "Offenbarung"], optEn: ["Genesis", "Psalms", "Matthew", "Revelation"], correct: 0,
                     whereDe: "1. Mose 1", whereEn: "Genesis 1"),
        QuizQuestion(id: 22, de: "Welches Kapitel heißt „Hohelied der Liebe“?", en: "Which chapter is called the \"hymn of love\"?",
                     optDe: ["1. Korinther 13", "Johannes 3", "Psalm 1", "Römer 12"], optEn: ["1 Corinthians 13", "John 3", "Psalm 1", "Romans 12"], correct: 0,
                     whereDe: "1. Korinther 13", whereEn: "1 Corinthians 13"),
        QuizQuestion(id: 23, de: "„Also hat Gott die Welt geliebt …“ – wo steht das?", en: "\"For God so loved the world …\" – where is it?",
                     optDe: ["Johannes 3,16", "Matthäus 5,3", "Psalm 23,1", "Römer 8,28"], optEn: ["John 3:16", "Matthew 5:3", "Psalm 23:1", "Romans 8:28"], correct: 0,
                     whereDe: "Johannes 3,16", whereEn: "John 3:16"),
        QuizQuestion(id: 24, de: "Wie alt war Jesus etwa, als er öffentlich auftrat?", en: "About how old was Jesus when he began his ministry?",
                     optDe: ["Etwa 30", "Etwa 12", "Etwa 20", "Etwa 50"], optEn: ["About 30", "About 12", "About 20", "About 50"], correct: 0,
                     whereDe: "Lukas 3,23", whereEn: "Luke 3:23"),
        QuizQuestion(id: 25, de: "Welcher römische Statthalter verurteilte Jesus?", en: "Which Roman governor sentenced Jesus?",
                     optDe: ["Pontius Pilatus", "Herodes", "Augustus", "Nero"], optEn: ["Pontius Pilate", "Herod", "Augustus", "Nero"], correct: 0,
                     whereDe: "Matthäus 27", whereEn: "Matthew 27"),
        QuizQuestion(id: 26, de: "Wie lange fastete Jesus in der Wüste?", en: "How long did Jesus fast in the desert?",
                     optDe: ["40 Tage", "7 Tage", "3 Tage", "12 Tage"], optEn: ["40 days", "7 days", "3 days", "12 days"], correct: 0,
                     whereDe: "Matthäus 4", whereEn: "Matthew 4"),
        QuizQuestion(id: 27, de: "Was teilte Jesus beim Abendmahl aus?", en: "What did Jesus share at the Last Supper?",
                     optDe: ["Brot und Wein", "Fisch und Brot", "Wasser und Honig", "Lamm und Kräuter"], optEn: ["Bread and wine", "Fish and bread", "Water and honey", "Lamb and herbs"], correct: 0,
                     whereDe: "Matthäus 26,26–28", whereEn: "Matthew 26:26–28"),
        QuizQuestion(id: 28, de: "Wohin waren die zwei Jünger unterwegs, als ihnen der Auferstandene begegnete?", en: "Where were the two disciples going when they met the risen Jesus?",
                     optDe: ["Nach Emmaus", "Nach Rom", "Nach Damaskus", "Nach Jericho"], optEn: ["To Emmaus", "To Rome", "To Damascus", "To Jericho"], correct: 0,
                     whereDe: "Lukas 24", whereEn: "Luke 24"),
        QuizQuestion(id: 29, de: "Mit wie vielen Broten und Fischen speiste Jesus die 5000?", en: "With how many loaves and fish did Jesus feed the 5000?",
                     optDe: ["5 Brote, 2 Fische", "7 Brote, 3 Fische", "12 Brote, 1 Fisch", "2 Brote, 5 Fische"], optEn: ["5 loaves, 2 fish", "7 loaves, 3 fish", "12 loaves, 1 fish", "2 loaves, 5 fish"], correct: 0,
                     whereDe: "Markus 6", whereEn: "Mark 6"),
        QuizQuestion(id: 30, de: "Auf welchem See ging Jesus über das Wasser?", en: "On which lake did Jesus walk on water?",
                     optDe: ["See Genezareth", "Totes Meer", "Mittelmeer", "Rotes Meer"], optEn: ["Sea of Galilee", "Dead Sea", "Mediterranean", "Red Sea"], correct: 0,
                     whereDe: "Matthäus 14", whereEn: "Matthew 14"),
        QuizQuestion(id: 31, de: "Was sagt Jesus in Johannes 14,6 über sich?", en: "What does Jesus say about himself in John 14:6?",
                     optDe: ["Ich bin der Weg, die Wahrheit und das Leben", "Ich bin der Weinstock", "Ich bin das Brot des Lebens", "Ich bin die Tür"], optEn: ["I am the way, the truth and the life", "I am the vine", "I am the bread of life", "I am the door"], correct: 0,
                     whereDe: "Johannes 14,6", whereEn: "John 14:6"),
        QuizQuestion(id: 32, de: "Welche Frucht des Geistes nennt Paulus zuerst?", en: "Which fruit of the Spirit does Paul name first?",
                     optDe: ["Liebe", "Geduld", "Freude", "Treue"], optEn: ["Love", "Patience", "Joy", "Faithfulness"], correct: 0,
                     whereDe: "Galater 5,22", whereEn: "Galatians 5:22")
    ]

    static let islam: [QuizQuestion] = [
        QuizQuestion(id: 101, de: "Wie viele Pflichtgebete gibt es am Tag?", en: "How many obligatory prayers are there each day?",
                     optDe: ["Fünf", "Drei", "Sieben", "Zwei"], optEn: ["Five", "Three", "Seven", "Two"], correct: 0),
        QuizQuestion(id: 102, de: "Wie heißt die erste Sure des Korans?", en: "What is the first surah of the Quran?",
                     optDe: ["Al-Fatiha", "Al-Baqara", "Yasin", "An-Nas"], optEn: ["Al-Fatiha", "Al-Baqarah", "Yasin", "An-Nas"], correct: 0),
        QuizQuestion(id: 103, de: "Wie viele Suren hat der Koran?", en: "How many surahs does the Quran have?",
                     optDe: ["114", "99", "30", "120"], optEn: ["114", "99", "30", "120"], correct: 0),
        QuizQuestion(id: 104, de: "In welchem Monat fasten Muslime?", en: "In which month do Muslims fast?",
                     optDe: ["Ramadan", "Muharram", "Schawwal", "Rabi al-Awwal"], optEn: ["Ramadan", "Muharram", "Shawwal", "Rabi al-Awwal"], correct: 0),
        QuizQuestion(id: 105, de: "In welcher Stadt wurde der Prophet Muhammad geboren?", en: "In which city was the Prophet Muhammad born?",
                     optDe: ["Mekka", "Medina", "Jerusalem", "Damaskus"], optEn: ["Mecca", "Medina", "Jerusalem", "Damascus"], correct: 0),
        QuizQuestion(id: 106, de: "Wann war die Hidschra nach Medina?", en: "When was the Hijra to Medina?",
                     optDe: ["622 n. Chr.", "570 n. Chr.", "632 n. Chr.", "610 n. Chr."], optEn: ["AD 622", "AD 570", "AD 632", "AD 610"], correct: 0),
        QuizQuestion(id: 107, de: "In welchem Jahr starb der Prophet Muhammad?", en: "In which year did the Prophet Muhammad pass away?",
                     optDe: ["632 n. Chr.", "622 n. Chr.", "570 n. Chr.", "661 n. Chr."], optEn: ["AD 632", "AD 622", "AD 570", "AD 661"], correct: 0),
        QuizQuestion(id: 108, de: "Wohin richten sich Muslime beim Gebet?", en: "Which direction do Muslims face in prayer?",
                     optDe: ["Zur Kaaba in Mekka", "Nach Osten", "Nach Jerusalem", "Nach Medina"], optEn: ["Towards the Kaaba in Mecca", "East", "Towards Jerusalem", "Towards Medina"], correct: 0),
        QuizQuestion(id: 109, de: "Welche Säule ist das Glaubensbekenntnis?", en: "Which pillar is the declaration of faith?",
                     optDe: ["Schahada", "Zakat", "Saum", "Haddsch"], optEn: ["Shahada", "Zakat", "Sawm", "Hajj"], correct: 0),
        QuizQuestion(id: 110, de: "Wie viele Säulen hat der Islam?", en: "How many pillars does Islam have?",
                     optDe: ["Fünf", "Sechs", "Drei", "Zehn"], optEn: ["Five", "Six", "Three", "Ten"], correct: 0),
        QuizQuestion(id: 111, de: "Welcher Engel überbrachte die Offenbarung?", en: "Which angel brought the revelation?",
                     optDe: ["Dschibril (Gabriel)", "Mikail", "Israfil", "Malik"], optEn: ["Jibril (Gabriel)", "Mikail", "Israfil", "Malik"], correct: 0),
        QuizQuestion(id: 112, de: "Wie heißt die letzte Sure des Korans?", en: "What is the last surah of the Quran?",
                     optDe: ["An-Nas", "Al-Falaq", "Al-Ikhlas", "Al-Fatiha"], optEn: ["An-Nas", "Al-Falaq", "Al-Ikhlas", "Al-Fatiha"], correct: 0),
        QuizQuestion(id: 113, de: "Welche ist die längste Sure?", en: "Which is the longest surah?",
                     optDe: ["Al-Baqara", "Al-Imran", "An-Nisa", "Yasin"], optEn: ["Al-Baqarah", "Al-Imran", "An-Nisa", "Yasin"], correct: 0),
        QuizQuestion(id: 114, de: "Wie hieß die Mutter des Propheten Muhammad?", en: "What was the name of the Prophet Muhammad's mother?",
                     optDe: ["Amina", "Khadidscha", "Aischa", "Fatima"], optEn: ["Amina", "Khadija", "Aisha", "Fatima"], correct: 0),
        QuizQuestion(id: 115, de: "Wie hieß die erste Ehefrau des Propheten?", en: "Who was the Prophet's first wife?",
                     optDe: ["Khadidscha", "Aischa", "Hafsa", "Zainab"], optEn: ["Khadija", "Aisha", "Hafsa", "Zaynab"], correct: 0),
        QuizQuestion(id: 116, de: "Wie viele Rak'a hat das Fadschr-Pflichtgebet?", en: "How many rak'ahs does the obligatory Fajr prayer have?",
                     optDe: ["2", "3", "4", "1"], optEn: ["2", "3", "4", "1"], correct: 0),
        QuizQuestion(id: 117, de: "Wie viele Rak'a hat das Maghrib-Gebet?", en: "How many rak'ahs does the Maghrib prayer have?",
                     optDe: ["3", "2", "4", "5"], optEn: ["3", "2", "4", "5"], correct: 0),
        QuizQuestion(id: 118, de: "Wie viel beträgt die Zakat üblicherweise auf Erspartes?", en: "How much is zakat usually on savings?",
                     optDe: ["2,5 %", "10 %", "1 %", "20 %"], optEn: ["2.5%", "10%", "1%", "20%"], correct: 0),
        QuizQuestion(id: 119, de: "Welches Fest folgt auf den Ramadan?", en: "Which festival follows Ramadan?",
                     optDe: ["Eid al-Fitr", "Eid al-Adha", "Maulid", "Aschura"], optEn: ["Eid al-Fitr", "Eid al-Adha", "Mawlid", "Ashura"], correct: 0),
        QuizQuestion(id: 120, de: "In welchem Monat findet der Haddsch statt?", en: "In which month does the Hajj take place?",
                     optDe: ["Dhul-Hiddscha", "Ramadan", "Muharram", "Schaban"], optEn: ["Dhul-Hijjah", "Ramadan", "Muharram", "Sha'ban"], correct: 0),
        QuizQuestion(id: 121, de: "Wie heißt die Nacht, in der der Koran herabgesandt wurde?", en: "What is the night the Quran was sent down called?",
                     optDe: ["Laylat al-Qadr", "Laylat al-Bara'a", "Isra' und Mi'radsch", "Aschura"], optEn: ["Laylat al-Qadr", "Laylat al-Bara'ah", "Isra' and Mi'raj", "Ashura"], correct: 0),
        QuizQuestion(id: 122, de: "Mit welchen Worten beginnen fast alle Suren?", en: "With which words do almost all surahs begin?",
                     optDe: ["Bismillahir-Rahmanir-Rahim", "Allahu Akbar", "Subhanallah", "Alhamdulillah"], optEn: ["Bismillahir-Rahmanir-Rahim", "Allahu Akbar", "Subhanallah", "Alhamdulillah"], correct: 0),
        QuizQuestion(id: 123, de: "Was bedeutet „Alhamdulillah“?", en: "What does \"Alhamdulillah\" mean?",
                     optDe: ["Alles Lob gebührt Allah", "Allah ist der Größte", "Gepriesen sei Allah", "Ich bitte Allah um Vergebung"], optEn: ["All praise is due to Allah", "Allah is the Greatest", "Glory be to Allah", "I seek Allah's forgiveness"], correct: 0),
        QuizQuestion(id: 124, de: "In welcher Höhle empfing Muhammad die erste Offenbarung?", en: "In which cave did Muhammad receive the first revelation?",
                     optDe: ["Hira", "Thaur", "Uhud", "Arafat"], optEn: ["Hira", "Thawr", "Uhud", "Arafat"], correct: 0),
        QuizQuestion(id: 125, de: "Welche Sure wird „Herz des Korans“ genannt?", en: "Which surah is called the \"heart of the Quran\"?",
                     optDe: ["Yasin", "Al-Mulk", "Al-Kahf", "Ar-Rahman"], optEn: ["Yasin", "Al-Mulk", "Al-Kahf", "Ar-Rahman"], correct: 0),
        QuizQuestion(id: 126, de: "Wie viele Rak'a hat das Isha-Pflichtgebet?", en: "How many rak'ahs does the obligatory Isha prayer have?",
                     optDe: ["4", "3", "2", "5"], optEn: ["4", "3", "2", "5"], correct: 0)
    ]

    /// Großer Tagesquiz-Vorrat (über 365 Fragen) aus Resources/daily_quiz.json; die erste Antwort ist die richtige.
    static let dailyPool: [QuizQuestion] = {
        struct Raw: Decodable { let id: Int; let q: String; let q_en: String; let o: [String]; let o_en: [String]; let r: String; let r_en: String }
        guard let url = Bundle.main.url(forResource: "daily_quiz", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let list = try? JSONDecoder().decode([Raw].self, from: data) else { return [] }
        return list.map { QuizQuestion(id: 10_000 + $0.id, de: $0.q, en: $0.q_en, optDe: $0.o, optEn: $0.o_en, correct: 0, whereDe: $0.r, whereEn: $0.r_en) }
    }()

    /// Jeden Tag 5 andere Fragen; erst wenn der ganze Vorrat dran war, wird neu gemischt.
    static func daily(_ faith: FaithMode, date: Date = Date()) -> [QuizQuestion] {
        let pool = faith == .islam || dailyPool.count < 10 ? questions(faith) : dailyPool
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        var utc = Calendar(identifier: .gregorian); utc.timeZone = TimeZone(identifier: "UTC")!
        let day = Int((utc.date(from: comps)?.timeIntervalSince1970 ?? 0) / 86_400)
        let per = max(1, pool.count / 5), cycle = day / per, pos = day % per
        var rng = SeededRNG(seed: UInt64(truncatingIfNeeded: cycle &* 7919 &+ 17))
        let order = Array(pool.indices).shuffled(using: &rng)
        return order[(pos * 5)..<min(order.count, pos * 5 + 5)].map { pool[$0] }
    }

    /// Fragen mit gemischten Antworten (Reihenfolge je Tag/Versuch fest).
    static func pick(_ faith: FaithMode, count: Int, seed: Int) -> [QuizQuestion] {
        var rng = SeededRNG(seed: UInt64(truncatingIfNeeded: seed &* 2654435761 &+ 1))
        let pool = faith == .islam || ProphetQuiz.all.isEmpty ? questions(faith)
            : ProphetQuiz.all.enumerated().map { QuizQuestion(id: 40_000 + $0.offset, de: $0.element.q, en: $0.element.q_en, optDe: $0.element.o, optEn: $0.element.o_en, correct: 0, whereDe: $0.element.r, whereEn: $0.element.r_en) }
        return Array(pool.shuffled(using: &rng).prefix(count))
    }
}

struct SeededRNG: RandomNumberGenerator {
    var state: UInt64
    init(seed: UInt64) { state = seed == 0 ? 0x9E3779B97F4A7C15 : seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

// MARK: - Quiz-Ablauf (für Tagesquiz und Abschlusstest)

struct QuizRunner: View {
    let questions: [QuizQuestion]
    let seed: Int
    let onFinish: (Int, [Int: Int]) -> Void
    @AppStorage("lang") private var lang = "de"
    @State private var index = 0
    @State private var picked: Int? = nil
    @State private var sel: Int? = nil
    @State private var score = 0
    @State private var answers: [Int: Int] = [:]

    var body: some View {
        let en = lang != "de"
        let t = Loc(lang)
        VStack(alignment: .leading, spacing: 16) {
            if index < questions.count {
                let q = questions[index]
                let order = shuffledOrder(q)
                HStack {
                    Text(t("Frage \(index + 1) von \(questions.count)", "Question \(index + 1) of \(questions.count)"))
                        .font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
                    Spacer()
                    Text("\(score) ✓").font(.app(size: 13, weight: .bold)).foregroundStyle(Theme.gold)
                }
                ProgressView(value: Double(index), total: Double(questions.count)).tint(Theme.gold)
                Text(q.q(en)).font(.app(size: 21, weight: .bold)).foregroundStyle(Theme.text)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(spacing: 10) {
                    ForEach(order, id: \.self) { i in
                        let isRight = i == q.correct
                        let isPicked = picked == i
                        Button {
                            guard picked == nil else { return }
                            sel = i
                        } label: {
                            HStack {
                                Text(q.options(en)[i]).font(.app(size: 16, weight: .medium)).multilineTextAlignment(.leading)
                                Spacer()
                                if picked != nil && isRight { Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.sage) }
                                if isPicked && !isRight { Image(systemName: "xmark.circle.fill").foregroundStyle(Theme.rose) }
                            }
                            .foregroundStyle(Theme.text)
                            .padding(14)
                            .frame(minHeight: 54)
                            .card(picked != nil && isRight ? Theme.sage.opacity(0.18) : (isPicked ? Theme.rose.opacity(0.15) : Theme.card),
                                  stroke: picked != nil && isRight ? Theme.sage : (sel == i ? Theme.lav : Theme.line), radius: 16)
                        }
                        .buttonStyle(.plain)
                    }
                }
                if let s = sel, picked == nil {
                    ConfirmButton {
                        picked = s; sel = nil
                        answers[q.id] = s
                        if s == q.correct { score += 1 }
                    }
                }
                if picked != nil {
                    if !q.source(en).isEmpty {
                        Label(q.source(en), systemImage: "book").font(.app(size: 13)).foregroundStyle(Theme.muted)
                    }
                    Button {
                        withAnimation(.snappy) {
                            picked = nil
                            index += 1
                            if index >= questions.count { onFinish(score, answers) }
                        }
                    } label: {
                        Text(index + 1 < questions.count ? t("Weiter", "Next") : t("Auswerten", "See result")).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PrimaryButtonStyle())
                }
            }
        }
        .sensoryFeedback(.selection, trigger: sel)
    }

    private func shuffledOrder(_ q: QuizQuestion) -> [Int] {
        var rng = SeededRNG(seed: UInt64(truncatingIfNeeded: seed &+ q.id &* 7919))
        return Array(0..<q.optDe.count).shuffled(using: &rng)
    }
}

// MARK: - Tagesquiz

struct DailyQuizView: View {
    @ObservedObject private var game = GameStore.shared
    @AppStorage("lang") private var lang = "de"
    @State private var result: Int? = nil
    @State private var review: [Int: Int]? = nil
    @Environment(\.dismiss) private var dismiss

    private var day: Int { VerseStore.dayNumber(Date()) }
    private var doneKey: String { "quiz.\(DayKey.of(Date()))" }

    var body: some View {
        let t = Loc(lang)
        let qs = QuizBank.daily(game.faith)
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(t("Quiz des Tages", "Quiz of the day")).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                Text(t("5 Fragen · +5 Senfkörner je richtige, −3 je falsche Antwort", "5 questions · +5 seeds per right, −3 per wrong answer"))
                    .font(.app(size: 13)).foregroundStyle(Theme.muted)
                if let answers = review, let r = result {
                    QuizReview(questions: qs, answers: answers) {
                        game.award(r * 5 - (qs.count - r) * 3, once: doneKey, counter: "quiz")
                        review = nil
                    }
                } else if let r = result ?? (game.hasAwarded(doneKey) ? -1 : nil) {
                    VStack(spacing: 12) {
                        Image(systemName: "sparkles").font(.app(size: 40)).foregroundStyle(Theme.gold)
                        if r >= 0 {
                            Text(t("\(r) von 5 richtig!", "\(r) of 5 correct!")).font(.app(size: 22, weight: .bold)).foregroundStyle(Theme.text)
                            Text("+\(r * 5)").font(.app(size: 17, weight: .bold)).foregroundStyle(Theme.sage)
                        } else {
                            Text(t("Heute schon gespielt – morgen gibt es neue Fragen.", "Already played today – new questions tomorrow."))
                                .font(.app(size: 16, weight: .semibold)).foregroundStyle(Theme.text).multilineTextAlignment(.center)
                        }
                        Button(t("Fertig", "Done")) { dismiss() }.buttonStyle(PrimaryButtonStyle())
                    }
                    .frame(maxWidth: .infinity).padding(24).card(Theme.goldSoft, stroke: Theme.gold.opacity(0.3), radius: 24)
                } else {
                    QuizRunner(questions: qs, seed: day) { score, answers in
                        result = score
                        review = answers
                    }
                }
            }
            .padding(20)
            .tabBarSpace()
        }
        .background(AppBackground())
    }
}

// MARK: - Abschlusstest: von Stufe 39 zu Stufe 40

enum FinalTest {
    static let count = 15
    static let pass = 12
    static let cooldown: TimeInterval = 10 * 60
    static func lastKey(_ faith: FaithMode) -> String { faith == .islam ? "i.finalLast" : "g.finalLast" }
    static func waitLeft(_ faith: FaithMode) -> TimeInterval {
        let last = UserDefaults.standard.double(forKey: lastKey(faith))
        return max(0, last + cooldown - Date().timeIntervalSince1970)
    }
}

struct FinalTestCard: View {
    @ObservedObject private var game = GameStore.shared
    @AppStorage("lang") private var lang = "de"
    @State private var open = false

    var body: some View {
        let t = Loc(lang), en = lang != "de"
        let top = Ranks.rank(40, faith: game.faith)
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: game.finalPassed ? "crown.fill" : (game.finalReady ? "graduationcap.fill" : "lock.fill"))
                    .foregroundStyle(Theme.gold)
                Text(t("Abschlusstest · von Stufe 39 zu 40", "Final test · from rank 39 to 40")).font(.app(size: 15, weight: .bold)).foregroundStyle(Theme.text)
            }
            if game.finalPassed {
                Text(t("Bestanden – du bist „\(top.name(en))“.", "Passed – you are \"\(top.name(en))\"."))
                    .font(.app(size: 13)).foregroundStyle(Theme.muted)
            } else if game.finalReady {
                Text(t("Du hast genug Punkte! Beantworte \(FinalTest.pass) von \(FinalTest.count) Fragen richtig, um „\(top.name(en))“ zu werden. Belohnung: +300 Senfkörner.",
                       "You have enough points! Answer \(FinalTest.pass) of \(FinalTest.count) correctly to become \"\(top.name(en))\". Reward: +300 seeds."))
                    .font(.app(size: 13)).foregroundStyle(Theme.muted)
                Button(t("Test starten", "Start test")) { open = true }.buttonStyle(PrimaryButtonStyle())
            } else {
                Text(t("Öffnet sich am Ende von Stufe 39, bei \(top.xp.formatted()) Senfkörnern. Noch \(max(0, top.xp - game.xp).formatted()). Die Fragen kommen aus dem Propheten-Quiz.",
                       "Opens at the end of rank 39, at \(top.xp.formatted()) seeds. \(max(0, top.xp - game.xp).formatted()) to go. The questions come from the prophet quiz."))
                    .font(.app(size: 13)).foregroundStyle(Theme.muted)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(Theme.goldSoft, stroke: Theme.gold.opacity(0.35), radius: 22)
        .sheet(isPresented: $open) { FinalTestView() }
    }
}

struct FinalTestView: View {
    @ObservedObject private var game = GameStore.shared
    @AppStorage("lang") private var lang = "de"
    @Environment(\.dismiss) private var dismiss
    @State private var seed = Int(Date().timeIntervalSince1970)
    @State private var result: Int? = nil
    @State private var now = Date()

    var body: some View {
        let t = Loc(lang)
        let wait = FinalTest.waitLeft(game.faith)
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(t("Abschlusstest", "Final test")).font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                if let r = result {
                    let ok = r >= FinalTest.pass
                    VStack(spacing: 12) {
                        Image(systemName: ok ? "crown.fill" : "arrow.counterclockwise").font(.app(size: 44)).foregroundStyle(Theme.gold)
                        Text(t("\(r) von \(FinalTest.count) richtig", "\(r) of \(FinalTest.count) correct")).font(.app(size: 22, weight: .bold)).foregroundStyle(Theme.text)
                        Text(ok ? t("Bestanden! Stufe 40 ist freigeschaltet.", "Passed! Rank 40 is unlocked.")
                                : t("Noch nicht ganz. Lies weiter, mach die Tagesquizze und versuch es in 10 Minuten erneut.",
                                    "Not quite yet. Keep reading, do the daily quizzes and try again in 10 minutes."))
                            .font(.app(size: 15)).foregroundStyle(Theme.muted).multilineTextAlignment(.center)
                        Button(t("Schließen", "Close")) { dismiss() }.buttonStyle(PrimaryButtonStyle())
                    }
                    .frame(maxWidth: .infinity).padding(24).card(Theme.goldSoft, stroke: Theme.gold.opacity(0.3), radius: 24)
                } else if game.finalPassed {
                    Text(t("Schon bestanden.", "Already passed.")).foregroundStyle(Theme.muted)
                } else if !game.finalReady {
                    Text(t("Sammle erst genug Punkte für Stufe 40.", "Collect enough points for rank 40 first.")).foregroundStyle(Theme.muted)
                } else if wait > 0 {
                    Text(t("Nächster Versuch in \(Int(ceil(wait / 60))) Min.", "Next attempt in \(Int(ceil(wait / 60))) min."))
                        .font(.app(size: 16, weight: .semibold)).foregroundStyle(Theme.muted)
                } else {
                    Text(t("\(FinalTest.count) Fragen · mindestens \(FinalTest.pass) richtig", "\(FinalTest.count) questions · at least \(FinalTest.pass) correct"))
                        .font(.app(size: 13)).foregroundStyle(Theme.muted)
                    QuizRunner(questions: QuizBank.pick(game.faith, count: FinalTest.count, seed: seed), seed: seed) { score, _ in
                        UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: FinalTest.lastKey(game.faith))
                        if score >= FinalTest.pass { game.passFinal() }
                        result = score
                    }
                }
            }
            .padding(20)
        }
        .background(AppBackground())
    }
}


/// Auswertung: Alle Fragen mit richtiger Antwort und Fundstelle – erst nach dem Lesen gibt es die Senfkörner.
struct QuizReview: View {
    let questions: [QuizQuestion]
    let answers: [Int: Int]
    let onDone: () -> Void
    @AppStorage("lang") private var lang = "de"
    @State private var passage: BiblePassage? = nil

    private static let wrong = Color(light: 0xC62828, dark: 0xFF7B7B)
    private static let good = Color(light: 0x1E7D3E, dark: 0x6EE7A0)

    var body: some View {
        let en = lang != "de"
        let t = Loc(lang)
        VStack(alignment: .leading, spacing: 12) {
            Text(t("Auflösung – lies sie in Ruhe", "Answers – read them calmly")).font(.app(size: 20, weight: .bold)).foregroundStyle(Theme.text)
            ForEach(questions) { q in
                let mine = answers[q.id]
                let right = mine == q.correct
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .top) {
                        Image(systemName: right ? "checkmark.circle.fill" : "xmark.circle.fill").foregroundStyle(right ? Self.good : Self.wrong)
                        Text(q.q(en)).font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                    }
                    if !right, let m = mine {
                        Text(t("Deine Antwort: ", "Your answer: ") + q.options(en)[m])
                            .font(.app(size: 14, weight: .semibold)).foregroundStyle(Self.wrong)
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .background(Self.wrong.opacity(0.15), in: RoundedRectangle(cornerRadius: 10))
                    }
                    Text(t("Richtig: ", "Correct: ") + q.options(en)[q.correct])
                        .font(.app(size: 14, weight: .bold)).foregroundStyle(Self.good)
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(Self.good.opacity(0.15), in: RoundedRectangle(cornerRadius: 10))
                    if !q.source(en).isEmpty {
                        if let ref = BiblePassage.find(in: q.source(en), en: en) {
                            Button { passage = ref } label: {
                                HStack {
                                    Image(systemName: "book.fill")
                                    Text(t("Nachlesen: ", "Read: ") + q.source(en)).multilineTextAlignment(.leading)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                }
                                .font(.app(size: 14, weight: .semibold)).foregroundStyle(Theme.gold)
                                .padding(10).background(Theme.gold.opacity(0.14), in: RoundedRectangle(cornerRadius: 10))
                            }
                            .buttonStyle(.plain)
                        } else {
                            Label(q.source(en), systemImage: "info.circle").font(.app(size: 13)).foregroundStyle(Theme.text.opacity(0.8))
                        }
                    }
                }
                .padding(14).frame(maxWidth: .infinity, alignment: .leading).card(radius: 16)
            }
            Button { onDone() } label: {
                Text(t("Ich habe alles gelesen – Quest abschließen", "I've read everything – complete quest")).frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryButtonStyle())
        }
        .sheet(item: $passage) { p in PassageSheet(passage: p) }
    }
}

/// Eine Bibelstelle aus einem Quellen-Text wie „Lukas 2“ oder „Johannes 19,17“.
struct BiblePassage: Identifiable, Hashable {
    let book: Int
    let chapter: Int
    let verse: Int?
    var id: String { "\(book)-\(chapter)-\(verse ?? 0)" }

    /// Vers steht hier immer in englischer Zählung (siehe VerseMap)
    static func make(_ s: String, _ en: Bool) -> BiblePassage? {
        for e in [en, !en] {
            if let r = BibleStore.parseReference(s, en: e) {
                return BiblePassage(book: r.book, chapter: r.chapter, verse: r.verse.map { VerseMap.canon(r.book, r.chapter, $0, en: e) })
            }
        }
        return nil
    }

    static func find(in text: String, en: Bool) -> BiblePassage? {
        let pattern = #"(?:[1-5]\.?\s?)?[A-Za-zÄÖÜäöüß]{2,}\s+\d+(?:\s*[,:]\s*\d+)?"#
        if let re = try? NSRegularExpression(pattern: pattern) {
            let ns = text as NSString
            for m in re.matches(in: text, range: NSRange(location: 0, length: ns.length)) {
                let part = ns.substring(with: m.range)
                if let p = make(part, en) { return p }
            }
        }
        // Nur ein Buchname (z. B. „Matthäus“) → Kapitel 1
        for word in text.components(separatedBy: CharacterSet(charactersIn: " ,;–-()")) where word.count >= 3 {
            if let r = BibleStore.parseReference(word + " 1", en: en) {
                return BiblePassage(book: r.book, chapter: 1, verse: nil)
            }
        }
        return nil
    }
}

extension BiblePassage {
    /// Macht aus einem Bibel-Link (z. B. bibleserver.com/LUT/2.Mose3%2C1-6 von der KI) eine Stelle in der App-Bibel.
    static func from(url: URL, en: Bool) -> BiblePassage? {
        guard (url.host ?? "").contains("bibleserver") || url.scheme == "bibel" else { return nil }
        var s = url.absoluteString.components(separatedBy: "/").last ?? ""
        s = (s.removingPercentEncoding ?? s).replacingOccurrences(of: "+", with: " ")
        if let dash = s.firstIndex(where: { $0 == "-" || $0 == "–" }) { s = String(s[..<dash]) }
        s = s.replacingOccurrences(of: #"([A-Za-zÄÖÜäöüß])(\d)"#, with: "$1 $2", options: .regularExpression)
        if let p = make(s, en) { return p }
        return find(in: s, en: en)
    }
}

/// Antippbarer „Nachlesen“-Knopf: öffnet die Bibelstelle direkt in der App.
struct ReadPassageButton: View {
    let source: String
    @AppStorage("lang") private var lang = "de"
    @State private var passage: BiblePassage? = nil
    var body: some View {
        let t = Loc(lang)
        let en = lang != "de"
        if let ref = BiblePassage.find(in: source, en: en) {
            Button { passage = ref } label: {
                HStack {
                    Image(systemName: "book.fill")
                    Text(t("Nachlesen: ", "Read: ") + source).multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: "chevron.right")
                }
                .font(.app(size: 14, weight: .semibold)).foregroundStyle(Theme.gold)
                .padding(10).background(Theme.gold.opacity(0.14), in: RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
            .sheet(item: $passage) { p in PassageSheet(passage: p) }
        } else {
            Label(t("Nachlesen: ", "Read: ") + source, systemImage: "book").font(.app(size: 13)).foregroundStyle(Theme.muted)
        }
    }
}

/// Zeigt die Bibelstelle direkt an – mit „In der Bibel weiterlesen“.
struct PassageSheet: View {
    let passage: BiblePassage
    @EnvironmentObject var state: AppState
    @EnvironmentObject var bible: BibleStore
    @Environment(\.dismiss) private var dismiss
    @AppStorage("lang") private var lang = "de"
    @AppStorage("translation") private var translation = "de"

    private var source: String {
        if lang != "de" { return Tr.en(translation) ? translation : "en" }
        return ["elb", "sch"].contains(translation) ? translation : "de"
    }

    var body: some View {
        let en = lang != "de"
        let t = Loc(lang)
        let verses = bible.chapter(source, book: passage.book, chapter: passage.chapter)
        let row = passage.verse.map { VerseMap.row(source, passage.book, passage.chapter, $0) }
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(Array(verses.enumerated()), id: \.offset) { i, v in
                            let hl = row == i + 1
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                Text(VerseMap.label(source, passage.book, passage.chapter, i + 1)).font(.app(size: 12, weight: .bold)).foregroundStyle(Theme.gold)
                                Text(v).font(.app(size: 17, design: .serif)).foregroundStyle(Theme.text)
                            }
                            .padding(hl ? 8 : 0)
                            .background(hl ? Theme.gold.opacity(0.18) : .clear, in: RoundedRectangle(cornerRadius: 8))
                            .id(i + 1)
                        }
                        if verses.isEmpty { ProgressView().frame(maxWidth: .infinity) }
                    }
                    .padding(20)
                }
                .onAppear {
                    bible.load(source)
                    if let v = row { DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { proxy.scrollTo(v, anchor: .center) } }
                }
            }
            .background(AppBackground())
            .navigationTitle("\(BookNames.name(passage.book, en: en)) \(passage.chapter)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(t("Schließen", "Close")) { dismiss() } }
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    state.book = passage.book; state.chapter = passage.chapter; state.highlight = row
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { state.tab = .bibel }
                } label: {
                    Label(t("In der Bibel weiterlesen", "Keep reading in the Bible"), systemImage: "book").frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, 20).padding(.bottom, 8)
            }
        }
    }
}
