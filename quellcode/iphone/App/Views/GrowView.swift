import SwiftUI

struct GrowTask: Identifiable, Hashable {
    let id: Int
    let kind: String          // read:B:C · pray:kategorie · write · journal · still:N · verse · act
    let title_de: String
    let title_en: String
    let sub_de: String
    let sub_en: String
    var detail_de: String = ""
    var detail_en: String = ""
    func title(_ en: Bool) -> String { en ? title_en : title_de }
    func sub(_ en: Bool) -> String { en ? sub_en : sub_de }
    func detail(_ en: Bool) -> String { en ? detail_en : detail_de }

    var type: String { String(kind.split(separator: ":").first ?? "act") }
    var parts: [Int] { kind.split(separator: ":").dropFirst().compactMap { Int($0) } }
    var group: Int {
        switch type {
        case "read": return 0
        case "act": return 2
        default: return 1
        }
    }
    var icon: String {
        switch type {
        case "read": return "book"
        case "pray": return "hands.and.sparkles"
        case "write": return "pencil.line"
        case "journal": return "heart.text.square"
        case "still": return "leaf"
        case "verse": return "text.quote"
        default: return "heart"
        }
    }
}

enum GrowTasks {
    static let xpPerTask = 15

    static let pool: [GrowTask] = [
        GrowTask(id: 1, kind: "read:1:1", title_de: "Lies: Die Schöpfung", title_en: "Read: The creation", sub_de: "1. Mose 1", sub_en: "1. Mose 1", detail_de: "", detail_en: ""),
        GrowTask(id: 2, kind: "read:1:3", title_de: "Lies: Der Sündenfall", title_en: "Read: The fall", sub_de: "1. Mose 3", sub_en: "1. Mose 3", detail_de: "", detail_en: ""),
        GrowTask(id: 3, kind: "read:1:6", title_de: "Lies: Noah baut die Arche", title_en: "Read: Noah builds the ark", sub_de: "1. Mose 6", sub_en: "1. Mose 6", detail_de: "", detail_en: ""),
        GrowTask(id: 4, kind: "read:1:12", title_de: "Lies: Gott ruft Abraham", title_en: "Read: God calls Abraham", sub_de: "1. Mose 12", sub_en: "1. Mose 12", detail_de: "", detail_en: ""),
        GrowTask(id: 5, kind: "read:1:22", title_de: "Lies: Abraham und Isaak", title_en: "Read: Abraham and Isaac", sub_de: "1. Mose 22", sub_en: "1. Mose 22", detail_de: "", detail_en: ""),
        GrowTask(id: 6, kind: "read:1:28", title_de: "Lies: Jakobs Traum von der Leiter", title_en: "Read: Jacob's dream", sub_de: "1. Mose 28", sub_en: "1. Mose 28", detail_de: "", detail_en: ""),
        GrowTask(id: 7, kind: "read:1:37", title_de: "Lies: Josef und seine Brüder", title_en: "Read: Joseph and his brothers", sub_de: "1. Mose 37", sub_en: "1. Mose 37", detail_de: "", detail_en: ""),
        GrowTask(id: 8, kind: "read:1:45", title_de: "Lies: Josef gibt sich zu erkennen", title_en: "Read: Joseph reveals himself", sub_de: "1. Mose 45", sub_en: "1. Mose 45", detail_de: "", detail_en: ""),
        GrowTask(id: 9, kind: "read:2:3", title_de: "Lies: Der brennende Dornbusch", title_en: "Read: The burning bush", sub_de: "2. Mose 3", sub_en: "2. Mose 3", detail_de: "", detail_en: ""),
        GrowTask(id: 10, kind: "read:2:14", title_de: "Lies: Durchs Rote Meer", title_en: "Read: Through the Red Sea", sub_de: "2. Mose 14", sub_en: "2. Mose 14", detail_de: "", detail_en: ""),
        GrowTask(id: 11, kind: "read:2:20", title_de: "Lies: Die Zehn Gebote", title_en: "Read: The Ten Commandments", sub_de: "2. Mose 20", sub_en: "2. Mose 20", detail_de: "", detail_en: ""),
        GrowTask(id: 12, kind: "read:6:1", title_de: "Lies: Sei mutig und stark", title_en: "Read: Be strong and courageous", sub_de: "Josua 1", sub_en: "Josua 1", detail_de: "", detail_en: ""),
        GrowTask(id: 13, kind: "read:6:6", title_de: "Lies: Die Mauern von Jericho", title_en: "Read: The walls of Jericho", sub_de: "Josua 6", sub_en: "Josua 6", detail_de: "", detail_en: ""),
        GrowTask(id: 14, kind: "read:7:7", title_de: "Lies: Gideon und die 300", title_en: "Read: Gideon and the 300", sub_de: "Richter 7", sub_en: "Richter 7", detail_de: "", detail_en: ""),
        GrowTask(id: 15, kind: "read:8:1", title_de: "Lies: Rut bleibt treu", title_en: "Read: Ruth stays faithful", sub_de: "Rut 1", sub_en: "Rut 1", detail_de: "", detail_en: ""),
        GrowTask(id: 16, kind: "read:9:3", title_de: "Lies: Gott ruft den jungen Samuel", title_en: "Read: God calls young Samuel", sub_de: "1. Samuel 3", sub_en: "1. Samuel 3", detail_de: "", detail_en: ""),
        GrowTask(id: 17, kind: "read:9:17", title_de: "Lies: David und Goliat", title_en: "Read: David and Goliath", sub_de: "1. Samuel 17", sub_en: "1. Samuel 17", detail_de: "", detail_en: ""),
        GrowTask(id: 18, kind: "read:11:18", title_de: "Lies: Elia auf dem Karmel", title_en: "Read: Elijah on Carmel", sub_de: "1. Könige 18", sub_en: "1. Könige 18", detail_de: "", detail_en: ""),
        GrowTask(id: 19, kind: "read:11:19", title_de: "Lies: Gott im leisen Säuseln", title_en: "Read: God in the still small voice", sub_de: "1. Könige 19", sub_en: "1. Könige 19", detail_de: "", detail_en: ""),
        GrowTask(id: 20, kind: "read:18:1", title_de: "Lies: Hiobs Prüfung", title_en: "Read: Job's trial", sub_de: "Hiob 1", sub_en: "Hiob 1", detail_de: "", detail_en: ""),
        GrowTask(id: 21, kind: "read:19:1", title_de: "Lies: Psalm 1 – Wohl dem", title_en: "Read: Psalm 1", sub_de: "Psalm 1", sub_en: "Psalm 1", detail_de: "", detail_en: ""),
        GrowTask(id: 22, kind: "read:19:8", title_de: "Lies: Psalm 8 – Wie herrlich", title_en: "Read: Psalm 8", sub_de: "Psalm 8", sub_en: "Psalm 8", detail_de: "", detail_en: ""),
        GrowTask(id: 23, kind: "read:19:23", title_de: "Lies: Psalm 23 – Der gute Hirte", title_en: "Read: Psalm 23", sub_de: "Psalm 23", sub_en: "Psalm 23", detail_de: "", detail_en: ""),
        GrowTask(id: 24, kind: "read:19:27", title_de: "Lies: Psalm 27 – Mein Licht", title_en: "Read: Psalm 27", sub_de: "Psalm 27", sub_en: "Psalm 27", detail_de: "", detail_en: ""),
        GrowTask(id: 25, kind: "read:19:46", title_de: "Lies: Psalm 46 – Feste Burg", title_en: "Read: Psalm 46", sub_de: "Psalm 46", sub_en: "Psalm 46", detail_de: "", detail_en: ""),
        GrowTask(id: 26, kind: "read:19:51", title_de: "Lies: Psalm 51 – Neues Herz", title_en: "Read: Psalm 51", sub_de: "Psalm 51", sub_en: "Psalm 51", detail_de: "", detail_en: ""),
        GrowTask(id: 27, kind: "read:19:91", title_de: "Lies: Psalm 91 – Unter dem Schirm", title_en: "Read: Psalm 91", sub_de: "Psalm 91", sub_en: "Psalm 91", detail_de: "", detail_en: ""),
        GrowTask(id: 28, kind: "read:19:103", title_de: "Lies: Psalm 103 – Lobe den Herrn", title_en: "Read: Psalm 103", sub_de: "Psalm 103", sub_en: "Psalm 103", detail_de: "", detail_en: ""),
        GrowTask(id: 29, kind: "read:19:121", title_de: "Lies: Psalm 121 – Meine Hilfe", title_en: "Read: Psalm 121", sub_de: "Psalm 121", sub_en: "Psalm 121", detail_de: "", detail_en: ""),
        GrowTask(id: 30, kind: "read:19:139", title_de: "Lies: Psalm 139 – Du kennst mich", title_en: "Read: Psalm 139", sub_de: "Psalm 139", sub_en: "Psalm 139", detail_de: "", detail_en: ""),
        GrowTask(id: 31, kind: "read:19:150", title_de: "Lies: Psalm 150 – Lobt Gott", title_en: "Read: Psalm 150", sub_de: "Psalm 150", sub_en: "Psalm 150", detail_de: "", detail_en: ""),
        GrowTask(id: 32, kind: "read:20:3", title_de: "Lies: Vertraue dem Herrn", title_en: "Read: Trust in the Lord", sub_de: "Sprüche 3", sub_en: "Sprüche 3", detail_de: "", detail_en: ""),
        GrowTask(id: 33, kind: "read:21:3", title_de: "Lies: Alles hat seine Zeit", title_en: "Read: A time for everything", sub_de: "Prediger 3", sub_en: "Prediger 3", detail_de: "", detail_en: ""),
        GrowTask(id: 34, kind: "read:23:9", title_de: "Lies: Uns ist ein Kind geboren", title_en: "Read: Unto us a child is born", sub_de: "Jesaja 9", sub_en: "Jesaja 9", detail_de: "", detail_en: ""),
        GrowTask(id: 35, kind: "read:23:40", title_de: "Lies: Neue Kraft wie Adler", title_en: "Read: Wings like eagles", sub_de: "Jesaja 40", sub_en: "Jesaja 40", detail_de: "", detail_en: ""),
        GrowTask(id: 36, kind: "read:23:53", title_de: "Lies: Der leidende Knecht", title_en: "Read: The suffering servant", sub_de: "Jesaja 53", sub_en: "Jesaja 53", detail_de: "", detail_en: ""),
        GrowTask(id: 37, kind: "read:24:29", title_de: "Lies: Gedanken des Friedens", title_en: "Read: Plans for peace", sub_de: "Jeremia 29", sub_en: "Jeremia 29", detail_de: "", detail_en: ""),
        GrowTask(id: 38, kind: "read:27:3", title_de: "Lies: Im Feuerofen", title_en: "Read: In the fiery furnace", sub_de: "Daniel 3", sub_en: "Daniel 3", detail_de: "", detail_en: ""),
        GrowTask(id: 39, kind: "read:27:6", title_de: "Lies: Daniel in der Löwengrube", title_en: "Read: Daniel in the lions' den", sub_de: "Daniel 6", sub_en: "Daniel 6", detail_de: "", detail_en: ""),
        GrowTask(id: 40, kind: "read:32:1", title_de: "Lies: Jona läuft weg", title_en: "Read: Jonah runs away", sub_de: "Jona 1", sub_en: "Jona 1", detail_de: "", detail_en: ""),
        GrowTask(id: 41, kind: "read:32:2", title_de: "Lies: Jona im Fisch", title_en: "Read: Jonah in the fish", sub_de: "Jona 2", sub_en: "Jona 2", detail_de: "", detail_en: ""),
        GrowTask(id: 42, kind: "read:40:1", title_de: "Lies: Die Geburt Jesu", title_en: "Read: The birth of Jesus", sub_de: "Matthäus 1", sub_en: "Matthäus 1", detail_de: "", detail_en: ""),
        GrowTask(id: 43, kind: "read:40:2", title_de: "Lies: Die Weisen aus dem Morgenland", title_en: "Read: The wise men", sub_de: "Matthäus 2", sub_en: "Matthäus 2", detail_de: "", detail_en: ""),
        GrowTask(id: 44, kind: "read:40:4", title_de: "Lies: Jesus wird versucht", title_en: "Read: Jesus is tempted", sub_de: "Matthäus 4", sub_en: "Matthäus 4", detail_de: "", detail_en: ""),
        GrowTask(id: 45, kind: "read:40:5", title_de: "Lies: Die Bergpredigt", title_en: "Read: The Sermon on the Mount", sub_de: "Matthäus 5", sub_en: "Matthäus 5", detail_de: "", detail_en: ""),
        GrowTask(id: 46, kind: "read:40:6", title_de: "Lies: Das Vaterunser", title_en: "Read: The Lord's Prayer", sub_de: "Matthäus 6", sub_en: "Matthäus 6", detail_de: "", detail_en: ""),
        GrowTask(id: 47, kind: "read:40:7", title_de: "Lies: Haus auf dem Felsen", title_en: "Read: House on the rock", sub_de: "Matthäus 7", sub_en: "Matthäus 7", detail_de: "", detail_en: ""),
        GrowTask(id: 48, kind: "read:40:14", title_de: "Lies: Jesus geht auf dem Wasser", title_en: "Read: Jesus walks on water", sub_de: "Matthäus 14", sub_en: "Matthäus 14", detail_de: "", detail_en: ""),
        GrowTask(id: 49, kind: "read:40:25", title_de: "Lies: Was ihr einem dieser Geringsten tut", title_en: "Read: The least of these", sub_de: "Matthäus 25", sub_en: "Matthäus 25", detail_de: "", detail_en: ""),
        GrowTask(id: 50, kind: "read:40:26", title_de: "Lies: Das Abendmahl", title_en: "Read: The Last Supper", sub_de: "Matthäus 26", sub_en: "Matthäus 26", detail_de: "", detail_en: ""),
        GrowTask(id: 51, kind: "read:40:27", title_de: "Lies: Die Kreuzigung", title_en: "Read: The crucifixion", sub_de: "Matthäus 27", sub_en: "Matthäus 27", detail_de: "", detail_en: ""),
        GrowTask(id: 52, kind: "read:40:28", title_de: "Lies: Die Auferstehung", title_en: "Read: The resurrection", sub_de: "Matthäus 28", sub_en: "Matthäus 28", detail_de: "", detail_en: ""),
        GrowTask(id: 53, kind: "read:41:4", title_de: "Lies: Die Sturmstillung", title_en: "Read: Calming the storm", sub_de: "Markus 4", sub_en: "Markus 4", detail_de: "", detail_en: ""),
        GrowTask(id: 54, kind: "read:41:10", title_de: "Lies: Jesus segnet die Kinder", title_en: "Read: Jesus blesses the children", sub_de: "Markus 10", sub_en: "Markus 10", detail_de: "", detail_en: ""),
        GrowTask(id: 55, kind: "read:42:2", title_de: "Lies: Die Weihnachtsgeschichte", title_en: "Read: The Christmas story", sub_de: "Lukas 2", sub_en: "Lukas 2", detail_de: "", detail_en: ""),
        GrowTask(id: 56, kind: "read:42:10", title_de: "Lies: Der barmherzige Samariter", title_en: "Read: The good Samaritan", sub_de: "Lukas 10", sub_en: "Lukas 10", detail_de: "", detail_en: ""),
        GrowTask(id: 57, kind: "read:42:15", title_de: "Lies: Der verlorene Sohn", title_en: "Read: The lost son", sub_de: "Lukas 15", sub_en: "Lukas 15", detail_de: "", detail_en: ""),
        GrowTask(id: 58, kind: "read:42:19", title_de: "Lies: Zachäus", title_en: "Read: Zacchaeus", sub_de: "Lukas 19", sub_en: "Lukas 19", detail_de: "", detail_en: ""),
        GrowTask(id: 59, kind: "read:42:24", title_de: "Lies: Die Emmausjünger", title_en: "Read: The road to Emmaus", sub_de: "Lukas 24", sub_en: "Lukas 24", detail_de: "", detail_en: ""),
        GrowTask(id: 60, kind: "read:43:1", title_de: "Lies: Das Wort ward Fleisch", title_en: "Read: The Word became flesh", sub_de: "Johannes 1", sub_en: "Johannes 1", detail_de: "", detail_en: ""),
        GrowTask(id: 61, kind: "read:43:2", title_de: "Lies: Hochzeit zu Kana", title_en: "Read: Wedding at Cana", sub_de: "Johannes 2", sub_en: "Johannes 2", detail_de: "", detail_en: ""),
        GrowTask(id: 62, kind: "read:43:3", title_de: "Lies: Nikodemus und Johannes 3,16", title_en: "Read: Nicodemus and John 3:16", sub_de: "Johannes 3", sub_en: "Johannes 3", detail_de: "", detail_en: ""),
        GrowTask(id: 63, kind: "read:43:4", title_de: "Lies: Die Frau am Brunnen", title_en: "Read: The woman at the well", sub_de: "Johannes 4", sub_en: "Johannes 4", detail_de: "", detail_en: ""),
        GrowTask(id: 64, kind: "read:43:6", title_de: "Lies: Brot des Lebens", title_en: "Read: Bread of life", sub_de: "Johannes 6", sub_en: "Johannes 6", detail_de: "", detail_en: ""),
        GrowTask(id: 65, kind: "read:43:10", title_de: "Lies: Der gute Hirte", title_en: "Read: The good shepherd", sub_de: "Johannes 10", sub_en: "Johannes 10", detail_de: "", detail_en: ""),
        GrowTask(id: 66, kind: "read:43:11", title_de: "Lies: Lazarus lebt", title_en: "Read: Lazarus lives", sub_de: "Johannes 11", sub_en: "Johannes 11", detail_de: "", detail_en: ""),
        GrowTask(id: 67, kind: "read:43:14", title_de: "Lies: Ich bin der Weg", title_en: "Read: I am the way", sub_de: "Johannes 14", sub_en: "Johannes 14", detail_de: "", detail_en: ""),
        GrowTask(id: 68, kind: "read:43:15", title_de: "Lies: Der Weinstock", title_en: "Read: The vine", sub_de: "Johannes 15", sub_en: "Johannes 15", detail_de: "", detail_en: ""),
        GrowTask(id: 69, kind: "read:43:20", title_de: "Lies: Das leere Grab", title_en: "Read: The empty tomb", sub_de: "Johannes 20", sub_en: "Johannes 20", detail_de: "", detail_en: ""),
        GrowTask(id: 70, kind: "read:43:21", title_de: "Lies: Jesus am See", title_en: "Read: Jesus by the lake", sub_de: "Johannes 21", sub_en: "Johannes 21", detail_de: "", detail_en: ""),
        GrowTask(id: 71, kind: "read:44:2", title_de: "Lies: Pfingsten", title_en: "Read: Pentecost", sub_de: "Apostelgeschichte 2", sub_en: "Apostelgeschichte 2", detail_de: "", detail_en: ""),
        GrowTask(id: 72, kind: "read:44:9", title_de: "Lies: Saulus wird Paulus", title_en: "Read: Saul becomes Paul", sub_de: "Apostelgeschichte 9", sub_en: "Apostelgeschichte 9", detail_de: "", detail_en: ""),
        GrowTask(id: 73, kind: "read:45:8", title_de: "Lies: Nichts kann uns trennen", title_en: "Read: Nothing can separate us", sub_de: "Römer 8", sub_en: "Römer 8", detail_de: "", detail_en: ""),
        GrowTask(id: 74, kind: "read:45:12", title_de: "Lies: Lebt als Christen", title_en: "Read: Living as Christians", sub_de: "Römer 12", sub_en: "Römer 12", detail_de: "", detail_en: ""),
        GrowTask(id: 75, kind: "read:46:13", title_de: "Lies: Das Hohelied der Liebe", title_en: "Read: The hymn of love", sub_de: "1. Korinther 13", sub_en: "1. Korinther 13", detail_de: "", detail_en: ""),
        GrowTask(id: 76, kind: "read:48:5", title_de: "Lies: Frucht des Geistes", title_en: "Read: Fruit of the Spirit", sub_de: "Galater 5", sub_en: "Galater 5", detail_de: "", detail_en: ""),
        GrowTask(id: 77, kind: "read:49:6", title_de: "Lies: Die Waffenrüstung Gottes", title_en: "Read: The armour of God", sub_de: "Epheser 6", sub_en: "Epheser 6", detail_de: "", detail_en: ""),
        GrowTask(id: 78, kind: "read:50:4", title_de: "Lies: Freut euch allezeit", title_en: "Read: Rejoice always", sub_de: "Philipper 4", sub_en: "Philipper 4", detail_de: "", detail_en: ""),
        GrowTask(id: 79, kind: "read:58:11", title_de: "Lies: Helden des Glaubens", title_en: "Read: Heroes of faith", sub_de: "Hebräer 11", sub_en: "Hebräer 11", detail_de: "", detail_en: ""),
        GrowTask(id: 80, kind: "read:59:1", title_de: "Lies: Glaube und Taten", title_en: "Read: Faith and deeds", sub_de: "Jakobus 1", sub_en: "Jakobus 1", detail_de: "", detail_en: ""),
        GrowTask(id: 81, kind: "read:62:4", title_de: "Lies: Gott ist Liebe", title_en: "Read: God is love", sub_de: "1. Johannes 4", sub_en: "1. Johannes 4", detail_de: "", detail_en: ""),
        GrowTask(id: 82, kind: "read:66:21", title_de: "Lies: Ein neuer Himmel", title_en: "Read: A new heaven", sub_de: "Offenbarung 21", sub_en: "Offenbarung 21", detail_de: "", detail_en: ""),
        GrowTask(id: 83, kind: "pray:morgen", title_de: "Bete das Morgengebet", title_en: "Pray the morning prayer", sub_de: "Gebet lesen und mitbeten", sub_en: "Read and pray along", detail_de: "", detail_en: ""),
        GrowTask(id: 84, kind: "pray:mittag", title_de: "Mach eine Gebetspause am Mittag", title_en: "Take a midday prayer break", sub_de: "Gebet lesen und mitbeten", sub_en: "Read and pray along", detail_de: "", detail_en: ""),
        GrowTask(id: 85, kind: "pray:abend", title_de: "Bete das Abendgebet", title_en: "Pray the evening prayer", sub_de: "Gebet lesen und mitbeten", sub_en: "Read and pray along", detail_de: "", detail_en: ""),
        GrowTask(id: 86, kind: "pray:dank", title_de: "Bete ein Dankgebet", title_en: "Pray a prayer of thanks", sub_de: "Gebet lesen und mitbeten", sub_en: "Read and pray along", detail_de: "", detail_en: ""),
        GrowTask(id: 87, kind: "pray:sorgen", title_de: "Gib Gott deine Sorgen", title_en: "Give God your worries", sub_de: "Gebet lesen und mitbeten", sub_en: "Read and pray along", detail_de: "", detail_en: ""),
        GrowTask(id: 88, kind: "pray:trauer", title_de: "Bete, wenn du traurig bist", title_en: "Pray when you are sad", sub_de: "Gebet lesen und mitbeten", sub_en: "Read and pray along", detail_de: "", detail_en: ""),
        GrowTask(id: 89, kind: "pray:kraft", title_de: "Bete um Kraft und Mut", title_en: "Pray for strength and courage", sub_de: "Gebet lesen und mitbeten", sub_en: "Read and pray along", detail_de: "", detail_en: ""),
        GrowTask(id: 90, kind: "pray:vergebung", title_de: "Bete um Vergebung", title_en: "Pray for forgiveness", sub_de: "Gebet lesen und mitbeten", sub_en: "Read and pray along", detail_de: "", detail_en: ""),
        GrowTask(id: 91, kind: "pray:andere", title_de: "Bete für andere Menschen", title_en: "Pray for other people", sub_de: "Gebet lesen und mitbeten", sub_en: "Read and pray along", detail_de: "", detail_en: ""),
        GrowTask(id: 92, kind: "pray:tisch", title_de: "Sprich ein Tischgebet", title_en: "Say grace", sub_de: "Gebet lesen und mitbeten", sub_en: "Read and pray along", detail_de: "", detail_en: ""),
        GrowTask(id: 93, kind: "pray:grund", title_de: "Bete ein Grundgebet der Kirche", title_en: "Pray one of the church's classic prayers", sub_de: "Gebet lesen und mitbeten", sub_en: "Read and pray along", detail_de: "", detail_en: ""),
        GrowTask(id: 94, kind: "write", title_de: "Schreib ein eigenes Gebet", title_en: "Write your own prayer", sub_de: "Mindestens ein paar Sätze", sub_en: "At least a few sentences", detail_de: "", detail_en: ""),
        GrowTask(id: 95, kind: "write", title_de: "Schreib Gott einen Brief", title_en: "Write God a letter", sub_de: "Was dich gerade bewegt", sub_en: "What is on your heart", detail_de: "", detail_en: ""),
        GrowTask(id: 96, kind: "journal", title_de: "Trag ein Gebetsanliegen ein", title_en: "Add a prayer request", sub_de: "Ins Gebetstagebuch", sub_en: "To your prayer journal", detail_de: "", detail_en: ""),
        GrowTask(id: 97, kind: "journal", title_de: "Wofür bist du heute dankbar?", title_en: "What are you thankful for today?", sub_de: "Schreib es ins Gebetstagebuch", sub_en: "Write it in your prayer journal", detail_de: "", detail_en: ""),
        GrowTask(id: 98, kind: "still:3", title_de: "Drei Minuten Stille", title_en: "Three minutes of silence", sub_de: "Atme ruhig und sei bei Gott", sub_en: "Breathe and be with God", detail_de: "", detail_en: ""),
        GrowTask(id: 99, kind: "still:5", title_de: "Fünf Minuten Stille", title_en: "Five minutes of silence", sub_de: "Handy weglegen, nur da sein", sub_en: "Phone away, just be", detail_de: "", detail_en: ""),
        GrowTask(id: 100, kind: "still:10", title_de: "Zehn Minuten Stille", title_en: "Ten minutes of silence", sub_de: "Für einen ruhigen Abend", sub_en: "For a calm evening", detail_de: "", detail_en: ""),
        GrowTask(id: 101, kind: "verse", title_de: "Lerne den Tagesvers auswendig", title_en: "Memorise today's verse", sub_de: "Lesen, verdecken, aufsagen", sub_en: "Read, cover, recite", detail_de: "", detail_en: ""),
        GrowTask(id: 102, kind: "verse", title_de: "Denk über den Tagesvers nach", title_en: "Reflect on today's verse", sub_de: "Was sagt er dir heute?", sub_en: "What does it say to you today?", detail_de: "", detail_en: ""),
        GrowTask(id: 103, kind: "act", title_de: "Tu jemandem heimlich etwas Gutes", title_en: "Do someone a secret kindness", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Etwas Gutes, ohne dass es jemand merkt – so wie Jesus sagt: Lass deine linke Hand nicht wissen, was die rechte tut.", detail_en: "Something good without anyone noticing – as Jesus said, do not let your left hand know what your right hand is doing."),
        GrowTask(id: 104, kind: "act", title_de: "Schreib jemandem eine liebe Nachricht", title_en: "Send someone a kind message", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Ein paar ehrliche Worte können den Tag eines Menschen verändern.", detail_en: "A few honest words can change someone's day."),
        GrowTask(id: 105, kind: "act", title_de: "Ruf jemanden an, der allein ist", title_en: "Call someone who is alone", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Ein Anruf bei Oma, Opa, einem Nachbarn oder alten Freund.", detail_en: "A call to a grandparent, neighbour or old friend."),
        GrowTask(id: 106, kind: "act", title_de: "Sag heute dreimal bewusst Danke", title_en: "Say thank you three times on purpose", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Der Kassiererin, dem Busfahrer, deiner Familie.", detail_en: "To the cashier, the bus driver, your family."),
        GrowTask(id: 107, kind: "act", title_de: "Verzichte heute auf eine Klage", title_en: "Skip one complaint today", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Wenn du meckern willst, sag stattdessen etwas Gutes.", detail_en: "When you want to complain, say something good instead."),
        GrowTask(id: 108, kind: "act", title_de: "Spende etwas", title_en: "Give something away", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Geld, Kleidung, Essen oder deine Zeit.", detail_en: "Money, clothes, food or your time."),
        GrowTask(id: 109, kind: "act", title_de: "Eine Stunde ohne Handy", title_en: "One hour without your phone", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Nutze die Zeit für Gott, für Menschen oder Natur.", detail_en: "Use the time for God, people or nature."),
        GrowTask(id: 110, kind: "act", title_de: "Räum für jemand anderen auf", title_en: "Tidy up for someone else", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Ungefragt – einfach als Geschenk.", detail_en: "Unasked – simply as a gift."),
        GrowTask(id: 111, kind: "act", title_de: "Lächle heute fremde Menschen an", title_en: "Smile at strangers today", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Freundlichkeit ist ansteckend.", detail_en: "Kindness is contagious."),
        GrowTask(id: 112, kind: "act", title_de: "Entschuldige dich bei jemandem", title_en: "Apologise to someone", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Wo du etwas falsch gemacht hast – ehrlich und ohne Ausrede.", detail_en: "Where you got something wrong – honestly, without excuses."),
        GrowTask(id: 113, kind: "act", title_de: "Sprich mit jemandem über deinen Glauben", title_en: "Talk to someone about your faith", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Ganz natürlich – was dir Jesus bedeutet.", detail_en: "Naturally – what Jesus means to you."),
        GrowTask(id: 114, kind: "act", title_de: "Hilf jemandem ganz praktisch", title_en: "Help someone in a practical way", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Tragen, einkaufen, reparieren, zuhören.", detail_en: "Carry, shop, fix, listen."),
        GrowTask(id: 115, kind: "act", title_de: "Geh spazieren und danke Gott", title_en: "Take a walk and thank God", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Achte auf das, was er geschaffen hat.", detail_en: "Notice what he has made."),
        GrowTask(id: 116, kind: "act", title_de: "Schau den Sonnenuntergang an", title_en: "Watch the sunset", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Und lobe den Schöpfer dafür.", detail_en: "And praise the Creator for it."),
        GrowTask(id: 117, kind: "act", title_de: "Ermutige jemanden", title_en: "Encourage someone", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Sag einem Menschen, was du an ihm schätzt.", detail_en: "Tell someone what you appreciate about them."),
        GrowTask(id: 118, kind: "act", title_de: "Schreib einen Bibelvers auf einen Zettel", title_en: "Write a Bible verse on a note", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Und leg ihn dahin, wo du oder jemand anders ihn findet.", detail_en: "And leave it where you or someone else will find it."),
        GrowTask(id: 119, kind: "act", title_de: "Hör ein Loblied ganz bewusst", title_en: "Listen to a worship song on purpose", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Achte auf jedes Wort.", detail_en: "Pay attention to every word."),
        GrowTask(id: 120, kind: "act", title_de: "Sing oder summ ein Lied für Gott", title_en: "Sing or hum a song for God", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Auch leise zählt.", detail_en: "Quietly counts too."),
        GrowTask(id: 121, kind: "act", title_de: "Iss heute etwas bewusst mit Dank", title_en: "Eat something today with gratitude", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Langsam, mit Tischgebet.", detail_en: "Slowly, with grace."),
        GrowTask(id: 122, kind: "act", title_de: "Vergib jemandem in Gedanken", title_en: "Forgive someone in your thoughts", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Sprich es vor Gott aus: Ich vergebe dir.", detail_en: "Say it before God: I forgive you."),
        GrowTask(id: 123, kind: "act", title_de: "Besuche jemanden", title_en: "Visit someone", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Krankenhaus, Altenheim oder einfach Nachbarn.", detail_en: "Hospital, care home or simply neighbours."),
        GrowTask(id: 124, kind: "act", title_de: "Bring jemandem einen Kaffee mit", title_en: "Bring someone a coffee", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Kleine Geste, große Freude.", detail_en: "Small gesture, big joy."),
        GrowTask(id: 125, kind: "act", title_de: "Kauf etwas für die Tafel", title_en: "Buy something for a food bank", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Oder für einen Menschen, der wenig hat.", detail_en: "Or for someone who has little."),
        GrowTask(id: 126, kind: "act", title_de: "Schreib eine Postkarte", title_en: "Write a postcard", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Altmodisch, aber es berührt.", detail_en: "Old-fashioned, but it touches people."),
        GrowTask(id: 127, kind: "act", title_de: "Lass jemandem den Vortritt", title_en: "Let someone go first", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "An der Kasse, im Verkehr, im Gespräch.", detail_en: "At the checkout, in traffic, in conversation."),
        GrowTask(id: 128, kind: "act", title_de: "Hör heute einmal richtig zu", title_en: "Really listen once today", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Ohne zu unterbrechen und ohne Handy.", detail_en: "Without interrupting and without your phone."),
        GrowTask(id: 129, kind: "act", title_de: "Sag deiner Familie, dass du sie liebst", title_en: "Tell your family you love them", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Einfach aussprechen.", detail_en: "Just say it."),
        GrowTask(id: 130, kind: "act", title_de: "Bete für jemanden, der dich geärgert hat", title_en: "Pray for someone who annoyed you", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Segne ihn in Gedanken.", detail_en: "Bless them in your thoughts."),
        GrowTask(id: 131, kind: "act", title_de: "Gib heute ein Kompliment", title_en: "Give a compliment today", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Ehrlich gemeint.", detail_en: "Honestly meant."),
        GrowTask(id: 132, kind: "act", title_de: "Sei heute besonders geduldig", title_en: "Be extra patient today", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Atme durch, bevor du reagierst.", detail_en: "Breathe before you react."),
        GrowTask(id: 133, kind: "act", title_de: "Mach jemandem eine Freude", title_en: "Make someone happy", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Eine kleine Überraschung.", detail_en: "A small surprise."),
        GrowTask(id: 134, kind: "act", title_de: "Teile dein Essen", title_en: "Share your food", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Mit einem Kollegen, Freund oder Bedürftigen.", detail_en: "With a colleague, friend or someone in need."),
        GrowTask(id: 135, kind: "act", title_de: "Räum dein Zimmer für Gott auf", title_en: "Tidy your room for God", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Ordnung außen hilft zur Ruhe innen.", detail_en: "Outer order helps inner peace."),
        GrowTask(id: 136, kind: "act", title_de: "Zünde eine Kerze an und bete", title_en: "Light a candle and pray", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Für jemanden, der dir am Herzen liegt.", detail_en: "For someone close to your heart."),
        GrowTask(id: 137, kind: "act", title_de: "Bedanke dich bei einem Lehrer oder Chef", title_en: "Thank a teacher or boss", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Für etwas, das er gut gemacht hat.", detail_en: "For something they did well."),
        GrowTask(id: 138, kind: "act", title_de: "Rede heute nicht schlecht über andere", title_en: "Don't speak badly of others today", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Schütze den Ruf der Abwesenden.", detail_en: "Protect the reputation of those absent."),
        GrowTask(id: 139, kind: "act", title_de: "Lade jemanden zum Essen ein", title_en: "Invite someone for a meal", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Gastfreundschaft wie bei Jesus.", detail_en: "Hospitality like Jesus."),
        GrowTask(id: 140, kind: "act", title_de: "Hilf im Haushalt, ohne gefragt zu werden", title_en: "Help at home without being asked", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Abwasch, Müll, Wäsche.", detail_en: "Dishes, rubbish, laundry."),
        GrowTask(id: 141, kind: "act", title_de: "Gönn dir eine Pause mit Gott", title_en: "Take a break with God", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Zehn Minuten nur für dich und ihn.", detail_en: "Ten minutes just for you and him."),
        GrowTask(id: 142, kind: "act", title_de: "Segne jemanden", title_en: "Bless someone", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Sag ihm: Gott segne dich.", detail_en: "Tell them: God bless you."),
        GrowTask(id: 143, kind: "act", title_de: "Schick jemandem einen Bibelvers", title_en: "Send someone a Bible verse", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Aus der App – mit Teilen.", detail_en: "From the app – with Share."),
        GrowTask(id: 144, kind: "act", title_de: "Pflanze etwas", title_en: "Plant something", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Ein Zeichen für Wachstum und Hoffnung.", detail_en: "A sign of growth and hope."),
        GrowTask(id: 145, kind: "act", title_de: "Sammle Müll auf", title_en: "Pick up litter", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Gottes Schöpfung bewahren.", detail_en: "Caring for God's creation."),
        GrowTask(id: 146, kind: "act", title_de: "Verzichte heute auf etwas", title_en: "Give something up today", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Süßes, Social Media oder Fernsehen – als kleines Fasten.", detail_en: "Sweets, social media or TV – as a small fast."),
        GrowTask(id: 147, kind: "act", title_de: "Schau in die Sterne und staune", title_en: "Look at the stars and wonder", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Psalm 8: Wenn ich sehe die Himmel …", detail_en: "Psalm 8: When I consider your heavens …"),
        GrowTask(id: 148, kind: "act", title_de: "Bete für deine Stadt", title_en: "Pray for your town", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Für Menschen, die es schwer haben.", detail_en: "For people who struggle."),
        GrowTask(id: 149, kind: "act", title_de: "Bete für Menschen im Krieg", title_en: "Pray for people in war", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Für Frieden und Schutz.", detail_en: "For peace and safety."),
        GrowTask(id: 150, kind: "act", title_de: "Erzähl jemandem etwas Gutes, das Gott getan hat", title_en: "Tell someone something good God has done", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Deine eigene kleine Geschichte.", detail_en: "Your own little story."),
        GrowTask(id: 151, kind: "act", title_de: "Sei heute ehrlich, auch wenn es schwer ist", title_en: "Be honest today, even when it's hard", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Wahrheit in Liebe.", detail_en: "Truth in love."),
        GrowTask(id: 152, kind: "act", title_de: "Bring jemandem Blumen", title_en: "Bring someone flowers", sub_de: "Im Alltag", sub_en: "In daily life", detail_de: "Ohne besonderen Anlass.", detail_en: "For no special reason."),
        GrowTask(id: 153, kind: "read:40:3", title_de: "Lies: Jesus wird getauft", title_en: "Read: Jesus is baptised", sub_de: "Matthäus 3", sub_en: "Matthew 3", detail_de: "", detail_en: ""),
        GrowTask(id: 154, kind: "read:40:13", title_de: "Lies: Das Gleichnis vom Sämann", title_en: "Read: The parable of the sower", sub_de: "Matthäus 13", sub_en: "Matthew 13", detail_de: "", detail_en: ""),
        GrowTask(id: 155, kind: "read:40:18", title_de: "Lies: Siebzigmal siebenmal vergeben", title_en: "Read: Forgive seventy times seven", sub_de: "Matthäus 18", sub_en: "Matthew 18", detail_de: "", detail_en: ""),
        GrowTask(id: 156, kind: "read:41:1", title_de: "Lies: Der Anfang des Evangeliums", title_en: "Read: The beginning of the gospel", sub_de: "Markus 1", sub_en: "Mark 1", detail_de: "", detail_en: ""),
        GrowTask(id: 157, kind: "read:41:6", title_de: "Lies: Die Speisung der 5000", title_en: "Read: Feeding the 5000", sub_de: "Markus 6", sub_en: "Mark 6", detail_de: "", detail_en: ""),
        GrowTask(id: 158, kind: "read:41:15", title_de: "Lies: Kreuzigung nach Markus", title_en: "Read: The crucifixion in Mark", sub_de: "Markus 15", sub_en: "Mark 15", detail_de: "", detail_en: ""),
        GrowTask(id: 159, kind: "read:41:16", title_de: "Lies: Er ist auferstanden", title_en: "Read: He is risen", sub_de: "Markus 16", sub_en: "Mark 16", detail_de: "", detail_en: ""),
        GrowTask(id: 160, kind: "read:42:1", title_de: "Lies: Der Engel bei Maria", title_en: "Read: The angel visits Mary", sub_de: "Lukas 1", sub_en: "Luke 1", detail_de: "", detail_en: ""),
        GrowTask(id: 161, kind: "read:42:3", title_de: "Lies: Johannes der Täufer", title_en: "Read: John the Baptist", sub_de: "Lukas 3", sub_en: "Luke 3", detail_de: "", detail_en: ""),
        GrowTask(id: 162, kind: "read:42:5", title_de: "Lies: Petrus' großer Fischzug", title_en: "Read: Peter's great catch", sub_de: "Lukas 5", sub_en: "Luke 5", detail_de: "", detail_en: ""),
        GrowTask(id: 163, kind: "read:42:22", title_de: "Lies: Das letzte Mahl und Gethsemane", title_en: "Read: The Last Supper and Gethsemane", sub_de: "Lukas 22", sub_en: "Luke 22", detail_de: "", detail_en: ""),
        GrowTask(id: 164, kind: "read:42:23", title_de: "Lies: Jesus vor Pilatus", title_en: "Read: Jesus before Pilate", sub_de: "Lukas 23", sub_en: "Luke 23", detail_de: "", detail_en: ""),
        GrowTask(id: 165, kind: "read:43:9", title_de: "Lies: Der Blindgeborene", title_en: "Read: The man born blind", sub_de: "Johannes 9", sub_en: "John 9", detail_de: "", detail_en: ""),
        GrowTask(id: 166, kind: "read:43:13", title_de: "Lies: Jesus wäscht die Füße", title_en: "Read: Jesus washes feet", sub_de: "Johannes 13", sub_en: "John 13", detail_de: "", detail_en: ""),
        GrowTask(id: 167, kind: "read:43:17", title_de: "Lies: Jesus betet für uns", title_en: "Read: Jesus prays for us", sub_de: "Johannes 17", sub_en: "John 17", detail_de: "", detail_en: ""),
        GrowTask(id: 168, kind: "read:43:19", title_de: "Lies: Golgatha", title_en: "Read: Golgotha", sub_de: "Johannes 19", sub_en: "John 19", detail_de: "", detail_en: ""),
        GrowTask(id: 169, kind: "read:44:1", title_de: "Lies: Die Himmelfahrt", title_en: "Read: The ascension", sub_de: "Apostelgeschichte 1", sub_en: "Acts 1", detail_de: "", detail_en: ""),
        GrowTask(id: 170, kind: "read:45:5", title_de: "Lies: Frieden mit Gott", title_en: "Read: Peace with God", sub_de: "Römer 5", sub_en: "Romans 5", detail_de: "", detail_en: ""),
        GrowTask(id: 171, kind: "read:46:15", title_de: "Lies: Die Auferstehung ist wahr", title_en: "Read: The resurrection is true", sub_de: "1. Korinther 15", sub_en: "1 Corinthians 15", detail_de: "", detail_en: ""),
        GrowTask(id: 172, kind: "read:51:3", title_de: "Lies: Kleidet euch mit Liebe", title_en: "Read: Clothe yourselves with love", sub_de: "Kolosser 3", sub_en: "Colossians 3", detail_de: "", detail_en: ""),
        GrowTask(id: 173, kind: "read:60:5", title_de: "Lies: Werft eure Sorgen auf ihn", title_en: "Read: Cast your cares on him", sub_de: "1. Petrus 5", sub_en: "1 Peter 5", detail_de: "", detail_en: ""),
        GrowTask(id: 174, kind: "read:19:62", title_de: "Lies: Psalm 62 – Meine Seele ist still", title_en: "Read: Psalm 62", sub_de: "Psalm 62", sub_en: "Psalm 62", detail_de: "", detail_en: ""),
        GrowTask(id: 175, kind: "read:19:90", title_de: "Lies: Psalm 90 – Lehre uns bedenken", title_en: "Read: Psalm 90", sub_de: "Psalm 90", sub_en: "Psalm 90", detail_de: "", detail_en: ""),
        GrowTask(id: 176, kind: "read:19:119", title_de: "Lies: Psalm 119 – Dein Wort ist ein Licht", title_en: "Read: Psalm 119", sub_de: "Psalm 119", sub_en: "Psalm 119", detail_de: "", detail_en: ""),
        GrowTask(id: 177, kind: "act", title_de: "Lerne Johannes 3,16 auswendig", title_en: "Memorise John 3:16", sub_de: "Glaube im Alltag", sub_en: "Faith in daily life", detail_de: "Sag den Vers dreimal laut.", detail_en: "Say the verse aloud three times."),
        GrowTask(id: 178, kind: "act", title_de: "Lerne Psalm 23,1 auswendig", title_en: "Memorise Psalm 23:1", sub_de: "Glaube im Alltag", sub_en: "Faith in daily life", detail_de: "„Der Herr ist mein Hirte …“", detail_en: "\"The Lord is my shepherd …\""),
        GrowTask(id: 179, kind: "act", title_de: "Frag die Jesus-KI etwas über deinen Glauben", title_en: "Ask the AI a question about your faith", sub_de: "Glaube im Alltag", sub_en: "Faith in daily life", detail_de: "Ein ehrlicher Gedanke reicht.", detail_en: "An honest thought is enough."),
        GrowTask(id: 180, kind: "act", title_de: "Erzähl jemandem eine Geschichte aus den Evangelien", title_en: "Tell someone a story from the gospels", sub_de: "Glaube im Alltag", sub_en: "Faith in daily life", detail_de: "Kurz und in deinen Worten.", detail_en: "Short and in your own words."),
        GrowTask(id: 181, kind: "act", title_de: "Schreib drei Dinge auf, die Jesus getan hat", title_en: "Write down three things Jesus did", sub_de: "Glaube im Alltag", sub_en: "Faith in daily life", detail_de: "Aus dem, was du gelesen hast.", detail_en: "From what you have read."),
        GrowTask(id: 182, kind: "act", title_de: "Hör heute bewusst zu, ohne zu unterbrechen", title_en: "Listen today without interrupting", sub_de: "Glaube im Alltag", sub_en: "Faith in daily life", detail_de: "Wie Jesus zuhörte.", detail_en: "As Jesus listened."),
        GrowTask(id: 183, kind: "act", title_de: "Bete das Vaterunser langsam, Satz für Satz", title_en: "Pray the Lord's Prayer slowly, line by line", sub_de: "Glaube im Alltag", sub_en: "Faith in daily life", detail_de: "Halte nach jedem Satz kurz inne.", detail_en: "Pause after each line."),
        GrowTask(id: 184, kind: "act", title_de: "Danke heute einem Menschen, der dir geholfen hat", title_en: "Thank someone today who helped you", sub_de: "Glaube im Alltag", sub_en: "Faith in daily life", detail_de: "Persönlich oder per Nachricht.", detail_en: "In person or by message.")
    ]

    /// Drei Aufgaben pro Tag: 1× Bibel lesen, 1× Gebet/Stille/Schreiben, 1× im Alltag.
    static func today(_ date: Date = Date()) -> [GrowTask] {
        let n = VerseStore.dayNumber(date)
        return (0..<3).map { g in
            let list = pool.filter { $0.group == g }
            let stride = [7, 5, 11][g]
            return list[((n * stride) % list.count + list.count) % list.count]
        }
    }

    static func decode(_ raw: String) -> [String: [Int]] {
        (try? JSONDecoder().decode([String: [Int]].self, from: Data(raw.utf8))) ?? [:]
    }

    static func encode(_ map: [String: [Int]]) -> String {
        (try? String(decoding: JSONEncoder().encode(map), as: UTF8.self)) ?? "{}"
    }

    static func streak(_ raw: String, now: Date = Date()) -> Int {
        GameStore.shared.streak
    }

    static func weekNumber(_ date: Date = Date()) -> Int {
        var cal = Calendar(identifier: .iso8601)
        cal.firstWeekday = 2
        return cal.component(.weekOfYear, from: date) + cal.component(.yearForWeekOfYear, from: date) * 100
    }
}

/// Wöchentliche Herausforderung
struct WeeklyChallenge {
    let counter: String
    let goal: Int
    let de: String
    let en: String
    let xp: Int
    func title(_ en: Bool) -> String { en ? self.en : de }

    static let all: [WeeklyChallenge] = [
        WeeklyChallenge(counter: "read", goal: 7, de: "Lies diese Woche 7 Kapitel", en: "Read 7 chapters this week", xp: 150),
        WeeklyChallenge(counter: "pray", goal: 7, de: "Bete diese Woche 7-mal", en: "Pray 7 times this week", xp: 150),
        WeeklyChallenge(counter: "task", goal: 10, de: "Schaffe 10 Aufgaben diese Woche", en: "Complete 10 tasks this week", xp: 150),
        WeeklyChallenge(counter: "still", goal: 3, de: "3-mal Stille Zeit diese Woche", en: "3 quiet times this week", xp: 150),
        WeeklyChallenge(counter: "quiz", goal: 5, de: "Spiele diese Woche 5 Tagesquizze", en: "Play 5 daily quizzes this week", xp: 180)
    ]

    static var current: WeeklyChallenge {
        let w = GrowTasks.weekNumber()
        return all[((w % all.count) + all.count) % all.count]
    }

    /// Fortschritt dieser Woche (Zähler seit Wochenbeginn)
    static func progress(_ game: GameStore) -> Int {
        let c = current
        let key = "wk.\(GrowTasks.weekNumber()).\(c.counter)"
        let startKey = key + ".start"
        let d = UserDefaults.standard
        if d.object(forKey: startKey) == nil { d.set(game.count(c.counter), forKey: startKey) }
        return max(0, game.count(c.counter) - d.integer(forKey: startKey))
    }

    static func checkReward(_ game: GameStore) {
        let c = current
        if progress(game) >= c.goal {
            game.award(c.xp, once: "week.\(GrowTasks.weekNumber())")
        }
    }
}

struct GrowView: View {
    @AppStorage("lang") private var lang = "de"
    @AppStorage("doneTasks") private var doneRaw = "{}"
    @ObservedObject private var game = GameStore.shared
    @State private var openTask: GrowTask? = nil
    private var t: Loc { Loc(lang) }
    private var en: Bool { lang != "de" }

    private var todayKey: String { DayKey.of(Date()) }
    private var doneToday: [Int] { GrowTasks.decode(doneRaw)[todayKey] ?? [] }

    var body: some View {
        let tasks = GrowTasks.today()
        let doneCount = tasks.filter { doneToday.contains($0.id) }.count
        let ch = WeeklyChallenge.current
        let chProg = min(ch.goal, WeeklyChallenge.progress(game))

        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(t("Kleine Schritte, jeden Tag", "Small steps, every day"))
                            .font(.app(size: 13, weight: .medium)).foregroundStyle(Theme.muted)
                        Text(t("Näher zu Jesus finden", "Finding Jesus"))
                            .font(.app(size: 28, weight: .bold)).foregroundStyle(Theme.text)
                    }
                    Spacer()
                    StreakChip(days: game.streak)
                }
                .padding(.top, 12)

                rankCard.riseIn(0)

                HStack {
                    Text(t("Heute · \(doneCount) von \(tasks.count)", "Today · \(doneCount) of \(tasks.count)"))
                        .font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.muted)
                    Spacer()
                    Text(t("+\(GrowTasks.xpPerTask) je Aufgabe", "+\(GrowTasks.xpPerTask) each"))
                        .font(.app(size: 12, weight: .semibold)).foregroundStyle(Theme.sage)
                }
                VStack(spacing: 8) {
                    let nextID = tasks.first { !doneToday.contains($0.id) }?.id
                    ForEach(tasks) { task in
                        let done = doneToday.contains(task.id)
                        let isNext = task.id == nextID
                        Button { if !done { openTask = task } } label: {
                            HStack(spacing: 12) {
                                Image(systemName: done ? "checkmark.circle.fill" : task.icon)
                                    .font(.app(size: done ? 26 : 18))
                                    .foregroundStyle(done ? Theme.sage : (isNext ? Theme.gold : Theme.muted))
                                    .frame(width: 30)
                                    .symbolEffect(.bounce, value: done)
                                VStack(alignment: .leading, spacing: 2) {
                                    if isNext {
                                        Text(t("ALS NÄCHSTES", "UP NEXT")).font(.app(size: 10, weight: .bold)).tracking(0.8)
                                            .foregroundStyle(Theme.gold)
                                    }
                                    Text(task.title(en)).font(.app(size: 15, weight: .semibold))
                                        .foregroundStyle(done ? Theme.muted : Theme.text)
                                        .strikethrough(done)
                                        .multilineTextAlignment(.leading)
                                    Text(task.sub(en)).font(.app(size: 12)).foregroundStyle(Theme.muted)
                                }
                                Spacer()
                                if done {
                                    Text(t("Geschafft", "Done")).font(.app(size: 11.5, weight: .bold)).foregroundStyle(Theme.sage)
                                } else {
                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text("+\(GrowTasks.xpPerTask)").font(.app(size: 12, weight: .bold)).foregroundStyle(Theme.sage)
                                        Image(systemName: "chevron.right").font(.app(size: 12, weight: .semibold)).foregroundStyle(Theme.muted)
                                    }
                                }
                            }
                            .padding(.horizontal, 14).padding(.vertical, 12).frame(minHeight: 66)
                            .card(isNext ? Theme.goldSoft : Theme.card, stroke: isNext ? Theme.gold.opacity(0.45) : Theme.line, radius: 18)
                            .opacity(done ? 0.75 : 1)
                        }
                        .buttonStyle(.plain)
                        .sensoryFeedback(.success, trigger: done)
                    }
                    if doneCount == tasks.count {
                        Label(t("Alle 3 geschafft – zusammen 50 Senfkörner!", "All 3 done – 50 seeds in total!"), systemImage: "sparkles")
                            .font(.app(size: 13.5, weight: .semibold)).foregroundStyle(Theme.gold)
                            .frame(maxWidth: .infinity).padding(.vertical, 6)
                    }
                }
                .riseIn(0.1)

                QuizTeaser().riseIn(0.12)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Eyebrow(text: t("Wochen-Challenge", "Weekly challenge"), color: Theme.lav)
                        Spacer()
                        Text("+\(ch.xp)").font(.app(size: 12, weight: .bold)).foregroundStyle(Theme.lav)
                    }
                    Text(ch.title(en)).font(.app(size: 17, weight: .semibold)).foregroundStyle(Theme.text)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Theme.lav.opacity(0.18))
                            Capsule().fill(Theme.lav).frame(width: geo.size.width * CGFloat(chProg) / CGFloat(max(1, ch.goal)))
                                .animation(.easeOut(duration: 0.8), value: chProg)
                        }
                    }
                    .frame(height: 8)
                    Text("\(chProg) / \(ch.goal)").font(.app(size: 12)).foregroundStyle(Theme.muted)
                }
                .padding(18)
                .card(Theme.lavBg, stroke: Theme.lavLine, radius: 24)
                .riseIn(0.15)

                Text(t("Werkzeuge", "Tools"))
                    .font(.app(size: 15, weight: .semibold)).foregroundStyle(Theme.muted)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                    tool("Stille Zeit", "Quiet time", "leaf", Theme.sage) { SilenceView() }
                    tool("Gebetstagebuch", "Prayer journal", "heart.text.square", Theme.rose) { PrayerJournalView() }
                    tool("Leseplan", "Reading plan", "calendar", Theme.lav) { ReadingPlanView() }
                    tool("Quiz des Tages", "Daily quiz", "questionmark.bubble", Theme.lav) { DailyQuizView() }
                    tool("Propheten-Quiz", "Prophet quiz", "scroll", Theme.gold) { ProphetQuizView() }
                    tool("Spiele", "Games", "gamecontroller", Theme.gold) { GamesView() }
                    tool("Alle 20 Stufen", "All 20 ranks", "stairs", Theme.gold) { RanksView() }
                    tool("Belohnungen", "Rewards", "gift", Theme.gold) { RewardsView() }
                    tool("Statistik", "Statistics", "chart.bar", Theme.sage) { StatsView() }
                }
                .riseIn(0.2)
            }
            .padding(.horizontal, 20)
            .tabBarSpace()
        }
        .scrollIndicators(.hidden)
        .background(AppBackground())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { WeeklyChallenge.checkReward(game) }
        .sheet(item: $openTask) { task in
            TaskSheet(task: task) { complete(task) }
        }
    }

    private var rankCard: some View {
        let r = game.rank
        let next = game.nextRank
        return NavigationLink { RanksView() } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Eyebrow(text: t("Stufe \(r.level) von 20", "Rank \(r.level) of 20"), color: Theme.sage)
                        Text(r.name(en)).font(.app(size: 24, weight: .bold)).foregroundStyle(Theme.text)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 0) {
                        Text("\(game.seeds)").font(.app(size: 20, weight: .bold)).foregroundStyle(Theme.gold)
                            .contentTransition(.numericText())
                        Text(t("Senfkörner", "Mustard seeds")).font(.app(size: 11)).foregroundStyle(Theme.muted)
                    }
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Theme.sage.opacity(0.2))
                        Capsule().fill(LinearGradient(colors: [Theme.sage, Theme.gold], startPoint: .leading, endPoint: .trailing))
                            .frame(width: max(8, geo.size.width * game.progress))
                            .animation(.easeOut(duration: 1), value: game.progress)
                    }
                }
                .frame(height: 9)
                if game.finalReady {
                    Text(t("Abschlusstest für „\(Ranks.rank(20, faith: game.faith).de)“ ist bereit!", "Final test for \"\(Ranks.rank(20, faith: game.faith).en)\" is ready!"))
                        .font(.app(size: 12, weight: .semibold)).foregroundStyle(Theme.gold)
                } else if let next {
                    Text(t("Noch \(next.xp - game.xp) bis „\(next.name(false))“", "\(next.xp - game.xp) to go until \"\(next.name(true))\""))
                        .font(.app(size: 12)).foregroundStyle(Theme.muted)
                } else {
                    Text(t("Höchste Stufe erreicht – Prophet!", "Highest rank reached – Prophet!"))
                        .font(.app(size: 12, weight: .semibold)).foregroundStyle(Theme.gold)
                }
                RankStrip(level: r.level)
                    .padding(.top, 4)
            }
            .padding(18)
            .card(Theme.sageBg, stroke: Theme.sageLine, radius: 26)
        }
        .buttonStyle(.plain)
    }

    private func tool<D: View>(_ de: String, _ enT: String, _ icon: String, _ color: Color, @ViewBuilder dest: @escaping () -> D) -> some View {
        NavigationLink { dest() } label: {
            HStack(spacing: 10) {
                Image(systemName: icon).font(.app(size: 16)).foregroundStyle(color)
                    .frame(width: 36, height: 36)
                    .background(color.opacity(0.15), in: RoundedRectangle(cornerRadius: 11))
                Text(t(de, enT)).font(.app(size: 14, weight: .semibold)).foregroundStyle(Theme.text)
                    .lineLimit(2).minimumScaleFactor(0.85)
                Spacer(minLength: 0)
            }
            .padding(10)
            .frame(minHeight: 58)
            .card(radius: 18)
        }
        .buttonStyle(.plain)
    }

    private func complete(_ task: GrowTask) {
        var map = GrowTasks.decode(doneRaw)
        var list = map[todayKey] ?? []
        guard !list.contains(task.id) else { return }
        list.append(task.id)
        map[todayKey] = list
        withAnimation(.spring) { doneRaw = GrowTasks.encode(map) }
        game.award(GrowTasks.xpPerTask, once: "task.\(todayKey).\(task.id)", counter: "task")
        if GrowTasks.today().allSatisfy({ list.contains($0.id) }) {
            game.award(5, once: "allday.\(todayKey)")
        }
        game.checkStreakBadge()
        WeeklyChallenge.checkReward(game)
    }
}

/// Kleine Leiste: vorherige, aktuelle und kommende Stufen
struct RankStrip: View {
    let level: Int
    @AppStorage("lang") private var lang = "de"
    var body: some View {
        let start = max(1, min(15, level - 2))
        let range = Array(start...min(20, start + 5))
        HStack(alignment: .top, spacing: 0) {
            ForEach(range, id: \.self) { l in
                let r = Ranks.rank(l)
                VStack(spacing: 5) {
                    ZStack {
                        Circle().fill(l < level ? Theme.gold : (l == level ? Theme.bg : Theme.line))
                            .frame(width: l == level ? 22 : 15, height: l == level ? 22 : 15)
                        if l == level { Circle().stroke(Theme.gold, lineWidth: 3).frame(width: 22, height: 22) }
                    }
                    .frame(height: 22)
                    Text(r.name(lang != "de"))
                        .font(.app(size: 9.5, weight: l == level ? .bold : .medium))
                        .foregroundStyle(l <= level ? Theme.text : Theme.muted)
                        .lineLimit(2).multilineTextAlignment(.center)
                        .minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .background(alignment: .top) {
            Rectangle().fill(Theme.line).frame(height: 2).padding(.horizontal, 24).padding(.top, 10)
        }
    }
}

struct StreakChip: View {
    let days: Int
    @State private var info = false
    @AppStorage("lang") private var lang = "de"
    var body: some View {
        Button { info = true } label: { chip }
            .buttonStyle(.plain)
            .sheet(isPresented: $info) {
                let t = Loc(lang)
                VStack(spacing: 14) {
                    Image(systemName: "flame.fill").font(.app(size: 52)).foregroundStyle(Theme.gold)
                    Text(t("\(days) Tage in Folge", "\(days) days in a row")).font(.app(size: 26, weight: .bold)).foregroundStyle(Theme.text)
                    Text(t("Deine Glaubens-Flamme zählt, an wie vielen Tagen hintereinander du die App geöffnet und etwas gelesen, gebetet oder eine Aufgabe gemacht hast. Komm morgen wieder, damit sie weiter brennt!",
                           "Your faith flame counts how many days in a row you opened the app and read, prayed or did a task. Come back tomorrow to keep it burning!"))
                        .font(.app(size: 15)).foregroundStyle(Theme.muted).multilineTextAlignment(.center)
                    Text(t("„Lasset uns aber Gutes tun und nicht müde werden.“ – Galater 6,9 (Luther 1912)", "\"Let us not be weary in well doing.\" – Galatians 6:9 (KJV)"))
                        .font(.app(size: 14, design: .serif)).italic().foregroundStyle(Theme.gold).multilineTextAlignment(.center)
                }
                .padding(28)
                .presentationDetents([.medium])
                .presentationBackground(Theme.bg)
            }
    }

    private var chip: some View {
        HStack(spacing: 5) {
            Image(systemName: "flame.fill").foregroundStyle(Theme.gold)
                .symbolEffect(.pulse)
            Text("\(days)").font(.app(size: 15, weight: .bold)).foregroundStyle(Theme.gold)
                .contentTransition(.numericText())
        }
        .padding(.horizontal, 12).frame(height: 38)
        .card(radius: 19)
        .accessibilityLabel("\(days) Tage in Folge")
    }
}


/// Karte „Quiz des Tages“ – für beide Bereiche.
struct QuizTeaser: View {
    @ObservedObject private var game = GameStore.shared
    @AppStorage("lang") private var lang = "de"
    var body: some View {
        let t = Loc(lang)
        let done = game.hasAwarded("quiz.\(DayKey.of(Date()))")
        NavigationLink { DailyQuizView() } label: {
            HStack(spacing: 14) {
                Image(systemName: done ? "checkmark.seal.fill" : "questionmark.bubble.fill")
                    .font(.app(size: 22)).foregroundStyle(done ? Theme.sage : Theme.lav)
                    .frame(width: 46, height: 46)
                    .background((done ? Theme.sage : Theme.lav).opacity(0.15), in: RoundedRectangle(cornerRadius: 14))
                VStack(alignment: .leading, spacing: 2) {
                    Text(t("Quiz des Tages", "Quiz of the day")).font(.app(size: 15.5, weight: .semibold)).foregroundStyle(Theme.text)
                    Text(done ? t("Heute geschafft – morgen neue Fragen", "Done today – new questions tomorrow")
                              : t("5 Fragen · bis zu +25 · übt für den Abschlusstest", "5 questions · up to +25 · practice for the final test"))
                        .font(.app(size: 12)).foregroundStyle(Theme.muted)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.app(size: 13, weight: .semibold)).foregroundStyle(Theme.muted)
            }
            .padding(14)
            .card(radius: 20)
        }
        .buttonStyle(.plain)
    }
}
