#!/usr/bin/env python3
"""Process new/changed plugins in Input. Double-click Decompile.command."""
import argparse
import contextlib
import hashlib
import io
import json
from pathlib import Path
import xml.etree.ElementTree as ET
import decompile_plugin


def discover(input_dir):
    files = sorted(p for p in input_dir.rglob("*") if p.is_file()
                   and p.suffix.lower() in {".xml", ".lua", ".luac"}
                   and not any(part.startswith(".") for part in p.relative_to(input_dir).parts))
    metadata, sidecars = {}, set()
    for path in files:
        if path.suffix.lower() != ".xml":
            continue
        try:
            data = path.read_bytes()
            if b"<!DOCTYPE" in data.upper() or b"<!ENTITY" in data.upper():
                continue
            root = ET.fromstring(data)
            plugin = root.find(".//UserPlugin")
            components = root.findall(".//ComponentLua")
            if not components:
                continue
            name = plugin.get("Name", path.stem) if plugin is not None else path.stem
            dependencies = []
            for component in components:
                filename = component.get("FileName")
                if filename and component.find("FileContent") is None:
                    sibling = (path.parent / filename).resolve()
                    if sibling.parent == path.parent.resolve() and sibling.is_file():
                        dependencies.append(sibling); sidecars.add(sibling)
            metadata[path] = (name, dependencies)
        except (OSError, ET.ParseError):
            # Let the underlying tool explain malformed input XML.
            metadata[path] = (path.stem, [])
    jobs = []
    for path in files:
        if path.resolve() in sidecars or (path.suffix.lower() == ".xml" and path not in metadata):
            continue
        name, dependencies = metadata.get(path, (path.stem, []))
        digest = hashlib.sha256()
        for source in [path, *sorted(dependencies)]:
            digest.update(source.name.encode()); digest.update(b"\0"); digest.update(source.read_bytes())
        jobs.append((path, decompile_plugin.safe_name(name), digest.hexdigest()))
    return jobs


def run(root, force=False):
    input_dir = root / "Input"; input_dir.mkdir(exist_ok=True)
    destination = root / "decompiled"; destination.mkdir(exist_ok=True)
    history_file = root / ".decompile_history.json"
    try:
        history = json.loads(history_file.read_text())
    except (OSError, ValueError):
        history = {}
    jobs = discover(input_dir)
    print("MA3 Plugin Decompiler\n")
    print("Input folder:", input_dir)
    print("Results folder:", destination, "\n")
    if not jobs:
        print("Put an XML, Lua, or LUAC file in Input, then double-click Decompile.command.")
        print("For a plugin with several files, copy its complete folder into Input.")
        return 0
    completed = failed = skipped = 0
    for source, name, digest in jobs:
        key = str(source.relative_to(input_dir))
        previous = history.get(key, {})
        old_output = Path(previous.get("output", ""))
        if not force and previous.get("sha256") == digest and old_output.is_dir() and (old_output / "report.json").is_file():
            print("Already processed:", key); skipped += 1; continue
        print("Decompiling:", key, flush=True)
        requested = destination / name
        folder = requested; number = 2
        while folder.exists():
            folder = requested.with_name(name + "_" + str(number)); number += 1
        options = argparse.Namespace(input=source, output=folder, jar=root / "unluac.jar",
                                     luac=None, extract_only=False, timeout=120)
        # Keep detailed progress/diagnostics in each result folder.
        messages = io.StringIO()
        try:
            with contextlib.redirect_stdout(messages), contextlib.redirect_stderr(messages):
                code = decompile_plugin.run(options)
        except Exception as error:
            code = 1; messages.write("\nERROR: " + str(error))
        if folder.is_dir():
            (folder / "run.log").write_text(messages.getvalue(), encoding="utf-8")
            (folder / "START_HERE.txt").write_text(
                "Open files ending in .decompiled.lua for recovered code.\n"
                "Files ending in .loader.lua are the unchanged original encoded loaders.\n"
                "report.json records errors and syntax checks; run.log records this run.\n"
                "A syntax check does not prove behavior matches the original.\n", encoding="utf-8")
        if code == 0:
            print("  Finished:", folder)
            history[key] = {"sha256": digest, "output": str(folder)}
            completed += 1
        else:
            print("  Needs review:", folder, "(open report.json or run.log)")
            failed += 1
    history_file.write_text(json.dumps(history, indent=2) + "\n", encoding="utf-8")
    print(f"\nFinished: {completed}   Already processed: {skipped}   Needs review: {failed}")
    print("Input files were kept unchanged. Changed files will be processed on the next run.")
    return 1 if failed else 0


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--all", action="store_true", help="Process unchanged input again into a new result folder")
    options = parser.parse_args()
    raise SystemExit(run(Path(__file__).resolve().parent, options.all))
