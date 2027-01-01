GrandMA3 Plugin Compiler Tool
VERSION 1.0
==============================
Speedy Insert here: Contact Jesse Payne for more. In FBmessenger
Thank you for your purchase!

This script compiles and obfuscates a multi-file GrandMA3 Lua plugin into a single .xml
file that can be imported directly into MA3. All source code, textures, and
icons are bundled inside the XML. No external files needed at runtime.

Your Lua source is compiled to stripped bytecode. No variable names, no
comments, no debug info, no readable source in the output.


REQUIREMENTS
------------

  - Python 3.6+
  - Lua 5.4 compiler (luac). MA3 runs Lua 5.4 internally. The bytecode
    version must match exactly or the plugin will fail to load.

Install luac 5.4:

  macOS (Homebrew):   brew install lua@5.4
  Linux (apt):        sudo apt install lua5.4
  Windows:            Download from https://www.lua.org/download.html

Verify your version:

  luac -v

Should print "Lua 5.4.x".


QUICK START
-----------

  1. Copy build_plugin.py into your plugin project directory
  2. Open it and edit the CONFIGURATION section at the top
  3. Run:  python3 build_plugin.py
  4. Import the output .xml into GrandMA3 via Menu > Plugins > Import


HOW YOUR PLUGIN SHOULD BE STRUCTURED
-------------------------------------

The build tool expects your plugin to be split into a main file and one or
more component modules.


Main file
~~~~~~~~~

Your main .lua file is the entry point. It contains Main(display_handle),
your plugin's global config, and calls to loadComponent() for each module.

It needs two things for the build tool to work:

1. A loadComponent function definition:

    local function loadComponent(name)
    end

   The body can be empty. The build tool finds this function by its signature
   and replaces it with an obfuscated bytecode loader. You don't need to write
   any loading logic.

2. A loadComponent() call for each module:

    loadComponent("MyState")
    loadComponent("MyUI")
    loadComponent("MySignals")

   The build tool maps these calls to the bundled modules. The string must
   exactly match the module name in your COMPONENTS config.


Component modules
~~~~~~~~~~~~~~~~~

Each component is a separate .lua file. When the build tool bundles your
plugin, each component is compiled to bytecode independently, then embedded
as hex-encoded data inside the main file.

At runtime, when loadComponent("MyState") is called, the injected loader
decodes the bytecode and executes it with load(). Components run in the
global environment, so any functions or variables they define are available
to all other components.


Example project structure
~~~~~~~~~~~~~~~~~~~~~~~~~

  my_plugin/
    MyPlugin.lua            main file (MAIN_FILE)
    MyState.lua             component
    MyUI.lua                component
    MySignals.lua           component
    bin/
      my_icon.png           plugin pool icon (LOGO_FILE)
      my_button.tga         embedded texture (EMBEDDED_TEXTURES)
    obfuscated/
      MyPlugin.xml          build output (OUTPUT_FILE)
    build_plugin.py         this script


CONFIGURATION REFERENCE
-----------------------

All configuration is at the top of build_plugin.py in the CONFIGURATION
section. Everything below the BUILD ENGINE line should not need editing.


LUAC
~~~~

Path to your Lua 5.4 compiler binary.

  LUAC = "/opt/homebrew/opt/lua@5.4/bin/luac"

Common paths:
  macOS (Homebrew):   /opt/homebrew/opt/lua@5.4/bin/luac
  Linux (apt):        /usr/bin/luac5.4
  Windows:            C:\lua54\luac.exe


PLUGIN_NAME
~~~~~~~~~~~

The name shown in the MA3 plugin pool. Also used to generate stable GUIDs,
so reimporting a build with the same name overwrites the previous version
instead of creating a duplicate.

  PLUGIN_NAME = "MyPlugin"


PLUGIN_VERSION
~~~~~~~~~~~~~~

Displayed in MA3 plugin info. Gets embedded in both the XML and the Lua
--<version> tag.

  PLUGIN_VERSION = "1.0"


PLUGIN_AUTHOR
~~~~~~~~~~~~~

Your name or studio. Shows up in the MA3 plugin info panel. Set to None
or "" to omit.

  PLUGIN_AUTHOR = "Your Name"


