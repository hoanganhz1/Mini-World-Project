local MiniUIAccountLoginView = Class("MiniUIAccountLoginView", ClassList.UIBaseView)

function MiniUIAccountLoginView:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIAccountLoginView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.btn_close = self.root:getChildByPath("frame.n3")
  widgets.btn_back = self.root:getChildByPath("frame.n4")
  widgets.title = self.root:getChild("title1")
  widgets.btn_question = self.root:getChild("n51")
  widgets.input_uin = self.root:getChild("n76")
  widgets.input_paswd_1 = self.root:getChildByPath("n60.n77")
  widgets.btn_watch_paswd_1 = self.root:getChildByPath("n60.n64")
  widgets.btn_forget_paswd_1 = self.root:getChild("n80")
  widgets.btn_login_1 = self.root:getChild("n50")
  widgets.btn_register_1 = self.root:getChild("n81")
  widgets.text_select_question = self.root:getChild("title3")
  widgets.btn_select_question = self.root:getChild("n75")
  widgets.input_paswd_2 = self.root:getChildByPath("n95")
  widgets.btn_watch_paswd_2 = self.root:getChildByPath("n85.n64")
  widgets.btn_forget_paswd_2 = self.root:getChild("n86")
  widgets.btn_login_2 = self.root:getChild("n84")
  widgets.btn_register_2 = self.root:getChild("n87")
  widgets.panel_question = self.root:getChild("n82")
  widgets.listview_question = self.root:getChildByPath("n82.n208")
  self.c1Controller = self.root:getController("c1")
  if self.widgets and self.widgets.btn_question then
    local bShow = LoginService:GetQuestionLoginSwitch()
    self.widgets.btn_question:setVisible(bShow)
  end
end

function MiniUIAccountLoginView:ShowSelectorByIndx(idx)
  idx = idx or 0
  self.c1Controller:setSelectedIndex(idx)
end

function MiniUIAccountLoginView:GetSelectIndex()
  return self.c1Controller:getSelectedIndex()
end

function MiniUIAccountLoginView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function MiniUIAccountLoginView:OnShow()
end

function MiniUIAccountLoginView:UpdateUI(bindstate)
end

function MiniUIAccountLoginView:ShowQuestionSelectView(bShow)
  if bShow then
    self.widgets.panel_question:setVisible(bShow)
  else
    local visible = self.widgets.panel_question:isVisible()
    self.widgets.panel_question:setVisible(not visible)
  end
end

function MiniUIAccountLoginView:InitQuestionList()
  local IDList = GetQuestionIDList()
  if self.widgets.listview_question and not tolua.isnull(self.widgets.listview_question) then
    self.widgets.listview_question:setNumItems(#IDList)
  end
end

function MiniUIAccountLoginView:GetMiniAccountText()
  return self.widgets.input_uin:getText()
end

function MiniUIAccountLoginView:GetPassWordText()
  if self:GetSelectIndex() == 0 then
    return self.widgets.input_paswd_1:getText()
  elseif self:GetSelectIndex() == 1 then
    return self.widgets.input_paswd_2:getText()
  end
end

function MiniUIAccountLoginView:GetAnswerText()
  return self.widgets.input_paswd_2:getText()
end

function MiniUIAccountLoginView:SetUin(Uin)
  if Uin then
    self.widgets.input_uin:setText(string.lower(tostring(Uin)))
  end
end
