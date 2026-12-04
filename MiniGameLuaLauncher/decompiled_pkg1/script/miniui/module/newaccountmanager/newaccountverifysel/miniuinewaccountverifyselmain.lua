local MiniUINewAccountVerifySelMain = Class("MiniUINewAccountVerifySelMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUINewAccountVerifySelMain")

function MiniUINewAccountVerifySelMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUINewAccountVerifySelModel:new()
  self.view = ClassList.MiniUINewAccountVerifySelView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
end

function MiniUINewAccountVerifySelMain:init(param)
  if not self.rootNode then
    return
  end
  self.define = {}
  self.model:init(param or {}, self.define)
  self.view:init(self.model:getIncomingParam())
  self:registerEventCallbacks()
end

function MiniUINewAccountVerifySelMain:Refresh(param)
end

function MiniUINewAccountVerifySelMain:onShow()
  self:setOperateUI(true)
  NewAccountHelper:ReportNewAccountStandData("SECURITY_VERIFY", "-", "view")
end

function MiniUINewAccountVerifySelMain:onHide()
  self:setOperateUI(false)
end

function MiniUINewAccountVerifySelMain:onRemove()
  self:setOperateUI(false)
  NewAccountHelper:RemoveAllViewEventListener(self.className)
end

function MiniUINewAccountVerifySelMain:registerEventCallbacks()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
  NewAccountHelper:addViewEventListener(self.className, self.view.closeBtn, UIEventType_Click, function(obj, context)
    self:onClickButtonClose()
    NewAccountHelper:ReportNewAccountStandData("SECURITY_VERIFY", "Close", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.btn_return, UIEventType_Click, function(obj, context)
    self:onClickButtonReturn()
    NewAccountHelper:ReportNewAccountStandData("SECURITY_VERIFY", "Return", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_phone_verify, UIEventType_Click, function(obj, context)
    NewAccountHelper:ReportNewAccountStandData("SECURITY_VERIFY", "PhoneVerify", "click")
    NewAccountHelper:PushDlgOrder(self.className, {})
    NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_VERIFY, {
      type = NewAccountHelper.ACCOUNT_TAG_PHONE,
      feature = NewAccountHelper.FEATURE_NORMAL,
      subFeature = NewAccountHelper.FEATURE_SUB_PASSWORD,
      bSwitch = true,
      next = {
        event = NewAccountManager.DLG_ACCOUNT_SET_PASSWORD,
        bNeedPush = true,
        params = {
          type = NewAccountHelper.PASSWORD_TAG_NUMBER,
          feature = NewAccountHelper.PASSWORD_MODIFY,
          uin = AccountManager:getUin()
        }
      },
      cancle = {},
      back = {}
    })
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_mail_verify, UIEventType_Click, function(obj, context)
    NewAccountHelper:ReportNewAccountStandData("SECURITY_VERIFY", "EmailVerify", "click")
    NewAccountHelper:PushDlgOrder(self.className, {})
    NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_VERIFY, {
      type = NewAccountHelper.ACCOUNT_TAG_EMAIL,
      feature = NewAccountHelper.FEATURE_NORMAL,
      subFeature = NewAccountHelper.FEATURE_SUB_PASSWORD,
      bSwitch = true,
      next = {
        event = NewAccountManager.DLG_ACCOUNT_SET_PASSWORD,
        bNeedPush = true,
        params = {
          type = NewAccountHelper.PASSWORD_TAG_NUMBER,
          feature = NewAccountHelper.PASSWORD_MODIFY,
          uin = AccountManager:getUin()
        }
      },
      cancle = {},
      back = {}
    })
  end)
end

function MiniUINewAccountVerifySelMain:onClickButtonClose(obj, context)
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgToRoot()
end

function MiniUINewAccountVerifySelMain:onClickButtonReturn(obj, context)
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgOrder()
end
