import Foundation
import SwiftUI

enum LiturgicalColor {
    case violet, white, green, red, birth, death, event

    var color: Color {
        switch self {
        case .violet: return Theme.lav
        case .white: return Theme.gold
        case .green: return Theme.sage
        case .red: return Theme.rose
        case .birth: return Color(red: 0.36, green: 0.62, blue: 0.86)
        case .death: return Color(red: 0.62, green: 0.55, blue: 0.86)
        case .event: return Color(red: 0.90, green: 0.58, blue: 0.30)
        }
    }

    func name(_ en: Bool) -> String {
        switch self {
        case .violet: return en ? "Violet" : "Violett"
        case .white: return en ? "White" : "Weiß"
        case .green: return en ? "Green" : "Grün"
        case .red: return en ? "Red" : "Rot"
        case .birth: return en ? "Birthday" : "Geburtstag"
        case .death: return en ? "Anniversary of death" : "Todestag"
        case .event: return en ? "Church history" : "Kirchengeschichte"
        }
    }
}

enum EventKind { case fest, gedenk, history, antiphon }

struct ChurchEvent: Identifiable, Hashable {
    let date: Date
    let title_de: String
    let title_en: String
    let info_de: String
    let info_en: String
    let kind: EventKind
    let color: LiturgicalColor

    var id: String { "\(date.timeIntervalSince1970)-\(title_de)" }
    func title(_ en: Bool) -> String { en ? title_en : title_de }
    func info(_ en: Bool) -> String { en ? info_en : info_de }

    /// Ort, kurze Geschichte und Bibelstelle (falls vorhanden).
    var detail: EventDetail? {
        if kind == .antiphon { return EventDetails.all["antiphon"] }
        if title_de.hasSuffix(". Advent") { return EventDetails.all["Advent"] }
        return EventDetails.all[title_de]
    }
}

struct EventDetail {
    let place_de: String
    let place_en: String
    let story_de: String
    let story_en: String
    let book: Int?
    let chapter: Int?
    func place(_ en: Bool) -> String { en ? place_en : place_de }
    func story(_ en: Bool) -> String { en ? story_en : story_de }
}

enum EventDetails {
    private static func d(_ pde: String, _ pen: String, _ sde: String, _ sen: String,
                          _ b: Int? = nil, _ c: Int? = nil) -> EventDetail {
        EventDetail(place_de: pde, place_en: pen, story_de: sde, story_en: sen, book: b, chapter: c)
    }

