local MiniUIModifyPasswordView = Class("MiniUIModifyPasswordView", ClassList.UIBaseView)
local btnSwitchImage = {
  [1] = "ui://tpjbq5nmpqaqt",
  [2] = "ui://tpjbq5nmpqaq10"
}

function MiniUIModifyPasswordView:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIModifyPasswordView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.btn_close = self.root:getChildByPath("frame.n3")
  widgets.btn_back = self.root:getChildByPath("frame.n4")
  widgets.text_title = self.root:getChild("title1")
  widgets.text_email = self.root:getChild("n120")
  widgets.btn_send = self.root:getChild("n167")
  widgets.editText_code = self.root:getChildByPath("n166.n90")
  widgets.edit_passwd = self.root:getChildByPath("n169.n77")
  widgets.btn_watch_passwd = self.root:getChildByPath("n169.n64")
  widgets.edit_passwd_again = self.root:getChildByPath("n172.n83")
  widgets.btn_watch_passwd_again = self.root:getChildByPath("n172.n82")
  widgets.btn_switch = self.root:getChild("n174")
  widgets.group_switch = widgets.btn_switch:getGroup()
  widgets.btn_confirm = self.root:getChild("n176")
  widgets.btn_question1 = self.root:getChild("n187")
  widgets.btn_question2 = self.root:getChild("n196")
  widgets.edit_question2 = self.root:getChild("n206")
  widgets.edit_question1 = self.root:getChild("n207")
  widgets.input_question_1 = self.root:getChild("title3")
  widgets.input_question_2 = self.root:getChild("title6")
  widgets.listview_question1 = tolua.cast(self.root:getChildByPath("n208.n208"), "miniui.GList")
  widgets.listview_question2 = tolua.cast(self.root:getChildByPath("n210.n208"), "miniui.GList")
  widgets.listview_question1_bkg = self.root:getChildByPath("n208.n209")
  widgets.listview_question2_bkg = self.root:getChildByPath("n210.n209")
  widgets.warn_tips_1 = self.root:getChild("n212")
  widgets.warn_tips_2 = self.root:getChild("n213")
  widgets.warn_tips_question_1 = self.root:getChild("n214")
  widgets.warn_tips_question_2 = self.root:getChild("n215")
  widgets.text_email_tips_ar = self.root:getChild("n219")
  widgets.text_email_ar = self.root:getChild("n218")
  self.c1Controller = self.root:getController("c1")
  self.c2Controller = self.root:getController("c2")
  self.questions = {
    question_1 = {
      input = widgets.edit_question1,
      answerTips = widgets.warn_tips_question_1
    },
    question_2 = {
      input = widgets.edit_question2,
      answerTips = widgets.warn_tips_question_2
    }
  }
end

function MiniUIModifyPasswordView:GetQuestionText(id)
  if id == 1 then
    return self.widgets.input_question_1:getText()
  else
    return self.widgets.input_question_2:getText()
  end
end

function MiniUIModifyPasswordView:UpdateUI(email)
  local lang = get_game_lang()
  if lang == GameEnum.eLang.eARA then
    self.widgets.text_email:setVisible(false)
    self.widgets.text_email_tips_ar:setVisible(true)
    self.widgets.text_email_ar:setVisible(true)
    self.widgets.text_email_ar:setText(email)
    self.widgets.text_email_tips_ar:setText(GetS(3414) .. ":")
  else
    self.widgets.text_email:setVisible(true)
    self.widgets.text_email:setText(GetS(3414) .. ":" .. email)
  end
end

function MiniUIModifyPasswordView:InitQuestionList()
  local IDList = GetQuestionIDList()
  if self.widgets.listview_question1 and not tolua.isnull(self.widgets.listview_question1) then
    self.widgets.listview_question1:setNumItems(#IDList)
  end
  if self.widgets.listview_question2 and not tolua.isnull(self.widgets.listview_question2) then
    self.widgets.listview_question2:setNumItems(#IDList)
  end
end

function MiniUIModifyPasswordView:GetVCCodeText()
  return self.widgets.editText_code:getText()
end

function MiniUIModifyPasswordView:GetPasswordText()
  return self.widgets.edit_passwd:getText()
end

function MiniUIModifyPasswordView:GetPasswordAgainText()
  return self.widgets.edit_passwd_again:getText()
end

function MiniUIModifyPasswordView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function MiniUIModifyPasswordView:OnShow()
end

function MiniUIModifyPasswordView:SetVCCodeBtnEnable(bEnable)
  if not self:isShown() then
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

function MiniUIModifyPasswordView:SetCountDownTime(time)
  if not self:isShown() then
    return
  end
  if 0 <= time then
    self.widgets.btn_send:setText(GetS(3418) .. "(" .. time .. ")")
  else
    self.widgets.btn_send:setText(GetS(3418))
    self.widgets.btn_send:setEnabled(true)
  end
end

function MiniUIModifyPasswordView:isShown()
  return GetInst("MiniUIManager"):IsShown("MiniUIModifyPasswordAutoGen")
end

function MiniUIModifyPasswordView:SwitchController()
  local curIndex = self.c1Controller:getSelectedIndex()
  local text = ""
  if curIndex == 0 then
    self.c1Controller:setSelectedIndex(1)
    text = GetS(33128)
  elseif curIndex == 1 then
    self.c1Controller:setSelectedIndex(0)
    text = GetS(3694)
  end
  self.widgets.btn_confirm:setText(text)
end

function MiniUIModifyPasswordView:GetSelectedPageType()
  return self.c1Controller:getSelectedIndex()
end

function MiniUIModifyPasswordView:SetQuestionType(index)
  index = index or 0
  local curControllerIdx = self:GetQuestionType()
  if curControllerIdx == 0 then
    self.c2Controller:setSelectedIndex(index)
  else
    self.c2Controller:setSelectedIndex(0)
  end
end

function MiniUIModifyPasswordView:GetQuestionType()
  return self.c2Controller:getSelectedIndex()
end

function MiniUIModifyPasswordView:ShowBtnStatus(bStatus)
  local image = self.widgets.btn_switch:getChild("n2")
  if bStatus then
    image:setURL(btnSwitchImage[1])
  else
    image:setURL(btnSwitchImage[2])
  end
end

function MiniUIModifyPasswordView:UpdateListBkgHeight(type, hideCount)
  hideCount = hideCount or 0
  local height = 0
  if type == 1 then
    height = 384 - hideCount * 50
    self.widgets.listview_question1_bkg:setHeight(height)
  else
  end
end

function MiniUIModifyPasswordView:SetConfirmBtnStatus(clickStatus)
end

function MiniUIModifyPasswordView:GetQuestionPassword(index)
  if index == 1 then
    return self.widgets.edit_question1:getText()
  elseif index == 2 then
    return self.widgets.edit_question2:getText()
  end
end

function MiniUIModifyPasswordView:SetPasswordRuleText(id, text)
  if id == 1 then
    if text and text ~= "" then
      text = GenerateUBBStr(GetS(text))
    else
      text = ""
    end
    self.widgets.warn_tips_1:setText(text)
  else
    self.widgets.warn_tips_2:setText(text == nil and "" or GetS(text))
  end
end

function MiniUIModifyPasswordView:SetQuestionRuleText(id, text)
  self.questions["question_" .. id].answerTips:setText(text == nil and "" or GetS(text))
end

function MiniUIModifyPasswordView:GetQuestionPassword(id)
  return self.questions["question_" .. id].input:getText()
end
