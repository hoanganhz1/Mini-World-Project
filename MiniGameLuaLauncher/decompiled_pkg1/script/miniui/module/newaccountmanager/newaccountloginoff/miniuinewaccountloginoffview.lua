local MiniUINewAccountLoginOffView = Class("MiniUINewAccountLoginOffView")

function MiniUINewAccountLoginOffView:onLoad()
  if not self.rootNode then
    return
  end
  self.closeBtn = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_return = self.rootNode:getChildByPath("frame.btn_return")
  self.c1Controller = self.rootNode:getController("c1")
  self.bt_sure = nil
  self.bt_agreement_check = nil
  self.bt_agreement_content = nil
  self.bt_eye = nil
  self.bt_key = nil
  self.bt_number_password = nil
  self.bt_question_password = nil
  self.txt_uin = nil
  self.input_key = nil
  self.input_password = nil
  self.input_agree_txt = nil
  self.text_reason_1 = self.rootNode:getChildByPath("n134")
  self.text_reason_2 = self.rootNode:getChildByPath("n141")
  self.pop_menu = nil
end

function MiniUINewAccountLoginOffView:init(param)
  self:updateView(param)
end

function MiniUINewAccountLoginOffView:onRemove()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
  if self.pop_menu then
    local contentPane = self.pop_menu:getContentPane()
    if contentPane and contentPane:getParent() then
      contentPane:getParent():hidePopup(contentPane)
    end
    self.pop_menu:release()
    self.pop_menu = nil
  end
end

function MiniUINewAccountLoginOffView:updateView(data)
  NewAccountHelper:RemoveAllViewEventListener(self.className)
  if not data or not data.type then
    return
  end
  self:updateLayout(data)
  self:resetView(data)
  self:updateSelectKeyItem(data.questionPassword.key)
  self:setPasswordDesensitization(true)
end

function MiniUINewAccountLoginOffView:resetView(data)
  self:setReturnVisible(true)
  if data.type == NewAccountHelper.LOGIN_OFF_SURE then
    self.bt_sure = self.rootNode:getChildByPath("n1")
    self.bt_agreement_check = self.rootNode:getChildByPath("n39")
    self.bt_agreement_content = self.rootNode:getChildByPath("n40")
    self.txt_uin = nil
    self.input_key = nil
    self.input_password = nil
    self.bt_eye = nil
    self.input_agree_txt = nil
    self.bt_key = nil
    self.bt_number_password = nil
    self.bt_question_password = nil
    self:refreshTxt(self.rootNode:getChildByPath("n35"), 1)
    self:refreshTxt(self.rootNode:getChildByPath("n37"), 2)
  elseif data.type == NewAccountHelper.LOGIN_OFF_FAIL then
    self:setReturnVisible(false)
    self.bt_sure = self.rootNode:getChildByPath("n49")
    self.bt_agreement_check = self.rootNode:getChildByPath("n50")
    self.bt_agreement_content = self.rootNode:getChildByPath("n51")
    self.txt_uin = nil
    self.input_key = nil
    self.input_password = nil
    self.bt_eye = nil
    self.input_agree_txt = nil
    self.bt_key = nil
    self.bt_number_password = nil
    self.bt_question_password = nil
  elseif data.type == NewAccountHelper.LOGIN_OFF_PW_NUMBER then
    self.bt_sure = self.rootNode:getChildByPath("n64")
    self.bt_agreement_check = self.rootNode:getChildByPath("n65")
    self.bt_agreement_content = self.rootNode:getChildByPath("n66")
    self.txt_uin = self.rootNode:getChildByPath("input_1")
    self.input_key = nil
    self.input_password = self.rootNode:getChildByPath("input_2")
    self.bt_eye = self.rootNode:getChildByPath("n77")
    self.input_agree_txt = self.rootNode:getChildByPath("input_3")
    self.bt_key = nil
    self.bt_number_password = self.rootNode:getChildByPath("n87")
    self.bt_question_password = self.rootNode:getChildByPath("n88")
  elseif data.type == NewAccountHelper.LOGIN_OFF_PW_QUESTION then
    self.bt_sure = self.rootNode:getChildByPath("n119")
    self.bt_agreement_check = self.rootNode:getChildByPath("n120")
    self.bt_agreement_content = self.rootNode:getChildByPath("n121")
    self.txt_uin = self.rootNode:getChildByPath("input_6")
    self.input_key = self.rootNode:getChildByPath("input_7")
    self.input_password = self.rootNode:getChildByPath("input_4")
    self.bt_eye = self.rootNode:getChildByPath("n102")
    self.input_agree_txt = self.rootNode:getChildByPath("input_5")
    self.bt_key = self.rootNode:getChildByPath("n126")
    self.bt_number_password = self.rootNode:getChildByPath("n110")
    self.bt_question_password = self.rootNode:getChildByPath("n111")
  end
  if self.txt_uin then
    self.txt_uin:setText(tostring(data.uin or 0))
  end
  if self.input_password then
    self.input_password:setText("")
  end
  if self.input_agree_txt then
    self.input_agree_txt:setText("")
  end
