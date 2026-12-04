local main_khbycsCtrl = Class("main_khbycsCtrl", ClassList.UIBaseCtrl)
local MAX = 4

function main_khbycsCtrl:Create(param)
  return ClassList.main_khbycsCtrl.new(param)
end

function main_khbycsCtrl:Init(param)
  self.super:Init(param)
end

function main_khbycsCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view:ShowModelView()
  self.mStage = nil
  self.view.root:getController("qiehuan"):setSelectedIndex(4)
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    self:UpdateTime()
  end, 0.2, nil, 0, false)
end

function main_khbycsCtrl:Refresh()
  self.super:Refresh()
  local msg = self.model:GetIncomingParam()
  self:RefreshView(msg)
  local mapId = GetInst("ActivityMoneyGodManager"):getMapId()
  GetInst("RoomService"):ReqMapSupportQuickupRent(mapId)
end

function main_khbycsCtrl:Reset()
  self.super:Reset()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function main_khbycsCtrl:RefreshView(msg, force)
  if msg then
    self.mMsg = msg
    self:updatePoolNum(msg.award_pool_num)
    self.view.widgets.r_title_number:setText(msg.exchange_num)
    local ctrl = GetInst("MiniUIManager"):GetCtrl("main_map")
    if ctrl then
      ctrl:updateExchangeNum(msg.exchange_num)
    end
    local num = GetInst("ActivityMoneyGodManager"):getRedEnvelope()
    self.view.widgets.getAwardTxt2:setText("x" .. num)
    local startTime = GetInst("ActivityMoneyGodManager"):getStartTime()
    local endTime = GetInst("ActivityMoneyGodManager"):getEndTime()
    local sm = string.sub(startTime, 6, 7)
    local sd = string.sub(startTime, 9, 10)
    local em = string.sub(endTime, 6, 7)
    local ed = string.sub(endTime, 9, 10)
    local str = string.format("%s\230\156\136%s\230\151\165", sm, sd) .. "-" .. string.format("%s\230\156\136%s\230\151\165", em, ed)
    self.view.widgets.timeTxt:setText(str)
    if self.mMsg.status == 5 then
      self:updateAwardItems(msg)
    end
    self:UpdateTime(force)
  end
end

function main_khbycsCtrl:updatePoolNum(num)
  local nums = {
    math.floor(num / 10000000 % 10),
    math.floor(num / 1000000 % 10),
    math.floor(num / 100000 % 10),
    math.floor(num / 10000 % 10),
    math.floor(num / 1000 % 10),
    math.floor(num / 100 % 10),
    math.floor(num / 10 % 10),
    math.floor(num % 10)
  }
  for i = 1, 8 do
    local key = string.format("count%dTxt", i)
    self.view.widgets[key]:setText(nums[i])
  end
end

function main_khbycsCtrl:setProValue(finshNum)
  self.view.widgets.progressBar:setValue(0)
  if finshNum == 1 then
    self.view.widgets.progressBar:setValue(6)
  elseif finshNum == 2 then
    self.view.widgets.progressBar:setValue(38)
  elseif finshNum == 3 then
    self.view.widgets.progressBar:setValue(65)
  elseif finshNum == 4 then
    self.view.widgets.progressBar:setValue(100)
  end
  for i = 1, MAX do
    if i <= finshNum then
      self.view.widgets["pcount" .. i]:getController("c1"):setSelectedIndex(0)
    else
      self.view.widgets["pcount" .. i]:getController("c1"):setSelectedIndex(1)
    end
  end
end

