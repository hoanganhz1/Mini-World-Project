local main_greatwallCtrl = Class("main_greatwallCtrl", ClassList.UIBaseCtrl)
local FIRST_STAGE = 10000000
local SECOND_STAGE = 25000000

function main_greatwallCtrl:Create(param)
  return ClassList.main_greatwallCtrl.new(param)
end

function main_greatwallCtrl:Init(param)
  self.super:Init(param)
end

function formatNum(numTmp)
  local resultNum = numTmp
  if type(numTmp) == "number" then
    local strNum = tostring(numTmp)
    local newStr = ""
    local numLen = string.len(strNum)
    local count = 0
    for i = numLen, 1, -1 do
      if count % 3 == 0 and count ~= 0 then
        newStr = string.format("%s,%s", string.sub(strNum, i, i), newStr)
      else
        newStr = string.format("%s%s", string.sub(strNum, i, i), newStr)
      end
      count = count + 1
    end
    resultNum = newStr
  end
  return resultNum
end

function main_greatwallCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.btn1Controller = self.view.widgets.n9CartoonBtn1:getController("button")
  self.btn2Controller = self.view.widgets.n9CartoonBtn2:getController("button")
  self.btn3Controller = self.view.widgets.n9CartoonBtn3:getController("button")
  self.nextRefreshTime = nil
  self:RefreshBuildNum()
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    local now = getServerTime()
    if not self.nextRefreshTime or now >= self.nextRefreshTime then
      self:RefreshBuildNum()
      local randowAddTime = math.random(1, 10)
      self.nextRefreshTime = now + randowAddTime
    end
  end, 1, nil, 0, false)
end

function main_greatwallCtrl:RefreshBuildNum()
  local buildNum = self:calculateBuildNum()
  self.curBuildNum = buildNum
  self.view.widgets.buildNum:setText(formatNum(math.floor(buildNum)))
  self:RefreshCartoonShow()
end

function main_greatwallCtrl:Refresh()
  self.super:Refresh()
  local t = self.view.root:getTransition("t0")
  GetInst("MiniUIComponents"):run(t, "Transition.play", function()
  end)
  local mapId = GetInst("ActivityAnniversaryManager"):getBuildGreatWallMapId()
  GetInst("RoomService"):ReqMapSupportQuickupRent(mapId)
  self:RefreshView()
  if not getkv("cartoonShow1", false) then
    GetInst("ActivityAnniversaryManager"):openCartoon(1)
  end
  if getkv("cartoonShow1", false) and self.curBuildNum then
    if self.curBuildNum >= FIRST_STAGE and self.curBuildNum < SECOND_STAGE then
      if not getkv("cartoonShow2", false) then
        GetInst("ActivityAnniversaryManager"):openCartoon(2)
      else
        setkv("cartoonShow2", true)
      end
    elseif self.curBuildNum >= SECOND_STAGE then
      if not getkv("cartoonShow3", false) then
        GetInst("ActivityAnniversaryManager"):openCartoon(3)
      else
        setkv("cartoonShow3", true)
      end
    end
  end
  standReportEvent("9808", "CREATE_GREATWALL", "", "view")
end

function main_greatwallCtrl:RefreshCartoonShow()
  if self.curBuildNum then
    if self.curBuildNum >= FIRST_STAGE and self.curBuildNum < SECOND_STAGE then
      self.btn1Controller:setSelectedIndex(0)
      self.btn2Controller:setSelectedIndex(0)
      self.btn3Controller:setSelectedIndex(2)
      self.view.widgets.n9CartoonBtn1:setTouchable(true)
      self.view.widgets.n9CartoonBtn2:setTouchable(true)
      self.view.widgets.n9CartoonBtn3:setTouchable(false)
    elseif self.curBuildNum >= SECOND_STAGE then
      self.btn1Controller:setSelectedIndex(0)
      self.btn2Controller:setSelectedIndex(0)
      self.btn3Controller:setSelectedIndex(0)
      self.view.widgets.n9CartoonBtn1:setTouchable(true)
      self.view.widgets.n9CartoonBtn2:setTouchable(true)
      self.view.widgets.n9CartoonBtn3:setTouchable(true)
    else
      self.btn1Controller:setSelectedIndex(0)
      self.btn2Controller:setSelectedIndex(2)
      self.btn3Controller:setSelectedIndex(2)
      self.view.widgets.n9CartoonBtn1:setTouchable(true)
      self.view.widgets.n9CartoonBtn2:setTouchable(false)
      self.view.widgets.n9CartoonBtn3:setTouchable(false)
    end
  else
    self.btn1Controller:setSelectedIndex(0)
    self.btn2Controller:setSelectedIndex(2)
    self.btn3Controller:setSelectedIndex(2)
    self.view.widgets.n9CartoonBtn1:setTouchable(true)
    self.view.widgets.n9CartoonBtn2:setTouchable(false)
    self.view.widgets.n9CartoonBtn3:setTouchable(false)
  end
