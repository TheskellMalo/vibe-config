#!/usr/bin/env python3
# ConfigGuard (pre_agent) — garde-fou : parse ~/.vibe et récupère le schema officiel
# (`vibe config schema`, cache 1h) ; validation JSON Schema si jsonschema est disponible,
# sinon parse TOML/JSON + regles d'adaptation :
#  - scripts .sh en LF uniquement (CRLF = crash bash)
#  - skills/*/SKILL.md : frontmatter avec name + description
#  - hooks/tools/*.py : compilables (py_compile)
# Si invalide : avertissement en additional_context. Fail open : exit 0 sans sortie.
import json
import os
import py_compile
import re
import shutil
import sys
import time

HERE = os.path.dirname(os.path.realpath(__file__))
VIBE = os.path.dirname(os.path.dirname(HERE))
CACHE = os.path.join(VIBE, "cache", "config-schema.json")
SCHEMA_TTL = 3600


def load_schema():
    try:
        if os.path.exists(CACHE) and time.time() - os.path.getmtime(CACHE) < SCHEMA_TTL:
            with open(CACHE, encoding="utf-8") as f:
                return json.load(f)
    except Exception:
        pass
    win_profile = os.path.dirname(VIBE)  # /mnt/c/Users/<user>
    exe = os.path.join(win_profile, ".local", "bin", "vibe.exe")
    if not os.path.exists(exe):
        # Linux/macOS : le binaire n'a pas l'extension .exe.
        exe = shutil.which("vibe") or ""
    if not exe:
        return None
    try:
        import subprocess
        out = subprocess.run([exe, "config", "schema"], capture_output=True, text=True, timeout=60)
        if out.returncode != 0:
            return None
        schema = json.loads(out.stdout)
        os.makedirs(os.path.dirname(CACHE), exist_ok=True)
        with open(CACHE, "w", encoding="utf-8") as f:
            json.dump(schema, f)
        return schema
    except Exception:
        return None


def check_adaptation_rules(errors):
    # .sh en LF uniquement (CRLF -> "syntax error" sous bash)
    for sub in ("hooks", "scripts"):
        d = os.path.join(VIBE, sub)
        if not os.path.isdir(d):
            continue
        for root, _dirs, files in os.walk(d):
            for fn in files:
                if fn.endswith(".sh"):
                    p = os.path.join(root, fn)
                    try:
                        with open(p, "rb") as f:
                            if b"\r" in f.read():
                                errors.append("CRLF detecte (bash va echouer): %s" % os.path.relpath(p, VIBE))
                    except OSError:
                        pass
    # skills : frontmatter avec name + description
    skills = os.path.join(VIBE, "skills")
    if os.path.isdir(skills):
        for s in sorted(os.listdir(skills)):
            sk = os.path.join(skills, s, "SKILL.md")
            if not os.path.exists(sk):
                continue
            try:
                txt = open(sk, encoding="utf-8", errors="replace").read()
            except OSError:
                continue
            m = re.match(r"^---\n(.*?)\n---\n", txt, re.S)
            if not m:
                errors.append("skills/%s/SKILL.md: frontmatter --- absent" % s)
                continue
            fm = m.group(1)
            if not re.search(r"^name\s*:", fm, re.M) or not re.search(r"^description\s*:", fm, re.M):
                errors.append("skills/%s/SKILL.md: frontmatter sans name/description" % s)
    # python des hooks : compilable
    tools = os.path.join(VIBE, "hooks", "tools")
    if os.path.isdir(tools):
        for fn in sorted(os.listdir(tools)):
            if fn.endswith(".py"):
                p = os.path.join(tools, fn)
                try:
                    py_compile.compile(p, doraise=True)
                except Exception as e:
                    errors.append("hooks/tools/%s ne compile pas: %s" % (fn, str(e)[:120]))


def main():
    raw = sys.stdin.read()
    try:
        data = json.loads(raw)  # payload invalide -> fail open
        if not isinstance(data, dict):
            return 0
    except Exception:
        return 0
    errors = []
    try:
        import tomllib
        with open(os.path.join(VIBE, "config.toml"), "rb") as f:
            cfg = tomllib.load(f)
    except Exception as e:
        errors.append("config.toml illisible: %r" % (e,))
        cfg = None
    if cfg is not None:
        schema = load_schema()
        if schema is not None:
            try:
                import jsonschema
                v = jsonschema.Draft7Validator(schema)
                for e in v.iter_errors(cfg):
                    errors.append("schema: %s: %s" % (list(e.path), e.message[:200]))
            except ImportError:
                pass
    for jf in ("ui_startup_config.json",):
        try:
            with open(os.path.join(VIBE, jf), encoding="utf-8") as f:
                json.load(f)
        except Exception as e:
            errors.append("%s illisible: %r" % (jf, e))
    try:
        check_adaptation_rules(errors)
    except Exception:
        pass  # fail open
    if errors:
        msg = ("[ConfigGuard] problemes detectes dans ~/.vibe (%d) — corrige ou restaure *.pre-import.bak :\n"
               % len(errors) + "\n".join("- " + e for e in errors[:10]))
        print(json.dumps({"hook_specific_output": {"additional_context": msg}}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
