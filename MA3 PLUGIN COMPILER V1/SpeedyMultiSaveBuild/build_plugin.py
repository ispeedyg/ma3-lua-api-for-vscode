#!/usr/bin/env python3
"""
GrandMA3 Plugin Compiler Tool VERSION 1.0

HTTPS://JESSEPAYNE.DESIGN
===========================

Compiles and obfuscates a GrandMA3 Lua plugin into a single .xml file that
can be imported directly into MA3. All Lua source modules, textures, and
icons are bundled inside the XML — no external files needed at runtime.

What it does:
  1. Compiles each Lua module to stripped bytecode (luac -s), removing all
     source code, comments, and debug info from the output.
  2. Encodes all bytecode as hex-text strings inside the main plugin file.
  3. Replaces the plugin's loadComponent() function with a bundled loader
     that decodes and executes bytecode from memory.
  4. Optionally embeds TGA textures as hex-text Lua variables.
  5. Compiles the entire patched bundle to a final bytecode payload.
  6. Wraps everything in MA3-compatible XML with Base64 FileContent blocks,
     including plugin metadata (name, version, author, note) and an
     optional PNG icon for the plugin pool appearance.

The output is a single .xml file. Import it into MA3 via:
  Menu > Plugins > Import > select the .xml file

Prerequisites:
  - Python 3.6+
  - Lua 5.4 compiler (luac). MA3 uses Lua 5.4 internally — you MUST compile
    with a matching version or the bytecode will fail to load.

    Install luac 5.4:
      macOS (Homebrew):  brew install lua@5.4
      Linux (apt):       sudo apt install lua5.4
      Windows:           https://www.lua.org/download.html

Usage:
  1. Copy this script into your plugin project directory.
  2. Edit the CONFIGURATION section below for your plugin.
  3. Run:  python3 build_plugin.py
  4. Import the output .xml into GrandMA3.

Requirements for your main Lua file:
  The build script patches your main .lua file to replace the dev-time
  module loader with a bundled one. It expects these conventions:

    - Modules are loaded via loadComponent("ModuleName") calls.
    - The loadComponent function is defined as:
        local function loadComponent(name)

  The build detects loadComponent by its function signature. If your
  function uses a different name, adjust the PATCH 2b regex in the
  build engine below (search for "PATCH" in the code).

CLI options:
  python3 build_plugin.py             Build the plugin
  python3 build_plugin.py --dry-run   Validate config without compiling
"""

import subprocess
import os
import re
import struct
import tempfile
import hashlib
import base64
import json
import sys


# ╔══════════════════════════════════════════════════════════════════════════╗
# ║  CONFIGURATION — Edit this section for your plugin                      ║
# ╚══════════════════════════════════════════════════════════════════════════╝


# -- Lua Compiler ----------------------------------------------------------
#
# Path to the Lua 5.4 compiler. Must be version 5.4 to match MA3's runtime.
#
# Common locations:
#   macOS (Homebrew):   /opt/homebrew/opt/lua@5.4/bin/luac
#   Linux (apt):        /usr/bin/luac5.4
#   Windows:            C:\\lua54\\luac.exe
#
# Verify your version:  luac -v   (should print "Lua 5.4.x")

LUAC = "/opt/homebrew/opt/lua/bin/luac"


# -- Plugin Identity -------------------------------------------------------
#
# PLUGIN_NAME:    Shown in the MA3 plugin pool. 
#
# PLUGIN_VERSION: Displayed in MA3 plugin info. Embedded in the XML and in
#                 the Lua --<version> tag that MA3 reads at import time.
#
# PLUGIN_AUTHOR:  Your name or studio. Shown in the MA3 plugin info panel.             
#
# PLUGIN_NOTE:    A short description or note shown in the MA3 plugin info.
#

PLUGIN_NAME    = "SpeedyMultiSave"
PLUGIN_VERSION = "1.3"
PLUGIN_AUTHOR  = "iSpeedyG LLC"
PLUGIN_NOTE    = ("Verified show backups for Mac, Windows and grandMA3 consoles.\n"
                  "If you want to popup the settings box again to change a setting.\n"
                  "On the command line type: Plugin 'SpeedyMultiSave' 'Settings' and hit enter.\n"
                  "If you happened to have taken the name out of the plugin since it looks better without it. \n"
                  "Just put SpeedyMultiSave back in the plugin name and do the above command line to get the settings box back up.\n")


