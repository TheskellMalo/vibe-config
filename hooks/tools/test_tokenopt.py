#!/usr/bin/env python3
"""Tests du portage TokenOPT (adaptation caveman -> Vibe) + mesure avant/apres.

Lancer via : bash -c 'python3 ~/.vibe/hooks/tools/test_tokenopt.py'
(hooks en /mnt/c/vibe-hooks ; python3 dispo sous Git Bash, pas sous PowerShell natif)

1. Tests unitaires des hooks (subprocess, payloads simules) :
   - pre_agent : vide, normal, stop, ultra, reactivation
   - post_tool : vide, invalide, court (pass through), gros (compresse), ligne unique
2. Validation de hooks.toml (tomllib) + fichiers references existent.
3. Mesure avant/apres sur les vrais journals (~/.vibe/logs) : somme des tailles des
   sorties d'outils > 500 cars, avant vs apres trim_text().
"""
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.realpath(__file__))
HOOKS = os.path.dirname(HERE)
VIBE = os.path.dirname(HOOKS)
sys.path.insert(0, HERE)
from tokenopt_trim_lib import trim_text, SEUIL  # noqa: E402

TOKENOPT = os.path.join(HOOKS, "tokenopt.sh")
TRIM = os.path.join(HOOKS, "tokenopt-trim.sh")
MODE_FILE = os.path.join(HOOKS, ".tokenopt-mode")

results = []


def check(name, ok, detail=""):
    results.append((name, ok, detail))
    print(f"{'OK ' if ok else 'FAIL'} {name} {detail}")


def run_hook(script, payload):
    p = subprocess.run(["bash", script], input=payload, capture_output=True, text=True, timeout=30)
    return p.returncode, p.stdout


def pre_agent(prompt):
    payload = json.dumps({"hook_event_name": "pre_agent", "prompt": prompt, "cwd": "/tmp"})
    return run_hook(TOKENOPT, payload)

def post_tool(text, tool="file_system.bash"):
    payload = json.dumps({
        "hook_event_name": "post_tool", "tool_name": tool, "tool_status": "success",
        "tool_output_text": text,
    })
    return run_hook(TRIM, payload)


# ---------- 1. tests unitaires ----------
# sauvegarde du flag utilisateur (le test ne doit pas reset le mode choisi)
saved_mode = open(MODE_FILE, "r", encoding="utf-8").read() if os.path.exists(MODE_FILE) else None
if os.path.exists(MODE_FILE):
    os.remove(MODE_FILE)

rc, out = pre_agent("")
d = json.loads(out) if out.strip() else {}
ctx0 = d.get("hook_specific_output", {}).get("additional_context", "")
check("pre_agent prompt vide -> injecte quand meme (mode par defaut)", rc == 0 and "TokenOPT ON" in ctx0, f"rc={rc} len={len(ctx0)}")

rc, out = pre_agent("bonjour, analyse ce depot")
d = json.loads(out) if out.strip() else {}
ctx = d.get("hook_specific_output", {}).get("additional_context", "")
check("pre_agent mode full par defaut injecte le contexte", "TokenOPT ON" in ctx and "TheSkell" in ctx, f"len={len(ctx)}")
import tokenopt_voice as tv  # noqa: E402
check("mode par defaut = full (flag absent ou full)", tv.read_mode() == "full")

rc, out = pre_agent("passe en caveman ultra stp")
ctx = json.loads(out).get("hook_specific_output", {}).get("additional_context", "") if out.strip() else ""
check("pre_agent ultra -> contexte ULTRA", "ULTRA" in ctx, f"len={len(ctx)}")
check("flag mode = ultra", open(MODE_FILE).read() == "ultra")

rc, out = pre_agent("stop tokenopt")
check("pre_agent stop -> plus d'injection", rc == 0 and out == "", f"out={out[:60]!r}")
check("flag mode = off", open(MODE_FILE).read() == "off")

rc, out = pre_agent("on continue")
check("mode off persiste (rien injecte)", out == "")

rc, out = pre_agent("/caveman")
ctx = json.loads(out).get("hook_specific_output", {}).get("additional_context", "") if out.strip() else ""
check("reactivation /caveman -> full", "TokenOPT ON" in ctx and open(MODE_FILE).read() == "full")

# regression revue multi-modeles : simples mentions ne changent pas le mode
pre_agent("/caveman")  # full
rc, out = pre_agent("explique-moi le hook tokenopt stp")
check("mention 'tokenopt' seule -> pas de reecriture de flag", open(MODE_FILE).read() == "full")
rc, out = pre_agent("ecran ultra wide et mega projet")
check("faux positifs ultra/mega -> flag inchange", open(MODE_FILE).read() == "full")
rc, out = pre_agent("desactiver tokenopt")
check("'desactiver tokenopt' -> off (infinitif)", rc == 0 and out == "" and open(MODE_FILE).read() == "off")
pre_agent("/caveman")