PLUGIN_NOTE
~~~~~~~~~~~

A short description shown in the MA3 plugin info panel. Set to None or ""
to omit.

  PLUGIN_NOTE = "My plugin does something useful."


PLUGIN_DIR
~~~~~~~~~~

Root directory of your plugin source files.

  PLUGIN_DIR = "/path/to/your/plugin/"


MAIN_FILE
~~~~~~~~~

Path to your plugin's entry-point .lua file.

  MAIN_FILE = PLUGIN_DIR + "MyPlugin.lua"


OUTPUT_FILE
~~~~~~~~~~~

Where the compiled .xml gets written. The directory is created automatically
if it doesn't exist.

  OUTPUT_FILE = PLUGIN_DIR + "obfuscated/MyPlugin.xml"


COMPONENTS
~~~~~~~~~~

List of every Lua module your plugin loads. Each entry is a tuple of
(module_name, source_directory).

module_name must exactly match the string in your loadComponent() call.
source_directory is the folder containing <module_name>.lua.

Module names are automatically replaced with obfuscated keys (c1, c2, ...)
in the compiled output. The original filenames are not visible.

Order matters: list dependencies before the modules that use them.

  COMPONENTS = [
      ("MyState",     PLUGIN_DIR),
      ("MyUI",        PLUGIN_DIR),
      ("MySignals",   PLUGIN_DIR),
  ]

If you use shared libraries from another directory, define additional path
variables:

  LIB_DIR = "/path/to/shared/libs/"

  COMPONENTS = [
      ("json",        LIB_DIR),
      ("MyState",     PLUGIN_DIR),
      ("MyUI",        PLUGIN_DIR),
  ]


LOGO_FILE and LOGO_NAME
~~~~~~~~~~~~~~~~~~~~~~~~

Optional PNG image for the plugin pool icon. Gets embedded directly in the
XML as an MA3 Appearance and UserImage.

LOGO_NAME is the internal reference name (no spaces, no file extension).

Set both to None to skip. The plugin will use MA3's default gear icon.

  LOGO_FILE = PLUGIN_DIR + "bin/my_icon.png"
  LOGO_NAME = "my_icon"


LOGO_COLOR, LOGO_BACK_COLOR, LOGO_IMAGE_MODE, LOGO_BACK_ALPHA
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Optional appearance settings that control how the plugin icon is displayed
in the MA3 pool. Only used when LOGO_FILE and LOGO_NAME are set.

LOGO_COLOR is a hex color tint applied to the icon. Use "#RRGGBB" or
"#RRGGBBAA" format. White (the default) means no tint. The build tool
converts this to the float format that MA3 expects internally.

  LOGO_COLOR = "#FFFFFF"
  LOGO_COLOR = "#FF0000"       (red tint)
  LOGO_COLOR = "#FFFFFF80"     (white, 50% opacity)

LOGO_BACK_COLOR is the background color behind the icon, in "#RRGGBB"
format. The build tool converts this to the BackR/BackG/BackB attributes
that MA3 expects. Default is black.

  LOGO_BACK_COLOR = "#000000"

LOGO_IMAGE_MODE controls how the image fills the pool slot. Options are
"Crop", "ScaleKeep", "ScaleAndCrop", and "ScaleAndStretch".

  LOGO_IMAGE_MODE = "Crop"

LOGO_BACK_ALPHA sets the background opacity behind the icon, from 0
(fully transparent) to 255 (fully opaque).

  LOGO_BACK_ALPHA = "255"


EMBEDDED_TEXTURES
~~~~~~~~~~~~~~~~~

Optional list of TGA texture files to embed as hex-encoded Lua variables.
Used for custom textures that your plugin registers at runtime (command-line
button icons, custom UI elements, etc.).

Each entry is a tuple of (lua_variable, tga_file_path, downscale_size_or_None).

  EMBEDDED_TEXTURES = [
      ("MY_ICON_DATA",       PLUGIN_DIR + "bin/icon.tga",  None),
      ("MY_ICON_DATA_SMALL", PLUGIN_DIR + "bin/icon.tga",  32),
  ]

