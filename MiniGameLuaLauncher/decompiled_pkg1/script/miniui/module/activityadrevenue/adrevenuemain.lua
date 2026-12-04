local AdRevenueMain = Class("AdRevenueMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("AdRevenueMain")

function AdRevenueMain:onLoad()
  print("AdRevenueMain:onLoad")
  if not self.rootNode then
    return
  end
  self.model = ClassList.AdRevenueModel:new()
  self.model:Init()
  self.view = ClassList.AdRevenueView:new()
  self.rootNode:SetFrameStrata(FS_HIGH)
  self.view.rootNode = self.rootNode
  self.view:OnLoad()
end

function AdRevenueMain:init(param)
  if not self.rootNode then
    return
  end
  self.model:SetIncomingParam(param)
  self.schedHandler = nil
  self:registerEventCallbacks()
end

function AdRevenueMain:onShow()
  self:setOperateUI(true)
  local info = self.model:GetIncomingParam()
  if info then
    self.view:UpdateUI(info)
  end
  local UI = self.view:GetAllUI()
  if UI and UI.PanelSmall and UI.PanelSmall.AdvertBtn then
    UI.PanelSmall.AdvertBtn:setGrayed(true)
    UI.PanelSmall.AdvertBtn:setTouchable(false)
    UI.PanelSmall.AdvertBtnTitle:setOutlineColor({
      r = 75,
      g = 75,
      b = 75
    })
  end
  if UI and UI.PanelBig and UI.PanelBig.AdvertBtn then
    UI.PanelBig.AdvertBtn:setGrayed(true)
    UI.PanelBig.AdvertBtn:setTouchable(false)
    UI.PanelBig.AdvertBtnTitle:setOutlineColor({
      r = 75,
      g = 75,
      b = 75
    })
  end
  GetInst("AdService"):GetAdInfo(36)
end

function AdRevenueMain:onHide()
  self:setOperateUI(false)
  self:unRegisterScheduler()
end

function AdRevenueMain:onRemove()
  self:setOperateUI(false)
end

function AdRevenueMain:registerEventCallbacks()
  local UI = self.view:GetAllUI()
  if UI.PanelSmall then
    if UI.PanelSmall.CloseBtn then
      GetInst("MiniUIEventDispatcher"):addEventListener(UI.PanelSmall.CloseBtn, UIEventType_Click, function(obj, context)
        GetInst("MiniUIManager"):CloseUI("AdRevenueMain")
      end)
    end
    if UI.PanelSmall.AdvertBtn then
      GetInst("MiniUIEventDispatcher"):addEventListener(UI.PanelSmall.AdvertBtn, UIEventType_Click, function(obj, context)
        OnReqWatchADRevenue(49)
        GetInst("MiniUIManager"):CloseUI("AdRevenueMain")
      end)
    end
  end
  if UI.PanelBig then
    if UI.PanelBig.CloseBtn then
      GetInst("MiniUIEventDispatcher"):addEventListener(UI.PanelBig.CloseBtn, UIEventType_Click, function(obj, context)
        self:OnNormalBtnClicked()
        GetInst("MiniUIManager"):CloseUI("AdRevenueMain")
      end)
    end
    if UI.PanelBig.AdvertBtn then
      GetInst("MiniUIEventDispatcher"):addEventListener(UI.PanelBig.AdvertBtn, UIEventType_Click, function(obj, context)
        OnReqWatchADRevenue(36)
        GetInst("MiniUIManager"):CloseUI("AdRevenueMain")
      end)
    end
    if UI.PanelBig.NormalBtn then
      GetInst("MiniUIEventDispatcher"):addEventListener(UI.PanelBig.NormalBtn, UIEventType_Click, function(obj, context)
        self:OnNormalBtnClicked(true)
      end)
    end
  end
  self:registerScheduler()
end

function AdRevenueMain:registerScheduler()
  self:unRegisterScheduler()
  self.schedHandler = GetInst("MiniUIScheduler"):regPrivate(self.rootNode, function()
    self:UpdataPackageTimer()
  end, 0, -1, 1, false)
end

function AdRevenueMain:unRegisterScheduler()
  if not self.schedHandler then
    return
  end
  GetInst("MiniUIScheduler"):unreg(self.schedHandler)
  self.schedHandler = nil
end

function AdRevenueMain:OnHelpBtnClicked()
  local UI = self.view:GetAllUI()
  if UI.n27:isVisible() then
    UI.n27:setVisible(false)
  else
    UI.n27:setVisible(true)
  end
end

function AdRevenueMain:OnNormalBtnClicked(isclick)
  local info = self.model:GetIncomingParam()
  if not info or not info.normal_reward then
    return
  end
  local isclick = isclick or false
  GetAdRevenueReward(1, 1, isclick, function(info)
    local adRevenueMain = GetInst("MiniUIManager"):GetUI("AdRevenueMain")
    if isclick and adRevenueMain and adRevenueMain.model then
      local param = adRevenueMain.model:GetIncomingParam()
      if param and param.normal_reward then
        param.normal_reward = nil
        adRevenueMain.model:SetIncomingParam(param)
        adRevenueMain.view:UpdateUI(param)
      end
    end
    local shopAdvertCtrl = GetInst("UIManager"):GetCtrl("ShopAdvert")
    if shopAdvertCtrl and shopAdvertCtrl.model then
      local param = shopAdvertCtrl.model:GetAccumulateInfo()
      if param and param.normal_reward then
        param.normal_reward = nil
        shopAdvertCtrl.model:SetAccumulateInfo(param)
      end
      setkv("ShowRedPoint_Advert", nil)
      shopAdvertCtrl:RefreshShopTabRedTag()
    end
  end)
end

function AdRevenueMain:UpdataPackageTimer()
  if not self.rootNode or not self.rootNode:isVisible() then
    return
  end
  local UI = self.view:GetAllUI()
  local info = self.model:GetIncomingParam()
  if not (info and UI and UI.PanelSmall) or not UI.PanelBig then
    return
  end
  local advertBtn = UI.PanelSmall.AdvertBtn
  local advertBtnTitle = UI.PanelSmall.AdvertBtnTitle
  local adEndtime = UI.PanelSmall.AdEndtime
  local report_id = 49
  if info.normal_reward and info.advert_reward then
    adEndtime = UI.PanelBig.AdEndtime
    advertBtn = UI.PanelBig.AdvertBtn
    advertBtnTitle = UI.PanelBig.AdvertBtnTitle
    report_id = 36
  end
  if adEndtime and info.left_time_ts and info.left_time_ts > getServerTime() then
    local tt = info.left_time_ts - getServerTime()
    local hour = math.floor(tt / 3600)
    local min = math.floor((tt - hour * 60) / 60)
    local sec = tt % 60
    local str = ""
    if 0 < hour then
      str = string.format("%02d:%02d:%02d", hour, min, sec)
    else
      str = string.format("%02d:%02d", min, sec)
    end
    str = string.format("[color=#e97a00]%s[/color]", str)
    adEndtime:setText(GetS(70807, str))
  else
    if info.normal_reward then
      self:OnNormalBtnClicked()
    end
    GetInst("MiniUIManager"):CloseUI("AdRevenueMain")
  end
  if advertBtn and advertBtn.isTouchable and not advertBtn:isTouchable() then
    local ad_info = GetInst("AdService"):GetAdInfoByPosId(36)
    if ad_info and ad_data_new.canShow(36, ad_info) then
      advertBtn:setGrayed(false)
      advertBtn:setTouchable(true)
      advertBtnTitle:setOutlineColor({
        r = 205,
        g = 95,
        b = 28
      })
      GetInst("AdService"):Ad_Show(36, function()
        StatisticsADNew("show", report_id, ad_info)
      end)
    else
      advertBtn:setGrayed(true)
      advertBtn:setTouchable(false)
      advertBtnTitle:setOutlineColor({
        r = 75,
        g = 75,
        b = 75
      })
    end
  end
end
