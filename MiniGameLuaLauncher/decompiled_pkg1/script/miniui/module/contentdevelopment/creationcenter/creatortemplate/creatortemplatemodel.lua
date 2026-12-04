local CreatorTemplateModel = Class("CreatorTemplateModel", ClassList.UIBaseModel)

function CreatorTemplateModel:Create(param)
  return ClassList.CreatorTemplateModel.new(param)
end

function CreatorTemplateModel:Init(param)
  self.super:Init(param)
  self.data.curClickMapInfo = nil
end

function CreatorTemplateModel:SetCurClickMapInfo(mapInfo)
  if not mapInfo or not mapInfo.owid then
    self.data.curClickMapInfo = nil
    return
  end
  self.data.curClickMapInfo = mapInfo
end

function CreatorTemplateModel:GetCurClickMapInfo()
  return self.data.curClickMapInfo
end

function CreatorTemplateModel:GetGameTemplateCount()
  return #self.data.incomingParam
end

function CreatorTemplateModel:GetGameTemplateItemByIndex(index)
  if index < 0 or index >= #self.data.incomingParam then
    return nil
  end
  local luaIndex = index + 1
  return self.data.incomingParam[luaIndex]
end

function CreatorTemplateModel:GetGameTemplateItemByOwid(owid)
  if #self.data.incomingParam == 0 then
    return nil, nil
  end
  for index, value in ipairs(self.data.incomingParam) do
    if value.owid == owid then
      return value, index - 1
    end
  end
end

function CreatorTemplateModel:GetWorldDescById(owid)
  if not owid then
    return nil
  end
  if not WorldArchiveMgr or not WorldArchiveMgr.getDTWorldList then
    return nil
  end
  local WorldList = WorldArchiveMgr:getDTWorldList()
  if not WorldList or not WorldList.findWorldDesc then
    return nil
  end
  local worldDesc = WorldList:findWorldDesc(owid)
  return worldDesc
end
