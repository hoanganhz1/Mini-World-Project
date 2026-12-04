local MiniWorksDetailsView = Class("MiniWorksDetailsView", ClassList.UIBaseView)

function MiniWorksDetailsView:Create(param)
  return ClassList.MiniWorksDetailsView.new(param)
end

function MiniWorksDetailsView:Init(param)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(2001)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.preIndex = 0
  self.curIndex = 0
  self.pages = {}
  self.mapLabelText = {
    418,
    418,
    419,
    420,
    421,
    422,
    423,
    3027
  }
  self.pageIds = {}
end

function MiniWorksDetailsView:InitUI(configs)
  self.widgets.tabList:setNumItems(#configs)
  for i = 1, #configs do
    local tabBtn = self.widgets.tabList:getChildAt(i - 1)
    local title = configs[i].name
    tabBtn:setText(title)
    local mapObject = UIPackage:createObject("newMiniWorks", "map_list")
    self.root:addChild(mapObject)
    mapObject:addRelation(self.widgets.tabList, Left_Left_RelationType)
    mapObject:addRelation(self.widgets.tabList, Top_Bottom_RelationType)
    mapObject:setPosition(self.widgets.tabList:getX() - 3, self.widgets.tabList:getY() + 60)
    mapObject:setVisible(false)
    local mapList = mapObject:getChild("list")
    mapList:getScrollPane():setMouseWheelEnabled(true)
    self.pages[i] = {}
    self.pages[i].title = title
    self.pages[i].tabBtn = tabBtn
    self.pages[i].mapObj = mapObject
    self.pages[i].mapList = mapList
    self.pageIds[i] = configs[i].item_id
  end
  self.root:getChildByPath("frame.bg"):setURL("ui/mobile/texture0/bigtex/minilobby.png")
  local offset = UIFrameMgr:GetScreenEdge()
  if 0 < offset then
    local sWidth = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode():getWidth()
    self.root:getChildByPath("frame.img_bg"):setWidth(sWidth - offset * 2)
  end
end

function MiniWorksDetailsView:ShowPage(index, isPullUp)
  if self.preIndex ~= self.curIndex then
    self.preIndex = self.curIndex
  end
  self.curIndex = index
  if self.preIndex ~= 0 then
    self.pages[self.preIndex].mapObj:setVisible(false)
  end
  if not self.pages[index].mapObj:isVisible() then
    self.pages[index].mapObj:setVisible(true)
  end
end

function MiniWorksDetailsView:GetCurPageIdx()
  return self.curIndex
end

function MiniWorksDetailsView:RenderListItem(pageIdx, itemIdx, itemObj, mapData, mapConfig, mapDescInfo, mapType, callback)
  if GetMapShieldConfig() then
    local shieldBtn = itemObj:getChild("btn_shield")
    if shieldBtn and not tolua.isnull(shieldBtn) then
      shieldBtn:setVisible(true)
    end
  else
    local res, reason = IsInShieldList(mapData.owid)
    if res then
      self:ShowShieldCover(itemObj, reason)
    else
      self:HideShieldCover(itemObj)
    end
  end
  self:SetMapInfo(pageIdx, itemIdx, itemObj, mapData, mapConfig, mapType)
  self:SetMapImg(pageIdx, itemIdx, itemObj, mapData)
  if mapConfig.pageInfo.have_download_button == 1 then
    self:SetBtnStatus(itemObj, mapDescInfo, itemIdx, mapData.owid, pageIdx, callback, true)
  else
    itemObj:getChild("btn_group"):setVisible(false)
  end
  if mapConfig.pageInfo.card == 2 then
    itemObj:getChild("btn_group"):setVisible(true)
    local btnController = itemObj:getChild("btn_group"):getController("btn_controller")
    btnController:setSelectedIndex(5)
    standReportEvent("3", mapConfig.item_id, "QuickStart", "view", {
      cid = tostring(mapData.owid),
      slot = tostring(itemIdx)
    })
  end
end

function MiniWorksDetailsView:IsCacheItemIdx(pageIdx, itemIdx, owid)
  for _, idx in ipairs(self.idxCacheByOwid[pageIdx][owid]) do
    if itemIdx == idx then
      return false
    end
  end
  return true
end

function MiniWorksDetailsView:RefreshBtnStatus(pageIdx, owid, fromowid, callback)
  local list = self.pages[pageIdx].mapList
  local numcs = list:numChildren()
  local fowid = tostring(fromowid)
  print("--wzlog--numcs:", numcs)
  for i = 0, numcs - 1 do
    local itemObj = list:getChildAt(i)
    local cdatastr = itemObj:getChild("map_img"):getCustomData()
    if cdatastr then
      local cdata = utils.split(cdatastr, "|")
      local mapid = cdata[1]
      local itemIdx = cdata[2]
      print("--wzlog--cdata:", cdata)
      print("--wzlog--owid:", owid)
      print("--wzlog--fowid:", fowid)
      if mapid == fowid then
        local mapDescInfo = AccountManager:findWorldDesc(owid)
        self:SetBtnStatus(itemObj, mapDescInfo, itemIdx, fromowid, pageIdx, callback)
      end
    end
  end
end

function MiniWorksDetailsView:SetMapInfo(pageIdx, itemIdx, itemObj, mapData, mapConfig, mapType)
  local mapTagLbl = itemObj:getChild("tag_name")
  local mapNameLbl = itemObj:getChild("map_name")
  local authorNameLbl = itemObj:getChild("author_name")
  local mapSizeLbl = itemObj:getChildByPath("info_group.map_size")
  local downGroup = itemObj:getChildByPath("info_group.down_group")
  local dowloadNumLbl = downGroup:getChild("download_num")
  local gradeGroup = itemObj:getChildByPath("info_group.grade_group")
  local gradeNumLbl = gradeGroup:getChild("grade_num")
  local commentGroup = itemObj:getChildByPath("info_group.comment_group")
  local commentNumLbl = commentGroup:getChild("comment_num")
  local uploadTimeLbl = itemObj:getChildByPath("info_group.upload_time")
  local pageInfo = mapConfig.pageInfo
  mapSizeLbl:setVisible(pageInfo.map_size == 1)
  downGroup:setVisible(pageInfo.map_download == 1)
  gradeGroup:setVisible(pageInfo.map_grade == 1)
  commentGroup:setVisible(pageInfo.commit_num == 1)
  uploadTimeLbl:setVisible(pageInfo.upload_time == 1)
  if mapType then
    itemObj:getController("tag_controller"):setSelectedIndex(tonumber(mapType))
  end
  if mapData then
    mapTagLbl:setText(GetS(self.mapLabelText[mapData.label]))
    mapNameLbl:setText(mapData.name)
    authorNameLbl:setText(mapData.author_name)
    local taname = Utf8StringSub(mapData.author_name, 8)
    G_VipNamePreFixEntrency(authorNameLbl, mapData.author_uin, taname, authorNameLbl:getColor())
    mapSizeLbl:setText(GetInst("lobbyInterface"):GetMbString(mapData.size))
    dowloadNumLbl:setText(GetInst("lobbyInterface"):GetPeopleString(mapData.download_count))
    gradeNumLbl:setText(mapData.star - mapData.star % 0.1)
    commentNumLbl:setText(GetInst("lobbyInterface"):GetPeopleString(mapData.comment_num))
    uploadTimeLbl:setText(GetInst("lobbyInterface"):GetTimeString(mapData.share_version))
  else
    mapTagLbl:setText("-")
    mapNameLbl:setText("-")
    authorNameLbl:setText("-")
    mapSizeLbl:setText("-")
    dowloadNumLbl:setText("-")
    commentNumLbl:setText("-")
    uploadTimeLbl:setText("-")
  end
end

function MiniWorksDetailsView:SetMapImg(pageIdx, itemIdx, itemObj, mapData)
  local mapImgImg = itemObj:getChild("map_img")
  mapImgImg:setCustomData(mapData.owid .. "|" .. itemIdx)
  mapImgImg:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
  GetInst("NewMiniWorksService"):GetMapThumbnail(mapData, nil, function(status, errcode, filepath, userdata)
    pcall(function()
      if self.isClose then
        return
      end
      if mapImgImg then
        if status == NewMiniWorksServiceDownloadStatus.breakLaw or status == NewMiniWorksServiceDownloadStatus.ban then
          mapImgImg:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
        elseif status == NewMiniWorksServiceDownloadStatus.downloadSucess then
          mapImgImg:setURL(filepath)
        end
      end
    end)
  end)
end

function MiniWorksDetailsView:SetBtnStatus(itemObj, mapDescInfo, itemIdx, owid, pageIdx, callback, isInit)
  local btnController = itemObj:getChild("btn_group"):getController("btn_controller")
  if not mapDescInfo or mapDescInfo.openpushtype == 3 then
    btnController:setSelectedIndex(0)
    if callback and self.pageIds[pageIdx] then
      callback(itemIdx, self.pageIds[pageIdx], owid, "view")
    end
    return
  end
  if not mapDescInfo.openpushtype then
    return
  end
  if mapDescInfo.openpushtype == 4 then
    btnController:setSelectedIndex(1)
    if mapDescInfo.openpushprocess then
      itemObj:getChildByPath("btn_group.button2.processbar"):setValue(mapDescInfo.openpushprocess)
    end
  elseif mapDescInfo.openpushtype == 5 then
    btnController:setSelectedIndex(4)
  elseif mapDescInfo.openpushtype == 6 then
    btnController:setSelectedIndex(2)
    if mapDescInfo.openpushprocess then
      itemObj:getChildByPath("btn_group.button3.title"):setText(mapDescInfo.openpushprocess .. "%")
    end
  elseif mapDescInfo.openpushtype < 3 then
    btnController:setSelectedIndex(3)
    if not isInit and callback and self.pageIds[pageIdx] then
      callback(itemIdx, self.pageIds[pageIdx], owid, "map_downloaded")
    end
  end
end

function MiniWorksDetailsView:ShowShieldCover(parentname, shieldReason)
  local shieldFrame = parentname:getChild("shieldFrame")
  local reason = shieldFrame:getChild("n2")
  shieldFrame:setVisible(true)
  reason:setText(shieldReason)
end

function MiniWorksDetailsView:HideShieldCover(parentname)
  local shieldFrame = parentname:getChild("shieldFrame")
  shieldFrame:setVisible(false)
end
