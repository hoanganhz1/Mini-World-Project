local MiniWorksTopicsView = Class("MiniWorksTopicsView", ClassList.UIBaseView)

function MiniWorksTopicsView:Create(param)
  return ClassList.MiniWorksTopicsView.new(param)
end

function MiniWorksTopicsView:Init(param)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(2001)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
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
  self.config = {}
  self.idxCacheByOwid = {}
end

function MiniWorksTopicsView:InitUI(config, mapIds)
  self.config = config
  self:AddTopicTitle(config)
  if mapIds and 0 < #mapIds then
    self.widgets.mapList:setNumItems(#mapIds + 1)
  end
  self.root:getChildByPath("frame.bg"):setURL("ui/mobile/texture0/bigtex/minilobby.png")
  local offset = UIFrameMgr:GetScreenEdge()
  if 0 < offset then
    local sWidth = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode():getWidth()
    self.root:getChildByPath("frame.img_bg"):setWidth(sWidth - offset * 2)
  end
end

function MiniWorksTopicsView:AddTopicTitle(config)
  local itemObj = UIPackage:createObject("newMiniWorks", "topic_titleitem")
  if tolua.isnull(self.widgets.mapList) then
    return
  end
  self.widgets.mapList:addChild(itemObj)
  local topicName = itemObj:getChild("topicName")
  local topicDesc = itemObj:getChild("topicDesc")
  local topicImage = itemObj:getChild("topicImage")
  topicName:setText(config.title)
  topicDesc:setText(config.txt1)
  GetInst("NewMiniWorksService"):DownloadPng(config.pic1, nil, nil, 0, nil, function(status, errcode, filepath)
    pcall(function()
      if status == NewMiniWorksServiceDownloadStatus.downloadSucess then
        topicImage:setURL(filepath)
      end
    end)
  end)
end

function MiniWorksTopicsView:RenderListItem(itemIdx, itemObj, mapData, mapDescInfo, callback)
  if not self.idxCacheByOwid[mapData.owid] then
    self.idxCacheByOwid[mapData.owid] = {}
  end
  if self:IsCacheItemIdx(itemIdx, mapData.owid) then
    table.insert(self.idxCacheByOwid[mapData.owid], itemIdx)
  end
  if not GetInst("MiniUIManager"):IsShown("MiniWorksTopicsAutoGen") or tolua.isnull(self.widgets.mapList) then
    return
  end
  self:SetMapInfo(itemIdx, itemObj, mapData)
  self:SetMapImg(itemIdx, itemObj, mapData)
  self:SetBtnStatus(itemObj, mapDescInfo, itemIdx, mapData.owid, callback, true)
end

function MiniWorksTopicsView:IsCacheItemIdx(itemIdx, owid)
  for _, idx in ipairs(self.idxCacheByOwid[owid]) do
    if itemIdx == idx then
      return false
    end
  end
  return true
end

function MiniWorksTopicsView:RefreshBtnStatus(owid, fromowid, callback)
  for _, itemIdx in ipairs(self.idxCacheByOwid[fromowid]) do
    local itemObj = self.widgets.mapList:getChildAt(itemIdx)
    if itemObj and itemObj:isVisible() then
      local mapDescInfo = AccountManager:findWorldDesc(owid)
      self:SetBtnStatus(itemObj, mapDescInfo, itemIdx, fromowid, callback)
    end
  end
end

function MiniWorksTopicsView:SetMapInfo(itemIdx, itemObj, mapData)
  if not GetInst("MiniUIManager"):IsShown("MiniWorksTopicsAutoGen") or tolua.isnull(self.widgets.mapList) then
    return
  end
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
  uploadTimeLbl:setVisible(false)
  if mapData then
    mapTagLbl:setText(GetS(self.mapLabelText[mapData.label]))
    mapNameLbl:setText(mapData.name)
    local txt, vip = G_VipNamePreFixEntrency(authorNameLbl, mapData.author_uin, mapData.author_name, authorNameLbl:getColor())
    authorNameLbl:setText(txt)
    mapSizeLbl:setText(GetInst("lobbyInterface"):GetMbString(mapData.size))
    dowloadNumLbl:setText(GetInst("lobbyInterface"):GetPeopleString(mapData.download_count))
    gradeNumLbl:setText(mapData.star - mapData.star % 0.1)
    commentNumLbl:setText(GetInst("lobbyInterface"):GetPeopleString(mapData.comment_num))
  else
    mapTagLbl:setText("-")
    mapNameLbl:setText("-")
    authorNameLbl:setText("-")
    mapSizeLbl:setText("-")
    dowloadNumLbl:setText("-")
    commentNumLbl:setText("-")
  end
end

function MiniWorksTopicsView:SetMapImg(itemIdx, itemObj, mapData)
  local mapImgImg = itemObj:getChild("map_img")
  mapImgImg:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
  GetInst("NewMiniWorksService"):GetMapThumbnail(mapData, nil, function(status, errcode, filepath, userdata)
    if not GetInst("MiniUIManager"):IsShown("MiniWorksTopicsAutoGen") or tolua.isnull(self.widgets.mapList) then
      return
    end
    pcall(function()
      local obj = self.widgets.mapList:getChildAt(itemIdx)
      if obj and obj:isVisible() then
        if status == NewMiniWorksServiceDownloadStatus.breakLaw or status == NewMiniWorksServiceDownloadStatus.ban then
          mapImgImg:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
        elseif status == NewMiniWorksServiceDownloadStatus.downloadSucess then
          obj:getChild("map_img"):setURL(filepath)
        end
      end
    end)
  end)
end

function MiniWorksTopicsView:SetBtnStatus(itemObj, mapDescInfo, itemIdx, owid, callback, isInit)
  local btnController = itemObj:getChild("btn_group"):getController("btn_controller")
  if not mapDescInfo or mapDescInfo.openpushtype == 3 then
    btnController:setSelectedIndex(0)
    if callback and self.config.item_id then
      callback(itemIdx, self.config.item_id, owid, "view")
    end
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
    if not isInit and callback and self.config.item_id then
      callback(itemIdx, self.config.item_id, owid, "map_downloaded")
    end
  end
end
