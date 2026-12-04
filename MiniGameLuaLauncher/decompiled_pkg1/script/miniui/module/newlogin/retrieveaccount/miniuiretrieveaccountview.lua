local MiniUIRetrieveAccountView = Class("MiniUIRetrieveAccountView", ClassList.UIBaseView)

function MiniUIRetrieveAccountView:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIRetrieveAccountView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.btn_close = self.root:getChildByPath("frame.n3")
  widgets.btn_back = self.root:getChildByPath("frame.n4")
  widgets.text_title = self.root:getChild("title1")
  widgets.text_email = self.root:getChild("n120")
  widgets.editText_email = self.root:getChild("n119")
  widgets.editText_code = self.root:getChildByPath("n121.n90")
  widgets.btn_send = self.root:getChild("n122")
  widgets.edit_passwd = self.root:getChildByPath("n124.n77")
  widgets.btn_watch_passwd = self.root:getChildByPath("n124.n64")
  widgets.edit_passwd_again = self.root:getChildByPath("n125.n83")
  widgets.btn_watch_passwd_again = self.root:getChildByPath("n125.n82")
  widgets.btn_confirm = self.root:getChild("n117")
  widgets.editText_phone = self.root:getChild("n127")
  widgets.rich_warn_tips_1 = self.root:getChild("n131")
  widgets.rich_warn_tips_2 = self.root:getChild("n132")
end

function MiniUIRetrieveAccountView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function MiniUIRetrieveAccountView:OnShow()
end

function MiniUIRetrieveAccountView:GetEmailText()
  return self.widgets.editText_email:getText()
end

function MiniUIRetrieveAccountView:GetVCCodeText()
  return self.widgets.editText_code:getText()
end

function MiniUIRetrieveAccountView:GetPhoneText()
  return self.widgets.editText_phone:getText()
end

function MiniUIRetrieveAccountView:GetPasswordText()
  return self.widgets.edit_passwd:getText()
end

function MiniUIRetrieveAccountView:GetPasswordAgainText()
  return self.widgets.edit_passwd_again:getText()
end

function MiniUIRetrieveAccountView:UpdateUI(showType, validateType)
  if showType == self.define.ShowType.Email then
    self.widgets.editText_email:setVisible(true)
    self.widgets.editText_phone:setVisible(false)
  elseif showType == self.define.ShowType.Phone then
    self.widgets.editText_email:setVisible(false)
    self.widgets.editText_phone:setVisible(true)
  end
end

function MiniUIRetrieveAccountView:SetVCCodeBtnEnable(bEnable)
  local isLayerShow = GetInst("MiniUIManager"):IsShown("MiniUIRetrieveAccountAutoGen")
  if not isLayerShow then
    return
  end
  self.widgets.btn_send:setEnabled(bEnable)
  if bEnable then
    self.widgets.btn_send:getChild("title"):setColor({
      r = 180,
      g = 180,
      b = 180
    })
  else
    self.widgets.btn_send:getChild("title"):setColor({
      r = 150,
      g = 71,
      b = 8
    })
  end
end

function MiniUIRetrieveAccountView:SetCountDownTime(time)
  local isLayerShow = GetInst("MiniUIManager"):IsShown("MiniUIRetrieveAccountAutoGen")
  if not isLayerShow then
    return
  end
  if 0 <= time then
    self.widgets.btn_send:setText(GetS(3418) .. "(" .. time .. ")")
  else
    self.widgets.btn_send:setText(GetS(3418))
    self.widgets.btn_send:setEnabled(true)
  end
end

function MiniUIRetrieveAccountView:SetPasswordRuleText(id, text)
  if id == 1 then
    if text and text ~= "" then
      text = GenerateUBBStr(GetS(text))
    else
      text = ""
    end
    self.widgets.rich_warn_tips_1:setText(text)
  else
    self.widgets.rich_warn_tips_2:setText(text == nil and "" or GetS(text))
  end
end
