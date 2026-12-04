local RewardListItem = {}
local mnw = _G.mnw_my_global
local AdvertLotteryCfg = _G.ShopAdvertLotteryCfg
local UiNameList = {
  Desc = "Desc",
  Icon = "Icon",
  QualityDesc = "QualityDesc",
  QualityBkg = "QualityBkg",
  QualityBkg2 = "QualityBkg2"
}

function RewardListItem:constructor(ui)
  self.m_data = {}
  self:baseConstructor(ui)
  self:__initUI()
end

function RewardListItem:refreshByData(itemData, luaIdx)
  local uiRoot = self:uiRoot()
  if self:isInvalid(uiRoot) then
    return
  end
  if not itemData then
    return
  end
  self.m_data = itemData
  self.m_data.luaIdx = luaIdx
  local itemDef = itemData and itemData.itemDef
  uiRoot:Show()
  local desc = itemDef and itemDef.Name or ""
  if itemData.num > 1 then
    desc = desc .. "*" .. itemData.num
  end
  self:getUiByName(UiNameList.Desc):SetText(desc)
  SetItemIcon(self:getUiByName(UiNameList.Icon), itemData.itemId)
  local qualityValue = itemData.level or 3
  local showQuality = qualityValue <= 2
  local descCfg = AdvertLotteryCfg.QualityCfg[qualityValue]
  if descCfg and showQuality then
    self:getUiByName(UiNameList.QualityDesc):SetText(descCfg.name)
    self:getUiByName(UiNameList.QualityBkg2):SetTexUV(descCfg.uvName)
  end
  self:setUiVisible(self:getUiByName(UiNameList.QualityDesc), showQuality)
  self:setUiVisible(self:getUiByName(UiNameList.QualityBkg2), showQuality)
end

function RewardListItem:getData()
  return self.m_data or {}
end

function RewardListItem:__initUI()
  self.allUi, self.allUiName = self:cacheAllUi(UiNameList, self:uiRoot():GetName())
  self:getUiByName(UiNameList.QualityBkg2):setUvType(4)
  self:getUiByName(UiNameList.Desc):SetAutoWrap(true)
end

class.define("RewardListItem", RewardListItem, mnw.UiBase)
return RewardListItem
