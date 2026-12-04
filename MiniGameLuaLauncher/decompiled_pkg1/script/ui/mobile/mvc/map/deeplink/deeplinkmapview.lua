local DeepLinkMapView = Class("DeepLinkMapView", ClassList.UIBaseView)

function DeepLinkMapView:Create(param)
  return ClassList.DeepLinkMapView.new(param)
end

function DeepLinkMapView:Init()
end

function DeepLinkMapView:showSimpleMapInfo(simpleMapInfo)
end

function DeepLinkMapView:ShowMap(mapInfo, standby1)
  PrintMapInfo(mapInfo)
  if not mapInfo then
    return
  end
  local titleTxt = mapInfo.name and mapInfo.name or ""
  local textView = getglobal("DeepLinkMapContentMapTitleText")
  local imageMap = getglobal("DeepLinkMapContentMap")
  local typeIcon = getglobal("DeepLinkMapContentTypeIcon")
  self:ShowJoinButton(true, standby1)
  if not self.isLoadSimpleInfo then
    self:SetFormatTitleText(textView, titleTxt)
    self:LoadMapPic(imageMap, mapInfo)
  end
  self:ShowMapIntroduce(mapInfo)
end

function DeepLinkMapView:clearShow()
  local textView = getglobal("DeepLinkMapContentMapTitleText")
  local imageMap = getglobal("DeepLinkMapContentMap")
  local desc = getglobal("DeepLinkMapContentRecommendTips")
  textView:SetText("")
  desc:SetText("")
  imageMap:SetTexture("ui/snap_empty.png")
end

function DeepLinkMapView:ShowMapIntroduce(mapData)
  print("deeplink ShowMapIntroduce mapData =", mapData)
  if not mapData then
    return
  end
  local worldDesc = CreateWorldDescFromMap(mapData)
  local desc = getglobal("DeepLinkMapContentRecommendTips")
  desc:SetText(ReplaceFilterString(worldDesc and worldDesc.memo or ""))
end

function DeepLinkMapView:SetFormatTitleText(textView, titleTxt)
  if not textView or not titleTxt then
    return
  end
  local stringLength = textView:GetTextExtentWidth(titleTxt)
  local width = textView:GetWidth()
  local needAppend = false
  while stringLength > width do
    needAppend = true
    titleTxt = string.sub(titleTxt, 1, #titleTxt - 1)
    stringLength = textView:GetTextExtentWidth(titleTxt .. "...")
  end
  if needAppend then
    titleTxt = titleTxt + "..."
  end
  textView:SetText(titleTxt)
end

function DeepLinkMapView:LoadMapPic(imageView, mapData)
  if not imageView or not mapData then
    return
  end
  imageView:SetTexture("ui/snap_empty.png")
  GetMapThumbnail(mapData, imageView:GetName())
end

function DeepLinkMapView:showRecommendCount(mapData)
  local recommendTips = getglobal("DeepLinkMapContentRecommendTips")
  if mapData.push_up3 and mapData.push_up3 > 0 then
    recommendTips:SetText(string.format("%s", GetS(1000019, "#c64759D" .. tostring(mapData.push_up3) .. "#n")))
  else
    local download_num = mapData.download_count or 0
    local playerCount = ""
    if lang_show_as_K() and 1000 < download_num then
      playerCount = string.format("%0.1fK", download_num / 1000)
    elseif 10000 < download_num then
      playerCount = string.format("%0.1f", download_num / 10000)
    else
      playerCount = download_num
    end
    local showStr = string.format("%s", GetS(1000020, "#c64759D" .. tostring(playerCount) .. "#n"))
    recommendTips:SetText(showStr)
  end
end

function DeepLinkMapView:ShowJoinButton(bShow, standby1)
  local joinBtn = getglobal("DeepLinkMapJoin")
  if joinBtn then
    if bShow then
      local deepLinkCid = t_autojump_service.deeplink.cid
      standReportEvent("9999", "CHANNEL_USER_POP", "Join_button", "view", {
        cid = deepLinkCid,
        standby1 = standby1 or "",
        standby2 = ""
      })
      joinBtn:Show()
    else
      joinBtn:Hide()
    end
  end
end

function DeepLinkMapView:ShowMapType(imageView, picName)
  if not imageView then
    return
  end
  if not picName or picName == 0 then
    imageView:Hide()
    return
  end
  imageView:SetTextureHuiresXml("ui/mobile/texture2/index.xml")
  imageView:SetTexUV(picName)
  imageView:Show()
end

function DeepLinkMapView:ShowMapName(mapName)
  if mapName then
    local textView = getglobal("DeepLinkMapContentMapTitleText")
    self:SetFormatTitleText(textView, mapName)
  end
end
