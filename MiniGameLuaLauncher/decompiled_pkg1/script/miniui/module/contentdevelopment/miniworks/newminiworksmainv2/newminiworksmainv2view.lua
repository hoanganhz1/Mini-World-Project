local NewMiniWorksMainV2View = Class("NewMiniWorksMainV2View", ClassList.UIBaseView)

function NewMiniWorksMainV2View:Create(param)
  return ClassList.NewMiniWorksMainV2View.new(param)
end

function NewMiniWorksMainV2View:Init()
  self.owidToUI = {
    {},
    {},
    {},
    {},
    {}
  }
  self.haveOwidMap = {}
end

function NewMiniWorksMainV2View:InitMapExhibition(node, config, index)
  local layout = tonumber(config.layout)
  if not layout then
    node:setVisible(false)
    return
  end
  if layout <= 0 then
    layout = 1
  elseif 4 < layout then
    layout = 4
  end
  local mapHeight = 0
  local bottomHeight = self.define.MapBottomHeight
  local moreBtCon = node:getController("c2")
  if config.have_second_page == 1 then
    moreBtCon:setSelectedIndex(0)
  else
    moreBtCon:setSelectedIndex(1)
    bottomHeight = self.define.MapBottomNoMoreBtHeight
  end
  local downloadCon = node:getController("c1")
  mapHeight = self.define.MapHeight
  local moreBt = node:getChild("moreBt")
  moreBt:setY(mapHeight * layout + self.define.MapTopicHeight + self.define.MapMoreBtOffset)
  if config.card_contents then
    local cardCon = node:getController("c3")
    cardCon:setSelectedIndex(config.card_contents)
  end
  for i = 1, 4 do
    group = node:getChild("mapGroup" .. i)
    if group and layout < i then
      group:setVisible(false)
    end
  end
  if config.have_download_button == 0 then
    local mapGroups = node:getChild("mapGroups")
    mapGroups:setLineGap(-20)
  end
  local max = layout * 4
  local mapTem
  for i = 1, max do
    mapTem = node:getChild("mapTem" .. i)
    mapTem:setCustomData(0)
  end
  if config.card == 2 then
  end
  local top = tolua.cast(node:getChild("top"), "miniui.GComponent")
  local title = top and tolua.cast(top:getChild("label"), "miniui.GTextField") or nil
  if title then
    title:setText(config.name or "")
  end
  local refreshBt = top:getChild("refreshBt")
  refreshBt:setCustomData(index)
end

function NewMiniWorksMainV2View:InitSpecial(node, config)
  local name = tolua.cast(node:getChild("title"), "miniui.GTextField")
  if name and config.name then
    name:setText(config.name)
  end
  if not config.data then
    return
  end
  local mapNums = #config.data
  local height = mapNums * self.define.SpecialTitleHeight + (mapNums - 1) * self.define.SpecialTitleHorizalSpace + self.define.SpecialListNameHeight + self.define.SpecialListBottom + self.define.SpecialMoreBtOffset + self.define.MapMoreBtHeight + 36
  node:setHeight(height)
  local newTitleNode, child, group, listNum, btBg
  local y = self.define.SpecialListNameHeight
  local specialTitleName = "specialTitleTem"
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MoreGame) then
    specialTitleName = "specialTitleTemV2"
  end
  for i = 1, mapNums do
    newTitleNode = tolua.cast(UIPackage:createObject(self.packageName, specialTitleName), "miniui.GComponent")
    newTitleNode:setName("title" .. i)
    newTitleNode:setPosition(0, y)
    newTitleNode:setCustomData(i)
    list = newTitleNode
    list:getScrollPane():setMouseWheelEnabled(false)
    if config.data[i].subjectid_map then
      listNum = #config.data[i].subjectid_map
      listNum = 0 < listNum and listNum or 1
      for k = 1, listNum do
        if 6 < k then
          break
        end
        child = list:getChild("mapTem" .. k)
        btBg = child:getChild("bottomBg")
        group = btBg:getGroup()
        group:setLineGap(0)
      end
      for j = listNum + 1, 6 do
        child = list:getChild("mapTem" .. j)
        child:setVisible(false)
        child:setX(0)
      end
    else
      list:setVisible(false)
    end
    local mapList = config.data[i].map_list or {}
    if listNum >= #mapList then
      local moreBt = list:getChild("moreBt")
      moreBt:setVisible(false)
      moreBt:setX(0)
    end
    y = y + self.define.SpecialTitleHeight + self.define.SpecialTitleHorizalSpace
    node:addChild(newTitleNode)
    newTitleNode:addRelation(node, Top_Top_RelationType)
    newTitleNode:addRelation(node, Left_Center_RelationType)
  end
  local moreBt = tolua.cast(node:getChild("moreBtn"), "miniui.GButton")
  moreBt:setY(y + self.define.SpecialMoreBtOffset)
