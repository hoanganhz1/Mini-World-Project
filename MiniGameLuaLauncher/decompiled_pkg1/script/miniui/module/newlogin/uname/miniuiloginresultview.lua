local MiniUILoginResultView = Class("MiniUILoginResultView", ClassList.UIBaseView)

function MiniUILoginResultView:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUILoginResultView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.btn_close = self.root:getChildByPath("frame.n3")
  widgets.text_title = self.root:getChild("title1")
  widgets.text_username = self.root:getChild("n89")
  widgets.text_uid = self.root:getChild("n94")
  widgets.text_passwd = self.root:getChild("n88")
  widgets.text_tips = self.root:getChild("n78")
  widgets.img_content_bg = self.root:getChild("n52")
  widgets.text_question_1 = self.root:getChild("n90")
  widgets.text_answer_1 = self.root:getChild("n91")
  widgets.text_question_2 = self.root:getChild("n93")
  widgets.text_answer_2 = self.root:getChild("n95")
  widgets.btn_bind = self.root:getChild("n96")
  widgets.btn_save = self.root:getChild("n50")
end

function MiniUILoginResultView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function MiniUILoginResultView:ShowUnameTitle()
  self.widgets.text_tips:setText(GetS(55478))
end

function MiniUILoginResultView:ShowRegisterTitle()
  self.widgets.text_tips:setText(GetS(55478))
end

function MiniUILoginResultView:ShowModifyPaswdView()
  self.widgets.text_title:setText(GetS(32121))
  self.widgets.text_tips:setText(GetS(3103))
  self.widgets.img_content_bg:setHeight(358)
  self.widgets.btn_bind:setVisible(false)
end

function MiniUILoginResultView:OnShow()
  if GetClientInfo():isPC() then
    self.widgets.btn_save:setTitle(GetS(120130))
  else
    self.widgets.btn_save:setTitle(GetS(1000102))
  end
  local hasBindEmail = AccountManager:hasBindedEmail() == 1
  self.widgets.btn_bind:setVisible(not hasBindEmail)
end

function MiniUILoginResultView:ShowSelectPage(idx)
  if self.c1Controller then
    self.c1Controller:setSelectedIndex(idx or 0)
  end
end

function MiniUILoginResultView:GetInputPassword()
  return self.widgets.input_pwd:getText()
end

function MiniUILoginResultView:updateUserInfo(textInfo)
  local uname = textInfo.Uname
  uname = uname or textInfo.uin == AccountManager:getUin() and AccountManager:getUserName() or GetS(55583)
  local uidTxt = string.format("%s\239\188\154[color=#76B04A]%s[/color]", "UID", getShortUin(textInfo.uin) or "")
  self.widgets.text_uid:setText(uidTxt)
  local userNameTxt = string.format("%s[color=#76B04A]%s[/color]", GetS(55479), uname)
  self.widgets.text_username:setText(userNameTxt)
  local passwordTxt = string.format("%s[color=#76B04A]%s[/color]", GetS(55480), textInfo.passwd or "")
  self.widgets.text_passwd:setText(passwordTxt)
  if textInfo.question1 and textInfo.answer1 then
    self.widgets.text_question_1:setVisible(true)
    self.widgets.text_answer_1:setVisible(true)
    local question1 = string.format("%s[color=#76B04A]%s[/color]", GetS(1000095), textInfo.question1)
    local answer1 = string.format("%s[color=#76B04A]%s[/color]", GetS(1000096), textInfo.answer1)
    self.widgets.text_question_1:setText(question1)
    self.widgets.text_answer_1:setText(answer1)
  end
  if textInfo.question2 and textInfo.answer2 then
    self.widgets.text_question_2:setVisible(true)
    self.widgets.text_answer_2:setVisible(true)
    local question2 = string.format("%s[color=#76B04A]%s[/color]", GetS(1000097), textInfo.question2)
    local answer2 = string.format("%s[color=#76B04A]%s[/color]", GetS(1000098), textInfo.answer2)
    self.widgets.text_question_2:setText(question2)
    self.widgets.text_answer_2:setText(answer2)
  end
end
