local SearchPlatformModel = Class("SearchPlatformModel", ClassList.UIBaseModel)

function SearchPlatformModel:Create(param)
  return ClassList.SearchPlatformModel.new(param)
end

function SearchPlatformModel:Init(param)
  self.super:Init(param)
  self.CONST_DEFINE = {}
  self.CONST_DEFINE.RECORD_MAX_COUNT = 20
  self.m_searchRecordList = {}
  self:LoadCfg()
  self.data = {}
  self.data.m_curSearchCache = {
    searchKey = "",
    cacheKey = "",
    players = {},
    roomlist = {},
    wegames = {},
    models = {}
  }
end

function SearchPlatformModel:LoadCfg()
  self.m_searchRecordList = getkv("SearchPlatform_searchList") or {}
  if 0 == #self.m_searchRecordList then
    for index = #mapservice.searchRecordMap, 1, -1 do
      self:AddRecord(mapservice.searchRecordMap[index][1])
    end
  end
end

function SearchPlatformModel:ClearRecords()
  self.m_searchRecordList = {}
  mapservice.searchRecordMap = {}
  setkv("works_search", mapservice.searchRecordMap)
  setkv("SearchPlatform_searchList", self.m_searchRecordList)
end

function SearchPlatformModel:GetRecords()
  return self.m_searchRecordList or {}
end

function SearchPlatformModel:AddRecord(str)
  if type(str) == "string" and "" ~= str then
    local ignor = false
    for i, v in ipairs(self.m_searchRecordList) do
      if v == str then
        if i ~= 1 then
          table.remove(self.m_searchRecordList, i)
          break
        end
        ignor = true
        break
      end
    end
    if not ignor then
      local num = #self.m_searchRecordList
      if num >= self.CONST_DEFINE.RECORD_MAX_COUNT then
        table.remove(self.m_searchRecordList, num)
      end
      table.insert(self.m_searchRecordList, 1, str)
      setkv("SearchPlatform_searchList", self.m_searchRecordList)
    end
  end
end

function SearchPlatformModel:SetCurSearchKey(searchKey)
  self.data.m_curSearchCache.searchKey = searchKey
end

function SearchPlatformModel:GetCurSearchKey()
  return self.data.m_curSearchCache.searchKey
end