# -- Paths -----------------------------------------------------------------
#
# PLUGIN_DIR:  Root of your plugin source (where your .lua files live).
#              All your plugin's .lua modules should live here.
# MAIN_FILE:   Your plugin's entry-point .lua file — the one that contains
#              Main(display_handle) and calls loadComponent() for each module.
# OUTPUT_FILE: Where the final .xml gets written. The directory is created
#              automatically if it doesn't exist.

PLUGIN_DIR = "/Users/speedy/Documents/MA-Learning/Plugins/MA3 PLUGIN COMPILER V1/SpeedyMultiSaveBuild/"
MAIN_FILE = PLUGIN_DIR + "SpeedyMultiSave.lua"
OUTPUT_FILE = PLUGIN_DIR + "compiled/SpeedyMultiSave.xml"


# -- Components ------------------------------------------------------------
#
# Every Lua module your plugin loads at runtime. Each entry is a tuple:
#
#   (module_name, source_directory)
#
#   module_name:      Must exactly match the string in your main file's
#                     loadComponent("module_name") call.
#   source_directory: Directory containing <module_name>.lua. Use PLUGIN_DIR
#                     for your own modules. For modules in other directories
#                     (shared libraries, dependencies), use their full path.
#
# Module names are replaced with obfuscated keys (c1, c2, ...) automatically
# so the original filenames are not visible in the compiled output.
#
# Order: list dependencies before consumers (e.g. a JSON library before
# the module that calls json.encode).
#
# Example:
#
#   LIB_DIR = "/path/to/shared/libs/"
#
#   COMPONENTS = [
#       ("json",        LIB_DIR),      # Third-party JSON library
#       ("MyState",     PLUGIN_DIR),   # Plugin state & config
#       ("MyUI",        PLUGIN_DIR),   # Plugin UI
#       ("MySignals",   PLUGIN_DIR),   # Signal handlers
#   ]

COMPONENTS = [
    ("SpeedyMultiSaveCore", PLUGIN_DIR),
]


# -- Logo / Plugin Icon (Optional) ----------------------------------------
#
# Path to a PNG image used as the plugin's appearance icon in the MA3 pool.
# Gets embedded directly in the XML as an MA3 Appearance + UserImage.
#
# LOGO_NAME is the internal MA3 reference name (no spaces, no extension).
#
# Set both to None to skip.

LOGO_FILE = PLUGIN_DIR + "SpeedyMultiSave.png"
LOGO_NAME = "SpeedyMultiSave"


# -- Logo Appearance Settings (Optional) ----------------------------------
#
# These control how the logo is displayed in the MA3 plugin pool.
# Only used when LOGO_FILE and LOGO_NAME are set.
#
# LOGO_COLOR:      Hex color tint applied to the icon. "#RRGGBB" or
#                  "#RRGGBBAA". Default "#FFFFFF" (white) = no tint.
# LOGO_BACK_COLOR: Hex background color behind the icon. Default "#000000".
# LOGO_IMAGE_MODE: How the image fills the pool slot.
#                  "Crop", "ScaleKeep", "ScaleAndCrop", "ScaleAndStretch"
# LOGO_BACK_ALPHA: Background opacity behind the icon (0-255).
#                  255 = fully opaque, 0 = fully transparent.

LOGO_COLOR      = "#FFFFFF"
LOGO_BACK_COLOR = "#000000"
LOGO_IMAGE_MODE = "Crop"
LOGO_BACK_ALPHA = "255"


# -- Embedded Textures (Optional) -----------------------------------------
#
# For plugins that register custom textures at runtime (e.g. command-line
# button icons), you can embed TGA image data directly into Lua variables.
#
# How it works:
#   1. In your main .lua file, declare a placeholder:   MY_TEXTURE = nil
#   2. Add an entry here. The build replaces `nil` with hex-text TGA data.
#   3. At runtime, decode the hex-text back to binary and register it.
#
# Each entry is a tuple:
#   (lua_variable, tga_file_path, downscale_size_or_None)
#
#   lua_variable:   The global variable name in your main .lua file.
#                   Must be initialized as: MY_TEXTURE = nil
#   tga_file_path:  Path to an uncompressed 32-bit RGBA TGA file.
#   downscale_size: Integer (e.g. 32) for nearest-neighbor downscale,
#                   or None to embed at original resolution.
#
# Set to [] if your plugin doesn't embed textures.

