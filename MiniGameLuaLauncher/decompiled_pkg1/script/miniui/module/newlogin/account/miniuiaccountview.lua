local MiniUIAccountView = Class("MiniUIAccountView", ClassList.UIBaseView)

function MiniUIAccountView:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIAccountView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.btn_close = self.root:getChildByPath("frame.n3")
  widgets.btn_setUname = self.root:getChild("n95")
  widgets.btn_safe = self.root:getChild("n99")
  widgets.btn_bindInfomation = self.root:getChild("n98")
  widgets.btn_switch = self.root:getChild("n94")
  widgets.btn_password = self.root:getChild("n91")
  widgets.txt_title = self.root:getChild("title1")
  widgets.txt_uinTips = self.root:getChild("n85")
  widgets.txt_uin = self.root:getChild("n102")
  widgets.txt_uname = self.root:getChild("n103")
  widgets.txt_unameTitle = self.root:getChild("n89")
end

function MiniUIAccountView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function MiniUIAccountView:OnShow()
end

function MiniUIAccountView:SetTitle(text)
  self.widgets.txt_title:setText(text)
end

function MiniUIAccountView:SetAccountID(text)
  self.widgets.txt_uin:setText(text)
end

function MiniUIAccountView:ShowAccountManageUIPlane(showType, isHasPassword)
  local t = GetInst("AccountSysConfig"):GetNewAccountSwtichStatus()
  if GetInst("AccountSysConfig"):GetNewAccountSwtichStatus() then
    self.widgets.btn_switch:setVisible(true)
    standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "SwitchAccount", "view")
  else
    self.widgets.btn_switch:setVisible(false)
  end
  local showAccountManage = showType == self.define.ShowType.MinilobbyAccountManage
  if showAccountManage then
    standReportEvent("9999", "MINI_HOMEPAGE_ACCMGMT_1", "Accountsafe", "view")
    if not self:isAccountDeleteOpen() then
      self.widgets.btn_safe:setVisible(false)
    else
      self.widgets.btn_safe:setVisible(true)
    end
    local isHasUserName = AccountManager:hasUserName() == 1
    if not isHasUserName then
      self.widgets.btn_setUname:setVisible(true)
    else
      self.widgets.btn_setUname:setVisible(false)
    end
  else
    self.widgets.btn_safe:setVisible(false)
    self.widgets.btn_setUname:setVisible(false)
  end
  if LoginManager:IsSupportMergeSDK() then
    self.widgets.btn_safe:setVisible(false)
    self.widgets.btn_setUname:setVisible(false)
  end
end

function MiniUIAccountView:isAccountDeleteOpen()
  if ns_version and ns_version.account_deleted then
    if ns_version.account_deleted.open == 0 then
      return false
    end
    if ns_version.account_deleted.open == 2 then
      return true
    end
    
    function checkVersion()
      local minV = ns_version.account_deleted.version_min
      local maxV = ns_version.account_deleted.version_max
      if not ns_version.account_deleted.version_min then
        minV = 0
      end
      if not ns_version.account_deleted.version_max then
        maxV = 999999999999
      end
      if GetClientInfo():GetClientVersion() >= GetClientInfo():clientVersionFromStr(ns_version.account_deleted.version_min) and GetClientInfo():GetClientVersion() <= GetClientInfo():clientVersionFromStr(ns_version.account_deleted.version_max) then
        return true
      end
    end
    
    function checkApiId()
      if not ns_version.account_deleted.apiids then
        return true
      end
      local tab = utils.split(ns_version.account_deleted.apiids, ",")
      for key, var in ipairs(tab) do
        if tonumber(var) == GetClientInfo():getApiId() then
          return true
        end
      end
      return false
    end
    
    function checkLang()
      if not ns_version.account_deleted.langs then
        return true
      end
      local tab = utils.split(ns_version.account_deleted.langs, ",")
      for key, var in ipairs(tab) do
        if tonumber(var) == get_game_lang() then
          return true
        end
      end
      return false
    end
    
    if checkVersion() and checkApiId() and checkLang() then
      return true
    end
    return false
  end
  return true
end
