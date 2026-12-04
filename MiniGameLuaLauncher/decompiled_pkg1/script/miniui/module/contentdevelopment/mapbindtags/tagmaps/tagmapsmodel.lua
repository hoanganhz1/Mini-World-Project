local TagMapsModel = Class("TagMapsModel", ClassList.UIBaseModel)

function TagMapsModel:Create(param)
  return ClassList.TagMapsModel.new(param)
end

function TagMapsModel:Init(param)
  self.super:Init(param)
  self.tag = {}
  self.exInfo = {}
  self.tagList = {}
  self:ClearCache()
end

function TagMapsModel:Refresh()
  local param = self:GetIncomingParam()
  self.tag = param.tag
  self.exInfo = param.exInfo or {}
  self:ClearCache()
end

function TagMapsModel:ClearCache()
  self.page = 0
  self.maps = {}
  self.mapIds = {}
  self.isCollectTag = 0
  self.relevanceTags = {}
end

function TagMapsModel:SetCurTagInfo(data, isjump)
  if isjump then
    table.insert(self.tagList, self.tag)
  end
  self.tag = data
  self:ClearCache()
end

function TagMapsModel:GetLastTag()
  if #self.tagList > 0 then
    return self.tagList[#self.tagList]
  else
    return nil
  end
end

function TagMapsModel:RemoveLastTag()
  table.remove(self.tagList)
end

function TagMapsModel:SetIsCollectTag(b)
  self.isCollectTag = b
end

function TagMapsModel:GetIsCollectTag()
  return self.isCollectTag
end

function TagMapsModel:GetOrder()
  if self.mapDataType == 0 then
    return 1
  else
    return 2
  end
end

function TagMapsModel:SynReqMapsInfo(clean)
  if self:GetTagId() then
    if clean then
      self:ClearCache()
    end
    self:_SyncReqMap()
  end
end

function TagMapsModel:_SyncReqMap()
  local order = self:GetOrder()
  local page = self.page
  local reqRet = GetInst("MapBindTagsInterface"):SyncReqTagMaps(self:GetTagId(), order, page, 20)
  reqRet = reqRet.data or {}
  reqRet = reqRet.rank or {}
  if order ~= self:GetOrder() or page ~= self.page then
    return
  end
  local owids = {}
  for index, value in ipairs(reqRet) do
    if not self.mapIds[value] then
      table.insert(owids, value)
    end
  end
  if 0 < #owids then
    CheckSupportAllCloud_SyncReqWeakCheck(owids, 4, true)
  end
  if 0 < #owids then
    GetInst("NSearchPlatformService"):SyncReqMapInfo(owids, nil, true, true)
  end
  if order ~= self:GetOrder() or page ~= self.page then
    return
  end
  for index, owid in ipairs(owids) do
    owid = tonumber(owid)
    if owid and mapservice.mapInfoCache[owid] and not self.mapIds[owid] then
      self.mapIds[owid] = 1
      table.insert(self.maps, mapservice.mapInfoCache[owid])
    end
  end
  if 0 < #reqRet then
    self.page = self.page + 1
  end
end

function TagMapsModel:RespGetTagMapList()
end

function TagMapsModel:GetMaps()
  return self.maps
end

function TagMapsModel:GetTagInfo()
  return self.tag
end

function TagMapsModel:GetTagId()
  return self.tag.id
end

function TagMapsModel:GetCloseBack()
  local cb = self.exInfo.closeCb
  if "function" ~= type(cb) then
    function cb()
    end
  end
  return cb
end

function TagMapsModel:SetMapDataType(value)
  local old = self.mapDataType
  self.mapDataType = value
  return self.mapDataType, self.mapDataType ~= old
end

function TagMapsModel:GetMapDataType()
  return self.mapDataType or 0
end

function TagMapsModel:SetRelationTagInfo(data)
  self.relevanceTags = {}
  for i, v in ipairs(data) do
    table.insert(self.relevanceTags, v)
  end
end

function TagMapsModel:GetRelationTagCount()
  return #self.relevanceTags
end

function TagMapsModel:GetRelationTagInfoByIndex(idx)
  return self.relevanceTags[idx] or {}
end
