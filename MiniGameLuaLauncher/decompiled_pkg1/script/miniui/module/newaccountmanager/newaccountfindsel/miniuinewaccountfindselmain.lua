local MiniUINewAccountFindSelMain = Class("MiniUINewAccountFindSelMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUINewAccountFindSelMain")

function MiniUINewAccountFindSelMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUINewAccountFindSelModel:new()
  self.view = ClassList.MiniUINewAccountFindSelView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
end

function MiniUINewAccountFindSelMain:init(param)
  if not self.rootNode then
    return
  end
  param = param or {}
  if not param.switchs then
    param.switchs = {}
  end
  self.define = {}
  self.model:init(param, self.define)
  self.view:init(self.model:getIncomingParam())
  self:registerEventCallbacks()
end

function MiniUINewAccountFindSelMain:Refresh(param)
end

function MiniUINewAccountFindSelMain:onShow()
  self:setOperateUI(true)
  NewAccountHelper:ReportNewAccountStandData("FIND", "-", "view")
end

function MiniUINewAccountFindSelMain:onHide()
  self:setOperateUI(false)
end

function MiniUINewAccountFindSelMain:onRemove()
  self:setOperateUI(false)
  NewAccountHelper:RemoveAllViewEventListener(self.className)
end

function MiniUINewAccountFindSelMain:registerEventCallbacks()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
  NewAccountHelper:addViewEventListener(self.className, self.view.closeBtn, UIEventType_Click, function(obj, context)
    self:onClickButtonClose()
    NewAccountHelper:ReportNewAccountStandData("FIND", "Close", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.btn_return, UIEventType_Click, function(obj, context)
    self:onClickButtonReturn()
    NewAccountHelper:ReportNewAccountStandData("FIND", "Return", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_phone_find, UIEventType_Click, function(obj, context)
    NewAccountHelper:ReportNewAccountStandData("FIND", "Phone", "click")
    NewAccountHelper:PushDlgOrder(self.className)
    NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_BF, {
      type = NewAccountHelper.ACCOUNT_TAG_PHONE,
      feature = NewAccountHelper.FEATURE_FIND,
      subFeature = NewAccountHelper.FEATURE_SUB_FIND,
      next = {
        event = NewAccountManager.DLG_ACCOUNT_SET_PASSWORD,
        bNeedPush = true,
        params = {
          type = NewAccountHelper.PASSWORD_TAG_NUMBER,
          feature = NewAccountHelper.PASSWORD_RESET
        }
      }
    })
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_mail_find, UIEventType_Click, function(obj, context)
    NewAccountHelper:ReportNewAccountStandData("FIND", "Email", "click")
    NewAccountHelper:PushDlgOrder(self.className)
    NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_BF, {
      type = NewAccountHelper.ACCOUNT_TAG_EMAIL,
      feature = NewAccountHelper.FEATURE_FIND,
      subFeature = NewAccountHelper.FEATURE_SUB_FIND,
      next = {
        event = NewAccountManager.DLG_ACCOUNT_SET_PASSWORD,
        bNeedPush = true,
        params = {
          type = NewAccountHelper.PASSWORD_TAG_NUMBER,
          feature = NewAccountHelper.PASSWORD_RESET
        }
      }
    })
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_mail_complaint, UIEventType_Click, function(obj, context)
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_RECOVER, {})
    NewAccountHelper:ReportNewAccountStandData("FIND", "AccountAppeal", "click")
  end)
end

function MiniUINewAccountFindSelMain:onClickButtonClose()
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgToRoot()
end

function MiniUINewAccountFindSelMain:onClickButtonReturn()
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgOrder()
end
