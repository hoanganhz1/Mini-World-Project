local MiniUIHomepageHonorView = Class("MiniUIHomepageHonorView")

function MiniUIHomepageHonorView:onLoad()
  if not self.rootNode then
    return
  end
  self.c1Controller = self.rootNode:getController("c1")
  self.btn_AccountLogin = self.rootNode:getChild("n5")
  self.btn_drop = self.rootNode:getChild("btn_drop")
  self.btn_account = self.rootNode:getChild("btn_account")
  self.btn_update = self.rootNode:getChild("btn_update")
  self.btn_language = self.rootNode:getChild("btn_language")
  self.btn_customerService = self.rootNode:getChild("btn_customer_service")
  self.text_inGame2 = self.rootNode:getChild("title_inGame2")
end

function MiniUIHomepageHonorView:init()
end

function MiniUIHomepageHonorView:updateSelectdIndex(index)
  index = 1
  self.c1Controller:setSelectedIndex(index or 0)
end

function MiniUIHomepageHonorView:showPopupMenu(obj, context, list, callback)
  if not self._pm then
    self._pm = self:createPopupMenu(self.btn_drop)
    self:updatePopupMenu(list, callback)
  end
  if not self._pm then
    return
  end
  self._pm:show(context:getSender(), UP_PopupDirection)
  if list and 0 < #list then
    standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "Switchuid", "view")
  end
end

function MiniUIHomepageHonorView:createPopupMenu(btn_drop)
  local popup_menu = PopupMenu:create("ui://login/popup_list")
  if popup_menu then
    popup_menu:retain()
    local list = popup_menu:getList()
    GetInst("MiniUIEventDispatcher"):addEventListener(list, UIEventType_Exit, function(obj, context)
      if btn_drop:isSelected() then
        threadpool:delay(0.2, function()
          btn_drop:setSelected(false)
        end)
        return
      end
    end)
  end
  return popup_menu
end

function MiniUIHomepageHonorView:updatePopupMenu(list, callback)
  self._pm:clearItems()
  for k, v in pairs(list) do
    local currentUin = v.Uin or 0
    local nickName = v.NickName or ""
    local text = tostring(currentUin)
    if nickName ~= "" then
      text = text .. "(" .. nickName .. ")"
    end
    
    local function _callback(obj, context)
      callback(obj, context, currentUin)
      standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "Switchuid", "click")
    end
    
    GetInst("MiniUIEventDispatcher"):addEventListener(self._pm:addItem(text), UIEventType_ClickMenu, _callback)
  end
  local list = self._pm:getList()
  list:setColumnCount(3)
  local item = list:addItemFromPool("ui://login/popup_item_login")
  if item then
    GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
      if LoginManager:InterruptPrivatePolicyCheck() then
        return
      end
      if not LoginManager:GoOfficialLink() then
        LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_SHOW, {closeCan = true})
      end
    end)
  end
end

function MiniUIHomepageHonorView:SetSdkLoginBtView(txt, bShow)
end

function MiniUIHomepageHonorView:EnableAccountManageBtShow(bShow)
  self.btn_account:setVisible(bShow)
end

function MiniUIHomepageHonorView:EnableLanguageBtShow(bShow)
  self.btn_language:setVisible(bShow)
end

function MiniUIHomepageHonorView:EnableUpdateBtShow(bShow)
  self.btn_update:setVisible(bShow)
end

function MiniUIHomepageHonorView:EnableAccountDropShow(bShow)
  self.btn_drop:setVisible(bShow)
end

function MiniUIHomepageHonorView:EnableLoginBtShow(bShow)
  self.btn_AccountLogin:setVisible(bShow)
  self.text_inGame2:setVisible(bShow)
end