See the EMBEDDED TEXTURES (TGA) section below for how to use these at
runtime.

Set to [] if your plugin doesn't use embedded textures.


SOURCE_PATCHES
~~~~~~~~~~~~~~

Optional list of find/replace operations applied to your main .lua file
before compilation. Useful for stripping dev-time paths, disabling debug
flags, or swapping values between dev and release.

Each entry is a tuple of (pattern, replacement, is_regex).

  SOURCE_PATCHES = [
      # Remove a dev-time variable
      (r'-- Dev only.*?\n.*?DEV_PATH.*?\n', '', True),

      # Disable debug mode for release
      ('DEBUG = true', 'DEBUG = false', False),
  ]

Patches are applied in order. If a literal pattern is not found, a warning
is printed but the build continues.

Set to [] if you don't need source patches.


MA3_DATA_VERSION
~~~~~~~~~~~~~~~~

The MA3 internal data format version string. Should match your target MA3
release. Check your MA3 version's existing plugin .xml files if unsure.

  MA3_DATA_VERSION = "2.3.1.1"


EMBEDDED TEXTURES (TGA)
------------------------

The build tool can embed TGA image data directly into your plugin's Lua
code. This lets you ship custom textures (button icons, etc.) without
separate files.


How it works - Build time
~~~~~~~~~~~~~~~~~~~~~~~~~

1. In your main .lua file, declare a placeholder variable set to nil:

    MY_ICON_DATA = nil

2. In build_plugin.py, add the texture to EMBEDDED_TEXTURES:

    EMBEDDED_TEXTURES = [
        ("MY_ICON_DATA", PLUGIN_DIR + "bin/icon.tga", None),
    ]

3. The build tool reads the TGA file, converts it to a hex-text string
   (pure ASCII, 2 characters per byte), and replaces MY_ICON_DATA = nil
   with MY_ICON_DATA = "00020200..." in the compiled output.

The optional third value is a downscale size. Pass an integer (e.g. 32) to
downscale the TGA to that resolution using nearest-neighbor sampling, or
None to embed at original size. Downscaling is useful for creating small
icon variants from a single source file.


How it works - Runtime
~~~~~~~~~~~~~~~~~~~~~~

At runtime, the variable contains a hex-text string. To use it as a texture,
you need to:

  1. Convert the hex-text back to binary bytes
  2. Write the binary to a TGA file on disk
  3. Register the TGA with MA3's texture system

Here is a minimal example:

    -- Convert hex-text string to raw binary bytes
    local function hexToBytes(s)
      return (s:gsub('..', function(b)
        return string.char(tonumber(b, 16))
      end))
    end

    -- Write TGA to MA3's resource directory and register it
    local function registerTexture(name, hex_data)
      if not hex_data then return nil end

      -- Get MA3's resource/textures/ directory
      local sep = GetPathSeparator()
      local ok, resPath = pcall(function()
        return GetPath(Enums.PathType.Resource)
      end)
      if not ok or not resPath then return nil end
      local dir = resPath .. sep .. "textures" .. sep

      -- Write TGA file
      local tga_bytes = hexToBytes(hex_data)
      local path = dir .. name .. ".tga"
      local fh = io.open(path, "wb")
      if not fh then return nil end
      fh:write(tga_bytes)
      fh:close()

      -- Register with MA3's texture system
      local textures = Root().GraphicsRoot.TextureCollect.Textures
      local tex = textures:Append()
      tex.Lock     = "No"
      tex.Name     = name
      tex.FileName = name .. ".tga"
      tex.Lock     = "Yes"

      return name
    end

    -- Usage:
    registerTexture("my_button_icon", MY_ICON_DATA)

After registration, you can reference the texture by name on any UI element:

    button.Texture = "my_button_icon"


TGA file requirements
~~~~~~~~~~~~~~~~~~~~~

The build tool (and the optional downscaler) only supports:

  - Uncompressed TGA (image type 2)
  - 32-bit RGBA (32 bits per pixel)

Most image editors can export to this format. In Photoshop, save as TGA with
32 bits/pixel. In GIMP, export as TGA with no compression.


