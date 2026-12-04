local MiniUINewAccountLoginSwitchView = Class("MiniUINewAccountLoginSwitchView")

function MiniUINewAccountLoginSwitchView:onLoad()
  if not self.rootNode then
    return
  end
  self.closeBtn = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_return = self.rootNode:getChildByPath("frame.btn_return")
  self.bt_login = self.rootNode:getChildByPath("btn_o")
  self.bt_more_login = self.rootNode:getChildByPath("n16")
  self.btn_sel_item = self.rootNode:getChildByPath("btn_question_1")
  self.btn_sel_item_arrow = self.btn_sel_item:getChild("n8")
  self.pop_menu = nil
end

function MiniUINewAccountLoginSwitchView:onRemove()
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

function MiniUINewAccountLoginSwitchView:init(param)
  self:updateView(param)
end

function MiniUINewAccountLoginSwitchView:updateView(param)
  NewAccountHelper:RemoveAllViewEventListener(self.className)
  self:refreshSelItem(param.current)
  self.btn_sel_item:setSelected(false)
end

function MiniUINewAccountLoginSwitchView:refreshSelItem(param)
  self:updateItem(self.rootNode, param)
end

function MiniUINewAccountLoginSwitchView:showPopupMenu(obj, context, list, selCallback, delCallback)
  if not self.pop_menu then
    self.pop_menu = self:createPopupMenu(self.btn_sel_item)
  end
  self:updatePopupMenu(list, selCallback, delCallback)
  if not self.pop_menu then
    return
  end
  self.pop_menu:show(context:getSender(), DOWN_PopupDirection)
end

function MiniUINewAccountLoginSwitchView:createPopupMenu(btn_drop)
  local popup_menu = PopupMenu:create("ui://AccountMgr/dropdown_accountswitch")
  if popup_menu then
    popup_menu:retain()
    popup_menu:getContentPane():SetFrameStrata(self.rootNode:GetFrameStrata())
    popup_menu:getContentPane():SetFrameLevel(self.rootNode:GetFrameLevel())
    popup_menu:getList():SetFrameStrata(self.rootNode:GetFrameStrata())
    popup_menu:getList():SetFrameLevel(self.rootNode:GetFrameLevel())
    local list = popup_menu:getList()
    NewAccountHelper:addViewEventListener(self.className, list, UIEventType_Exit, function(obj, context)
      if btn_drop:isSelected() then
        threadpool:delay(0.2, function()
          if not tolua.isnull(btn_drop) then
            btn_drop:setSelected(false)
          end
        end)
      end
    end)
  end
  return popup_menu
end

function MiniUINewAccountLoginSwitchView:updatePopupMenu(list, selCallback, delCallback)
  self.pop_menu:clearItems()
  for k, v in pairs(list) do
    local bt_item = self.pop_menu:addItem("")
    self:updateItem(bt_item, v, delCallback)
    NewAccountHelper:addViewEventListener(self.className, bt_item, UIEventType_ClickMenu, function(obj, context)
      if selCallback then
        selCallback(obj, context, v)
      end
    end)
  end
end

function MiniUINewAccountLoginSwitchView:updateItem(bt, data, delCallback)
  if bt then
    local iconBg = bt:getChild("iconBkg")
    local icon = bt:getChild("icon")
    local name = bt:getChild("n43")
    local uin = bt:getChild("n44")
    local delBt = bt:getChild("n46")
    if iconBg then
    end
    local iconName = NewAccountHelper:GetItemIconUV(data)
    if icon and string.len(iconName) > 0 then
      icon:setURL("ui://common/common_icon0/" .. iconName)
    end
    if name then
      name:setText(data.NickName or "")
    end
    if uin then
      uin:setText(tostring(data.Uin or 0))
    end
    if delBt then
      if data.bCurLoginStatus then
        delBt:setVisible(false)
      else
        delBt:setVisible(true)
        NewAccountHelper:addViewEventListener(self.className, delBt, UIEventType_TouchBegin, function(obj, context)
          context:preventDefault()
          context:stopPropagation()
        end)
        NewAccountHelper:addViewEventListener(self.className, delBt, UIEventType_Click, function(obj, context)
          if delCallback then
            delCallback(obj, context, data)
          end
          context:stopPropagation()
        end)
      end
    end
  end
end