end

function NewMiniWorksMainV2View:InitView(configs)
  self.packageName = MiniUIGetPackageNameByPath("miniui/miniworld/newMiniWorks")
  local exhibitionName = "mapExhibitionTem"
  local specialName = "specialMapTem"
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MoreGame) then
    exhibitionName = "mapExhibitionTemV2"
  end
  local size = #configs
  if size <= 0 then
    return false
  end
  self.configs = configs
  for i = 1, size do
    local config = configs[i]
    if config.type == 0 then
      local mapExhibition = tolua.cast(UIPackage:createObject(self.packageName, exhibitionName), "miniui.GComponent")
      self:InitMapExhibition(mapExhibition, config, i)
      mapExhibition:setName("child" .. i)
      mapExhibition:setCustomData(i)
      mapExhibition:SetFrameLevel(1001)
      self.content:addChild(mapExhibition)
      mapExhibition:center(true)
    else
      local special = tolua.cast(UIPackage:createObject(self.packageName, specialName), "miniui.GComponent")
      self:InitSpecial(special, config)
      special:setName("child" .. i)
      special:setCustomData(i)
      special:SetFrameLevel(1001)
      self.content:addChild(special)
      special:center(true)
    end
  end
  self:RefreshPos(configs)
  return true
end

function NewMiniWorksMainV2View:RefreshPos(configs)
  local x = 20
  local y = self.define.topBegin
  local size = #configs
  for i = 1, size do
    config = configs[i]
    local node = self.content:getChild("child" .. i)
    if node:isVisible() then
      node:setPosition(x, y)
      if config.type == 0 then
        y = y + self.define.MapTopicHeight
        local layout = config.layout
        if layout <= 0 then
          layout = 1
        elseif 4 < layout then
          layout = 4
        end
        y = y + layout * self.define.MapHeight
      elseif config.type == 1 then
        y = y + node:getHeight()
      end
    end
  end
  local bg = self.content:getChild("Bg")
  bg:setHeight(y)
end

function NewMiniWorksMainV2View:Refresh()
  if not self.configs or #self.configs <= 0 then
    return
  end
  self:InitHaveOwidMap()
  local node
  local configs = self.configs
  local ids
  for i = 1, #configs do
    ids = GetInst("NewMiniWorksService"):getServiceData(i)
    node = self.content:getChild("child" .. i)
    if configs[i].type == 0 then
      self:RefreshMapExhibition(node, ids, self.configs[i])
    elseif configs[i].type == 1 then
      self:RefreshSpecial(node, ids, self.configs[i], nil, self.configs[i].item_id)
    end
  end
  self:ClearHaveOwidMap()
end

function NewMiniWorksMainV2View:InitHaveOwidMap()
  self.haveOwidMap = {}
  local num = AccountManager:getMyWorldList():getNumWorld()
  for i = 1, num do
    local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
    local trueOwid = worldInfo.fromowid
    if 0 <= trueOwid then
      self.haveOwidMap[trueOwid] = worldInfo
    end
  end
end

function NewMiniWorksMainV2View:ClearHaveOwidMap()
  self.haveOwidMap = {}
end

