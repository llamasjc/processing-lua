-- things that work in Processing and used to do nothing here: lights in the
-- current colorMode, pixels of a new image without updatePixels(), TAB as a
-- separator, and getVertex() over a big drawing without stopping the sketch
-- stdout: ok
-- timeout: 10
function setup() size(300, 100, P3D) noLoop() end
local function near(x, y, r, g, b, what)
  local R, G, B = get(x, y)
  assert(abs(R - r) < 12 and abs(G - g) < 12 and abs(B - b) < 12, what .. ": " .. R .. "," .. G .. "," .. B)
end
function draw()
  background(0) noStroke()
  -- lights and materials follow colorMode
  colorMode(RGB, 1) fill(1)
  directionalLight(0.8, 0.4, 0, 0, 0, -1)
  push() translate(50, 50) box(50) pop()
  noLights() colorMode(RGB, 255) fill(255)
  directionalLight(204, 102, 0, 0, 0, -1)
  push() translate(250, 50) box(50) pop()
  noLights()
  near(35, 50, 204, 102, 0, "colorMode(RGB, 1)")
  near(265, 50, 204, 102, 0, "colorMode(RGB, 255)")

  -- a new image shows its pixels the first time it's drawn
  local img = createImage(20, 20, RGB)
  for i = 0, 399 do img.pixels[i] = color(0, 200, 0) end
  image(img, 100, 0)
  near(110, 10, 0, 200, 0, "first draw")
  -- after that it's updatePixels(), as in Processing
  for i = 0, 399 do img.pixels[i] = color(0, 0, 200) end
  image(img, 100, 0)
  near(110, 10, 0, 200, 0, "without updatePixels")
  img:updatePixels() image(img, 100, 0)
  near(110, 10, 0, 0, 200, "with updatePixels")
  -- a method is a use too, and set() afterwards isn't lost
  local two = createImage(20, 20, RGB)
  for i = 0, 399 do two.pixels[i] = color(200, 0, 0) end
  near(0, 0, 0, 0, 0, "canvas")
  local r = red(two:get(3, 3))
  assert(abs(r - 200) < 2, "get: " .. r)
  two:set(10, 10, color(0, 200, 200))
  image(two, 130, 0)
  near(140, 10, 0, 200, 200, "set")

  -- width follows resize()
  assert(two.width == 20, "width") two:resize(8, 4)
  assert(two.width == 8 and two.height == 4 and #two.pixels + 1 == 32, "resized: " .. two.width .. " " .. #two.pixels)

  -- TAB, ENTER and RETURN as separators
  assert(#split("a\tb\tc", TAB) == 3 and #split("a\nb", ENTER) == 2, "split")
  assert(#splitTokens("a\t\tb", TAB) == 2 and join({ "a", "b" }, TAB) == "a\tb", "splitTokens, join")
  assert(#split("192", 9) == 1 and split("a,b", ",")[2] == "b", "split on text")

  -- key is CODED for Shift and the arrows: comparing it with letters is
  -- false, not an error
  local key = CODED
  assert(not (key >= "A" and key <= "Z") and not (key >= "a" and key <= "z") and key == CODED, "CODED")

  -- JSON with a comma after the last item, like Processing's own data.json
  local j = parseJSON('{ "a": [1, 2, ], "b": 3, }')
  assert(#j.a == 2 and j.b == 3, "trailing comma")

  -- every point of a drawing with many
  local f = io.open("many.svg", "w")
  f:write('<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100"><path d="M0 0')
  for i = 1, 6000 do f:write(" L", i % 100, " ", i // 100) end
  f:write('"/></svg>') f:close()
  local many = loadShape("many.svg")
  local s, n = many:getChild(0), 0
  for i = 0, s:getVertexCount() - 1 do n = n + s:getVertex(i).x end
  assert(n > 200000, "getVertex: " .. n)
  -- getChild() every frame gives the same child, not nil after a while
  for i = 1, 20000 do assert(many:getChild(0) == s, "getChild") end
  print("ok") exit()
end
