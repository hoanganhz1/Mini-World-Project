local NewMiniWorksMainView = Class("NewMiniWorksMainView", ClassList.UIBaseView)

function NewMiniWorksMainView:Create(param)
  return ClassList.NewMiniWorksMainView.new(param)
end

function NewMiniWorksMainView:Init()
  self.owidToUI = {
    {},
    {},
    {},
    {},
    {}
  }
  self.haveOwidMap = {}
end

function NewMiniWorksMainView:InitMapExhibition(node, config, index)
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
  if config.have_download_button == 0 then
    downloadCon:setSelectedIndex(4)
    mapHeight = self.define.MapHeight - self.define.downloadBtHeight
  else
    downloadCon:setSelectedIndex(0)
    mapHeight = self.define.MapHeight
  end
  mapHeight = mapHeight + self.define.MapHorizalSpace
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
  if config.card == 2 and config.have_download_button == 1 then
    local styleCon = node:getController("style")
    styleCon:setSelectedIndex(1)
    local joinAbCon = node:getController("styleAb")
    if isEnableOtherJoin and isEnableOtherJoin() then
      joinAbCon:setSelectedIndex(1)
    end
  end
  local top = tolua.cast(node:getChild("top"), "miniui.GComponent")
  local title = top and tolua.cast(top:getChild("label"), "miniui.GTextField") or nil
  if title then
    title:setText(config.name or "")
  end
  local refreshBt = top:getChild("refreshBt")
  refreshBt:setCustomData(index)
end

function NewMiniWorksMainView:InitSpecial(node, config)
  local name = tolua.cast(node:getChild("title"), "miniui.GTextField")
  if name and config.name then
    name:setText(config.name)
  end
  if not config.data then
    return
  end
  local mapNums = #config.data
  local height = mapNums * self.define.SpecialTitleHeight + (mapNums - 1) * self.define.SpecialTitleHorizalSpace + self.define.SpecialListNameHeight + self.define.SpecialListBottom + self.define.SpecialMoreBtOffset + self.define.MapMoreBtHeight + 36
  if mapNums <= 1 then
    height = height - 90
  end
  node:setHeight(height)
  local newTitleNode, child, group, listNum, btBg
  local y = self.define.SpecialListNameHeight
  for i = 1, mapNums do
    newTitleNode = tolua.cast(UIPackage:createObject(self.packageName, "specialTitleTem"), "miniui.GComponent")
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

function NewMiniWorksMainView:InitView(configs)
  self.packageName = MiniUIGetPackageNameByPath("miniui/miniworld/newMiniWorks")
  local size = #configs
  if size <= 0 then
    return false
  end
  self.configs = configs
  for i = 1, size do
    local config = configs[i]
    if config.type == 0 then
      local mapExhibition = tolua.cast(UIPackage:createObject(self.packageName, "mapExhibitionTem"), "miniui.GComponent")
      self:InitMapExhibition(mapExhibition, config, i)
      mapExhibition:setName("child" .. i)
      mapExhibition:setCustomData(i)
      mapExhibition:SetFrameLevel(1200)
      self.content:addChild(mapExhibition)
      mapExhibition:center(true)
    else
      local special = tolua.cast(UIPackage:createObject(self.packageName, "specialMapTem"), "miniui.GComponent")
      self:InitSpecial(special, config)
      special:setName("child" .. i)
      special:setCustomData(i)
      special:SetFrameLevel(1200)
      self.content:addChild(special)
      special:center(true)
    end
  end
  self:RefreshPos(configs)
  return true
end

function NewMiniWorksMainView:RefreshPos(configs)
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
        if config.have_download_button == 1 then
          y = y + layout * (self.define.MapHeight + self.define.MapVerticalSpace)
        else
          y = y + layout * (self.define.MapHeight - self.define.downloadBtHeight + self.define.MapVerticalSpace)
        end
        if config.have_second_page == 1 then
          y = y + self.define.MapBottomHeight
        else
          y = y + self.define.MapBottomNoMoreBtHeight
        end
      elseif config.type == 1 then
        y = y + node:getHeight()
      end
    end
  end
  local bg = self.content:getChild("Bg")
  bg:setHeight(y)