    static let all: [String: EventDetail] = [
        "Heiligabend": d("Bethlehem in Judäa", "Bethlehem in Judea",
            "Maria und Josef mussten wegen einer Volkszählung des Kaisers Augustus nach Bethlehem, in die Stadt Davids. Dort fanden sie „keinen Raum in der Herberge“. Deshalb legte Maria das Neugeborene in eine Krippe – einen Futtertrog für Tiere. Die Bibel nennt keinen Stall: Dass Jesus in einem Stall geboren wurde, ist eine spätere Vorstellung, weil eine Krippe dort steht, wo Tiere untergebracht sind. Damals waren das oft Höhlen oder der untere Raum eines Hauses. In derselben Nacht erschienen Engel den Hirten auf dem Feld: „Euch ist heute der Heiland geboren.“ (Lukas 2,1-14)",
            "Because of a census ordered by Emperor Augustus, Mary and Joseph travelled to Bethlehem, the city of David. There was \"no room for them in the inn\", so Mary laid her newborn in a manger – a feeding trough for animals. The Bible does not mention a stable: that idea came later, because a manger stands where animals are kept – often a cave or the lower room of a house. That night angels appeared to the shepherds: \"Unto you is born this day a Saviour.\" (Luke 2:1-14)", 42, 2),
        "Christfest": d("Bethlehem in Judäa", "Bethlehem in Judea",
            "Gott kommt als kleines Kind in die Welt. Die Hirten eilen zum Stall, finden das Kind und erzählen allen, was sie gehört haben.",
            "God comes into the world as a little child. The shepherds hurry to the stable, find the child and tell everyone what they heard.", 43, 1),
        "Stephanus": d("Jerusalem", "Jerusalem",
            "Stephanus war einer der ersten Diakone der Gemeinde. Weil er mutig von Jesus sprach, wurde er vor der Stadt gesteinigt – und betete noch für seine Mörder.",
            "Stephen was one of the first deacons. Because he spoke boldly about Jesus he was stoned outside the city – and still prayed for his killers.", 44, 7),
        "Apostel Johannes": d("Galiläa, später Ephesus", "Galilee, later Ephesus",
            "Johannes war Fischer am See Genezareth, wurde Jünger und „der Jünger, den Jesus lieb hatte“. Er stand unter dem Kreuz und schrieb später sein Evangelium.",
            "John was a fisherman on the Sea of Galilee, became \"the disciple whom Jesus loved\", stood beneath the cross and later wrote his Gospel.", 43, 21),
        "Tag der unschuldigen Kinder": d("Bethlehem", "Bethlehem",
            "König Herodes hatte Angst vor dem neugeborenen König und ließ die kleinen Jungen in Bethlehem töten. Josef floh mit Maria und Jesus nach Ägypten.",
            "King Herod feared the newborn king and had the little boys of Bethlehem killed. Joseph fled with Mary and Jesus to Egypt.", 40, 2),
        "Epiphanias": d("Jerusalem und Bethlehem", "Jerusalem and Bethlehem",
            "Sterndeuter aus dem Osten folgen einem Stern bis nach Bethlehem. Sie finden das Kind und schenken Gold, Weihrauch und Myrrhe.",
            "Wise men from the east follow a star to Bethlehem. They find the child and give gold, frankincense and myrrh.", 40, 2),
        "Darstellung des Herrn": d("Tempel in Jerusalem", "Temple in Jerusalem",
            "Maria und Josef bringen das Baby in den Tempel. Der alte Simeon nimmt Jesus in die Arme und erkennt: Das ist das Licht für alle Völker.",
            "Mary and Joseph bring the baby to the temple. Old Simeon takes Jesus in his arms and sees: this is the light for all nations.", 42, 2),
        "Ankündigung der Geburt des Herrn": d("Nazareth in Galiläa", "Nazareth in Galilee",
            "Der Engel Gabriel besucht die junge Maria und sagt ihr, dass sie den Sohn Gottes zur Welt bringen wird. Maria antwortet: „Mir geschehe, wie du gesagt hast.“",
            "The angel Gabriel visits young Mary and tells her she will bear the Son of God. Mary answers: \"Be it unto me according to thy word.\"", 42, 1),
        "Palmsonntag": d("Jerusalem", "Jerusalem",
            "Jesus reitet auf einem Esel in Jerusalem ein. Die Menschen legen Kleider und Palmzweige auf den Weg und rufen „Hosianna!“.",
            "Jesus rides into Jerusalem on a donkey. People spread cloaks and palm branches on the road and shout \"Hosanna!\".", 40, 21),
        "Gründonnerstag": d("Obergemach in Jerusalem, Garten Gethsemane", "Upper room in Jerusalem, Garden of Gethsemane",
            "Jesus feiert mit seinen Jüngern das letzte Abendmahl und wäscht ihnen die Füße. In der Nacht betet er im Garten Gethsemane und wird gefangen genommen.",
            "Jesus shares the Last Supper with his disciples and washes their feet. At night he prays in Gethsemane and is arrested.", 41, 14),
        "Karfreitag": d("Golgatha vor Jerusalem", "Golgotha outside Jerusalem",
            "Jesus wird verurteilt, trägt sein Kreuz und wird auf dem Hügel Golgatha gekreuzigt. Er stirbt für uns – mit den Worten „Es ist vollbracht“.",
            "Jesus is condemned, carries his cross and is crucified on the hill of Golgotha. He dies for us with the words \"It is finished\".", 43, 19),
        "Ostersonntag": d("Garten mit dem Grab bei Jerusalem", "Garden tomb near Jerusalem",
            "Frühmorgens gehen Frauen zum Grab. Der Stein ist weggerollt, das Grab ist leer. Ein Engel sagt: „Er ist auferstanden.“",
            "Early in the morning women go to the tomb. The stone is rolled away, the tomb is empty. An angel says: \"He is risen.\"", 41, 16),
        "Ostermontag": d("Weg nach Emmaus", "Road to Emmaus",
            "Zwei traurige Jünger gehen nach Emmaus. Ein Fremder geht mit ihnen – beim Brotbrechen erkennen sie: Es ist Jesus.",
            "Two sad disciples walk to Emmaus. A stranger walks with them – when he breaks the bread they recognize Jesus.", 42, 24),
        "Christi Himmelfahrt": d("Ölberg bei Jerusalem", "Mount of Olives",
            "Vierzig Tage nach Ostern segnet Jesus seine Jünger und wird in den Himmel aufgenommen. Er verspricht: Ich bin bei euch alle Tage.",
            "Forty days after Easter Jesus blesses his disciples and is taken up into heaven, promising to be with them always.", 44, 1),
        "Pfingstsonntag": d("Jerusalem", "Jerusalem",
            "Die Jünger sind versammelt, als der Heilige Geist wie Feuer über sie kommt. Petrus predigt mutig – an diesem Tag lassen sich rund 3000 Menschen taufen.",
            "The disciples are gathered when the Holy Spirit comes like fire. Peter preaches boldly – about 3000 people are baptised that day.", 44, 2),
        "Pfingstmontag": d("Jerusalem", "Jerusalem",
            "Die neue Gemeinde trifft sich, teilt Brot und betet zusammen – die Kirche beginnt.",
            "The new community meets, shares bread and prays together – the church begins.", 44, 2),
        "Johannistag": d("Bergland von Judäa", "Hill country of Judea",
            "Elisabeth und Zacharias bekommen im Alter einen Sohn: Johannes. Er wird später am Jordan taufen und den Weg für Jesus bereiten.",
            "Elizabeth and Zechariah have a son in old age: John. He will later baptise at the Jordan and prepare the way for Jesus.", 42, 1),
        "Michaelis": d("", "",
            "Der Erzengel Michael steht in der Bibel für Gottes Sieg über das Böse. Heute denkt die Kirche an alle Engel, die uns behüten.",
            "The archangel Michael stands for God's victory over evil. Today the church remembers all the angels who protect us.", 66, 12),
        "Reformationstag": d("Wittenberg", "Wittenberg",
            "Am 31. Oktober 1517 veröffentlicht Martin Luther in Wittenberg 95 Thesen gegen den Ablasshandel. Daraus entsteht die Reformation und die evangelische Kirche.",
            "On 31 October 1517 Martin Luther publishes 95 theses in Wittenberg against the sale of indulgences – the start of the Reformation.", 45, 1),
        "Nikolaus": d("Myra (heutige Türkei)", "Myra (today's Turkey)",
            "Nikolaus war im 4. Jahrhundert Bischof von Myra. Er half Armen und Kindern – oft heimlich. Eine Legende erzählt, wie er nachts Goldstücke durchs Fenster warf, um drei Mädchen zu helfen.",
            "Nicholas was bishop of Myra in the 4th century. He helped the poor and children – often in secret. A legend tells how he threw gold coins through a window at night to help three girls."),
        "Martinstag": d("Tours (Frankreich)", "Tours (France)",
            "Martin war ein römischer Soldat. An einem kalten Abend teilte er seinen Mantel mit einem frierenden Bettler. Später wurde er Bischof von Tours.",
            "Martin was a Roman soldier. On a cold evening he shared his cloak with a freezing beggar. He later became bishop of Tours."),
        "Lucia": d("Syrakus (Sizilien)", "Syracuse (Sicily)",
            "Lucia lebte um 300 auf Sizilien und brachte verfolgten Christen heimlich Essen – mit einem Lichterkranz auf dem Kopf, um die Hände frei zu haben. Ihr Name bedeutet „Licht“.",
            "Lucy lived around 300 in Sicily and secretly brought food to persecuted Christians – wearing a crown of candles to keep her hands free. Her name means \"light\"."),
        "Erntedankfest": d("", "",
            "Wir danken Gott für die Ernte, für unser tägliches Brot und für alles, was wachsen durfte.",
            "We thank God for the harvest, our daily bread and everything that has grown.", 19, 104),
        "Advent": d("", "",
            "Advent heißt „Ankunft“. Vier Sonntage lang bereiten wir uns auf Weihnachten vor – jede Woche brennt eine Kerze mehr.",
            "Advent means \"arrival\". For four Sundays we prepare for Christmas – each week one more candle burns.", 23, 9),
        "antiphon": d("", "",
            "Die O‑Antiphonen sind uralte Gebetsrufe aus dem Abendgebet der Kirche. Vom 17. bis 23. Dezember rufen sie Christus mit Namen aus dem Propheten Jesaja an.",
            "The O Antiphons are ancient prayer calls from the church's evening prayer. From 17 to 23 December they call on Christ with names from Isaiah.", 23, 11),
        "Ewigkeitssonntag": d("", "",
            "Am letzten Sonntag des Kirchenjahres denken wir an die Verstorbenen – und an Gottes Versprechen, alle Tränen abzuwischen.",
            "On the last Sunday of the church year we remember the dead – and God's promise to wipe away every tear.", 66, 21),
        "Martin Luther wird in Eisleben geboren": d("Eisleben", "Eisleben", "Martin Luther kommt in Eisleben zur Welt und wird am nächsten Tag, dem Martinstag, getauft – daher sein Name.", "Martin Luther is born in Eisleben and baptised the next day, St Martin's Day – hence his name."),
        "Martin Luther stirbt in Eisleben": d("Eisleben", "Eisleben", "Luther stirbt auf einer Reise in seiner Geburtsstadt Eisleben. Begraben ist er in der Schlosskirche in Wittenberg.", "Luther dies while travelling in his birthplace Eisleben. He is buried in the Castle Church in Wittenberg."),
        "Dietrich Bonhoeffer wird geboren": d("Breslau", "Breslau (Wrocław)", "Dietrich Bonhoeffer, später Pfarrer und Widerstandskämpfer gegen Hitler, wird in Breslau geboren.", "Dietrich Bonhoeffer, later pastor and resistance fighter against Hitler, is born in Breslau."),
        "Dietrich Bonhoeffer wird hingerichtet": d("KZ Flossenbürg", "Flossenbürg concentration camp", "Wenige Wochen vor Kriegsende wird Bonhoeffer wegen seines Widerstands gegen das NS-Regime hingerichtet.", "A few weeks before the end of the war Bonhoeffer is executed for his resistance to the Nazi regime."),
        "Philipp Melanchthon wird geboren": d("Bretten", "Bretten", "Melanchthon, später Luthers engster Mitstreiter, wird in Bretten geboren.", "Melanchthon, later Luther's closest co-worker, is born in Bretten."),
        "Philipp Melanchthon stirbt": d("Wittenberg", "Wittenberg", "Melanchthon stirbt in Wittenberg und wird neben Luther begraben.", "Melanchthon dies in Wittenberg and is buried next to Luther."),
        "Paul Gerhardt stirbt – Dichter von „Befiehl du deine Wege“": d("Lübben (Spreewald)", "Lübben (Spreewald)", "Paul Gerhardt schrieb viele bis heute gesungene Kirchenlieder. Er stirbt als Pfarrer in Lübben.", "Paul Gerhardt wrote many hymns still sung today. He dies as pastor in Lübben."),
        "Das Augsburger Bekenntnis wird verlesen": d("Augsburg", "Augsburg", "Auf dem Reichstag in Augsburg wird dem Kaiser das Bekenntnis der evangelischen Fürsten vorgelesen – eine Grundlage der lutherischen Kirche.", "At the Diet of Augsburg the confession of the Protestant princes is read to the emperor – a foundation of the Lutheran church."),
        "Johann Sebastian Bach stirbt": d("Leipzig", "Leipzig", "Der Thomaskantor Bach stirbt in Leipzig. Seine Musik schrieb er „zur Ehre Gottes“.", "Bach, cantor of St Thomas, dies in Leipzig. He wrote his music \"to the glory of God\".")
    ]
}

