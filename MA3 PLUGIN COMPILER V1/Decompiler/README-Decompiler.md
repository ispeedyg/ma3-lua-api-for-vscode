# MA3 Plugin Decompiler

## Normal use — no Terminal commands needed

1. Copy a compiled **.xml**, **.lua**, or **.luac** file into **Input**.
2. Double-click **Decompile.command**.
3. Open **decompiled**, then the folder named for your plugin.
4. Open files ending in **.decompiled.lua** to read recovered Lua.

For a multi-file plugin such as sMAke, copy its entire folder into Input. Keep the XML and its companion Lua files together. The launcher handles the companion files automatically without processing them twice.

An SG_LargeGroups.xml example is already in Input, with results in decompiled/SG_LargeGroups. Earlier sMAke results are grouped in decompiled/Smake.

Inputs are kept unchanged. Unchanged files are skipped on later runs. When an input or referenced component changes, a new result folder gets a numeric suffix so earlier results remain available. To force a repeat, use `python3 decompile_folder.py --all` from this folder.

## Result files

- **.decompiled.lua**: recovered readable Lua; behavioral equivalence is not guaranteed.
- **.luac**: extracted compiled bytecode, not source.
- **.loader.lua**: complete original encoded loader, including any attached binary resources.
- **START_HERE.txt**: quick explanation of the files.
- **report.json**, **run.log**, **.unluac.log**: results and diagnostics.
- **.partial.lua**: incomplete output after a failed attempt.

If the launcher says **Needs review**, read report.json and run.log. Native binary resources are retained in the loader, not translated into Lua.

## Supported formats and checks

The wrapper recognizes raw standard Lua bytecode, direct quoted bytecode arguments to load/loadstring in loaders, and MA3 XML containing ComponentLua FileContent blocks or sibling FileName references. Plain Lua is copied unchanged. It does not evaluate indirect loaders or handle encryption, LuaJIT, arbitrary obfuscators, or custom bytecode formats. It does not change licensing checks or plugin behavior.

Backend: [unluac 1.3.0](https://github.com/Jeong-Min-Cho/unluac/releases/tag/v1.3.0), a fork supporting Lua 5.0–5.5. The JAR was verified against the release SHA256SUMS; license, authors, and provenance files are included. Requires Python 3.9+ and Java 8+; both are installed on this Mac.

Matching local luac compilers are detected for syntax-only checks: Homebrew Lua 5.5 and the existing Documents/lua-5.4.7 compiler on this Mac. Syntax passing does not prove functional equivalence. Input plugins are not executed.

Advanced command: `python3 decompile_plugin.py "/path/to/plugin.xml"`. Optional --extract-only, --output, --jar, --luac, and --timeout remain available. build_plugin.py is not needed.

Validation: seven extractor checks, three folder-discovery checks, Lua 5.4 sample recovery, supplied sMAke 5.4 recovery, and compiled SG_LargeGroups 5.5 recovery. The SG test includes matching Lua 5.5 syntax validation and skipping unchanged inputs.
