local MiniUIConfirmMain = Class("MiniUIConfirmMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIConfirmMain")

function MiniUIConfirmMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIConfirmModel:new()
  self.view = ClassList.MiniUIConfirmView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
end

function MiniUIConfirmMain:init(param)
  if not self.rootNode then
    return
  end
  self.define = {}
  self.define.ShowType = {Security = "Security", BindRepet = "BindRepet"}
  self.model:init(param)
  self:updateUIType()
  self.enableEscapeClose = true
end

function MiniUIConfirmMain:onShow()
  self:setOperateUI(true)
  self:ReportConfirmStandData("-", "view")
  if self.model:getUIType() == self.define.ShowType.Security then
    self:ReportConfirmStandData("Accept", "view")
    self:ReportConfirmStandData("Cancel", "view")
  elseif self.model:getUIType() == self.define.ShowType.BindRepet then
  end
end

function MiniUIConfirmMain:onHide()
  self:setOperateUI(false)
end

function MiniUIConfirmMain:onRemove()
  self:setOperateUI(false)
end

function MiniUIConfirmMain:unRegister()
end

function MiniUIConfirmMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_o, UIEventType_Click, function(obj, context)
    self:onClickButtonO()
    if self.model:getUIType() == self.define.ShowType.Security then
      self:ReportConfirmStandData("Accept", "click")
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_w, UIEventType_Click, function(obj, context)
    self:onClickButtonW()
    if self.model:getUIType() == self.define.ShowType.Security then
      self:ReportConfirmStandData("Cancel", "click")
    end
  end)
end

function MiniUIConfirmMain:onClickButtonO(obj, context)
  local showType = self.model:getUIType()
  if showType == self.define.ShowType.Security then
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_UPGRADE)
  elseif showType == self.define.ShowType.BindRepet then
    local bindCtrl = GetInst("MiniUIManager"):GetUI("MiniUIMobileBindMain")
    local bindType = 3
    bindCtrl:setBindTypeView(bindType)
  end
  self:onClickButtonClose()
end

function MiniUIConfirmMain:onClickButtonW(obj, context)
  self:onClickButtonClose()
end

function MiniUIConfirmMain:onClickButtonClose(obj, context)
  GetInst("MiniUIManager"):CloseUI("MiniUIConfirmMain")
end

function MiniUIConfirmMain:updateUIType()
  local param = self.model:getIncomingParam()
  local showType = self.model:getUIType()
  if showType == self.define.ShowType.Security then
    self.view:updateSelectdIndex(0)
  elseif showType == self.define.ShowType.BindRepet then
    local mobile = param.mobile
    self.view:updateMobileDesc(mobile)
    self.view:updateSelectdIndex(1)
  end
end

function MiniUIConfirmMain:ReportConfirmStandData(oID, evCode)
  local cId = ""
  if self.model:getUIType() == self.define.ShowType.Security then
    cId = "ACCOUNT_SECURITY_GUID_1"
  elseif self.model:getUIType() == self.define.ShowType.BindRepet then
  end
  if cId ~= "" then
  end
end
