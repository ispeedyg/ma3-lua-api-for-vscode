#!/usr/bin/env python3
"""Unpack MA3 XML/Lua and invoke unluac, without executing plugin code."""
import argparse
import base64
import hashlib
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path
import xml.etree.ElementTree as ET

MAGIC = b"\x1bLua"
MAX_INPUT = 64 * 1024 * 1024


def literal(text, start):
    """Read a literal Lua string; never evaluate a Lua expression."""
    quote = text[start]
    if quote not in "\"'":
        raise ValueError("Expected a quoted Lua string")
    out = bytearray()
    i = start + 1
    escapes = {"a": 7, "b": 8, "f": 12, "n": 10, "r": 13,
               "t": 9, "v": 11, "\\": 92, '"': 34, "'": 39}
    while i < len(text):
        char = text[i]
        if char == quote:
            return bytes(out), i + 1
        if char != "\\":
            out.append(ord(char)); i += 1; continue
        i += 1
        if i >= len(text):
            break
        char = text[i]
        if char == "x":
            value = text[i + 1:i + 3]
            if not re.fullmatch(r"[0-9a-fA-F]{2}", value):
                raise ValueError("Invalid hexadecimal Lua escape")
            out.append(int(value, 16)); i += 3
        elif char.isascii() and char.isdigit():
            match = re.match(r"[0-9]{1,3}", text[i:])
            value = int(match.group())
            if value > 255:
                raise ValueError("Lua decimal escape exceeds 255")
            out.append(value); i += len(match.group())
        elif char == "z":
            i += 1
            while i < len(text) and text[i].isspace():
                i += 1
        elif char in escapes:
            out.append(escapes[char]); i += 1
        elif char in "\r\n":
            out.append(10)
            if char == "\r" and i + 1 < len(text) and text[i + 1] == "\n":
                i += 1
            i += 1
        else:
            raise ValueError("Unsupported Lua string escape: " + repr(char))
    raise ValueError("Unterminated Lua string")


def payloads(data):
    if data.startswith(MAGIC):
        return [data]
    # Lua source/strings are byte-oriented; resource loaders need not be UTF-8.
    text = data.removeprefix(b"\xef\xbb\xbf").decode("latin-1")
    chunks = []
    for match in re.finditer(r"\b(?:load|loadstring)\s*\(\s*([\"'])", text):
        value, _ = literal(text, match.start(1))
        if value.startswith(MAGIC):
            chunks.append(value)
    return chunks


def safe_name(value):
    name = re.sub(r"[^A-Za-z0-9_.-]+", "_", value).strip(".")
    return name or "component"