function main_khbycsCtrl:updateAwardItems(msg)
  if msg and msg.awards and #msg.awards > 0 then
    local finshNum = 0
    for i = 1, MAX do
      if msg.awards[i].status ~= 0 then
        finshNum = finshNum + 1
      end
    end
    self:setProValue(finshNum)
    for i = 1, MAX do
      self.view.widgets["award" .. i]:getChild("count"):setText(msg.awards[i].count)
      self.view.widgets["award" .. i]:getChild("n70"):setVisible(false)
      if msg.awards[i].status == 0 then
        self.view.widgets["award" .. i]:getController("c1"):setSelectedIndex(0)
        self.view.widgets["award" .. i]:setTouchable(false)
      elseif msg.awards[i].status == 1 then
        self.view.widgets["award" .. i]:getController("c1"):setSelectedIndex(1)
        self.view.widgets["award" .. i]:setTouchable(true)
        self.view.widgets["award" .. i]:getChild("n70"):setVisible(true)
      else
        self.view.widgets["award" .. i]:getController("c1"):setSelectedIndex(2)
        self.view.widgets["award" .. i]:setTouchable(false)
      end
      if msg.awards[i].type == 1 then
        self.view.widgets["award" .. i]:getChild("icon"):setTexture(MiniuiGetItemIconTexture(10002))
      else
        self.view.widgets["award" .. i]:getChild("icon"):setTexture(MiniuiGetItemIconTexture(12934))
      end
    end
  else
    print("main_khbycsCtrl:updateAwardItems param is nil")
  end
end

function main_khbycsCtrl:UpdateTime(force)
  local stage = self:getActivityStage()
  self:updateCountDown()
  if self.mStage == stage and not force then
    return
  end
  self.mStage = stage
  self:updateViewStage()
end

local function getTwoTimeDeff(timeStr)
  local now = getServerTime()
  local tabTimes = GetInst("ActivityMoneyGodManager"):getTabTime()
  local year = string.sub(timeStr, 1, 4)
  local month = string.sub(timeStr, 6, 7)
  local day = string.sub(timeStr, 9, 10)
  local hour = string.sub(timeStr, 12, 13)
  local min = string.sub(timeStr, 15, 16)
  local sec = string.sub(timeStr, 18, 19)
  local startTime = os.time({
    year = year,
    month = month,
    day = day,
    hour = hour,
    min = min,
    sec = sec
  })
  local diffTime = startTime - now
  local seconds = math.mod(diffTime, 60)
  local min = math.floor(diffTime / 60)
  local hour = math.floor(min / 60)
  local day = math.floor(hour / 24)
  local str = ""
  if tonumber(seconds) > 0 and 60 > tonumber(seconds) then
    str = "" .. seconds .. str
  else
    str = "" .. "00" .. str
  end
  if tonumber(min - hour * 60) > 0 and 60 > tonumber(min - hour * 60) then
    str = "" .. min - hour * 60 .. ":" .. str
  else
    str = "" .. "00" .. ":" .. str
  end
  if tonumber(hour - day * 24) > 0 and 24 > tonumber(hour - day * 60) then
    str = hour - day * 24 .. ":" .. str
  else
    str = "00" .. ":" .. str
  end
  if tonumber(day) > 0 then
    str = day .. GetS(102061) .. str
  else
    str = "00" .. GetS(102061) .. str
  end
  return "  " .. str
end

function main_khbycsCtrl:updateCountDown()
  if not self.mMsg then
    return
  end
  local tabTimes = GetInst("ActivityMoneyGodManager"):getTabTime()
  if not tabTimes then
    return
  end
  if self.mStage == 1 then
    local time = tabTimes[2].startTime
    local cTime = getTwoTimeDeff(time)
    self.view.widgets.countDownTxt2:setText(cTime)
  elseif self.mStage == 2 then
    local time = tabTimes[3].startTime
    local cTime = getTwoTimeDeff(time)
    self.view.widgets.timeText3:setText(cTime)
  end
end

