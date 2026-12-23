import SwiftUI

enum PrayerCategory: String, CaseIterable, Identifiable {
    case alle, morgen, mittag, abend, dank, sorgen, trauer, krank, kraft, vergebung, andere, tisch, grund
    var id: String { rawValue }
    func title(_ en: Bool) -> String {
        switch self {
        case .alle: return en ? "All" : "Alle"
        case .grund: return en ? "Classics" : "Grundgebete"
        case .morgen: return en ? "Morning" : "Morgen"
        case .mittag: return en ? "Midday" : "Mittag"
        case .trauer: return en ? "Sadness" : "Traurigkeit"
        case .krank: return en ? "Illness" : "Krankheit"
        case .abend: return en ? "Evening" : "Abend"
        case .dank: return en ? "Thanks" : "Dank"
        case .sorgen: return en ? "Worries" : "Sorgen"
        case .andere: return en ? "For others" : "Für andere"
        case .tisch: return en ? "Meals" : "Tisch"
        case .kraft: return en ? "Strength" : "Kraft & Mut"
        case .vergebung: return en ? "Forgiveness" : "Vergebung"
        }
    }
    var tint: Color {
        switch self {
        case .morgen: return Color(light: 0x9A6B24, dark: 0xE6BE85)
        case .mittag: return Color(light: 0x8A6A10, dark: 0xE8C76A)
        case .abend: return Color(light: 0x5F4BA6, dark: 0xC9BBEE)
        case .dank: return Color(light: 0x355E4E, dark: 0xA7C4B5)
        case .sorgen: return Color(light: 0x2F5F8F, dark: 0x9FC0E0)
        case .trauer: return Color(light: 0x4A4F7A, dark: 0xB5B9D9)
        case .krank: return Color(light: 0x2E7A7A, dark: 0x9AD3D3)
        case .kraft: return Color(light: 0xA34F4F, dark: 0xE3A6A6)
        case .vergebung: return Color(light: 0x5A6A20, dark: 0xC8D49A)
        case .andere: return Color(light: 0xB5512A, dark: 0xF0A57A)
        case .tisch: return Color(light: 0x8A5A2A, dark: 0xE0B58A)
        case .grund, .alle: return Color(light: 0x5F4BA6, dark: 0xC9BBEE)
        }
    }

    var icon: String {
        switch self {
        case .alle, .grund: return "book"
        case .morgen: return "sunrise"
        case .mittag: return "sun.max"
        case .trauer: return "cloud.rain"
        case .krank: return "cross.case"
        case .abend: return "moon"
        case .dank: return "sparkles"
        case .sorgen: return "shield"
        case .andere: return "person.2"
        case .tisch: return "fork.knife"
        case .kraft: return "flame"
        case .vergebung: return "arrow.uturn.backward.circle"
        }
    }
}

struct Prayer: Identifiable, Hashable, Codable {
    var id: String
    var category: String
    var title_de: String
    var title_en: String
    var source_de: String
    var source_en: String
    var text_de: String
    var text_en: String

    func title(_ en: Bool) -> String { en ? title_en : title_de }
    func source(_ en: Bool) -> String { en ? source_en : source_de }
    func text(_ en: Bool) -> String { en ? text_en : text_de }
    var cat: PrayerCategory { PrayerCategory(rawValue: category) ?? .grund }
}

