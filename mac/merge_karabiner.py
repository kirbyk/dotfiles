"""Adds the remaps in karabiner.json to this Mac's Karabiner config.

Usage: merge_karabiner.py SOURCE TARGET

Changes only what SOURCE lists: the same key or the same rule description is
updated, and everything else set in the Karabiner app stays, such as remaps for
one keyboard. Deleting a remap from SOURCE doesn't remove it from TARGET.
"""
import copy
import json
import os
import shutil
import sys
import time


def selected(config):
    profiles = config.setdefault("profiles", [])
    if not profiles:
        profiles.append({"name": "Default profile", "selected": True})
    return next((p for p in profiles if p.get("selected")), profiles[0])


def upsert(items, new, key):
    for i, item in enumerate(items):
        if item.get(key) == new[key]:
            items[i] = new
            return
    items.append(new)


def merge_remaps(src, dst):
    for remap in src.get("simple_modifications", []):
        upsert(dst.setdefault("simple_modifications", []), remap, "from")


def same_device(a, b):
    ids = ("vendor_id", "product_id", "is_keyboard")
    a, b = a.get("identifiers", {}), b.get("identifiers", {})
    return all(a.get(k) == b.get(k) for k in ids)


def merge(source, target):
    src, dst = selected(source), selected(target)
    merge_remaps(src, dst)
    for device in src.get("devices", []):
        devices = dst.setdefault("devices", [])
        match = next((d for d in devices if same_device(d, device)), None)
        if match is None:
            devices.append(device)
        else:
            merge_remaps(device, match)
    for rule in src.get("complex_modifications", {}).get("rules", []):
        rules = dst.setdefault("complex_modifications", {}).setdefault("rules", [])
        upsert(rules, rule, "description")


def main():
    source_path, target_path = sys.argv[1], os.path.realpath(sys.argv[2])
    with open(source_path) as f:
        source = json.load(f)

    if not os.path.exists(target_path):
        os.makedirs(os.path.dirname(target_path), exist_ok=True)
        shutil.copyfile(source_path, target_path)
        print("Installed.")
        return

    try:
        with open(target_path) as f:
            before = json.load(f)
        after = copy.deepcopy(before)
        merge(source, after)
    except (ValueError, AttributeError, TypeError) as e:
        print(f"Could not read {target_path} ({e}). Left it as it is.")
        return
    if after == before:
        print("Already up to date.")
        return

    backup = f"{target_path}.backup-{time.strftime('%Y%m%d-%H%M%S')}"
    shutil.copy2(target_path, backup)
    with open(target_path, "w") as f:
        json.dump(after, f, indent=4, ensure_ascii=False)
        f.write("\n")
    print(f"Updated. The previous version is {backup}")


main()
