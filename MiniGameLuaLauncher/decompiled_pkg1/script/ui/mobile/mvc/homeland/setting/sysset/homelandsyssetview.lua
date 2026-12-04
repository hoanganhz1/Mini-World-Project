local HomeLandSysSetView = Class("HomeLandSysSetView", ClassList.UIBaseView)
local Cfg = _G.HomeLandSysSetConfig
local mnw = _G.mnw_my_global
local ClsName = Cfg.ClsName
local CeterStr = "Center"
local PanelStr = "Panel"
local UiNameList = {
  SysSet = ClsName,
  TemplateNavTabBtn = "HomeLandSysSetLeftTabTemplate",
  TitleName = ClsName .. "CenterTitleName",
  TabList = ClsName .. "TabList",
  TabListPanel = ClsName .. "TabListPanel",
  AllCanEnterBtn = ClsName .. CeterStr .. PanelStr .. "AllCanEnterBtn",
  FriendCanEnterBtn = ClsName .. CeterStr .. PanelStr .. "FriendCanEnterBtn",
  CustomBtn = ClsName .. CeterStr .. PanelStr .. "CustomBtn",
  PwdView = ClsName .. CeterStr .. PanelStr .. "Pwd",
  PwdText6 = ClsName .. CeterStr .. PanelStr .. "Txt6",
  PwdText7 = ClsName .. CeterStr .. PanelStr .. "Txt7",
  EyeBtn = ClsName .. CeterStr .. PanelStr .. "PwdEyeBtn",
  Edit = ClsName .. CeterStr .. PanelStr .. "PwdEdit",
  Relative = {NavItem = "NavItem"}
}

function HomeLandSysSetView:Create(param)
  return mnw.interface:inherit({
    ClassList.HomeLandSysSetView.new(param)
  })
end

function HomeLandSysSetView:Init()
end

function HomeLandSysSetView:Start()
  self:my_print("HomeLandSysSetView:Start..")
  self:__viewInit()
end

function HomeLandSysSetView:DoReset()
end

function HomeLandSysSetView:ChangeTab(idx)
  self.curTabIdx = idx
  for key, navItem in pairs(self.allUi.navItemList) do
    navItem:setItemHighlight(self.curTabIdx == navItem:uiRoot():GetClientID())
  end
end

function HomeLandSysSetView:RefreshRightPanel(navId, data)
  self:my_print("HomeLandSysSetView:RefreshRightPanel", navId, data)
  data = data or {}
  local permissionId = data.curOnlinePermission or Cfg.OnlinePermission.Custom
  local isHide = data.isHidePwd == true
  local pwdStr = data.pwdStr or ""
  local isHidePwdPanel = data.isHidePwdPanel == true
  self:RefreshPermissionBtn(permissionId)
  self:RefreshPermissionPwdView(isHide, pwdStr, isHidePwdPanel)
end

function HomeLandSysSetView:RefreshPermissionBtn(permissionId)
  for pId, btnTable in pairs(self.permissionBtns) do
    self:setUiVisible(btnTable.tickImg, pId == permissionId)
  end
end

function HomeLandSysSetView:RefreshPermissionPwdView(isHide, pwdStr, isHidePwdPanel)
  self:setUiVisible(self:getUiByName(UiNameList.PwdView), not isHidePwdPanel)
  self:setUiVisible(self:getUiByName(UiNameList.PwdText6), not isHidePwdPanel)
  self:setUiVisible(self:getUiByName(UiNameList.PwdText7), not isHidePwdPanel)
  self:setUiVisible(self.permissionEyeImgs.ShowIcon, not isHide)
  self:setUiVisible(self.permissionEyeImgs.HideIcon, isHide)
  if type(pwdStr) == "string" then
    self:getUiByName(UiNameList.Edit):SetText(pwdStr)
  end
end

function HomeLandSysSetView:getCurEditText()
  return self:getUiByName(UiNameList.Edit):GetText()
end

function HomeLandSysSetView:DoUpdate()
  if not self:uiRoot() then
    return
  end
end

function HomeLandSysSetView:__viewInit()
  self.curTabIdx = Cfg.NavId.Permission
  self.allUi = mnw.interface:cacheAllUi(UiNameList)
  self:setUiRootName(Cfg.ClsName)
  self.permissionEyeImgs = {
    ShowIcon = getglobal(UiNameList.EyeBtn .. "ShowIcon"),
    HideIcon = getglobal(UiNameList.EyeBtn .. "HideIcon")
  }
  self:getUiByName(UiNameList.TitleName):SetText(GetS(41164))
  self:__initPermissionBtn()
  self:__initNavBarList()
  self.allUi[UiNameList.Edit]:setMaxChar(Cfg.EditPwdMaxChar)
end

function HomeLandSysSetView:__initPermissionBtn()
  self.permissionBtns = {
    [Cfg.OnlinePermission.AllCanEnter] = {
      btn = self:getUiByName(UiNameList.AllCanEnterBtn),
      tickImg = getglobal(UiNameList.AllCanEnterBtn .. "Tick")
    },
    [Cfg.OnlinePermission.FriendCanEnter] = {
      btn = self:getUiByName(UiNameList.FriendCanEnterBtn),
      tickImg = getglobal(UiNameList.FriendCanEnterBtn .. "Tick")
    },
    [Cfg.OnlinePermission.Custom] = {
      btn = self:getUiByName(UiNameList.CustomBtn),
      tickImg = getglobal(UiNameList.CustomBtn .. "Tick")
    }
  }
  for pId, btnTable in pairs(self.permissionBtns) do
    btnTable.btn:SetClientID(pId)
  end
end

function HomeLandSysSetView:__initNavBarList()
  self.allUi.navItemList = {}
  local y = Cfg.Layout.NavBar.StartPos.y
  for i = 1, #Cfg.Nav do
    local navItem = class.SysSetNavItem.new(Cfg.Nav[i])
    navItem:uiRoot():SetPoint("top", UiNameList.TabListPanel, "top", 0, y)
    y = y + navItem:uiHeight()
    self.allUi.navItemList[i] = navItem
  end
end
