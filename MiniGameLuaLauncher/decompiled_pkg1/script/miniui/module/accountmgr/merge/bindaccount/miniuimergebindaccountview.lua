local MiniUIMergeBindAccountView = Class("MiniUIMergeBindAccountView")

function MiniUIMergeBindAccountView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.text_email = self.rootNode:getChildByPath("n32")
  self.text_mobile = self.rootNode:getChildByPath("n52")
  self.text_facebook = self.rootNode:getChildByPath("n42")
  self.text_google = self.rootNode:getChildByPath("n72")
  self.btn_close = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_back = self.rootNode:getChildByPath("frame.btn_return")
  self.btn_safe = self.rootNode:getChildByPath("n56")
  self.btn_bind_email = self.rootNode:getChildByPath("n34")
  self.btn_bind_mobile = self.rootNode:getChildByPath("n54")
  self.btn_bind_facebook = self.rootNode:getChildByPath("n44")
  self.btn_bind_google = self.rootNode:getChildByPath("n74")
  self:registerEventCallbacks()
end

function MiniUIMergeBindAccountView:init(param)
  self:displayBinding(self.owner.model:getAccountBindingDict())
end

function MiniUIMergeBindAccountView:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_close, UIEventType_Click, function(obj, context)
    self.owner:onClosePanel()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_back, UIEventType_Click, function(obj, context)
    self.owner:onClosePanel()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_bind_email, UIEventType_Click, function(obj, context)
    self.owner:onEmailBinding()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_bind_mobile, UIEventType_Click, function(obj, context)
    self.owner:onMobileBinding()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_bind_facebook, UIEventType_Click, function(obj, context)
    self.owner:onThirdAppBinding(EBindAccountType.FaceBook)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_bind_google, UIEventType_Click, function(obj, context)
    self.owner:onThirdAppBinding(EBindAccountType.Google)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_safe, UIEventType_Click, function(obj, context)
    local isSelct = self.btn_safe:isSelected()
    self.owner:setSafeEmailAth(isSelct)
  end)
end

function MiniUIMergeBindAccountView:displayBinding(account_bingdings)
  self:displayBindingByType(account_bingdings, EBindAccountType.Email, self.text_email, self.btn_bind_email)
  self:displayBindingByType(account_bingdings, EBindAccountType.Mobile, self.text_mobile, self.btn_bind_mobile)
  self:displayBindingByType(account_bingdings, EBindAccountType.FaceBook, self.text_facebook, self.btn_bind_facebook)
  self:displayBindingByType(account_bingdings, EBindAccountType.Google, self.text_google, self.btn_bind_google)
end

function MiniUIMergeBindAccountView:displayBindingByType(account_bingdings, type, text_ui, btn_ui)
  local info
  if account_bingdings then
    info = account_bingdings[type]
  end
  if info and info.isBind then
    local detail_info = info.detail
    if type == EBindAccountType.Mobile then
      local code_mobile = string.split(info.detail, "#")
      if #code_mobile == 2 then
        detail_info = "(+" + code_mobile[1] + ")  " + code_mobile[2]
      end
    end
    text_ui:setText(detail_info)
    local texture = btn_ui:getChild("n0")
    texture:setURL("ui://c_login/btn_login_orange")
    local title = btn_ui:getChild("title")
    title:setText(GetS(50598))
  else
    text_ui:setText(GetS(3434))
    local texture = btn_ui:getChild("n0")
    texture:setURL("ui://c_login/btn_login_orange")
    local title = btn_ui:getChild("title")
    title:setText(GetS(3423))
  end
end

function MiniUIMergeBindAccountView:clearData()
  self:displayBinding(nil)
end

function MiniUIMergeBindAccountView:updateDisplay(ui_info)
  if not ui_info then
    return
  end
  if ui_info.safe_email_ath_info then
    if ui_info.safe_email_ath_info.enable then
      self.btn_safe:setVisible(true)
      if ui_info.safe_email_ath_info.select then
        self.btn_safe:setSelected(true)
      else
        self.btn_safe:setSelected(false)
      end
    else
      self.btn_safe:setVisible(false)
    end
  end
end
