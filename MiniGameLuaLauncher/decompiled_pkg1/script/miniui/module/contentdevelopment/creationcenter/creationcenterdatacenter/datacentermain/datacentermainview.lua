local DataCenterMainView = Class("DataCenterMainView", ClassList.UIBaseView)

function DataCenterMainView:Create(param)
  return ClassList.DataCenterMainView.new(param)
end

function DataCenterMainView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
  self.comboBoxItemTxt = {
    GetS(25252),
    GetS(25251),
    GetS(6660398),
    GetS(6660397)
  }
  self.sortType = {
    4,
    2,
    11,
    10
  }
  self.mapType = {
    GetS(427),
    GetS(1053),
    GetS(4703),
    GetS(4704),
    GetS(4705),
    GetS(4706),
    GetS(4707),
    GetS(4708)
  }
end

function DataCenterMainView:InitView()
  if not self.widgets.frame_helpTip then
    self.widgets.frame_helpTip = UIPackage:createObject("CreationCenter", "helpTip")
    self.widgets.frame_helpTip:retain()
    self.widgets.frame_helpTip:center()
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.frame_helpTip, UIEventType_Exit, function()
      self.widgets.m_btnHelp:setTouchable(true)
    end)
  end
  self.widgets.control_tab = self.root:getController("control_tab")
  self.widgets.m_btnDrop:setItems(self.comboBoxItemTxt)
  self.widgets.m_btnDrop:refresh()
  self.widgets.m_btnDrop:setSelectedIndex(0)
  self.widgets.frame_panel = self.root:getChild("frame_panel")
end

function DataCenterMainView:GetSortType()
  local selectIndex = self.widgets.m_btnDrop:getSelectedIndex()
  return self.sortType[selectIndex + 1]
end