struct Season {
    let name_de: String
    let name_en: String
    let info_de: String
    let info_en: String
    let color: LiturgicalColor
    func name(_ en: Bool) -> String { en ? name_en : name_de }
    func info(_ en: Bool) -> String { en ? info_en : info_de }
}

enum ChurchCalendar {
    static var cal: Calendar { Calendar(identifier: .gregorian) }

    static func day(_ y: Int, _ m: Int, _ d: Int) -> Date {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = .current
        return c.date(from: DateComponents(year: y, month: m, day: d, hour: 12)) ?? Date()
    }

    static func add(_ date: Date, _ days: Int) -> Date {
        cal.date(byAdding: .day, value: days, to: date) ?? date
    }

    /// Ostersonntag (gregorianisch, Gaußsche Osterformel in der Form von Meeus/Jones/Butcher).
    static func easter(year y: Int) -> Date {
        let a = y % 19, b = y / 100, c = y % 100, d = b / 4, e = b % 4
        let f = (b + 8) / 25, g = (b - f + 1) / 3
        let h = (19 * a + b - d - g + 15) % 30
        let i = c / 4, k = c % 4
        let l = (32 + 2 * e + 2 * i - h - k) % 7
        let m = (a + 11 * h + 22 * l) / 451
        let month = (h + l - 7 * m + 114) / 31
        let dayOfMonth = ((h + l - 7 * m + 114) % 31) + 1
        return day(y, month, dayOfMonth)
    }

    /// 4. Advent = letzter Sonntag am oder vor dem 24.12.
    static func advent4(year y: Int) -> Date {
        let dec24 = day(y, 12, 24)
        let weekday = cal.component(.weekday, from: dec24) // 1 = Sonntag
        return add(dec24, -(weekday - 1))
    }

    // Jedes Jahr nur einmal berechnen – der Kalender fragt sehr oft danach
    private static let lock = NSLock()
    private static var years: [Int: [ChurchEvent]] = [:]
    private static var days: [Int: [Int: [ChurchEvent]]] = [:]

    static func events(year y: Int) -> [ChurchEvent] {
        lock.lock(); defer { lock.unlock() }
        return cached(y)
    }

    private static func cached(_ y: Int) -> [ChurchEvent] {
        if let l = years[y] { return l }
        let l = build(year: y)
        years[y] = l
        return l
    }

