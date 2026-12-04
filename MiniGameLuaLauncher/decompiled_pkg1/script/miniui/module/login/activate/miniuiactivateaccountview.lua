local MiniUIActivateAccountView = Class("MiniUIActivateAccountView")

function MiniUIActivateAccountView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.btn_returnTop = self.rootNode:getChildByPath("n177.n6")
  self.btn_closeTop = self.rootNode:getChildByPath("n177.n5")
  self.input_paswd_acc = self.rootNode:getChild("n181")
  self.input_paswd_pw = self.rootNode:getChild("n184")
  self.btn_ok_Step1 = self.rootNode:getChild("n196")
  self.closeBtn = self.rootNode:getChildByPath("n27.n5")
  self.btn_return = self.rootNode:getChildByPath("n27.n6")
  self.closeBtn2 = self.rootNode:getChildByPath("n78.n5")
  self.btn_return2 = self.rootNode:getChildByPath("n78.n6")
  self.closeBtn3 = self.rootNode:getChildByPath("n90.n5")
  self.btn_return3 = self.rootNode:getChildByPath("n90.n6")
  self.c1Controller = self.rootNode:getController("c1")
  self.txt_username = self.rootNode:getChild("n137")
  self.input_username = self.rootNode:getChild("n136")
  self.txt_errtips_username = self.rootNode:getChild("n140")
  self.img_errtips_username = self.rootNode:getChild("n143")
  self.img_errtips_account = self.rootNode:getChild("n144")
  self.img_errtips_password = self.rootNode:getChild("n145")
  self.txt_errtips_account = self.rootNode:getChild("n141")
  self.txt_errtips_password = self.rootNode:getChild("n142")
  self.btn_username_submit = self.rootNode:getChild("n175")
  self.btn_username_close = self.rootNode:getChildByPath("n146.n5")
  self.btn_username_back = self.rootNode:getChildByPath("n146.n6")
  self.btn_username_back:setVisible(false)
  self.input_account = self.rootNode:getChild("n33")
  self.txt_accountTitle = self.rootNode:getChild("n76")
  self.txt_passwordTitle = self.rootNode:getChild("n77")
  print("hello:self.input_account:", self.input_account)
  self.input_password = self.rootNode:getChild("n49")
  self.txt_btn_ok = self.btn_ok_Step1:getChild("title")
  self.btn_ok_Step2 = self.rootNode:getChild("n81")
  self.txt_btn_ok_Step2 = self.btn_ok_Step2:getChild("title")
  self.txt_question_1_title = self.rootNode:getChild("n82")
  self.txt_question_2_title = self.rootNode:getChild("n85")
  self.txt_answer_1_title = self.rootNode:getChild("n83")
  self.txt_answer_2_title = self.rootNode:getChild("n88")
  self.btn_question_1 = self.rootNode:getChild("n73")
  self.btn_question_2 = self.rootNode:getChild("n84")
  self.txt_btn_question_1 = self.btn_question_1:getChild("title")
  self.txt_btn_question_2 = self.btn_question_2:getChild("title")
  self.input_answer_1 = self.rootNode:getChild("n66")
  self.input_answer_2 = self.rootNode:getChild("n87")
  self.title_1 = self.rootNode:getChild("n28")
  self.title_2 = self.rootNode:getChild("n80")
  self.title_3 = self.rootNode:getChild("n91")
  self.desc_0 = self.rootNode:getChild("n93")
  self.desc_1 = self.rootNode:getChild("ndesc_1")
  self.desc_2 = self.rootNode:getChild("ndesc_2")
  self.desc_3 = self.rootNode:getChild("ndesc_3")
  self.desc_4 = self.rootNode:getChild("ndesc_4")
  self.desc_5 = self.rootNode:getChild("ndesc_5")
  self.desc_6 = self.rootNode:getChild("ndesc_6")
  self.btn_w = self.rootNode:getChild("n115")
  self.btn_o2 = self.rootNode:getChild("n114")
  self.btn_bindMail = self.rootNode:getChild("n173")
  self.btn_saveAlbum = self.rootNode:getChild("n148")
  self.txt_userUID = self.rootNode:getChild("n169")
  self.txt_registerUserName = self.rootNode:getChild("n170")
  self.txt_registerPswd = self.rootNode:getChild("n171")
end

function MiniUIActivateAccountView:init()
  self.input_account:setMaxLength(16)
  self.input_password:setMaxLength(16)
  self.input_answer_1:setMaxLength(16)
  self.input_answer_2:setMaxLength(16)
  if GetClientInfo():isPC() then
    self.btn_o2:setText(GetS(120130))
  end
  if get_game_lang() == gb_enumLang.LANGUAGE_THA then
    self.txt_accountTitle:setFontSize(27)
    self.input_account:setFontSize(25)
    self.txt_passwordTitle:setFontSize(27)
    self.input_password:setFontSize(25)
    self.txt_btn_ok:setFontSize(30)
    self.txt_question_1_title:setFontSize(27)
    self.txt_question_2_title:setFontSize(27)
    self.txt_answer_1_title:setFontSize(27)
    self.txt_answer_2_title:setFontSize(27)
    self.txt_btn_question_1:setFontSize(25)
    self.txt_btn_question_2:setFontSize(25)
    self.input_answer_1:setFontSize(25)
    self.input_answer_2:setFontSize(25)
    self.txt_btn_ok_Step2:setFontSize(30)
  end
  if GetClientInfo():isPC() then
    self.btn_saveAlbum:setTitle(GetS(120130))
  else
    self.btn_saveAlbum:setTitle(GetS(1000102))
  end
