-- An exported sketch unpacks its data folder away from the program
-- (PROCESSING_DATA_DIR). Everything that loads a file has to look there,
-- with or without "data/" in front.
-- env: PROCESSING_DATA_DIR=unpacked
-- stdout: files ok
function setup()
  size(60, 60)
  saveStrings("unpacked/t.txt", { "one", "two" })
  saveStrings("unpacked/sub/t.txt", { "three" })
  saveStrings("unpacked/t.csv", { "a,b", "1,2" })
  saveStrings("unpacked/t.json", { '{"a": 5}' })
  saveStrings("unpacked/t.xml", { "<a><b/></a>" })
  saveStrings("unpacked/t.svg", { '<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10"><rect width="5" height="5"/></svg>' })
  createImage(4, 4, RGB):save("unpacked/p.png")
  for _, dir in ipairs({ "", "data/", "./data/" }) do
    assert(#loadStrings(dir .. "t.txt") == 2)
    assert(loadStrings(dir .. "sub/t.txt")[1] == "three")
    assert(loadTable(dir .. "t.csv", "header"):getInt(0, "b") == 2)
    assert(loadJSON(dir .. "t.json").a == 5)
    assert(loadXML(dir .. "t.xml"):getChildCount() == 1)
    assert(#loadBytes(dir .. "t.txt") == 8)
    assert(createReader(dir .. "t.txt"):readLine() == "one")
    local f = assert(createInput(dir .. "t.txt")) f:close()
    assert(loadShape(dir .. "t.svg").width == 10)
    assert(loadImage(dir .. "p.png").width == 4)
  end
  print("files ok")
  exit()
end
