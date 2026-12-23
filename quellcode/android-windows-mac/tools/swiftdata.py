"""Liest Daten (Quiz, Aufgaben, Ränge, Kalender-Erklärungen) aus dem Swift-Code der iPhone-App."""
import json, re, sys
ROOT = '/home/claude/jesus/'
OUT = '/home/claude/multi/web/data/'

def lit(s, i):
    """Swift-Stringliteral ab Position i (bei ") lesen → (wert, neue_pos)."""
    assert s[i] == '"'
    i += 1; out = []
    while s[i] != '"':
        if s[i] == '\\':
            n = s[i+1]
            out.append({'n': '\n', 't': '\t', '"': '"', '\\': '\\', "'": "'"}.get(n, n)); i += 2
        else:
            out.append(s[i]); i += 1
    return ''.join(out), i + 1

def value(s, i):
    while s[i] in ' \n\t': i += 1
    if s[i] == '"': return lit(s, i)
    if s[i] == '[':
        i += 1; arr = []
        while True:
            while s[i] in ' \n\t,': i += 1
            if s[i] == ']': return arr, i + 1
            v, i = value(s, i); arr.append(v)
    m = re.match(r'-?\d+', s[i:])
    if m: return int(m.group()), i + len(m.group())
    m = re.match(r'nil|true|false|\.\w+', s[i:])
    if m:
        t = m.group(); return {'nil': None, 'true': True, 'false': False}.get(t, t.lstrip('.')), i + len(t)
    raise ValueError(s[i:i+40])

def calls(s, name, positional=False):
    res = []
    for m in re.finditer(r'\b' + name + r'\(', s):
        i = m.end(); args = {}; pos = []
        try:
            while True:
                while s[i] in ' \n\t,': i += 1
                if s[i] == ')': break
                lm = re.match(r'(\w+):\s*', s[i:])
                if lm and not s[i:].startswith('"'):
                    i += lm.end(); v, i = value(s, i); args[lm.group(1)] = v
                else:
                    v, i = value(s, i); pos.append(v)
            res.append(pos if positional else args)
        except Exception as e:
            pass
    return res

def section(text, start, end_marker='\n    ]'):
    a = text.index(start); b = text.index(end_marker, a); return text[a:b]

quiz_src = open(ROOT + 'App/Quiz.swift').read()
quiz = calls(section(quiz_src, 'static let christ: [QuizQuestion] = ['), 'QuizQuestion')
quiz_raw = quiz
quiz = [dict(id=q['id'], q=q['de'], o=q['optDe'], c=q.get('correct', 0), w=q.get('whereDe', '')) for q in quiz]
quiz_en = [dict(id=q['id'], q=q.get('en', q['de']), o=q.get('optEn', q['optDe']), c=q.get('correct', 0), w=q.get('whereEn', '') or q.get('whereDe', '')) for q in quiz_raw]
grow = open(ROOT + 'App/Views/GrowView.swift').read()
tasks = calls(section(grow, 'static let pool: [GrowTask] = ['), 'GrowTask')
tasks_en = [dict(id=t['id'], k=t['kind'], t=t.get('title_en', t['title_de']), s=t.get('sub_en', t['sub_de']), d=t.get('detail_en', '') or t.get('detail_de', '')) for t in tasks]
tasks = [dict(id=t['id'], k=t['kind'], t=t['title_de'], s=t['sub_de'], d=t.get('detail_de', '')) for t in tasks]
game = open(ROOT + 'App/Game.swift').read()
ranks = calls(section(game, 'static let christ: [Rank] = ['), 'Rank')
ranks_en = [dict(l=r['level'], n=r.get('en', r['de']), d=r.get('descEn', r['descDe']), xp=r['xp']) for r in ranks]
ranks = [dict(l=r['level'], n=r['de'], d=r['descDe'], xp=r['xp']) for r in ranks]
gv = open(ROOT + 'App/Views/GameViews.swift').read()
infos = {}
sec = section(gv, 'static let de: [Int: RankInfo] = [')
for m in re.finditer(r'(\d+): RankInfo\(', sec):
    c = calls(sec[m.start(1) + len(m.group(1)) + 2:], 'RankInfo')[0]
    infos[m.group(1)] = c
for r in ranks: r['info'] = infos.get(str(r['l']))
for r in ranks_en: r['info'] = None
cal = open(ROOT + 'Shared/ChurchCalendar.swift').read()
csec = section(cal, 'static let all: [String: EventDetail] = [')
details = {}; details_en = {}
for m in re.finditer(r'\n\s+"((?:[^"\\]|\\.)*)": d\(', csec):
    key = json.loads('"' + m.group(1) + '"')
    pos = calls(csec[m.end() - 2:], 'd', positional=True)[0]
    details[key] = dict(place=pos[0], story=pos[2], b=pos[4] if len(pos) > 4 else None, c=pos[5] if len(pos) > 5 else None)
    details_en[key] = dict(place=pos[1], story=pos[3], b=pos[4] if len(pos) > 4 else None, c=pos[5] if len(pos) > 5 else None)
gm = open(ROOT + 'App/Views/GamesView.swift').read()
gverses = [dict(t=g['de'], r=g['refDe']) for g in calls(gm, 'GameVerse') if 'de' in g]
gverses_en = [dict(t=g['en'], r=g['refEn']) for g in calls(gm, 'GameVerse') if 'en' in g]
data = dict(quiz=quiz, tasks=tasks, ranks=ranks, calendarDetails=details, gameVerses=gverses)
json.dump(data, open(OUT + 'app_content.json', 'w'), ensure_ascii=False, separators=(',', ':'))
print({k: len(v) for k, v in data.items()})
json.dump(dict(quiz=quiz_en, tasks=tasks_en, ranks=ranks_en, calendarDetails=details_en, gameVerses=gverses_en), open(OUT + 'app_content_en.json', 'w'), ensure_ascii=False, separators=(',', ':'))
print(quiz[1]); print(tasks[0]); print(ranks[0]); print(list(details.items())[0])
