local MainV2ActivityView = Class("MainV2ActivityView")
F12_RELOAD("MainV2ActivityView")

local function _DebugV2LobbyLog(...)
  DebugV2LobbyLog("MainV2ActivityView", ...)
end

function MainV2ActivityView:init(_param)
  self.clickTime = nil
  self.clickTime2 = nil
  self.btn_bar = nil
  self.activityBtn_list = {}
  self.activityBtnPool = {}
  self.entryIdBtn = {}
  self.endValue = 0
  self.startValue = 0
  self.isPlaying = false
  self:initActivityBar()
end

function MainV2ActivityView:onOpenUI(uiType, info)
  if uiType == G_V2LobbyConstants.EUIType.ActivityBar then
  elseif not self:isAllowLogicClick() then
    _DebugV2LobbyLog("[onOpenUI]\233\152\178\230\173\162\233\135\141\229\164\141\231\130\185\229\135\187uiType=", uiType)
    return
  end
  if self.owner.doOpenUI then
    self.owner:doOpenUI(uiType, info)
  end
end

function MainV2ActivityView:initActivityBar()
  self.activity_bar = self.rootNode:getChildByPath("activity_bar")
  self.activity_bar_width = 0.01
  self.activitybtn_list = {}
  self.activityBtnPool = {}
  _DebugV2LobbyLog("[initActivityBar]\229\136\157\229\167\139\229\140\150\230\180\187\229\138\168\230\157\161\230\140\137\233\146\174 x=", self.activity_bar:getX(), ",y=", self.activity_bar:getY())
  self.activity_bar:setWidth(0)
  local btn_bar = self.rootNode:getChildByPath("btn_putaway")
  
  local function callback(obj, context)
    self.owner:openActivityBar()
  end
  
  if btn_bar:getCustomData() ~= 1 then
    GetInst("MiniUIEventDispatcher"):addEventListener(btn_bar, UIEventType_Click, callback)
  end
  btn_bar:setCustomData(1)
  self.btn_bar = btn_bar
  self.btn_bar:setVisible(false)
  _DebugV2LobbyLog("\232\142\183\229\143\150\230\180\187\229\138\168\230\157\161\233\149\191\229\186\1661=", self.activity_bar:getWidth(), self.activity_bar:getX(), self.activity_bar:getY())
end

local btnWidth = 30

function MainV2ActivityView:addActivityBtn(info)
  local index = self:getActivityCount() + 1
  local btn = UIPackage:createObject("mainv2minilobby", "btn_baoku")
  if not btn then
    _DebugV2LobbyLog("\230\140\137\233\146\174\232\183\175\229\190\132\233\148\153\232\175\175,\230\151\160\230\179\149\230\179\168\229\134\140 uiName=", info.FrameName)
    return
  end
  print("[\233\133\141\231\189\174\229\140\150-\230\180\187\229\138\168]\229\138\168\230\128\129\230\183\187\229\138\160\230\180\187\229\138\168\230\140\137\233\146\174 info=", info.FrameName)
  local btnIcon = btn:getChild("n0")
  btnWidth = btn:getWidth()
  local posX = -(index + 1) * btn:getWidth() - index * 20
  local posY = btn:getHeight() * 0.5 - 10
  self.activity_bar:addChild(btn)
  btn:setName("Activity_" .. info.FrameName)
  btn:setPosition(posX, posY)
  btn:addRelation(self.activity_bar, Right_Right_RelationType)
  self.activitybtn_list[info.FrameName] = btn
  self.activityBtnPool[info.ID] = btn
  if info.activityCfg then
    self.entryIdBtn[info.activityCfg.id] = btn
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function()
    local act_id = info.standById
    local id = info.ID
    if not act_id then
      local canViewCfg = CanViewActivity:GetCfgById(id)
      act_id = canViewCfg.id
    end
    standReportEvent("9999", "HOME_PAGE_INFO", "ActivityButton", "click", {act_id = act_id})
    self.owner:openCommonActivity(id)
  end)
  self.activity_bar_width = index * (btnWidth + 20) + 70
  if info.icon and info.icon ~= "" then
    btnIcon:setURL(info.icon)
  end
  if info.activityCfg and info.activityCfg then
    MiniLog("info.activityCfg is", TableToStr(info.activityCfg))
    local imgUrl = CanViewActivity:GetCfgLanguageUrl(info.activityCfg)
    self:DownloadPicAndSet(btnIcon, imgUrl)
  end
  if info.showFunc then
    info.showFunc()
  end
end