def run(args):
    source = args.input.expanduser().resolve()
    if not source.is_file():
        raise ValueError("Input file not found: " + str(source))
    destination = (args.output or Path(__file__).resolve().parent / "decompiled" / source.stem).expanduser().resolve()
    # Never replace earlier results. Every invocation gets its own directory.
    output = destination
    counter = 2
    while output.exists():
        output = destination.with_name(destination.name + "_" + str(counter))
        counter += 1
    output.mkdir(parents=True)
    records, visited, names = [], set(), set()
    jar = args.jar.expanduser().resolve()
    java = shutil.which("java")
    validators = {}
    candidates = [args.luac] if args.luac else [shutil.which("luac"), shutil.which("luac5.4"),
        shutil.which("luac5.5"), "/opt/homebrew/bin/luac",
        str(Path.home() / "Documents/lua-5.4.7/install/bin/luac")]
    for candidate in dict.fromkeys(candidates):
        if not candidate or not Path(candidate).is_file() or args.extract_only:
            continue
        compiler = subprocess.run([candidate, "-v"], capture_output=True, text=True, errors="replace", timeout=10)
        version_match = re.search(r"Lua (5\.[0-5])\b", compiler.stdout + compiler.stderr)
        if compiler.returncode == 0 and version_match:
            validators[version_match.group(1)] = candidate
    if args.luac and not validators and not args.extract_only:
        raise ValueError("--luac must identify itself as Lua 5.0 through 5.5")

    def inspect(data, label):
        if len(data) > MAX_INPUT:
            raise ValueError("Input exceeds the 64 MiB limit")
        name = safe_name(label)
        base = name
        index = 2
        while name in names:
            name = base + "_" + str(index); index += 1
        names.add(name)
        record = {"component": label, "input_bytes": len(data),
                  "sha256": hashlib.sha256(data).hexdigest()}
        records.append(record)
        chunks = payloads(data)
        if not chunks:
            target = output / (name + ".source.lua")
            target.write_bytes(data)
            record.update(status="source_copied", file=target.name,
                          note="Text copied unchanged; indirect loaders are not evaluated.")
            print("SOURCE:", label, flush=True)
            return
        if not data.startswith(MAGIC):
            loader = output / (name + ".loader.lua")
            loader.write_bytes(data)
            record["original_loader"] = loader.name
            if b"MATBIN:START:" in data:
                record["binary_resources_present"] = True
                record["resource_note"] = "This loader also carries binary resources, preserved in the loader copy. Bytecode decompilation does not recover their native source."
        record["chunks"] = []
        for number, chunk in enumerate(chunks, 1):
            stem = name if len(chunks) == 1 else name + "_chunk" + str(number)
            bytecode = output / (stem + ".luac")
            bytecode.write_bytes(chunk)
            if len(chunk) < 6:
                raise ValueError("Truncated bytecode header")
            version = str(chunk[4] >> 4) + "." + str(chunk[4] & 15)
            item = {"bytecode": bytecode.name, "lua_version": version,
                    "format": chunk[5], "bytes": len(chunk)}
            record["chunks"].append(item)
            print("BYTECODE:", label, "Lua", version, "-", len(chunk), "bytes", flush=True)
            if args.extract_only:
                item["status"] = "extracted_only"; continue
            if version not in {"5.0", "5.1", "5.2", "5.3", "5.4", "5.5"} or chunk[5] != 0:
                item.update(status="unsupported", error="This unluac backend targets standard Lua 5.0-5.5 chunks.")
                continue
            if not java or not jar.is_file():
                item.update(status="backend_missing", error="Install Java and place unluac.jar beside this script, or use --jar.")
                continue
            partial = output / (stem + ".partial.lua")
            log = output / (stem + ".unluac.log")
            try:
                with partial.open("wb") as stdout, log.open("wb") as stderr:
                    result = subprocess.run([java, "-Xmx1024m", "-jar", str(jar), str(bytecode)],
                                            stdout=stdout, stderr=stderr, timeout=args.timeout)
                if result.returncode or partial.stat().st_size == 0:
                    item.update(status="decompile_failed", log=log.name, partial=partial.name)
                    print("FAILED:", label, "- see", log.name, flush=True)
                    continue
                target = output / (stem + ".decompiled.lua")
                partial.rename(target)
                item.update(status="decompiled_unverified", file=target.name, log=log.name)
                if version in validators:
                    check = subprocess.run([validators[version], "-p", str(target)], capture_output=True,
                                           text=True, errors="replace", timeout=args.timeout)
                    item["syntax_check"] = "passed" if check.returncode == 0 else "failed"
                    item["syntax_diagnostic"] = check.stderr
                    item["syntax_compiler"] = validators[version]
                print("RECOVERED:", target.name, flush=True)
            except subprocess.TimeoutExpired:
                item.update(status="decompile_timeout", log=log.name, partial=partial.name)
                print("TIMEOUT:", label, flush=True)

    def visit(path):
        path = path.resolve()
        if path in visited:
            return
        visited.add(path)
        if path.stat().st_size > MAX_INPUT:
            raise ValueError("Input exceeds the 64 MiB limit: " + str(path))
        data = path.read_bytes()
        if path.suffix.lower() != ".xml":
            inspect(data, path.stem); return
        if b"<!DOCTYPE" in data.upper() or b"<!ENTITY" in data.upper():
            raise ValueError("XML document types/entities are not supported")
        root = ET.fromstring(data)
        components = [node for node in root.iter() if node.tag.split("}")[-1] == "ComponentLua"]
        if not components:
            raise ValueError("No ComponentLua objects in this XML")
        for index, component in enumerate(components, 1):
            label = component.get("Name") or "component_" + str(index)
            content = component.find("FileContent")
            if content is not None:
                blocks = content.findall("Block")
                encoded = b"".join(base64.b64decode(node.get("Base64", ""), validate=True) for node in blocks)
                inspect(encoded, label)
            elif component.get("FileName"):
                sibling = (path.parent / component.get("FileName")).resolve()
                if sibling.parent != path.parent:
                    raise ValueError("External XML component paths are not supported")
                if not sibling.is_file():
                    records.append({"component": label, "status": "missing_component", "path": str(sibling)})
                else:
                    visit(sibling)
            else:
                records.append({"component": label, "status": "missing_component"})

    failure = None
    try:
        visit(source)
    except (ValueError, OSError, UnicodeError, ET.ParseError, subprocess.SubprocessError) as error:
        failure = str(error)
    manifest = {"input": str(source), "output": str(output), "backend": str(jar),
                "note": "Static extraction/decompilation only. Plugin code was not executed. Recovered source may be incomplete or incorrect.",
                "components": records, "error": failure}
    (output / "report.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    print("OUTPUT:", output)
    if failure:
        print("ERROR:", failure, file=sys.stderr); return 1
    incomplete = any(record.get("status") == "missing_component" or
                     any(chunk["status"] not in {"extracted_only", "decompiled_unverified"}
                         or chunk.get("syntax_check") == "failed" for chunk in record.get("chunks", []))
                     for record in records)
    return 2 if incomplete else 0


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", type=Path, help="MA3 .xml, Lua loader .lua, or raw .luac")
    parser.add_argument("--output", type=Path, help="Output folder; a suffix is added if it exists")
    parser.add_argument("--jar", type=Path, default=Path(__file__).resolve().with_name("unluac.jar"))
    parser.add_argument("--extract-only", action="store_true", help="Extract bytecode without invoking Java")
    parser.add_argument("--timeout", type=int, default=120, help="Decompiler timeout per chunk in seconds")
    parser.add_argument("--luac", help="Optional Lua 5.4 luac executable for syntax-only validation")
    args = parser.parse_args()
    try:
        return run(args)
    except (ValueError, OSError, subprocess.SubprocessError) as error:
        print("ERROR:", error, file=sys.stderr); return 1


if __name__ == "__main__":
    sys.exit(main())