function DataCenterMainView:ShowViewAllData(data, pData)
  local config = GetInst("CreationCenterDataMgr"):GetCenterDataConfig()
  local configList = config.list or {}
  if #configList <= 0 then
    return
  end
  if GetInst("CreationCenterInterface"):GetMainUIIsClose() then
    return
  end
  if tolua.isnull(self.root) then
    return
  end
  if not tolua.isnull(self.widgets.frame_panel) and 0 < self.widgets.frame_panel:numChildren() then
    self.widgets.frame_panel:removeChildren()
  end
  table.sort(configList, function(a, b)
    return a.index < b.index
  end)
  for key, value in pairs(configList) do
    if value.data then
      table.sort(value.data, function(a, b)
        return a.index < b.index
      end)
    end
  end
  local isCreator = false
  if isEnableCreatorTask() then
    isCreator = GetInst("CreationCenterInterface"):GetIsCreator()
    if not isCreator then
      ShowGameTips(GetS(6660408))
    end
  else
    local devInfo = AccountManager and AccountManager:dev_developer_info(AccountManager:getUin()) or ErrorCode.FAILED
    isCreator = devInfo == ErrorCode.OK
    if not isCreator then
      ShowGameTipsWithoutFilter(GetS(6660434))
    end
  end
  local isNoData = false
  if data == nil then
    isNoData = false
  end
  local timeNum = os.time()
  local today = os.date("*t", timeNum)
  local endTime = os.date("%Y-%m-%d", timeNum - 86400)
  data = data or {}
  local title_calTime = self.root:getChild("title_calTime")
  if title_calTime then
    local startTime = os.date("%Y-%m-%d", os.time({
      year = today.year,
      month = today.month,
      day = 1
    }))
    if today.day == 1 then
      local lastDay = os.date("*t", timeNum - 86400)
      startTime = os.date("%Y-%m-%d", os.time({
        year = lastDay.year,
        month = lastDay.month,
        day = 1
      }))
    end
    local txt = GetS(6660402) .. ": " .. startTime .. " - " .. endTime
    title_calTime:setText(txt)
  end
  local tempData = data[#data]
  local yesterdayData = tempData and tempData.date == endTime and tempData or {}
  local playCount = 1
  local playTime = 0
  local panelWidth = self.widgets.frame_panel:getSize().width
  local x, y = 0, 0
  for index, eachValue in ipairs(configList) do
    local panel1 = UIPackage:createObject("CreationCenter", "panel1")
    if panel1 then
      panel1:setWidth(panelWidth)
      self.widgets.frame_panel:addChild(panel1)
      panel1:setPosition(x, y)
      local title = panel1:getChild("title")
      if title then
        title:setText(eachValue.typeName)
      end
      local initY = 33
      local space = 5
      local itemX = 0
      local itemY = initY
      local heightRate = 1
      local itemWidth, itemHeight
      for i, value in ipairs(eachValue.data) do
        if value.id then
          local dataItem = UIPackage:createObject("CreationCenter", "dataItem")
          if dataItem then
            panel1:addChild(dataItem)
            itemWidth = itemWidth or dataItem:getSize().width
            itemHeight = itemHeight or dataItem:getSize().height
            dataItem:setPosition(itemX, itemY)
            local name = dataItem:getChild("name")
            if name then
              name:setText(value.typeName)
            end
            local num = dataItem:getChild("num")
            if num then
              local count = 0
              for _, v in ipairs(data) do
                if v[value.id] then
                  count = count + v[value.id]
                end
              end
              if value.id ~= "praise" and value.id ~= "collect" and pData and pData[value.id] then
                count = count + pData[value.id]
              end
              if value.id == "play_count" then
                playCount = count
              end
              if value.id == "play_time" then
                count = count / 60
                playTime = count
              end
              if value.id == "play_avg_time" and playCount ~= 0 then
                count = playTime / playCount
              end
              local txt = self:transferText(count)
              if not isCreator then
                txt = "-"
              elseif isNoData then
                txt = "0"
              end
              num:setText(txt)
            end
            local preNum = dataItem:getChild("preNum")
            if preNum then
              local count = yesterdayData[value.id] or 0
              if value.id ~= "praise" and value.id ~= "collect" and pData and pData["y_" .. value.id] then
                count = count + pData["y_" .. value.id]
              end
              if value.id == "play_time" or value.id == "play_avg_time" then
                count = count / 60
              end
              local txt = self:transferText(count)
              if not isCreator then
                txt = "-"
              elseif isNoData then
                txt = "0"
              end
              preNum:setText(GetS(513) .. " " .. txt)
            end
            if panelWidth < itemX + space + itemWidth then
              itemX = 0
              itemY = itemY + dataItem:getSize().height + space
              if i < #eachValue.list then
                heightRate = heightRate + 1 or heightRate
              end
            else
              itemX = itemX + itemWidth + space * 3
            end
          end
        end
      end
      local addH = itemHeight * heightRate + space * (heightRate - 1)
      panel1:setHeight(addH + initY)
      y = y + panel1:getSize().height + 20
    end
  end
end

function DataCenterMainView:transferText(num)
  local tempNum = 0
  local rate = ""
  if num < 10000 then
    tempNum = num
  else
    tempNum = num / 10000
    rate = GetS(3841)
  end
  local numTxt = tostring(tempNum)
  local idx = string.find(numTxt, "%.")
  if idx == nil then
    return numTxt .. rate
  elseif idx + 1 == #numTxt then
    return numTxt .. rate
  else
    return string.format("%.2f", tempNum) .. rate
  end
end

function DataCenterMainView:UpdateItem(item, data, index, mapState, worldDesc)
  if not item or not data then
    return
  end
  local gameLabel = 1
  local map = mapservice.mapInfoCache[tonumber(data.id)]
  if map then
    gameLabel = map.label
  else
    gameLabel = worldDesc and worldDesc.gameLabel or 1
  end
  local title_type = item:getChild("title_type")
  if title_type then
    title_type:setText(self.mapType[gameLabel])
  end
  local title_mapName = item:getChild("title_mapName")
  if title_mapName then
    title_mapName:setText(data.name)
  end
  local mapState = mapState or 6
  local state_ctrl = item:getController("state_ctrl")
  if state_ctrl then
    state_ctrl:setSelectedIndex(mapState)
  end
  local loader_mapImg = item:getChild("loader_mapImg")
  if loader_mapImg then
    loader_mapImg:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
    if map then
      LoadSetMapThumbnail(map, loader_mapImg)
    else
      local imgPath = string.format("data/w%s/thumb.png_", data.id)
      if gFunc_isStdioFileExist(imgPath) then
        loader_mapImg:setURL(imgPath)
      end
    end
  end
  local btn_lookData = item:getChild("btn_lookData")
  if btn_lookData then
    if btn_lookData.click_key then
      btn_lookData.click_key = nil
    end
    btn_lookData.click_key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_lookData, UIEventType_Click, function(obj, context)
    end)
  end
end