function main_khbycsCtrl:updateViewStage()
  if not self.mMsg then
    return
  end
  if self.mStage == 1 then
    if self.mMsg.status == 1 then
      self.view.widgets.openBtn:getController("button"):setSelectedIndex(0)
      self.view.widgets.openBtn:setTouchable(true)
      self.view.widgets.openBtn:setTitle(GetS(102062))
      self.view.widgets.openBtn:getController("c1"):setSelectedIndex(0)
      self.view.root:getController("qiehuan"):setSelectedIndex(0)
    elseif self.mMsg.status == 2 then
      self.view.widgets.openBtn:getController("button"):setSelectedIndex(2)
      self.view.widgets.openBtn:setTitle(GetS(102063))
      self.view.widgets.openBtn:setTouchable(false)
      self.view.widgets.openBtn:getController("c1"):setSelectedIndex(0)
      self.view.root:getController("qiehuan"):setSelectedIndex(0)
    else
      self.view.widgets.openBtn:setTouchable(true)
      self.view.root:getController("qiehuan"):setSelectedIndex(0)
      self.view.widgets.openBtn:getController("c1"):setSelectedIndex(1)
    end
    local tabTimes = GetInst("ActivityMoneyGodManager"):getTabTime()
    local time = tabTimes[2].startTime
    local cTime = getTwoTimeDeff(time)
    self.view.widgets.countDownTxt2:setText(cTime)
  elseif self.mStage == 2 then
    if self.mMsg.status == 3 then
      self.view.root:getController("qiehuan"):setSelectedIndex(1)
      self.view.widgets.goBtn:getController("button"):setSelectedIndex(0)
      self.view.widgets.getState:setText(GetS(102034))
    else
      self.view.root:getController("qiehuan"):setSelectedIndex(1)
      self.view.widgets.goBtn:getController("button"):setSelectedIndex(0)
      self.view.widgets.getState:setText(GetS(102033))
    end
    local tabTimes = GetInst("ActivityMoneyGodManager"):getTabTime()
    local time = tabTimes[3].startTime
    local cTime = getTwoTimeDeff(time)
    self.view.widgets.timeText3:setText(cTime)
  elseif self.mMsg.status == 5 then
    self.view.root:getController("qiehuan"):setSelectedIndex(3)
  elseif self.mMsg.status == 3 then
    self.view.root:getController("qiehuan"):setSelectedIndex(2)
    self.view.widgets.getBtn:getController("button"):setSelectedIndex(0)
    self.view.widgets.getBtn:setTouchable(true)
    self.view.widgets.getState2:setText(GetS(102034))
  else
    self.view.root:getController("qiehuan"):setSelectedIndex(2)
    self.view.widgets.getBtn:getController("button"):setSelectedIndex(2)
    self.view.widgets.getBtn:setTouchable(false)
    self.view.widgets.getState2:setText(GetS(102033))
  end
end

function main_khbycsCtrl:getActivityStage()
  local now = getServerTime()
  local tabTimes = GetInst("ActivityMoneyGodManager"):getTabTime()
  if not tabTimes then
    print("main_khbycsCtrl:getActivityStage tabTimes is nil ")
    return
  end
  for i, timev in pairs(tabTimes) do
    local startT = GetInst("ActivityMoneyGodManager"):convertTimeToStamp(timev.startTime)
    local endT = GetInst("ActivityMoneyGodManager"):convertTimeToStamp(timev.endTime)
    if now >= startT and now <= endT then
      return i
    end
  end
  return 3
end

function main_khbycsCtrl:FGUIHandleEvent(eventName)
end

function main_khbycsCtrl:CloseBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_khbycsAutoGen")
end

function main_khbycsCtrl:TipsBtnClick(obj, context)
  GetInst("chinesenewyearMgr"):openHelpUI(GetS(102053))
end

function main_khbycsCtrl:OpenBtnClick(obj, context)
  if not self.mMsg then
    return
  end
  standReportEvent("9806", "WEALTH_CAME", "OrderButton", "click")
  if self.mStage == 1 then
    if self.mMsg.status == 1 then
      GetInst("ActivityMoneyGodService"):ReqGetRedpacket(nil, function(ret)
        local count = GetInst("ActivityMoneyGodManager"):getRedEnvelope()
        ChineseNewYearRewardUI(12934, count)
      end)
    else
      local t = GetInst("ActivityMoneyGodManager"):getAppointList()
      if GetClientInfo():isAndroid() then
        threadpool:work(function()
          InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("startToMusicSubscribe"):setSignature("(Ljava/lang/String;I)V"):addString(JSON:encode(t)):addInt(2):build():invokeStatic()
        end)
        return
      end
      if GetClientInfo():isPC() then
        MiniMoneyGodCanlenrCallback(1)
        return
      end
      if SdkManager.startToMusicSubscribe then
        SdkManager:startToMusicSubscribe(JSON:encode(t), 2)
      end
    end
  end
