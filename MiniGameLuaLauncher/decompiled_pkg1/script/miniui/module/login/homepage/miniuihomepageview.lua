local MiniUIHomepageView = Class("MiniUIHomepageView")

function MiniUIHomepageView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.showBtnCleanupCtl = self.rootNode:getController("show_btn_cleanup")
  self.showBtnAgeCtl = self.rootNode:getController("show_btn_age")
  self.btn_clean_cache = self.rootNode:getChild("btn_clean_cache")
  self.img_age_tip = self.rootNode:getChild("n7")
  self.c1Controller = self.rootNode:getController("c1")
  self.btn_AccountLogin = self.rootNode:getChild("n5")
  self.btn_VisitorLogin = self.rootNode:getChild("btn_fullScene")
  self.btn_drop = self.rootNode:getChild("btn_drop")
  self.btn_account = self.rootNode:getChild("btn_account")
  self.btn_update = self.rootNode:getChild("btn_update")
  self.btn_language = self.rootNode:getChild("btn_language")
  self.btn_customerService = self.rootNode:getChild("btn_customer_service")
  self.btn_net_analyze = self.rootNode:getChild("btn_net_analyze")
  self.btn_net_analyze_title = self.btn_net_analyze:getChild("title")
  self.text_inGame1 = self.rootNode:getChild("title_inGame1")
  self.text_inGame2 = self.rootNode:getChild("title_inGame2")
  self.btn_standmode = self.rootNode:getChild("n35")
  self.richtext_privacy = self.rootNode:getChild("richtext_privacy")
  self.btn_official_website = self.rootNode:getChild("btn_official_website")
  self.btn_net_analyze:setVisible(false)
  self.list_entrence = self.rootNode:getChild("list_entrence")
  self.list_entrence:setVisible(false)
  local googlePlayPrivacyConfirm = getkv("googlePlayPrivacyConfirm", nil, 1)
  if GetClientInfo():getApiId() == 303 or GetClientInfo():isAndroid() and self:GetAbTestResult() then
    if googlePlayPrivacyConfirm ~= 1 then
      self:setPrivacyVisible(true)
      local packageStr = GetS(50388) .. " <a href='event:Not_important'>" .. GetS(50389) .. "</a>"
      self.richtext_privacy:setText(packageStr)
    else
      self.richtext_privacy:setVisible(false)
    end
  else
    self.richtext_privacy:setVisible(false)
  end
  self.item_account_list = {}
  self.is_show_account_list = false
  if get_game_lang() == gb_enumLang.LANGUAGE_JPN then
    local txtStandModeTitle = self.btn_standmode:getChild("title")
    local txtNetTitle = self.btn_net_analyze:getChild("title")
    local txtServiceTitle = self.btn_customerService:getChild("title")
    local txtAccountTitle = self.btn_account:getChild("title")
    txtStandModeTitle:setFontSize(11)
    txtNetTitle:setFontSize(11)
    txtServiceTitle:setFontSize(11)
    txtAccountTitle:setFontSize(11)
  end
  self.btn_official_website:setVisible(IS_NewWeGame_Client())
end

function MiniUIHomepageView:GetAbTestResult()
  return InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("getABTestResult"):setSignature("()Z"):build():invokeStatic():getBoolean()
end

function MiniUIHomepageView:init()
  self.showBtnAgeCtl:setSelectedIndex(0)
  self:setCleanupBtnVisible(false)
end

function MiniUIHomepageView:setCleanupBtnVisible(bVisible)
  self.showBtnCleanupCtl:setSelectedIndex(bVisible and 1 or 0)
end

function MiniUIHomepageView:clearAccountItems()
  self.item_account_list = {}
end

function MiniUIHomepageView:updateSelectdIndex(index)
  index = 1
  self.c1Controller:setSelectedIndex(index or 0)
end

function MiniUIHomepageView:showPopupMenu(obj, context, list, callback)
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

function MiniUIHomepageView:createPopupMenu(btn_drop)
  local popup_menu
  if LoginManager:IsSupportMergeSDK() then
    popup_menu = PopupMenu:create("ui://login/merge_popup_list")
  else
    popup_menu = PopupMenu:create("ui://login/popup_list")
  end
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

function MiniUIHomepageView:updatePopupMenu(list, callback)
  self:displayAccountPopupMenu(list, callback)
  local uiList = self._pm:getList()
  uiList:setColumnCount(3)
  local item = uiList:addItemFromPool("ui://login/popup_item_login")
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
  if LoginManager:IsSupportMergeSDK() then
    local item = uiList:addItemFromPool("ui://login/popup_merge_delete_item")
    if item then
      GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
        self.owner:onReadyDeleteMode()
      end)
    end
    self.item_ready_delete = item
  end
end

function MiniUIHomepageView:SetSdkLoginBtView(txt, bShow)
end

function MiniUIHomepageView:EnableAccountManageBtShow(bShow)
  self.btn_account:setVisible(bShow)
end

function MiniUIHomepageView:EnableLanguageBtShow(bShow)
  self.btn_language:setVisible(bShow)
end

function MiniUIHomepageView:EnableUpdateBtShow(bShow)
  self.btn_update:setVisible(bShow)
end

function MiniUIHomepageView:EnableAccountDropShow(bShow)
  self.is_show_account_list = bShow
  self.btn_drop:setVisible(bShow)
end

function MiniUIHomepageView:EnableLoginBtShow(bShow)
  self.btn_AccountLogin:setVisible(bShow)
  self.text_inGame2:setVisible(bShow)
