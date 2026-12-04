local MaterialLibSearchModel = Class("MaterialLibSearchModel", ClassList.UIBaseModel)

function MaterialLibSearchModel:Create(param)
  return ClassList.MaterialLibSearchModel.new(param)
end

function MaterialLibSearchModel:Init()
  self.data.profileList = {}
  self.data.searchGoodsIDResult = {}
  self.data.curOpenedDetailIndex = 1
  self.data.curAuthorGoodsIDList = {}
  self.data.modsIDList = {}
  self.data.pluginIDList = {}
end

function MaterialLibSearchModel:SetSearchResult(nType, resultList)
  if nType == self.define.SearchType.author then
    self.data.profileList = resultList
  elseif nType == self.define.SearchType.goodsId then
    self.data.searchGoodsIDResult = resultList
  end
end

function MaterialLibSearchModel:GetProfileByUin(uin)
  if self.data.profileList then
    for i = 1, #self.data.profileList do
      if self.data.profileList[i].uin == uin then
        return self.data.profile[i]
      end
    end
  end
  return nil
end

function MaterialLibSearchModel:GetProfileByIndex(index)
  return self.data.profileList[index]
end

function MaterialLibSearchModel:SetCurAuthorGoodsIDList(valid_goodsIDList)
  self.data.curAuthorGoodsIDList = valid_goodsIDList
end

function MaterialLibSearchModel:SetCurOpenedDetailIndex(index)
  self.data.curOpenedDetailIndex = index
end

function MaterialLibSearchModel:GetCurOpendDetailProfile()
  local profile = self:GetProfileByIndex(self.data.curOpenedDetailIndex)
  return profile
end

function MaterialLibSearchModel:GetCurSearchGoodsIDResult()
  return self.data.searchGoodsIDResult
end

function MaterialLibSearchModel:GetCurAuthorGoodsIDList()
  return self.data.curAuthorGoodsIDList
end

function MaterialLibSearchModel:GetGoodsIDByIndex(nPageType, index)
  local id = 0
  if nPageType == 1 then
    id = self.data.searchGoodsIDResult[index] or 0
  elseif nPageType == 2 then
    if index < 50 then
      id = self.data.modsIDList[index] or 0
    else
      id = self.data.pluginIDList[index - 50] or 0
    end
  end
  return id
end

function MaterialLibSearchModel:GetIndexByGoodsID(nPageType, goodsId, goodsType)
  local tempList = {}
  if nPageType == 1 then
    tempList = self.data.searchGoodsIDResult
  elseif goodsType and goodsType == 2 then
    tempList = self.data.pluginIDList
  else
    tempList = self.data.modsIDList
  end
  for i = 1, #tempList do
    if tempList[i] == goodsId then
      return i
    end
  end
  return 0
end

function MaterialLibSearchModel:DeleteGoodsById(goodsId)
  if goodsId then
    for i = 1, #self.data.searchGoodsIDResult do
      if self.data.searchGoodsIDResult[i] == goodsId then
        table.remove(self.data.searchGoodsIDResult, i)
      end
    end
    for i = 1, #self.data.curAuthorGoodsIDList do
      if self.data.curAuthorGoodsIDList[i] == goodsId then
        table.remove(self.data.curAuthorGoodsIDList, i)
      end
    end
  end
end

function MaterialLibSearchModel:SetCurAuthorGoodsListByType(modsIDList, pluginIDList)
  self.data.modsIDList = modsIDList
  self.data.pluginIDList = pluginIDList
end

function MaterialLibSearchModel:SetWorkSpaceInfos(infos)
  self.data.WorkSpaceInfo = infos
end

function MaterialLibSearchModel:GetWorkSpaceInfos()
  return self.data.WorkSpaceInfo
end
