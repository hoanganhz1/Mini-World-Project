local MiniUINationalDayMain = Class("MiniUINationalDayMain", ClassList.MiniUICommonNodeClass)

function MiniUINationalDayMain:init(param)
  print("testtest MiniUINationalDayMain init")
end

function MiniUINationalDayMain:continueInit(param)
  print("testtest MiniUINationalDayMain continueInit")
end

function MiniUINationalDayMain:onLoad()
  if not self.rootNode then
    return
  end
  self.view = ClassList.MiniUINationalDayMainView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
  if not GetInst("UserTaskDataManager").nationalDayRecommendMaps then
    threadpool:work(function()
      while true do
        if not GetInst("MiniUIManager"):GetUI("MiniUINationalDayMain") then
          return
        end
        if GetInst("UserTaskDataManager").nationalDayRecommendMaps then
          self.mapIds = GetInst("UserTaskDataManager").nationalDayRecommendMaps
          
          local function func(maps, userdata)
            if not GetInst("MiniUIManager"):GetUI("MiniUINationalDayMain") then
              return
            end
            GetInst("MiniUIManager"):GetUI("MiniUINationalDayMain").view:refreshAllMap(maps)
          end
          
          ReqMapInfo(self.mapIds, func)
          self:InitList()
          self:RegisterMapClick()
          return
        end
        threadpool:wait(0.05)
      end
    end)
    return
  end
  self.mapIds = GetInst("UserTaskDataManager").nationalDayRecommendMaps
  
  local function func(maps, userdata)
    if not GetInst("MiniUIManager"):GetUI("MiniUINationalDayMain") then
      return
    end
    GetInst("MiniUIManager"):GetUI("MiniUINationalDayMain"):RegisterMapClick()
    GetInst("MiniUIManager"):GetUI("MiniUINationalDayMain").view:refreshAllMap(maps)
  end
  
  ReqMapInfo(self.mapIds, func)
  self:InitList()
end

function MiniUINationalDayMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
    standReportEvent("9802", "NATIONAL_DAY_TOP", "Return", "click")
    GetInst("MiniUIManager"):CloseUI("MiniUINationalDayMain")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.shopTab, UIEventType_Click, function(obj, context)
    standReportEvent("9802", "SHOP", "Tab", "click")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.missionTab, UIEventType_Click, function(obj, context)
    standReportEvent("9802", "TASK", "Tab", "click")
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.missionitemList, "GList.itemRenderer", function(comp, idx, obj)
    self:renderTabListItem(comp, idx, obj)
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.exchangeitemList, "GList.itemRenderer", function(comp, idx, obj)
    self:renderExchangeTabListItem(comp, idx, obj)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.moreBtn, UIEventType_Click, function(obj, context)
    self:moreBtn_OnClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.couponsBtn, UIEventType_Click, function(obj, context)
    SetMTipsInfo(-1, "", false, 12931)
  end)
  if not self.mapIds then
    return
  end
  self:RegisterMapClick()
end

function MiniUINationalDayMain:RegisterMapClick()
  for i = 1, #self.mapIds do
    if 3 < i then
      break
    end
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.mapBtn[i], UIEventType_Click, function(obj, context)
      self:OnClickMapPic(self.mapIds[i])
      standReportEvent("9802", "RECOMMEND", "Map" .. i, "click")
    end)
  end
end

function MiniUINationalDayMain:renderExchangeTabListItem(comp, idx, obj)
  self.view.shopTips:setVisible(false)
  obj = tolua.cast(obj, "miniui.GComponent")
  local config = GetInst("UserTaskDataManager").nationalDayExchangeGift[idx + 1]
  local gotoBtn = obj:getChild("n7")
  local getRewardBtn = obj:getChild("n8")
  local haveGotBtn = obj:getChild("n10")
  gotoBtn:setVisible(false)
  getRewardBtn:setVisible(true)
  haveGotBtn:setVisible(false)
  getRewardBtn:setGrayed(config.coupons_cost > GetInst("UserTaskDataManager").nationalDayTotalCoupons)
  self:RemoveListener(getRewardBtn)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(getRewardBtn, UIEventType_Click, function(obj, context)
    if config.coupons_cost > GetInst("UserTaskDataManager").nationalDayTotalCoupons then
      return
    end
    GetInst("UserTaskDataManager"):ReqNationalDayExchangeGift({
      task_number = idx + 1
    })
  end)
  getRewardBtn:setCustomData({
    key = tonumber(key)
  })
  local couponsNum = obj:getChildByPath("n5.n2")
  couponsNum:setText("" .. config.coupons_cost)
  local couponsIcon = obj:getChildByPath("n5.icon")
  couponsIcon:setTexture(self:GetCouponsIcon())
  self:RemoveListener(obj:getChild("n5"))
  GetInst("MiniUIEventDispatcher"):addEventListener(obj:getChild("n5"), UIEventType_Click, function(obj, context)
    SetMTipsInfo(-1, "", false, 12931)
  end)
  local rewardIcon = obj:getChildByPath("n6.icon")
  local tex = MiniuiGetItemIconTexture(config.id)
  rewardIcon:setTexture(tex)
  local rewardNum = obj:getChildByPath("n6.n2")
  rewardNum:setText("" .. config.num)
  self:RemoveListener(obj:getChild("n6"))
  GetInst("MiniUIEventDispatcher"):addEventListener(obj:getChild("n6"), UIEventType_Click, function(obj, context)
    SetMTipsInfo(-1, "", false, config.id)
  end)
  local itemName = ItemDefCsv:get(config.id).Name
  local name = string.format("\229\133\145\230\141\162" .. itemName)
  obj:getChild("n11"):setText(name)
