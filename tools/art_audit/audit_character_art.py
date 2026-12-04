# Auditoria de arte de personagens (batalhao do jogador e inimigos), so leitura. Classe sem sheet 4x4
# aparece em batalha com o sheet de 3 quadros do Fubing (BattleUnit3D): conta como arte faltando.
# Para cada UnitClassData (.tres) em eras/: quais texturas estao ligadas (sprite do mapa, retrato,
# sheet 4x4 de batalha, retrato de dialogo), se o arquivo existe e quem usa a classe (esquadroes do
# jogador / inimigos, lidos dos SquadData nos .tres). Saida: Markdown no stdout.
# Uso (na raiz do repositorio): python3 -I tools/art_audit/audit_character_art.py > relatorio.md
import os, re, glob, collections

ROOT = os.getcwd()
FIELDS = [("anim_sheet_4x4", "Sheet 4x4 (batalha)"), ("sprite_texture", "Sprite do mapa"),
          ("portrait_texture", "Retrato (cartas/HUD)"), ("dialogue_portrait_texture", "Retrato de dialogo")]


def res_path(p):
    return os.path.join(ROOT, p.replace("res://", "")) if p.startswith("res://") else p


def parse(path):
    txt = open(path, encoding="utf-8").read()
    ext = {m.group(2): m.group(1) for m in re.finditer(r'\[ext_resource[^\]]*path="([^"]+)"[^\]]*id="([^"]+)"', txt)}
    sections, cur = [], None
    for line in txt.splitlines():
        m = re.match(r'\[(sub_resource|resource|gd_resource)([^\]]*)\]', line)
        if m:
            sid = re.search(r'id="([^"]+)"', m.group(2))
            cur = {"kind": m.group(1), "id": sid.group(1) if sid else "", "head": m.group(2), "body": []}
            sections.append(cur)
        elif cur is not None:
            cur["body"].append(line)
    return txt, ext, sections


classes = {}       # path -> {"name","era","fields":{field:(path,exists)}}
for path in glob.glob(os.path.join(ROOT, "eras/**/*.tres"), recursive=True):
    txt, ext, secs = parse(path)
    if 'script_class="UnitClassData"' not in txt.split("\n", 1)[0]:
        continue
    body = "\n".join(next(s for s in secs if s["kind"] == "resource")["body"])
    name = re.search(r'display_name = "([^"]*)"', body)
    info = {"name": name.group(1) if name else os.path.basename(path), "era": path.split("/eras/")[1].split("/")[0], "fields": {}}
    for field, _ in FIELDS:
        m = re.search(r'^%s = ExtResource\("([^"]+)"\)' % field, body, re.M)
        tex = ext.get(m.group(1), "") if m else ""
        info["fields"][field] = (tex, bool(tex) and os.path.exists(res_path(tex)))
    classes["res://" + os.path.relpath(path, ROOT)] = info

usage = collections.defaultdict(set)   # class path -> {"jogador","inimigo",...}
for path in glob.glob(os.path.join(ROOT, "eras/**/*.tres"), recursive=True):
    txt, ext, secs = parse(path)
    by_id = {s["id"]: s for s in secs if s["id"]}
    for s in secs:
        body = "\n".join(s["body"])
        um = re.search(r'^units = (.*)$', body, re.M)
        if not um:
            continue
        fac = re.search(r'faction = "([^"]+)"', body)
        who = {"player": "jogador", "enemy": "inimigo"}.get(fac.group(1) if fac else "player", fac.group(1) if fac else "jogador")
        for uid in re.findall(r'SubResource\("([^"]+)"\)', um.group(1)):
            u = by_id.get(uid)
            cm = re.search(r'class_data = ExtResource\("([^"]+)"\)', "\n".join(u["body"])) if u else None
            if cm and cm.group(1) in ext:
                usage[ext[cm.group(1)]].add(who)

shared = collections.Counter(c["fields"][f][0] for c in classes.values() for f, _ in FIELDS if c["fields"][f][0])
print("# Auditoria de arte de personagens\n")
print("Gerado por `tools/art_audit/audit_character_art.py`. ✔ = arte própria; ≈N = arte genérica do arquétipo (o mesmo arquivo em N classes); ✖ = sem textura (sheet de batalha cai no Fubing de 3 quadros); ⚠ = caminho ligado mas arquivo ausente.\n")
for era in sorted({c["era"] for c in classes.values()}):
    rows = sorted((p, c) for p, c in classes.items() if c["era"] == era)
    print("## %s\n" % era)
    print("| Classe | Uso | " + " | ".join(l for _, l in FIELDS) + " |")
    print("|---|---|" + "---|" * len(FIELDS))
    for p, c in rows:
        marks = []
        for f, _ in FIELDS:
            tex, ok = c["fields"][f]
            marks.append(("✔" if shared[tex] <= 1 else "≈%d" % shared[tex]) if ok else ("⚠ `%s`" % os.path.basename(tex) if tex else "✖"))
        print("| %s (`%s`) | %s | %s |" % (c["name"], os.path.basename(p)[:-5], ", ".join(sorted(usage.get(p, []))) or "—", " | ".join(marks)))
    print()
missing = [(c["era"], c["name"], ", ".join(sorted(usage[p])), l + ("" if not c["fields"][f][1] else " (genérica)"))
           for p, c in classes.items() for f, l in FIELDS
           if usage.get(p) and (not c["fields"][f][1] or shared[c["fields"][f][0]] > 1)]
print("## Faltando arte própria em classes usadas em batalhões (%d itens)\n" % len(missing))
for era, name, who, label in sorted(missing):
    print("- %s — %s (%s): %s" % (era, name, who, label))