rc, out = run_hook(TOKENOPT, "pas du json {{{")
check("pre_agent payload invalide -> fail open", rc == 0 and out == "")

# fusion hooks (2026-12-14) : blocage des demandes redondantes (ex-hook Token Optimization)
rc, out = pre_agent("audit complet de tout")
check("blocage 'audit complet' -> deny", rc == 0 and '"deny"' in out, f"out={out[:60]!r}")
rc, out = pre_agent("interroger tous les sous-agents")
check("blocage 'tous les sous-agents' -> deny", rc == 0 and '"deny"' in out)
check("blocage ne touche pas le flag", open(MODE_FILE).read() == "full")
rc, out = pre_agent("aide-moi a maintenir le hook token-optimization")
check("bypass maintenance hook -> injection normale", rc == 0 and '"deny"' not in out and "TokenOPT ON" in out)

rc, out = post_tool("petit texte")
check("post_tool court -> pass through", rc == 0 and out == "")

rc, out = run_hook(TRIM, "###invalide###")
check("post_tool payload invalide -> fail open", rc == 0 and out == "")

rc, out = post_tool("")
check("post_tool sans texte -> pass through", rc == 0 and out == "")

gros = ("ligne banale %d\n" % 0) * 1
big = "".join(f"ligne banale numero {i} sans interet\n" for i in range(20000))
big += "Error: echec critique dans src/main.py ligne 42\nreturncode: 1\n"
rc, out = post_tool(big)
d = json.loads(out) if out.strip() else {}
reason = d.get("reason", "")
check("post_tool gros texte -> deny + compresse", d.get("decision") == "deny" and len(reason) < 8000,
      f"{len(big)} -> {len(reason)} cars")
check("marqueur [tokenopt-trim] present", "[tokenopt-trim]" in reason)
check("ligne d'erreur conservee", "Error: echec critique" in reason and "returncode: 1" in reason)

ligne_unique = "x" * 600000
rc, out = post_tool(ligne_unique)
d = json.loads(out) if out.strip() else {}
check("post_tool ligne unique 600k -> tronquee", d.get("decision") == "deny" and len(d.get("reason", "")) < 10000,
      f"-> {len(d.get('reason', ''))} cars")

# regression revue multi-modeles : n <= HEAD+TAIL -> None (jamais plus long que l'entree)
moyen = "".join(f"ligne {i} " + "x" * 150 + "\n" for i in range(39)) + "resultat final ligne 39\n"
tr = trim_text(moyen)
check("trim 40 lignes > seuil -> None (tete+queue couvrent tout)", tr is None, f"len={len(moyen)}")

# regression : queue conservee quand compression a lieu (n > HEAD+TAIL)
grand = "".join(f"ligne {i} " + "y" * 150 + "\n" for i in range(60)) + "resultat final ligne 60\n"
tr = trim_text(grand)
check("trim 61 lignes -> compresse et queue conservee", tr is not None and "resultat final ligne 60" in tr and len(tr) < len(grand),
      f"len={len(grand)} -> {len(tr) if tr else 0}")

# regression : erreur tardive (position decisive > MID_HEAD) conservee
log = "".join(f"log {i} " + "z" * 100 + "\n" for i in range(200))
log += "".join(f"WARNING w{i} chemin /tmp/f{i}.log\n" for i in range(150))  # 150 lignes decisives
log += "CRITICAL: ERR_42 en fin de log\n"
tr = trim_text(log)
check("trim erreur tardive conservee (40 dernieres decisives)", tr is not None and "CRITICAL: ERR_42" in tr)

# regression : JSON valide jamais tronque
js = json.dumps({"cle" + str(i): "valeur " * 50 for i in range(200)})  # > 4000 cars, JSON valide
check("trim JSON valide -> None", trim_text(js) is None, f"len={len(js)}")

# regression : garde finale, jamais plus long que l'entree
t = "".join(f"ligne decisive erreur {i} /chemin/f{i}.py\n" for i in range(500))  # tout decisif
tr = trim_text(t)
check("trim tout-decisif -> None si pas plus court", tr is None or len(tr) < len(t))

# regression revue : n <= HEAD -> pas de compression (evite sortie plus longue que l'entree)
petit_mais_dense = "".join("l" * 207 + "\n" for _ in range(20))  # 4180 cars, 20 lignes
check("trim 20 lignes denses -> None (tete couvre tout)", trim_text(petit_mais_dense) is None)