PLUGIN POOL ICON (PNG)
----------------------

The LOGO_FILE option embeds a PNG image that shows up as the plugin's icon
in the MA3 plugin pool.

This is separate from embedded textures. The logo is embedded in the XML as
an MA3 Appearance object and linked to the UserPlugin via the Appearance
attribute. You don't need to write any Lua code to use it.

Any PNG image works. Recommended size is 256x256 or larger. MA3 will scale
it as needed.


BUILD NUMBERS
-------------

The build tool automatically tracks a build counter in a .build_number file
stored next to the script. Each build increments the counter and embeds it
in the output's --<build> tag.

This lets you identify exactly which build is running on a console. MA3 reads
the build tag and shows it in plugin info.

The counter persists across builds. You can reset it by deleting the
.build_number file.

Dry-run mode shows what the next build number will be without incrementing it.


DRY-RUN MODE
-------------

Run with --dry-run to validate your configuration without compiling anything:

  python3 build_plugin.py --dry-run

This checks:

  - PLUGIN_NAME is set (not the default)
  - The Lua compiler exists at the LUAC path
  - MAIN_FILE exists
  - COMPONENTS is not empty
  - All component source files exist
  - No duplicate component names
  - Every component has a matching loadComponent() call in the main file

Example output:

  === Dry run: MyPlugin v1.0 ===
    Main file:   /path/to/MyPlugin.lua
    Output:      /path/to/obfuscated/MyPlugin.xml
    Components:  4
      [c1] json                 OK
      [c2] MyState              OK
      [c3] MyUI                 OK
      [c4] MySignals            OK
    Logo:        /path/to/bin/icon.png
    Textures:    1
    Patches:     0
    Next build:  #1

    Config OK — ready to build.

WHAT THE OUTPUT LOOKS LIKE
--------------------------

The output is a standard MA3 plugin XML file:

  <?xml version="1.0" encoding="UTF-8"?>
  <GMA3 DataVersion="2.3.1.1">
      <UserPlugin Name="MyPlugin" Author="Your Name" Note="Description"
                  Appearance="[[icon_png]]" Version="1.0">
          <!-- embedded logo image (if configured) -->
          <DependencyExport>...</DependencyExport>
          <!-- compiled Lua bytecode -->
          <ComponentLua Name="MyPlugin" FileName="MyPlugin.lua">
              <FileContent Size="...">
                  <Block Base64="..."/>
                  <Block Base64="..."/>
              </FileContent>
          </ComponentLua>
      </UserPlugin>
  </GMA3>

The ComponentLua contains a tiny Lua loader (3 lines of readable source)
that decodes the hex-encoded bytecode payload and executes it. Everything
else in the output is compiled bytecode. No original source is recoverable.


TROUBLESHOOTING
---------------

"Lua compiler not found"
  Update the LUAC path in the config. Run "which luac" (macOS/Linux) or
  "where luac" (Windows) to find it.

"luac failed" or bytecode errors on import
  Version mismatch. Run "luac -v" and verify it says 5.4.x. MA3 uses Lua
  5.4. Bytecode compiled with any other version will not load.

"Could not find loadComponent function to replace"
  The build tool looks for "local function loadComponent(" in your main
  file. Make sure the function exists and uses that exact signature.

"No loadComponent() call found for [module]"
  You have a component in your COMPONENTS list but no matching
  loadComponent("name") call in the main file. Either add the call or
  remove the component from the list.

Plugin shows no/broken appearance in plugin pool instead of my logo
  Check that LOGO_FILE points to a valid PNG and LOGO_NAME is set. The
  build output should show "Logo: X bytes" in the log. If it shows a
  warning, the file path is wrong.

Embedded texture not showing up at runtime
  Make sure the placeholder variable in your main file is set to nil
  (e.g. MY_VAR = nil). The build tool does a literal string replacement
  of "MY_VAR = nil" with the hex data. If the placeholder doesn't match
  exactly, the texture won't be embedded.


LICENSE
-------

This script is licensed for use by the original purchaser only. You may use
it to build and distribute your own plugins, and you may modify it for your
own projects. You may not share, redistribute, or resell the script itself.
