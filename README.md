# Lua Mode for Processing 4

Write Processing sketches in Lua. Run them in the IDE, or export simple 2D ones to LOVE2D and Roblox.

```lua
function setup()
  size(640, 480)
end

function draw()
  background(20, 20, 30)
  fill(255, 80, 40)
  ellipse(mouseX, mouseY, 40, 40)
end
```

## How it works

The IDE path uses **luamode-runner**, a small Rust binary that embeds Lua 5.4 via mlua and drives the Processing event loop through the same `App` builder that native Processing sketches use. No LuaJIT FFI, no separate window creation step — the runner *is* a Processing sketch, just driven by Lua. Every Processing function (`rect`, `noise`, `lerpColor`, ...) is registered as a Lua global before your sketch loads.

The LOVE2D and Roblox paths use `mode/lua/processing.lua`, a pure-Lua implementation of the Processing API that delegates to a swappable backend. Same sketch source, different host.

Syntax highlighting and real-time lint feedback are powered by tree-sitter.

## Textures, cameras, models and video

These run in the IDE (luamode-runner); the LOVE2D and Roblox exports don't have them.

```lua
beginShape() texture(img)                     -- vertex(x, y, u, v) or vertex(x, y, z, u, v)
vertex(0, 0, 0, 0) vertex(100, 0, 1, 0) vertex(100, 100, 1, 1)
endShape()
textureMode(NORMAL) textureWrap(REPEAT)
beginCamera() rotateY(0.2) endCamera()        -- also frustum, ortho(l, r, b, t), printCamera, modelX, screenZ
local model = loadShape("ship.obj")           -- OBJ with its .mtl colors and pictures
local box = createShape(BOX, 40, 40, 40)
local movie = Movie("clip.mp4") movie:loop()  -- needs ffmpeg
if movie:available() then movie:read() end
image(movie, 0, 0)
local cam = Capture(640, 480) cam:start()     -- Capture.list() for the camera names
```

Shaders: `local s = loadShader("blur.glsl")` (or `createShader(text)`),
`s:set("radius", 3)`, `s:set("other", img)`, `s:set("kernel", {...})` for an array, `filter(s)`. Processing's GLSL
filter shaders, run on the CPU by default and on the GPU with libprocessing.
`shader(s)` colors the shapes drawn after it (`vertColor` is the fill) until
`resetShader()`, on both renderers.
`loadShader("frag.glsl", "vert.glsl")` (or `createShader(frag, vert)`) adds a
vertex shader with Processing's attributes, matrices and varyings, on both
renderers.

`clip(x, y, w, h)` / `noClip()`, `hint(DISABLE_DEPTH_TEST)`, `link(url)`, `launch(...)`, `saveStream(target, source)`, and
`loadJSONObject`, `loadJSONArray`, `parseJSONObject`, `parseJSONArray`,
`saveJSONObject`, `saveJSONArray` (nil when the file holds the other kind).
`beginRecord("out.svg")` / `beginRecord(PDF, "out.pdf")` ... `endRecord()`,
`windowRatio(w, h)` with `rwidth`, `rheight`, `rmouseX`, `rmouseY`,
`attrib("name", ...)` for vertex shaders (whose `color` is each vertex's
fill), `font:getShape(c)` for a character's outline, and `createInput` / `createOutput`
(Lua file objects).

Also: `spotLight`, `lightFalloff`, `lightSpecular`, `ambient`, `specular`,
`emissive`, `shininess`, `bezierDetail`, `curveDetail`, `curveTightness`,
`shapeMode`, `copy`, `blend`, `mouseClicked()` (only when the mouse didn't
drag), `windowMove`, `windowResize`, `printMatrix`, XML (`loadXML`,
`parseXML`, `saveXML`, `XML("name")`), `createWriter`, `createReader`,
`selectInput("prompt", "callback")` and its Output and Folder friends,
`match` / `matchAll` with regular expressions like Processing's, the array
helpers (`append`, `subset`, `splice`, `sort`...), and `thread("work")`, which
runs `work()` a step at a time between frames (`coroutine.yield()` for a step).