EMBEDDED_TEXTURES = [
    # ("MY_TEXTURE",       PLUGIN_DIR + "bin/icon.tga",  None),
    # ("MY_TEXTURE_SMALL", PLUGIN_DIR + "bin/icon.tga",  32),
]


# -- Source Patches (Optional) ---------------------------------------------
#
# Regex or string replacements applied to your main .lua file before
# compilation. Useful for removing dev-time paths, debug flags, or
# replacing placeholder values that should differ between dev and release.
#
# Each entry is a tuple:
#   (pattern, replacement, is_regex)
#
#   pattern:      The string or regex to find in the source.
#   replacement:  What to replace it with.
#   is_regex:     True for regex (re.sub), False for literal string replace.
#
# Patches are applied in order. If a literal pattern is not found, a warning
# is printed but the build continues (so optional patches are safe).
#
# Example — remove a dev-time path and disable a debug flag:
#
#   SOURCE_PATCHES = [
#       (r'-- Development path.*?\n.*?DEV_DIR.*?\n', '', True),
#       ('DEBUG_MODE = true', 'DEBUG_MODE = false', False),
#   ]

SOURCE_PATCHES = []


# -- MA3 Data Version ------------------------------------------------------
#
# The MA3 internal data format version. Should match your target MA3 release.
# Check your MA3 version's existing plugin .xml files if unsure.

MA3_DATA_VERSION = "2.5.1.1"


# ╔══════════════════════════════════════════════════════════════════════════╗
# ║  BUILD ENGINE — No changes needed below this line                       ║
# ╚══════════════════════════════════════════════════════════════════════════╝


# Maximum hex characters per Lua string literal chunk. Strings longer than
# this are split into a table.concat({...}) expression to avoid hitting
# Lua's internal string-length limits during compilation.
CHUNK_CHARS = 4000

# Bytes per Base64 block in the XML <FileContent>. MA3 expects 1024.
RAW_CHUNK = 1024


# -- Color Conversion -------------------------------------------------------

def _hex_color_to_floats(hex_color):
    """Convert "#RRGGBB" or "#RRGGBBAA" to MA3 float string."""
    h = hex_color.lstrip("#")
    if len(h) == 6:
        h += "FF"
    r, g, b, a = (int(h[i:i+2], 16) / 255.0 for i in range(0, 8, 2))
    return f"{r:.10f},{g:.10f},{b:.10f},{a:.10f}"


def _hex_color_to_rgb_attrs(hex_color):
    """Convert "#RRGGBB" to MA3 BackR/BackG/BackB attribute string."""
    h = hex_color.lstrip("#")
    r, g, b = (int(h[i:i+2], 16) for i in range(0, 6, 2))
    return f'BackR="{r}" BackG="{g}" BackB="{b}"'


# -- GUID Generation -------------------------------------------------------

def _guid(seed):
    h = hashlib.md5(seed.encode()).digest()
    return " ".join(f"{b:02X}" for b in h)


# -- Lua Compilation -------------------------------------------------------

def compile_lua(src_path):
    """Compile a .lua file to stripped bytecode via luac -s.

    The -s flag strips all debug information (variable names, line numbers,
    source file references), making the bytecode unreadable. Returns raw
    bytecode bytes.
    """
    with tempfile.NamedTemporaryFile(suffix=".luac", delete=False) as f:
        out_path = f.name
    try:
        result = subprocess.run(
            [LUAC, "-s", "-o", out_path, src_path],
            capture_output=True, text=True
        )
        if result.returncode != 0:
            raise RuntimeError(f"luac failed for {src_path}:\n{result.stderr}")
        with open(out_path, "rb") as f:
            return f.read()
    finally:
        if os.path.exists(out_path):
            os.unlink(out_path)


# -- Encoding Helpers -------------------------------------------------------

