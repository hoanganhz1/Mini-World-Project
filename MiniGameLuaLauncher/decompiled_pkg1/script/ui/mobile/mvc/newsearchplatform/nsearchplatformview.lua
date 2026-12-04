local NSearchPlatformView = Class("NSearchPlatformView", ClassList.UIBaseView)

function NSearchPlatformView:Create(param)
  return ClassList.NSearchPlatformView.new(param)
end

function NSearchPlatformView:Init()
  self:InitConstDefine()
  self:LoadWidgets()
  self.m_widgetBindPlayerInfo = {}
  self.m_widgetBindRoomInfo = {}
  self.m_widgetBindMapInfo = {}
  self.m_curShowCacheData = {}
  self.m_curShowCacheData_mt = {
    __index = function(tbl, key)
      if key == "searchKey" then
        tbl[key] = ""
      elseif key == "searchOpType" then
        tbl[key] = 1
      else
        tbl[key] = {}
      end
      return rawget(tbl, key)
    end
  }
  setmetatable(self.m_curShowCacheData, self.m_curShowCacheData_mt)
end

function NSearchPlatformView:Reset()
  self:ShowDefaultFrame()
  self:UpdateEditBoxStr("")
  for key, value in pairs(self.m_curShowCacheData) do
    self.m_curShowCacheData[key] = nil
  end
  return self:UpdateTabBtnStatus()
end

function NSearchPlatformView:GetDeepChild(parent, ...)
  if not parent then
    return nil
  end
  local arg = {
    ...
  }
  arg = table.concat(arg)
  return self:GetChild(arg, parent)
end

function NSearchPlatformView:FuncHandler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function NSearchPlatformView:SetWidgetShow(widget, value)
  if widget then
    if value then
      widget:Show()
    else
      widget:Hide()
    end
  end
end

function NSearchPlatformView:InitConstDefine()
  self.CONST_DEFINE = {}
  self.CONST_DEFINE.HotWordMaxLimit = 25
  self.CONST_DEFINE.HotWordLineLimit = 3
  self.CONST_DEFINE.HotWordWidthLimit = 638
  self.CONST_DEFINE.HotWordInterval = {x = 20, y = 15}
  self.CONST_DEFINE.HotWordFirstAnchor = {
    point = "topleft",
    relativePoint = "topleft",
    x = 32,
    y = 92
  }
  self.CONST_DEFINE.RecordMaxLimit = 10
  self.CONST_DEFINE.RecordLineLimit = 3
  self.CONST_DEFINE.RecordWidthLimit = 458
  self.CONST_DEFINE.RecordInterval = {x = 20, y = 15}
  self.CONST_DEFINE.RecordFirstAnchor = {
    point = "topleft",
    relativePoint = "topleft",
    x = 32,
    y = 92
  }
  self.CONST_DEFINE.ResultTabWidgetCount = 4
  self.CONST_DEFINE.ResultTabCfg = {
    {
      categoryType = self.define.searchType.ct_common,
      subType = self.define.searchType.common_st_all,
      text = GetS(21860),
      updateResultFunc = self.ShowCommonResult
    },
    {
      categoryType = self.define.searchType.ct_common,
      subType = self.define.searchType.common_st_player,
      text = GetS(21861),
      updateResultFunc = self.ShowPlayerResult
    },
    {
      categoryType = self.define.searchType.ct_common,
      subType = self.define.searchType.common_st_room,
      text = GetS(21862),
      updateResultFunc = self.ShowRoomResult
    }
  }
  for index, value in ipairs(self.CONST_DEFINE.ResultTabCfg) do
    value.checkKey = self:LocalGenKey(value.categoryType, value.subType)
  end
  self.CONST_DEFINE.ResultListLayoutCfg = {
    x = 11,
    intervalX = 22,
    intervalY = 10,
    itemWidth = 564,
    itemHeight = 130
  }
  self.CONST_DEFINE.PlayerTemplateName = "NSP_PlayerTemplate"
  self.CONST_DEFINE.RoomTemplateName = "NSP_RoomTemplate"
  self.CONST_DEFINE.MapTemplateName = "NSP_ArchiveTemplate"
  self.CONST_DEFINE.ListColumn = 2
end

function NSearchPlatformView:LocalGenKey(a, b)
  return string.format("lgk_%s_%s", tostring(a), tostring(b))
end

