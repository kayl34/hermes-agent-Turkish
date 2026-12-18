#!/usr/bin/env python3
"""Build the Turkish Hermes Desktop language pack (tr.desktop.yaml) for one Desktop version.

Inputs (all flat {dotted.key: text} JSON):
  --keys      locales/_keys.desktop.json of the target checkout (official key list)
  --en-new    English strings of the target version   (tools/dump-en.mjs)
  --en-old    English strings the --base translations were made against
  --base      previous Turkish pack (flat JSON); a key is reused only if its English did not change
  --additions directory of *.json files with new/updated translations (always win)
  --redesign-new / --redesign-old / --redesign-dir (optional, Desktop >= v1.0): the redesigned shell's wording
              overlay (tools/dump-en.mjs 3rd output) of the target / translated-against version, and the directory of
              its Turkish translations. Hermes merges that overlay over the catalog only for bundled languages; for a
              pack language the pack string wins, so these keys take the redesign wording (Ajan, Rutin, Sohbet...).
Outputs:
  --out       tr.desktop.yaml  (flat; YAML written in JSON-compatible quoting)
  --flat      same content as flat JSON (becomes --base for the next update)
  --missing   keys still untranslated (English shown) -> translate them into a new additions file

Exit code 1 if a translation's {n}/{name} placeholders differ from the English ones.
"""
import argparse
import glob
import json
import os
import re
import sys

PH = re.compile(r"\{(\d+|[a-zA-Z_]+)\}")


def load(path):
    with open(path, encoding="utf-8") as fh:
        return json.load(fh)


def main():
    ap = argparse.ArgumentParser()
    for name in ("keys", "en-new", "en-old", "base", "additions", "out", "flat", "missing"):
        ap.add_argument("--" + name, required=True)
    for name in ("redesign-new", "redesign-old", "redesign-dir", "extra"):
        ap.add_argument("--" + name)
    a = ap.parse_args()
    rd_new = load(a.redesign_new) if a.redesign_new and os.path.exists(a.redesign_new) else {}
    rd_old = load(a.redesign_old) if a.redesign_old and os.path.exists(a.redesign_old) else {}
    rd_tr = {}
    for path in sorted(glob.glob(os.path.join(a.redesign_dir or "", "*.json"))) if a.redesign_dir else []:
        rd_tr.update(load(path))

    keys = load(a.keys)["keys"]
    en_new, en_old, base = load(a.en_new), load(a.en_old), load(a.base)
    additions = {}
    for path in sorted(glob.glob(os.path.join(a.additions, "*.json"))):
        additions.update(load(path))

    pack, missing, rd_missing, bad = {}, {}, {}, []
    for key in keys:
        en = en_new.get(key)
        if key in rd_new:  # redesign wording replaces the classic one for this key
            en = rd_new[key]
            if key in rd_tr and rd_old.get(key) == en:
                text = rd_tr[key]
            else:
                rd_missing[key] = en
                continue
        elif key in additions:
            text = additions[key]
        elif key in base and en_old.get(key) == en:
            text = base[key]
        else:
            if en:  # empty English needs no translation
                missing[key] = en
            continue
        if en is not None and set(PH.findall(text)) - set(PH.findall(en)):
            bad.append((key, en, text))
        pack[key] = text

    # extra: pack-only keys outside the backend key list (arrays such as portalPlaceholders.N); always win
    if a.extra and os.path.exists(a.extra):
        pack.update(load(a.extra))

    with open(a.out, "w", encoding="utf-8", newline="\n") as fh:
        fh.write("# Hermes Desktop - Turkce dil paketi (hermes_compat/desktop-tr). Elle duzenlemeyin;\n")
        fh.write("# tools/build_pack.py ile uretilir. Duz anahtarlar, JSON uyumlu YAML.\n")
        for key in sorted(pack):
            fh.write(f"{json.dumps(key, ensure_ascii=False)}: {json.dumps(pack[key], ensure_ascii=False)}\n")
    with open(a.flat, "w", encoding="utf-8", newline="\n") as fh:
        json.dump(pack, fh, ensure_ascii=False, indent=0, sort_keys=True)
    with open(a.missing, "w", encoding="utf-8", newline="\n") as fh:
        json.dump(missing, fh, ensure_ascii=False, indent=1, sort_keys=True)
    if rd_new:
        with open(a.missing.replace(".json", "-redesign.json"), "w", encoding="utf-8", newline="\n") as fh:
            json.dump(rd_missing, fh, ensure_ascii=False, indent=1, sort_keys=True)

    print(f"keys={len(keys)} translated={len(pack)} missing={len(missing)} "
          f"coverage={100 * len(pack) / len(keys):.1f}% redesign_missing={len(rd_missing)} placeholder_errors={len(bad)}")
    for key, en, text in bad[:20]:
        print(f"  PLACEHOLDER {key}: en={en!r} tr={text!r}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