    private static func build(year y: Int) -> [ChurchEvent] {
        var list: [ChurchEvent] = []
        func ev(_ d: Date, _ tde: String, _ ten: String, _ ide: String, _ ien: String,
                _ kind: EventKind = .fest, _ color: LiturgicalColor = .white) {
            list.append(ChurchEvent(date: d, title_de: tde, title_en: ten, info_de: ide, info_en: ien,
                                    kind: kind, color: color))
        }
        let e = easter(year: y)
        let a4 = advent4(year: y)
        let a1 = add(a4, -21)

        // Bewegliche Feste
        ev(add(e, -46), "Aschermittwoch", "Ash Wednesday",
           "Die Passionszeit beginnt: 40 Tage auf dem Weg zum Kreuz.", "Lent begins: 40 days on the way to the cross.",
           .fest, .violet)
        ev(add(e, -7), "Palmsonntag", "Palm Sunday",
           "Jesus zieht in Jerusalem ein.", "Jesus enters Jerusalem.", .fest, .violet)
        ev(add(e, -3), "Gründonnerstag", "Maundy Thursday",
           "Jesus feiert das letzte Abendmahl mit seinen Jüngern.", "Jesus shares the Last Supper with his disciples.",
           .fest, .white)
        ev(add(e, -2), "Karfreitag", "Good Friday",
           "Jesus stirbt am Kreuz.", "Jesus dies on the cross.", .fest, .violet)
        ev(e, "Ostersonntag", "Easter Sunday",
           "Christus ist auferstanden!", "Christ is risen!", .fest, .white)
        ev(add(e, 1), "Ostermontag", "Easter Monday",
           "Die Jünger auf dem Weg nach Emmaus.", "The disciples on the road to Emmaus.", .fest, .white)
        ev(add(e, 39), "Christi Himmelfahrt", "Ascension Day",
           "Jesus kehrt zum Vater zurück.", "Jesus returns to the Father.", .fest, .white)
        ev(add(e, 49), "Pfingstsonntag", "Pentecost",
           "Der Heilige Geist kommt – Geburtstag der Kirche.", "The Holy Spirit comes – the birthday of the church.",
           .fest, .red)
        ev(add(e, 50), "Pfingstmontag", "Whit Monday",
           "Zweiter Tag des Pfingstfestes.", "Second day of Pentecost.", .fest, .red)
        ev(add(e, 56), "Trinitatis", "Trinity Sunday",
           "Fest der Dreieinigkeit: Vater, Sohn und Heiliger Geist.", "Feast of the Holy Trinity.", .fest, .white)
        ev(add(a1, -11), "Buß- und Bettag", "Day of Repentance and Prayer",
           "Ein Tag zum Innehalten, Umkehren und Beten.", "A day to pause, turn around and pray.", .fest, .violet)
        ev(add(a1, -7), "Ewigkeitssonntag", "Sunday of the Dead",
           "Wir denken an die Verstorbenen und an Gottes neue Welt.", "Remembering the departed and God's new world.",
           .fest, .white)
        for (i, d) in [a1, add(a1, 7), add(a1, 14), a4].enumerated() {
            ev(d, "\(i + 1). Advent", "\(["First", "Second", "Third", "Fourth"][i]) Sunday of Advent",
               "Eine Kerze mehr: Wir warten auf das Kommen Christi.", "One more candle: we wait for Christ to come.",
               .fest, .violet)
        }
        // Erntedank: erster Sonntag im Oktober
        let oct1 = day(y, 10, 1)
        let wd = cal.component(.weekday, from: oct1)
        ev(add(oct1, (8 - wd) % 7), "Erntedankfest", "Harvest Thanksgiving",
           "Danke für Brot, Arbeit und alles, was wächst.", "Thanks for bread, work and all that grows.", .fest, .green)

        // Feste Feiertage
        ev(day(y, 1, 1), "Neujahr", "New Year's Day",
           "Im Namen Jesu beginnt das neue Jahr.", "The new year begins in the name of Jesus.")
        ev(day(y, 1, 6), "Epiphanias", "Epiphany",
           "Die Weisen aus dem Morgenland finden das Kind.", "The wise men find the child.")
        ev(day(y, 2, 2), "Darstellung des Herrn", "Presentation of the Lord",
           "Simeon erkennt in Jesus das Licht für die Völker.", "Simeon sees in Jesus a light for the nations.")
        ev(day(y, 3, 25), "Ankündigung der Geburt des Herrn", "Annunciation",
           "Der Engel Gabriel kommt zu Maria.", "The angel Gabriel comes to Mary.")
        ev(day(y, 6, 24), "Johannistag", "Nativity of John the Baptist",
           "Geburt Johannes des Täufers.", "Birth of John the Baptist.", .gedenk)
        ev(day(y, 9, 29), "Michaelis", "Michaelmas",
           "Tag des Erzengels Michael und aller Engel.", "Feast of St Michael and all angels.", .gedenk)
        ev(day(y, 10, 31), "Reformationstag", "Reformation Day",
           "1517 veröffentlichte Martin Luther seine 95 Thesen.", "In 1517 Martin Luther published his 95 theses.",
           .fest, .red)
        ev(day(y, 11, 11), "Martinstag", "St Martin's Day",
           "Martin teilte seinen Mantel mit einem Bettler.", "Martin shared his cloak with a beggar.", .gedenk, .green)
        ev(day(y, 12, 6), "Nikolaus", "St Nicholas",
           "Gedenktag des Bischofs Nikolaus von Myra, der Armen und Kindern half.",
           "Feast of Bishop Nicholas of Myra, who helped the poor and children.", .gedenk, .red)
        ev(day(y, 12, 13), "Lucia", "St Lucy",
           "Gedenktag der Lichtträgerin Lucia.", "Feast of Lucy, the bearer of light.", .gedenk, .red)
        ev(day(y, 12, 24), "Heiligabend", "Christmas Eve",
           "Christus ist geboren!", "Christ is born!")
        ev(day(y, 12, 25), "Christfest", "Christmas Day",
           "1. Weihnachtstag: Gott wird Mensch.", "God becomes human.")
        ev(day(y, 12, 26), "Stephanus", "St Stephen",
           "2. Weihnachtstag – Gedenken an den ersten Märtyrer.", "Remembering the first martyr.", .gedenk, .red)
        ev(day(y, 12, 27), "Apostel Johannes", "St John the Apostle",
           "Gedenktag des Apostels und Evangelisten Johannes.", "Feast of John, apostle and evangelist.", .gedenk)
        ev(day(y, 12, 28), "Tag der unschuldigen Kinder", "Holy Innocents",
           "Gedenken an die Kinder von Bethlehem.", "Remembering the children of Bethlehem.", .gedenk, .red)
        ev(day(y, 12, 31), "Altjahrsabend", "New Year's Eve",
           "Dank für das vergangene Jahr.", "Thanks for the year that is ending.")

        // O-Antiphonen 17.–23. Dezember
        let antiphons: [(String, String)] = [
            ("„O Weisheit“", "\"O Wisdom\""), ("„O Adonai“ – Herr", "\"O Adonai\" – Lord"),
            ("„O Wurzel Jesse“", "\"O Root of Jesse\""), ("„O Schlüssel Davids“", "\"O Key of David\""),
            ("„O Morgenstern“", "\"O Dayspring\""), ("„O König der Völker“", "\"O King of the nations\""),
            ("„O Immanuel“ – Gott mit uns", "\"O Emmanuel\" – God with us")
        ]
        for (i, a) in antiphons.enumerated() {
            ev(day(y, 12, 17 + i), a.0, a.1,
               "O‑Antiphonen: Bis zum 23.12. wird der kommende Christus jeden Abend mit einem alten Namen aus der Bibel angerufen.",
               "O Antiphons: until 23 December the coming Christ is called each evening by an ancient biblical name.",
               .antiphon, .violet)
        }

        // Kirchengeschichte
        func hist(_ m: Int, _ d: Int, _ year: Int, _ tde: String, _ ten: String, _ c: LiturgicalColor) {
            ev(day(y, m, d), tde, ten, "Heute vor \(y - year) Jahren (\(year)).", "\(y - year) years ago today (\(year)).",
               .history, c)
        }
        // Geburtstage (b), Todestage (d), Ereignisse (e)
        let history: [(Int, Int, Int, String, String, String)] = [
            (1, 1, 1484, "b", "Huldrych Zwingli wird geboren, Reformator in Zürich", "Huldrych Zwingli, reformer of Zurich, is born"),
            (1, 1, 1894, "d", "Heinrich Hertz stirbt – Entdecker der elektromagnetischen Wellen", "Heinrich Hertz dies – discoverer of electromagnetic waves"),
            (1, 5, 1970, "d", "Max Born stirbt – Physiker und Nobelpreisträger", "Max Born dies – physicist and Nobel laureate"),
            (1, 8, 1642, "d", "Galileo Galilei stirbt – Astronom und Physiker", "Galileo Galilei dies – astronomer and physicist"),
            (1, 9, 1908, "d", "Wilhelm Busch stirbt – Dichter und Zeichner von „Max und Moritz“", "Wilhelm Busch dies – author and artist of “Max and Moritz”"),
            (1, 14, 1874, "d", "Philipp Reis stirbt – Erfinder des ersten Telefons", "Philipp Reis dies – inventor of an early telephone"),
            (1, 14, 1875, "b", "Albert Schweitzer wird geboren, Theologe und Urwaldarzt", "Albert Schweitzer, theologian and jungle doctor, is born"),
            (1, 15, 1929, "b", "Martin Luther King wird geboren, Pastor und Bürgerrechtler", "Martin Luther King Jr., pastor and civil rights leader, is born"),
            (1, 21, 1815, "d", "Matthias Claudius stirbt – Dichter von „Der Mond ist aufgegangen“", "Matthias Claudius dies – poet and hymn writer"),
            (1, 23, 1945, "d", "Helmuth James Graf von Moltke stirbt – Christ und Widerstandskämpfer", "Helmuth James Graf von Moltke dies – Christian and resistance fighter"),
            (1, 26, 1891, "d", "Nicolaus Otto stirbt – Erfinder des Ottomotors", "Nicolaus Otto dies – inventor of the four-stroke engine"),
            (1, 27, 2016, "d", "Artur Fischer stirbt – Erfinder des Dübels", "Artur Fischer dies – inventor of the plastic wall plug"),
            (1, 28, 814, "d", "Karl der Große stirbt – Kaiser, „Vater Europas“", "Charlemagne dies – emperor, “father of Europe”"),
            (1, 29, 1499, "b", "Katharina von Bora wird geboren, Luthers Ehefrau", "Katharina von Bora, Luther's wife, is born"),
            (1, 30, 1951, "d", "Ferdinand Porsche stirbt – Autokonstrukteur", "Ferdinand Porsche dies – car designer"),
            (1, 31, 1888, "d", "Don Bosco stirbt – Priester, Vater der Straßenkinder", "John Bosco dies – priest and friend of street children"),
            (2, 1, 1976, "d", "Werner Heisenberg stirbt – Physiker, Begründer der Quantenmechanik", "Werner Heisenberg dies – physicist, founder of quantum mechanics"),
            (2, 3, 1468, "d", "Johannes Gutenberg stirbt – Erfinder des Buchdrucks, druckte die erste Bibel", "Johannes Gutenberg dies – inventor of the printing press, printed the first Bible"),
            (2, 4, 1906, "b", "Dietrich Bonhoeffer wird geboren", "Dietrich Bonhoeffer is born"),
            (2, 5, 1705, "d", "Philipp Jakob Spener stirbt – Vater des Pietismus", "Philipp Jakob Spener dies – father of Pietism"),
            (2, 10, 1923, "d", "Wilhelm Conrad Röntgen stirbt – Entdecker der Röntgenstrahlen", "Wilhelm Conrad Röntgen dies – discoverer of X-rays"),
            (2, 12, 1804, "d", "Immanuel Kant stirbt – Philosoph aus Königsberg", "Immanuel Kant dies – philosopher from Königsberg"),
            (2, 13, 1883, "d", "Richard Wagner stirbt – Komponist", "Richard Wagner dies – composer"),
            (2, 15, 1781, "d", "Gotthold Ephraim Lessing stirbt – Dichter von „Nathan der Weise“", "Gotthold Ephraim Lessing dies – author of “Nathan the Wise”"),
            (2, 16, 1497, "b", "Philipp Melanchthon wird geboren", "Philip Melanchthon is born"),
            (2, 17, 1856, "d", "Heinrich Heine stirbt – Dichter", "Heinrich Heine dies – poet"),
            (2, 18, 1546, "d", "Martin Luther stirbt in Eisleben", "Martin Luther dies in Eisleben"),
            (2, 21, 2018, "d", "Billy Graham stirbt – Evangelist", "Billy Graham dies – evangelist"),
            (2, 22, 1943, "d", "Sophie und Hans Scholl sterben – Widerstandsgruppe „Weiße Rose“, hingerichtet", "Sophie and Hans Scholl die – “White Rose” resistance, executed"),
            (2, 23, 1685, "b", "Georg Friedrich Händel wird geboren, Komponist des „Messias“", "George Frideric Handel, composer of \"Messiah\", is born"),
            (2, 23, 1719, "d", "Bartholomäus Ziegenbalg stirbt – erster evangelischer Missionar in Indien", "Bartholomäus Ziegenbalg dies – first Protestant missionary to India"),
            (2, 23, 1855, "d", "Carl Friedrich Gauß stirbt – Mathematiker", "Carl Friedrich Gauss dies – mathematician"),
            (3, 2, 1791, "d", "John Wesley stirbt, Gründer der Methodisten", "John Wesley, founder of Methodism, dies"),
            (3, 6, 1900, "d", "Gottlieb Daimler stirbt – Pionier des Automobils", "Gottlieb Daimler dies – automobile pioneer"),
            (3, 6, 1984, "d", "Martin Niemöller stirbt – Pfarrer der Bekennenden Kirche", "Martin Niemöller dies – pastor of the Confessing Church"),
            (3, 7, 1274, "d", "Thomas von Aquin stirbt, großer Lehrer der Kirche", "Thomas Aquinas, great teacher of the church, dies"),
            (3, 8, 1917, "d", "Ferdinand Graf von Zeppelin stirbt – Erbauer der Zeppelin-Luftschiffe", "Ferdinand Graf von Zeppelin dies – builder of the Zeppelin airships"),
            (3, 10, 1898, "d", "Georg Müller stirbt – Vater der Waisenkinder in Bristol", "George Müller dies – cared for thousands of orphans in Bristol"),
            (3, 12, 1607, "b", "Paul Gerhardt wird geboren, Dichter von „Befiehl du deine Wege“", "Paul Gerhardt, hymn writer, is born"),
            (3, 12, 1942, "d", "Robert Bosch stirbt – Erfinder und Unternehmer", "Robert Bosch dies – inventor and entrepreneur"),
            (3, 14, 1803, "d", "Friedrich Gottlieb Klopstock stirbt – Dichter von „Der Messias“", "Friedrich Gottlieb Klopstock dies – poet of “The Messiah”"),
            (3, 17, 461, "d", "Patrick von Irland stirbt – brachte den Iren das Evangelium", "Patrick of Ireland dies – brought the gospel to Ireland"),
            (3, 21, 1487, "d", "Niklaus von Flüe stirbt – Einsiedler und Friedensstifter", "Nicholas of Flüe dies – hermit and peacemaker"),
            (3, 21, 1685, "b", "Johann Sebastian Bach wird geboren", "Johann Sebastian Bach is born"),
            (3, 22, 1832, "d", "Johann Wolfgang von Goethe stirbt – Dichter von „Faust“", "Johann Wolfgang von Goethe dies – poet of “Faust”"),
            (3, 22, 1903, "b", "Jochen Klepper wird geboren, Liederdichter („Die Nacht ist vorgedrungen“)", "Jochen Klepper, German hymn writer, is born"),
            (3, 26, 1827, "d", "Ludwig van Beethoven stirbt – Komponist", "Ludwig van Beethoven dies – composer"),
            (3, 31, 1917, "d", "Emil von Behring stirbt – Arzt, besiegte die Diphtherie", "Emil von Behring dies – physician who defeated diphtheria"),
            (4, 2, 1910, "d", "Friedrich von Bodelschwingh stirbt – Pastor, Vater der Anstalten in Bethel", "Friedrich von Bodelschwingh dies – pastor, founder of the Bethel homes"),
            (4, 2, 2005, "d", "Papst Johannes Paul II. stirbt – Papst aus Polen", "Pope John Paul II dies – pope from Poland"),
            (4, 3, 1769, "d", "Gerhard Tersteegen stirbt – Liederdichter („Gott ist gegenwärtig“)", "Gerhard Tersteegen dies – hymn writer"),
            (4, 3, 1897, "d", "Johannes Brahms stirbt – Komponist („Ein deutsches Requiem“)", "Johannes Brahms dies – composer (“A German Requiem”)"),
            (4, 4, 1929, "d", "Carl Benz stirbt – Erfinder des Automobils", "Carl Benz dies – inventor of the automobile"),
            (4, 4, 1968, "d", "Martin Luther King wird ermordet", "Martin Luther King Jr. is assassinated"),
            (4, 6, 1528, "d", "Albrecht Dürer stirbt – Maler der „Betenden Hände“", "Albrecht Dürer dies – painter of the “Praying Hands”"),
            (4, 7, 1881, "d", "Johann Hinrich Wichern stirbt, Erfinder des Adventskranzes", "Johann Hinrich Wichern, inventor of the Advent wreath, dies"),
            (4, 8, 1835, "d", "Wilhelm von Humboldt stirbt – Gelehrter und Bildungsreformer", "Wilhelm von Humboldt dies – scholar and education reformer"),
            (4, 9, 1945, "d", "Dietrich Bonhoeffer wird hingerichtet", "Dietrich Bonhoeffer is executed"),
            (4, 14, 1759, "d", "Georg Friedrich Händel stirbt", "George Frideric Handel dies"),
            (4, 14, 1935, "d", "Emmy Noether stirbt – Mathematikerin", "Emmy Noether dies – mathematician"),
            (4, 15, 1892, "b", "Corrie ten Boom wird geboren, rettete Juden im Zweiten Weltkrieg", "Corrie ten Boom, who hid Jews in World War II, is born"),
            (4, 15, 1983, "d", "Corrie ten Boom stirbt – rettete Juden im Zweiten Weltkrieg", "Corrie ten Boom dies – hid Jews in World War II"),
            (4, 18, 1521, "e", "Luther vor dem Reichstag in Worms: „Hier stehe ich“", "Luther before the Diet of Worms: \"Here I stand\""),
            (4, 18, 1873, "d", "Justus von Liebig stirbt – Chemiker, Vater des Düngers", "Justus von Liebig dies – chemist, father of fertilizer"),
            (4, 18, 1955, "d", "Albert Einstein stirbt – Physiker, Relativitätstheorie", "Albert Einstein dies – physicist, theory of relativity"),
            (4, 19, 1560, "d", "Philipp Melanchthon stirbt", "Philip Melanchthon dies"),
            (4, 19, 1967, "d", "Konrad Adenauer stirbt – erster deutscher Bundeskanzler", "Konrad Adenauer dies – first chancellor of West Germany"),
            (4, 21, 1109, "d", "Anselm von Canterbury stirbt – Theologe", "Anselm of Canterbury dies – theologian"),
            (4, 21, 1808, "b", "Johann Hinrich Wichern wird geboren, Gründer der Inneren Mission", "Johann Hinrich Wichern, founder of the Inner Mission, is born"),
            (4, 22, 1945, "d", "Käthe Kollwitz stirbt – Künstlerin", "Käthe Kollwitz dies – artist"),
            (5, 3, 1728, "e", "Zinzendorf gibt in Herrnhut die erste Losung aus", "Zinzendorf issues the first Moravian daily watchword in Herrnhut"),
            (5, 4, 1521, "e", "Luther wird zum Schutz auf die Wartburg gebracht", "Luther is taken to the Wartburg for his protection"),
            (5, 4, 1938, "d", "Carl von Ossietzky stirbt – Friedensnobelpreisträger", "Carl von Ossietzky dies – Nobel Peace Prize laureate"),
            (5, 5, 1977, "d", "Ludwig Erhard stirbt – Kanzler, Vater des „Wirtschaftswunders“", "Ludwig Erhard dies – chancellor, father of the “economic miracle”"),
            (5, 6, 1859, "d", "Alexander von Humboldt stirbt – Naturforscher und Entdecker", "Alexander von Humboldt dies – naturalist and explorer"),
            (5, 7, 1840, "d", "Caspar David Friedrich stirbt – Maler der Romantik", "Caspar David Friedrich dies – Romantic painter"),
            (5, 9, 1760, "d", "Nikolaus Ludwig von Zinzendorf stirbt", "Nicolaus Ludwig von Zinzendorf dies"),
            (5, 9, 1805, "d", "Friedrich Schiller stirbt – Dichter der „Ode an die Freude“", "Friedrich Schiller dies – poet of the “Ode to Joy”"),
            (5, 9, 1909, "d", "Margarete Steiff stirbt – Unternehmerin, Mutter des Teddybären", "Margarete Steiff dies – entrepreneur, mother of the teddy bear"),
            (5, 20, 325, "e", "Das Konzil von Nicäa beginnt", "The Council of Nicaea opens"),
            (5, 20, 1896, "d", "Clara Schumann stirbt – Pianistin und Komponistin", "Clara Schumann dies – pianist and composer"),
            (5, 21, 1686, "d", "Otto von Guericke stirbt – Erfinder der Vakuumpumpe", "Otto von Guericke dies – inventor of the vacuum pump"),
            (5, 24, 1543, "d", "Nikolaus Kopernikus stirbt – Astronom: Die Erde kreist um die Sonne", "Nicolaus Copernicus dies – astronomer: the earth orbits the sun"),
            (5, 24, 1738, "e", "John Wesley spürt sein Herz „seltsam erwärmt“", "John Wesley feels his heart \"strangely warmed\""),
            (5, 26, 1700, "b", "Nikolaus Ludwig von Zinzendorf wird geboren", "Nicolaus Ludwig von Zinzendorf is born"),
            (5, 27, 1564, "d", "Johannes Calvin stirbt in Genf", "John Calvin dies in Geneva"),
            (5, 27, 1676, "d", "Paul Gerhardt stirbt", "Paul Gerhardt dies"),
            (5, 27, 1910, "d", "Robert Koch stirbt – Arzt, Entdecker des Tuberkulose-Erregers", "Robert Koch dies – physician who discovered the tuberculosis bacterium"),
            (5, 30, 1431, "d", "Jeanne d’Arc stirbt – Glaubensheldin aus Frankreich", "Joan of Arc dies – French heroine of faith"),
            (5, 31, 1680, "d", "Joachim Neander stirbt – Dichter von „Lobe den Herren“", "Joachim Neander dies – author of “Praise to the Lord, the Almighty”"),
            (5, 31, 1934, "e", "Die Barmer Theologische Erklärung wird beschlossen", "The Barmen Theological Declaration is adopted"),
            (6, 3, 1905, "d", "Hudson Taylor stirbt – Missionar in China", "Hudson Taylor dies – missionary to China"),
            (6, 5, 754, "d", "Bonifatius stirbt – Apostel der Deutschen", "Boniface dies – apostle of the Germans"),
            (6, 7, 1826, "d", "Joseph von Fraunhofer stirbt – Physiker und Optiker", "Joseph von Fraunhofer dies – physicist and optician"),
            (6, 8, 1727, "d", "August Hermann Francke stirbt – Gründer der Franckeschen Stiftungen in Halle", "August Hermann Francke dies – founder of the Francke Foundations in Halle"),
            (6, 10, 1190, "d", "Friedrich Barbarossa stirbt – Kaiser", "Frederick Barbarossa dies – emperor"),
            (6, 13, 1525, "e", "Martin Luther heiratet Katharina von Bora", "Martin Luther marries Katharina von Bora"),
            (6, 16, 1977, "d", "Wernher von Braun stirbt – Raketenbauer der Mondlandung", "Wernher von Braun dies – rocket engineer of the moon landing"),
            (6, 16, 2017, "d", "Helmut Kohl stirbt – Kanzler der deutschen Einheit", "Helmut Kohl dies – chancellor of German reunification"),
            (6, 21, 1852, "d", "Friedrich Fröbel stirbt – Erfinder des Kindergartens", "Friedrich Fröbel dies – inventor of the kindergarten"),
            (6, 25, 1530, "e", "Das Augsburger Bekenntnis wird verlesen", "The Augsburg Confession is presented"),
            (6, 28, 1703, "b", "John Wesley wird geboren", "John Wesley is born"),
            (6, 29, 1950, "d", "Melitta Bentz stirbt – Erfinderin des Kaffeefilters", "Melitta Bentz dies – inventor of the coffee filter"),
            (7, 6, 1415, "d", "Jan Hus wird in Konstanz verbrannt", "Jan Hus is burned at Constance"),
            (7, 6, 1854, "d", "Georg Simon Ohm stirbt – Physiker, Ohmsches Gesetz", "Georg Simon Ohm dies – physicist, Ohm’s law"),
            (7, 10, 1509, "b", "Johannes Calvin wird geboren", "John Calvin is born"),
            (7, 16, 1985, "d", "Heinrich Böll stirbt – Schriftsteller und Nobelpreisträger", "Heinrich Böll dies – writer and Nobel laureate"),
            (7, 18, 1939, "d", "Paul Schneider stirbt – „Prediger von Buchenwald“", "Paul Schneider dies – “preacher of Buchenwald”"),
            (7, 19, 1810, "d", "Königin Luise stirbt – Königin von Preußen", "Queen Louise of Prussia dies – queen of Prussia"),
            (7, 20, 1866, "d", "Bernhard Riemann stirbt – Mathematiker", "Bernhard Riemann dies – mathematician"),
            (7, 21, 1944, "d", "Claus Schenk Graf von Stauffenberg stirbt – Widerstandskämpfer, hingerichtet", "Claus Schenk Graf von Stauffenberg dies – resistance fighter, executed"),
            (7, 28, 1750, "d", "Johann Sebastian Bach stirbt", "Johann Sebastian Bach dies"),
            (7, 28, 1968, "d", "Otto Hahn stirbt – Entdecker der Kernspaltung", "Otto Hahn dies – discoverer of nuclear fission"),
            (7, 29, 1856, "d", "Robert Schumann stirbt – Komponist", "Robert Schumann dies – composer"),
            (7, 29, 1974, "d", "Erich Kästner stirbt – Autor von „Emil und die Detektive“", "Erich Kästner dies – author of “Emil and the Detectives”"),
            (7, 30, 1898, "d", "Otto von Bismarck stirbt – erster Reichskanzler", "Otto von Bismarck dies – first German chancellor"),
            (7, 31, 1556, "d", "Ignatius von Loyola stirbt – Gründer der Jesuiten", "Ignatius of Loyola dies – founder of the Jesuits"),
            (8, 9, 1942, "d", "Edith Stein stirbt – Philosophin und Ordensfrau, in Auschwitz ermordet", "Edith Stein dies – philosopher and nun, murdered at Auschwitz"),
            (8, 9, 1962, "d", "Hermann Hesse stirbt – Schriftsteller und Nobelpreisträger", "Hermann Hesse dies – writer and Nobel laureate"),
            (8, 10, 1896, "d", "Otto Lilienthal stirbt – erster Mensch, der sicher segelflog", "Otto Lilienthal dies – first person to make repeated glider flights"),
            (8, 11, 1253, "d", "Klara von Assisi stirbt – Gründerin der Klarissen", "Clare of Assisi dies – founder of the Poor Clares"),
            (8, 12, 1955, "d", "Thomas Mann stirbt – Schriftsteller und Nobelpreisträger", "Thomas Mann dies – writer and Nobel laureate"),
            (8, 13, 1727, "e", "Erweckung der Herrnhuter Brüdergemeine beim Abendmahl", "Revival of the Moravian Church at a communion service"),
            (8, 14, 1941, "d", "Maximilian Kolbe stirbt – gab in Auschwitz sein Leben für einen Familienvater", "Maximilian Kolbe dies – gave his life for a father at Auschwitz"),
            (8, 15, 1740, "b", "Matthias Claudius wird geboren („Der Mond ist aufgegangen“)", "Matthias Claudius, German poet and hymn writer, is born"),
            (8, 17, 1786, "d", "Friedrich der Große stirbt – König von Preußen", "Frederick the Great dies – king of Prussia"),
            (8, 19, 1662, "d", "Blaise Pascal stirbt – Mathematiker und Christ", "Blaise Pascal dies – mathematician and Christian thinker"),
            (8, 20, 1153, "d", "Bernhard von Clairvaux stirbt – Mönch und Prediger", "Bernard of Clairvaux dies – monk and preacher"),
            (8, 22, 2011, "d", "Loriot stirbt – Humorist", "Loriot dies – humorist"),
            (8, 26, 1910, "b", "Mutter Teresa wird geboren", "Mother Teresa is born"),
            (8, 28, 430, "d", "Augustinus stirbt, Kirchenvater", "Augustine of Hippo, Church Father, dies"),
            (8, 28, 1995, "d", "Michael Ende stirbt – Autor von „Die unendliche Geschichte“", "Michael Ende dies – author of “The Neverending Story”"),
            (9, 4, 1965, "d", "Albert Schweitzer stirbt in Lambaréné", "Albert Schweitzer dies in Lambaréné"),
            (9, 5, 1997, "d", "Mutter Teresa stirbt in Kalkutta", "Mother Teresa dies in Calcutta"),
            (9, 8, 1894, "d", "Hermann von Helmholtz stirbt – Arzt und Physiker", "Hermann von Helmholtz dies – physician and physicist"),
            (9, 17, 1179, "d", "Hildegard von Bingen stirbt", "Hildegard of Bingen dies"),
            (9, 20, 1863, "d", "Jacob Grimm stirbt – Sammler der Grimmschen Märchen", "Jacob Grimm dies – collector of Grimm’s fairy tales"),
            (9, 20, 1898, "d", "Theodor Fontane stirbt – Schriftsteller („Effi Briest“)", "Theodor Fontane dies – writer (“Effi Briest”)"),
            (9, 21, 1522, "e", "Luthers deutsches Neues Testament erscheint („Septembertestament“)", "Luther's German New Testament appears (\"September Testament\")"),
            (9, 25, 1555, "e", "Augsburger Religionsfrieden", "The Peace of Augsburg"),
            (9, 26, 1902, "d", "Levi Strauss stirbt – Erfinder der Jeans aus Buttenheim", "Levi Strauss dies – inventor of jeans, born in Bavaria"),
            (9, 29, 1913, "d", "Rudolf Diesel stirbt – Erfinder des Dieselmotors", "Rudolf Diesel dies – inventor of the diesel engine"),
            (9, 30, 420, "d", "Hieronymus stirbt – übersetzte die Bibel ins Lateinische", "Jerome dies – translated the Bible into Latin"),
            (10, 3, 1226, "d", "Franz von Assisi stirbt", "Francis of Assisi dies"),
            (10, 4, 1864, "d", "Theodor Fliedner stirbt – Gründer der Diakonie in Kaiserswerth", "Theodor Fliedner dies – founder of the Kaiserswerth deaconesses"),
            (10, 4, 1947, "d", "Max Planck stirbt – Physiker, Begründer der Quantentheorie", "Max Planck dies – physicist, founder of quantum theory"),
            (10, 6, 1536, "d", "William Tyndale stirbt, Übersetzer der englischen Bibel", "William Tyndale, translator of the English Bible, dies"),
            (10, 8, 1992, "d", "Willy Brandt stirbt – Kanzler und Friedensnobelpreisträger", "Willy Brandt dies – chancellor and Nobel Peace laureate"),
            (10, 11, 1531, "d", "Huldrych Zwingli fällt bei Kappel", "Huldrych Zwingli dies at Kappel"),
            (10, 16, 1553, "d", "Lucas Cranach der Ältere stirbt – Maler der Reformation", "Lucas Cranach the Elder dies – painter of the Reformation"),
            (10, 27, 1968, "d", "Lise Meitner stirbt – Physikerin der Kernspaltung", "Lise Meitner dies – physicist of nuclear fission"),
            (10, 30, 1910, "d", "Henry Dunant stirbt – Gründer des Roten Kreuzes", "Henry Dunant dies – founder of the Red Cross"),
            (11, 4, 1847, "d", "Felix Mendelssohn Bartholdy stirbt – Komponist des „Elias“", "Felix Mendelssohn Bartholdy dies – composer of “Elijah”"),
            (11, 10, 1483, "b", "Martin Luther wird in Eisleben geboren", "Martin Luther is born in Eisleben"),
            (11, 10, 2015, "d", "Helmut Schmidt stirbt – Bundeskanzler", "Helmut Schmidt dies – German chancellor"),
            (11, 13, 354, "b", "Augustinus wird geboren", "Augustine of Hippo is born"),
            (11, 14, 1716, "d", "Gottfried Wilhelm Leibniz stirbt – Universalgelehrter, Vater des Binärcodes", "Gottfried Wilhelm Leibniz dies – polymath, father of the binary code"),
            (11, 14, 1831, "d", "Georg Wilhelm Friedrich Hegel stirbt – Philosoph", "Georg Wilhelm Friedrich Hegel dies – philosopher"),
            (11, 15, 1280, "d", "Albertus Magnus stirbt – Gelehrter und Bischof", "Albertus Magnus dies – scholar and bishop"),
            (11, 15, 1630, "d", "Johannes Kepler stirbt – Astronom, Gesetze der Planetenbahnen", "Johannes Kepler dies – astronomer, laws of planetary motion"),
            (11, 17, 1231, "d", "Elisabeth von Thüringen stirbt, Helferin der Armen", "Elisabeth of Hungary, helper of the poor, dies"),
            (11, 22, 1963, "d", "C. S. Lewis stirbt, Autor von „Narnia“", "C. S. Lewis, author of Narnia, dies"),
            (11, 24, 1572, "d", "John Knox stirbt – Reformator Schottlands", "John Knox dies – reformer of Scotland"),
            (11, 29, 1898, "b", "C. S. Lewis wird geboren", "C. S. Lewis is born"),
            (12, 3, 1888, "d", "Carl Zeiss stirbt – Optiker und Unternehmer aus Jena", "Carl Zeiss dies – optician and entrepreneur from Jena"),
            (12, 4, 1865, "d", "Adolph Kolping stirbt – Priester, Vater der Gesellen", "Adolph Kolping dies – priest, father of the journeymen"),
            (12, 5, 1791, "d", "Wolfgang Amadeus Mozart stirbt – Komponist", "Wolfgang Amadeus Mozart dies – composer"),
            (12, 6, 1892, "d", "Werner von Siemens stirbt – Erfinder und Unternehmer", "Werner von Siemens dies – inventor and entrepreneur"),
            (12, 10, 1851, "d", "Karl Drais stirbt – Erfinder des Laufrads, Vorläufer des Fahrrads", "Karl Drais dies – inventor of the forerunner of the bicycle"),
            (12, 10, 1968, "d", "Karl Barth stirbt – Theologe", "Karl Barth dies – theologian"),
            (12, 11, 1942, "d", "Jochen Klepper stirbt", "Jochen Klepper dies"),
            (12, 12, 1963, "d", "Theodor Heuss stirbt – erster Bundespräsident", "Theodor Heuss dies – first president of West Germany"),
            (12, 16, 1859, "d", "Wilhelm Grimm stirbt – Sammler der Grimmschen Märchen", "Wilhelm Grimm dies – collector of Grimm’s fairy tales"),
            (12, 18, 1803, "d", "Johann Gottfried Herder stirbt – Dichter und Theologe", "Johann Gottfried Herder dies – poet and theologian"),
            (12, 18, 1995, "d", "Konrad Zuse stirbt – Erfinder des ersten Computers", "Konrad Zuse dies – inventor of the first working computer"),
            (12, 20, 1552, "d", "Katharina von Bora stirbt in Torgau", "Katharina von Bora dies in Torgau"),
            (12, 26, 1890, "d", "Heinrich Schliemann stirbt – Entdecker von Troja", "Heinrich Schliemann dies – discoverer of Troy"),
            (12, 29, 1926, "d", "Rainer Maria Rilke stirbt – Dichter", "Rainer Maria Rilke dies – poet"),
            (12, 29, 1929, "d", "Wilhelm Maybach stirbt – Autokonstrukteur", "Wilhelm Maybach dies – car designer"),
            (12, 31, 1384, "d", "John Wyclif stirbt – übersetzte die Bibel ins Englische", "John Wycliffe dies – translated the Bible into English"),
            (12, 31, 2022, "d", "Papst Benedikt XVI. stirbt – Joseph Ratzinger, Papst aus Bayern", "Pope Benedict XVI dies – Joseph Ratzinger, pope from Bavaria"),
        ]
        for h in history { hist(h.0, h.1, h.2, h.4, h.5, h.3 == "b" ? .birth : h.3 == "d" ? .death : .event) }

        return list.sorted { $0.date < $1.date }
    }