enum Prayers {
    static let all: [Prayer] = [
        Prayer(id: "vaterunser", category: "grund", title_de: "Vaterunser", title_en: "The Lord's Prayer",
               source_de: "Jesus lehrt seine Jünger beten", source_en: "Taught by Jesus",
               text_de: """
               Vater unser im Himmel,
               geheiligt werde dein Name.
               Dein Reich komme.
               Dein Wille geschehe,
               wie im Himmel, so auf Erden.
               Unser tägliches Brot gib uns heute.
               Und vergib uns unsere Schuld,
               wie auch wir vergeben unsern Schuldigern.
               Und führe uns nicht in Versuchung,
               sondern erlöse uns von dem Bösen.
               Denn dein ist das Reich und die Kraft
               und die Herrlichkeit in Ewigkeit.
               Amen.
               """,
               text_en: """
               Our Father, which art in heaven,
               hallowed be thy name;
               thy kingdom come;
               thy will be done,
               in earth as it is in heaven.
               Give us this day our daily bread.
               And forgive us our trespasses,
               as we forgive them that trespass against us.
               And lead us not into temptation;
               but deliver us from evil.
               For thine is the kingdom,
               the power, and the glory,
               for ever and ever.
               Amen.
               """),
        Prayer(id: "morgensegen", category: "morgen", title_de: "Morgensegen", title_en: "Morning Blessing",
               source_de: "Martin Luther", source_en: "Martin Luther",
               text_de: """
               Ich danke dir, mein himmlischer Vater, durch Jesus Christus, deinen lieben Sohn, dass du mich diese Nacht vor allem Schaden und Gefahr behütet hast, und bitte dich, du wollest mich diesen Tag auch behüten vor Sünden und allem Übel, dass dir all mein Tun und Leben gefalle.

               Denn ich befehle mich, meinen Leib und Seele und alles in deine Hände. Dein heiliger Engel sei mit mir, dass der böse Feind keine Macht an mir finde.
               Amen.
               """,
               text_en: """
               I thank you, my heavenly Father, through Jesus Christ, your dear Son, that you have kept me this night from all harm and danger; and I pray that you would keep me this day also from sin and every evil, that all my doings and life may please you.

               For into your hands I commend myself, my body and soul, and all things. Let your holy angel be with me, that the evil foe may have no power over me.
               Amen.
               """),
        Prayer(id: "abendsegen", category: "abend", title_de: "Abendsegen", title_en: "Evening Blessing",
               source_de: "Martin Luther", source_en: "Martin Luther",
               text_de: """
               Ich danke dir, mein himmlischer Vater, durch Jesus Christus, deinen lieben Sohn, dass du mich diesen Tag gnädiglich behütet hast, und bitte dich, du wollest mir vergeben alle meine Sünde, wo ich Unrecht getan habe, und mich diese Nacht auch gnädiglich behüten.

               Denn ich befehle mich, meinen Leib und Seele und alles in deine Hände. Dein heiliger Engel sei mit mir, dass der böse Feind keine Macht an mir finde.
               Amen.
               """,
               text_en: """
               I thank you, my heavenly Father, through Jesus Christ, your dear Son, that you have graciously kept me this day; and I pray that you would forgive me all my sins where I have done wrong, and graciously keep me this night.

               For into your hands I commend myself, my body and soul, and all things. Let your holy angel be with me, that the evil foe may have no power over me.
               Amen.
               """),
        Prayer(id: "tisch", category: "tisch", title_de: "Tischgebet", title_en: "Grace before meals",
               source_de: "nach Psalm 145", source_en: "from Psalm 145",
               text_de: """
               Aller Augen warten auf dich, Herr,
               und du gibst ihnen ihre Speise zu seiner Zeit.
               Du tust deine Hand auf
               und sättigst alles, was lebt, mit Wohlgefallen.
               Amen.
               """,
               text_en: """
               The eyes of all wait upon thee, O Lord;
               and thou givest them their meat in due season.
               Thou openest thine hand,
               and satisfiest the desire of every living thing.
               Amen.
               """),
        Prayer(id: "segen", category: "grund", title_de: "Der Segen", title_en: "The Blessing",
               source_de: "4. Mose 6", source_en: "Numbers 6",
               text_de: """
               Der Herr segne dich und behüte dich.
               Der Herr lasse sein Angesicht leuchten über dir
               und sei dir gnädig.
               Der Herr hebe sein Angesicht über dich
               und gebe dir Frieden.
               Amen.
               """,
               text_en: """
               The Lord bless thee, and keep thee:
               the Lord make his face shine upon thee,
               and be gracious unto thee:
               the Lord lift up his countenance upon thee,
               and give thee peace.
               Amen.
               """),
        Prayer(id: "credo", category: "grund", title_de: "Glaubensbekenntnis", title_en: "Apostles' Creed",
               source_de: "Apostolisches Glaubensbekenntnis", source_en: "Traditional",
               text_de: """
               Ich glaube an Gott, den Vater, den Allmächtigen, den Schöpfer des Himmels und der Erde.

               Und an Jesus Christus, seinen eingeborenen Sohn, unsern Herrn, empfangen durch den Heiligen Geist, geboren von der Jungfrau Maria, gelitten unter Pontius Pilatus, gekreuzigt, gestorben und begraben, hinabgestiegen in das Reich des Todes, am dritten Tage auferstanden von den Toten, aufgefahren in den Himmel; er sitzt zur Rechten Gottes, des allmächtigen Vaters; von dort wird er kommen, zu richten die Lebenden und die Toten.

               Ich glaube an den Heiligen Geist, die heilige christliche Kirche, Gemeinschaft der Heiligen, Vergebung der Sünden, Auferstehung der Toten und das ewige Leben.
               Amen.
               """,
               text_en: """
               I believe in God, the Father almighty, maker of heaven and earth.

               And in Jesus Christ, his only Son, our Lord, who was conceived by the Holy Spirit, born of the Virgin Mary, suffered under Pontius Pilate, was crucified, died, and was buried; he descended into hell; the third day he rose again from the dead; he ascended into heaven, and sits at the right hand of God the Father almighty; from thence he shall come to judge the living and the dead.

               I believe in the Holy Spirit, the holy Christian church, the communion of saints, the forgiveness of sins, the resurrection of the body, and the life everlasting.
               Amen.
               """),
        Prayer(id: "gelassenheit", category: "sorgen", title_de: "Gebet um Gelassenheit", title_en: "Serenity Prayer",
               source_de: "Bekanntes Kurzgebet", source_en: "Well-known short prayer",
               text_de: """
               Gott, gib mir die Gelassenheit,
               Dinge hinzunehmen, die ich nicht ändern kann,
               den Mut, Dinge zu ändern, die ich ändern kann,
               und die Weisheit, das eine vom anderen zu unterscheiden.
               Amen.
               """,
               text_en: """
               God, grant me the serenity
               to accept the things I cannot change,
               courage to change the things I can,
               and wisdom to know the difference.
               Amen.
               """),
        Prayer(id: "angst", category: "sorgen", title_de: "Wenn ich Angst habe", title_en: "When I am afraid",
               source_de: "Freies Gebet", source_en: "Free prayer",
               text_de: """
               Herr, mir ist eng ums Herz.
               Du kennst meine Sorgen, auch die, für die ich keine Worte habe.
               Ich lege sie jetzt in deine Hände.
               Sei du mein Hirte, wenn ich nicht weiterweiß,
               und schenk mir Ruhe für diesen Moment.
               Amen.
               """,
               text_en: """
               Lord, my heart feels tight.
               You know my worries, even those I have no words for.
               I place them in your hands now.
               Be my shepherd when I don't know the way,
               and give me peace for this moment.
               Amen.
               """),
        Prayer(id: "dank", category: "dank", title_de: "Danke für heute", title_en: "Thank you for today",
               source_de: "Freies Gebet", source_en: "Free prayer",
               text_de: """
               Guter Gott, danke für diesen Tag.
               Danke für die Menschen, die mir begegnet sind,
               für das Brot auf meinem Tisch
               und für alles Schöne, das ich oft übersehe.
               Lass mich mit offenen Augen durchs Leben gehen.
               Amen.
               """,
               text_en: """
               Good God, thank you for this day.
               Thank you for the people I met,
               for the bread on my table,
               and for every good thing I so often overlook.
               Let me walk through life with open eyes.
               Amen.
               """),
        Prayer(id: "andere", category: "andere", title_de: "Für einen Menschen", title_en: "For someone I love",
               source_de: "Freies Gebet", source_en: "Free prayer",
               text_de: """
               Herr, ich bringe dir einen Menschen, der mir am Herzen liegt.
               Du weißt, was er gerade braucht – mehr als ich.
               Sei ihm nah, schenk ihm Kraft und Hoffnung,
               und zeig mir, wie ich für ihn da sein kann.
               Amen.
               """,
               text_en: """
               Lord, I bring to you someone close to my heart.
               You know what they need right now – better than I do.
               Be near them, give them strength and hope,
               and show me how I can be there for them.
               Amen.
               """),
        Prayer(id: "nacht", category: "abend", title_de: "Gute Nacht", title_en: "Good night",
               source_de: "Freies Gebet", source_en: "Free prayer",
               text_de: """
               Herr, der Tag ist vorbei.
               Was gut war, nehme ich dankbar an.
               Was schwer war, lege ich bei dir ab.
               Behüte alle, die ich liebe,
               und lass mich ruhig schlafen.
               Amen.
               """,
               text_en: """
               Lord, the day is done.
               What was good, I receive with thanks.
               What was hard, I lay down before you.
               Watch over all those I love,
               and let me sleep in peace.
               Amen.
               """)
    ]

