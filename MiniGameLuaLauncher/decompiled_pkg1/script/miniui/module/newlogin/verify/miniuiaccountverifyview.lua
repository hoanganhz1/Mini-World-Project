local MiniUIAccountVerifyView = Class("MiniUIAccountVerifyView", ClassList.UIBaseView)

function MiniUIAccountVerifyView:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIAccountVerifyView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.btn_close = self.root:getChildByPath("frame.n3")
  widgets.text_title = self.root:getChild("title1")
  widgets.text_pwd_tips1 = self.root:getChild("n99")
  widgets.text_pwd_tips2 = self.root:getChild("n104")
  widgets.input_pwd = self.root:getChild("n102")
  widgets.text_tips1 = self.root:getChild("n85")
  widgets.text_tips2 = self.root:getChild("n87")
  widgets.input_email = self.root:getChild("n85")
  widgets.text_countdown = self.root:getChild("n94")
  widgets.btn_send = self.root:getChild("n91")
  widgets.input_bind_email_code = self.root:getChildByPath("n52.n90")
  widgets.btn_send_2 = self.root:getChild("n107")
  widgets.input_bind_email_code_2 = self.root:getChildByPath("n109.n90")
  widgets.btn_submit = self.root:getChild("n89")
  widgets.input_bind_email = self.root:getChild("n97")
  widgets.text_tips = self.root:getChild("n92")
  widgets.text_tips_email_ar = self.root:getChild("n112")
  widgets.text_email_ar = self.root:getChild("n110")
  self.c1Controller = self.root:getController("c1")
end

function MiniUIAccountVerifyView:GetBindEmailInput()
  return self.widgets.input_bind_email:getText()
end

function MiniUIAccountVerifyView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(3102)
end

function MiniUIAccountVerifyView:OnShow()
end

function MiniUIAccountVerifyView:SetVCCodeBtnEnable()
  if not self:isShown() then
    return
  end
  local curSendBtn = self.widgets.btn_send
  local curSelectPage = self.c1Controller:getSelectedIndex()
  if curSelectPage == 1 then
    curSendBtn = self.widgets.btn_send_2
  end
  curSendBtn:setEnabled(bEnable)
  if bEnable then
    curSendBtn:getChild("title"):setColor({
      r = 180,
      g = 180,
      b = 180
    })
  else
    curSendBtn:getChild("title"):setColor({
      r = 150,
      g = 71,
      b = 8
    })
  end
end

function MiniUIAccountVerifyView:SetCountDownTime(time)
  if not self:isShown() then
    return
  end
  local curSendBtn = self.widgets.btn_send
  local curSelectPage = self.c1Controller:getSelectedIndex()
  if curSelectPage == 1 then
    curSendBtn = self.widgets.btn_send_2
  end
  if 0 <= time then
    curSendBtn:setText(GetS(3418) .. "(" .. time .. ")")
  else
    curSendBtn:setText(GetS(3418))
    curSendBtn:setEnabled(true)
  end
end

function MiniUIAccountVerifyView:isShown()
  return GetInst("MiniUIManager"):IsShown("MiniUIAccountVerifyAutoGen")
end

function MiniUIAccountVerifyView:ShowSelectPage(idx)
  if self.c1Controller then
    self.c1Controller:setSelectedIndex(idx or 0)
  end
  if idx == 1 then
    self.widgets.text_title:setText(GetS(3425))
  elseif idx == 0 then
    self.widgets.text_title:setText(GetS(50607))
    local curEmail = AccountManager:getBindedEmailWithEncryption()
    self:ShowBindEmail(curEmail)
  elseif idx == 2 then
    self.widgets.text_title:setText(GetS(50601))
  end
end

function MiniUIAccountVerifyView:ShowBindEmail(email)
  local lang = get_game_lang()
  if lang == GameEnum.eLang.eARA then
    if self.widgets.text_tips1 then
      self.widgets.text_tips1:setVisible(false)
    end
    if self.widgets.text_tips_email_ar then
      self.widgets.text_tips_email_ar:setVisible(true)
      self.widgets.text_tips_email_ar:setText(GetS(3414) .. ":")
    end
    if self.widgets.text_email_ar then
      self.widgets.text_email_ar:setVisible(true)
      self.widgets.text_email_ar:setText(email)
    end
  else
    if self.widgets.text_tips1 then
      self.widgets.text_tips1:setVisible(true)
      local showStr = GetS(3414) .. ":" .. (email or "")
      self.widgets.text_tips1:setText(showStr)
    end
    if self.widgets.text_tips_email_ar then
      self.widgets.text_tips_email_ar:setVisible(false)
    end
    if self.widgets.text_email_ar then
      self.widgets.text_email_ar:setVisible(false)
    end
  end
end

function MiniUIAccountVerifyView:UpdateUI(title, tips)
  if title then
    self.widgets.text_title:setText(title)
  end
  if tips then
    self.widgets.text_tips:setText(tips)
  end
end

function MiniUIAccountVerifyView:GetInputPassword()
  return self.widgets.input_pwd:getText()
end

function MiniUIAccountVerifyView:GetUnBindEmailVCCodeText()
  return self.widgets.input_bind_email_code:getText()
end

function MiniUIAccountVerifyView:GetBindEmailVCCodeText()
  return self.widgets.input_bind_email_code_2:getText()
end
