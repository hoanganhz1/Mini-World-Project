local ActivityTriggerMain = Class("ActivityTriggerMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("ActivityTriggerMain")

function ActivityTriggerMain:onLoad()
  print("ActivityTriggerMain:onLoad")
  if not self.rootNode then
    return
  end
  self.model = ClassList.ActivityTriggerModel:new()
  self.view = ClassList.ActivityTriggerView:new()
  self.rootNode:SetFrameStrata(FS_HIGH)
  self.view.rootNode = self.rootNode
  self.view:OnLoad()
end

function ActivityTriggerMain:init(param)
  if not self.rootNode then
    return
  end
  self.model:ResetModel(param)
  self.schedHandler = nil
  self:registerEventCallbacks()
end

function ActivityTriggerMain:onShow()
  self:setOperateUI(true)
  self:UpdateMain(true)
  self.view:UpdateBg()
end

function ActivityTriggerMain:UpdateMain(isFirstOpen)
  local resDef = GetActivityTriggerConfig("gift_list")
  local idList = self.model:GetPackageIdList()
  if resDef and idList and next(idList) then
    local UI = self.view:GetAllUI()
    UI.n27:setVisible(false)
    self.view:UpdateTabUI(resDef, idList, isFirstOpen)
    local id = idList[1].id
    standReportEvent(9916, "SURPRISE_PAGE", "-", "view", {standby1 = id})
    standReportEvent(9916, "SURPRISE_PAGE", "Close", "view", {standby1 = id})
    standReportEvent(9916, "SURPRISE_LIFT_LIST", "-", "view")
    UI.TabController:setSelectedIndex(0)
    self.model:SetCurPackageId(id)
    local info = GetActivityTriggerConfigByIndex(id)
    if info and info.gift and info.prices_id and info.prices then
      self.view:UpdateItemUI(id, info)
    end
  end
end

function ActivityTriggerMain:onHide()
  self:setOperateUI(false)
end

function ActivityTriggerMain:onRemove()
  self:setOperateUI(false)
end

function ActivityTriggerMain:registerEventCallbacks()
  local UI = self.view:GetAllUI()
  GetInst("MiniUIEventDispatcher"):addEventListener(UI.CloseBtn, UIEventType_Click, function(obj, context)
    local id = 0
    local UI = self.view:GetAllUI()
    local cindex = UI.TabController:getSelectedIndex()
    if 0 <= cindex and cindex <= 4 then
      id = self.model:GetPackageIdByIndex(cindex + 1)
    end
    standReportEvent(9916, "SURPRISE_PAGE", "Close", "click", {standby1 = id})
    GetInst("MiniUIManager"):CloseUI("ActivityTriggerMain")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(UI.HelpBtn, UIEventType_Click, function(obj, context)
    self:OnHelpBtnClicked(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(UI.BuyBtn, UIEventType_Click, function(obj, context)
    self:BuyPackageLogicHandle()
  end)
  for _, value in ipairs(UI.TabGroup) do
    GetInst("MiniUIEventDispatcher"):addEventListener(value.Tab, UIEventType_Click, function(obj, context)
      self:OnTabBtnClicked(obj, context)
    end)
  end
  self:registerScheduler()
end

function ActivityTriggerMain:unRegister()
end

function ActivityTriggerMain:registerScheduler()
  self:unRegisterScheduler()
  self.schedHandler = GetInst("MiniUIScheduler"):regPrivate(self.rootNode, function()
    self:UpdataPackageTimer()
  end, 0, -1, 1, false)
end

function ActivityTriggerMain:unRegisterScheduler()
  if not self.schedHandler then
    return
  end
  GetInst("MiniUIScheduler"):unreg(self.schedHandler)
  self.schedHandler = nil
end

function ActivityTriggerMain:OnHelpBtnClicked()
  local UI = self.view:GetAllUI()
  if UI.n27:isVisible() then
    UI.n27:setVisible(false)
  else
    UI.n27:setVisible(true)
  end
end

function ActivityTriggerMain:OnTabBtnClicked(obj, context)
  if not self.model:GetIncomingParam() then
    return
  end
  local UI = self.view:GetAllUI()
  local cindex = UI.TabController:getSelectedIndex()
  if 0 <= cindex and cindex <= 4 then
    local id = self.model:GetPackageIdByIndex(cindex + 1)
    if id and 0 < id then
      standReportEvent(9916, "SURPRISE_LIFT_LIST", "Gift", "click", {standby1 = id})
      self.model:SetCurPackageId(id)
      local info = GetActivityTriggerConfigByIndex(id)
      if info and info.gift and info.prices_id and info.prices then
        self.view:UpdateItemUI(id, info)
      end
    end
  end
end

function ActivityTriggerMain:OnItemBtnClicked()
  local UI = self.view:GetAllUI()
  local cindex = UI.ItemController:getSelectedIndex()
  if 0 <= cindex and cindex <= 4 then
    if cindex == 0 then
      ShowGameTipsWithoutFilter("Up")
    elseif cindex == 1 then
      ShowGameTipsWithoutFilter("Down")
    elseif cindex == 2 then
      ShowGameTipsWithoutFilter("Over")
    elseif cindex == 3 then
      ShowGameTipsWithoutFilter("SelectedOver")
    end
  end
end

function ActivityTriggerMain:BuyPackageLogicHandle()
  local id = self.model:GetCurPackageId()
  if not id or id <= 0 then
    return
  end
  local info = GetActivityTriggerConfigByIndex(id)
  if not (info and info.gift and info.prices_id) or not info.prices then
    return
  end
  if not self.model:GetIncomingParam() then
    return
  end
  local standby2 = ""
  for i = 1, #info.gift do
    standby2 = standby2 .. info.gift[i].id .. "_" .. info.gift[i].num .. ","
  end
  local priceTypeDef
  if info.prices_id == 10002 then
    priceTypeDef = 1
  elseif info.prices_id == 10009 then
    priceTypeDef = 3
  elseif info.prices_id == 10000 then
    priceTypeDef = 2
  end
  local standby3 = priceTypeDef .. "_" .. info.prices
  standReportEvent(9916, "SURPRISE_PAGE", "Buy", "click", {
    standby1 = id,
    standby2 = standby2,
    standby3 = standby3
  })
  
  local function callback(ret)
    ShowLoadLoopFrame(false)
    if ret and ret.ret == 0 then
      standReportEvent(9916, "SURPRISE_PAGE", "Buy", "purchase_succeed", {
        standby1 = id,
        standby2 = standby2,
        standby3 = standby3
      })
      if info.gift and next(info.gift) then
        SetGameRewardFrameInfo(GetS(3403), info.gift, "")
      end
      local main = GetInst("MiniUIManager"):GetUI("ActivityTriggerMain")
      if main then
        main:RefreshUI(ret.data)
      end
    else
      standReportEvent(9916, "SURPRISE_PAGE", "Buy", "purchase_faild", {
        standby1 = id,
        standby2 = standby2,
        standby3 = standby3
      })
      if ret and ret.ret == -7 then
        ShowGameTipsWithoutFilter(GetS(70736))
      elseif ret and ret.ret == -30 then
        ShowGameTipsWithoutFilter(GetS(4037))
      elseif ret and ret.ret == -48 then
        ShowGameTipsWithoutFilter(GetS(4913))
      else
        ShowGameTipsWithoutFilter(GetS(70737))
      end
    end
  end
  
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "pushactivity_gift_buy_new",
    gift_id = id
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ShowLoadLoopFrame(true, "ActivityTriggerMain:BuyPackageLogicHandle business?act=pushactivity_gift_buy_new")
  ns_http.func.rpc(url, callback, nil, nil, true, true)
end

function ActivityTriggerMain:RefreshUI(info)
  local ActivityTriggerBtn = getglobal("MiniLobbyFrameTopActivityRoomBoxActivityTriggerBtn")
  if ActivityTriggerBtn then
    if info and next(info) then
      local i, temp = 0, {}
      for key, value in pairs(info) do
        i = i + 1
        temp[i] = {id = key, timer = value}
      end
      table.sort(temp, function(a, b)
        return a.timer < b.timer
      end)
      CheckActivityTriggerPackageList = temp
      ActivityTriggerBtn:Show()
    else
      CheckActivityTriggerPackageList = nil
      ActivityTriggerBtn:Hide()
    end
    ActivityRoomRefresh()
  end
  self.model:ResetModel(info)
  if info and next(info) then
    self:UpdateMain()
  else
    local UI = self.view:GetAllUI()
    UI.BuyBtn:setGrayed(true)
    UI.BuyBtnTitle:setVisible(false)
    UI.BuyBtnTitle2:setVisible(false)
    UI.BuyBtnLine:setVisible(false)
    UI.BuyBtnIcon:setVisible(false)
    UI.BuyBtnTip:setVisible(true)
    UI.PackageTimer:setText("00 : 00")
  end
end

function ActivityTriggerMain:RefreshInfo()
  local function callback(ret)
    local main = GetInst("MiniUIManager"):GetUI("ActivityTriggerMain")
    
    if main and ret and ret.ret == 0 and main then
      main:RefreshUI(ret.data)
      self:registerScheduler()
    end
  end
  
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "pushactivity_gift_query_new"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(url, callback, nil, nil, true, true)
end

function ActivityTriggerMain:UpdataPackageTimer()
  local UI = self.view:GetAllUI()
  local cindex = UI.TabController:getSelectedIndex()
  if 0 <= cindex and cindex <= 4 then
    local id = self.model:GetPackageIdByIndex(cindex + 1)
    if id and 0 < id then
      local gift_time = GetActivityTriggerConfig("gift_time")
      local value = self.model:GetPackageTimeById(id)
      local tt = value + gift_time - getServerTime()
      if 0 < tt then
        local hour = math.floor(tt / 3600)
        local min = math.floor((tt - hour * 60) / 60)
        local sec = tt % 60
        local str = ""
        if 0 < hour then
          str = string.format("%02d : %02d : %02d", hour, min, sec)
        else
          str = string.format("%02d : %02d", min, sec)
        end
        UI.PackageTimer:setText(str)
      else
        self:RefreshInfo()
        self:unRegisterScheduler()
      end
    end
  end
end