    static func events(on date: Date) -> [ChurchEvent] {
        let p = cal.dateComponents([.year, .month, .day], from: date)
        let y = p.year ?? 2000, key = (p.month ?? 1) * 100 + (p.day ?? 1)
        lock.lock(); defer { lock.unlock() }
        if let d = days[y] { return d[key] ?? [] }
        // Feste zuerst, dann Gedenktage, dann Kirchengeschichte
        func rank(_ k: EventKind) -> Int {
            switch k { case .fest: return 0; case .antiphon: return 1; case .gedenk: return 2; case .history: return 3 }
        }
        let c = cal
        let table = Dictionary(grouping: cached(y)) { e -> Int in
            let q = c.dateComponents([.month, .day], from: e.date)
            return (q.month ?? 1) * 100 + (q.day ?? 1)
        }.mapValues { l in l.sorted { rank($0.kind) < rank($1.kind) } }
        days[y] = table
        return table[key] ?? []
    }

    static func upcoming(after date: Date, count: Int = 4) -> [ChurchEvent] {
        let y = cal.component(.year, from: date)
        let start = cal.startOfDay(for: add(date, 1))
        return (events(year: y) + events(year: y + 1))
            .filter { $0.date >= start && $0.kind != .antiphon }
            .prefix(count).map { $0 }
    }

