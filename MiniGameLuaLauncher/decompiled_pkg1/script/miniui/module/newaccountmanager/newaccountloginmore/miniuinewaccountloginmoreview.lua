local MiniUINewAccountLoginMoreView = Class("MiniUINewAccountLoginMoreView")

function MiniUINewAccountLoginMoreView:onLoad()
  if not self.rootNode then
    return
  end
  self.closeBtn = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_return = self.rootNode:getChildByPath("frame.btn_return")
  self.c1Controller = self.rootNode:getController("c1")
  self.bt_login = self.rootNode:getChildByPath("btn_o")
  self.bt_password = self.rootNode:getChildByPath("n38")
  self.bt_question = self.rootNode:getChildByPath("n39")
  self.bt_wechat = self.rootNode:getChildByPath("n40")
  self.bt_qq = self.rootNode:getChildByPath("n41")
  self.bt_key = self.rootNode:getChildByPath("n53")
  self.input_uin = self.rootNode:getChildByPath("input_1")
  self.input_password = nil
  self.bt_forget = nil
  self.bt_eye = nil
  self.pop_menu = nil
  self.btn_policy_check = self.rootNode:getChild("btn_policy_check")
  self.policy_content = self.rootNode:getChild("policy_content")
  self.policy_frame = self.policy_content:getGroup()
end

function MiniUINewAccountLoginMoreView:init(param)
  self:updateLoginView(param)
  if GShowNewPolicyFrame and GShowNewPolicyFrame() then
    self.policy_frame:setVisible(true)
    self.btn_policy_check:setSelected(false)
    local txt = ns_version.new_policy.new_ui_tab.policyText
    self.policy_content:setText(txt)
  else
    self.policy_frame:setVisible(false)
  end
end

function MiniUINewAccountLoginMoreView:onRemove()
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

function MiniUINewAccountLoginMoreView:updateLoginView(data)
  if not data or not data.type then
    return
  end
  NewAccountHelper:RemoveAllViewEventListener(self.className)
  self:updateLoginLayout(data)
  self:resetView(data)
  self:updateLoginTypeLayout(data)
  self:updateSelectKeyItem(data.questionPassword.key)
  self:setPasswordDesensitization(true)
end

function MiniUINewAccountLoginMoreView:resetView(data)
  if data.type == NewAccountHelper.PASSWORD_TAG_NUMBER then
    self.bt_forget = self.rootNode:getChildByPath("n16")
    self.bt_eye = self.rootNode:getChildByPath("n33")
    self.input_password = self.rootNode:getChildByPath("input_2")
  elseif data.type == NewAccountHelper.PASSWORD_TAG_QUESTION then
    self.bt_forget = self.rootNode:getChildByPath("n54")
    self.bt_eye = self.rootNode:getChildByPath("n47")
    self.input_password = self.rootNode:getChildByPath("input_4")
  end
  if self.input_password then
    self.input_password:setText("")
  end
  if self.bt_forget then
    self.bt_forget:setTitle(GetS(120139))
  end
end

function MiniUINewAccountLoginMoreView:updateLoginLayout(data)
  if data.type == NewAccountHelper.PASSWORD_TAG_NUMBER then
    self.c1Controller:setSelectedIndex(0)
  elseif data.type == NewAccountHelper.PASSWORD_TAG_QUESTION then
    self.c1Controller:setSelectedIndex(1)
  end
end

function MiniUINewAccountLoginMoreView:updateLoginTypeLayout(data)
  if not data.switchs or not next(data.switchs) then
    return
  end
  self.bt_qq:setVisible(data.switchs[NewAccountHelper.ACCOUNT_TAG_QQ] or false)
  self.bt_wechat:setVisible(data.switchs[NewAccountHelper.ACCOUNT_TAG_WECHAT] or false)
end

function MiniUINewAccountLoginMoreView:updateSelectKeyItem(key)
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

function MiniUINewAccountLoginMoreView:showPopupMenu(obj, context, IDList, key, callback)
  if not self.pop_menu then
    self.pop_menu = self:createPopupMenu(self.bt_key)
  end
  if not self.pop_menu then
    return
  end
  self:updatePopupMenu(self.pop_menu, IDList, key, callback)
  self.pop_menu:show(context:getSender(), DOWN_PopupDirection)
end

function MiniUINewAccountLoginMoreView:createPopupMenu(bt_key)
  local popup_menu = PopupMenu:create("ui://AccountMgr/dropdown_accountlogin")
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
          bt_key:setSelected(false)
        end)
      end
    end)
  end
  return popup_menu
end

function MiniUINewAccountLoginMoreView:updatePopupMenu(popup_menu, IDList, key, callback)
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

function MiniUINewAccountLoginMoreView:updateItem(item, key)
  if item and key and type(key) == "number" and 0 < key then
    local txt = item:getChild("n100")
    if txt then
      txt:setText(GetS(key))
    end
  end
end

function MiniUINewAccountLoginMoreView:setItemColor(item, color)
  if item then
    local txt = item:getChild("n100")
    if txt then
      txt:setColor(color)
    end
  end
end

function MiniUINewAccountLoginMoreView:getInputUin()
  local uin = ""
  if self.input_uin then
    uin = self.input_uin:getText()
  end
  return uin
end

function MiniUINewAccountLoginMoreView:getInputPassword()
  local password = ""
  if self.input_password then
    password = self.input_password:getText()
  end
  return password
end

function MiniUINewAccountLoginMoreView:setPasswordDesensitization(bSure)
  if self.input_password then
    self.input_password:setPassword(bSure)
  end
end
