# MA3 Lua decompiler wrapper

`decompile_plugin.py` performs static extraction and invokes the bundled unluac backend. It never evaluates or executes the input plugin. Requires Python 3.9+ and Java; Java 8 is installed and tested on this Mac.

From this Original folder:

```bash
python3 decompile_plugin.py "/Users/speedy/Documents/PluginsMA3/sMAke_V1.2.3.0/sMAke_V1.2.3.0.xml"
```

Inputs: a standard raw Lua bytecode file, a Lua loader with a direct quoted bytecode argument to load/loadstring, or MA3 XML containing ComponentLua FileContent blocks or sibling FileName references. Give it the XML to process both referenced files. The two sibling Lua files must remain alongside the XML. Plain Lua is copied unchanged. Arbitrary obfuscators, indirect loaders, LuaJIT, encrypted payloads, and custom bytecode formats are outside this tool's scope. Nothing attempts to remove licensing checks or change recovered plugin behavior.

Outputs are in `Original/decompiled/<input-name>/`. Existing results get a numeric suffix; originals and prior results are never overwritten.

- `*.decompiled.lua`: unluac's recovered source; not guaranteed behaviorally equivalent.
- `*.luac`: extracted compiled bytecode.
- `*.loader.lua`: complete original Lua loader, preserving comments and attached binary resources.
- `*.unluac.log`: backend diagnostics.
- `report.json`: Lua versions, hashes, status, and optional syntax-check results.
- `*.partial.lua`: incomplete output after failure, not a successful recovery.

Useful options:

```bash
python3 decompile_plugin.py "input.lua" --extract-only
python3 decompile_plugin.py "input.xml" --output "/path/to/results"
python3 decompile_plugin.py "input.xml" --luac "/Users/speedy/Documents/lua-5.4.7/install/bin/luac"
```

`--luac` only parses recovered Lua with `luac -p`; it does not execute it. Use the matching 5.4 compiler, not the Homebrew 5.5 compiler. The bundled backend targets standard Lua 5.0–5.4; 5.5 chunks are extracted and reported unsupported. Never assume the output preserves source comments, stripped names, or exact original control flow. Syntax passing does not prove functional equivalence.

For sMAke v1.2.3.0, both components contain Lua 5.4 bytecode. The resource loader's attached MATBIN archive contains non-Lua binary resources; preserving the loader preserves those bytes, but Lua decompilation does not recover native resource-program source.

Backend: [official unluac project](https://sourceforge.net/projects/unluac/), release `unluac_2025_12_23.jar`, reporting `v1.2.3.569`. See bundled license, authors, and provenance files. We wrote this Python wrapper; the decompiler engine is unluac.

Validation: seven isolated extractor checks; a generated Lua 5.4 compile/decompile/syntax round trip; and both supplied sMAke components recovered and checked with Lua 5.4.7. No plugin was executed. Existing build_plugin.py is unchanged.