function NSearchPlatformView:LoadWidgets()
  self.widget = {}
  self.widget.closeBtn = self:GetDeepChild(self.root, "CloseBtn")
  self.widget.inputEdit = self:GetDeepChild(self.root, "Input", "Edit")
  RegNotFilterEditBox(self.widget.inputEdit:GetName())
  self.widget.searchBtn = self:GetDeepChild(self.root, "Input", "SearchBtn")
  self.widget.inputClearBtn = self:GetDeepChild(self.root, "Input", "ClearBtn")
  self.widget.defaultFrame = self:GetDeepChild(self.root, "DefaultFrame")
  self.widget.hotWordSwitchBtn = self:GetDeepChild(self.widget.defaultFrame, "HotWordFrame", "SwitchBtn")
  self.widget.hotBtns = {}
  for index = 1, self.CONST_DEFINE.HotWordMaxLimit do
    local item = self:GetDeepChild(self.widget.defaultFrame, "HotWordFrame", "Item" .. index)
    if not item then
      break
    end
    local st = {
      base = item,
      name = self:GetDeepChild(item, "Name"),
      fire = self:GetDeepChild(item, "FireMark")
    }
    table.insert(self.widget.hotBtns, st)
    self:SetWidgetShow(item, false)
  end
  self.widget.noRecordTip = self:GetDeepChild(self.widget.defaultFrame, "RecordFrame", "NoRecordTip")
  self.widget.recordClearBtn = self:GetDeepChild(self.widget.defaultFrame, "RecordFrame", "ClearBtn")
  self.widget.recordBtns = {}
  for index = 1, self.CONST_DEFINE.RecordMaxLimit do
    local item = self:GetDeepChild(self.widget.defaultFrame, "RecordFrame", "Item" .. index)
    if not item then
      break
    end
    local st = {
      base = item,
      name = self:GetDeepChild(item, "Name")
    }
    table.insert(self.widget.recordBtns, st)
    self:SetWidgetShow(item, false)
  end
  self.widget.resultFrame = self:GetDeepChild(self.root, "SearchResultFrame")
  self.widget.resultTabBtns = {}
  for index = 1, self.CONST_DEFINE.ResultTabWidgetCount do
    local item = self:GetDeepChild(self.widget.resultFrame, "TabBtn" .. index)
    local cfg = self.CONST_DEFINE.ResultTabCfg[index]
    if cfg then
      local name = self:GetDeepChild(item, "Fnt")
      local normalBg = self:GetDeepChild(item, "Normal")
      local checkedBg = self:GetDeepChild(item, "CheckedBG")
      name:SetText(cfg.text)
      item:SetClientID(index)
      table.insert(self.widget.resultTabBtns, index, {
        base = item,
        name = name,
        normalBg = normalBg,
        checkedBg = checkedBg,
        cfg = cfg
      })
    else
      item:SetClientID(0)
      self:SetWidgetShow(item, false)
    end
  end
  self.widget.resultCommonList = self:GetDeepChild(self.widget.resultFrame, "CommonResultList")
  _G[self.widget.resultCommonList:GetName() .. "_tableCellAtIndex"] = self:FuncHandler(self, self.CommonListUpdateCellInfo)
  _G[self.widget.resultCommonList:GetName() .. "_numberOfCellsInTableView"] = self:FuncHandler(self, self.CommonListGetCellCount)
  _G[self.widget.resultCommonList:GetName() .. "_tableCellSizeForIndex"] = self:FuncHandler(self, self.CommonListGetCellSize)
  _G[self.widget.resultCommonList:GetName() .. "_tableCellWillRecycle"] = self:FuncHandler(self, self.CommonListRecycleCell)
  self.widget.resultCommonPlayerWidgets = {}
  self.widget.resultCommonPlayerWidgets.base = self:GetDeepChild(self.widget.resultCommonList, "Plane", "PlayerPart")
  self.widget.resultCommonPlayerWidgets.players = {
    self:GetDeepChild(self.widget.resultCommonPlayerWidgets.base, "PlayerA"),
    self:GetDeepChild(self.widget.resultCommonPlayerWidgets.base, "PlayerB")
  }
  self.widget.resultCommonPlayerWidgets.moreBtn = self:GetDeepChild(self.widget.resultCommonPlayerWidgets.base, "MoreBtn")
  self.widget.resultCommonPlayerWidgets.oriHeight = self.widget.resultCommonPlayerWidgets.base:GetHeight()
  self.widget.resultCommonRoomWidgets = {}
  self.widget.resultCommonRoomWidgets.base = self:GetDeepChild(self.widget.resultCommonList, "Plane", "RoomPart")
  self.widget.resultCommonRoomWidgets.rooms = {
    self:GetDeepChild(self.widget.resultCommonRoomWidgets.base, "RoomA"),
    self:GetDeepChild(self.widget.resultCommonRoomWidgets.base, "RoomB")
  }
  self.widget.resultCommonRoomWidgets.moreBtn = self:GetDeepChild(self.widget.resultCommonRoomWidgets.base, "MoreBtn")
  self.widget.resultCommonRoomWidgets.oriHeight = self.widget.resultCommonRoomWidgets.base:GetHeight()
  self.widget.resultCommonMapWidgets = {}
  self.widget.resultCommonMapWidgets.base = self:GetDeepChild(self.widget.resultCommonList, "Plane", "MapPart")
  self.widget.resultCommonMapWidgets.oriHeight = self.widget.resultCommonMapWidgets.base:GetHeight()
  self.widget.resultPlayerList = self:GetDeepChild(self.widget.resultFrame, "PlayerResultList")
  _G[self.widget.resultPlayerList:GetName() .. "_tableCellAtIndex"] = self:FuncHandler(self, self.PlayerListUpdateCellInfo)
  _G[self.widget.resultPlayerList:GetName() .. "_numberOfCellsInTableView"] = self:FuncHandler(self, self.PlayerListGetCellCount)
  _G[self.widget.resultPlayerList:GetName() .. "_tableCellSizeForIndex"] = self:FuncHandler(self, self.PlayerListGetCellSize)
  _G[self.widget.resultPlayerList:GetName() .. "_tableCellWillRecycle"] = self:FuncHandler(self, self.PlayerListRecycleCell)
  self.widget.resultRoomList = self:GetDeepChild(self.widget.resultFrame, "RoomResultList")
  _G[self.widget.resultRoomList:GetName() .. "_tableCellAtIndex"] = self:FuncHandler(self, self.RoomListUpdateCellInfo)
  _G[self.widget.resultRoomList:GetName() .. "_numberOfCellsInTableView"] = self:FuncHandler(self, self.RoomListGetCellCount)
  _G[self.widget.resultRoomList:GetName() .. "_tableCellSizeForIndex"] = self:FuncHandler(self, self.RoomListGetCellSize)
  _G[self.widget.resultRoomList:GetName() .. "_tableCellWillRecycle"] = self:FuncHandler(self, self.RoomListRecycleCell)
  self.widget.resultLists = {
    self.widget.resultCommonList,
    self.widget.resultPlayerList,
    self.widget.resultRoomList
  }
  self.widget.resultNull = self:GetDeepChild(self.widget.resultFrame, "NullResult")
  if get_game_lang() == gb_enumLang.LANGUAGE_THA then
    self.widget.inputEdit:setMaxChar(200)
  end
end

function NSearchPlatformView:CommonListUpdateCellInfo(tableView, index)
  local templateName = self.CONST_DEFINE.MapTemplateName
  local cell, uiIndex = tableView:dequeueCell(0)
  if not cell then
    local itemName = tableView:GetName() .. "Btn" .. uiIndex
    local tableViewName = tableView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, tableViewName)
  end
  if index < self.CONST_DEFINE.ListColumn then
    self:SetWidgetShow(cell, false)
  else
    self:SetWidgetShow(cell, true)
    index = index - self.CONST_DEFINE.ListColumn + 1
    local reportTab = {}
    if self.m_curShowCacheData.maps[index] then
      reportTab = {
        standby1 = 1,
        standby2 = self.m_curShowCacheData.searchOpType,
        standby3 = self.m_curShowCacheData.searchKey,
        cid = self.m_curShowCacheData.maps[index].owid,
        slot = index
      }
    end
    pcall(function()
      self:RefreshMapItem(self.m_curShowCacheData.maps[index], cell, reportTab)
    end)
  end
  return cell
end

function NSearchPlatformView:CommonListGetCellCount(tableView)
  return #self.m_curShowCacheData.maps + self.CONST_DEFINE.ListColumn
end

function NSearchPlatformView:CommonListGetCellSize(tableView, index)
  local height = 130
  if index < self.CONST_DEFINE.ListColumn * 2 then
    height = -10
    height = height + self.widget.resultCommonPlayerWidgets.base:GetHeight()
    height = height + self.widget.resultCommonRoomWidgets.base:GetHeight()
    height = height + self.widget.resultCommonMapWidgets.base:GetHeight()
  end
  local colidx = math.mod(index, self.CONST_DEFINE.ListColumn)
  return colidx * 586 + 11, 10, 564, height
end

