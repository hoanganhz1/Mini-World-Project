local MiniUINewAccountPWView = Class("MiniUINewAccountPWView")

function MiniUINewAccountPWView:onLoad()
  if not self.rootNode then
    return
  end
  self.data = {}
  self.closeBtn = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_return = self.rootNode:getChildByPath("frame.btn_return")
  self.c1Controller = self.rootNode:getController("c1")
  self.txt_title = self.rootNode:getChildByPath("title1")
  self.txt_password_set = self.rootNode:getChildByPath("n31")
  self.data.errTips = {
    self.rootNode:getChildByPath("n34"),
    self.rootNode:getChildByPath("n44")
  }
  self.data.errIcons = {
    self.rootNode:getChildByPath("n33"),
    self.rootNode:getChildByPath("n43")
  }
  self.bt_save = self.rootNode:getChildByPath("btn_o")
  self.bt_question_sel = self.rootNode:getChildByPath("n51")
  self.input_password_set = nil
  self.input_password_sure = nil
  self.txt_password_set_tips = nil
  self.pop_menu = nil
end

function MiniUINewAccountPWView:init(param)
  self:updateView(param)
end

function MiniUINewAccountPWView:onRemove()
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

function MiniUINewAccountPWView:updateView(data)
  if not (data and data.type) or not data.uin then
    return
  end
  self:updateViewLayout(data)
  self:resetContent(data)
  self:showErrorTips({})
end

function MiniUINewAccountPWView:updateViewLayout(data)
  if data.type == NewAccountHelper.PASSWORD_TAG_NUMBER then
    self.c1Controller:setSelectedIndex(0)
  elseif data.type == NewAccountHelper.PASSWORD_TAG_QUESTION then
    self.c1Controller:setSelectedIndex(1)
  end
end

function MiniUINewAccountPWView:resetContent(data)
  if data.type == NewAccountHelper.PASSWORD_TAG_NUMBER then
    self.txt_password_set_tips = self.rootNode:getChildByPath("n55")
    local tips = GetS(1112009)
    if data.feature == NewAccountHelper.PASSWORD_RESET then
      tips = GetS(1112053)
    end
    self.txt_password_set_tips:setText(string.format(tips, tostring(data.uin or 0)))
    self.input_password_set = self.rootNode:getChildByPath("input_1")
    local hint = string.format(GetS(1112015), tostring(NewAccountHelper.PASSWORD_NUMBER.MIN), tostring(NewAccountHelper.PASSWORD_NUMBER.MAX))
    self.input_password_set:setPrompt(hint)
    self.input_password_sure = self.rootNode:getChildByPath("input_2")
    self.btn_return:setVisible(true)
  elseif data.type == NewAccountHelper.PASSWORD_TAG_QUESTION then
    self.txt_password_set_tips = self.rootNode:getChildByPath("n32")
    self.txt_password_set_tips:setText(string.format(GetS(1112010), tostring(data.uin or 0)))
    self.input_password_set = nil
    self.input_password_sure = self.rootNode:getChildByPath("input_4")
    local hint = string.format(GetS(1112016), tostring(NewAccountHelper.PASSWORD_NUMBER.MIN))
    self.input_password_sure:setPrompt(hint)
    self.btn_return:setVisible(false)
  end
  if self.input_password_set then
    self.input_password_set:setText("")
  end
  if self.input_password_sure then
    self.input_password_sure:setText("")
  end
  if self.txt_title then
    if data.feature == NewAccountHelper.PASSWORD_SET then
      self.txt_title:setText(GetS(3071))
    elseif data.feature == NewAccountHelper.PASSWORD_RESET then
      self.txt_title:setText(GetS(1112052))
    else
      self.txt_title:setText(GetS(32121))
    end
  end
  self:setSaveBtStatus(false)
  self:updateItem(self.rootNode, 9016)
  self:setItemColor(self.rootNode, {
    r = 181,
    g = 181,
    b = 188
  })
end

function MiniUINewAccountPWView:showErrorTips(stringHints)
  stringHints = stringHints or {}
  local targetErrObj, targetIconObj
  for index = 1, #self.data.errTips do
    targetErrObj = self.data.errTips[index]
    targetIconObj = self.data.errIcons[index]
    if stringHints[index] then
      if targetErrObj then
        targetErrObj:setVisible(true)
        targetErrObj:setText(stringHints[index])
      end
      if targetIconObj then
        targetIconObj:setVisible(true)
      end
    else
      if targetErrObj then
        targetErrObj:setVisible(false)
      end
      if targetIconObj then
        targetIconObj:setVisible(false)
      end
    end
  end
end

function MiniUINewAccountPWView:updateSelectKeyItem(key)
  self:updateItem(self.rootNode, key)
  self:setItemColor(self.rootNode, {
    r = 70,
    g = 71,
    b = 80
  })
end

function MiniUINewAccountPWView:showPopupMenu(obj, context, IDList, key, callback)
  if not self.pop_menu then
    self.pop_menu = self:createPopupMenu(self.bt_question_sel)
  end
  if not self.pop_menu then
    return
  end
  self:updatePopupMenu(self.pop_menu, IDList, key, callback)
  self.pop_menu:show(context:getSender(), DOWN_PopupDirection)
end

function MiniUINewAccountPWView:createPopupMenu(bt_key)
  local popup_menu = PopupMenu:create("ui://AccountMgr/dropdown_accountlogin")
  if popup_menu then
    popup_menu:retain()
    popup_menu:getContentPane():setWidth(bt_key:getWidth())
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

function MiniUINewAccountPWView:updatePopupMenu(popup_menu, IDList, key, callback)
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

function MiniUINewAccountPWView:updateItem(item, key)
  if item and key and type(key) == "number" and 0 < key then
    local txt = item:getChild("n100")
    if txt then
      txt:setText(GetS(key))
    end
  end
end

function MiniUINewAccountPWView:setItemColor(item, color)
  if item then
    local txt = item:getChild("n100")
    if txt then
      txt:setColor(color)
    end
  end
end

function MiniUINewAccountPWView:getInputPasswordText()
  local input1, input2
  if self.input_password_set then
    input1 = self.input_password_set:getText()
  end
  if self.input_password_sure then
    input2 = self.input_password_sure:getText()
  end
  return input1, input2
end

function MiniUINewAccountPWView:setSaveBtStatus(bEnable)
  if not self.bt_save then
    return
  end
  if not bEnable then
    self.bt_save:setTouchable(false)
    self.bt_save:getChild("n0"):setGrayed(true)
  else
    self.bt_save:setTouchable(true)
    self.bt_save:getChild("n0"):setGrayed(false)
  end
end
