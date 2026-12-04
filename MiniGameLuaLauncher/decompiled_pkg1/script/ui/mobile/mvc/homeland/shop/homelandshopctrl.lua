local HomelandShopCtrl = Class("HomelandShopCtrl", ClassList.UIBaseCtrl)

function HomelandShopCtrl:Create(param)
  return ClassList.HomelandShopCtrl.new(param)
end

function HomelandShopCtrl:Init(param)
  self.define.title = GetS(41159)
  self.define.tabType = {
    None = 0,
    Furniture = 1,
    Blueprint = 2,
    Expand = 3,
    SeriesFurniture = 4,
    Pet = 5,
    DunHuang = 6,
    Block = 7
  }
  self.define.tabs = {
    {
      index = 7,
      tag = "HomelandShopBlock",
      bHide = false,
      nameID = 40001,
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      }
    },
    {
      index = 1,
      tag = "HomelandShopFurniture",
      bHide = false,
      nameID = 40301,
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      }
    },
    {
      index = 2,
      tag = "HomelandShopBlueprint",
      bHide = false,
      nameID = 40302,
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      }
    },
    {
      index = 3,
      tag = "HomelandShopExpand",
      bHide = false,
      nameID = 40303,
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      }
    },
    {
      index = 4,
      tag = "HomelandShopSeriesFurniture",
      bHide = false,
      nameID = 40304,
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      }
    },
    {
      index = 5,
      tag = "HomelandShopPet",
      bHide = false,
      nameID = 40305,
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      }
    },
    {
      index = 6,
      tag = "HomelandShopDunHuang",
      bHide = false,
      nameID = 40800,
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      }
    }
  }
end

function HomelandShopCtrl:Start()
  self.view:SetTitleText(self.define.title)
  self.view:HideHelpBtn()
  UITemplateBaseFuncMgr:registerFunc("HomelandShopCloseBtn", function()
    self:CloseBtnClicked()
  end)
  self.view:InitLeftPanel()
  self:Register()
end

function HomelandShopCtrl:Refresh()
  local incomingParam = self.model:GetIncomingParam() or {}
  local selectType = incomingParam.selectType or self.define.tabType.Block
  self.model:SetByKey("refreshFlag", false)
  self.view:SetMiniBeanText(AccountManager:getAccountData():getMiniBean())
  self.view:SetMiniCoinText(AccountManager:getAccountData():getMiniCoin())
  self.view:SetManorCoinText(GetInst("HomeLandDataManager"):GetMasterHomeCoin())
  self:ChangeTab(selectType)
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_TOP", "-", "view")
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_TOP", "MiniBean", "view", {
    standby1 = tostring(AccountManager:getAccountData():getMiniBean())
  })
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_TOP", "MiniCoin", "view", {
    standby1 = tostring(AccountManager:getAccountData():getMiniCoin())
  })
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_TOP", "HomelandCoin", "view", {
    standby1 = tostring(GetInst("HomeLandDataManager"):GetMasterHomeCoin())
  })
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_TOP", "Close", "view")
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_TAB", "-", "view")
  for k, v in ipairs(self.define.tabs) do
    if not v.bHide then
      standReportEvent("615", "MINI_MY_HOMELAND_SHOP_TAB", "AllTab", "view", {
        standby1 = v.tag
      })
    end
  end
end

function HomelandShopCtrl:Reset()
end

function HomelandShopCtrl:SetRefreshFlag(flag)
  self.model:SetByKey("refreshFlag", flag)
end

function HomelandShopCtrl:ClearCache()
  for i, v in pairs(self.define.tabs) do
    local aTag = v.tag
    if aTag then
      local tagCtrl = GetInst("UIManager"):GetCtrl(aTag)
      if tagCtrl and tagCtrl.ClearCache then
        tagCtrl:ClearCache()
      end
    end
  end
  self.model:ClearTabOpenList()
  self.model:SetCurTabType(self.define.tabType.None)
end

function HomelandShopCtrl:Register()
  self:AddGameEvent()
end