function NewMiniWorksMainV2View:RefreshByIndex(index, ids, mapType)
  if not self.configs or #self.configs <= 0 then
    return
  end
  local node
  local configs = self.configs
  local config = self.configs[index]
  if tolua.isnull(self.content) then
    return
  end
  node = self.content:getChild("child" .. index)
  self:InitHaveOwidMap()
  mapType = mapType or {}
  if config.type == 0 then
    self:RefreshMapExhibition(node, ids, config, index, mapType)
  elseif config.type == 1 then
    self:RefreshSpecialTitle(node, ids, config, index)
  end
  self:ClearHaveOwidMap()
end

function NewMiniWorksMainV2View:RefreshMapExhibition(node, ids, config, index, mapType)
  if not node or not node:isVisible() then
    return
  end
  local cnode, data, owidStr, owid, owidType
  for i = 1, 16 do
    owidStr = ids[i]
    cnode = node:getChild("mapTem" .. i)
    owid = tonumber(owidStr)
    owidType = mapType[tostring(owidStr)]
    if not owid then
      cnode:setVisible(false)
      cnode:setCustomData(0)
    else
      cnode:setVisible(true)
      data = mapservice.mapInfoCache[owid]
      self:SetMapExhibitionItem(cnode, data, config, config.item_id, owidType)
      cnode:setCustomData("" .. owid .. "|" .. index .. "|0")
    end
  end
  if config.card == 2 then
    for i = 1, 16 do
      owid = ids[i]
      if owid then
        standReportEvent(3, config.item_id, "QuickStart", "view", {
          cid = tostring(owid),
          slot = tostring(i)
        })
      end
    end
  end
end

function NewMiniWorksMainV2View:RefreshMapBtStatus(node, worldInfo, owid, itemId, isInit)
  if not node then
    return
  end
  local slotName = string.gsub(node:getName(), "mapTem", "")
  local c2 = node:getController("c1")
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MoreGame) then
    local downloadBtn = node:getChild("downloadBtn")
    local cDownState = downloadBtn:getController("downState")
    local progressIcon = downloadBtn:getChild("n1")
    local progressTxt = downloadBtn:getChild("progerssTxt")
    if not worldInfo or worldInfo.openpushtype == 3 then
      c2:setSelectedIndex(0)
      return
    end
    if worldInfo.openpushtype == 4 then
      c2:setSelectedIndex(1)
      cDownState:setSelectedIndex(1)
      if progressIcon then
        progressIcon:setFillAmount(worldInfo.openpushprocess / 100)
      end
      progressTxt:setText(worldInfo.openpushprocess .. "%")
    elseif worldInfo.openpushtype == 5 then
    elseif worldInfo.openpushtype == 6 then
      c2:setSelectedIndex(2)
      cDownState:setSelectedIndex(2)
    elseif worldInfo.openpushtype < 3 then
      c2:setSelectedIndex(3)
      GetInst("MiniUIGuideMgr"):U1CheckGuide({
        SceneId = EGuideScene.MoreGame
      })
    end
  else
    if not worldInfo or worldInfo.openpushtype == 3 then
      c2:setSelectedIndex(0)
      if itemId then
        standReportEvent("3", itemId, "DownloadMap", "view", {
          cid = tostring(owid),
          slot = slotName
        })
      end
      return
    end
    if worldInfo.openpushtype == 4 then
      c2:setSelectedIndex(1)
      local p1 = node:getChildByPath("downloadIngBt.progress")
      if p1 then
        p1:setValue(worldInfo.openpushprocess)
      end
      local text = node:getChildByPath("downloadIngBt.text")
      text:setText(worldInfo.openpushprocess .. "%")
    elseif worldInfo.openpushtype == 5 then
      c2:setSelectedIndex(5)
    elseif worldInfo.openpushtype == 6 then
      c2:setSelectedIndex(2)
      local text = node:getChildByPath("pauseBt.text")
      text:setText(GetS(3840) .. " " .. worldInfo.openpushprocess .. "%")
    elseif worldInfo.openpushtype < 3 then
      c2:setSelectedIndex(3)
      if not isInit and itemId then
        standReportEvent("3", itemId, "DownloadMap", "view", {
          cid = tostring(owid),
          slot = slotName
        })
      end
    end
  end