def to_hex_string(data):
    r"""Convert bytes to Lua hex-escape string body: \x1b\x4c\x75\x61...

    Used for the final bytecode payload in the XML loader line. The output
    is placed inside quotes to form a valid Lua string literal.
    """
    # Split hex pairs and rejoin with \x prefix (faster than per-byte f-string)
    h = data.hex()
    return "".join("\\x" + h[i:i+2] for i in range(0, len(h), 2))


def to_hex_text(data):
    """Convert bytes to plain ASCII hex: 1b4c7561...

    Unlike to_hex_string(), this has NO Lua escape sequences and NO binary
    bytes — it's pure printable ASCII. Used for the _b table entries so the
    bundle bytecode contains zero binary string constants (MA3's load()
    rejects bundles with embedded binary constants).
    """
    return data.hex()


def to_chunked_hex_text_expr(data):
    """Convert bytes to a Lua expression of chunked hex-text strings.

    Small data: returns a single quoted string   "1b4c7561..."
    Large data: returns table.concat({...}) with CHUNK_CHARS-sized pieces.
    """
    hex_text = to_hex_text(data)
    if len(hex_text) <= CHUNK_CHARS:
        return f'"{hex_text}"'
    parts = [
        '    "' + hex_text[i:i + CHUNK_CHARS] + '"'
        for i in range(0, len(hex_text), CHUNK_CHARS)
    ]
    return "table.concat({\n" + ",\n".join(parts) + "\n  })"


# -- TGA Processing ---------------------------------------------------------

def downscale_tga(src_bytes, target_size=32):
    """Nearest-neighbor downscale of an uncompressed 32-bit RGBA TGA.

    Only supports type-2 (uncompressed true-color) TGA files with 32bpp.
    Returns new TGA file bytes at target_size x target_size.
    """
    header = src_bytes[:18]
    id_len   = header[0]
    img_type = header[2]
    if img_type != 2:
        raise ValueError(f"Only uncompressed TGA supported (type 2), got {img_type}")
    src_w = struct.unpack_from('<H', header, 12)[0]
    src_h = struct.unpack_from('<H', header, 14)[0]
    bpp   = header[16]
    if bpp != 32:
        raise ValueError(f"Only 32-bit TGA supported, got {bpp}")

    pixel_start = 18 + id_len
    pixels = src_bytes[pixel_start:]

    out_pixels = bytearray(target_size * target_size * 4)
    dst = 0
    for y in range(target_size):
        sy = int(y * src_h / target_size)
        for x in range(target_size):
            sx = int(x * src_w / target_size)
            off = (sy * src_w + sx) * 4
            out_pixels[dst:dst+4] = pixels[off:off+4]
            dst += 4

    new_header = bytearray(18)
    new_header[2] = 2
    struct.pack_into('<H', new_header, 12, target_size)
    struct.pack_into('<H', new_header, 14, target_size)
    new_header[16] = 32
    new_header[17] = header[17]
    return bytes(new_header) + bytes(out_pixels)


# -- Build Number -----------------------------------------------------------

def _build_number_path():
    """Path to the build counter file, stored next to this script."""
    return os.path.join(os.path.dirname(os.path.abspath(__file__)),
                        ".build_number")

def _next_build_number():
    """Read, increment, and persist the build counter. Starts at 1."""
    path = _build_number_path()
    current = 0
    if os.path.exists(path):
        try:
            with open(path, "r") as f:
                current = json.load(f).get("build", 0)
        except (json.JSONDecodeError, ValueError):
            pass
    current += 1
    with open(path, "w") as f:
        json.dump({"build": current}, f)
    return current

def _peek_build_number():
    """Read the current build counter without incrementing."""
    path = _build_number_path()
    if os.path.exists(path):
        try:
            with open(path, "r") as f:
                return json.load(f).get("build", 0)
        except (json.JSONDecodeError, ValueError):
            pass
    return 0


# -- Path Helpers -----------------------------------------------------------

def _normalize_dir(path):
    """Ensure a directory path ends with os.sep."""
    if path and not path.endswith(("/", "\\")):
        return path + os.sep
    return path


# -- Validation -------------------------------------------------------------