function MainV2ActivityView:DownloadPicAndSet(icon, url)
  MiniLog("MainV2ActivityView set url is", url)
  if "string" == type(url) and 0 < #url then
    local filePath = g_photo_root .. getHttpUrlLastPart(url) .. "_"
    
    local function downloadFinish()
      MiniLog("downloadFinish set url path is", filePath)
      local fsize = gFunc_getStdioFileSize(filePath)
      if 0 < fsize and not tolua.isnull(icon) then
        MiniLog("icon set url path is", filePath)
        icon:setURL(filePath)
      end
    end
    
    if gFunc_isStdioFileExist(filePath) and 0 < gFunc_getStdioFileSize(filePath) then
      downloadFinish()
    else
      ns_http.func.downloadPng(url, filePath, nil, nil, downloadFinish)
    end
  end
end

function MainV2ActivityView:SetTimeTip(info, cell)
  local activityCfg = info.activityCfg
  if not activityCfg then
    return
  end
  self:RefreshActivityTime(activityCfg, cell)
end

function MainV2ActivityView:RefreshActivityTime(activityCfg, cell)
  local timeTip = cell:getChild("topTip")
  timeTip:setText("")
  if activityCfg.basicCondition.countDownSwitch ~= 1 then
    return
  end
  local startTime, endTime = activityCfg.basicCondition.startTimestamp, activityCfg.basicCondition.endTimestamp
  local lastTime = endTime - getServerNow()
  if activityCfg.basicCondition.localTimeSwitch == 1 then
    lastTime = lastTime - GameZoneCsv:getTimeZone(get_game_country()) * 60
  end
  local day, hourTime = math.modf(lastTime / 86400)
  if 3 < day then
    return
  end
  if lastTime < 0 and not self:CheckWhiteListStatus(activityCfg) then
    CanViewNoticeService:ReqNoticeInfo()
  end
  local hour, minuteTime = math.modf(hourTime * 86400 / 3600)
  local minute = math.modf(minuteTime * 60)
  local tipTxt = ""
  if 1 <= day then
    if 1 <= hour then
      tipTxt = day .. GetS(55676) .. hour .. GetS(55677)
    else
      tipTxt = day .. GetS(55676)
    end
  elseif 1 <= hour then
    if 1 <= minute then
      tipTxt = hour .. GetS(55677) .. minute .. GetS(55678)
    else
      tipTxt = hour .. GetS(55677)
    end
  else
    tipTxt = minute .. GetS(55678)
  end
  local timeTip = cell:getChild("topTip")
  timeTip:setText(tipTxt)
end

function MainV2ActivityView:CheckWhiteListStatus(cfgInfo)
  if cfgInfo.publishStatus == 1 then
    local currentUin = AccountManager:getUin()
    for i, v in ipairs(cfgInfo.whitelist) do
      if tonumber(currentUin) == tonumber(v) then
        return true
      end
    end
    return false
  end
  return false
end

function MainV2ActivityView:ShowActivityBar(isShowing)
  self.btn_bar:setVisible(true)
  if isShowing and self:getActivityCount() > 0 then
    self.activity_bar:setWidth(self.activity_bar_width)
  end
end

function MainV2ActivityView:HideAllActivityBtn()
  self.activity_bar:removeChildren()
  self.activity_bar:setWidth(0)
  self.activitybtn_list = {}
end

function MainV2ActivityView:GetActivityBtnByName(name)
  return self.activity_bar[name]
end

function MainV2ActivityView:getActivityCount()
  local cnt = 0
  for k, v in pairs(self.activitybtn_list) do
    cnt = cnt + 1
  end
  return cnt
end

function MainV2ActivityView:playActivityBarTween(enable)
  if self.tween and not self.tween:isCompleted() then
    self:CompleteTween()
  end
  if self:getActivityCount() > 0 then
    local index = self:getActivityCount() + 1
    self.activity_bar_width = index * (btnWidth + 20)
    self.endValue = self.activity_bar_width
    self.startValue = 0
    local duration = math.ceil(self.endValue / 388 * 0.3 * 100) / 100
    self.tween = GTween:to(self.startValue, self.endValue, duration):setTarget(self.activity_bar, Width_TweenPropType):onUpdate(cc.handler(self, self.onUpdate))
  end
  local con_activitybar = self.btn_bar:getController("c1")
  con_activitybar:setSelectedIndex(1)
end

function MainV2ActivityView:hideActivityBar()
  if self.tween and not self.tween:isCompleted() then
    self:CompleteTween()
  end
  if self:getActivityCount() > 0 then
    self.endValue = 0
    self.startValue = self.activity_bar_width
    local duration = math.ceil(self.startValue / 388 * 0.3 * 100) / 100
    self.tween = GTween:to(self.startValue, self.endValue, duration):setTarget(self.activity_bar, Width_TweenPropType):onUpdate(cc.handler(self, self.onUpdate))
  end
  local con_activitybar = self.btn_bar:getController("c1")
  con_activitybar:setSelectedIndex(0)
end

function MainV2ActivityView:hideActivityBarNow()
  if self.tween and not self.tween:isCompleted() then
    self:CompleteTween()
  end
  self.activity_bar:setAlpha(0)
  self.activity_bar:setWidth(0)
  local con_activitybar = self.btn_bar:getController("c1")
  con_activitybar:setSelectedIndex(0)