end

function main_greatwallCtrl:RefreshView()
  local msg = GetInst("ActivityAnniversaryManager"):getGreatwallMsg()
  local config = GetInst("ActivityAnniversaryManager"):getBuildGreatWallConfig()
  local sm = string.sub(config.startTime, 6, 7)
  local sd = string.sub(config.startTime, 9, 10)
  local em = string.sub(config.endTime, 6, 7)
  local ed = string.sub(config.endTime, 9, 10)
  local str = string.format("%s%s%s%s-%s%s%s%s", sm, GetS(102604), sd, GetS(102605), em, GetS(102604), ed, GetS(102605))
  self.view.widgets.timeTxt:setText(str)
  self.view.widgets.tfTotalMoney:setText(msg.exchange_num)
  local itemId = GetInst("ActivityAnniversaryManager"):GetSpecialItemId()
  local itemDef = DefMgr:getItemDef(itemId)
  self.view.widgets.iconTotalMoney:setURL("items/" .. itemDef.Icon .. ".png")
  self:RefreshList()
end

function main_greatwallCtrl:convertTimeToStamp(strDate)
  local _, _, y, m, d, _hour, _min, _sec = string.find(strDate, "(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)")
  local timestamp = os.time({
    year = y,
    month = m,
    day = d,
    hour = _hour,
    min = _min,
    sec = _sec
  })
  return timestamp
end

function main_greatwallCtrl:calculateBuildNum()
  local now = getServerTime()
  local config = GetInst("ActivityAnniversaryManager"):getBuildGreatWallConfig()
  local ondayAdd = 2495880
  local _, _, y, m, d, _hour, _min, _sec = string.find(config.startTime, "(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)")
  local startTimestamp = os.time({
    year = y,
    month = m,
    day = d,
    hour = _hour,
    min = _min,
    sec = _sec
  })
  local startTimestamp_one = os.time({
    year = y,
    month = m,
    day = d,
    hour = 0,
    min = 0,
    sec = 0
  })
  local nowFormatTime = os.date("%Y-%m-%d %H:%M:%S", now)
  local _, _, y, m, d, _hour, _min, _sec = string.find(nowFormatTime, "(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)")
  local nowTimestamp = os.time({
    year = y,
    month = m,
    day = d,
    hour = _hour,
    min = _min,
    sec = _sec
  })
  local nowTimestamp_one = os.time({
    year = y,
    month = m,
    day = d,
    hour = 23,
    min = 59,
    sec = 59
  })
  local day = (nowTimestamp_one - startTimestamp_one) / 60 / 60 / 24
  local fullBuildNum = ondayAdd * day
  if startTimestamp ~= startTimestamp_one then
    local _, _, y, m, d, _hour, _min, _sec = string.find(config.startTime, "(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)")
    local startTimestamp_7 = os.time({
      year = y,
      month = m,
      day = d,
      hour = 7,
      min = 0,
      sec = 0
    })
    if startTimestamp <= startTimestamp_7 then
      fullBuildNum = fullBuildNum - (startTimestamp - startTimestamp_one) * 5.3
    else
      fullBuildNum = fullBuildNum - (startTimestamp_7 - startTimestamp_one) * 5.3
      fullBuildNum = fullBuildNum - (startTimestamp - startTimestamp_7) * 38.6
    end
  end
  if nowTimestamp ~= nowTimestamp_one then
    local _, _, y, m, d, _hour, _min, _sec = string.find(nowFormatTime, "(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)")
    local nowTimestamp_cone = os.time({
      year = y,
      month = m,
      day = d,
      hour = 0,
      min = 0,
      sec = 0
    })
    local newTimestamp_7 = os.time({
      year = y,
      month = m,
      day = d,
      hour = 7,
      min = 0,
      sec = 0
    })
    if nowTimestamp > newTimestamp_7 then
      fullBuildNum = fullBuildNum - (nowTimestamp_one - nowTimestamp) * 38.6
    else
      fullBuildNum = fullBuildNum - (nowTimestamp_one - newTimestamp_7) * 38.6
      fullBuildNum = fullBuildNum - (newTimestamp_7 - nowTimestamp) * 5.3
    end
  end
  return fullBuildNum
end

