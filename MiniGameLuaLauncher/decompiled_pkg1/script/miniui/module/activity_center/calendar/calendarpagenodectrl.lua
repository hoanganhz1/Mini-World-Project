local CalendarPageNodeCtrl = Class("CalendarPageNodeCtrl", ClassList.activityMainPageNodeCtrl)
local instance

function CalendarPageNodeCtrl:GetInst()
  if instance == nil then
    instance = ClassList.CalendarPageNodeCtrl.instance()
  end
  return instance
end

function CalendarPageNodeCtrl:CreateObj()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_center_calendar"
  })
  local calendarObject = UIPackage:createObject("activity_center_calendar", "calendar_view")
  calendarObject:setName("CalendarPage")
  local viewClass = ClassList.CalendarPageNodeView:GetInst()
  local modelClass = ClassList.CalendarPageNodeModel:GetInst()
  return calendarObject, viewClass, modelClass
end

function CalendarPageNodeCtrl:AddClickEvent()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.slideRightBtn, UIEventType_Click, self.clickSlideRightBtn, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.slideLeftBtn, UIEventType_Click, self.clickSlideLeftBtn, self)
  self.calendarCardItem = {}
  self.calendarProgressMark = {}
  self.hasSetProgressLen = false
  self:initCarlendarCardItemImg()
  self.adapterDayIndex = 0
  self.adapterDayProgress = 0
  self.minTimeDayIndex = 0
  self.minTimeDayProgress = 0
end

function CalendarPageNodeCtrl:Refresh()
  self:manualRenderCardItem(self.define.showCalendarInfo)
  self.view.widgets.titleTxt:setText(GetS(self:getCurrentMonthStrId()))
end

function CalendarPageNodeCtrl:getCurrentMonthStrId()
  local currentTime = getServerNow()
  local monthNum = os.date("%m", currentTime)
  monthNum = 4849 + tonumber(monthNum)
  return monthNum
end

function CalendarPageNodeCtrl:manualRenderCardItem(data)
  for k, item in pairs(data) do
    local compItem, time, compData
    if self.view:isShowMutilComp(k) then
      print("<<==>> 271 ", k)
      compItem = UIPackage:createObject("activity_center_calendar", "activityTemplate")
      time = data[k].start_time
      compData = data[k]
    else
      print("<<==>> 572 ", k)
      compItem = UIPackage:createObject("activity_center_calendar", "doubleTemplate")
      time = data[k][1].start_time
      compData = data[k][1]
    end
    local posx = self:caculateXByIndex(k)
    print("<<==>> finalPosx: ", posx)
    compItem:setPosition(posx, 90)
    self.view.widgets.contentComp:addChild(compItem)
    compItem:setCustomData(k)
    table.insert(self.calendarCardItem, compItem)
    self.view:RenderCalendarTableItem(compItem, k)
    local progressItem = UIPackage:createObject("activity_center_calendar", "progressMark")
    local itemPosx = self:caculateProgressPosX(k, posx)
    progressItem:setPosition(itemPosx, 497)
    self.view.widgets.contentComp:addChild(progressItem)
    self.view:RenderCalendarProgressMark(progressItem, k)
    table.insert(self.calendarProgressMark, progressItem)
    local sameDay = self.view:isSameDay(getServerNow(), time)
    if sameDay and k > self.adapterDayIndex then
      self.adapterDayIndex = k
      self.adapterDayProgress = itemPosx + 35
    end
    local status = self.view:getCardItemStatus(compData)
    if status == 2 and k > self.minTimeDayIndex then
      self.minTimeDayIndex = k
      self.minTimeDayProgress = itemPosx + 35
    end
  end
  local width = self:caculateProgressWidth(#data)
  self.view.widgets.calendarProgressBar:setSize(width, 12)
  if self.adapterDayProgress > 0 then
    self.view.widgets.calendarProgressBar:setValue(self.adapterDayProgress / width * 100)
  elseif self.minTimeDayProgress > 0 then
    self.view.widgets.calendarProgressBar:setValue(self.minTimeDayProgress / width * 100)
  elseif 0 < #data then
    local posx = self:caculateXByIndex(1)
    local itemPosx = self:caculateProgressPosX(1, posx)
    local progress = itemPosx + 35
    self.view.widgets.calendarProgressBar:setValue(progress / width * 100)
  end
end

function CalendarPageNodeCtrl:caculateXByIndex(index)
  if index == 1 then
    return 30
  end
  local posx = 30
  for k = 1, index - 1 do
    if self.view:isShowMutilComp(k) then
      posx = posx + 271 + 40
    else
      posx = posx + 572 + 40
    end
  end
  return posx
end

function CalendarPageNodeCtrl:caculateProgressPosX(index, posx)
  local x = 0
  if self.view:isShowMutilComp(index) then
    x = posx + 136 - 30 - 15
  else
    x = posx + 271 - 30 - 15
  end
  return x
end

function CalendarPageNodeCtrl:caculateProgressWidth(len)
  local tmpWidth = 0
  local cardItem = self.calendarCardItem[len]
  if cardItem then
    local pos = cardItem:getPosition()
    if self.view:isShowMutilComp(len) then
      tmpWidth = pos.x + 271 + 40
    else
      tmpWidth = pos.x + 572 + 40
    end
  end
  return tmpWidth
end

function CalendarPageNodeCtrl:initCarlendarCardItemImg()
  local loadingDir = "data/http/calendarCardItemImg/"
  if not gFunc_isStdioDirExist(loadingDir) then
    gFunc_makeStdioDir(loadingDir)
  end
end

function CalendarPageNodeCtrl:calendarListRender(comp, idx, obj)
  print("CalendarPageNodeCtrl dynamicCalendarItemRes: ", idx)
  idx = idx + 1
  local calendarObject, item
  if self.view:isShowMutilComp(idx) then
    item = UIPackage:createObject("activity_center_calendar", "activityTemplate")
  else
    item = UIPackage:createObject("activity_center_calendar", "doubleTemplate")
  end
  comp:addChild(item)
  local templateBg = item:getChild("templateBg")
  local module = item:getChild("leftModule")
  self.view:RenderCalendarTableItem(item, idx)
end

function CalendarPageNodeCtrl:ScrollPageListCallback(comp, idx, obj)
  print("CalendarPageNodeCtrl ScrollPageListCallback")
end

function CalendarPageNodeCtrl:dynamicCalendarItemRes(comp, idx, obj)
  idx = idx + 1
  if idx % 2 == 0 then
    return "ui://activity_center_calendar/activityTemplate"
  else
    return "ui://activity_center_calendar/doubleTemplate"
  end
end

function CalendarPageNodeCtrl:clickSlideRightBtn()
  standReportEvent("21", "NEW_ACTIVITY_CENTER_CAL", "RightFlash", "click")
end

function CalendarPageNodeCtrl:clickSlideLeftBtn()
  standReportEvent("21", "NEW_ACTIVITY_CENTER_CAL", "LeftFlash", "click")
end
