local IceFieldPlayGuideCtrl = Class("IceFieldPlayGuideCtrl", ClassList.UIBaseCtrl)

function IceFieldPlayGuideCtrl:Create(param)
  return ClassList.IceFieldPlayGuideCtrl.new(param)
end

function IceFieldPlayGuideCtrl:Init(param)
  self.super:Init(param)
  self.videoObjId = 195
end

function IceFieldPlayGuideCtrl:Start()
  self.super:Start()
  self.view:InitView()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.click, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("IceFieldPlayGuideAutoGen")
  end)
end

function IceFieldPlayGuideCtrl:Refresh()
  self.super:Refresh()
  local pathList = self.model:GetAssetList()
  self.view:SetPic(pathList)
  local guideCfg = self.model:GetGuideCfg()
  self.view:SetTitle(guideCfg.name)
  self.view:SetTips("\231\130\185\229\135\187\233\153\164\229\188\185\231\170\151\229\164\150\228\187\187\230\132\143\228\189\141\231\189\174\229\144\142\229\188\185\231\170\151\230\182\136\229\164\177")
  self:RefreshImageList()
  self.model:SetCurSelect(0)
  self:UpdateDesc()
end

function IceFieldPlayGuideCtrl:RefreshImageList()
end

function IceFieldPlayGuideCtrl:Reset()
  self.super:Reset()
end

function IceFieldPlayGuideCtrl:Remove()
  self.super:Reset()
end

function IceFieldPlayGuideCtrl:FGUIHandleEvent(eventName)
end

function IceFieldPlayGuideCtrl:OnClickLeft(obj, context)
  self:ScrollToSide(-1)
end

function IceFieldPlayGuideCtrl:OnClickRight(obj, context)
  self:ScrollToSide(1)
end

function IceFieldPlayGuideCtrl:OnClickBgMask(obj, context)
  GetInst("MiniUIManager"):CloseUI("IceFieldPlayGuideAutoGen")
end

function IceFieldPlayGuideCtrl:RefreshMapView()
end

function IceFieldPlayGuideCtrl:DownloadThenReplace(imgLoader, pic_url)
  local file_name = self:GetLocalPicPath(pic_url)
  
  local function downloadFinish()
    if gFunc_isStdioFileExist(file_name) then
      local fsize = gFunc_getStdioFileSize(file_name) / 1000
      if 0 < fsize then
        if tolua.isnull(imgLoader) then
          return
        end
        imgLoader:setURL(file_name)
      else
        imgLoader:setURL("ui/snap_empty.png")
      end
      return true
    else
      return false
    end
  end
  
  if not downloadFinish() then
    imgLoader:setURL("ui/snap_empty.png")
    ns_http.func.downloadPng(pic_url, file_name, nil, nil, downloadFinish)
  end
end

function IceFieldPlayGuideCtrl:GetLocalPicPath(pic_url)
  if pic_url and pic_url ~= "" then
    return g_download_root .. trimUrlFile(pic_url) .. "_"
  end
  return ""
end

function IceFieldPlayGuideCtrl:OnImageListScroll(obj, context)
  local num = obj:getNumItems()
  if num <= 1 then
  else
    local pageW = 630
    local scroll = obj:getScrollPane()
    local x = scroll:getScrollingPosX()
    x = x + pageW / 2
    x = 0 < x and x or 0
    local index = math.floor(x / pageW) % num
    self.view:SetCurSelect(index)
    self.model:SetCurSelect(index)
    self:UpdateDesc()
  end
end

function IceFieldPlayGuideCtrl:ScrollToRight()
  local index = self.model:GetCurSelect()
  index = index + 1
  if index >= self.view.picNum then
    index = index % self.view.picNum
  end
  self.view:PicScrollTo(index)
  self.model:SetCurSelect(index)
  self.view:SetCurSelect(index)
  self:UpdateDesc()
end

function IceFieldPlayGuideCtrl:ScrollToSide(offset)
  local index = self.model:GetCurSelect()
  local max = clamp(self.view.picNum - 1, 0, self.view.maxBtnNum - 1)
  index = clamp(index + offset, 0, max)
  self.view:PicScrollTo(index)
  self.model:SetCurSelect(index)
  self.view:SetCurSelect(index)
  self:UpdateDesc()
end

function IceFieldPlayGuideCtrl:ListItemRenderer(obj, index)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  index = index + 1
  Debug_Thumbnal("IceFieldPlayGuideCtrl:ListItemRenderer", table.tostring(index))
  obj:setCustomData(index)
  local imgLoader = obj:getChild("image")
  local videoLoader = obj:getChild("movice")
  local pathList = self.model:GetAssetList()
  local assetUrl = pathList[index] and pathList[index].assetUrl
  if assetUrl then
    if string.find(assetUrl, ".mp4") then
      imgLoader:setURL("ui/snap_empty.png")
    else
      self:DownloadThenReplace(imgLoader, assetUrl)
    end
  else
    imgLoader:setURL("ui/snap_empty.png")
  end
  local vUrl = pathList[index].videoUrl
  if vUrl and string.find(vUrl, ".mp4") then
    videoLoader:setVisible(true)
  else
    videoLoader:setVisible(false)
  end
end

function IceFieldPlayGuideCtrl:SetAligType(nType)
  self.view:SetAligType(nType)
end

function IceFieldPlayGuideCtrl:OnItemClick(obj, context)
  local itemNode = tolua.cast(context:getData(), "miniui.GObject")
  local idx = itemNode:getCustomData() or 0
  MiniLog("IceFieldPlayGuideCtrl:OnItemClick idx", idx)
  local isMoveic, assetUrl = self:ItemIsMovice(idx)
  if isMoveic then
    self.view.widgets.fullScreenVideoPlayer:setVisible(true)
    VideoControlMgrLua:PlayInGLoader(self.view.widgets.fullScreenVideoPlayer, assetUrl, self.videoObjId)
  end
end

function IceFieldPlayGuideCtrl:ItemIsMovice(index)
  local pathList = self.model:GetAssetList()
  local assetUrl = pathList[index] and pathList[index].videoUrl
  if assetUrl and string.find(assetUrl, ".mp4") then
    return true, assetUrl
  end
  return false
end

function IceFieldPlayGuideCtrl:OnVideoClick(obj, context)
  self.view.widgets.fullScreenVideoPlayer:setVisible(false)
  VideoControlMgrLua:StopVideo(self.videoObjId)
end

function IceFieldPlayGuideCtrl:UpdateDesc()
  local guideCfg = self.model:GetGuideCfg()
  local idx = self.model:GetCurSelect()
  idx = idx + 1
  if guideCfg.assetList and guideCfg.assetList[idx] and guideCfg.assetList[idx].desc then
    self.view:SetDesc(guideCfg.assetList[idx].desc)
  end
end
