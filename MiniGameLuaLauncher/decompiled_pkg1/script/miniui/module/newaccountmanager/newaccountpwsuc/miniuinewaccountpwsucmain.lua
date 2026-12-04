local MiniUINewAccountPWSucMain = Class("MiniUINewAccountPWSucMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUINewAccountPWSucMain")

function MiniUINewAccountPWSucMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUINewAccountPWSucModel:new()
  self.view = ClassList.MiniUINewAccountPWSucView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
end

function MiniUINewAccountPWSucMain:init(param)
  if not self.rootNode then
    return
  end
  param = param or {}
  if not param.type then
    param.type = NewAccountHelper.PASSWORD_TAG_NUMBER
  end
  if not param.infos then
    param.infos = {}
  end
  self.model:init(param, self.define)
  self.view:init(self.model:getIncomingParam())
  self:registerEventCallbacks()
end

function MiniUINewAccountPWSucMain:Refresh(param)
end

function MiniUINewAccountPWSucMain:onShow()
  self:setOperateUI(true)
  self:reportPWSucStandData("-", "view")
end

function MiniUINewAccountPWSucMain:onHide()
  self:setOperateUI(false)
end

function MiniUINewAccountPWSucMain:onRemove()
  self:setOperateUI(false)
  NewAccountHelper:RemoveAllViewEventListener(self.className)
end

function MiniUINewAccountPWSucMain:registerEventCallbacks()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
  NewAccountHelper:addViewEventListener(self.className, self.view.closeBtn, UIEventType_Click, function(obj, context)
    self:onClickButtonClose()
    self:reportPWSucStandData("Close", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_save_album, UIEventType_Click, function(obj, context)
    self:onClickButtonSave()
    self:reportPWSucStandData("SavePwdToPic", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_set_question, UIEventType_Click, function(obj, context)
    self:onClickButtonSetQuestion()
    self:reportPWSucStandData("SetPwd2", "click")
  end)
end

function MiniUINewAccountPWSucMain:onClickButtonSave()
  local infos = self.model:getIncomingParam().infos or {}
  local tag = self.model:getPasswordType()
  NewAccountHelper:SaveAccountAlbum({
    type = tag,
    uin = infos.uin or "",
    nickName = infos.nickName or "",
    Password = infos.password or "",
    Question1 = GetS(infos.key or 0),
    Answer1 = infos.value or ""
  })
  self.view:setSaveBtEnable(false)
end

function MiniUINewAccountPWSucMain:onClickButtonSetQuestion()
  local incomingData = self.model:getIncomingParam()
  local result = self.model:getIncomingParam().result or {}
  local infos = self.model:getIncomingParam().infos or {}
  NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_SET_PASSWORD, {
    type = NewAccountHelper.PASSWORD_TAG_QUESTION,
    feature = incomingData.prefeature,
    uin = infos.uin or AccountManager:getUin(),
    result = result
  })
  NewAccountHelper:RemoveDlgOrder(self.className)
end

function MiniUINewAccountPWSucMain:onClickButtonClose()
  NewAccountHelper:SetDlgCloseLock(false)
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgToRoot()
end

function MiniUINewAccountPWSucMain:reportPWSucStandData(oID, evCode)
  local curType = self.model:getPasswordType()
  local cID = "PASSWORD_SUCESS_1"
  if curType == NewAccountHelper.PASSWORD_TAG_QUESTION then
    cID = "PASSWORD_SUCESS_2"
  end
  local feature = self.model:getIncomingParam().prefeature
  local standBy1 = 1
  if feature == NewAccountHelper.PASSWORD_RESET then
    standBy1 = 2
  elseif feature == NewAccountHelper.PASSWORD_MODIFY then
    standBy1 = 3
  end
  NewAccountHelper:ReportNewAccountStandData(cID, oID, evCode, {standby1 = standBy1})
end