function NSearchPlatformView:CommonListRecycleCell(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function NSearchPlatformView:PlayerListUpdateCellInfo(tableView, index)
  local templateName = self.CONST_DEFINE.PlayerTemplateName
  local cell, uiIndex = tableView:dequeueCell(0)
  if not cell then
    local itemName = tableView:GetName() .. "Btn" .. uiIndex
    local tableViewName = tableView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, tableViewName)
  end
  index = index + 1
  self:SetWidgetShow(cell, true)
  local reportTab = {}
  if self.m_curShowCacheData.players[index] then
    reportTab = {
      standby1 = 2,
      standby2 = self.m_curShowCacheData.searchOpType,
      standby3 = self.m_curShowCacheData.searchKey,
      cid = self.m_curShowCacheData.players[index].uin,
      slot = index
    }
  end
  pcall(function()
    self:RefreshPlayerItem(self.m_curShowCacheData.players[index], cell, reportTab)
  end)
  return cell
end

function NSearchPlatformView:PlayerListGetCellCount(tableView)
  return #self.m_curShowCacheData.players
end

function NSearchPlatformView:PlayerListGetCellSize(tableView, index)
  local height = 130
  local colidx = math.mod(index, self.CONST_DEFINE.ListColumn)
  return colidx * 586 + 11, 10, 564, height
end

function NSearchPlatformView:PlayerListRecycleCell(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function NSearchPlatformView:RoomListUpdateCellInfo(tableView, index)
  local templateName = self.CONST_DEFINE.RoomTemplateName
  local cell, uiIndex = tableView:dequeueCell(0)
  if not cell then
    local itemName = tableView:GetName() .. "Btn" .. uiIndex
    local tableViewName = tableView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, tableViewName)
  end
  self:SetWidgetShow(cell, true)
  index = index + 1
  local reportTab = {}
  if self.m_curShowCacheData.roomlist[index] then
    local tb = AllRoomManager:CalculateRoomDescReportTb(self.m_curShowCacheData.roomlist[index]) or {}
    reportTab = {
      standby1 = 3,
      standby2 = self.m_curShowCacheData.searchOpType,
      standby3 = self.m_curShowCacheData.searchKey,
      cid = tb.cid,
      slot = index
    }
  end
  pcall(function()
    self:RefreshRoomItem(self.m_curShowCacheData.roomlist[index], cell, index, reportTab)
  end)
  return cell
end

function NSearchPlatformView:RoomListGetCellCount(tableView)
  return #self.m_curShowCacheData.roomlist
end

function NSearchPlatformView:RoomListGetCellSize(tableView, index)
  local height = 130
  local colidx = math.mod(index, self.CONST_DEFINE.ListColumn)
  return colidx * 586 + 11, 10, 564, height
end

