local ResourceShopSearchModel = Class("ResourceShopSearchModel", ClassList.UIBaseModel)

function ResourceShopSearchModel:Create(param)
  return ClassList.ResourceShopSearchModel.new(param)
end

function ResourceShopSearchModel:Init()
  self.data.profileList = {}
  self.data.searchGoodsIDResult = {}
  self.data.curOpenedDetailIndex = 1
  self.data.curAuthorGoodsIDList = {}
  self.data.modsIDList = {}
  self.data.pluginIDList = {}
end

function ResourceShopSearchModel:SetSearchResult(nType, resultList)
  if nType == self.define.SearchType.author then
    self.data.profileList = resultList
  elseif nType == self.define.SearchType.goodsId then
    self.data.searchGoodsIDResult = resultList
  end
end

function ResourceShopSearchModel:GetProfileByUin(uin)
  if self.data.profileList then
    for i = 1, #self.data.profileList do
      if self.data.profileList[i].uin == uin then
        return self.data.profile[i]
      end
    end
  end
  return nil
end

function ResourceShopSearchModel:GetProfileByIndex(index)
  return self.data.profileList[index]
end

function ResourceShopSearchModel:SetCurAuthorGoodsIDList(valid_goodsIDList)
  self.data.curAuthorGoodsIDList = valid_goodsIDList
end

function ResourceShopSearchModel:SetCurOpenedDetailIndex(index)
  self.data.curOpenedDetailIndex = index
end

function ResourceShopSearchModel:GetCurOpendDetailProfile()
  local profile = self:GetProfileByIndex(self.data.curOpenedDetailIndex)
  return profile
end

function ResourceShopSearchModel:GetCurSearchGoodsIDResult()
  return self.data.searchGoodsIDResult
end

function ResourceShopSearchModel:GetCurAuthorGoodsIDList()
  return self.data.curAuthorGoodsIDList
end

function ResourceShopSearchModel:GetGoodsIDByIndex(nPageType, index)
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

function ResourceShopSearchModel:GetIndexByGoodsID(nPageType, goodsId, goodsType)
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

function ResourceShopSearchModel:DeleteGoodsById(goodsId)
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

function ResourceShopSearchModel:SetCurAuthorGoodsListByType(modsIDList, pluginIDList)
  self.data.modsIDList = modsIDList
  self.data.pluginIDList = pluginIDList
end

function ResourceShopSearchModel:SetWorkSpaceInfos(infos)
  self.data.WorkSpaceInfo = infos
end

function ResourceShopSearchModel:GetWorkSpaceInfos()
  return self.data.WorkSpaceInfo
end
