local NavItem = {}
local mnw = _G.mnw_my_global
local Cfg = _G.HomeLandSysSetConfig
local UiNameList = {
  TemplateNavTabBtn = "HomeLandSysSetLeftTabTemplate",
  TabList = Cfg.ClsName .. "TabList",
  Name = "Name",
  Normal = "Normal",
  Selected = "Selected",
  Relative = {NavItem = "NavItem"}
}

function NavItem:constructor(uiData)
  uiData = uiData or {}
  self.uiData = uiData
  local itemName = UiNameList.TabList .. UiNameList.Relative.NavItem .. tostring(uiData.id)
  local ui = UIFrameMgr:CreateFrameByTemplate("Button", itemName, UiNameList.TemplateNavTabBtn, UiNameList.TabList)
  ui:SetClientID(uiData.id)
  self:baseConstructor(ui)
  self:__initUI()
  self:refreshByData(uiData)
end

function NavItem:refreshByData(uiData)
  if self:isInvalid(self:uiRoot()) then
    return
  end
  if not uiData then
    self:uiRoot():Hide()
    return
  end
  self:uiRoot():Show()
  self:getUiByName(UiNameList.Name):SetText(uiData.title)
  self:setUiHeight(self:uiHeight() + 10)
end

function NavItem:setItemHighlight(bHight)
  self:setUiVisible(self:getUiByName(UiNameList.Normal), not bHight)
  self:setUiVisible(self:getUiByName(UiNameList.Selected), bHight)
end

function NavItem:slidingPanelName()
  return Cfg.UiName.TabList .. "Panel"
end

function NavItem:__initUI()
  self.allUi, self.allUiName = self:cacheAllUi(UiNameList, self:uiRoot():GetName())
end

class.define("SysSetNavItem", NavItem, mnw.UiBase)