function NSearchPlatformView:RoomListRecycleCell(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function NSearchPlatformView:UpdateHotWords(hotWords, switchedWords, reportRequestID)
  hotWords = hotWords or {}
  switchedWords = switchedWords or {}
  local num = #hotWords
  num = num > #self.widget.hotBtns and #self.widget.hotBtns or num
  self:SetWidgetShow(self.widget.hotWordSwitchBtn, false)
  for _, widget in ipairs(self.widget.hotBtns) do
    self:SetWidgetShow(widget.base, false)
  end
  if num == 0 then
    self:ShowNoSearchTip(true)
    return
  else
    self:ShowNoSearchTip(false)
  end
  local sum1 = 0
  local curLine = 0
  local showCount = 0
  local seqX = self.CONST_DEFINE.HotWordInterval.x
  local seqY = self.CONST_DEFINE.HotWordInterval.y
  local widthLimit = self.CONST_DEFINE.HotWordWidthLimit
  local lineLimit = self.CONST_DEFINE.HotWordLineLimit
  local anchor = self.CONST_DEFINE.HotWordFirstAnchor
  local reportSlots = {}
  local reportWords = {}
  for i, hotWordWidget in ipairs(self.widget.hotBtns) do
    local hotwordBtn = hotWordWidget.base
    local hotwordName = hotWordWidget.name
    local fireMark = hotWordWidget.fire
    if i <= num and curLine < lineLimit then
      local wordStr = hotWords[i].word or ""
      wordStr = ReplaceFilterString(wordStr)
      hotwordName:SetSize(1024, 25)
      hotwordName:SetText(wordStr)
      hotwordBtn:SetClientString(wordStr)
      hotwordBtn:SetClientUserData(0, i)
      self:SetWidgetShow(fireMark, hotWords[i].fire)
      local tempBtnSizeAdd = 20
      if hotWords[i].fire then
        tempBtnSizeAdd = 60
      end
      local scy = 20 / hotwordName:GetTextExtentHeight(wordStr)
      hotwordBtn:SetSize(hotwordName:GetTextExtentWidth(wordStr) * scy + tempBtnSizeAdd, 50)
      hotwordName:SetSize(hotwordName:GetTextExtentWidth(wordStr) * scy + tempBtnSizeAdd, 25)
      local width = hotwordBtn:GetWidth()
      local height = hotwordBtn:GetHeight()
      if widthLimit < sum1 + width then
        sum1 = 0
        curLine = curLine + 1
      end
      if lineLimit > curLine then
        showCount = showCount + 1
        if sum1 == 0 then
          local tt = hotwordBtn:GetParent()
          hotwordBtn:SetPoint(anchor.point, hotwordBtn:GetParent(), anchor.relativePoint, anchor.x, (height + seqY) * curLine + anchor.y)
        else
          hotwordBtn:SetPoint("left", self.widget.hotBtns[i - 1].base:GetName(), "right", seqX, 0)
        end
        sum1 = sum1 + width + seqX
        self:SetWidgetShow(hotwordBtn, true)
        table.insert(reportSlots, i + #switchedWords)
        table.insert(reportWords, wordStr)
      end
    end
  end
  self.define.ReportFunc("SEARCH_HOT_WORDS", "HotWordsCard", "view", {
    slot = table.concat(reportSlots, ","),
    standby1 = table.concat(reportWords, ",")
  }, reportRequestID)
  if showCount < #hotWords or 0 < #switchedWords then
    self:SetWidgetShow(self.widget.hotWordSwitchBtn, true)
    self.define.ReportFunc("SEARCH_HOT_WORDS", "ChangeOneBatch", "view", nil, reportRequestID)
  end
  return showCount
end

function NSearchPlatformView:UpdateRecords(records)
  records = records or {}
  local num = #records
  num = num > #self.widget.recordBtns and #self.widget.recordBtns or num
  for _, widget in ipairs(self.widget.recordBtns) do
    self:SetWidgetShow(widget.base, false)
  end
  if num == 0 then
    self:SetWidgetShow(self.widget.recordClearBtn, false)
    self:ShowNoRecordView(true)
    self.define.ReportFunc("SEARCH_HISTORY", "HistoryWordCard", "view", {standby1 = ""})
    return
  elseif 0 < num then
    self:ShowNoRecordView(false)
    self:SetWidgetShow(self.widget.noRecordTip, false)
  end
  local sum1 = 0
  local curLine = 0
  local showCount = 0
  local seqX = self.CONST_DEFINE.RecordInterval.x
  local seqY = self.CONST_DEFINE.RecordInterval.y
  local widthLimit = self.CONST_DEFINE.RecordWidthLimit
  local lineLimit = self.CONST_DEFINE.RecordLineLimit
  local anchor = self.CONST_DEFINE.RecordFirstAnchor
  local reportWords = {}
  for i, recordWidget in ipairs(self.widget.recordBtns) do
    local recordBtn = recordWidget.base
    local recordName = recordWidget.name
    if i <= num and curLine < lineLimit then
      local wordStr = records[i].word or ""
      table.insert(reportWords, wordStr)
      recordName:SetText(wordStr)
      recordBtn:SetClientString(wordStr)
      recordBtn:SetClientUserData(0, i)
      local len = getStringCharCount(recordName:GetText())
      recordBtn:SetSize(len * 28 + 26, 50)
      recordName:SetSize(len * 28, 25)
      local scy = 20 / recordName:GetTextExtentHeight(wordStr)
      recordBtn:SetSize(recordName:GetTextExtentWidth(wordStr) * scy + 26, 50)
      recordName:SetSize(recordName:GetTextExtentWidth(wordStr) * scy + 26, 25)
      local width = recordBtn:GetWidth()
      local height = recordBtn:GetHeight()
      if widthLimit < sum1 + width then
        sum1 = 0
        curLine = curLine + 1
      end
      if lineLimit > curLine then
        showCount = showCount + 1
        if sum1 == 0 then
          local tt = recordBtn:GetParent()
          recordBtn:SetPoint(anchor.point, recordBtn:GetParent(), anchor.relativePoint, anchor.x, (height + seqY) * curLine + anchor.y)
        else
          recordBtn:SetPoint("left", self.widget.recordBtns[i - 1].base:GetName(), "right", seqX, 0)
        end
        sum1 = sum1 + width + seqX
        self:SetWidgetShow(recordBtn, true)
      end
    end
  end
  local _reportWords = table.concat(reportWords, ",")
  print("\230\181\139\232\175\149\230\144\156\231\180\162\230\160\143 \229\142\134\229\143\178\232\175\141 _reportWords=", _reportWords)
  self.define.ReportFunc("SEARCH_HISTORY", "HistoryWordCard", "view", {standby1 = _reportWords})
  if 0 < showCount then
    self:SetWidgetShow(self.widget.recordClearBtn, true)
    self.define.ReportFunc("SEARCH_HISTORY", "Clear", "view")
  end
  return showCount
end

function NSearchPlatformView:UpdateEditBoxStr(text)
  if "string" ~= type(text) then
    return
  end
  self.widget.inputEdit:SetText(text)
end

function NSearchPlatformView:GetInputEditBox()
  return self.widget.inputEdit
end

function NSearchPlatformView:GetInputStr()
  return self.widget.inputEdit:GetText()
end

function NSearchPlatformView:OnTextChangedShowInputClearBtn()
  local text = self:GetInputStr()
  self:SetWidgetShow(self.widget.inputClearBtn, text ~= "")
end

function NSearchPlatformView:GetTabBtnInfo(btnFrame)
  local cfg
  if btnFrame then
    local index = btnFrame:GetClientID()
    if index then
      cfg = self.widget.resultTabBtns[index].cfg
    end
  end
  cfg = cfg or self.CONST_DEFINE.ResultTabCfg[1]
  return cfg.categoryType, cfg.subType
end

function NSearchPlatformView:UpdateTabBtnStatus(categoryType, subType)
  local cfg = {categoryType = categoryType, subType = subType}
  if not cfg.categoryType or not cfg.subType then
    cfg = self.CONST_DEFINE.ResultTabCfg[1]
  end
  local floorCfg = self.CONST_DEFINE.ResultTabCfg[1]
  local retWidget, floorWidget
  for key, value in pairs(self.widget.resultTabBtns) do
    value.base:Enable()
    self:SetWidgetShow(value.normalBg, true)
    self:SetWidgetShow(value.checkedBg, false)
    value.name:SetTextColor(191, 228, 227)
    if value.cfg then
      if floorCfg.categoryType == value.cfg.categoryType and floorCfg.subType == value.cfg.subType then
        floorWidget = value
      end
      if cfg.categoryType == value.cfg.categoryType and cfg.subType == value.cfg.subType then
        retWidget = value
      end
    end
  end
  retWidget = retWidget or floorWidget
  retWidget.base:Disable()
  self:SetWidgetShow(retWidget.normalBg, false)
  self:SetWidgetShow(retWidget.checkedBg, true)
  retWidget.name:SetTextColor(76, 76, 76)
  return retWidget.cfg.categoryType, retWidget.cfg.subType
end

function NSearchPlatformView:ShowDefaultFrame()
  self:SetWidgetShow(self.widget.defaultFrame, true)
  self:SetWidgetShow(self.widget.resultFrame, false)
  self:ClearWidgetBindPlayerInfo()
  self:ClearWidgetBindRoomInfo()
  self:ClearWidgetBindMapInfo()
  for index, value in ipairs(self.CONST_DEFINE.ResultTabCfg) do
    if localGk == value.checkKey then
      hasDataShow = value.updateResultFunc(self, {}, true)
    end
  end
end

function NSearchPlatformView:GetResultFrameIsShow()
  return IsUIFrameShown(self.widget.resultFrame:GetName())
end

function NSearchPlatformView:UpdateResult(categoryType, subType, datas, hideNoResult)
  self:SetWidgetShow(self.widget.defaultFrame, false)
  self:SetWidgetShow(self.widget.resultFrame, true)
  local localGk = self:LocalGenKey(categoryType, subType)
  local finded = false
  local hasDataShow = false
  for index, value in ipairs(self.CONST_DEFINE.ResultTabCfg) do
    if localGk == value.checkKey then
      hasDataShow = value.updateResultFunc(self, datas, hideNoResult)
      finded = true
      break
    end
  end
  if not finded then
    hasDataShow = self.CONST_DEFINE.ResultTabCfg[1].updateResultFunc(self, datas, hideNoResult)
  end
  return hasDataShow
end

function NSearchPlatformView:CacheShowData(datas)
  self.m_curShowCacheData.players = datas.players or {}
  self.m_curShowCacheData.roomlist = datas.roomlist or {}
  self.m_curShowCacheData.maps = datas.maps or {}
  self.m_curShowCacheData.searchKey = datas.cacheKey or ""
  self.m_curShowCacheData.searchOpType = datas.searchOpType or 1
end

function NSearchPlatformView:ShowCommonResult(datas, hideNoResult)
  for _, list in ipairs(self.widget.resultLists) do
    self:SetWidgetShow(list, false)
  end
  self:CacheShowData(datas)
  local hasData = false
  local viewcount = 0
  if 0 < #self.m_curShowCacheData.players then
    hasData = true
    self:SetWidgetShow(self.widget.resultCommonPlayerWidgets.base, true)
    self.widget.resultCommonPlayerWidgets.base:SetHeight(self.widget.resultCommonPlayerWidgets.oriHeight)
    self:SetWidgetShow(self.widget.resultCommonPlayerWidgets.moreBtn, #self.m_curShowCacheData.players > #self.widget.resultCommonPlayerWidgets.players)
    for index, widget in ipairs(self.widget.resultCommonPlayerWidgets.players) do
      local reportTab = {}
      if self.m_curShowCacheData.players[index] then
        reportTab = {
          standby1 = 1,
          standby2 = self.m_curShowCacheData.searchOpType,
          standby3 = self.m_curShowCacheData.searchKey,
          cid = self.m_curShowCacheData.players[index].uin,
          slot = index
        }
      end
      self:RefreshPlayerItem(self.m_curShowCacheData.players[index], widget, reportTab)
      viewcount = viewcount + 1
    end
  else
    self:SetWidgetShow(self.widget.resultCommonPlayerWidgets.base, false)
    self.widget.resultCommonPlayerWidgets.base:SetHeight(0)
  end
  if 0 < #self.m_curShowCacheData.roomlist then
    hasData = true
    self:SetWidgetShow(self.widget.resultCommonRoomWidgets.base, true)
    self.widget.resultCommonRoomWidgets.base:SetHeight(self.widget.resultCommonRoomWidgets.oriHeight)
    self:SetWidgetShow(self.widget.resultCommonRoomWidgets.moreBtn, #self.m_curShowCacheData.roomlist > #self.widget.resultCommonRoomWidgets.rooms)
    for index, widget in ipairs(self.widget.resultCommonRoomWidgets.rooms) do
      local reportTab = {}
      if self.m_curShowCacheData.roomlist[index] then
        local tb = AllRoomManager:CalculateRoomDescReportTb(self.m_curShowCacheData.roomlist[index]) or {}
        reportTab = {
          standby1 = 1,
          standby2 = self.m_curShowCacheData.searchOpType,
          standby3 = self.m_curShowCacheData.searchKey,
          cid = tb.cid,
          slot = index
        }
      end
      self:RefreshRoomItem(self.m_curShowCacheData.roomlist[index], widget, index, reportTab)
      viewcount = viewcount + 1
    end
  else
    self:SetWidgetShow(self.widget.resultCommonRoomWidgets.base, false)
    self.widget.resultCommonRoomWidgets.base:SetHeight(0)
  end
  if 0 < #self.m_curShowCacheData.maps then
    hasData = true
    self:SetWidgetShow(self.widget.resultCommonMapWidgets.base, true)
    self.widget.resultCommonMapWidgets.base:SetHeight(self.widget.resultCommonMapWidgets.oriHeight)
  else
    self:SetWidgetShow(self.widget.resultCommonMapWidgets.base, false)
    self.widget.resultCommonMapWidgets.base:SetHeight(0)
  end
  viewcount = viewcount + #self.m_curShowCacheData.maps
  local listWidth = self.widget.resultCommonList:GetRealWidth2()
  local listHeight = self.widget.resultCommonList:GetRealHeight2()
  local row = math.ceil(#self.m_curShowCacheData.maps / self.CONST_DEFINE.ListColumn)
  self.widget.resultCommonList:initData(listWidth, listHeight, row, 2, false)
  self:SetWidgetShow(self.widget.resultCommonList, hasData)
  if hideNoResult then
    self:SetWidgetShow(self.widget.resultNull, false)
  else
    self:SetWidgetShow(self.widget.resultNull, not hasData)
  end
  if not hideNoResult then
    self:ReportSearchResult(hasData, 1, self.m_curShowCacheData.searchOpType, self.m_curShowCacheData.searchKey, datas)
  end
  return hasData
end

function NSearchPlatformView:ReportSearchResult(_hasData, _searchType, _searchOpType, _searchContent, _result)
  local evtTab = {
    standby1 = _searchContent,
    standby2 = _searchType,
    standby3 = _searchContent
  }
  if _searchType == 1 then
    evtTab.object_uin = _searchContent
  end
  if _hasData then
    if _result and _result.maps then
      local cids = ""
      for i, v in ipairs(_result.maps) do
        if i == 1 then
          cids = tostring(v.owid)
        else
          cids = cids + "," + tostring(v.owid)
        end
      end
      evtTab.cid = cids
    end
    self.define.ReportFunc("SEARCH_RESULT", "ContentCard", "view", evtTab)
  else
    self.define.ReportFunc("SEARCH_RESULT", "ContentCard", "view", evtTab)
  end
end

function NSearchPlatformView:ShowRoomResult(datas, hideNoResult)
  for _, list in ipairs(self.widget.resultLists) do
    self:SetWidgetShow(list, false)
  end
  self:CacheShowData(datas)
  local listWidth = self.widget.resultRoomList:GetRealWidth2()
  local listHeight = self.widget.resultRoomList:GetRealHeight2()
  local row = math.ceil(#self.m_curShowCacheData.roomlist / self.CONST_DEFINE.ListColumn)
  self.widget.resultRoomList:initData(listWidth, listHeight, row, 2, false)
  local hasData = #self.m_curShowCacheData.roomlist > 0
  self:SetWidgetShow(self.widget.resultRoomList, hasData)
  if hideNoResult then
    self:SetWidgetShow(self.widget.resultNull, false)
  else
    self:SetWidgetShow(self.widget.resultNull, not hasData)
  end
  if not hideNoResult then
    self:ReportSearchResult(hasData, 3, self.m_curShowCacheData.searchOpType, self.m_curShowCacheData.searchKey, datas)
  end
  return #self.m_curShowCacheData.roomlist > 0
end

function NSearchPlatformView:ShowPlayerResult(datas, hideNoResult)
  for _, list in ipairs(self.widget.resultLists) do
    self:SetWidgetShow(list, false)
  end
  self:SetWidgetShow(self.widget.resultPlayerList, true)
  self:CacheShowData(datas)
  local listWidth = self.widget.resultPlayerList:GetRealWidth2()
  local listHeight = self.widget.resultPlayerList:GetRealHeight2()
  local row = math.ceil(#self.m_curShowCacheData.players / self.CONST_DEFINE.ListColumn)
  self.widget.resultPlayerList:initData(listWidth, listHeight, row, 2, false)
  local hasData = #self.m_curShowCacheData.players > 0
  self:SetWidgetShow(self.widget.resultPlayerList, hasData)
  if hideNoResult then
    self:SetWidgetShow(self.widget.resultNull, false)
  else
    self:SetWidgetShow(self.widget.resultNull, not hasData)
  end
  if not hideNoResult then
    self:ReportSearchResult(hasData, 2, self.m_curShowCacheData.searchOpType, self.m_curShowCacheData.searchKey, datas)
  end
  return #self.m_curShowCacheData.players > 0
end

function NSearchPlatformView:RefreshPlayerItem(playerInfo, widget, reportTab)
  if not playerInfo then
    self:SetWidgetShow(widget, false)
    return
  end
  self:SetWidgetShow(widget, true)
  local iconBtn = self:GetDeepChild(widget, "Pic")
  local icon = self:GetDeepChild(widget, "Pic", "Icon")
  local iconBox = self:GetDeepChild(widget, "Pic", "IconBox")
  local name = self:GetDeepChild(widget, "Name")
  local uin = self:GetDeepChild(widget, "UID")
  local funCount = self:GetDeepChild(widget, "FunCount")
  local mapCount = self:GetDeepChild(widget, "MapCount")
  local followBtn = self:GetDeepChild(widget, "Follow")
  local country = self:GetDeepChild(widget, "CountryFlag")
  if playerInfo.profile.RoleInfo and playerInfo.profile.RoleInfo.NickName then
    local text = JoinHighlightString(playerInfo.profile.RoleInfo.NickName, self.m_curShowCacheData.searchKey)
    name:SetText(ReplaceFilterString(text))
    HeadCtrl:SetPlayerHeadByUin(icon:GetName(), playerInfo.uin, playerInfo.profile.RoleInfo.head_id, playerInfo.profile.RoleInfo.SkinID, playerInfo.profile.RoleInfo.HasAvatar)
    iconBox:SetTexture(HeadFrameCtrl:getTexPath(playerInfo.profile.head_frame_id or 1))
    if AreaFlagMgr then
      AreaFlagMgr:RefreshCountryFlag(playerInfo.uin, country)
      AreaFlagMgr:AdapterFlagPosition(ReplaceFilterString(text), name, country, -2)
    end
  end
  uin:SetText("(" .. getShortUin(playerInfo.uin) .. ")")
  funCount:SetText(playerInfo.profile.fun_count)
  mapCount:SetText(playerInfo.profile.map_count)
  self:SetWidgetShow(followBtn, playerInfo.uin ~= AccountManager:getUin())
  if playerInfo.uin ~= AccountManager:getUin() then
    self:RefreshPlayerItemFollowed(followBtn, not CanFollowPlayer(playerInfo.uin))
  end
  iconBtn:SetClientUserData(0, playerInfo.uin)
  followBtn:SetClientUserData(0, playerInfo.uin)
  self:AddWidgetBindPlayerInfo(playerInfo, widget, true, reportTab)
  self:AddWidgetBindPlayerInfo(playerInfo, iconBtn)
  self:AddWidgetBindPlayerInfo(playerInfo, iconBtn)
  self:AddWidgetBindPlayerInfo(playerInfo, followBtn)
end

function NSearchPlatformView:RefreshPlayerItemFollowed(followBtn, followed)
  self:SetWidgetShow(self:GetDeepChild(followBtn, "IconFollowed"), followed)
end

function NSearchPlatformView:RefreshRoomItem(roomDesc, widget, slot, reportTab)
  if not roomDesc then
    self:SetWidgetShow(widget, false)
    return
  end
  self:SetWidgetShow(widget, true)
  self:AddWidgetBindRoomInfo(roomDesc, widget, true, slot, reportTab)
  local roomName = self:GetDeepChild(widget, "RoomName")
  local passWord = self:GetDeepChild(widget, "PassWord")
  local uin = self:GetDeepChild(widget, "Uin")
  local enterBtnNormal = self:GetDeepChild(widget, "EnterBtnNormal")
  local enterBtn = self:GetDeepChild(widget, "EnterBtn")
  local enterIcon = self:GetDeepChild(widget, "EnterBtnNumIcon")
  local playerNum = self:GetDeepChild(widget, "Num")
  local tag = self:GetDeepChild(widget, "Tag")
  local tagIcon = self:GetDeepChild(widget, "TagIcon")
  local version = self:GetDeepChild(widget, "Version")
  local netName = self:GetDeepChild(widget, "NetName")
  local collocBtn = self:GetDeepChild(widget, "Collect")
  local collectIcon = self:GetDeepChild(widget, "CollectIcon")
  local foreRoom = self:GetDeepChild(widget, "ForeEnter")
  local pic = self:GetDeepChild(widget, "Pic")
  local platformIcon = self:GetDeepChild(widget, "PlatformIcon")
  local gamestage = self:GetDeepChild(widget, "GameStage")
  local gamestagebkg = self:GetDeepChild(widget, "GameStageBkg")
  local netIcon = self:GetDeepChild(widget, "NetIcon")
  local maintenanceIcon = self:GetDeepChild(widget, "MaintenanceIcon")
  local nearbyBkg = self:GetDeepChild(widget, "NearByBkg")
  local nearbyFont = self:GetDeepChild(widget, "NearBy")
  local pcHint = self:GetDeepChild(widget, "PCHint")
  local violationBtn = self:GetDeepChild(widget, "ViolationBtn")
  local violationBtnTxt = self:GetDeepChild(widget, "ViolationBtnTxt")
  local mapViolationBtn = self:GetDeepChild(widget, "MapViolationBtn")
  self:AddWidgetBindRoomInfo(roomDesc, enterBtn)
  self:AddWidgetBindRoomInfo(roomDesc, collocBtn)
  self:AddWidgetBindRoomInfo(roomDesc, violationBtn)
  self:AddWidgetBindRoomInfo(roomDesc, mapViolationBtn)
  if roomDesc.room_name then
    local tmpRoomName = GetCSRoomNameShow(roomDesc)
    local filteredRoomName = DefMgr:filterString(tmpRoomName)
    roomName:SetText(filteredRoomName)
  elseif roomDesc.roomname then
    local filteredRoomName = DefMgr:filterString(roomDesc.roomname)
    roomName:SetText(filteredRoomName)
  else
    roomName:SetText("")
  end
  if roomDesc.owneruin then
    uin:SetText(getShortUin(roomDesc.owneruin))
  elseif roomDesc._k_ then
    local ruin, rid = getRoomUinAndRoomID(roomDesc._k_)
    if ruin then
      uin:SetText(ruin .. "-" .. rid)
    else
      uin:SetText("")
    end
  end
  nearbyBkg:Hide()
  nearbyFont:SetText("")
  if roomDesc.isnearby and roomDesc.isnearby > 0 then
    nearbyBkg:Show()
    nearbyFont:SetText(GetS(9334))
  end
  if roomDesc.game_stage and roomDesc.game_stage == 1 then
    gamestage:Show()
    gamestagebkg:Show()
    gamestage:SetText(GetS(1343))
  else
    gamestage:Hide()
    gamestagebkg:Hide()
  end
  pcHint:Show()
  if roomDesc.isServer ~= nil and not roomDesc.isServer then
    platformIcon:SetTextureHuiresXml("ui/mobile/texture0/room.xml")
    platformIcon:SetTexUV("icon_pc")
    platformIcon:SetSize(21, 19)
    if roomDesc.maxplayers and roomDesc.maxplayers > 6 then
      pcHint:SetText(GetS(6090))
    else
      pcHint:SetText("")
    end
  else
    platformIcon:SetTextureHuiresXml("ui/mobile/texture0/room.xml")
    platformIcon:SetTexUV("icon_cloud")
    platformIcon:SetSize(20, 16)
    pcHint:SetText(GetS(9502))
  end
  if roomDesc.nplayers and roomDesc.maxplayers and roomDesc.nplayers >= roomDesc.maxplayers then
    playerNum:SetTextColor(225, 10, 10)
  else
    playerNum:SetTextColor(1, 194, 16)
  end
  if roomDesc.nplayers and roomDesc.maxplayers then
    playerNum:SetText(roomDesc.nplayers .. "/" .. roomDesc.maxplayers)
  elseif roomDesc.player_max then
    local playercount = roomDesc.player_count or 0
    playerNum:SetText(playercount .. "/" .. roomDesc.player_max)
  else
    playerNum:SetText("")
  end
  local stat = 1
  if roomDesc.stat then
    stat = roomDesc.stat + 1
  end
  if roomDesc.op_stat then
    stat = 3
  end
  if roomDesc.nplayers and roomDesc.maxplayers and roomDesc.nplayers >= roomDesc.maxplayers then
    enterBtn:Enable()
    enterBtn:SetGray(true)
    enterIcon:SetGray(true)
  elseif roomDesc.stat and roomDesc.stat == 0 then
    stat = 1
    maintenanceIcon:Hide()
    enterBtn:Enable()
    enterBtn:SetGray(true)
    enterIcon:SetGray(true)
  elseif roomDesc.maintain and roomDesc.maintain == 1 then
    maintenanceIcon:Show()
    enterBtn:Enable()
    enterBtn:SetGray(true)
    enterIcon:SetGray(true)
  elseif roomDesc.stat and roomDesc.stat == 1 then
    maintenanceIcon:Hide()
    enterBtn:Enable()
    enterBtn:SetGray(false)
    enterIcon:SetGray(false)
  elseif NormalRoomFilterRuleFunc(roomDesc) == 3 then
    maintenanceIcon:Hide()
    enterBtn:Enable()
    enterBtn:SetGray(true)
    enterIcon:SetGray(true)
  else
    maintenanceIcon:Hide()
    enterBtnNormal:SetGray(false)
    enterBtn:Enable()
    enterIcon:SetGray(false)
  end
  if roomDesc.password and 0 < #roomDesc.password then
    passWord:Show()
  else
    passWord:Hide()
  end
  local iconTextures = {
    "icon_server_red_",
    "icon_wifi_green",
    "icon_server_yellow"
  }
  netIcon:SetTexUV(iconTextures[stat])
  local version_string = ""
  if roomDesc.extraData then
    local t_extra = JSON:decode(roomDesc.extraData)
    if t_extra then
      version:SetText(t_extra.version)
      version_string = t_extra.version
      if t_extra.platform then
        platformIcon:SetTextureHuiresXml("ui/mobile/texture0/room.xml")
        if t_extra.platform == 1 then
          platformIcon:SetTexUV("icon_pc")
          platformIcon:SetSize(21, 19)
        else
          platformIcon:SetTexUV("icon_moble")
          platformIcon:SetSize(14, 21)
        end
      end
    else
      version:SetText("")
    end
  elseif roomDesc.ver then
    version_string = roomDesc.ver
    version:SetText(version_string)
  else
    version:SetText("")
  end
  local curVersion = GetClientInfo():GetClientVersion()
  local myVer = math.floor(curVersion / 256)
  local roomVer = math.floor(GetClientInfo():clientVersionFromStr(version_string) / 256)
  if myVer ~= roomVer then
    version:SetTextColor(238, 80, 18)
  else
    version:SetTextColor(255, 255, 255)
  end
  if roomDesc.owneruin then
    local AccountData = AccountManager:getAccountData()
    if AccountData ~= nil then
      if AccountData:isCollectUin(roomDesc.owneruin) then
        collectIcon:SetGray(false)
        collocBtn:Show()
      else
        collectIcon:SetGray(true)
        collocBtn:Hide()
      end
    end
  elseif roomDesc._k_ and CSCollectRoom:IsCollectRoom(roomDesc._k_) then
    collectIcon:SetGray(false)
    collocBtn:Show()
  else
    collectIcon:SetGray(true)
    collocBtn:Hide()
  end
  local bAdd = false
  if roomDesc.widblocked == true then
    pic:SetTexture("ui/snap_close.png")
    pic:SetDrawType(0)
  else
    pic:SetTexture(mapservice.thumbnailDefaultTexture, true)
    if roomDesc.thumbnail_url and roomDesc.thumbnail_md5 and roomDesc.thumbnail_url ~= "" and roomDesc.thumbnail_md5 ~= "" then
      local url_list = {
        roomDesc.thumbnail_url
      }
      local cache_file_path = AllRoomManager.RoomThumbnailDir .. roomDesc.thumbnail_md5 .. roomDesc.thumbnail_ext
      DownloadThumbnail(url_list, cache_file_path, pic:GetName(), roomDesc.thumbnail_md5, 0.3)
      statistics_9500_handler.addData(index)
      bAdd = true
    elseif roomDesc.thumbnail then
      local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(roomDesc.thumbnail)
      if getFileExt(thumbnail_) == "png" then
        thumbnail_ = thumbnail_ .. "_"
      end
      ns_http.func.downloadPng(roomDesc.thumbnail, thumbnail_, nil, pic:GetName())
    end
  end
  if not bAdd then
    statistics_9500_handler.addData(index)
  end
  if roomDesc.gamelabel then
    Update_RoomTagInfo(roomDesc.gamelabel, roomDesc.gametype, tagIcon, tag)
  elseif roomDesc.label then
    Update_RoomTagInfo(roomDesc.label, roomDesc.worldtype, tagIcon, tag)
  end
  if not mIsLanRoom and roomDesc.lastPing then
    UpdateNetDelayUi(widget, roomDesc.lastPing)
  else
  end
  local key = roomDesc._k_
  local roomUin, roomid = getRoomUinAndRoomID(key)
  if violationBtn then
    if IsCSRoomViolation(roomDesc.open_svr) then
      if roomUin == AccountManager:getUin() then
        if roomDesc.appeal then
          violationBtnTxt:SetText(GetS(9779))
        elseif getkv("cshaveChecked_" .. key) then
          violationBtnTxt:SetText(GetS(9778))
        else
          violationBtnTxt:SetText(GetS(3635))
        end
      else
        violationBtnTxt:SetText(GetS(3635))
      end
      violationBtn:Show()
    else
      violationBtn:Hide()
      if roomUin == AccountManager:getUin() then
        setkv("cshaveChecked_" .. key, false)
      end
    end
  end
  if mapViolationBtn then
    if roomDesc.widblocked == true then
      mapViolationBtn:Show()
    else
      mapViolationBtn:Hide()
    end
  end
end

function NSearchPlatformView:RefreshMapItem(mapInfo, widget, reportTab)
  if not mapInfo then
    self:SetWidgetShow(widget, false)
    return
  end
  self:SetWidgetShow(widget, true)
  UpdateSingleArchive(widget, mapInfo, {hideRankTag = false})
  self:AddWidgetBindMapInfo(mapInfo, widget, true, reportTab)
  self:AddWidgetBindMapInfo(mapInfo, self:GetDeepChild(widget, "FuncBtn"))
end

function NSearchPlatformView:RefreshMapDownloadStataus(mapowid)
  local widget = self:GetBindMapInfoWidgetByKey(mapowid)
  if widget then
    local mapInfo = self:GetWidgetBindMapInfo(widget)
    local funcBtn = self:GetDeepChild(widget, "FuncBtn")
    if mapInfo and funcBtn then
      UpdateFuncBtnDownloadState(funcBtn, mapInfo)
    end
  end
end

function NSearchPlatformView:GetWidgetBindPlayerInfo(widget)
  local key = widget:GetClientString()
  if key then
    local info = self.m_widgetBindPlayerInfo[key]
    if info then
      return info.playerInfo, info.cell, info.reportTab
    end
  end
end

function NSearchPlatformView:AddWidgetBindPlayerInfo(playerInfo, widget, isCell, reportTab)
  if playerInfo and widget then
    local key = tostring(playerInfo.uin)
    if self.m_widgetBindPlayerInfo[key] == nil then
      self.m_widgetBindPlayerInfo[key] = {}
    end
    self.m_widgetBindPlayerInfo[key].playerInfo = playerInfo
    if isCell then
      self.m_widgetBindPlayerInfo[key].cell = widget
      self.m_widgetBindPlayerInfo[key].reportTab = reportTab
    end
    widget:SetClientString(key)
  end
end

function NSearchPlatformView:ClearWidgetBindPlayerInfo()
  for key, value in pairs(self.m_widgetBindPlayerInfo) do
    self.m_widgetBindPlayerInfo[key] = nil
  end
end

function NSearchPlatformView:GetWidgetBindRoomInfo(widget)
  local key = widget:GetClientString()
  if key then
    local info = self.m_widgetBindRoomInfo[key]
    if info then
      return info.roomDesc, info.cell, info.slot or 0, info.reportTab
    end
  end
end

function NSearchPlatformView:AddWidgetBindRoomInfo(roomDesc, widget, isCell, slot, reportTab)
  if roomDesc and widget then
    local key = roomDesc._k_ or tostring(roomDesc.owneruin)
    if self.m_widgetBindRoomInfo[key] == nil then
      self.m_widgetBindRoomInfo[key] = {}
    end
    self.m_widgetBindRoomInfo[key].roomDesc = roomDesc
    if isCell then
      self.m_widgetBindRoomInfo[key].cell = widget
      self.m_widgetBindRoomInfo[key].slot = slot
      self.m_widgetBindRoomInfo[key].reportTab = reportTab
    end
    widget:SetClientString(key)
  end
end

function NSearchPlatformView:ClearWidgetBindRoomInfo()
  for key, value in pairs(self.m_widgetBindRoomInfo) do
    self.m_widgetBindRoomInfo[key] = nil
  end
end

function NSearchPlatformView:GetWidgetBindMapInfo(widget)
  local key = widget:GetClientString()
  if key then
    local info = self.m_widgetBindMapInfo[key]
    if info then
      return info.mapInfo, info.cell, info.reportTab
    end
  end
end

function NSearchPlatformView:GetBindMapInfoWidgetByKey(key)
  if key then
    local key = tostring(key)
    local info = self.m_widgetBindMapInfo[key]
    if info then
      return info.cell
    end
  end
end

function NSearchPlatformView:AddWidgetBindMapInfo(mapInfo, widget, isCell, reportTab)
  if mapInfo and widget and mapInfo.owid then
    local key = tostring(mapInfo.owid)
    if self.m_widgetBindMapInfo[key] == nil then
      self.m_widgetBindMapInfo[key] = {}
    end
    self.m_widgetBindMapInfo[key].mapInfo = mapInfo
    if isCell then
      self.m_widgetBindMapInfo[key].cell = widget
      self.m_widgetBindMapInfo[key].reportTab = reportTab
    end
    widget:SetClientString(key)
  end
end

function NSearchPlatformView:ClearWidgetBindMapInfo()
  for key, value in pairs(self.m_widgetBindMapInfo) do
    self.m_widgetBindMapInfo[key] = nil
  end
end

function GetNSearchPlatformView()
  return NSearchPlatformView
end

function NSearchPlatformView:ShowNoSearchTip(bShow)
  if bShow then
    getglobal("NSearchPlatformDefaultFrameHotWordFrameNoTips"):Show()
    getglobal("NSearchPlatformDefaultFrameHotWordFrameNoTipText"):Show()
  else
    getglobal("NSearchPlatformDefaultFrameHotWordFrameNoTips"):Hide()
    getglobal("NSearchPlatformDefaultFrameHotWordFrameNoTipText"):Hide()
  end
end

function NSearchPlatformView:ShowNoRecordView(bShow)
  if bShow then
    getglobal("NSearchPlatformDefaultFrameRecordFrameNoRecordIcon"):Show()
    getglobal("NSearchPlatformDefaultFrameRecordFrameNoRecordText"):Show()
  else
    getglobal("NSearchPlatformDefaultFrameRecordFrameNoRecordIcon"):Hide()
    getglobal("NSearchPlatformDefaultFrameRecordFrameNoRecordText"):Hide()
  end
end