    static func season(for date: Date) -> Season {
        let y = cal.component(.year, from: date)
        let d = cal.startOfDay(for: date)
        let e = cal.startOfDay(for: easter(year: y))
        let a1 = cal.startOfDay(for: add(advent4(year: y), -21))
        let ash = add(e, -46), pent = add(e, 49), trin = add(e, 56)
        let dec24 = cal.startOfDay(for: day(y, 12, 24))
        let jan6 = cal.startOfDay(for: day(y, 1, 6))
        if d >= dec24 || d <= jan6 {
            return Season(name_de: "Weihnachtszeit", name_en: "Christmastide",
                          info_de: "Gott ist Mensch geworden.", info_en: "God has become human.", color: .white)
        }
        if d >= a1 {
            return Season(name_de: "Advent", name_en: "Advent",
                          info_de: "Zeit der Erwartung.", info_en: "A season of waiting.", color: .violet)
        }
        if d >= ash && d < e {
            return Season(name_de: "Passionszeit", name_en: "Lent",
                          info_de: "Auf dem Weg zum Kreuz.", info_en: "On the way to the cross.", color: .violet)
        }
        if d >= e && d < pent {
            return Season(name_de: "Osterzeit", name_en: "Eastertide",
                          info_de: "Christus lebt.", info_en: "Christ is alive.", color: .white)
        }
        if d >= pent && d < trin {
            return Season(name_de: "Pfingstzeit", name_en: "Pentecost",
                          info_de: "Gottes Geist bewegt.", info_en: "God's Spirit moves.", color: .red)
        }
        if d < ash {
            return Season(name_de: "Epiphaniaszeit", name_en: "Epiphany season",
                          info_de: "Christus, das Licht für alle.", info_en: "Christ, the light for all.", color: .green)
        }
        return Season(name_de: "Trinitatiszeit", name_en: "Trinity season",
                      info_de: "Zeit zum Wachsen im Glauben.", info_en: "A time to grow in faith.", color: .green)
    }
}

