local MiniUIAccountCancellationView = Class("MiniUIAccountCancellationView", ClassList.UIBaseView)

function MiniUIAccountCancellationView:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIAccountCancellationView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.btn_close = self.root:getChildByPath("frame.n3")
  widgets.btn_back = self.root:getChildByPath("frame.n4")
  widgets.text_title = self.root:getChild("title1")
  widgets.btn_agreement = self.root:getChild("n107")
  widgets.btn_agree = self.root:getChild("n105")
  widgets.richtext_agreement = self.root:getChild("n104")
  widgets.text_uid = self.root:getChild("n110")
  widgets.input_passwd = self.root:getChildByPath("n112.n77")
  widgets.btn_watcha_passwd = self.root:getChildByPath("n112.n64")
  widgets.btn_commit = self.root:getChild("n117")
  widgets.text_tips = self.root:getChild("n85")
  widgets.input_verify = self.root:getChild("n115")
  widgets.text_verify = self.root:getChild("n111")
  widgets.item_passwd = self.root:getChild("n112")
  widgets.btn_confirm = self.root:getChild("n121")
  widgets.tips_logout_1 = self.root:getChild("n92")
  widgets.tips_logout_2 = self.root:getChild("n97")
  widgets.tips_logout_3 = self.root:getChild("n100")
  widgets.tips_cause_title_1 = self.root:getChild("n122")
  widgets.tips_cause_title_2 = self.root:getChild("n125")
  widgets.tips_cause_title_3 = self.root:getChild("n128")
  widgets.tips_cause_1 = self.root:getChild("n123")
  widgets.tips_cause_2 = self.root:getChild("n126")
  widgets.tips_cause_3 = self.root:getChild("n129")
  widgets.text_agreement = self.root:getChild("n104")
  self.c1Controller = self.root:getController("c1")
  self.causeView = {
    {
      group = widgets.tips_cause_1:getGroup(),
      title = widgets.tips_cause_title_1,
      content = widgets.tips_cause_1
    },
    {
      group = widgets.tips_cause_2:getGroup(),
      title = widgets.tips_cause_title_2,
      content = widgets.tips_cause_2
    },
    {
      group = widgets.tips_cause_3:getGroup(),
      title = widgets.tips_cause_title_3,
      content = widgets.tips_cause_3
    }
  }
end

function MiniUIAccountCancellationView:ShowVertifyView(type)
  if type == self.define.verifyType.None then
    self.widgets.text_verify:setVisible(false)
    self.widgets.item_passwd:setVisible(false)
  elseif type == self.define.verifyType.Passwd then
    self.widgets.text_verify:setVisible(true)
    self.widgets.item_passwd:setVisible(true)
  elseif type == self.define.verifyType.Question then
  end
end

function MiniUIAccountCancellationView:ShowVerifyPanel(toType)
  self:ShowWarnningTips(toType)
  if toType == self.define.templateType.cause then
    self:SetControllerIndex(2)
  elseif toType == self.define.templateType.logout then
    self:SetControllerIndex(0)
  elseif toType == self.define.templateType.verify then
    self:SetControllerIndex(1)
    local isHasPasswd = AccountManager:isBindAccount()
    if not isHasPasswd then
      self:ShowVertifyView(self.define.verifyType.None)
    end
  end
end

function MiniUIAccountCancellationView:SetControllerIndex(idx)
  idx = idx or 0
  self.c1Controller:setSelectedIndex(idx)
end

function MiniUIAccountCancellationView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function MiniUIAccountCancellationView:OnShow()
  local uin = getShortUin(AccountManager:getUin())
  self.widgets.text_uid:setText(GetS(359) .. (uin or ""))
  self.widgets.tips_logout_1:setText("1." .. GetS(35532))
  self.widgets.tips_logout_2:setText("2." .. GetS(35528))
  self.widgets.tips_logout_3:setText("3." .. GetS(35530))
  self:ShowVerifyPanel(self.define.templateType.logout)
  local ubbStr = GenerateUBBStr(GetS(35579))
  self.widgets.text_agreement:setText(self:ChangeLinkStr(ubbStr))
end

function MiniUIAccountCancellationView:ChangeLinkStr(ubbStr)
  local tmp1, tmp2, result = "", "", ""
  tmp1 = string.split(ubbStr, "[color=#fa7a0f]")
  if #tmp1 == 2 then
    result = result .. tmp1[1] .. "[color=#fa7a0f]" .. "<a href='event:Not_important'>"
    tmp2 = string.split(tmp1[2], "[/color]")
    if #tmp2 == 3 then
      result = result .. tmp2[1] .. "</a>" .. "[/color]" .. tmp2[2] .. "[/color]"
    end
  end
  if result == "" then
    result = ubbStr
  end
  return result
end

function MiniUIAccountCancellationView:ShowWarnningTips(toType)
  if toType == self.define.templateType.cause then
    self.widgets.text_tips:setText(GetS(35507))
  else
    local tips = GetS(35502)
    tips = string.gsub(tips, "\n", "")
    self.widgets.text_tips:setText(tips)
  end
end

function MiniUIAccountCancellationView:CheckIfConfirmText()
  local txt = self.widgets.input_verify:getText()
  if txt ~= GetS(35540) then
    return false
  end
  return true
end

function MiniUIAccountCancellationView:GetPasswdInput()
  return self.widgets.input_passwd:getText()
end

function MiniUIAccountCancellationView:GetCurControllerIndex()
  return self.c1Controller:getSelectedIndex()
end

function MiniUIAccountCancellationView:ShowCauseView(checkRet)
  self.define.showDesc_2[1].isShow = checkRet.ret1 == 1
  self.define.showDesc_2[2].isShow = #checkRet.ret2 ~= 0
  self.define.showDesc_2[3].isShow = checkRet.ret3 == 1
  local str = ""
  for k, v in pairs(checkRet.ret2) do
    if v == 1 then
      str = str + GetS(35535)
    end
    if v == 2 then
      str = str + GetS(35536)
    end
    if v == 3 then
      str = str + GetS(35509)
    end
    if v == 4 then
      str = str + GetS(35510)
    end
    if v == 5 then
      str = str + GetS(50597)
    end
    if k ~= #checkRet.ret2 then
      str = str + "\239\188\140"
    end
  end
  if str ~= "" then
    str = str + GetS(35537)
    self.define.showDesc_2[2].str1 = str
  end
  local index = 1
  for key, v in pairs(self.define.showDesc_2) do
    if self.define.showDesc_2[key].isShow then
      self.causeView[key].group:setVisible(true)
      self.causeView[key].title:setText(index .. "." .. self.define.showDesc_2[key].str)
      self.causeView[key].content:setText(self.define.showDesc_2[key].str1)
      index = index + 1
    end
  end
end
