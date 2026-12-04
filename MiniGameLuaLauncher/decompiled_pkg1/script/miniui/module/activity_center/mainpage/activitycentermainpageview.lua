local activityCenterMainPageView = Class("activityCenterMainPageView", ClassList.UIBaseView)

function activityCenterMainPageView:Create(param)
  return ClassList[self.className].new(param)
end

function activityCenterMainPageView:Init(param)
  self.super.Init(self, param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function activityCenterMainPageView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.closeBtn = self.root:getChild("closeBtn")
  widgets.firstLableList = self.root:getChild("firstLableList")
  widgets.bgLoader = self.root:getChild("bgLoader")
  widgets.content = self.root:getChild("content")
end

function activityCenterMainPageView:SetBgUrl(url)
  if not url then
    self.widgets.bgLoader:setIcon(nil)
    return
  end
  self:DownLoadBgByUrl(url)
end

function activityCenterMainPageView:DownLoadBgByUrl(url)
  if url then
    local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(url)
    if getFileExt(thumbnail_) == "png" then
      thumbnail_ = thumbnail_ .. "_"
    end
    
    local function SetCoverPicCallback(mapImg, fileName)
      HideLoadLoopFrame2()
      if mapImg and not tolua.isnull(mapImg) then
        mapImg:setIcon(fileName)
      end
    end
    
    if gFunc_isStdioFileExist(thumbnail_) and gFunc_getStdioFileSize(thumbnail_) > 0 then
      SetCoverPicCallback(self.widgets.bgLoader, thumbnail_)
    else
      if gFunc_isStdioFileExist(thumbnail_) then
        gFunc_deleteStdioFile(thumbnail_)
      end
      ShowNoTransparentLoadLoop()
      MiniLog("map down url is", url)
      ns_http.func.downloadPng(url, thumbnail_, nil, self.widgets.bgLoader, SetCoverPicCallback)
    end
  end
end

function activityCenterMainPageView:RenderFirstLableItem(item, idx)
  local upImg = item:getChild("upImg")
  local downImg = item:getChild("downImg")
  local title = item:getChild("title")
  local info = self.define.firstLable[idx]
  upImg:setURL(info.upImg)
  downImg:setURL(info.downImg)
  title:setText(info.name)
end

function activityCenterMainPageView:SetClickLableShow(idx)
  MiniLog("idx is", idx)
  local list = self.widgets.firstLableList
  local allNum = list:numChildren()
  for i = 0, allNum - 1 do
    local item = list:getChildAt(i)
    local upImg = item:getChild("upImg")
    local downImg = item:getChild("downImg")
    if idx == i + 1 then
      upImg:setVisible(false)
      downImg:setVisible(true)
    else
      upImg:setVisible(true)
      downImg:setVisible(false)
    end
  end
end

function activityCenterMainPageView:OnStart()
end

function activityCenterMainPageView:OnRemove()
end