function main_greatwallCtrl:RefreshList()
  local msg = GetInst("ActivityAnniversaryManager"):getGreatwallMsg()
  self.view.widgets.taskList:setNumItems(#msg.tasks)
  for i = 1, #msg.tasks do
    local itemObj = self.view.widgets.taskList:getChildAt(i - 1)
    itemObj:setName(i)
    self:RenderListItem(i, itemObj)
  end
end

function main_greatwallCtrl:RenderListItem(index, itemObj)
  local msg = GetInst("ActivityAnniversaryManager"):getGreatwallMsg()
  local buttonC = itemObj:getController("taskstate")
  local icon = itemObj:getChild("icon")
  local numTxt = itemObj:getChild("numTxt")
  local titleTxt = itemObj:getChild("titleTxt")
  local goBtn = itemObj:getChild("goBtn")
  local getBtn = itemObj:getChild("getBtn")
  local getTxt = itemObj:getChild("getTxt")
  local config = GetInst("ActivityAnniversaryManager"):getBuildGreatWallConfig()
  local proTxt = string.format("\239\188\136%d/%d\239\188\137", msg.tasks[index].progress, config.mission[index].target)
  titleTxt:setText(config.mission[index].name .. proTxt)
  numTxt:setText(config.mission[index].bonus[1].num)
  local itemId = GetInst("ActivityAnniversaryManager"):GetSpecialItemId()
  local itemDef = DefMgr:getItemDef(itemId)
  icon:setURL("items/" .. itemDef.Icon .. ".png")
  if msg.tasks[index].status == 0 then
    buttonC:setSelectedIndex(0)
  elseif msg.tasks[index].status == 1 then
    buttonC:setSelectedIndex(1)
  elseif msg.tasks[index].status == 2 then
    buttonC:setSelectedIndex(2)
  end
  
  local function ReAddEventListener(obj, evtType, callBack)
    local customData = obj:getCustomData()
    if "table" ~= type(customData) then
      customData = {}
    end
    local key = tostring(evtType)
    if customData[key] then
      GetInst("MiniUIEventDispatcher"):removeEventListener(obj, customData[key])
    end
    customData[key] = nil
    if callBack then
      customData[key] = GetInst("MiniUIEventDispatcher"):addEventListener(obj, evtType, callBack)
    end
    if next(customData) then
      obj:setCustomData(customData)
    else
      obj:setCustomData(nil)
    end
  end
  
  ReAddEventListener(goBtn, UIEventType_Click, function(obj, context)
    self:GoGreatWallMap()
    standReportEvent("9808", "CREATE_GREATWALL", "GoButton", "click")
  end)
  ReAddEventListener(getBtn, UIEventType_Click, function(obj, context)
    GetInst("ActivityAnniversaryManager"):ReqGetGreatWallAward(index, function(msg)
      if GetInst("MiniUIManager"):GetCtrl("main_greatwall") then
        GetInst("MiniUIManager"):GetCtrl("main_greatwall"):RefreshView()
      end
      if msg and msg.bonus and msg.bonus.share and #msg.bonus.share > 0 then
        local itemId = GetInst("ActivityAnniversaryManager"):GetSpecialItemId()
        GetInst("ActivityAnniversaryManager"):OpenAnniversaryReward(itemId, msg.bonus.share[1].num)
      end
    end)
  end)
end

function main_greatwallCtrl:Reset()
  self.super:Reset()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function main_greatwallCtrl:GoGreatWallMap()
  local mapId = GetInst("ActivityAnniversaryManager"):getBuildGreatWallMapId()
  threadpool:work(function()
    local ret, tips = GetInst("RoomService"):ReqJoinQuickupCSRoomByMap(mapId, {forceQuickUpCSRoom = true}, nil, nil, 5)
    if not ret then
      ShowGameTips(tips or GetS(35888))
    else
      local param = {}
      param.event = 1
      param.value = 1
      GetInst("ActivityAnniversaryManager"):ReqBuildGreatWallUpLoadGetItem(param, function()
        if GetInst("MiniUIManager"):GetCtrl("main_greatwall") then
          GetInst("MiniUIManager"):GetCtrl("main_greatwall"):RefreshView()
        end
      end)
      GetInst("ActivityAnniversaryManager"):SetBackUI(104)
      GetInst("MiniUIManager"):CloseUI("main_greatwallAutoGen", true)
      GetInst("MiniUIManager"):CloseUI("main_hallAutoGen", true)
    end
  end)
end

function main_greatwallCtrl:FGUIHandleEvent(eventName)
end

function main_greatwallCtrl:CloseButtonClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_greatwallAutoGen", true)
end

function main_greatwallCtrl:N9CartoonBtn1Click(obj, context)
  GetInst("ActivityAnniversaryManager"):openCartoon(1)
end

function main_greatwallCtrl:N9CartoonBtn2Click(obj, context)
  GetInst("ActivityAnniversaryManager"):openCartoon(2)
end

function main_greatwallCtrl:N9CartoonBtn3Click(obj, context)
  GetInst("ActivityAnniversaryManager"):openCartoon(3)
end

function main_greatwallCtrl:N9GoBuildBtnClick(obj, context)
  self:GoGreatWallMap()
  standReportEvent("9808", "CREATE_GREATWALL", "GoButton", "click")
end

function main_greatwallCtrl:TipsBtnClick(obj, context)
  GetInst("ActivityAnniversaryManager"):OpenHelpView(102614)
end