end

function MainV2ActivityView:GetActivityIsShow()
  if nil == self.btn_bar or tolua.isnull(self.btn_bar) or nil == self.btn_bar.getController then
    return false
  end
  local con_activitybar = self.btn_bar:getController("c1")
  if con_activitybar:getSelectedIndex() == 0 then
    return false
  else
    return true
  end
end

function MainV2ActivityView:onUpdate(param)
  local alpha = param.value.x / math.max(self.endValue, self.startValue)
  self.activity_bar:setAlpha(alpha)
end

function MainV2ActivityView:CompleteTween()
  self.tween:kill()
  if self:GetActivityIsShow() then
    self.activity_bar:setAlpha(1)
    self.activity_bar:setWidth(self.activity_bar_width)
  else
    self.activity_bar:setAlpha(0)
    self.activity_bar:setWidth(0)
  end
end

function MainV2ActivityView:isAllowLogicClick()
  local current = os.time()
  if self.clickTime and current <= self.clickTime + 1 then
    return false
  end
  self.clickTime = current
  return true
end

function MainV2ActivityView:isAllowUIClick()
  local current = os.time()
  if self.clickTime2 and current <= self.clickTime2 + 0.02 then
    return false
  end
  self.clickTime2 = current
  return true
end

function MainV2ActivityView:updateRedDot(activityId, redDotType, redDotNum)
  if not self.activityBtnPool then
    return
  end
  local cell = self.activityBtnPool[activityId]
  if cell and cell.getName then
    print("\230\155\180\230\150\176\231\186\162\231\130\185UI activityId=", activityId, redDotType, redDotNum, cell:getName())
  end
  if activityId == 1085 and taskService.taskTypeStatus and taskService.taskTypeStatus[TaskType.timeLimitRecharge] then
    local cellTable, redDotTypeTable, redDotNumTable = self:getRechargeRedDotInfo()
    if #redDotTypeTable <= 0 then
      NewRedDotMgr:UpdateUI(cell, redDotType, redDotNum)
    else
      for i, v in ipairs(cellTable) do
        cell = cellTable[i]
        redDotType = redDotTypeTable[i]
        redDotNum = redDotNumTable[i]
        NewRedDotMgr:UpdateUI(cell, redDotType, redDotNum)
      end
    end
  else
    NewRedDotMgr:UpdateUI(cell, redDotType, redDotNum)
  end
end

function MainV2ActivityView:getRechargeRedDotInfo()
  local cellTable = {}
  local redDotTypeTable = {}
  local redDotNumTable = {}
  for i, v in ipairs(CanViewActivity.canUseCfg) do
    local activityCfg = v.activityCfg
    if CanViewActivity:GetCfgId(activityCfg) == 1085 then
      local allRedDotNum, redDotType = self:getRechargeRedDotNum(activityCfg)
      if allRedDotNum and redDotType then
        table.insert(cellTable, self.entryIdBtn[activityCfg.id])
        table.insert(redDotTypeTable, redDotType)
        table.insert(redDotNumTable, allRedDotNum)
      end
    end
  end
  return cellTable, redDotTypeTable, redDotNumTable
end

function MainV2ActivityView:getRechargeRedDotNum(notice)
  local groupIdTable = string.split(notice.properties.jump.imageLinkUrl, ",")
  local allRedDotNum = 0
  local currentRedDotType = NewRedDotConst.E_RedDotType.RedDot
  local showGroupIdTable = {}
  if #groupIdTable == 0 or notice.properties.jump.imageLinkUrl == "" then
    return
  end
  for i, v in ipairs(groupIdTable) do
    showGroupIdTable[tonumber(v)] = true
  end
  for _, groupId in pairs(groupIdTable) do
    local groupRedDotData = NewRedDotMgr:GetRedDotItemData(NewRedDotConst.E_DataType.RechargeGroupNew, groupId)
    currentRedDotType = groupRedDotData.redDotType
    local redDotNum = groupRedDotData.redDotNum
    allRedDotNum = allRedDotNum + redDotNum
  end
  if 0 < allRedDotNum then
    return allRedDotNum, currentRedDotType
  end
  for i, v in ipairs(taskService.taskCfgData[TaskType.timeLimitRecharge].data) do
    if showGroupIdTable[v.task_group_s2c.task_group_id] then
      local groupRedDotData = NewRedDotMgr:GetRedDotItemData(NewRedDotConst.E_DataType.Recharge, v.task_id)
      currentRedDotType = groupRedDotData.redDotType
      local redDotNum = groupRedDotData.redDotNum
      allRedDotNum = allRedDotNum + redDotNum
    end
  end
  return allRedDotNum, currentRedDotType
end

function MainV2ActivityView:onRemove()
  self.activityBtnPool = {}
end