end

function MiniMoneyGodCanlenrCallback(param)
  if param == 0 then
    ShowGameTips(GetS(102065))
    return
  end
  local param = {}
  GetInst("ActivityMoneyGodService"):ReqOpenSubscribe(param, function(rec)
    if rec.ret == 0 then
      ShowGameTipsWithoutFilter(GetS(102064))
    else
    end
  end)
end

function main_khbycsCtrl:GoBtnClick(obj, context)
  threadpool:work(function()
    local mapId = GetInst("ActivityMoneyGodManager"):getMapId()
    ReqMapInfo({mapId}, function(maps)
      if SetCurrentSceneForCloudServer and type(SetCurrentSceneForCloudServer) == "function" then
        SetCurrentSceneForCloudServer(CloudEnterGameScene.activity)
      end
      EnterMap(maps, nil, function(ret)
        if not ret then
          ShowGameTips(GetS(35888))
        else
          GetInst("MiniUIManager"):CloseUI("main_khbycsAutoGen")
          GetInst("chinesenewyearMgr"):SetBackUI(69)
        end
      end)
    end)
  end)
  standReportEvent("9806", "WEALTH_CAME", "EnterButton", "click")
end

function main_khbycsCtrl:GetBtnClick(obj, context)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_chinesenewyear"
  })
  GetInst("MiniUIManager"):OpenUI("main_lottery", "miniui/miniworld/activity_chinesenewyear", "main_lotteryAutoGen")
  standReportEvent("9806", "WEALTH_CAME", "DivideButton", "click")
end

function main_khbycsCtrl:AddPowerBtnClick(obj, context)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_chinesenewyear"
  })
  GetInst("MiniUIManager"):OpenUI("main_popup_cs", "miniui/miniworld/activity_chinesenewyear", "main_popup_csAutoGen", {})
end

function main_khbycsCtrl:InviteBtnClick(obj, context)
  local msgTab = GetInst("ActivityMoneyGodManager"):getActivityMsg()
  if not msgTab then
    print("main_khbycsCtrl:InviteBtnClick msgTab is nil")
    return
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_chinesenewyear"
  })
  GetInst("MiniUIManager"):OpenUI("main_sharepassword", "miniui/miniworld/activity_chinesenewyear", "main_sharepasswordAutoGen", {
    c_index = 1,
    code = msgTab.wealth_god_code,
    sc_index = 1
  })
  GetInst("MiniUIManager"):PopupUI("main_sharepasswordAutoGen")
end

function main_khbycsCtrl:reqGetAward(index)
  GetInst("ActivityMoneyGodService"):ReqNotifGetAward(index, function(rec)
    local awards = GetInst("ActivityMoneyGodManager"):getActivityMsg().awards
    local award = awards[index]
    if award.type == 1 then
      ChineseNewYearRewardUI(10002, award.count)
    elseif award.type == 2 then
      ChineseNewYearRewardUI(12934, award.count)
    end
  end)
end

function main_khbycsCtrl:N152Click(obj, context)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_chinesenewyear"
  })
  GetInst("MiniUIManager"):OpenUI("main_popup_cs", "miniui/miniworld/activity_chinesenewyear", "main_popup_csAutoGen", {})
end

function main_khbycsCtrl:Award1Click(obj, context)
  self:reqGetAward(1)
end

function main_khbycsCtrl:Award2Click(obj, context)
  self:reqGetAward(2)
end

function main_khbycsCtrl:Award3Click(obj, context)
  self:reqGetAward(3)
end

function main_khbycsCtrl:Award4Click(obj, context)
  self:reqGetAward(4)
end