def _validate_config(main_src=None):
    """Validate configuration before building. Returns list of errors."""
    errors = []

    # Plugin name
    if not PLUGIN_NAME or PLUGIN_NAME == "MyPlugin":
        errors.append(
            "PLUGIN_NAME is not set (still default 'MyPlugin')."
            " Set it to your plugin's name.")

    # Lua compiler
    if not os.path.exists(LUAC):
        errors.append(
            f"Lua compiler not found at: {LUAC}\n"
            f"         Install Lua 5.4 or update the LUAC path.")

    # Main file
    if not os.path.exists(MAIN_FILE):
        errors.append(f"Main file not found: {MAIN_FILE}")

    # Components
    if not COMPONENTS:
        errors.append("COMPONENTS list is empty — nothing to bundle.")

    # Component source files exist
    for name, directory in COMPONENTS:
        path = os.path.join(_normalize_dir(directory), name + ".lua")
        if not os.path.exists(path):
            errors.append(f"Component file not found: {path}")

    # Duplicate component names
    names = [name for name, _ in COMPONENTS]
    dupes = [n for n in names if names.count(n) > 1]
    if dupes:
        errors.append(
            f"Duplicate component names: {', '.join(set(dupes))}."
            " Each component must be unique.")

    # Cross-check: every component has a loadComponent() call in main file
    if main_src:
        for name, _ in COMPONENTS:
            if f'loadComponent("{name}")' not in main_src:
                print(f"  WARNING: No loadComponent(\"{name}\") call found"
                      f" in {os.path.basename(MAIN_FILE)}")

    return errors


# -- Build ------------------------------------------------------------------