end

function NewMiniWorksMainV2View:SetMapExhibitionItem(node, data, config, itemId, owidType)
  local name = node:getChild("mapName")
  local authorName = node:getChild("authorName")
  local mapSize = node:getChild("mapSize")
  local updateTime = node:getChild("updateTime")
  local downloadCount = node:getChildByPath("downloadLabel.n1")
  local commentCount = node:getChildByPath("commentLabel.n1")
  local sourceCount = node:getChildByPath("sourceLabel.n1")
  local typeLabel = tolua.cast(node:getChild("labelTxt"), "miniui.GTextField")
  local mapImage = tolua.cast(node:getChild("mapImage"), "miniui.GLoader")
  local owid = data and data.owid or 0
  local c2 = node:getController("c2")
  if c2 and config.card_contents then
    c2:setSelectedIndex(config.card_contents)
  end
  if not config.have_download_button or config.have_download_button and config.have_download_button == 1 then
    self:RefreshMapBtStatus(node, self.haveOwidMap[owid], data.owid, itemId, true)
  end
  
  function setText(node, text)
    if node and node.setText then
      node:setText(text)
    end
  end
  
  mapImage:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
  if not data then
    setText(name, "-")
    setText(authorName, "-")
    setText(downloadCount, "-")
    setText(updateTime, "-")
    setText(mapSize, "-")
    setText(sourceCount, "-")
    setText(typeLabel, "-")
    return
  end
  local tmname = Utf8StringSub(data.name, 12)
  setText(name, tmname)
  local taname = Utf8StringSub(data.author_name, 8)
  local txt, vip = G_VipNamePreFixEntrency(authorName, data.author_uin, taname, authorName:getColor())
  local width = node:getWidth()
  local fontSize = authorName:getFontSize()
  if vip and width == 200 then
    authorName:setFontSize(16)
  end
  setText(downloadCount, GetInst("lobbyInterface"):GetPeopleString(data.download_count))
  setText(updateTime, GetInst("lobbyInterface"):GetTimeString(data.share_version))
  setText(mapSize, GetInst("lobbyInterface"):GetMbString(data.size))
  setText(typeLabel, GetS(self.define.mapLabelText[data.label]))
  setText(sourceCount, data.star - data.star % 0.1)
  setText(authorName, txt)
  if config.card_contents == 3 then
  end
  owidType = tonumber(owidType)
  local c3 = node:getController("c3")
  if owidType == 2 then
    c3:setSelectedIndex(1)
  elseif owidType == 1 then
    c3:setSelectedIndex(2)
  else
    c3:setSelectedIndex(0)
  end
  
  local function callback(status, errcode, filepath, userdata)
    if GetInst("MiniUIManager"):GetUI("NewMiniWorksMainV2AutoGen") and not tolua.isnull(mapImage) then
      if status == NewMiniWorksServiceDownloadStatus.breakLaw or status == NewMiniWorksServiceDownloadStatus.ban then
        mapImage:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
      elseif status == NewMiniWorksServiceDownloadStatus.downloadSucess then
        mapImage:setURL(filepath)
      end
    end
  end
  
  GetInst("NewMiniWorksService"):GetMapThumbnail(data, nil, callback)
end

function NewMiniWorksMainV2View:RefreshSpecialTitle(node, ids, config, index)
  if not node or not node:isVisible() then
    return
  end
  local child
  local num = #config.data
  num = 6 < num and 6 or num
  local child
  node:setCustomData(index)
  for i = 1, num do
    child = node:getChild("title" .. i)
    self:RefreshSpecial(child, config.data[i], i, ids, config.item_id)
  end
  local moreBt = tolua.cast(node:getChild("moreBtn"), "miniui.GButton")
  if moreBt then
    moreBt:setCustomData(index)
  end
end