// MARK: - Für Widgets: woran wir heute denken und was als Nächstes kommt

extension ChurchEvent {
    private static let whys: [String: (String, String)] = [
        "Heiligabend": ("Wir denken an die Geburt Jesu.", "We remember the birth of Jesus."),
        "Christfest": ("Weihnachten: Gott wird Mensch – Jesus ist geboren.", "Christmas: God becomes man – Jesus is born."),
        "Stephanus": ("Wir denken an Stephanus, den ersten Märtyrer.", "We remember Stephen, the first martyr."),
        "Karfreitag": ("Wir denken daran, dass Jesus am Kreuz für uns starb.", "We remember that Jesus died for us on the cross."),
        "Ostersonntag": ("Christus ist auferstanden – das Grab ist leer!", "Christ is risen – the tomb is empty!")
    ]
    /// Ein kurzer Satz: woran wir an diesem Tag denken
    func why(_ en: Bool) -> String {
        if let w = Self.whys[title_de] { return en ? w.1 : w.0 }
        if kind == .antiphon { return en ? "Ancient Advent call: the church calls Christ by one of his names." : "Alter Adventsruf: Die Kirche ruft Christus bei einem seiner Namen." }
        return info(en)
    }
}

/// Der Tag im Kirchenjahr, fertig für Widgets
struct ChurchDay {
    let title: String
    let why: String
    let isEvent: Bool
    /// Die nächsten Feste: „Morgen“, „Übermorgen“ oder Datum, Name, Bedeutung
    let next: [(when: String, title: String, why: String)]