    static func p(_ id: String, _ cat: String, _ tde: String, _ ten: String, _ sde: String, _ sen: String,
                          _ de: String, _ en: String) -> Prayer {
        Prayer(id: id, category: cat, title_de: tde, title_en: ten, source_de: sde, source_en: sen, text_de: de, text_en: en)
    }

    static let more: [Prayer] = [
        // Morgen
        p("morgen2", "morgen", "Guten Morgen, Gott", "Good morning, God", "Freies Gebet · 1 Min.", "Free prayer · 1 min",
          "Guten Morgen, Gott.\nDanke, dass ich aufwachen durfte.\nGeh du mit mir in diesen Tag,\nin alles, was ich tue, und zu allen, die ich treffe.\nLass mich heute ein bisschen von deiner Liebe weitergeben.\nAmen.",
          "Good morning, God.\nThank you that I could wake up.\nGo with me into this day,\ninto everything I do and to everyone I meet.\nLet me pass on a little of your love today.\nAmen."),
        p("morgen3", "morgen", "Für einen neuen Tag", "For a new day", "Freies Gebet · 1 Min.", "Free prayer · 1 min",
          "Herr, dieser Tag liegt noch unberührt vor mir.\nIch weiß nicht, was er bringt – du weißt es.\nGib mir einen klaren Kopf für meine Arbeit,\nein offenes Herz für die Menschen\nund Geduld, wenn etwas schiefgeht.\nAmen.",
          "Lord, this day lies untouched before me.\nI don't know what it will bring – you do.\nGive me a clear mind for my work,\nan open heart for people\nand patience when things go wrong.\nAmen."),
        p("morgen4", "morgen", "Kurzes Morgengebet", "Short morning prayer", "Zum Aufstehen", "On waking",
          "Herr, in deine Hände lege ich diesen Tag.\nSegne mich und alle, die ich liebe.\nAmen.",
          "Lord, into your hands I place this day.\nBless me and all whom I love.\nAmen."),
        // Abend
        p("abend3", "abend", "Müde bin ich, geh zur Ruh", "Tired now, I go to rest", "Luise Hensel, 1817", "Luise Hensel, 1817",
          "Müde bin ich, geh zur Ruh,\nschließe beide Äuglein zu;\nVater, lass die Augen dein\nüber meinem Bette sein.\nAmen.",
          "Tired now, I go to rest,\nclose my eyes and lay my head;\nFather, let your loving eye\nwatch above my little bed.\nAmen."),
        p("abend4", "abend", "Rückblick auf den Tag", "Looking back on the day", "Freies Gebet · 3 Min.", "Free prayer · 3 min",
          "Gott, ich schaue zurück auf diesen Tag.\nDanke für das, was gelungen ist.\nVergib mir, wo ich ungeduldig oder lieblos war.\nWas offen geblieben ist, lege ich in deine Hand.\nMorgen ist ein neuer Anfang.\nAmen.",
          "God, I look back on this day.\nThank you for what went well.\nForgive me where I was impatient or unkind.\nWhat is still unfinished I place in your hand.\nTomorrow is a new beginning.\nAmen."),
        p("abend5", "abend", "Wenn ich nicht schlafen kann", "When I can't sleep", "Freies Gebet", "Free prayer",
          "Herr, meine Gedanken drehen sich im Kreis.\nNimm mir ab, was mich wach hält.\nDu schläfst und schlummerst nicht – du passt auf.\nDarum darf ich loslassen und ruhig werden.\nAmen.",
          "Lord, my thoughts are going round in circles.\nTake from me what keeps me awake.\nYou neither slumber nor sleep – you keep watch.\nSo I can let go and be still.\nAmen."),
        // Dank
        p("dank2", "dank", "Lobe den Herrn, meine Seele", "Bless the Lord, O my soul", "Psalm 103", "Psalm 103",
          "Lobe den HERRN, meine Seele,\nund was in mir ist, seinen heiligen Namen!\nLobe den HERRN, meine Seele,\nund vergiß nicht, was er dir Gutes getan hat.\nAmen.",
          "Bless the LORD, O my soul:\nand all that is within me, bless his holy name.\nBless the LORD, O my soul,\nand forget not all his benefits.\nAmen."),
        p("dank3", "dank", "Danke für die Menschen", "Thank you for the people", "Freies Gebet", "Free prayer",
          "Gott, danke für die Menschen in meinem Leben:\nfür die, die mich lieben,\nfür die, die mich herausfordern,\nund für die, die mir heute begegnet sind.\nSegne sie alle.\nAmen.",
          "God, thank you for the people in my life:\nfor those who love me,\nfor those who challenge me,\nand for those I met today.\nBless them all.\nAmen."),
        p("dank4", "dank", "Danke für mein Zuhause", "Thank you for my home", "Freies Gebet", "Free prayer",
          "Danke, Gott, für ein Dach über dem Kopf,\nfür warmes Wasser, Essen und ein Bett.\nLass mich nie vergessen, dass das nicht selbstverständlich ist,\nund zeig mir, wie ich teilen kann.\nAmen.",
          "Thank you, God, for a roof over my head,\nfor warm water, food and a bed.\nLet me never forget that this is not to be taken for granted,\nand show me how I can share.\nAmen."),
        // Sorgen
        p("psalm23", "sorgen", "Der gute Hirte", "The good shepherd", "Psalm 23", "Psalm 23",
          "Der HERR ist mein Hirte; mir wird nichts mangeln.\nEr weidet mich auf einer grünen Aue und führet mich zum frischen Wasser.\nEr erquicket meine Seele; er führet mich auf rechter Straße um seines Namens willen.\nUnd ob ich schon wanderte im finstern Tal, fürchte ich kein Unglück; denn du bist bei mir, dein Stecken und Stab trösten mich.\nDu bereitest vor mir einen Tisch im Angesicht meiner Feinde. Du salbest mein Haupt mit Öl und schenkest mir voll ein.\nGutes und Barmherzigkeit werden mir folgen mein Leben lang, und ich werde bleiben im Hause des HERRN immerdar.",
          "The LORD is my shepherd; I shall not want.\nHe maketh me to lie down in green pastures: he leadeth me beside the still waters.\nHe restoreth my soul: he leadeth me in the paths of righteousness for his name's sake.\nYea, though I walk through the valley of the shadow of death, I will fear no evil: for thou art with me; thy rod and thy staff they comfort me.\nThou preparest a table before me in the presence of mine enemies: thou anointest my head with oil; my cup runneth over.\nSurely goodness and mercy shall follow me all the days of my life: and I will dwell in the house of the LORD for ever."),
        p("sorgen3", "sorgen", "Wenn alles zu viel wird", "When it all gets too much", "Freies Gebet", "Free prayer",
          "Gott, mir wächst alles über den Kopf.\nIch weiß nicht, wo ich anfangen soll.\nHilf mir, einen Schritt nach dem anderen zu gehen.\nNimm mir die Last ab, die ich nicht tragen muss,\nund gib mir Kraft für das, was heute dran ist.\nAmen.",
          "God, everything is too much for me.\nI don't know where to begin.\nHelp me take one step at a time.\nTake from me the burden I don't have to carry,\nand give me strength for what today needs.\nAmen."),
        p("sorgen4", "sorgen", "Bei Krankheit", "In sickness", "Freies Gebet", "Free prayer",
          "Herr, mein Körper ist schwach und ich habe Angst.\nDu kennst meine Schmerzen.\nSchenk Ärzten und Pflegenden Weisheit,\nmir Geduld und dein Heil.\nHalte mich, auch wenn ich mich selbst nicht halten kann.\nAmen.",
          "Lord, my body is weak and I am afraid.\nYou know my pain.\nGive doctors and nurses wisdom,\nand give me patience and your healing.\nHold me, even when I cannot hold myself.\nAmen."),
        // Kraft & Mut
        p("kraft1", "kraft", "Für Arbeit und Alltag", "For work and everyday life", "Freies Gebet", "Free prayer",
          "Herr, segne die Arbeit meiner Hände.\nGib mir Fleiß und Freude, wo es schwer ist,\nEhrlichkeit im Umgang mit anderen\nund das Vertrauen, dass du für mich sorgst.\nAmen.",
          "Lord, bless the work of my hands.\nGive me diligence and joy where it is hard,\nhonesty in dealing with others\nand trust that you care for me.\nAmen."),
        p("kraft2", "kraft", "Vor einer schweren Entscheidung", "Before a difficult decision", "Freies Gebet", "Free prayer",
          "Gott, ich stehe vor einer Entscheidung und sehe den Weg nicht klar.\nSchenk mir Ruhe, um gut nachzudenken,\nMenschen, die mir ehrlich raten,\nund den Mut, dann auch loszugehen.\nAmen.",
          "God, I face a decision and cannot see the way clearly.\nGive me calm to think well,\npeople who advise me honestly,\nand the courage to set out.\nAmen."),
        p("kraft3", "kraft", "Gib mir Mut", "Give me courage", "nach Josua 1,9", "after Joshua 1:9",
          "Herr, du hast gesagt: Sei getrost und unverzagt, denn ich bin mit dir.\nDarauf verlasse ich mich heute.\nWo ich Angst habe, sei du mein Mut.\nWo ich schwach bin, sei du meine Kraft.\nAmen.",
          "Lord, you said: be strong and of good courage, for I am with you.\nI rely on that today.\nWhere I am afraid, be my courage.\nWhere I am weak, be my strength.\nAmen."),
        // Vergebung
        p("verg1", "vergebung", "Schaffe in mir ein reines Herz", "Create in me a clean heart", "Psalm 51", "Psalm 51",
          "Schaffe in mir, Gott, ein reines Herz\nund gib mir einen neuen, gewissen Geist.\nAmen.",
          "Create in me a clean heart, O God;\nand renew a right spirit within me.\nAmen."),
        p("verg2", "vergebung", "Vergib mir", "Forgive me", "Freies Gebet", "Free prayer",
          "Gott, ich habe Fehler gemacht und andere verletzt.\nEs tut mir leid.\nVergib mir und hilf mir, es wiedergutzumachen, wo ich kann.\nDanke, dass du mir immer wieder einen neuen Anfang schenkst.\nAmen.",
          "God, I have made mistakes and hurt others.\nI am sorry.\nForgive me and help me to make things right where I can.\nThank you for giving me a new beginning again and again.\nAmen."),
        p("verg3", "vergebung", "Ich will vergeben", "I want to forgive", "Freies Gebet", "Free prayer",
          "Herr, jemand hat mir weh getan, und es fällt mir schwer zu vergeben.\nDu kennst meine Wut und meine Enttäuschung.\nHilf mir, loszulassen, damit sie mich nicht mehr festhält.\nSegne auch diesen Menschen.\nAmen.",
          "Lord, someone has hurt me and it is hard to forgive.\nYou know my anger and my disappointment.\nHelp me to let go, so that it no longer holds me.\nBless this person too.\nAmen."),
        // Für andere
        p("andere2", "andere", "Für meine Familie", "For my family", "Freies Gebet", "Free prayer",
          "Gott, ich bitte dich für meine Familie.\nBehüte jeden Einzelnen,\nschenk uns Geduld miteinander\nund Liebe, die auch Streit übersteht.\nAmen.",
          "God, I pray for my family.\nProtect each one of us,\ngive us patience with one another\nand a love that outlasts every quarrel.\nAmen."),
        p("andere3", "andere", "Für Kranke", "For the sick", "Freies Gebet", "Free prayer",
          "Herr, ich denke an alle, die krank sind,\nim Krankenhaus liegen oder Schmerzen haben.\nSei ihnen nahe, schenk Heilung und Trost\nund Menschen, die für sie da sind.\nAmen.",
          "Lord, I think of all who are sick,\nin hospital or in pain.\nBe close to them, give healing and comfort\nand people who are there for them.\nAmen."),
        p("frieden", "andere", "Mach mich zum Werkzeug deines Friedens", "Make me an instrument of your peace", "nach Franz von Assisi", "after Francis of Assisi",
          "Herr, mach mich zu einem Werkzeug deines Friedens:\ndass ich Liebe bringe, wo man sich hasst,\nVergebung, wo man beleidigt,\nVerbindung, wo Streit ist,\nHoffnung, wo Verzweiflung quält,\nLicht, wo Dunkelheit ist,\nund Freude, wo Traurigkeit wohnt.\nAmen.",
          "Lord, make me an instrument of your peace:\nwhere there is hatred, let me sow love;\nwhere there is injury, pardon;\nwhere there is discord, union;\nwhere there is despair, hope;\nwhere there is darkness, light;\nand where there is sadness, joy.\nAmen."),
        // Tisch
        p("tisch2", "tisch", "Komm, Herr Jesus", "Come, Lord Jesus", "Traditionelles Tischgebet", "Traditional grace",
          "Komm, Herr Jesus, sei du unser Gast\nund segne, was du uns bescheret hast.\nAmen.",
          "Come, Lord Jesus, be our guest,\nand let these gifts to us be blessed.\nAmen."),
        p("tisch3", "tisch", "Jedes Tierlein hat sein Essen", "Every creature has its food", "Traditionelles Kindergebet", "Traditional children's grace",
          "Jedes Tierlein hat sein Essen,\njedes Blümlein trinkt von dir.\nHast auch unser nicht vergessen,\nlieber Gott, wir danken dir.\nAmen.",
          "Every creature has its food,\nevery flower drinks from you.\nYou have not forgotten us,\ndear God, we thank you too.\nAmen."),
        p("tisch4", "tisch", "Nach dem Essen", "After the meal", "nach Psalm 106", "after Psalm 106",
          "Danket dem HERRN; denn er ist freundlich,\nund seine Güte währet ewiglich.\nAmen.",
          "O give thanks unto the LORD; for he is good:\nfor his mercy endureth for ever.\nAmen."),
        // Grundgebete
        p("jesusgebet", "grund", "Jesusgebet", "The Jesus Prayer", "Altes Gebet der Ostkirche", "Ancient prayer of the Eastern church",
          "Herr Jesus Christus, Sohn Gottes,\nerbarme dich meiner.",
          "Lord Jesus Christ, Son of God,\nhave mercy on me.")
    ]

    static var everything: [Prayer] { RealPrayers.all }

    static func of(_ c: PrayerCategory) -> [Prayer] { everything.filter { $0.cat == c } }

    static func ofTheDay(_ date: Date = Date()) -> Prayer {
        let list = everything
        let n = VerseStore.dayNumber(date)
        return list[((n % list.count) + list.count) % list.count]
    }
}

/// Eigene Gebete, nur auf diesem iPhone gespeichert.
struct OwnPrayer: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var text: String
}