function HomelandShopCtrl:UpdateManorCoin()
  self.view:ShowManorCoinAnim()
  self.view:SetManorCoinText(GetInst("HomeLandDataManager"):GetMasterHomeCoin())
end

function HomelandShopCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniCoinChange, context)
    arg1 = GameEventType.MiniCoinChange
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.MiniBeanChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniBeanChange, context)
    arg1 = GameEventType.MiniBeanChange
    self:HandleEvent()
  end)
end

function HomelandShopCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if arg1 == "GIE_MINICOIN_CHANGE" then
    self.view:ShowMiniCoinAnim()
    self.view:SetMiniCoinText(AccountManager:getAccountData():getMiniCoin())
  elseif arg1 == "GIE_MINIBEAN_CHANGE" then
    self.view:ShowMiniBeanAnim()
    self.view:SetMiniBeanText(AccountManager:getAccountData():getMiniBean())
  end
end

function HomelandShopCtrl:CloseBtnClicked()
  local tabOpenList = self.model:GetTabOpenList()
  for k, v in pairs(tabOpenList) do
    local tabTag = self:GetTagByTabType(k)
    GetInst("UIManager"):Hide(tabTag)
    local tabCtrl = GetInst("UIManager"):GetCtrl(tabTag)
    if tabCtrl and tabCtrl.Hide then
      tabCtrl:Hide()
    end
  end
  self:ClearCache()
  GetInst("UIManager"):Close(self.define.uiName)
  if self.model:GetByKey("refreshFlag") then
    local param = self.model:GetIncomingParam()
    if param and param.callbackFunc then
      param.callbackFunc()
    end
  end
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_TOP", "Close", "click")
end

function HomelandShopCtrl:GetIdByTabType(tabType)
  for i, v in pairs(self.define.tabs) do
    if tabType == v.index then
      return i
    end
  end
  return 0
end

function HomelandShopCtrl:GetTagByTabType(tabType)
  for i, v in pairs(self.define.tabs) do
    if tabType == v.index then
      return v.tag
    end
  end
  return ""
end

function HomelandShopCtrl:ChangeTab(tabType, isBtnClick)
  local tabOpenList = self.model:GetTabOpenList()
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.None then
    local curTabTag = self:GetTagByTabType(curTabType)
    GetInst("UIManager"):Hide(curTabTag)
    local curTabCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
    if curTabCtrl and curTabCtrl.Hide then
      curTabCtrl:Hide()
    end
  end
  self.model:SetCurTabType(tabType)
  self.view:UpdateTab(tabType, isBtnClick)
  if tabType ~= self.define.tabType.None then
    local tabTag = self:GetTagByTabType(tabType)
    if not tabOpenList[tabType] then
      GetInst("UIManager"):Open(tabTag, {HomelandShopCtrl = self})
      self.model:AddTabToOpenList(tabType)
    else
      GetInst("UIManager"):Show(tabTag)
      local curTabCtrl = GetInst("UIManager"):GetCtrl(tabTag)
      if curTabCtrl and curTabCtrl.Show then
        curTabCtrl:Show()
      end
    end
  end
end

function HomelandShopCtrl:TabBtnClicked()
  local tabType = this:GetClientID()
  local curTabType = self.model:GetCurTabType()
  if tabType ~= curTabType then
    self:ChangeTab(tabType, true)
  end
  if self.define.tabs[tabType] then
    standReportEvent("615", "MINI_MY_HOMELAND_SHOP_TAB", "AllTab", "click", {
      standby1 = self.define.tabs[tabType].tag
    })
  end
end

function HomelandShopCtrl:MiniBeanBtnClicked()
  getglobal("BeanConvertFrame"):Show()
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_TOP", "MiniBean", "view", {
    standby1 = tostring(AccountManager:getAccountData():getMiniBean())
  })
end

function HomelandShopCtrl:MiniCoinBtnClicked(lastCtrl)
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.recharge, 7, nil, self.model:GetCurTabType())
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_TOP", "MiniCoin", "view", {
    standby1 = tostring(AccountManager:getAccountData():getMiniCoin())
  })
end
