SceneEditorProjectLibType = {
  Scene = 1,
  Prefab = 2,
  PrefabOfficial = 3
}
SceneEditorComponentType = {Script = 10001}

function SceneEditorDeepCopy(obj)
  if type(obj) == "table" then
    local temp = {}
    for k, v in pairs(obj) do
      if not v then
        if type(v) == "boolean" then
          temp[k] = false
        else
          temp[k] = nil
        end
      else
        temp[k] = SceneEditorDeepCopy(v)
      end
    end
    return temp
  elseif type(obj) == "string" or type(obj) == "number" or type(obj) == "boolean" then
    return obj
  end
end

function SceneEditorSerialize(data)
  local SerializeStr = JSON:encode(data)
  return SerializeStr
end

function SceneEditorDeSerialize(SerializeStr)
  local data = json2table(SerializeStr)
  return data
end

function SceneEditorSaveFile(fullpath, content)
  gFunc_writeTxtFile(fullpath, content)
end

function SceneEditorReadFile(fullpath)
  local content = gFunc_readTxtFile(fullpath)
  return content
end

function SceneEditorScanDir(dir)
  local FileList = {}
  local srcdir = LuaInterface:getStdioRoot() .. dir
  local size = gFunc_directoryParseCreate(srcdir)
  for i = 1, size do
    local ok, name, bIsDir = gFunc_directoryParseGetResult(i - 1, "", true)
    if ok and name and not bIsDir then
      local info = {}
      info.name = name
      info.bIsDir = bIsDir
      table.insert(FileList, info)
    end
  end
  return FileList
end
