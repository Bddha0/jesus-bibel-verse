import Foundation

enum SayingTheme: String, CaseIterable, Identifiable {
    case alle, glaube, hoffnung, liebe, mut, trost, gebet, alltag
    var id: String { rawValue }
    func title(_ en: Bool) -> String {
        switch self {
        case .alle: return en ? "All" : "Alle"
        case .glaube: return en ? "Faith" : "Glaube"
        case .hoffnung: return en ? "Hope" : "Hoffnung"
        case .liebe: return en ? "Love" : "Liebe"
        case .mut: return en ? "Courage" : "Mut"
        case .trost: return en ? "Comfort" : "Trost"
        case .gebet: return en ? "Prayer" : "Gebet"
        case .alltag: return en ? "Everyday" : "Alltag"
        }
    }
    var icon: String {
        switch self {
        case .alle: return "quote.opening"
        case .glaube: return "sun.max"
        case .hoffnung: return "sunrise"
        case .liebe: return "heart"
        case .mut: return "flame"
        case .trost: return "hands.sparkles"
        case .gebet: return "hands.clap"
        case .alltag: return "leaf"
        }
    }
}

struct Saying: Identifiable, Hashable {
    let id: String
    let theme: SayingTheme
    let de: String
    let en: String
    let author: String   // leer = Sprichwort / unbekannt

    func text(_ en: Bool) -> String { en ? self.en : de }
    func by(_ en: Bool) -> String {
        if author.isEmpty { return en ? "Saying" : "Sprichwort" }
        return en ? Sayings.authorEn(author) : author
    }
}

enum Sayings {
    /// Quelle auf Englisch: Bibelbücher, „zugeschrieben“, Namen
    static func authorEn(_ a: String) -> String {
        var t = a
        let names: [(String, String)] = [
            ("Augustinus", "Augustine"), ("Teresa von Ávila", "Teresa of Ávila"), ("Alter Haussegen", "Old house blessing"),
            ("1. Johannes", "1 John"), ("1. Korinther", "1 Corinthians"), ("2. Korinther", "2 Corinthians"), ("1. Petrus", "1 Peter"),
            ("1. Thessalonicher", "1 Thessalonians"), ("2. Timotheus", "2 Timothy"), ("Hebräer", "Hebrews"), ("Jeremia", "Jeremiah"),
            ("Jesaja", "Isaiah"), ("Josua", "Joshua"), ("Klagelieder", "Lamentations"), ("Kolosser", "Colossians"), ("Markus", "Mark"),
            ("Matthäus", "Matthew"), ("Micha", "Micah"), ("Prediger", "Ecclesiastes"), ("Psalm", "Psalm"), ("Römer", "Romans"), ("Sprüche", "Proverbs")
        ]
        for (de, en) in names { t = t.replacingOccurrences(of: de, with: en) }
        t = t.replacingOccurrences(of: " (Luther 1912)", with: " (KJV)")
        if t.hasSuffix(" zugeschrieben") { t = String(t.dropLast(" zugeschrieben".count)) + " (attributed)" }
        if t.hasPrefix("nach ") { t = "after " + t.dropFirst(5) }
        // Kapitel,Vers → Kapitel:Vers
        if let r = t.range(of: #"(\d+),(\d+)"#, options: .regularExpression) {
            t = t.replacingCharacters(in: r, with: t[r].replacingOccurrences(of: ",", with: ":"))
        }
        return t
    }

    private static func s(_ id: String, _ th: SayingTheme, _ de: String, _ en: String, _ a: String = "") -> Saying {
        Saying(id: id, theme: th, de: de, en: en, author: a)
    }