## Processing's classes and events

PVector, IntList, FloatList, StringList, IntDict, FloatDict, StringDict,
Table, TableRow, XML, PShape and the matrix objects from `getMatrix()` have
Processing's methods. Images and fonts are numbers that answer them too:
`img:resize(w, h)`, `img.width`, `img:mask(m)`, `font:getSize()`.
`focusGained`, `focusLost`, `mouseEntered`, `mouseExited`, `windowMoved`
and `windowResized` are called like the other events. `PARITY.md` lists
what was checked against Processing's Java API and what is left out.

## Building

You need:
- Java 11+
- Gradle 8+
- Rust (stable) — optional; only needed to build `luamode-runner`

Set `PROCESSING_HOME` to your Processing 4 installation:

```sh
export PROCESSING_HOME=/path/to/processing-4
./gradlew build
```

To skip the Rust build (Java-only iteration):

```sh
SKIP_RUNNER=1 ./gradlew build
```

The fat JAR lands at `mode/LuaMode.jar`. To build the distribution ZIP:

```sh
./gradlew dist
# → build/distributions/LuaMode-0.1.0.zip
```

### Building luamode-runner by hand

```sh
cd runner
cargo build --release
# binary at runner/target/release/luamode-runner
```

For the libprocessing renderer (picked in the toolbar menu left of the mode
selector), build a second runner. It compiles Bevy, so the first build takes
a while, and it needs Rust stable and GLFW 3.4. It uses your own
libprocessing checkout (`LIBPROCESSING_DIR`, then `~/lp-fork`, then `~/sketchbook/libprocessing`)
when there is one, and otherwise the commit of
[our fork](https://github.com/llamasjc/libprocessing) that RustMode pins, the one releases ship:

```sh
runner/build-libprocessing.sh
# binary at runner/target-libprocessing/release/luamode-runner
```

`~/lp-fork` is preferred over `~/sketchbook/libprocessing` when both are
there. With the fork a frame costs one engine update, and the window shows each frame one frame after it's drawn.
RustMode's README has the details. If the build stops with `Terminated` or
`SIGTERM`, it ran out of memory: run it again with `CARGO_BUILD_JOBS=2`.

Copy it to `mode/runner/<platform>/luamode-runner` where `<platform>` is one of:
`linux-x86_64`, `linux-aarch64`, `macos-x86_64`, `macos-aarch64`, `windows-x86_64`.

### Building the tree-sitter grammar

The `lib/linux-x86_64/libtree-sitter-lua.so` in this repo was built from
[tree-sitter-grammars/tree-sitter-lua](https://github.com/tree-sitter-grammars/tree-sitter-lua).
For other platforms:

```sh
git clone https://github.com/tree-sitter-grammars/tree-sitter-lua
cd tree-sitter-lua
# Linux / macOS:
cc -shared -fPIC -O2 src/parser.c src/scanner.c -o libtree-sitter-lua.so
# macOS:
cc -shared -fPIC -O2 src/parser.c src/scanner.c -o libtree-sitter-lua.dylib
# Windows (MSVC):
cl /LD src/parser.c src/scanner.c /Fe:tree-sitter-lua.dll
```

Drop the result in `lib/<platform>/`.

## Installing in Processing

1. Unzip `LuaMode-<version>.zip` into your Processing modes folder:
   - macOS: `~/Documents/Processing/modes/`
   - Linux: `~/sketchbook/modes/`
   - Windows: `Documents\Processing\modes\`
2. Restart Processing 4.
3. Switch to Lua Mode from the mode dropdown.

## Project layout

```
LuaMode/
  src/java/processing/mode/lua/
    LuaMode.java          Mode plugin entry point; extracts luamode-runner from JAR
    LuaEditor.java        Editor window; owns token marker and run/stop
    LuaBuild.java         Assembles combined source, runs luamode-runner, maps errors
    LuaRunner.java        Drives LuaBuild on a background thread
    LuaErrorMapper.java   Maps interpreter error lines back to sketch tabs
    LuaLinter.java        Tree-sitter AST lint (syntax errors, setup()/draw() calls)
    LuaExporter.java      Roblox LocalScript export
    LuaInputHandler.java  Auto-pairing for (), [], {}, quotes
    TsLuaTokenMarker.java Async tree-sitter syntax highlighter (debounced, 150ms)
    TsLuaEngine.java      Thread-safe pool of tree-sitter parsers
    LuaProblem.java       Error/warning with tab + line
  runner/
    src/main.rs           luamode-runner: Rust binary, embeds Lua 5.4 via mlua
    Cargo.toml
  mode/lua/
    processing.lua        Pure-Lua Processing API (for LOVE2D + Roblox paths)
    backends/
      love2d.lua
      roblox.lua
  examples/
    Basics/               Hello World, Bouncing Balls, Noise Terrain, Paint
    Export/               Roblox Starter, LOVE2D Starter
  queries/
    highlights.scm        Tree-sitter syntax highlight queries
    tags.scm              Go-to-definition tags
  lib/
    <platform>/           Compiled tree-sitter-lua grammar (.so / .dylib / .dll)
```

## Export Application

File > Export Application (Ctrl+Shift+E) makes a standalone program, laid
out like Processing's own export: a folder named for this platform
(`linux-amd64`, `macos-aarch64`, `windows-amd64`...) inside the sketch
folder, holding a launcher named after the sketch (a shell script; `.bat`
on Windows), `lib/` with the runner and the sketch (all tabs in one
`sketch.lua`), and a copy of `data/`. The launcher starts it from its own
folder, so `data/` files are found wherever the export is moved, and in
local time. It uses the renderer picked in the toolbar; a libprocessing
export needs GLFW 3.4 and Vulkan where it runs. Like Processing's, an
export is for the platform it was made on.

File > Export as PDEZ zips the sketch folder next to it as `<sketch>.pdez`,
like Processing's: open the file in Processing to install the sketch. The
platform folders Export Application made are left out of it.

`loadStrings` and `loadJSON` look in `data/` too, like Processing's (images,
XML, tables and bytes already did).

## Roblox

Open your sketch in the Processing IDE and choose **File > Export for Roblox...**

This writes a single `.lua` file with the backend require boilerplate prepended. Drop it into a LocalScript in Roblox Studio. You need two ModuleScripts in ReplicatedStorage:
- `Processing` — `mode/lua/processing.lua`
- `ProcessingBackendRoblox` — `mode/lua/backends/roblox.lua`

## LOVE2D

Two ways to run a sketch in LOVE2D:

**From the IDE:** Choose **File > Export for LOVE2D...** and pick where
to put it. The exporter writes a self-contained game folder there:

```
MySketch-love2d/
  main.lua          ← loads the sketch and drives the LOVE2D event loop
  conf.lua          ← minimal LOVE2D config
  MySketch.lua      ← your sketch source
  data/             ← a copy of the sketch's data folder, if it has one
  processing/       ← processing.lua + backends/love2d.lua
```

Then run it with `love MySketch-love2d/`.

**From the repo directly** (development): `main.lua` at the repo root accepts
a `--sketch` argument:

```sh
love . --sketch examples/Basics/Bouncing\ Balls/Bouncing\ Balls.lua
love . --sketch examples/Basics/Paint/Paint.lua
love . --sketch "examples/Export/LOVE2D Starter/LOVE2D Starter.lua"
```

The LOVE2D and Roblox exports cover basic 2D drawing, text, mouse and keyboard;
LOVE2D also loads images. 3D, shaders, video and the data functions
(`loadStrings`, `loadJSON`...) only work in the IDE and in Export Application.
LOVE2D runs LuaJIT and Roblox runs Luau, not Lua 5.4: LuaJIT has no `//`, for
example.

## License

MIT
