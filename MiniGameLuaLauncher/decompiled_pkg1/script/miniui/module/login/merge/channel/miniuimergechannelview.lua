local MiniUIMergeChannelView = Class("MiniUIMergeChannelView")

function MiniUIMergeChannelView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.btn_close = self.rootNode:getChildByPath("n24.n5")
  self.btn_login_mini = self.rootNode:getChild("n12")
  self.btn_login_mobile = self.rootNode:getChild("n15")
  self.btn_register = self.rootNode:getChild("n16")
  self.btn_login_mobile2 = self.rootNode:getChild("n18")
  self.list_entrence = self.rootNode:getChild("list_entrence")
  self.list_entrence:setVisible(false)
  threadpool:work(function()
    if GetInst("MiniUIManager"):IsShown("MiniUIMergeChannel") then
      threadpool:wait(0.5)
      if self then
        self:initLoginEntrence(self.list_entrence)
      end
    end
  end)
  self:registerEventCallbacks()
  print("btn_merge_login_entrance")
end

function MiniUIMergeChannelView:initLoginEntrence(list_entrence)
  local function handler(obj, method)
    return function(...)
      return method(obj, ...)
    end
  end
  
  local EntranceConfigs = {
    {
      ResPath = "ui://login/image/icon_facebook",
      CallFunc = handler(self.owner, self.owner.onClickFBLogin)
    },
    {
      ResPath = "ui://login/image/icon_google",
      CallFunc = handler(self.owner, self.owner.onClickGoogleLogin)
    },
    {
      ResPath = "ui://login/image/icon_apple",
      CallFunc = handler(self.owner, self.owner.onClickAppleLogin)
    }
  }
  
  local function createEntrence(list, type, idx)
    local config = EntranceConfigs[type]
    if not config then
      return
    end
    local item = list:addItemFromPool("ui://login/btn/btn_merge_login_entrance")
    item:setName("area_" .. tostring(type))
    item.areaIdx = idx
    local icon = item:getChild("icon")
    icon:setURL(config.ResPath)
    GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, config.CallFunc)
  end
  
  if LoginManager:IsSupportMergeSDK() then
    list_entrence:setVisible(true)
    local list = LoginManager:GetMergeSDKConfig().InnerConfigs
    for i, v in pairs(list) do
      createEntrence(list_entrence, v, i)
    end
  end
end

function MiniUIMergeChannelView:init()
  if self.closeBtn then
    if param and param.closeCan == false then
      self.closeBtn:setVisible(false)
    else
      self.closeBtn:setVisible(true)
    end
  end
end

function MiniUIMergeChannelView:showBtnIos(show)
  do return end
  self.btn_login_ios:setVisible(show)
end

function MiniUIMergeChannelView:showBtnWeChat(show)
  do return end
  self.btn_login_weixin:setVisible(show)
end

function MiniUIMergeChannelView:showBtnQQ(show)
  do return end
  self.btn_login_qq:setVisible(show)
end

function MiniUIMergeChannelView:showFindNewAccount(show)
  do return end
  self.btn_login_find:setVisible(show)
end

function MiniUIMergeChannelView:refreshLoginBtsPos()
  local bts = {
    self.btn_login_weixin,
    self.btn_login_qq,
    self.btn_login_ios
  }
  local posIndex = 1
  for index = 1, #bts do
    if bts[index] and bts[index]:isVisible() and self.login_bts_pos[posIndex] then
      bts[index]:setPosition(self.login_bts_pos[posIndex].x, self.login_bts_pos[posIndex].y)
      posIndex = posIndex + 1
    end
  end
end

function MiniUIMergeChannelView:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_close, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("MiniUIMergeChannel")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_login_mobile, UIEventType_Click, function(obj, context)
    self.owner:onClickMobileLogin()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_login_mini, UIEventType_Click, function(obj, context)
    self.owner:onClickMiniLogin()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_register, UIEventType_Click, function(obj, context)
    self.owner:onClickRegisterAccount()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_login_find, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("MiniUIMergeChannel")
    local param = {}
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_RECOVER, param)
  end)
end