end

function MiniUIHomepageView:EnableVisitorLoginBtShow(bShow)
  self.btn_VisitorLogin:setVisible(bShow)
  self.text_inGame1:setVisible(bShow)
end

function MiniUIHomepageView:initLoginEntrence(list_entrence)
  list_entrence = list_entrence or self.list_entrence
  
  local function handler(obj, method)
    return function(...)
      return method(obj, ...)
    end
  end
  
  local EntranceConfigs = {
    {
      ResPath = "ui://login/image/merge/btn_fb_login",
      CallFunc = handler(self.owner, self.owner.onClickFBLogin)
    },
    {
      ResPath = "ui://login/image/merge/btn_google_login",
      CallFunc = handler(self.owner, self.owner.onClickGoogleLogin)
    },
    {
      ResPath = "ui://login/image/merge/btn_apple_login",
      CallFunc = handler(self.owner, self.owner.onClickAppleLogin)
    }
  }
  
  local function createEntrence(list, type, idx)
    local config = EntranceConfigs[type]
    if not config then
      return
    end
    local item = list:addItemFromPool("ui://login/btn/btn_merge_login_entrance2")
    item:setName("area_" .. tostring(type))
    item.areaIdx = idx
    local icon = item:getChild("icon")
    icon:setURL(config.ResPath)
    GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, config.CallFunc)
  end
  
  if LoginManager:IsSupportMergeSDK() then
    list_entrence:setVisible(true)
    if LoginManager:GetMergeSDKConfig() then
      local list = LoginManager:GetMergeSDKConfig().OutterConfigs
      for i, v in pairs(list) do
        createEntrence(list_entrence, v, i)
      end
    end
  end
end

function MiniUIHomepageView:setPrivacyVisible(isshow)
  self.richtext_privacy:setVisible(isshow)
end

function MiniUIHomepageView:displayDefaultAccount(accountInfo, owner)
  self.owner = self.owner or owner
  local currentUin = accountInfo.Uin or 0
  local nickName = accountInfo.NickName or ""
  local text = tostring(currentUin)
  if nickName ~= "" then
    text = text .. "(" .. nickName .. ")"
  end
  local icon = self.btn_drop:getChild("icon")
  local displayInfo = self.owner.model:getAccountDisplayInfo(accountInfo)
  if displayInfo then
    if icon then
      icon:setWidth(50)
      icon:setVisible(true)
      icon:setURL(displayInfo.iconUrl)
    end
    self.btn_drop:setText(displayInfo.name)
  else
    if icon then
      icon:setWidth(0)
      icon:setVisible(false)
    end
    self.btn_drop:setText(text)
  end
end

function MiniUIHomepageView:displayAccountPopupMenu(list, callback)
  self:clearAccountItems()
  self._pm:clearItems()
  local uiList = self._pm:getList()
  for k, v in pairs(list) do
    print("\232\129\154\229\144\136\230\181\139\232\175\149>>saving account=", v)
    local currentUin = v.Uin or 0
    local nickName = v.NickName or ""
    local text = tostring(currentUin)
    if nickName ~= "" then
      text = text .. "(" .. nickName .. ")"
    end
    local item
    if LoginManager:IsSupportMergeSDK() then
      item = uiList:addItemFromPool("ui://login/btn/drop_merge_login_homepage_item")
      item.uin = v.Uin
      local btn_delete = item:getChild("btn_delete")
      if btn_delete then
        btn_delete.uin = v.Uin
        btn_delete:setVisible(false)
        local thiz = self
        GetInst("MiniUIEventDispatcher"):addEventListener(btn_delete, UIEventType_Click, function(obj, context)
          thiz.owner:onReadyDeleteAccount(obj.uin)
        end)
      end
      table.insert(self.item_account_list, item)
    else
      item = uiList:addItemFromPool("ui://login/btn/drop_login_homepage_item")
    end
    local title = item:getChild("title")
    local icon = item:getChild("icon")
    local displayInfo = self.owner.model:getAccountDisplayInfo(v)
    if not displayInfo then
      if title then
        title:setText(text)
      end
      if icon then
        icon:setWidth(0)
        icon:setVisible(false)
      end
    else
      if title then
        title:setText(displayInfo.name)
      end
      if icon then
        icon:setWidth(50)
        icon:setVisible(true)
        icon:setURL(displayInfo.iconUrl)
      end
    end
    
    local function _callback(obj, context)
      callback(obj, context, currentUin)
      standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "Switchuid", "click")
    end
    
    GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_ClickMenu, _callback)
  end
end

function MiniUIHomepageView:updateDisplay(ui_info)
  if not ui_info then
    return
  end
  if ui_info.delete_account_mode then
    for i, v in ipairs(self.item_account_list) do
      local btn_delete = v:getChild("btn_delete")
      if btn_delete then
        btn_delete:setVisible(ui_info.delete_account_mode.is_account_delete and true or false)
      end
    end
    if self.item_ready_delete then
      local text_title = self.item_ready_delete:getChild("title")
      if ui_info.delete_account_mode.is_account_delete then
        text_title:setText(GetS(3777))
      else
        text_title:setText(GetS(35561))
      end
    end
    if ui_info.delete_account_mode.target_uin then
      for idx = #self.item_account_list, 1, -1 do
        local item = self.item_account_list[idx]
        if item.uin and item.uin == ui_info.delete_account_mode.target_uin then
          item:removeFromParent()
          table.remove(self.item_account_list, idx)
        end
      end
    end
  end
end