function NewMiniWorksMainV2View:RefreshSpecial(node, config, index, ids, itemId)
  if not node or not node:isVisible() then
    return
  end
  local cnode, data, owid, bg, group
  local list = node
  local ids = config.subjectid_map
  local j = 1
  if list then
    for i = 1, 6 do
      cnode = list:getChild("mapTem" .. i)
      owid = ids[i]
      local data = mapservice.mapInfoCache[owid]
      if not owid or not data then
        cnode:setVisible(false)
        cnode:setX(0)
      else
        cnode:setVisible(true)
        cnode:setX(self.define.specialPos[j])
        j = j + 1
        self:SetMapExhibitionItem(cnode, data, config, itemId)
        cnode:setCustomData("" .. owid .. "|" .. index .. "|1")
      end
    end
    list:setCustomData(index)
    local moreBtText = list:getChildByPath("moreBt.n4")
    moreBtText:setText(GetS(9332) .. ">>")
  end
  local img = node:getChild("img")
  if img then
    local function callback(status, errcode, filepath)
      if status == NewMiniWorksServiceDownloadStatus.downloadSucess then
        img:setURL(filepath)
      end
    end
    
    GetInst("NewMiniWorksService"):DownloadPng(config.pic2, nil, nil, 0, nil, callback)
    img:setCustomData(index)
  end
end

function NewMiniWorksMainV2View:RebuildOwidToUIMap(data, config, index)
  local id, uiName
  local childName = "child" .. index
  local specialMapData
  local mapToUI = {}
  if data and config then
    if config.type == 0 then
      for j = 1, #data do
        owid = data[j]
        owid = tostring(owid)
        if owid then
          uiName = childName .. ".mapTem" .. j
          mapToUI[owid] = uiName
        end
      end
      mapToUI.have_download = config.have_download_button
    elseif config.type == 1 then
      for j = 1, #config.data do
        local inner = {}
        specialMapData = config.data[j].subjectid_map
        for k = 1, #specialMapData do
          owid = tostring(specialMapData[k])
          if owid then
            uiName = childName .. ".title" .. j .. ".mapTem" .. k
            inner[owid] = uiName
          end
        end
        mapToUI[j] = inner
      end
      mapToUI.have_download = 1
    end
    mapToUI.type = config.type
    self.owidToUI[index] = mapToUI
    mapToUI.itemId = config.item_id
  end
end

function NewMiniWorksMainV2View:ClearOwidToUIMap()
  for i = 1, #self.owidToUI do
    self.owidToUI[i] = {}
  end
end

function NewMiniWorksMainV2View:RefreshBt(owid, fromowid)
  local worldInfo = AccountManager:findWorldDesc(owid)
  if not worldInfo then
    return
  end
  local maps, specialMap
  for i = 1, #self.owidToUI do
    maps = self.owidToUI[i]
    if maps.type == 0 then
      if maps.have_download == 1 then
        local uiName = maps[tostring(fromowid)]
        if uiName then
          local node = self.content:getChildByPath(uiName)
          if not node then
            return
          end
          self:RefreshMapBtStatus(node, worldInfo, fromowid, maps.itemId)
        end
      end
    elseif maps.type == 1 then
      for i = 1, #maps do
        specialMap = maps[i]
        local uiName = specialMap[tostring(fromowid)]
        if uiName then
          local node = self.content:getChildByPath(uiName)
          if not node then
            return
          end
          self:RefreshMapBtStatus(node, worldInfo, fromowid, maps.itemId)
        end
      end
    end
  end
end

function NewMiniWorksMainV2View:InitDownloadBt(mapTem)
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MoreGame) then
    local downloadBt = mapTem:getChild("downloadBtn")
    local progress = downloadBt:getChild("n1")
    progress:setFillAmount(0)
    local text = downloadBt:getChild("progerssTxt")
    text:setText("0%")
  else
    local downloadBt = mapTem:getChild("downloadIngBt")
    local progress = downloadBt:getChild("progress")
    progress:setValue(0)
    local text = downloadBt:getChild("text")
    text:setText("0%")
  end
end
