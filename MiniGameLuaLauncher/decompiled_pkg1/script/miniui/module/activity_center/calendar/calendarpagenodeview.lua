local CalendarPageNodeView = Class("CalendarPageNodeView", ClassList.activityMainPageNodeView)
local instance

function CalendarPageNodeView:GetInst()
  if instance == nil then
    instance = ClassList.CalendarPageNodeView.instance()
  end
  return instance
end

function CalendarPageNodeView:GetViewItem(root)
  self.super.GetViewItem(self, root)
  local widgets = {}
  widgets.titleTxt = self.root:getChild("monthTxt")
  widgets.contentComp = self.root:getChild("content")
  widgets.slideRightBtn = self.root:getChild("slideRightBtn")
  widgets.slideLeftBtn = self.root:getChild("slideLeftBtn")
  widgets.calendarListView = widgets.contentComp:getChild("calendarList")
  widgets.calendarProgressBar = widgets.contentComp:getChild("calendarBar")
  self.widgets = widgets
end

function CalendarPageNodeView:isSameDay(time1, time2)
  local date1 = os.date("%Y-%m-%d", time1)
  local date2 = os.date("%Y-%m-%d", time2)
  return date1 == date2
end

function CalendarPageNodeView:getCardItemStatus(compData)
  local cardStatus = 0
  local currentTime = getServerNow()
  if currentTime > compData.start_time then
    if currentTime > compData.finish_time then
      cardStatus = 1
    else
      cardStatus = 2
    end
  else
    cardStatus = 3
  end
  return cardStatus
end

function CalendarPageNodeView:RenderCalendarSingleItem(comp, idx, childIndex)
  local compData
  if idx and childIndex then
    compData = self.define.showCalendarInfo[idx][childIndex]
  elseif idx then
    compData = self.define.showCalendarInfo[idx]
  end
  if comp and compData and next(compData) then
    local cardItemBg = comp:getChild("templateBg")
    local cardItemBtn = comp:getChild("activityBtn")
    local cadItemRole = comp:getChild("roleImg")
    local cardItemName = comp:getChild("activtyName")
    local status = self:getCardItemStatus(compData)
    local btnIcon = cardItemBtn:getChild("icon")
    local btnText = cardItemBtn:getChild("title")
    cardItemBg:setURL("ui://activity_center_calendar/img/ec_status" .. status .. "bg")
    btnIcon:setURL("ui://activity_center_calendar/img/ec_status" .. status .. "btn")
    if status == 1 then
      btnText:setText(GetS(55783))
      cardItemBtn:setTouchable(false)
    elseif status == 2 then
      btnText:setText(GetS(55785))
      cardItemBtn:setTouchable(true)
    else
      btnText:setText(GetS(55784))
      cardItemBtn:setTouchable(false)
    end
    local gameLang = tostring(get_game_lang())
    cardItemName:setText(compData.name[gameLang] or compData.name["0"])
    local url = compData.url[gameLang] or compData.url["0"]
    if url then
      self:loadPvpMapBackImage(url, cadItemRole)
    else
      cadItemRole:setURL("ui://activity_center_calendar/img/ec_role" .. status .. "cover")
    end
    cardItemBtn:setCustomData({idx = idx, childIndex = childIndex})
    if compData.click then
      local function clickButton()
        self:ReportClickJoin(cardItemBtn)
        
        if compData.click_param then
          g_jump_ui_switch[tonumber(compData.click)](compData.click_param)
        else
          g_jump_ui_switch[tonumber(compData.click)]()
        end
        if GetInst("MiniUIManager"):GetCtrl("activityCenterMainPage") then
          GetInst("MiniUIManager"):GetCtrl("activityCenterMainPage"):OnClickCloseBtn()
        end
      end
      
      local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
      MiniUIEventDispatcher:addEventListenerWithCaller(cardItemBtn, UIEventType_Click, clickButton, self)
    elseif status == 2 then
      cardItemBtn:setVisible(false)
    end
  end
end

function CalendarPageNodeView:RenderCalendarTableItem(item, idx)
  local data = self.define.showCalendarInfo[idx]
  if self:isShowMutilComp(idx) then
    self:RenderCalendarSingleItem(item, idx)
  else
    for k = 1, 2 do
      local sonItem = item:getChild("module" .. k)
      self:RenderCalendarSingleItem(sonItem, idx, k)
    end
  end
end

function CalendarPageNodeView:RenderCalendarProgressMark(item, idx)
  local timeText = item:getChild("timeTxt")
  local data
  if self:isShowMutilComp(idx) then
    data = self.define.showCalendarInfo[idx]
  else
    data = self.define.showCalendarInfo[idx][1]
  end
  if data and data.start_time then
    timeText:setText(tostring(os.date("%m/%d", data.start_time)))
  else
    timeText:setText("")
  end
end

function CalendarPageNodeView:isShowMutilComp(index)
  local itemData = self.define.showCalendarInfo[index]
  if itemData and itemData.id then
    return true
  end
  return false
end

function CalendarPageNodeView:loadPvpMapBackImage(url, uiTexture)
  if not uiTexture then
    return
  end
  local currentLang = get_game_lang() or 0
  local saveDir = "data/http/calendarCardItemImg/" .. currentLang .. "/"
  local filename = gFunc_getmd5(url)
  local filePath = string.format("data/http/calendarCardItemImg/%s/%s.png", currentLang, filename)
  if not gFunc_isStdioDirExist(saveDir) then
    gFunc_makeStdioDir(saveDir)
  end
  if gFunc_isStdioFileExist(filePath) then
    local fsize = gFunc_getStdioFileSize(filePath) / 1000
    if 0 < fsize then
      if tolua.isnull(uiTexture) then
        return
      end
      uiTexture:setURL(filePath)
      return
    end
  end
  
  local function downloadFinish(data)
    if gFunc_isStdioFileExist(filePath) then
      local fsize = gFunc_getStdioFileSize(filePath) / 1000
      if 0 < fsize then
        if tolua.isnull(uiTexture) then
          return
        end
        uiTexture:setURL(filePath)
      end
    end
  end
  
  ns_http.func.downloadPng(url, filePath, nil, nil, downloadFinish)
end

function CalendarPageNodeView:ReportClickJoin(cardItemBtn)
  local btnCustomData = cardItemBtn:getCustomData()
  local idx = btnCustomData.idx
  local childIndex = btnCustomData.childIndex
  local compData
  if idx and childIndex then
    compData = self.define.showCalendarInfo[idx][childIndex]
  elseif idx then
    compData = self.define.showCalendarInfo[idx]
  end
  local actIds = {}
  for i, v in ipairs(self.define.showCalendarInfo) do
    if not v[1] then
      table.insert(actIds, v.id)
    else
      for _, act in ipairs(v) do
        table.insert(actIds, act.id)
      end
    end
  end
  local reportInfo = {
    act_id = compData.id,
    slot = idx,
    standby1 = table.concat(actIds, ",")
  }
  standReportEvent("21", "NEW_ACTIVITY_CENTER_CAL", "JoinActivity", "click", reportInfo)
end
