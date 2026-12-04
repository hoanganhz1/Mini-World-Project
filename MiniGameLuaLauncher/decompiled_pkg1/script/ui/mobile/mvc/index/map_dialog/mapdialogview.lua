local MapDialogView = Class("MapDialogView", ClassList.UIBaseView)

function MapDialogView:Create(param)
  return ClassList.MapDialogView.new(param)
end

function MapDialogView:Init(param)
end

function MapDialogView:ShowData(map)
  local mapView = self:GetChild("DialogFrameMapFrame")
  self:ShowMap(map, mapView)
  self:ShowAuthorInfo(map)
end

function MapDialogView:ShowMap(mapData, mapFrame)
  print("MapDialogView:ShowMap()")
  local content = self:GetChild("MapContent", mapFrame)
  local desc = self:GetChild("Desc", mapFrame)
  local info = mapData.info
  local wdesc = CreateWorldDescFromMap(info)
  desc:SetText(ReplaceFilterString(wdesc.memo), 127, 142, 175)
  local titleTxt
  if mapData.Name and mapData.Name ~= "" then
    titleTxt = mapData.Name
  elseif info and info.name then
    titleTxt = info.name
  end
  titleTxt = ReplaceFilterString(titleTxt)
  local textView = self:GetChild("BottomFrameName", content)
  local stringLength = textView:GetTextExtentWidth(titleTxt)
  local width = textView:GetRealWidth()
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
  local picTexture = self:GetChild("Pic", content)
  picTexture:SetTexture("ui/snap_empty.png")
  picTexture:Show()
  if mapData.cover_5 and mapData.cover_5 ~= "" then
    picTexture:SetTexture("ui/mobile/texture2/bigtex/" .. mapData.cover_5)
  else
    local url = mapData.Cover_1 or mapData.Cover_2 or mapData.Cover_3 or mapData.Cover_4
    local pname = picTexture:GetName()
    if (not url or url == "") and mapData.info then
      local server_url = mapservice.thumbnailServers[1]
      local info = mapData.info
      url = ServerUrlReplaceNode(server_url, info.download_node) .. tostring(info.download_node) .. "/" .. info.download_dir .. "/" .. info.download_thumb_md5 .. ".png"
    end
    MapRecommendViewRefreshSiftPicture(url, pname)
  end
  if mapData.Hot_tag and mapData.Hot_tag == 1 then
    self:GetChild("IconSubscript", content):Show()
    self:GetChild("TextSubscript", content):Show()
  else
    self:GetChild("IconSubscript", content):Hide()
    self:GetChild("TextSubscript", content):Hide()
  end
  local peopleNum = self:GetChild("CurPeople", content)
  local peopleBkg = self:GetChild("PeopleBkg", content)
  local icon = self:GetChild("Icon", content)
  peopleBkg:Hide()
  peopleNum:Hide()
  icon:Hide()
  if mapData and mapData.type ~= 99 then
    peopleBkg:Show()
    peopleNum:Show()
    icon:Show()
    local randomPeople = math.random(6)
    local showStr = ("#c01C010" .. tostring(randomPeople) .. "#n") .. "/6"
    peopleNum:SetText(showStr)
  end
end

function MapDialogView:ShowAuthorInfo(map)
  local wdesc = CreateWorldDescFromMap(map.info)
  local authorFrame = self:GetChild("DialogFrameAuthorFrame")
  local name = self:GetChild("AuthorName", authorFrame)
  local uidStr = self:GetChild("DialogFrameUidStr")
  local playerStr = self:GetChild("DialogFramePlayerStr")
  name:SetText(ReplaceFilterString(wdesc.realNickName))
  uidStr:SetText(getShortUin(wdesc.realowneruin) .. "")
  playerStr:SetText(map.info.download_count .. "")
  local rolemodel = wdesc.realModel
  if rolemodel < 0 then
    rolemodel = rolemodel + 256
  end
  if wdesc.realAVT ~= nil and wdesc.realAVT ~= "" then
    local avt = JSON:decode(wdesc.realAVT)
    HeadCtrl:SetPlayerHead("MapDialogDialogFrameAuthorFrameAuthor", 3, avt)
  else
    HeadCtrl:SetPlayerHead("MapDialogDialogFrameAuthorFrameAuthor", 2, rolemodel)
  end
end
