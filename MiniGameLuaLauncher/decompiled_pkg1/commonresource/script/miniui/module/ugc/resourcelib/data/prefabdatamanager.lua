local PrefabDataManager = Class("PrefabDataManager")
local instance

function PrefabDataManager:GetInst()
  if instance == nil then
    instance = ClassList.PrefabDataManager.instance()
  end
  return instance
end

local official_souceid = 20
local custom_souceid = 21

function PrefabDataManager:Init()
  self._official_data = nil
end

function PrefabDataManager:LoadData()
  self:LoadOfficialPrefabData()
end

function PrefabDataManager:ClearData()
  self:Init()
end

function PrefabDataManager:GetData()
end

function PrefabDataManager:LoadOfficialPrefabData()
  local csvConfig = GetInst("CsvConfig")
  local lineSize = csvConfig:GetLineNum("ResPrefab")
  local sortTable = {}
  local row
  for i = 1, lineSize do
    row = csvConfig:GetOneLineValues("ResPrefab", i)
    if row then
      local data = {}
      data.page = 1
      data.firstClassify = SceneEditorResourceDef.firstClassType.object
      data.firstClassifyString = GetS(16176)
      data.secondClassify = row.Type
      data.resourceType = row.Type or 0
      data.ID = row.ID or 0
      data.Name = row.Name
      data.resourceDesc = row.Note
      data.resourceIcon = row.Icon
      data.resourceStatus = 0
      data.resourceAuthor = 0
      data.size = 0
      data.sourceId = 1
      data.colorId = 1
      data.fileType = 0
      data.fileName = ""
      data.isBan = false
      data.needUnlock = false
      data.involvedID = 0
      data.chipNum = 0
      data.resType = 0
      data.ResType = row.Type == 111 and 0 or row.Type
      data.resId = "0"
      data.needDownload = false
      data.isNew = false
      data.EXSortId = row.SortId or 0
      data.copyID = 0
      table.insert(sortTable, data)
    end
  end
  table.sort(sortTable, function(a, b)
    return a.EXSortId > b.EXSortId
  end)
  for index, value in ipairs(sortTable) do
    GetInst("ResourceLibDataManager"):AddData("PrefabDataManager", index, value, 1, official_souceid)
  end
  self._official_data = sortTable
end
