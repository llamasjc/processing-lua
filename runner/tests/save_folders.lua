-- Saving into a folder that isn't there makes it, as in Processing.
-- stdout: folders ok
local function there(path) local f = io.open(path, "rb") if f then f:close() end return f ~= nil end
function setup()
  size(60, 60)
  saveFrame("frames/f-####.png")
  save("shots/one.png")
  saveStrings("text/deep/a.txt", { "a" })
  saveBytes("bytes/a.bin", { 1, 2 })
  saveTable(createTable("a"), "tables/a.csv")
  saveJSON("json/a.json", { 1 })
  saveXML(XML("a"), "xml/a.xml")
  createImage(4, 4, RGB):save("images/a.png")
  IntList(1, 2):save("lists/a.txt")
  local w = createWriter("writers/a.txt") w:println("a") w:close()
  createOutput("outputs/a.bin"):close()
  for _, p in ipairs({ "frames/f-0000.png", "shots/one.png", "text/deep/a.txt", "bytes/a.bin", "tables/a.csv", "json/a.json",
                       "xml/a.xml", "images/a.png", "lists/a.txt", "writers/a.txt", "outputs/a.bin" }) do
    assert(there(p), p .. " wasn't written")
  end
  print("folders ok")
  exit()
end
