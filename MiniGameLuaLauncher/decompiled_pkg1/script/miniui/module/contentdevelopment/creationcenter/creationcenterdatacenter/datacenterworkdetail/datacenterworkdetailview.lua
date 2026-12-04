local DataCenterWorkDetailView = Class("DataCenterWorkDetailView", ClassList.UIBaseView)

function DataCenterWorkDetailView:Create(param)
  return ClassList.DataCenterWorkDetailView.new(param)
end

function DataCenterWorkDetailView:Init(param)
  self.super:Init(param)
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

function DataCenterWorkDetailView:InitView()
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
  if not self.widgets.frame_helpTip then
    self.widgets.frame_helpTip = UIPackage:createObject("CreationCenter", "helpTip")
    self.widgets.frame_helpTip:retain()
    self.widgets.frame_helpTip:center()
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.frame_helpTip, UIEventType_Exit, function()
      if self.widgets.m_btnHelp then
        self.widgets.m_btnHelp:setTouchable(true)
        self.widgets.frame_panel:setTouchable(true)
      end
    end)
  end
  self.widgets.frame_panel = self.root:getChild("frame_panel")
end

function DataCenterWorkDetailView:ShowAllData(data, pData)
  local config = GetInst("CreationCenterDataMgr"):GetCenterDataConfig()
  local configList = config.list or {}
  if #configList <= 0 then
    return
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
  self.widgets.m_btnHelp = nil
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
  local base = UIPackage:createObject("CreationCenter", "baseComUI")
  if base then
    self.widgets.frame_panel:addChild(base)
    base:setPosition(0, 0)
    local mapName = base:getChild("title_mapName")
    if mapName then
      mapName:setText(data.name)
    end
    local sign = base:getChild("title_sign")
    if sign then
      sign:setText(data.memo)
    end
    local state_ctrl = base:getController("state_ctrl")
    state_ctrl:setSelectedIndex(data.mapState or 6)
    local updateTime = base:getChild("title_updateTime")
    if updateTime then
      updateTime:setText(GetS(25227) .. ": " .. os.date("%Y-%m-%d", data.last_time))
    end
    local mapImg = base:getChild("loader_mapImg")
    if mapImg then
      mapImg:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
      LoadSetMapThumbnail(mapservice.mapInfoCache[tonumber(data.mapId)], mapImg)
    end
    local mapType = base:getChild("title_mapType")
    if mapType then
      mapType:setText(self.mapType[data.label])
    end
    local calTime = base:getChild("title_calTime")
    if calTime then
      local endTime = os.date("%Y-%m-%d", os.time() - 86400)
      local startTime = os.date("%Y-%m-%d", os.time() - 2592000)
      local txt = GetS(6660402) .. ": " .. startTime .. " - " .. endTime
      calTime:setText(txt)
    end
    local helpBtn = base:getChild("m_btnHelp")
    if helpBtn then
      self.widgets.m_btnHelp = helpBtn
      GetInst("MiniUIEventDispatcher"):addEventListener(helpBtn, UIEventType_Click, function(obj, context)
        local helpTip = self.widgets.frame_helpTip
        GRoot:getInstance():showPopup(helpTip, helpBtn, DOWN_PopupDirection)
        helpBtn:setTouchable(false)
        self.widgets.frame_panel:setTouchable(false)
      end)
    end
  end
  local panelWidth = self.widgets.frame_panel:getSize().width
  local x, y = 0, 135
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
        if value.detail_id then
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
              local configToDataId = value.detail_id
              local count = data[configToDataId] or 0
              if configToDataId ~= "praise" and configToDataId ~= "collect" and pData and pData[configToDataId] then
                count = count + pData[configToDataId]
              end
              if configToDataId == "play_time" or configToDataId == "play_avg_time" then
                count = count / 60
              end
              local txt = self:transferText(count)
              if not isCreator then
                txt = "-"
              end
              num:setText(txt)
            end
            local preNum = dataItem:getChild("preNum")
            if preNum then
              local configToDataId = value.detail_id .. "_y"
              local count = data[configToDataId] or 0
              if configToDataId ~= "praise_y" and configToDataId ~= "collect_y" and pData and pData["y_" .. value.detail_id] then
                count = count + pData["y_" .. value.detail_id]
              end
              if configToDataId == "play_time_y" or configToDataId == "play_avg_time_y" then
                count = count / 60
              end
              local txt = self:transferText(count)
              if not isCreator then
                txt = "-"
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

function DataCenterWorkDetailView:transferText(num)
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