end

function NewMiniWorksMainView:Refresh()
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

function NewMiniWorksMainView:InitHaveOwidMap()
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

function NewMiniWorksMainView:ClearHaveOwidMap()
  self.haveOwidMap = {}
end

function NewMiniWorksMainView:RefreshByIndex(index, ids, mapType)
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

function NewMiniWorksMainView:RefreshMapExhibition(node, ids, config, index, mapType)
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

function NewMiniWorksMainView:RefreshMapBtStatus(node, worldInfo, owid, itemId, isInit)
  if not node then
    return
  end
  local slotName = string.gsub(node:getName(), "mapTem", "")
  local c2 = node:getController("c1")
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

function NewMiniWorksMainView:SetMapExhibitionItem(node, data, config, itemId, owidType)
  local name = node:getChild("mapName")
  local authorName = node:getChild("authorName")
  local mapSize = node:getChild("mapSize")
  local updateTime = node:getChild("updateTime")
  local downloadCount = node:getChildByPath("downloadLabel.n1")
  local commentCount = node:getChildByPath("commentLabel.n1")
  local sourceCount = node:getChildByPath("sourceLabel.n1")
  local typeLabel = tolua.cast(node:getChildByPath("typeLabel.n1"), "miniui.GTextField")
  local mapImage = tolua.cast(node:getChild("mapImage"), "miniui.GLoader")
  local owid = data and data.owid or 0
  local c2 = node:getController("c2")
  local res, reason = IsInShieldList(owid)
  if res then
    self:ShowShieldCover(node, reason)
  else
    self:HideShieldCover(node)
  end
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
  setText(authorName, data.author_name or "-")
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
    if GetInst("MiniUIManager"):GetUI("NewMiniWorksMainAutoGen") and not tolua.isnull(mapImage) then
      if status == NewMiniWorksServiceDownloadStatus.breakLaw or status == NewMiniWorksServiceDownloadStatus.ban then
        mapImage:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
      elseif status == NewMiniWorksServiceDownloadStatus.downloadSucess then
        mapImage:setURL(filepath)
      end
    end
  end
  
  GetInst("NewMiniWorksService"):GetMapThumbnail(data, nil, callback)
end

function NewMiniWorksMainView:RefreshSpecialTitle(node, ids, config, index)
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

function NewMiniWorksMainView:RefreshSpecial(node, config, index, ids, itemId)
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
        if img then
          img:setURL(filepath)
        else
          print("[NewMiniWorksMainView:RefreshSpecial]img is nil")
        end
      end
    end
    
    GetInst("NewMiniWorksService"):DownloadPng(config.pic2, nil, nil, 0, nil, callback)
    img:setCustomData(index)
  end
end

function NewMiniWorksMainView:RebuildOwidToUIMap(data, config, index)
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

function NewMiniWorksMainView:ClearOwidToUIMap()
  for i = 1, #self.owidToUI do
    self.owidToUI[i] = {}
  end
end

function NewMiniWorksMainView:RefreshBt(owid, fromowid)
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

function NewMiniWorksMainView:InitDownloadBt(mapTem)
  local downloadBt = mapTem:getChild("downloadIngBt")
  local progress = downloadBt:getChild("progress")
  progress:setValue(0)
  local text = downloadBt:getChild("text")
  text:setText("0%")
end

function NewMiniWorksMainView:ShowShieldCover(parentname, shieldReason)
  local shieldFrame = parentname:getChild("shieldFrame")
  local siftLabel = parentname:getChild("siftLabel")
  local undoBtn = parentname:getChild("undoBtn")
  local reason = shieldFrame:getChild("n2")
  shieldFrame:setVisible(true)
  reason:setText(shieldReason)
  undoBtn:setVisible(true)
  siftLabel:setVisible(false)
end

function NewMiniWorksMainView:HideShieldCover(parentname)
  local shieldFrame = parentname:getChild("shieldFrame")
  local undoBtn = parentname:getChild("undoBtn")
  local siftLabel = parentname:getChild("siftLabel")
  shieldFrame:setVisible(false)
  undoBtn:setVisible(false)
  siftLabel:setVisible(true)
end
