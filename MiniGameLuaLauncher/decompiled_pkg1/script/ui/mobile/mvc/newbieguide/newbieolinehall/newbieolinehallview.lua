local NewbieOlineHallView = Class("NewbieOlineHallView", ClassList.UIBaseView)

function NewbieOlineHallView:Create(params)
  return ClassList.NewbieOlineHallView.new(params)
end

function NewbieOlineHallView:Init(param)
  self.super:Init(param)
  Log("=======NewbieOlineHallView:Init()=======")
  self.widget = {}
  self.widget.onlineHallReommendMap = getglobal("NewbieOlineHall")
  self.widget.container = self:GetChild("Container", self.widget.onlineHallReommendMap)
  self.widget.onlineHallCompleteGuide = getglobal("NewbieOlineHallCompleteGuide")
  self.widget.content = self:GetChild("Content", self.widget.onlineHallCompleteGuide)
  self.widget.timeText = self:GetChild("GuideTip2", self.widget.content)
  self.widget.guideTip = self:GetChild("GuideTip1", self.widget.content)
  self.widget.guideBkg = self:GetChild("GuideBkg", self.widget.content)
  self.widget.guideBkg2 = self:GetChild("GuideBkg2", self.widget.content)
  self.widget.head = self:GetChild("Head", self.widget.content)
  self.widget.closeGuideBtn = self:GetChild("CloseGuideBtn", self.widget.onlineHallCompleteGuide)
  self.widget.getRewardBtn = self:GetChild("GetRewardBtn", self.widget.onlineHallCompleteGuide)
  self.widget.changeRoomBt = self:GetChild("ChangeRoomBt", self.widget.container)
  self.widget.closeBt = self:GetChild("CloseBtn", self.widget.container)
  self.widget.mapItems = {}
  for index = 1, self.define.recommendMapShowNum do
    local mapItem = self:GetChild("Map" .. index, self.widget.container)
    self.widget.mapItems[#self.widget.mapItems + 1] = mapItem
  end
  if NewbieGuideManager and NewbieGuideManager:IsNewSwitch() == false then
    self.widget.content:SetSize(400, 183)
    self.widget.guideTip:SetSize(333, 53)
    self.widget.guideTip:SetText(GetS(100680))
    self.widget.guideBkg:Show()
    self.widget.guideBkg2:Hide()
    self.widget.head:SetSize(90, 90)
    self.widget.closeGuideBtn:Hide()
    self.widget.getRewardBtn:Hide()
  else
    self.widget.guideBkg:Hide()
    self.widget.guideBkg2:Show()
    self.widget.timeText:Hide()
  end
end

function NewbieOlineHallView:ShowOnlineHallReommendMap()
  if self.widget.onlineHallReommendMap and not self.widget.onlineHallReommendMap:IsShown() then
    self.widget.onlineHallReommendMap:Show()
  end
end

function NewbieOlineHallView:CloseOnlineHallReommendMap()
  if self.widget.onlineHallReommendMap and self.widget.onlineHallReommendMap:IsShown() then
    self.widget.onlineHallReommendMap:Hide()
  end
end

function NewbieOlineHallView:OnlineHallReommendMapIsShow()
  if self.widget.onlineHallReommendMap and self.widget.onlineHallReommendMap:IsShown() then
    return true
  end
  return false
end

function NewbieOlineHallView:ShowOnlineHallCompleteGuide()
  if self.widget.onlineHallCompleteGuide and not self.widget.onlineHallCompleteGuide:IsShown() then
    self.widget.onlineHallCompleteGuide:Show()
  end
end

function NewbieOlineHallView:CloseOnlineHallCompleteGuide()
  if self.widget.onlineHallCompleteGuide and self.widget.onlineHallCompleteGuide:IsShown() then
    self.widget.onlineHallCompleteGuide:Hide()
  end
end

function NewbieOlineHallView:ShowCloseBtView(show)
end

function NewbieOlineHallView:ShowChangeBtEnable(enable)
  if self.widget.changeRoomBt then
    if enable then
      self.widget.changeRoomBt:Enable()
    else
      self.widget.changeRoomBt:Disable()
    end
  end
end

function NewbieOlineHallView:Show()
end

function NewbieOlineHallView:Refresh()
end

function NewbieOlineHallView:RefreshRecommendView(mapDatas)
  local index = 1
  for key, value in pairs(mapDatas) do
    print("key", key)
    print("value", value)
    if not value then
      self:RefreshMapItem(self.widget.mapItems[index], key, {})
    else
      self.widget.mapItems[index]:Show()
      self:RefreshMapItem(self.widget.mapItems[index], tonumber(value.id), value)
    end
    index = index + 1
    if index == 4 then
      return
    end
  end
  if index < 4 then
    if index == 2 then
      self.widget.mapItems[2]:Hide()
      self.widget.mapItems[3]:Hide()
    elseif index == 3 then
      self.widget.mapItems[3]:Hide()
    end
  end
end

function NewbieOlineHallView:RefreshMapItem(mapItem, mapId, mapData)
  print("RefreshMapItem === 1")
  if not mapItem then
    return
  end
  mapId = mapId or 0
  local isMap = 0 < mapId
  mapData = mapData or {}
  if not isMap then
    mapData = {}
  end
  print("mapData", mapData)
  print("RefreshMapItem === 2")
  mapItem:SetClientString(tostring(mapId))
  local picBgName = "PicBg"
  local typeDescName = "TypeDesc"
  local typeBgName = "TypeBg"
  local mapName = "MapName"
  local authorName = "AuthorName"
  local mapDesName = "MapDes"
  local playBtnName = "PlayBtn"
  local picBg = self:GetChild(picBgName, mapItem)
  local typeDesc = self:GetChild(typeDescName, mapItem)
  local typeBg = self:GetChild(typeBgName, mapItem)
  local map = self:GetChild(mapName, mapItem)
  local author = self:GetChild(authorName, mapItem)
  local mapDes = self:GetChild(mapDesName, mapItem)
  local playBtn = self:GetChild(playBtnName, mapItem)
  if picBg then
    if not mapData.url or mapData.url == "" then
      picBg:SetTexture("ui/snap_empty.png")
    else
      local cachePath = "data/http/thumbs/" .. ns_advert.func.trimUrlFile(mapData.url)
      DownloadThumbnail({
        mapData.url
      }, cachePath, picBg:GetName(), nil)
    end
  end
  if typeDesc and typeBg then
    local gameLabel = tonumber(mapData.mark) or 0
    if 0 < gameLabel then
      GetInst("MapKindMgr"):ShowKind(gameLabel, 1, 1, nil, typeDesc, nil, nil)
      typeDesc:Show()
      typeBg:Show()
    else
      typeDesc:Hide()
      typeBg:Hide()
    end
  end
  if map then
    map:SetText(mapData.name or "-")
  end
  if author then
    author:SetText(mapData.auth or "-")
  end
  if mapDes then
    mapDes:SetText("")
  end
end

function NewbieOlineHallView:RefreshCompleteDialogTime(time)
  if not self.widget.timeText then
    return
  end
  self.widget.timeText:SetText(string.format(GetS(100681), time), 10, 170, 26)
end

function NewbieOlineHallView:HideAll()
  self:CloseOnlineHallReommendMap()
  self:CloseOnlineHallCompleteGuide()
end
