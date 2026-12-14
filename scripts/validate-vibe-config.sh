#!/bin/bash
# validate-vibe-config.sh — valide la config ~/.vibe apres import ou adaptation de skill.
# Usage : bash /mnt/c/vibe-scripts/validate-vibe-config.sh [--tests]
#   --tests : lance aussi la suite hooks/tools/test_tokenopt.py
# Verifie : TOML/JSON, schema officiel config.toml, hooks references, regles
# d'adaptation (CRLF, frontmatter SKILL.md, py_compile), smoke test live des hooks
# pre_agent avec le VRAI format de payload (user_content).
# Sortie : OK/ERREUR par check ; exit 1 si au moins une erreur.
set -u
HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
VIBE="$(dirname "$HERE")"
WIN_PROFILE="$(dirname "$VIBE")"          # /mnt/c/Users/<user>
rc=0
err() { echo "ERREUR: $*"; rc=1; }
ok()  { echo "OK: $*"; }

[ -d "$VIBE" ] || { echo "ERREUR: VIBE_HOME introuvable: $VIBE"; exit 1; }

python3 - "$VIBE" <<'PYEOF'
import glob, json, os, py_compile, re, subprocess, sys, time
vibe = sys.argv[1]
rc = 0
def err(m):
    global rc; rc = 1; print("ERREUR:", m)
def ok(m):
    print("OK:", m)
import tomllib

# --- TOML / JSON ---
for f in sorted(glob.glob(os.path.join(vibe, "*.toml"))):
    try:
        tomllib.load(open(f, "rb")); ok(os.path.basename(f) + " (TOML)")
    except Exception as e:
        err("%s TOML invalide: %r" % (os.path.basename(f), e))
for jf in ("ui_startup_config.json",):
    p = os.path.join(vibe, jf)
    if os.path.exists(p):
        try:
            json.load(open(p, encoding="utf-8")); ok(jf + " (JSON)")
        except Exception as e:
            err("%s JSON invalide: %r" % (jf, e))

# --- schema officiel ---
schema = None
cache = os.path.join(vibe, "cache", "config-schema.json")
if os.path.exists(cache) and time.time() - os.path.getmtime(cache) < 3600:
    try:
        schema = json.load(open(cache, encoding="utf-8")); ok("schema en cache")
    except Exception:
        schema = None
if schema is None:
    exe = os.path.join(os.path.dirname(vibe), ".local", "bin", "vibe.exe")
    if os.path.exists(exe):
        r = subprocess.run([exe, "config", "schema"], capture_output=True, text=True, timeout=90)
        if r.returncode == 0:
            schema = json.loads(r.stdout)
            os.makedirs(os.path.dirname(cache), exist_ok=True)
            json.dump(schema, open(cache, "w", encoding="utf-8"))
            ok("schema regenere via vibe.exe")
        else:
            err("vibe config schema a echoue rc=%d" % r.returncode)
    else:
        err("vibe.exe introuvable: %s (validation schema ignoree)" % exe)
if schema is not None:
    try:
        import jsonschema
        cfg = tomllib.load(open(os.path.join(vibe, "config.toml"), "rb"))
        errs = sorted(jsonschema.Draft7Validator(schema).iter_errors(cfg), key=lambda e: list(e.path))
        if errs:
            for e in errs[:20]:
                err("config.toml schema: %s: %s" % (list(e.path), e.message[:200]))
        else:
            ok("config.toml valide contre le schema officiel")
    except ImportError:
        err("module jsonschema absent -> validation schema ignoree")

# --- hooks declares : fichiers existent ---
try:
    hooks = tomllib.load(open(os.path.join(vibe, "hooks.toml"), "rb")).get("hooks", [])
    for h in hooks:
        script = h["command"].split()[-1].replace("/mnt/c/vibe-hooks", os.path.join(vibe, "hooks"))
        if os.path.exists(script):
            ok("hook '%s' -> %s existe" % (h["name"], h["command"]))
        else:
            err("hook '%s' -> fichier absent: %s" % (h["name"], script))
except Exception as e:
    err("hooks.toml illisible: %r" % (e,))

# --- regles d'adaptation ---
for sub in ("hooks", "scripts"):
    d = os.path.join(vibe, sub)
    if not os.path.isdir(d):
        continue
    for root, _d, files in os.walk(d):
        for fn in files:
            if fn.endswith(".sh"):
                p = os.path.join(root, fn)
                if b"\r" in open(p, "rb").read():
                    err("CRLF dans %s -> bash va echouer, convertir en LF" % os.path.relpath(p, vibe))
ok("scripts .sh en LF (hooks/, scripts/)")
skills = os.path.join(vibe, "skills")
bad = 0
if os.path.isdir(skills):
    for s in sorted(os.listdir(skills)):
        sk = os.path.join(skills, s, "SKILL.md")
        if not os.path.exists(sk):
            continue
        txt = open(sk, encoding="utf-8", errors="replace").read()
        m = re.match(r"^---\n(.*?)\n---\n", txt, re.S)
        if not m or not re.search(r"^name\s*:", m.group(1), re.M) or not re.search(r"^description\s*:", m.group(1), re.M):
            err("skills/%s/SKILL.md: frontmatter --- avec name + description requis" % s); bad += 1
if not bad:
    ok("skills/*/SKILL.md: frontmatter name+description presents")
tools = os.path.join(vibe, "hooks", "tools")
if os.path.isdir(tools):
    for fn in sorted(os.listdir(tools)):
        if fn.endswith(".py"):
            try:
                py_compile.compile(os.path.join(tools, fn), doraise=True)
            except Exception as e:
                err("hooks/tools/%s ne compile pas: %s" % (fn, str(e)[:120]))
    ok("hooks/tools/*.py compilent")

# --- smoke test live des hooks pre_agent avec le VRAI payload (user_content) ---
if os.path.exists(os.path.join(vibe, "hooks.toml")):
    for h in hooks:
        if h.get("type") != "pre_agent":
            continue
        script = h["command"].split()[-1].replace("/mnt/c/vibe-hooks", os.path.join(vibe, "hooks"))
        if not os.path.exists(script):
            continue
        payload = json.dumps({"hook_event_name": "pre_agent_turn",
                              "user_content": [{"text": "smoke test validate-vibe-config"}]})
        try:
            r = subprocess.run(["bash", script], input=payload, capture_output=True, text=True, timeout=30)
            if r.returncode == 0:
                ok("smoke pre_agent '%s' (payload user_content) rc=0" % h["name"])
            else:
                err("smoke pre_agent '%s' rc=%d stderr=%s" % (h["name"], r.returncode, r.stderr[:120]))
        except Exception as e:
            err("smoke pre_agent '%s' exception: %r" % (h["name"], e))
sys.exit(rc)
PYEOF
[ $? -ne 0 ] && rc=1

if [ "${1:-}" = "--tests" ]; then
  python3 "$VIBE/hooks/tools/test_tokenopt.py" || rc=1
fi

if [ $rc -eq 0 ]; then echo "VALIDATION GLOBALE: OK"; else echo "VALIDATION GLOBALE: ECHEC"; fi
exit $rc