end

function MiniUINationalDayMain:renderTabListItem(comp, idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  local configs = self.uiTasks
  local index = idx + 1
  local name = string.format(configs[index].name .. "%d/%d", configs[index].do_num, configs[index].target)
  obj:getChild("n11"):setText(name)
  local gotoBtn = obj:getChild("n7")
  local getRewardBtn = obj:getChild("n8")
  local haveGotBtn = obj:getChild("n10")
  local activityEnd = obj:getChild("n12")
  if configs[index].status == 1 then
    gotoBtn:setVisible(false)
    getRewardBtn:setVisible(true)
    haveGotBtn:setVisible(false)
    self:RemoveListener(getRewardBtn)
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(getRewardBtn, UIEventType_Click, function(obj, context)
      GetInst("UserTaskDataManager"):ReqNationalDayMissionFinish({
        task_number = configs[index].id
      })
      self.view.missionTips:setVisible(false)
      self.view.maskBtn:setVisible(false)
      standReportEvent("9802", "TASK", "Lotterybutton", "click", {
        standby1 = configs[index].id
      })
    end)
    getRewardBtn:getChild("title"):setText(GetS(492))
    getRewardBtn:setCustomData({
      key = tonumber(key)
    })
    local show = getkv("nationalmissionfirstcomplete") or 0
    if show == 0 then
      self.view.missionTips:setVisible(true)
      self.view.maskBtn:setVisible(true)
      setkv("nationalmissionfirstcomplete", 1)
      self:RemoveListener(self.view.rootNode:getChildByPath("n94.n107"))
      GetInst("MiniUIEventDispatcher"):addEventListener(self.view.rootNode:getChildByPath("n94.n107"), UIEventType_Click, function(obj, context)
        GetInst("UserTaskDataManager"):ReqNationalDayMissionFinish({
          task_number = configs[index].id
        })
        self.view.missionTips:setVisible(false)
        self.view.maskBtn:setVisible(false)
        standReportEvent("9802", "TASK", "Lotterybutton", "click", {
          standby1 = configs[index].id
        })
      end)
    end
  elseif configs[index].status == 2 then
    gotoBtn:setVisible(false)
    getRewardBtn:setVisible(false)
    haveGotBtn:setVisible(true)
  else
    gotoBtn:setVisible(true)
    getRewardBtn:setVisible(false)
    haveGotBtn:setVisible(false)
    self:RemoveListener(gotoBtn)
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(gotoBtn, UIEventType_Click, function(obj, context)
      if configs[index].event == 25 then
        ShowMiniWorksMapDetailByMapID(configs[index].specify_map)
      else
        global_jump_ui(configs[index].jump)
      end
      GetInst("MiniUIManager"):HideUI("MiniUINationalDayMain")
      standReportEvent("9802", "TASK", "Gobutton", "click", {
        standby1 = configs[index].id
      })
    end)
    gotoBtn:setCustomData({
      key = tonumber(key)
    })
  end
  if getServerTime() >= GetInst("UserTaskDataManager"):GetNationalEndDay() then
    activityEnd:setVisible(true)
    gotoBtn:setVisible(false)
    getRewardBtn:setVisible(false)
    haveGotBtn:setVisible(false)
  else
    activityEnd:setVisible(false)
  end
  local prizeItem = obj:getChildByPath("n5.icon")
  prizeItem:setTexture(self:GetCouponsIcon())
  local prizeNum = obj:getChildByPath("n5.n2")
  prizeNum:setText("" .. configs[index].coupons)
  self:RemoveListener(obj:getChild("n5"))
  GetInst("MiniUIEventDispatcher"):addEventListener(obj:getChild("n5"), UIEventType_Click, function(obj, context)
    SetMTipsInfo(-1, "", false, 12931)
  end)
end

function MiniUINationalDayMain:InitList()
  local taskCnt = #GetInst("UserTaskDataManager").nationalDayMissions
  local uiTasks = copy_table(GetInst("UserTaskDataManager").nationalDayMissions)
  table.sort(uiTasks, function(a, b)
    if a.status == b.status and a.status == 2 then
      return a.id > b.id
    end
    if a.status == 2 then
      return false
    end
    if b.status == 2 then
      return true
    end
    if a.status == b.status then
      return a.id < b.id
    else
      return a.status > b.status
    end
  end)
  self.uiTasks = uiTasks
  self.view.missionitemList:setNumItems(taskCnt)
  local exchangeCnt = #GetInst("UserTaskDataManager").nationalDayExchangeGift
  self.view.exchangeitemList:setNumItems(exchangeCnt)
  self.view.couponsNum:setText(tostring(GetInst("UserTaskDataManager").nationalDayTotalCoupons))
  self.view.missionRedDot:setVisible(GetInst("UserTaskDataManager"):HaveNationalTaskFinished())
end

function MiniUINationalDayMain:GetCouponsIcon()
  local tex = MiniuiGetItemIconTexture(12931)
  return tex
end

function MiniUINationalDayMain:onShow()
  local startTimeUnix, startTime = GetInst("UserTaskDataManager"):GetNationalStartDay()
  local endTimeUnix, endTime = GetInst("UserTaskDataManager"):GetNationalEndDay()
  self.view.activityText:setText("\230\180\187\229\138\168\230\151\182\233\151\180:" .. startTime.month .. "/" .. startTime.day .. "-" .. endTime.month .. "/" .. endTime.day)
  self:InitList()
  HeadCtrl:CurrentIconHead(self.view.headIcon)
  local time = getServerTime()
  local day = 0
  local month = 0
  month = tonumber(os.date("%m", time))
  day = tonumber(os.date("%d", time))
  local diff = time - startTimeUnix
  day = math.floor(diff / 86400) + 1
  for i, v in ipairs(self.view.dots) do
    if i > day then
      self.view.dots[i]:setGrayed(true)
    else
      self.view.dots[i]:setGrayed(false)
    end
    if i == day then
      self.view.composeHead:setPosition(self.view.dots[i]:getX() - 16, self.view.dots[i]:getY() - 79)
    end
  end
  for i, v in ipairs(self.view.lines) do
    if i < day then
      self.view.lines[i]:setURL("ui://c_activity/activity_chinesestyle/line_position_h_" .. i)
    else
      self.view.lines[i]:setURL("ui://c_activity/activity_chinesestyle/line_position_n_" .. i)
    end
  end
  self.view.couponsIcon:setTexture(self:GetCouponsIcon())
  self:CheckShopRedDot()
end

function MiniUINationalDayMain:OnClickMapPic(mapId)
  if mapId == nil then
    return
  end
  GetInst("MiniUIManager"):CloseUI("MiniUINationalDayMain")
  ShowMiniWorksMapDetailByMapID(mapId)
end

function MiniUINationalDayMain:moreBtn_OnClick()
  GetInst("MiniUIManager"):CloseUI("MiniUINationalDayMain")
  JumpToTopic(GetInst("UserTaskDataManager").nationalDayMoreJump)
  getglobal("MiniWorksFrame"):Show()
  standReportEvent("9802", "RECOMMEND", "More", "click")
end

function MiniUINationalDayMain:CheckFirstGetRewardTips()
  local show = getkv("nationalmissionfirstreward") or 0
  if show == 0 then
    setkv("nationalmissionfirstreward", 1)
    self.view.shopTips:setVisible(true)
    self.view.maskBtn:setVisible(true)
    self:RemoveListener(self.view.rootNode:getChildByPath("n94.shopTipBtn"))
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.rootNode:getChildByPath("n94.shopTipBtn"), UIEventType_Click, function(obj, context)
      self.view.rootNode:getController("c1"):setSelectedIndex(1)
      self.view.shopTips:setVisible(false)
      self.view.maskBtn:setVisible(false)
    end)
  end
  self:CheckShopRedDot()
end

function MiniUINationalDayMain:RemoveListener(btn)
  if not btn then
    print("MiniUINationalDayMain:RemoveListener btn " .. gDebugTraceback())
    return
  end
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.key)
  end
end

function MiniUINationalDayMain:CheckShopRedDot()
  if GetInst("UserTaskDataManager"):IsNationalDayCanExchangeGift() and GetInst("UserTaskDataManager"):IsNationalActivityTaskEnd() then
    self.view.shopRedDot:setVisible(true)
    return
  end
  self.view.shopRedDot:setVisible(false)
end
