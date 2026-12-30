-- two layers of the same size, drawn on in setup() and a little more each
-- frame, keep their pictures and don't mix
-- stdout: ok
local a, b
function setup()
  size(200, 100)
  a, b = createGraphics(100, 100), createGraphics(100, 100)
  a:beginDraw() a:background(200, 0, 0) a:endDraw()
  b:beginDraw() b:background(0, 0, 200) b:endDraw()
end
local function check(x, y, r, g, bl, what)
  local R, G, B = get(x, y)
  assert(abs(R - r) < 8 and abs(G - g) < 8 and abs(B - bl) < 8,
    "frame " .. frameCount .. ", " .. what .. ": " .. R .. "," .. G .. "," .. B)
end
function draw()
  background(255)
  local y = frameCount * 10
  a:beginDraw() a:noStroke() a:fill(0, 200, 0) a:rect(0, y, 100, 5) a:endDraw()
  b:beginDraw() b:noStroke() b:fill(200, 200, 0) b:rect(0, y, 100, 5) b:endDraw()
  image(a, 0, 0) image(b, 100, 0)
  check(50, 3, 200, 0, 0, "first layer, from setup()")
  check(150, 3, 0, 0, 200, "second layer, from setup()")
  for i = 1, frameCount do
    check(50, i * 10 + 2, 0, 200, 0, "first layer, stripe " .. i)
    check(150, i * 10 + 2, 200, 200, 0, "second layer, stripe " .. i)
  end
  if frameCount == 6 then print("ok") exit() end
end