def build(dry_run=False):
    # ── Normalize paths ──────────────────────────────────────────────────
    global PLUGIN_DIR
    PLUGIN_DIR = _normalize_dir(PLUGIN_DIR)

    # ── Pre-flight validation ────────────────────────────────────────────

    # Read main source early so we can cross-check component names
    main_src = None
    if os.path.exists(MAIN_FILE):
        with open(MAIN_FILE, "r") as f:
            main_src = f.read()

    errors = _validate_config(main_src)
    if errors:
        print("ERROR: Configuration problems found:\n")
        for e in errors:
            print(f"  - {e}")
        sys.exit(1)

    if dry_run:
        print(f"=== Dry run: {PLUGIN_NAME} v{PLUGIN_VERSION} ===")
        print(f"  Main file:   {MAIN_FILE}")
        print(f"  Output:      {OUTPUT_FILE}")
        print(f"  Components:  {len(COMPONENTS)}")
        for i, (name, directory) in enumerate(COMPONENTS, 1):
            path = os.path.join(_normalize_dir(directory), name + ".lua")
            exists = "OK" if os.path.exists(path) else "MISSING"
            print(f"    [c{i}] {name:<20} {exists}")
        print(f"  Logo:        {LOGO_FILE or '(none)'}")
        print(f"  Textures:    {len(EMBEDDED_TEXTURES)}")
        print(f"  Patches:     {len(SOURCE_PATCHES)}")
        print(f"  Next build:  #{_peek_build_number() + 1}")
        print(f"\n  Config OK — ready to build.")
        return

    # Generate deterministic GUIDs from plugin name
    plugin_guid = _guid(f"{PLUGIN_NAME}_plugin_v1")
    comp_guid   = _guid(f"{PLUGIN_NAME}_lua_v1")
    appear_guid = _guid(f"{PLUGIN_NAME}_appearance_v1")
    image_guid  = _guid(f"{PLUGIN_NAME}_image_v1")

    # Increment build number
    build_num = _next_build_number()

    # Track stats for final summary
    stats = {
        "components": len(COMPONENTS),
        "patches_applied": 0,
        "textures_embedded": 0,
        "warnings": 0,
    }

    # ── Step 1: Compile components ────────────────────────────────────────

    print("=== Compiling components ===")
    compiled = {}
    name_to_key = {}
    for i, (name, directory) in enumerate(COMPONENTS, 1):
        key = f"c{i}"
        name_to_key[name] = key
        path = os.path.join(_normalize_dir(directory), name + ".lua")
        bc = compile_lua(path)
        compiled[key] = bc
        print(f"  [{key}] {name:<20}  {len(bc):,} bytes")

    # ── Step 2: Patch main file ───────────────────────────────────────────
    #
    # The main .lua file is read as source text and modified in-memory:
    #   a) loadComponent("Name") calls are rewritten to loadComponent("cN")
    #   b) The original loadComponent function is replaced with a bundled
    #      loader that reads bytecode from the _b table
    #   c) User-defined SOURCE_PATCHES are applied
    #   d) Texture placeholders are filled with hex-text TGA data
    #
    # After patching, the entire source is compiled to bytecode.

    print(f"\n=== Patching {os.path.basename(MAIN_FILE)} ===")

    src = main_src

    # PATCH 2a: Replace loadComponent("ModuleName") → loadComponent("cN")
    for name, key in name_to_key.items():
        old = f'loadComponent("{name}")'
        new = f'loadComponent("{key}")'
        count = src.count(old)
        if count:
            src = src.replace(old, new)
            print(f"  Patched {count}x  {old} -> {new}")

    # PATCH 2b: Build the bytecode bundle table and replacement loader.
    #
    # _b:  Table mapping bundle keys to hex-text encoded bytecode.
    #      Keys are quoted ["cN"] for safety with any key format.
    # _h:  Decoder function — converts hex-text back to binary at runtime.
    # loadComponent:  Reads from _b, decodes, and executes via load().
    b_entries = "\n".join(
        f'  ["{key}"] = {to_chunked_hex_text_expr(bc)},'
        for key, bc in sorted(compiled.items())
    )

    # Short tag for runtime error messages (first 4 chars of plugin name)
    tag = PLUGIN_NAME[:4].upper()

    new_load_func = (
        f"local _b = {{\n{b_entries}\n}}\n"
        "local function _h(s)\n"
        "  return (s:gsub('..', function(b) return string.char(tonumber(b,16)) end))\n"
        "end\n"
        "\nlocal function loadComponent(name)\n"
        "  local hx = _b[name]\n"
        f'  if not hx then ErrPrintf("[{tag}] Unknown component: " .. tostring(name)); return false end\n'
        "  local bc = _h(hx)\n"
        '  local chunk, err = load(bc, "@" .. name)\n'
        f'  if not chunk then ErrPrintf("[{tag}] Load error in " .. name .. ": " .. tostring(err)); return false end\n'
        "  local ok, e = pcall(chunk)\n"
        f'  if not ok then ErrPrintf("[{tag}] Runtime error in " .. name .. ": " .. tostring(e)); return false end\n'
        "  return e\n"
        "end\n"
    )

    # Replace the original loadComponent function with the bundled version.
    # Detection strategy (in order):
    #   1. Function signature:  local function loadComponent(
    #      Matches from the function definition through the next top-level `end`
    #   2. Comment anchor:  -- Searches plugin dir
    #      Legacy fallback for files where the function is preceded by this comment
    match = re.search(
        r'^local function loadComponent\b.*?^end\n',
        src,
        flags=re.DOTALL | re.MULTILINE,
    )
    if not match:
        # Fallback: try comment-anchored match (includes comment + function)
        match = re.search(
            r'-- Searches plugin dir.*?^end\n',
            src,
            flags=re.DOTALL | re.MULTILINE,
        )
    if match:
        src = src[:match.start()] + new_load_func + src[match.end():]
        print("  loadComponent replaced with bundle version")
    else:
        print("  WARNING: Could not find loadComponent function to replace.")
        print("           Expected: 'local function loadComponent(name)'")
        print("           The output may not work. Check your main file.")
        stats["warnings"] += 1

    # PATCH 2c: Apply user-defined source patches.
    for pattern, replacement, is_regex in SOURCE_PATCHES:
        if is_regex:
            new_src = re.sub(pattern, replacement, src, count=1,
                             flags=re.DOTALL | re.MULTILINE)
            if new_src != src:
                src = new_src
                stats["patches_applied"] += 1
                preview = pattern[:50] + ("..." if len(pattern) > 50 else "")
                print(f"  Applied regex patch: {preview}")
            else:
                print(f"  WARNING: Regex patch had no match: {pattern[:60]}")
                stats["warnings"] += 1
        else:
            if pattern in src:
                src = src.replace(pattern, replacement, 1)
                stats["patches_applied"] += 1
                preview = pattern[:50] + ("..." if len(pattern) > 50 else "")
                print(f"  Applied patch: {preview}")
            else:
                print(f"  WARNING: Patch pattern not found: {pattern[:60]}")
                stats["warnings"] += 1

    # PATCH 2d: Embed TGA texture data into placeholder variables.
    # Replaces  MY_VAR = nil  with  MY_VAR = "hexdata..."
    for var_name, tga_path, downscale in EMBEDDED_TEXTURES:
        if not os.path.exists(tga_path):
            print(f"  WARNING: Texture not found: {tga_path}")
            stats["warnings"] += 1
            continue
        with open(tga_path, "rb") as f:
            tga_bytes = f.read()
        if downscale:
            tga_bytes = downscale_tga(tga_bytes, downscale)
        expr = to_chunked_hex_text_expr(tga_bytes)
        placeholder = f'{var_name} = nil'
        replacement = f'{var_name} = {expr}'
        if placeholder in src:
            src = src.replace(placeholder, replacement, 1)
            stats["textures_embedded"] += 1
            print(f"  Embedded {var_name}: {len(tga_bytes):,} bytes -> {len(to_hex_text(tga_bytes)):,} hex chars")
        else:
            print(f"  WARNING: Placeholder '{placeholder}' not found in source")
            stats["warnings"] += 1

    # ── Step 3: Compile the patched bundle to bytecode ────────────────────

    print("\n=== Compiling bundle ===")

    with tempfile.NamedTemporaryFile(
            suffix=".lua", delete=False, mode="w", encoding="utf-8") as f:
        bundle_src_path = f.name
        f.write(src)

    try:
        bundle_bc = compile_lua(bundle_src_path)
        print(f"  Bundle bytecode: {len(bundle_bc):,} bytes")
    finally:
        os.unlink(bundle_src_path)

    # ── Step 4: Build Lua payload for XML embedding ───────────────────────
    #
    # The final XML contains a tiny Lua loader that decodes the bytecode
    # hex string and executes it. This is the only Lua source visible in
    # the output — everything else is compiled bytecode.

    hex_bundle = to_hex_string(bundle_bc)
    lua_content = (
        f'--<version="{PLUGIN_VERSION}"/version>\n'
        f'--<build="{build_num}"/build>\n'
        f'local chunk, err = load("{hex_bundle}", "@{PLUGIN_NAME}", "b", _ENV)\n'
        'if not chunk then error("Compiled plugin load failed: " .. tostring(err)) end\n'
        'return chunk(...)\n'
    )
    lua_bytes = lua_content.encode("utf-8")
    print(f"\n=== Lua bundle: {len(lua_bytes):,} bytes ===")

    # ── Step 5: Generate MA3 XML ──────────────────────────────────────────
    #
    # MA3 plugin XML structure:
    #   <GMA3>
    #     <UserPlugin>               — plugin identity + optional appearance
    #       <DependencyExport>       — (optional) embedded logo image
    #       <ComponentLua>           — the Lua code
    #         <FileContent>          — Base64-encoded Lua in 1024-byte blocks
    #       </ComponentLua>
    #     </UserPlugin>
    #   </GMA3>

    print("\n=== Building XML (single-file bundle) ===")

    # Encode Lua payload as Base64 blocks
    lua_blocks = [
        base64.b64encode(lua_bytes[i:i + RAW_CHUNK]).decode()
        for i in range(0, len(lua_bytes), RAW_CHUNK)
    ]
    lua_block_lines = "\n".join(
        f'                <Block Base64="{blk}"/>'
        for blk in lua_blocks
    )
    print(f"  Lua: {len(lua_bytes):,} bytes -> {len(lua_blocks)} Base64 blocks")

    # Build appearance XML (optional logo icon)
    appearance_xml = ""
    appear_attr = ""
    logo_color_floats = _hex_color_to_floats(LOGO_COLOR)
    logo_back_rgb = _hex_color_to_rgb_attrs(LOGO_BACK_COLOR)
    if LOGO_FILE and LOGO_NAME and os.path.exists(LOGO_FILE):
        with open(LOGO_FILE, "rb") as f:
            logo_bytes = f.read()
        blocks = [
            base64.b64encode(logo_bytes[i:i + RAW_CHUNK]).decode()
            for i in range(0, len(logo_bytes), RAW_CHUNK)
        ]
        block_lines = "\n".join(
            f'                                    <Block Base64="{blk}"/>'
            for blk in blocks
        )
        appear_name = f"[[{LOGO_NAME}_png]]"
        image_name  = f"[{LOGO_NAME}_png]"
        appearance_xml = f"""
        <DependencyExport Size="1">
            <Dependency RelAddr="ShowData.Appearances.&apos;{appear_name}&apos;" Address="ShowData.Appearances.&apos;{appear_name}&apos;">
                <Appearance Name="{appear_name}" Guid="{appear_guid}" Color="{logo_color_floats}" {logo_back_rgb} ImageMode="{LOGO_IMAGE_MODE}" BackAlpha="{LOGO_BACK_ALPHA}" MediaFileName="CUSTOM/{LOGO_NAME}.png">
                    <DependencyExport Size="1">
                        <Dependency RelAddr="ShowData.MediaPools.Images.&apos;{image_name}&apos;" Address="ShowData.MediaPools.Images.&apos;{image_name}&apos;">
                            <UserImage Name="{image_name}" Guid="{image_guid}" FileName="{LOGO_NAME}.png" AddAlpha="No">
                                <FileContent Size="{len(blocks)}">
{block_lines}
                                </FileContent>
                            </UserImage>
                        </Dependency>
                    </DependencyExport>
                </Appearance>
            </Dependency>
        </DependencyExport>"""
        appear_attr = f' Appearance="[[{LOGO_NAME}_png]]"'
        print(f"  Logo: {len(logo_bytes):,} bytes -> {len(blocks)} Base64 blocks")
    elif LOGO_FILE:
        print(f"  WARNING: Logo not found at {LOGO_FILE} — building without icon")
        stats["warnings"] += 1

    # Build optional UserPlugin attributes
    author_attr = f' Author="{PLUGIN_AUTHOR}"' if PLUGIN_AUTHOR else ""
    note_attr   = f' Note="{PLUGIN_NOTE}"'     if PLUGIN_NOTE   else ""

    # Assemble final XML
    xml = f"""<?xml version="1.0" encoding="UTF-8"?>
<GMA3 DataVersion="{MA3_DATA_VERSION}">
    <UserPlugin Name="{PLUGIN_NAME}" Guid="{plugin_guid}"{author_attr}{note_attr}{appear_attr} Version="{PLUGIN_VERSION}">{appearance_xml}
        <ComponentLua Name="{PLUGIN_NAME}" Guid="{comp_guid}">
            <FileContent Size="{len(lua_blocks)}">
{lua_block_lines}
            </FileContent>
        </ComponentLua>
    </UserPlugin>
</GMA3>
"""

    # ── Step 6: Write output ──────────────────────────────────────────────

    os.makedirs(os.path.dirname(OUTPUT_FILE), exist_ok=True)
    with open(OUTPUT_FILE, "w", encoding="utf-8") as f:
        f.write(xml)

    output_size = os.path.getsize(OUTPUT_FILE)

    # ── Summary ───────────────────────────────────────────────────────────

    print(f"\n=== {PLUGIN_NAME} v{PLUGIN_VERSION} build #{build_num} ===")
    print(f"  Components:  {stats['components']}")
    print(f"  Patches:     {stats['patches_applied']}")
    print(f"  Textures:    {stats['textures_embedded']}")
    if stats["warnings"]:
        print(f"  Warnings:    {stats['warnings']}")
    print(f"  Output:      {OUTPUT_FILE}")
    print(f"  Size:        {output_size:,} bytes")


if __name__ == "__main__":
    dry = "--dry-run" in sys.argv
    build(dry_run=dry)


# ╔══════════════════════════════════════════════════════════════════════════╗
# ║  LICENSE                                                                ║
# ╚══════════════════════════════════════════════════════════════════════════╝
#
# This script is licensed for use by the original purchaser only.
#
# You may:
#   - Use this script to build and distribute your own plugins
#   - Modify this script for your own projects
#
# You may not:
#   - Share, redistribute, or resell this script
#   - Include this script in products or bundles sold to others
#   - Post this script publicly or make it available for download
#
# Copyright (c) 2026 Jesse Payne. All rights reserved.
