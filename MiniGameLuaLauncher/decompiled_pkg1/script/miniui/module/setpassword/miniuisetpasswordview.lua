local MiniUISetPasswordView = Class("MiniUISetPasswordView", ClassList.UIBaseView)

function MiniUISetPasswordView:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUISetPasswordView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  self.c1Controller = self.root:getController("c1")
  widgets.btn_close = self.root:getChild("n7")
  widgets.btn_back = self.root:getChild("n6")
  widgets.txt_uid = self.root:getChild("n11")
  widgets.txt_uid_title = self.root:getChild("n60")
  widgets.txt_uname = self.root:getChild("n55")
  widgets.txt_uname_title = self.root:getChild("n61")
  widgets.txt_uid_tips = self.root:getChild("n12")
  widgets.input_paswd = self.root:getChild("n16")
  widgets.input_paswd_confirm = self.root:getChild("n18")
  widgets.txt_input_tips_paswd_1 = self.root:getChild("n21")
  widgets.txt_input_tips_paswd_2 = self.root:getChild("n20")
  widgets.input_question_1 = self.root:getChild("n26")
  widgets.input_question_answer_1 = self.root:getChild("n28")
  widgets.btn_select_question_1 = self.root:getChild("n33")
  widgets.txt_input_tips_question_1 = self.root:getChild("n30")
  widgets.txt_input_tips_answer_1 = self.root:getChild("n29")
  widgets.img_question_bg_1 = self.root:getChild("n25")
  widgets.img_answer_bg_1 = self.root:getChild("n27")
  widgets.input_question_2 = self.root:getChild("n36")
  widgets.input_question_answer_2 = self.root:getChild("n38")
  widgets.btn_select_question_2 = self.root:getChild("n41")
  widgets.txt_input_tips_question_2 = self.root:getChild("n40")
  widgets.txt_input_tips_answer_2 = self.root:getChild("n39")
  widgets.img_question_bg_2 = self.root:getChild("n35")
  widgets.img_answer_bg_2 = self.root:getChild("n37")
  widgets.txt_login_tips = self.root:getChild("n43")
  widgets.btn_switch = self.root:getChild("n51")
  widgets.txt_switch_tips = self.root:getChild("n44")
  widgets.txt_question_desc_1 = self.root:getChild("n24")
  widgets.txt_question_desc_2 = self.root:getChild("n34")
  widgets.img_passwd_bg = self.root:getChild("n17")
  widgets.btn_confirm = self.root:getChild("n48")
  widgets.listview_question1 = tolua.cast(self.root:getChildByPath("n45.n1"), "miniui.GList")
  widgets.listview_question2 = tolua.cast(self.root:getChildByPath("n46.n1"), "miniui.GList")
  widgets.listview_question1_bkg = self.root:getChildByPath("n45.n0")
  widgets.listview_question2_bkg = self.root:getChildByPath("n46.n0")
  self.questions = {
    question_1 = {
      input = widgets.input_question_answer_1,
      questionTips = widgets.txt_input_tips_question_1,
      answerTips = widgets.txt_input_tips_answer_1
    },
    question_2 = {
      input = widgets.input_question_answer_2,
      questionTips = widgets.txt_input_tips_question_2,
      answerTips = widgets.txt_input_tips_answer_2
    }
  }
  self.root:SetFrameLevel(3000)
end

function MiniUISetPasswordView:GetPasswordText()
  return self.widgets.input_paswd:getText()
end

function MiniUISetPasswordView:GetConfirmPasswordText()
  return self.widgets.input_paswd_confirm:getText()
end

function MiniUISetPasswordView:SetPasswordRuleText(id, text)
  if id == 1 then
    if text and text ~= "" then
      text = GenerateUBBStr(GetS(text))
    else
      text = ""
    end
    self.widgets.txt_input_tips_paswd_1:setText(text)
  else
    self.widgets.txt_input_tips_paswd_2:setText(text == nil and "" or GetS(text))
  end
end

function MiniUISetPasswordView:SetOkBtnStatus(clickStatus)
  self.widgets.btn_confirm:setEnabled(clickStatus or false)
end

function MiniUISetPasswordView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function MiniUISetPasswordView:OnShow()
  self:SetControllerIndex(0)
  self.widgets.btn_confirm:setEnabled(false)
  self.widgets.txt_login_tips:setText(GenerateUBBStr(GetS(50615)))
end

function MiniUISetPasswordView:SetControllerIndex(index)
  self.c1Controller:setSelectedIndex(index or 0)
end

function MiniUISetPasswordView:GetControllerIndex()
  return self.c1Controller:getSelectedIndex()
end

function MiniUISetPasswordView:SetCurUinUI(uin)
  if uin == nil or uin == 0 then
    uin = AccountManager:getUin()
  end
  if uin == AccountManager:getUin() then
    self.widgets.txt_uid:setText(getShortUin(uin))
    self.widgets.txt_uid_title:setText(GetS(32127) .. "\239\188\154")
  else
    self.widgets.txt_uid_title:setText(GetS(32127) .. "\239\188\154")
    self.widgets.txt_uid:setText(getShortUin(uin))
  end
  local uname = AccountManager:getUserName()
  if uname and uname ~= "" then
    self.widgets.txt_uname:setText(uname)
    self.widgets.txt_uname:setVisible(true)
    self.widgets.txt_uname_title:setVisible(true)
    self.widgets.txt_uname_title:setText(GetS(55479))
  else
    self.widgets.txt_uname:setVisible(false)
    self.widgets.txt_uname_title:setVisible(false)
  end
end

function MiniUISetPasswordView:InitQuestionList()
  local IDList = GetQuestionIDList()
  if self.widgets.listview_question1 and not tolua.isnull(self.widgets.listview_question1) then
    self.widgets.listview_question1:setNumItems(#IDList)
  end
  if self.widgets.listview_question2 and not tolua.isnull(self.widgets.listview_question2) then
    self.widgets.listview_question2:setNumItems(#IDList)
  end
end

function MiniUISetPasswordView:SetQuestionRuleText(id, text)
  self.questions["question_" .. id].answerTips:setText(text == nil and "" or GetS(text))
end

function MiniUISetPasswordView:GetQuestionPassword(id)
  return self.questions["question_" .. id].input:getText()
end

function MiniUISetPasswordView:UpdateListBkgHeight(hideCount)
  hideCount = hideCount or 0
  local height = 303 - hideCount * 50
  self.widgets.listview_question1_bkg:setHeight(height)
  self.widgets.listview_question2_bkg:setHeight(height)
end
