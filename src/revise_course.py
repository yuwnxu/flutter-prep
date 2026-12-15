"""Curriculum overlay: editable lesson blocks, quizzes and exercises for sprint 2."""
import html
import json
import re

FILES = ("foundations", "network", "practice", "reference")
def esc(value):
    return html.escape(str(value), quote=True).replace("&#x27;", "&#39;")

def inline(value):
    s = str(value)
    pattern = r"\x60([^\x60\n]+)\x60|\[([^\]\n]+)\]\((#[A-Za-z0-9-/]+|https://[^\s)]+)\)|\*\*([^*\n]+)\*\*"
    out, start = [], 0
    for m in re.finditer(pattern, s):
        out.append(esc(s[start:m.start()]))
        if m.group(1) is not None:
            out.append("<code>" + esc(m.group(1)) + "</code>")
        elif m.group(4) is not None:
            out.append("<strong>" + esc(m.group(4)) + "</strong>")
        else:
            out.append('<a href="' + esc(m.group(3)) + '">' + esc(m.group(2)) + "</a>")
        start = m.end()
    out.append(esc(s[start:]))
    return "".join(out)

def plain(block):
    if isinstance(block, str):
        return block
    if "code" in block:
        return block["code"] + " " + " ".join(b for _, b in block.get("explain", []))
    if "table" in block:
        t = block["table"]
        return " ".join(t["headers"] + [c for row in t["rows"] for c in row])
    if "checks" in block:
        return " ".join(block["checks"])
    for key in CALLOUTS:
        if key in block:
            return block[key]
    if "list" in block or "steps" in block:
        return " ".join(block.get("list") or block.get("steps"))
    raise ValueError(block)

# Выноски: теория, пример из жизни, совет, предупреждение
CALLOUTS = ("idea", "example", "tip", "warn")

def render(block):
    if isinstance(block, str):
        return "<p>" + inline(block) + "</p>"
    if "code" in block:
        attrs = ' data-file="' + esc(block["file"]) + '"' if block.get("file") else ""
        out = '<pre class="' + esc(block.get("lang", "text")) + '"' + attrs + '><code>' + esc(block["code"].rstrip()) + "</code></pre>"
        if block.get("explain"):
            # разбор кода: фрагмент слева, объяснение простыми словами справа
            out += '<dl class="explain">' + "".join("<dt><code>" + esc(a) + "</code></dt><dd>" + inline(b) + "</dd>" for a, b in block["explain"]) + "</dl>"
        return out
    for key in CALLOUTS:
        if key in block:
            title = '<p class="co-title">' + inline(block["title"]) + "</p>" if block.get("title") else ""
            return '<div class="' + key + '">' + title + "".join("<p>" + inline(x) + "</p>" for x in str(block[key]).split("\n\n")) + "</div>"
    if "list" in block:
        return "<ul>" + "".join("<li>" + inline(x) + "</li>" for x in block["list"]) + "</ul>"
    if "steps" in block:
        return "<ol>" + "".join("<li>" + inline(x) + "</li>" for x in block["steps"]) + "</ol>"
    if "table" in block:
        t = block["table"]
        return "<table><thead><tr>" + "".join("<th>" + inline(c) + "</th>" for c in t["headers"]) + "</tr></thead><tbody>" + "".join("<tr>" + "".join("<td>" + inline(c) + "</td>" for c in row) + "</tr>" for row in t["rows"]) + "</tbody></table>"
    if "checks" in block:
        return '<ul class="task-list">' + "".join('<li><label><input type="checkbox"> ' + inline(c) + '</label></li>' for c in block["checks"]) + "</ul>"
    raise ValueError(block)

def part(p):
    sections = p["sections"]
    body = "\n".join("<h2>" + inline(head) + "</h2>\n" + "\n".join(render(b) for b in blocks) for head, *blocks in sections)
    text = re.sub(r"\s+", " ", " ".join(" ".join([head] + [plain(b) for b in blocks]) for head, *blocks in sections)).strip()
    return dict(id=p["id"], stage=p["stage"], title=p["title"], lead=p["lead"], html=body, text=text,
                hours=p["hours"], nav=p["lead"], toc=[s[0] for s in sections], minutes=max(3, int(len(text.split()) / 160 + .5)))

def revise(data, root):
    load = lambda name: json.loads((root / "src" / name).read_text(encoding="utf-8"))
    plan = load("curriculum_plan.json")
    lessons = [p for name in FILES for p in load("curriculum_" + name + ".json")]
    new = {p["id"]: p for p in lessons}
    old = {p["id"]: p for p in data["parts"]}
    active = {p for ids in plan["order"] for p in ids}
    def legacy(s):
        s = str(s).replace('<a href="#lib-getx">GetX</a>', '<a href="#architecture">DI через конструктор</a>').replace('<a href="#lib-getx">GetX: snackbar</a>', '<a href="#flutter-ui">Уведомления через Flutter</a>')
        for a,b in plan["legacyReplacements"]:
            s = s.replace(a,b)
        for a,b in plan["aliases"].items():
            s = s.replace('href="#'+a+'"','href="#'+b+'"')
        return s
    parts=[]
    for stage, ids in enumerate(plan["order"]):
        for id in ids:
            if id in new:
                p=part(new[id])
            else:
                p=dict(old[id])
                for k in ("html","text","title","lead","nav"):
                    p[k]=legacy(p.get(k,""))
                p["toc"]=[legacy(x) for x in p.get("toc",[])]
                p["hours"]=plan["legacyHours"].get(id,p["hours"])
                p["lead"]=plan["legacyLeads"].get(id,p["lead"])
            p["stage"]=stage
            parts.append(p)
    def keep(x):
        return x["part"] in active and x["part"] not in new and not re.search(r"GetX|GetxController|GetMaterialApp|\bObx\b|\bGet\.(?:put|find|snackbar|offAll|toNamed)\b",json.dumps(x,ensure_ascii=False),re.I)
    quiz=[q for q in data["quiz"] if keep(q)]
    exercises=[e for e in data["exercises"] if keep(e)]
    skills={id:[legacy(x) for x in ss] for id,ss in data["skills"].items() if id in active and id not in new}
    for p in lessons:
        id=p["id"]
        if id not in active:
            continue
        for i,(q,o,a,w) in enumerate(p["questions"],1):
            quiz.append(dict(part=id,q=q,o=o,a=a,w=w,id=f"{id}-{p.get('revision', 'v2')}-{i}"))
        if p["practice"]:
            skills[id]=[e["title"] for e in p["practice"]]
        for i,e in enumerate(p["practice"],1):
            exercises.append(dict(e,id=f"{id}-{p.get('revision', 'v2')}-e{i}",part=id,skill=i,rank=1))
    data.update(parts=parts,quiz=quiz,exercises=exercises,skills=skills,stages=plan["stages"],aliases=plan["aliases"])
    assert len({p["id"] for p in parts})==len(parts)
    assert len({q["id"] for q in quiz})==len(quiz)
    assert len({e["id"] for e in exercises})==len(exercises)
    for q in quiz:
        assert q["part"] in active and 0 <= q["a"] < len(q["o"]),q["id"]
    for e in exercises:
        assert e["part"] in active and 1 <= e["skill"] <= len(skills[e["part"]]),e["id"]
        if e["t"]=="fill":
            assert [int(n) for n in re.findall(r"\[\[(\d+)\]\]",e["code"])]==list(range(1,len(e["answers"])+1)),e["id"]
    return data
