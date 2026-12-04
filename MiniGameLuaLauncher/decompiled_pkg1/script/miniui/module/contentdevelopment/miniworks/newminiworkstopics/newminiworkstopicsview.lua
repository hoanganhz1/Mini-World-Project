local NewMiniWorksTopicsView = Class("NewMiniWorksTopicsView", ClassList.UIBaseView)

function NewMiniWorksTopicsView:Create(param)
  return ClassList.NewMiniWorksTopicsView.new(param)
end

function NewMiniWorksTopicsView:Init(param)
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

function NewMiniWorksTopicsView:InitUI(config, mapIds)
  self.config = config
  self:AddTopicTitle(config)
  if mapIds and 0 < #mapIds then
    self.widgets.mapList:setNumItems(#mapIds)
  end
  self.root:getChildByPath("frame.bg"):setURL("ui/mobile/texture0/bigtex/minilobby.png")
  local offset = UIFrameMgr:GetScreenEdge()
  if 0 < offset then
    local sWidth = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode():getWidth()
    self.root:getChildByPath("frame.img_bg"):setWidth(sWidth - offset * 2)
  end
end

function NewMiniWorksTopicsView:AddTopicTitle(config)
  if tolua.isnull(self.widgets.mapList) then
    return
  end
  local topicName = self.root:getChild("title")
  local topicDesc = self.root:getChild("title_introduce")
  local topicImage = self.root:getChild("loader_map")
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

function NewMiniWorksTopicsView:RenderListItem(itemIdx, itemObj, mapData, mapDescInfo, callback)
  if not self.idxCacheByOwid[mapData.owid] then
    self.idxCacheByOwid[mapData.owid] = {}
  end
  if self:IsCacheItemIdx(itemIdx, mapData.owid) then
    table.insert(self.idxCacheByOwid[mapData.owid], itemIdx)
  end
  if not GetInst("MiniUIManager"):IsShown("NewMiniWorksTopicsAutoGen") or tolua.isnull(self.widgets.mapList) then
    return
  end
  self:SetMapInfo(itemIdx, itemObj, mapData)
  self:SetMapImg(itemIdx, itemObj, mapData)
  self:SetBtnStatus(itemObj, mapDescInfo, itemIdx, mapData.owid, callback, true)
end

function NewMiniWorksTopicsView:IsCacheItemIdx(itemIdx, owid)
  for _, idx in ipairs(self.idxCacheByOwid[owid]) do
    if itemIdx == idx then
      return false
    end
  end
  return true
end

function NewMiniWorksTopicsView:RefreshBtnStatus(owid, fromowid, callback)
  for _, itemIdx in ipairs(self.idxCacheByOwid[fromowid]) do
    local itemObj = self.widgets.mapList:getChildAt(itemIdx - 1)
    if itemObj and itemObj:isVisible() then
      local mapDescInfo = AccountManager:findWorldDesc(owid)
      self:SetBtnStatus(itemObj, mapDescInfo, itemIdx, fromowid, callback)
    end
  end
end

function NewMiniWorksTopicsView:SetMapInfo(itemIdx, itemObj, mapData)
  if not GetInst("MiniUIManager"):IsShown("NewMiniWorksTopicsAutoGen") or tolua.isnull(self.widgets.mapList) then
    return
  end
  local mapTagLbl = itemObj:getChild("title_type")
  local mapNameLbl = itemObj:getChild("map_name")
  local authorNameLbl = itemObj:getChild("title_name")
  local mapSizeLbl = itemObj:getChild("map_size")
  local dowloadNumLbl = itemObj:getChild("title_download")
  local gradeNumLbl = itemObj:getChild("title_star")
  local commentNumLbl = itemObj:getChild("title_chat")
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

function NewMiniWorksTopicsView:SetMapImg(itemIdx, itemObj, mapData)
  local mapImgImg = itemObj:getChild("map_img")
  mapImgImg:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
  GetInst("NewMiniWorksService"):GetMapThumbnail(mapData, nil, function(status, errcode, filepath, userdata)
    if not GetInst("MiniUIManager"):IsShown("NewMiniWorksTopicsAutoGen") or tolua.isnull(self.widgets.mapList) then
      return
    end
    pcall(function()
      local obj = self.widgets.mapList:getChildAt(itemIdx - 1)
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

function NewMiniWorksTopicsView:SetBtnStatus(itemObj, mapDescInfo, itemIdx, owid, callback, isInit)
  local downloadBtn = itemObj:getChild("btn_download")
  local btnController = downloadBtn:getController("downState")
  local progressIcon = downloadBtn:getChild("n8")
  local progressTxt = downloadBtn:getChild("progerssTxt")
  local mapSize = itemObj:getChild("map_size")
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
    if not isInit and callback and self.config.item_id then
      callback(itemIdx, self.config.item_id, owid, "map_downloaded")
    end
  end
end

function NewMiniWorksTopicsView:InitDownloadBt(mapTem)
  local downloadBt = mapTem:getChild("btn_download")
  local progress = downloadBt:getChild("n8")
  progress:setFillAmount(0)
  local text = downloadBt:getChild("progerssTxt")
  text:setText("0%")
end
