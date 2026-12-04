local NSearchPlatformModel = Class("NSearchPlatformModel", ClassList.UIBaseModel)

function NSearchPlatformModel:Create(param)
  return ClassList.NSearchPlatformModel.new(param)
end

function NSearchPlatformModel:SetAndGetCtor(name, attri, defaultValue)
  if name and attri then
    local getterName = "Get" .. name
    local setterName = "Set" .. name
    if nil == self[getterName] and nil == self[setterName] then
      self[attri] = defaultValue
      self[getterName] = function(self)
        return self[attri] or defaultValue
      end
      self[setterName] = function(self, arg)
        self[attri] = arg
      end
    end
  end
end

function NSearchPlatformModel:Init()
  self.CONST_DEFINE = {}
  self.CONST_DEFINE.RECORD_MAX_COUNT = 20
  self:SetAndGetCtor("CurShowHotWordCount", "m_curShowHotWordCount", 0)
  self:SetAndGetCtor("Entrance", "m_entrance", "")
  self:SetAndGetCtor("SessionId", "m_sessionId", "")
  self:SetAndGetCtor("DevLang", "m_devLang", "")
  self:SetAndGetCtor("GameLang", "m_gameLang", "")
  self.m_searchRecordInfo = {}
  self:LoadCfg()
  self:ResetSearchCache()
end

function NSearchPlatformModel:LoadCfg()
  self.m_searchRecordInfo = getkv("NSearchPlat_records") or {}
  if 0 == #self.m_searchRecordInfo then
    for index = #mapservice.searchRecordMap, 1, -1 do
      self:AddRecord(mapservice.searchRecordMap[index][1])
    end
  end
end

function NSearchPlatformModel:Reset()
  self:SetCurShowHotWordCount(0)
  self:LoadCfg()
  self.data.m_curSearchCache = {
    searchKey = "",
    cacheKey = "",
    players = {},
    roomlist = {},
    maps = {}
  }
end

function NSearchPlatformModel:AddRecord(word, categoryType)
  if type(word) == "string" and "" ~= word then
    categoryType = categoryType or 1
    local record = {word = word, categoryType = categoryType}
    local ignor = false
    for i, v in ipairs(self.m_searchRecordInfo) do
      if v.word == record.word and v.categoryType == record.categoryType then
        if i ~= 1 then
          table.remove(self.m_searchRecordInfo, i)
          break
        end
        ignor = true
        break
      end
    end
    if not ignor then
      local num = #self.m_searchRecordInfo
      if num >= self.CONST_DEFINE.RECORD_MAX_COUNT then
        table.remove(self.m_searchRecordInfo, num)
      end
      table.insert(self.m_searchRecordInfo, 1, record)
      setkv("NSearchPlat_records", self.m_searchRecordInfo)
    end
  end
end

function NSearchPlatformModel:ClearRecords()
  self.m_searchRecordInfo = {}
  mapservice.searchRecordMap = {}
  setkv("works_search", mapservice.searchRecordMap)
  setkv("NSearchPlat_records", self.m_searchRecordInfo)
end

function NSearchPlatformModel:GetRecords()
  return self.m_searchRecordInfo or {}
end

function NSearchPlatformModel:SetCurSearchKey(searchKey)
  self.data.m_curSearchCache.searchKey = searchKey
end

function NSearchPlatformModel:GetCurSearchKey()
  return self.data.m_curSearchCache.searchKey
end

function NSearchPlatformModel:UpdateSearchCache(categoryType, subType, searchKey, datas, searchOpType)
  if searchKey == self.data.m_curSearchCache.searchKey then
    if "table" == type(datas.roomlist) then
      local tmp = {}
      for index, value in ipairs(datas.roomlist) do
        if value.owneruin then
          if value.connect_mode == 0 then
            table.insert(tmp, value)
          end
        elseif value._k_ then
          local lefttime = 1
          if "number" == type(value.expire_time) then
            lefttime = value.expire_time - getServerTime()
          end
          if value.stat ~= 0 and value.maintain ~= 1 and 0 < lefttime then
            table.insert(tmp, value)
          end
        end
      end
      datas.roomlist = tmp
    end
    if self.data.m_curSearchCache.cacheKey ~= searchKey then
      self.data.m_curSearchCache.players = datas.players or {}
      self.data.m_curSearchCache.roomlist = datas.roomlist or {}
      self.data.m_curSearchCache.maps = datas.maps or {}
      self.data.m_curSearchCache.cacheKey = searchKey
      self.data.m_curSearchCache.searchOpType = searchOpType
    else
      self.data.m_curSearchCache.players = datas.players or self.data.m_curSearchCache.players
      self.data.m_curSearchCache.roomlist = datas.roomlist or self.data.m_curSearchCache.roomlist
      self.data.m_curSearchCache.maps = datas.maps or self.data.m_curSearchCache.maps
      self.data.m_curSearchCache.searchOpType = searchOpType
    end
    return true
  end
  return false
end

function NSearchPlatformModel:GetSearchCache(categoryType, subType, searchKey)
  if searchKey == nil or searchKey == self.data.m_curSearchCache.cacheKey then
    return self.data.m_curSearchCache
  else
    return {}
  end
end

function NSearchPlatformModel:ResetSearchCache()
  print("[\230\144\156\231\180\162\232\129\148\230\156\186\229\164\167\229\142\133\229\156\176\229\155\190]\230\184\133\231\144\134\230\156\172\229\156\176\230\144\156\231\180\162\231\188\147\229\173\152")
  self.data.m_curSearchCache = {
    searchKey = "",
    cacheKey = "",
    players = {},
    roomlist = {},
    maps = {}
  }
end