    static let all: [Saying] = [
        s("g2", .glaube, "Unruhig ist unser Herz, bis es ruht in dir.", "Our heart is restless until it rests in you.", "Augustinus"),
        s("g3", .glaube, "Das Herz hat seine Gründe, die der Verstand nicht kennt.", "The heart has its reasons which reason does not know.", "Blaise Pascal"),
        s("g6", .glaube, "Hier stehe ich, ich kann nicht anders. Gott helfe mir.", "Here I stand, I can do no other. God help me.", "Martin Luther"),
        s("g8", .glaube, "Es ist aber der Glaube eine gewisse Zuversicht des, das man hofft, und nicht zweifeln an dem, das man nicht sieht.", "Now faith is the substance of things hoped for, the evidence of things not seen.", "Hebräer 11,1"),
        s("h1", .hoffnung, "Von guten Mächten wunderbar geborgen, erwarten wir getrost, was kommen mag.", "By loving powers wonderfully sheltered, we calmly await whatever may come.", "Dietrich Bonhoeffer"),
        s("h2", .hoffnung, "Wenn ich wüsste, dass morgen die Welt unterginge, würde ich heute noch ein Apfelbäumchen pflanzen.", "If I knew the world would end tomorrow, I would still plant an apple tree today.", "Martin Luther zugeschrieben"),
        s("h3", .hoffnung, "Ich glaube, dass Gott aus allem, auch aus dem Bösesten, Gutes entstehen lassen kann und will.", "I believe that God can and will bring good out of everything, even out of the worst.", "Dietrich Bonhoeffer"),
        s("l1", .liebe, "Liebe, und tu, was du willst.", "Love, and do what you will.", "Augustinus"),
        s("l2", .liebe, "Die Liebe höret nimmer auf.", "Charity never faileth.", "1. Korinther 13,8"),
        s("l5", .liebe, "Wo Glaube, da Liebe. Wo Liebe, da Friede. Wo Friede, da Segen. Wo Segen, da Gott. Wo Gott, keine Not.", "Where there is faith, there is love. Where love, peace. Where peace, blessing. Where blessing, God. Where God, no need.", "Alter Haussegen"),
        s("l10", .liebe, "Nichts kann uns scheiden von der Liebe Gottes, die in Christus Jesus ist.", "Nothing shall be able to separate us from the love of God, which is in Christ Jesus.", "nach Römer 8,39"),
        s("m1", .mut, "Sei getrost und unverzagt. Der HERR, dein Gott, ist mit dir in allem, was du tun wirst.", "Be strong and of a good courage; for the LORD thy God is with thee whithersoever thou goest.", "Josua 1,9"),
        s("m4", .mut, "Ist Gott für uns, wer mag wider uns sein?", "If God be for us, who can be against us?", "Römer 8,31"),
        s("m8", .mut, "Lass dir an meiner Gnade genügen; denn meine Kraft ist in den Schwachen mächtig.", "My grace is sufficient for thee: for my strength is made perfect in weakness.", "2. Korinther 12,9"),
        s("t1", .trost, "Nichts soll dich ängstigen, nichts dich erschrecken. Alles vergeht. Gott bleibt derselbe. Gott allein genügt.", "Let nothing disturb you, let nothing frighten you. All things pass. God does not change. God alone is enough.", "Teresa von Ávila"),
        s("t2", .trost, "Kommt her zu mir alle, die ihr mühselig und beladen seid; ich will euch erquicken.", "Come unto me, all ye that labour and are heavy laden, and I will give you rest.", "Matthäus 11,28"),
        s("t5", .trost, "Und ob ich schon wanderte im finstern Tal, fürchte ich kein Unglück; denn du bist bei mir.", "Though I walk through the valley of the shadow of death, I will fear no evil: for thou art with me.", "Psalm 23,4"),
        s("t8", .trost, "Alle eure Sorge werfet auf ihn; denn er sorgt für euch.", "Casting all your care upon him; for he careth for you.", "1. Petrus 5,7"),
        s("t9", .trost, "Gott ist dir näher, als du dir selbst bist.", "God is closer to you than you are to yourself.", "nach Augustinus"),
        s("b1", .gebet, "Das Gebet ändert nicht Gott, aber es ändert den, der betet.", "Prayer does not change God, but it changes the one who prays.", "Søren Kierkegaard"),
        s("b2", .gebet, "Ich habe heute viel zu tun, darum muss ich heute viel beten.", "I have so much to do today that I must spend more time in prayer.", "Martin Luther zugeschrieben"),
        s("b3", .gebet, "Wer singt, betet doppelt.", "Whoever sings prays twice.", "Augustinus zugeschrieben"),
        s("b8", .gebet, "Seid fröhlich in Hoffnung, geduldig in Trübsal, haltet an am Gebet.", "Rejoicing in hope; patient in tribulation; continuing instant in prayer.", "Römer 12,12"),
        s("a7", .alltag, "Alles, was ihr tut mit Worten oder mit Werken, das tut alles in dem Namen des Herrn Jesu.", "Whatsoever ye do in word or deed, do all in the name of the Lord Jesus.", "Kolosser 3,17"),
        s("vb1", .glaube, "Es ist aber der Glaube eine gewisse Zuversicht des, das man hofft, und ein Nichtzweifeln an dem, das man nicht sieht.", "Now faith is the substance of things hoped for, the evidence of things not seen.", "Hebräer 11,1 (Luther 1912)"),
        s("vb2", .glaube, "Und alsbald schrie des Kindes Vater mit Tränen und sprach: Ich glaube, lieber HERR, hilf meinem Unglauben!", "And straightway the father of the child cried out, and said with tears, Lord, I believe; help thou mine unbelief.", "Markus 9,24 (Luther 1912)"),
        s("vb3", .glaube, "So kommt der Glaube aus der Predigt, das Predigen aber aus dem Wort Gottes.", "So then faith cometh by hearing, and hearing by the word of God.", "Römer 10,17 (Luther 1912)"),
        s("vb4", .glaube, "Verlaß dich auf den HERRN von ganzem Herzen und verlaß dich nicht auf deinen Verstand;", "Trust in the Lord with all thine heart; and lean not unto thine own understanding.", "Sprüche 3,5 (Luther 1912)"),
        s("vb5", .hoffnung, "Der Gott aber der Hoffnung erfülle euch mit aller Freude und Frieden im Glauben, daß ihr völlige Hoffnung habet durch die Kraft des heiligen Geistes.", "Now the God of hope fill you with all joy and peace in believing, that ye may abound in hope, through the power of the Holy Ghost.", "Römer 15,13 (Luther 1912)"),
        s("vb6", .hoffnung, "Denn ich weiß wohl, was ich für Gedanken über euch habe, spricht der HERR: Gedanken des Friedens und nicht des Leidens, daß ich euch gebe das Ende, des ihr wartet.", "For I know the thoughts that I think toward you, saith the Lord, thoughts of peace, and not of evil, to give you an expected end.", "Jeremia 29,11 (Luther 1912)"),
        s("vb7", .hoffnung, "Denn der HERR ist freundlich dem, der auf sie harrt, und der Seele, die nach ihm fragt.", "The Lord is good unto them that wait for him, to the soul that seeketh him.", "Klagelieder 3,25 (Luther 1912)"),
        s("vb8", .hoffnung, "aber die auf den HERRN harren, kriegen neue Kraft, daß sie auffahren mit Flügeln wie Adler, daß sie laufen und nicht matt werden, daß sie wandeln und nicht müde werden.", "But they that wait upon the Lord shall renew their strength; they shall mount up with wings as eagles; they shall run, and not be weary; and they shall walk, and not faint.", "Jesaja 40,31 (Luther 1912)"),
        s("vb9", .liebe, "Die Liebe ist langmütig und freundlich, die Liebe eifert nicht, die Liebe treibt nicht Mutwillen, sie blähet sich nicht,", "Charity suffereth long, and is kind; charity envieth not; charity vaunteth not itself, is not puffed up,", "1. Korinther 13,4 (Luther 1912)"),
        s("vb10", .liebe, "Und wir haben erkannt und geglaubt die Liebe, die Gott zu uns hat. Gott ist die Liebe; und wer in der Liebe bleibt, der bleibt in Gott und Gott in ihm.", "And we have known and believed the love that God hath to us. God is love; and he that dwelleth in love dwelleth in God, and God in him.", "1. Johannes 4,16 (Luther 1912)"),
        s("vb11", .liebe, "Nun aber bleibt Glaube, Hoffnung, Liebe, diese drei; aber die Liebe ist die größte unter ihnen.", "And now abideth faith, hope, charity, these three; but the greatest of these is charity.", "1. Korinther 13,13 (Luther 1912)"),
        s("vb12", .liebe, "Haß erregt Hader; aber Liebe deckt zu alle Übertretungen.", "Hatred stirreth up strifes: but love covereth all sins.", "Sprüche 10,12 (Luther 1912)"),
        s("vb13", .mut, "Siehe, ich habe dir geboten, daß du getrost und freudig seist. Laß dir nicht grauen und entsetze dich nicht; denn der HERR, dein Gott, ist mit dir in allem, was du tun wirst.", "Have not I commanded thee? Be strong and of a good courage; be not afraid, neither be thou dismayed: for the Lord thy God is with thee whithersoever thou goest.", "Josua 1,9 (Luther 1912)"),
        s("vb14", .mut, "Denn Gott hat uns nicht gegeben den Geist der Furcht, sondern der Kraft und der Liebe und der Zucht.", "For God hath not given us the spirit of fear; but of power, and of love, and of a sound mind.", "2. Timotheus 1,7 (Luther 1912)"),
        s("vb15", .mut, "fürchte dich nicht, ich bin mit dir; weiche nicht, denn ich bin dein Gott; ich stärke dich, ich helfe dir auch, ich erhalte dich durch die rechte Hand meiner Gerechtigkeit.", "Fear thou not; for I am with thee: be not dismayed; for I am thy God: I will strengthen thee; yea, I will help thee; yea, I will uphold thee with the right hand of my righteousness.", "Jesaja 41,10 (Luther 1912)"),
        s("vb16", .mut, "Der HERR ist mit mir, darum fürchte ich mich nicht; was können mir Menschen tun?", "The Lord is on my side; I will not fear: what can man do unto me?", "Psalm 118,6 (Luther 1912)"),
        s("vb17", .trost, "Selig sind, die da Leid tragen; denn sie sollen getröstet werden.", "Blessed are they that mourn: for they shall be comforted.", "Matthäus 5,4 (Luther 1912)"),
        s("vb18", .trost, "Der HERR ist nahe bei denen, die zerbrochnes Herzens sind, und hilft denen, die ein zerschlagen Gemüt haben.", "The Lord is nigh unto them that are of a broken heart; and saveth such as be of a contrite spirit.", "Psalm 34,19 (Luther 1912)"),
        s("vb19", .trost, "Ich will euch trösten, wie einen seine Mutter tröstet; ja, ihr sollt an Jerusalem ergötzt werden.", "As one whom his mother comforteth, so will I comfort you; and ye shall be comforted in Jerusalem.", "Jesaja 66,13 (Luther 1912)"),
        s("vb20", .trost, "Kommet her zu mir alle, die ihr mühselig und beladen seid; ich will euch erquicken.", "Come unto me, all ye that labour and are heavy laden, and I will give you rest.", "Matthäus 11,28 (Luther 1912)"),
        s("vb21", .gebet, "Bittet, so wird euch gegeben; suchet, so werdet ihr finden; klopfet an, so wird euch aufgetan.", "Ask, and it shall be given you; seek, and ye shall find; knock, and it shall be opened unto you:", "Matthäus 7,7 (Luther 1912)"),
        s("vb22", .gebet, "betet ohne Unterlaß,", "Pray without ceasing.", "1. Thessalonicher 5,17 (Luther 1912)"),
        s("vb23", .gebet, "Der HERR ist nahe allen, die ihn anrufen, allen, die ihn mit Ernst anrufen.", "The Lord is nigh unto all them that call upon him, to all that call upon him in truth.", "Psalm 145,18 (Luther 1912)"),
        s("vb24", .gebet, "Rufe mich an, so will ich dir antworten und will dir anzeigen große und gewaltige Dinge, die du nicht weißt.", "Call unto me, and I will answer thee, and show thee great and mighty things, which thou knowest not.", "Jeremia 33,3 (Luther 1912)"),
        s("vb25", .alltag, "Befiehl dem HERRN deine Werke, so werden deine Anschläge fortgehen.", "Commit thy works unto the Lord, and thy thoughts shall be established.", "Sprüche 16,3 (Luther 1912)"),
        s("vb26", .alltag, "Eine linde Antwort stillt den Zorn; aber ein hartes Wort richtet Grimm an.", "A soft answer turneth away wrath: but grievous words stir up anger.", "Sprüche 15,1 (Luther 1912)"),
        s("vb27", .alltag, "Ein fröhlich Herz macht das Leben lustig; aber ein betrübter Mut vertrocknet das Gebein.", "A merry heart doeth good like a medicine: but a broken spirit drieth the bones.", "Sprüche 17,22 (Luther 1912)"),
        s("vb28", .alltag, "Ein jegliches hat seine Zeit, und alles Vornehmen unter dem Himmel hat seine Stunde.", "To every thing there is a season, and a time to every purpose under the heaven:", "Prediger 3,1 (Luther 1912)"),
        s("vb29", .alltag, "Alles, was ihr tut, das tut von Herzen als dem HERRN und nicht den Menschen,", "And whatsoever ye do, do it heartily, as to the Lord, and not unto men;", "Kolosser 3,23 (Luther 1912)"),
        s("vb30", .alltag, "Es ist dir gesagt, Mensch, was gut ist und was der HERR von dir fordert, nämlich Gottes Wort halten und Liebe üben und demütig sein vor deinem Gott.", "He hath shewed thee, O man, what is good; and what doth the Lord require of thee, but to do justly, and to love mercy, and to walk humbly with thy God?", "Micha 6,8 (Luther 1912)")
    ]

    static func ofTheDay(_ date: Date = Date()) -> Saying {
        let n = VerseStore.dayNumber(date) &* 7 &+ 3
        return all[((n % all.count) + all.count) % all.count]
    }
}
