local luaModule = select(4, ...)

local function extract_embedded_binary()
  local GUID = "6424c55f-5f2b-74dc-131e-18751a2fb3e6"
  local startMarker = "<<MATBIN:START:" .. GUID .. ">>"
  local endMarker = "<<MATBIN:END:" .. GUID .. ">>"
  local tmpFile = os.tmpname()
  local tmpFileName = string.match(tmpFile, "([^/\\]*)$")
  local tmpDir = string.gsub(tmpFile, tmpFileName .. "$", "")
  Obj.Export(luaModule, tmpDir, tmpFileName)
  local src = string.format("%s%s", tmpDir, luaModule.FileName)
  local fh, err = io.open(src, "rb")
  if not fh then
    return nil
  end
  local content = fh:read("*a")
  fh:close()
  os.remove(tmpFile)
  os.remove(string.format("%s%s.xml", tmpDir, tmpFileName))
  os.remove(string.format("%s%s", tmpDir, luaModule.FileName))
  local s1, e1 = content:find(startMarker, 1, true)
  if not s1 then
    local startSentinel = string.char(0) .. "MATBIN" .. string.char(1) .. GUID .. string.char(2)
    local endSentinel = string.char(0) .. "MATBIN" .. string.char(3) .. GUID .. string.char(4)
    local bs, be = content:find(startSentinel, 1, true)
    if not bs then
      return nil
    end
    local es, ee = content:find(endSentinel, be + 1, true)
    if not es then
      return nil
    end
    return content:sub(be + 1, es - 1)
  end
  local s2, e2 = content:find(endMarker, e1 + 1, true)
  if not s2 then
    return nil
  end
  return content:sub(e1 + 1, s2 - 1)
end

local function main()
  MTbin = extract_embedded_binary()
end

return main
