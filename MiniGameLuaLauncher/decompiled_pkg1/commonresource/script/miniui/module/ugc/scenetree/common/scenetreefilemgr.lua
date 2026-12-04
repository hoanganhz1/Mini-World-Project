local SceneTreeFileMgr = ClassEx("SceneTreeFileMgr")
local instance
local cjson = require("cjson")
local m_UseCjson = true

function SceneTreeFileMgr:GetInst()
  if instance == nil then
    instance = ClassList.SceneTreeFileMgr.instance()
  end
  return instance
end

function SceneTreeFileMgr:Init(param)
end

function SceneTreeFileMgr:SaveFile(resId, restype, contant, unzip)
  if not contant or contant == "" then
    return false
  end
  return UGCGetInst("UGCMapResourceMgr"):SaveContent(resId, restype, contant, unzip)
end

function SceneTreeFileMgr:ReadFile(resId, restype)
  local ret, contant = UGCGetInst("UGCMapResourceMgr"):ReadContent(resId, restype)
  if not ret then
    return nil
  end
  return contant
end

function SceneTreeFileMgr:DeleteFile(resId, restype)
  return UGCGetInst("UGCMapResourceMgr"):DeleteAsset(resId, restype)
end

function SceneTreeFileMgr:table2json(luaTable)
  local json = ""
  if m_UseCjson then
    json = cjson.encode(luaTable)
  else
    json = JSON:encode(luaTable)
  end
  return json
end

function SceneTreeFileMgr:UnSerializeJsonToTable(json)
  local luaTable = {}
  if m_UseCjson then
    luaTable = cjson.decode(json)
  else
    luaTable = json2table(json)
  end
  return luaTable
end

function SceneTreeFileMgr:UnSerializeFileToTable(resId, type)
  local json = self:ReadFile(resId, type)
  if not json or json == "" then
    return nil
  end
  local luaTable = self:UnSerializeJsonToTable(json)
  return luaTable
end

function SceneTreeFileMgr:GetResListByType(assetType)
  local mapResource = UGCGetInst("UGCMapResourceMgr"):GetCurMap()
  if mapResource then
    local data = mapResource:GetInfosByAssetType(assetType)
    return data
  else
    return {}
  end
end
