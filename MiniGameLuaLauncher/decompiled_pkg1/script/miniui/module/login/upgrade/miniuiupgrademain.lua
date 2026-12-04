local MiniUIUpgradeMain = Class("MiniUIUpgradeMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIUpgradeMain")

function MiniUIUpgradeMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIUpgradeModel:new()
  self.view = ClassList.MiniUIUpgradeView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
end

function MiniUIUpgradeMain:init(param)
  if not self.rootNode then
    return
  end
  self.define = {}
  self.define.UIName = {
    "pwd",
    "mobile",
    "wechat",
    "qq"
  }
  self.model:init(param)
  self.view:init()
  self:refresh()
end

function MiniUIUpgradeMain:onShow()
  self:setOperateUI(true)
end

function MiniUIUpgradeMain:onHide()
  self:setOperateUI(false)
end

function MiniUIUpgradeMain:onRemove()
  self:setOperateUI(false)
end

function MiniUIUpgradeMain:unRegister()
end

function MiniUIUpgradeMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("MiniUIUpgradeMain")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_bind_pwd, UIEventType_Click, function(obj, context)
    self:onSettingPwd()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_bind_mobile, UIEventType_Click, function(obj, context)
    self:onMobileBind()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_bind_wechat, UIEventType_Click, function(obj, context)
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_ACCOUNT_UPGRADE_BIND_QQ_WECHAT, {bindType = "wechat"})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_bind_qq, UIEventType_Click, function(obj, context)
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_ACCOUNT_UPGRADE_BIND_QQ_WECHAT, {bindType = "qq"})
  end)
end

function MiniUIUpgradeMain:refresh()
  local netState = GetClientInfo():getNetworkState()
  if netState == 0 then
    return
  end
  local bindCount = 4
  local bindState = {
    true,
    true,
    true,
    true
  }
  local UIName = self.define.UIName
  if IsOverseasVer() or isAbroadEvn() then
    bindState = {
      true,
      false,
      false,
      false
    }
  else
    if GetInst("AccountSysConfig"):GetCfgByKey("wxBindBtnCfg") then
      bindState[3] = true
      bindCount = bindCount + 1
    end
    if GetInst("AccountSysConfig"):GetCfgByKey("qqBindBtnCfg") then
      bindState[4] = true
      bindCount = bindCount + 1
    end
  end
  self.view:updateUI(bindCount, bindState, self.define)
end

function MiniUIUpgradeMain:onSettingPwd()
  local param = {}
  param.showType = "MinilobbySetting"
  param.lastView = LoginManager.EVENT_FLOATLOGIN_DLG_UPGRADE
  param.lastParam = self.model:getIncomingParam()
  LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_ACTIVATE, param)
  GetInst("MiniUIManager"):CloseUI("MiniUIUpgradeMain")
end

function MiniUIUpgradeMain:onMobileBind()
  local param = {}
  param.lastView = LoginManager.EVENT_FLOATLOGIN_DLG_UPGRADE
  param.lastParam = self.model:getIncomingParam()
  LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_MOBILEBIND, param)
  GetInst("MiniUIManager"):CloseUI("MiniUIUpgradeMain")
end