end

function MiniUINewAccountLoginOffView:updateLayout(data)
  if data.type == NewAccountHelper.LOGIN_OFF_SURE then
    self.c1Controller:setSelectedIndex(0)
  elseif data.type == NewAccountHelper.LOGIN_OFF_FAIL then
    self.c1Controller:setSelectedIndex(1)
  elseif data.type == NewAccountHelper.LOGIN_OFF_PW_NUMBER then
    self.c1Controller:setSelectedIndex(2)
  elseif data.type == NewAccountHelper.LOGIN_OFF_PW_QUESTION then
    self.c1Controller:setSelectedIndex(3)
  end
end

function MiniUINewAccountLoginOffView:updateSelectKeyItem(key)
  if 0 < key then
    self:updateItem(self.rootNode, key)
    self:setItemColor(self.rootNode, {
      r = 70,
      g = 71,
      b = 80
    })
  else
    self:updateItem(self.rootNode, 9016)
    self:setItemColor(self.rootNode, {
      r = 181,
      g = 181,
      b = 188
    })
  end
end

function MiniUINewAccountLoginOffView:refreshFailReason(data)
  local index = 1
  
  local function setTxtVisible(txt, bVisible)
    if txt then
      local group = txt:getGroup()
      if group then
        group:setVisible(bVisible)
        if group:isVisible() then
          self:refreshTxt(txt, index)
          index = index + 1
        end
      end
    end
  end
  
  setTxtVisible(self.text_reason_1, not data.safeSt)
  setTxtVisible(self.text_reason_2, data.balanceSt)
end

function MiniUINewAccountLoginOffView:refreshTxt(title, index)
  if title then
    local txt = title:getText()
    if title then
      title:setText(tostring(index) .. "." .. txt)
    end
  end
end

function MiniUINewAccountLoginOffView:showPopupMenu(obj, context, IDList, key, callback)
  if not self.pop_menu then
    self.pop_menu = self:createPopupMenu(self.bt_key)
  end
  if not self.pop_menu then
    return
  end
  self:updatePopupMenu(self.pop_menu, IDList, key, callback)
  self.pop_menu:show(context:getSender(), DOWN_PopupDirection)
end

function MiniUINewAccountLoginOffView:createPopupMenu(bt_key)
  local popup_menu = PopupMenu:create("ui://AccountMgr/dropdown_logout")
  if popup_menu then
    popup_menu:retain()
    popup_menu:getContentPane():SetFrameStrata(self.rootNode:GetFrameStrata())
    popup_menu:getContentPane():SetFrameLevel(self.rootNode:GetFrameLevel())
    popup_menu:getList():SetFrameStrata(self.rootNode:GetFrameStrata())
    popup_menu:getList():SetFrameLevel(self.rootNode:GetFrameLevel())
    local list = popup_menu:getList()
    NewAccountHelper:addViewEventListener(self.className, list, UIEventType_Exit, function(obj, context)
      if bt_key:isSelected() then
        threadpool:delay(0.2, function()
          if not tolua.isnull(bt_key) then
            bt_key:setSelected(false)
          end
        end)
      end
    end)
  end
  return popup_menu
end

function MiniUINewAccountLoginOffView:updatePopupMenu(popup_menu, IDList, key, callback)
  popup_menu:clearItems()
  for k, v in pairs(IDList) do
    if v ~= key then
      local item = self.pop_menu:addItem("")
      self:updateItem(item, v)
      item:setCustomData({
        key = tonumber(v)
      })
      NewAccountHelper:addViewEventListener(self.className, item, UIEventType_ClickMenu, callback)
    end
  end
end

function MiniUINewAccountLoginOffView:updateItem(item, key)
  if item and key and type(key) == "number" and 0 < key then
    local txt = item:getChild("input_7")
    if txt then
      txt:setText(GetS(key))
    end
  end
end

function MiniUINewAccountLoginOffView:setItemColor(item, color)
  if item then
    local txt = item:getChild("input_7")
    if txt then
      txt:setColor(color)
    end
  end
end

function MiniUINewAccountLoginOffView:setPasswordDesensitization(bSure)
  if self.input_password then
    self.input_password:setPassword(bSure)
  end
end

function MiniUINewAccountLoginOffView:isAgreeLoginOffAgrement()
  if self.bt_agreement_check then
    return self.bt_agreement_check:isSelected()
  end
  return false
end

function MiniUINewAccountLoginOffView:getAgreeTxt()
  if self.input_agree_txt then
    return self.input_agree_txt:getText()
  end
  return ""
end

function MiniUINewAccountLoginOffView:getInputPassword()
  if self.input_password then
    return self.input_password:getText()
  end
  return ""
end

function MiniUINewAccountLoginOffView:setReturnVisible(bVisible)
  if self.btn_return then
    self.btn_return:setVisible(bVisible)
  end
end
