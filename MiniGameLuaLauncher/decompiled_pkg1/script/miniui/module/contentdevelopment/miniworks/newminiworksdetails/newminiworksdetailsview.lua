local NewMiniWorksDetailsView = Class("NewMiniWorksDetailsView", ClassList.UIBaseView)

function NewMiniWorksDetailsView:Create(param)
  return ClassList.NewMiniWorksDetailsView.new(param)
end

function NewMiniWorksDetailsView:Init(param)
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
  self.emptyPage = self.root:getChild("n92")
end

function NewMiniWorksDetailsView:ShowEmptyPage(isShow)
  self.emptyPage:setVisible(isShow)
end

function NewMiniWorksDetailsView:InitUI(configs)
  self.widgets.tabList:setNumItems(#configs)
  for i = 1, #configs do
    local tabBtn = self.widgets.tabList:getChildAt(i - 1)
    local title = configs[i].name
    tabBtn:getChild("title"):setText(title)
    local mapObject = UIPackage:createObject("newMiniWorks", "map_listV2")
    local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
    self.root:addChild(mapObject)
    mapObject:addRelation(scence, Height_RelationType)
    mapObject:addRelation(scence, RightExt_Right_RelationType)
    mapObject:setPosition(221, 83)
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
end

function NewMiniWorksDetailsView:ShowPage(index, isPullUp)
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

function NewMiniWorksDetailsView:GetCurPageIdx()
  return self.curIndex
end

function NewMiniWorksDetailsView:RenderListItem(pageIdx, itemIdx, itemObj, mapData, mapConfig, mapDescInfo, mapType, callback)
  self:SetMapInfo(pageIdx, itemIdx, itemObj, mapData, mapConfig, mapType)
  self:SetMapImg(pageIdx, itemIdx, itemObj, mapData)
  if mapConfig.pageInfo.have_download_button == 1 then
    self:SetBtnStatus(itemObj, mapDescInfo, itemIdx, mapData.owid, pageIdx, callback, true)
  else
  end
end

function NewMiniWorksDetailsView:IsCacheItemIdx(pageIdx, itemIdx, owid)
  for _, idx in ipairs(self.idxCacheByOwid[pageIdx][owid]) do
    if itemIdx == idx then
      return false
    end
  end
  return true
end

function NewMiniWorksDetailsView:RefreshBtnStatus(pageIdx, owid, fromowid, callback)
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

function NewMiniWorksDetailsView:SetMapInfo(pageIdx, itemIdx, itemObj, mapData, mapConfig, mapType)
  local mapTagLbl = itemObj:getChild("title_type")
  local mapNameLbl = itemObj:getChild("map_name")
  local authorNameLbl = itemObj:getChild("title_name")
  local mapSizeLbl = itemObj:getChild("map_size")
  local dowloadNumLbl = itemObj:getChild("title_download")
  local commentNumLbl = itemObj:getChild("title_chat")
  local uploadTime = itemObj:getChild("map_desc")
  local commentGroup = itemObj:getChild("commentGroup")
  local downloadGroup = itemObj:getChild("downloadGroup")
  local pageInfo = mapConfig.pageInfo
  mapSizeLbl:setVisible(pageInfo.map_size == 1)
  uploadTime:setVisible(pageInfo.upload_time == 1)
  commentGroup:setVisible(pageInfo.commit_num == 1)
  downloadGroup:setVisible(pageInfo.map_download == 1)
  if mapData then
    mapTagLbl:setText(GetS(self.mapLabelText[mapData.label]))
    mapNameLbl:setText(mapData.name)
    authorNameLbl:setText(mapData.author_name)
    local taname = Utf8StringSub(mapData.author_name, 8)
    G_VipNamePreFixEntrency(authorNameLbl, mapData.author_uin, taname, authorNameLbl:getColor())
    mapSizeLbl:setText(GetInst("lobbyInterface"):GetMbString(mapData.size))
    dowloadNumLbl:setText(GetInst("lobbyInterface"):GetPeopleString(mapData.download_count))
    commentNumLbl:setText(GetInst("lobbyInterface"):GetPeopleString(mapData.comment_num))
    uploadTime:setText(GetInst("lobbyInterface"):GetTimeString(mapData.share_version))
  else
    mapTagLbl:setText("-")
    mapNameLbl:setText("-")
    authorNameLbl:setText("-")
    mapSizeLbl:setText("-")
    dowloadNumLbl:setText("-")
    commentNumLbl:setText("-")
  end
end

function NewMiniWorksDetailsView:SetMapImg(pageIdx, itemIdx, itemObj, mapData)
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

function NewMiniWorksDetailsView:SetBtnStatus(itemObj, mapDescInfo, itemIdx, owid, pageIdx, callback, isInit)
  local downloadBtn = itemObj:getChild("btn_download")
  local btnController = downloadBtn:getController("downState")
  local progressIcon = downloadBtn:getChild("n8")
  local progressTxt = downloadBtn:getChild("progerssTxt")
  local mapSize = itemObj:getChild("map_size")
  if not mapDescInfo or mapDescInfo.openpushtype == 3 then
    btnController:setSelectedIndex(0)
    if callback and self.pageIds[pageIdx] then
      callback(itemIdx, self.pageIds[pageIdx], owid, "view")
    end
    return
  end
  if mapDescInfo.openpushtype == 4 then
    btnController:setSelectedIndex(1)
    if mapDescInfo.openpushprocess then
      if progressIcon then
        progressIcon:setFillAmount(mapDescInfo.openpushprocess / 100)
      end
      progressTxt:setText(mapDescInfo.openpushprocess .. "%")
    end
  elseif mapDescInfo.openpushtype == 5 then
  elseif mapDescInfo.openpushtype == 6 then
    btnController:setSelectedIndex(2)
  elseif mapDescInfo.openpushtype < 3 then
    btnController:setSelectedIndex(3)
    mapSize:setVisible(false)
    if not isInit and callback and self.pageIds[pageIdx] then
      callback(itemIdx, self.pageIds[pageIdx], owid, "map_downloaded")
    end
  end
end

function NewMiniWorksDetailsView:ShowShieldCover(parentname, shieldReason)
  local shieldFrame = parentname:getChild("shieldFrame")
  local reason = shieldFrame:getChild("n2")
  shieldFrame:setVisible(true)
  reason:setText(shieldReason)
end

function NewMiniWorksDetailsView:HideShieldCover(parentname)
  local shieldFrame = parentname:getChild("shieldFrame")
  shieldFrame:setVisible(false)
end

function NewMiniWorksDetailsView:InitDownloadBt(mapTem)
  local downloadBt = mapTem:getChild("btn_download")
  local progress = downloadBt:getChild("n8")
  progress:setFillAmount(0)
  local text = downloadBt:getChild("progerssTxt")
  text:setText("0%")
end