# regression revue : chemin Windows C:\... detecte comme ligne decisive
ligne_win = "sortie sans mot cle C:\\Users\\x\\fichier.txt sans extension connue\n"
check("trim detecte chemin Windows C:\\...", bool(__import__("tokenopt_trim_lib", fromlist=["RE_CHEMIN"]).RE_CHEMIN.search(ligne_win)))

# regression revue : RE_OFF couvre les formulations naturelles d'arret
for p in ["desactive tokenopt stp", "arrête le mode caveman", "stoppe tokenopt", "tokenopt off"]:
    rc, out = pre_agent(p)
    check(f"pre_agent '{p}' -> off", rc == 0 and out == "" and open(MODE_FILE).read() == "off")
rc, out = pre_agent("/caveman")  # remet full pour la suite
check("reactivation apres off", open(MODE_FILE).read() == "full")

# regression 2026-12-14 : le vrai payload Vibe pre_agent passe user_content (liste de blocs)
payload_uc = json.dumps({"hook_event_name": "pre_agent_turn",
                         "user_content": [{"text": "stoppe tokenopt"}]})
rc, out = run_hook(TOKENOPT, payload_uc)
check("payload reel user_content 'stoppe tokenopt' -> off", rc == 0 and open(MODE_FILE).read() == "off" and out == "", open(MODE_FILE).read())
rc, out = pre_agent("/caveman")  # remet full pour la suite
check("reactivation apres off (user_content)", open(MODE_FILE).read() == "full")

# ---------- 2. validation hooks.toml ----------
import tomllib  # noqa: E402
with open(os.path.join(VIBE, "hooks.toml"), "rb") as f:
    cfg = tomllib.load(f)
names = {h["name"]: h for h in cfg.get("hooks", [])}
check("hooks.toml valide, 3 hooks", set(names) == {"TokenOPT", "TokenOPT Trim", "ConfigGuard"}, str(list(names)))
for n, h in names.items():
    script = h["command"].split()[-1]
    local = script.replace("/mnt/c/vibe-hooks", HOOKS)
    check(f"commande de '{n}' -> fichier existe", os.path.exists(local), script)
check("TokenOPT est pre_agent", names["TokenOPT"]["type"] == "pre_agent")
check("TokenOPT Trim est post_tool", names["TokenOPT Trim"]["type"] == "post_tool")
check("ConfigGuard est pre_agent", names["ConfigGuard"]["type"] == "pre_agent")

# ---------- 3. mesure avant/apres sur les vrais journals ----------
import glob  # noqa: E402

logs = glob.glob(os.path.join(VIBE, "logs", "**", "*.jsonl"), recursive=True)
KEY_RE = ("tool", "output", "result", "stdout", "stderr", "content")
texts = []


def walk(obj, path):
    if isinstance(obj, dict):
        for k, v in obj.items():
            walk(v, path + "/" + str(k))
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            walk(v, path + f"[{i}]")
    elif isinstance(obj, str) and len(obj) > 500:
        if any(t in path.lower() for t in KEY_RE):
            texts.append(obj)


for fp in logs:
    with open(fp, "r", encoding="utf-8", errors="replace") as f:
        for line in f:
            line = line.strip()
            if not line.startswith("{"):
                continue
            try:
                walk(json.loads(line), "")
            except Exception:
                pass

avant = sum(len(t) for t in texts)
apres = sum(len(trim_text(t) or t) for t in texts)
n_trim = sum(1 for t in texts if trim_text(t) is not None)
print(f"\nMESURE avant/apres sur {len(logs)} fichiers journal ({len(texts)} sorties d'outils > 500 cars) :")
print(f"  avant : {avant:,} caracteres (~{avant//4:,} tokens)")
print(f"  apres : {apres:,} caracteres (~{apres//4:,} tokens)")
print(f"  reduction : {100*(avant-apres)/avant:.1f}%  ({n_trim}/{len(texts)} sorties compressees, seuil={SEUIL} cars)")
top = sorted(texts, key=len, reverse=True)[:5]
for t in top:
    tr = trim_text(t)
    print(f"  top: {len(t):>9,} -> {len(tr) if tr else len(t):>7,} cars")

# ---------- restauration du flag utilisateur ----------
if saved_mode is not None:
    with open(MODE_FILE, "w", encoding="utf-8") as f:
        f.write(saved_mode)
else:
    try:
        os.remove(MODE_FILE)
    except OSError:
        pass

# ---------- verdict ----------
fails = [r for r in results if not r[1]]
print(f"\nVERDICT: {len(results)-len(fails)}/{len(results)} tests OK" + (f", {len(fails)} ECHECS" if fails else " — ALL_OK"))
sys.exit(1 if fails else 0)
