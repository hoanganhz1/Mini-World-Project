local MiniWorksTopicListView = Class("MiniWorksTopicListView", ClassList.UIBaseView)

function MiniWorksTopicListView:Create(param)
  return ClassList.MiniWorksTopicListView.new(param)
end

function MiniWorksTopicListView:Init(param)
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

function MiniWorksTopicListView:InitUI(config, mapIds)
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

function MiniWorksTopicListView:AddTopicTitle(config)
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

function MiniWorksTopicListView:RenderListItem(itemIdx, itemObj, topicData)
  if not GetInst("MiniUIManager"):IsShown("MiniWorksTopicListAutoGen") or tolua.isnull(self.widgets.topicList) then
    return
  end
  self:SetMapInfo(itemIdx, itemObj, topicData)
  self:SetMapImg(itemIdx, itemObj, topicData)
end

function MiniWorksTopicListView:IsCacheItemIdx(itemIdx, owid)
  for _, idx in ipairs(self.idxCacheByOwid[owid]) do
    if itemIdx == idx then
      return false
    end
  end
  return true
end

function MiniWorksTopicListView:RefreshBtnStatus(owid, fromowid, callback)
  for _, itemIdx in ipairs(self.idxCacheByOwid[fromowid]) do
    local itemObj = self.widgets.mapList:getChildAt(itemIdx)
    if itemObj and itemObj:isVisible() then
      local mapDescInfo = AccountManager:findWorldDesc(owid)
      self:SetBtnStatus(itemObj, mapDescInfo, itemIdx, fromowid, callback)
    end
  end
end

function MiniWorksTopicListView:SetMapInfo(itemIdx, itemObj, topicMapData)
  if not GetInst("MiniUIManager"):IsShown("MiniWorksTopicListAutoGen") or tolua.isnull(self.widgets.topicList) then
    return
  end
  local topicMapName = itemObj:getChild("map_name")
  local topicMapDesc = itemObj:getChild("map_desc")
  if itemIdx <= #mapservice.topics then
    topicMapName:setText(mapservice.topics[itemIdx].title or "")
    topicMapDesc:setText(mapservice.topics[itemIdx].txt_small or "")
  else
    topicMapName:setText("-")
    topicMapDesc:setText("-")
  end
end

function MiniWorksTopicListView:SetMapImg(itemIdx, itemObj, topicMapData)
  local topicMapImg = itemObj:getChild("map_img")
  topicMapImg:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
  local filename = "ui/mobile/texture2/bigtex/img_noroom.png"
  
  local function downloadPng_cb()
    if not tolua.isnull(topicMapImg) then
      topicMapImg:setURL(filename)
    end
  end
  
  GetInst("NewMiniWorksService"):DownloadPng(mapservice.topics[itemIdx].pic_small, nil, nil, 0, nil, function(status, errcode, filepath)
    pcall(function()
      if status == NewMiniWorksServiceDownloadStatus.downloadSucess then
        topicMapImg:setURL(filepath)
      end
    end)
  end)
end

function MiniWorksTopicListView:SetArchiveNum(nums)
  self.widgets.topicList:setNumItems(nums)
end
