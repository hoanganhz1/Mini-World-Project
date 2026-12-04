local MiniUIPwdLoginView = Class("MiniUIPwdLoginView")

function MiniUIPwdLoginView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.c1Controller = self.rootNode:getController("c1")
  self.closeBtn = self.rootNode:getChildByPath("n27.n5")
  self.btn_return = self.rootNode:getChildByPath("n27.n6")
  self.input_account = self.rootNode:getChild("n33")
  self.input_pwd = self.rootNode:getChild("n49")
  self.pannel_pwd = self.rootNode:getChild("n80")
  self.btn_rememberPwd_check = self.rootNode:getChild("btn_rempwd_check")
  self.input_account_question = self.rootNode:getChild("n66")
  self.btn_question_1 = self.rootNode:getChild("n73")
  self.input_answer = self.rootNode:getChild("n68")
  self.btn_agree = self.rootNode:getChild("n39")
  self.btn_register = self.rootNode:getChild("n50")
  self.btn_findPwd = self.rootNode:getChild("n51")
  self.btn_title_password = self.rootNode:getChild("n60")
  self.btn_title_question = self.rootNode:getChild("n62")
end

function MiniUIPwdLoginView:init(param)
  if self.closeBtn then
    if param and param.lastParam and param.lastParam.closeCan == false then
      self.closeBtn:setVisible(false)
    else
      self.closeBtn:setVisible(true)
    end
  end
  if self.btn_register then
    if param and param.lastParam and param.lastParam.gaming then
      self.btn_register:setVisible(false)
    else
      self.btn_register:setVisible(true)
    end
  end
  if self.input_account and param and param.Uin and IS_NewWeGame_Client and IS_NewWeGame_Client() then
    self.input_account:setText(param.Uin)
  end
end

function MiniUIPwdLoginView:getMiniAccountText()
  return self.input_account:getText()
end

function MiniUIPwdLoginView:getPassWordText()
  return self.input_pwd:getText()
end

function MiniUIPwdLoginView:getMiniAccountText_Question()
  return self.input_account_question:getText()
end

function MiniUIPwdLoginView:getQuestionText()
  return self.btn_question_1:getText()
end

function MiniUIPwdLoginView:getAnswerText()
  return self.input_answer:getText()
end

function MiniUIPwdLoginView:getSelectMode()
  return self.c1Controller:getSelectedIndex()
end

function MiniUIPwdLoginView:showPopupMenu(obj, context, IDList, callback)
  if not self._pm then
    self._pm = self:createPopupMenu(self.btn_question_1)
    self:updatePopupMenu(self._pm, IDList, callback)
  end
  if not self._pm then
    return
  end
  self._pm:show(context:getSender(), DOWN_PopupDirection)
end

function MiniUIPwdLoginView:createPopupMenu(btn_question)
  local popup_menu = PopupMenu:create("ui://login/popup_question")
  if popup_menu then
    popup_menu:retain()
    local list = popup_menu:getList()
    GetInst("MiniUIEventDispatcher"):addEventListener(list, UIEventType_Exit, function(obj, context)
      if btn_question:isSelected() then
        threadpool:delay(0.2, function()
          btn_question:setSelected(false)
        end)
        return
      end
    end)
  end
  return popup_menu
end

function MiniUIPwdLoginView:updatePopupMenu(popup_menu, IDList, callback)
  for k, v in pairs(IDList) do
    GetInst("MiniUIEventDispatcher"):addEventListener(popup_menu:addItem(GetS(v)), UIEventType_ClickMenu, callback)
  end
end