end

function MiniUIActivateAccountView:showTips(id, text)
  if text ~= nil and text ~= "" then
    ShowGameTips(GetS(text), 3)
  end
end

function MiniUIActivateAccountView:getPaswdAccText()
  return self.input_paswd_acc:getText()
end

function MiniUIActivateAccountView:getPaswdPwText()
  return self.input_paswd_pw:getText()
end

function MiniUIActivateAccountView:getAccountText()
  return self.input_account:getText()
end

function MiniUIActivateAccountView:getUserNameText()
  return self.input_username:getText()
end

function MiniUIActivateAccountView:getPasswordText()
  return self.input_password:getText()
end

function MiniUIActivateAccountView:getInputAnswerText(index)
  return self["input_answer_" .. index]:getText()
end

function MiniUIActivateAccountView:updateSelectdIndex(index)
  if index == 0 then
    standReportEvent("10000", "REGISTER_PAGE", "Page1", "view")
    standReportEvent("10000", "REGISTER_PAGE", "Next", "view")
  elseif index == 1 then
    standReportEvent("10000", "REGISTER_PAGE", "Page2", "view")
    standReportEvent("10000", "REGISTER_PAGE", "Submit", "view")
  elseif index == 2 then
    standReportEvent("10000", "REGISTER_PAGE", "NoSave", "view")
    standReportEvent("10000", "REGISTER_PAGE", "Save", "view")
  end
  self:setSelectIndex(index)
  if index == 2 then
    self.closeBtn:setVisible(false)
    self.btn_return:setVisible(false)
  else
    self.closeBtn:setVisible(true)
    self.btn_return:setVisible(true)
  end
end

function MiniUIActivateAccountView:getSelectdIndex()
  return self.c1Controller:getSelectedIndex()
end

function MiniUIActivateAccountView:setSelectIndex(index)
  self.c1Controller:setSelectedIndex(index or 0)
end

function MiniUIActivateAccountView:updateTitleText(showType)
  if showType == "MinilobbyRegister" then
    self.title_1:setText(GetS(1000086))
    self.title_2:setText(GetS(1000086))
    self.title_3:setText(GetS(41373))
  elseif showType == "MinilobbySetting" then
    self.title_1:setText(GetS(1000087))
    self.title_2:setText(GetS(1000088))
    self.title_3:setText(GetS(1000089))
  end
end

function MiniUIActivateAccountView:showPopupMenu(obj, context, IDList, question, callback)
  if not self._pm then
    self._pm = self:createPopupMenu(self.btn_question_1)
  end
  if not self._pm then
    return
  end
  self:updatePopupMenu(self._pm, IDList, question, callback)
  self._pm:show(context:getSender(), DOWN_PopupDirection)
end

function MiniUIActivateAccountView:showSecPopupMenu(obj, context, IDList, question, callback)
  if not self._pm_sec then
    self._pm_sec = self:createPopupMenu(self.btn_question_2)
  end
  if not self._pm_sec then
    return
  end
  self:updatePopupMenu(self._pm_sec, IDList, question, callback)
  self._pm_sec:show(context:getSender(), UP_PopupDirection)
end

function MiniUIActivateAccountView:createPopupMenu(btn_question)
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

function MiniUIActivateAccountView:updatePopupMenu(popup_menu, IDList, question, callback)
  popup_menu:clearItems()
  for k, v in pairs(IDList) do
    if GetS(v) ~= question then
      GetInst("MiniUIEventDispatcher"):addEventListener(popup_menu:addItem(GetS(v)), UIEventType_ClickMenu, callback)
    end
  end
end

function MiniUIActivateAccountView:updateSucessText(textTitle, textInfo, showType)
  if showType == "MinilobbyRegister" then
    self.desc_0:setText(textTitle)
  elseif showType == "MinilobbySetting" then
    self.desc_0:setText(GetS(1000085))
  end
  self.desc_1:setText(textInfo.uin or "")
  self.desc_2:setText(textInfo.password or "")
  self.desc_3:setText(textInfo.question1 or "")
  self.desc_4:setText(textInfo.answer1 or "")
  self.desc_5:setText(textInfo.question2 or "")
  self.desc_6:setText(textInfo.answer2 or "")
end

function MiniUIActivateAccountView:updateUserNameRegSuccText(textInfo)
  local uidTxt = string.format("%s\239\188\154[color=#1b9a24]%s[/color]", "UID", getShortUin(textInfo.uin) or "")
  self.txt_userUID:setText(uidTxt)
  local userNameTxt = string.format("%s[color=#EE4242]%s[/color]", GetS(55479), textInfo.username)
  self.txt_registerUserName:setText(userNameTxt)
  local passwordTxt = string.format("%s[color=#EE4242]%s[/color]", GetS(55480), textInfo.password)
  self.txt_registerPswd:setText(passwordTxt)
end