    init(_ date: Date, en: Bool) {
        let cal = Calendar.current, start = cal.startOfDay(for: date), y = cal.component(.year, from: date)
        let all = (ChurchCalendar.events(year: y) + ChurchCalendar.events(year: y + 1)).filter { $0.kind != .history }
        if let e = ChurchCalendar.events(on: date).first(where: { $0.kind != .history }) {
            title = e.title(en); why = e.why(en); isEvent = true
        } else {
            let s = ChurchCalendar.season(for: date)
            title = s.name(en); why = s.info(en); isEvent = false
        }
        var seen = Set<Date>()
        let f = DateFormatter(); f.locale = Locale(identifier: en ? "en_US" : "de_DE"); f.dateFormat = en ? "MMM d" : "d.M."
        next = all.map { ($0, cal.startOfDay(for: $0.date)) }.filter { $0.1 > start }.sorted { $0.1 < $1.1 }.filter { seen.insert($0.1).inserted }.prefix(6).map { e, d in
            let n = cal.dateComponents([.day], from: start, to: d).day ?? 0
            let w = n == 1 ? (en ? "Tomorrow" : "Morgen") : n == 2 ? (en ? "In 2 days" : "Übermorgen") : f.string(from: d)
            return (w, e.title(en), e.why(en))
        }
    }
}

extension Date {
    /// Kalenderwoche nach ISO 8601 (Montag bis Sonntag, wie in Deutschland üblich)
    var isoWeek: Int { Calendar(identifier: .iso8601).component(.weekOfYear, from: self) }
}
