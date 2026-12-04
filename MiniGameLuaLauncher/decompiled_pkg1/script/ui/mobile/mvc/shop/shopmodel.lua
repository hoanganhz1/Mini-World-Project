local ShopModel = Class("ShopModel", ClassList.UIBaseModel)

function ShopModel:Create(param)
  return ClassList.ShopModel.new(param)
end

function ShopModel:Init()
  self.data.tabOpenList = {}
  self.data.curTabType = self.define.tabType.none
  self.data.uiTypeEmun = {xml = 1, fgui = 2}
end

function ShopModel:GetUiTypeEmun()
  return self.data.uiTypeEmun
end

function ShopModel:AddTabToOpenList(tabType, isFgui)
  if not tabType then
    return
  end
  self.data.tabOpenList[tabType] = isFgui and self.data.uiTypeEmun.fgui or self.data.uiTypeEmun.xml
end

function ShopModel:DeleteTabFromOpenList(tabType)
  self.data.tabOpenList[tabType] = nil
end

function ShopModel:GetTabOpenList()
  return self.data.tabOpenList
end

function ShopModel:ClearTabOpenList()
  self.data.tabOpenList = {}
end

function ShopModel:GetCurTabType()
  return self.data.curTabType
end

function ShopModel:SetCurTabType(tabType)
  self.data.curTabType = tabType
end

function ShopModel:GetCommendAutoPlayUploadInfo()
  return self.data.otherInfo or {}
end

function ShopModel:SetCommendAutoPlayUploadInfo(param)
  self.data.otherInfo = param or {}
end

function ShopModel:GetMiniPoint()
  if AccountManager.getAccountData then
    local accData = AccountManager:getAccountData()
    if accData and accData.getADPoint then
      local miniPoint = accData:getADPoint()
      if miniPoint and 0 < miniPoint then
        return miniPoint
      end
    end
  end
  return 0
end

return ShopModel
