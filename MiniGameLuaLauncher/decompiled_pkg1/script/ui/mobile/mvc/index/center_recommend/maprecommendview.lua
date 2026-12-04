local MapRecommendView = Class("MapRecommendView", ClassList.UIBaseView)

function MapRecommendView:Create(param)
  return ClassList.MapRecommendView.new(param)
end

function MapRecommendView:Init()
  self.fingerBtn = nil
  self.gameTypeAndMoreBtns = {}
  self.mModelList = self:GetChild("ModelList")
  self.mMoreFrame = self:GetChild("MoreFrame")
  self.mMoreListView = self:GetChild("MoreList", self.mMoreFrame)
  self.mModelList:Show()
  self.mMoreFrame:Hide()
end

function MapRecommendView:Fresh()
end

function MapRecommendView:ShowModelList(data)
  print("MapRecommendView:ShowModelList() data = ", data)
  local hight = self.mModelList:GetParentFrame():GetRealHeight()
  if hight < 598 then
    hight = 598
  end
  local width = self.mModelList:GetParentFrame():GetRealWidth()
  if width < 1216 then
    width = 1216
  end
  self.mModelList:initData(width, hight, 0, 1)
end

function MapRecommendView:ShowModelCell(modelData, cell, typeIconName)
  print("MapRecommendView:ShowModelCell() modeData = ", modelData)
  local btnType = self:GetChild("BtnType", cell)
  local btnMore = self:GetChild("BtnMore", cell)
  btnMore:Hide()
  if modelData.button_more ~= 0 then
    btnMore:Show()
    standReportEvent("10001", "CONTENT_PAGE_1", "More_button", "view", {
      standby1 = modelData.ID
    })
    print("\228\184\138\230\138\165More_button\229\159\139\231\130\185", modelData.ID)
  end
  print("btnMoreName = ", btnMore:GetName())
  if modelData.AI ~= 3 then
    btnType:Show()
    self:ShowMapType(btnType, typeIconName, modelData.ID)
    self:ShowMapList(modelData, cell, typeIconName)
  else
    self:ShowAuthorList(modelData, cell)
  end
end

function MapRecommendView:ShowMapList(modelData, cell, typeIconName)
  print("MapRecommendView:ShowMapList")
  self:GetChild("AuthorList", cell):Hide()
  self:GetChild("Title", cell):Hide()
  local listView = self:GetChild("List", cell)
  listView:Show()
  local count = #modelData.maps
  local showNum = 0
  if type(modelData.show_num) == "number" then
    showNum = modelData.show_num
  elseif type(modelData.show_num) == "string" then
    showNum = tonumber(modelData.show_num)
  end
  if count > showNum then
    count = showNum
  end
  local listWidth = self.mModelList:GetRealWidth()
  listView:initData(listWidth, 194, 1, count)
  local plane = self:GetChild("Plane", listView)
  local width = count * 274 - 18
  local rad = (listWidth - 1217) / 1.6
  if width < listWidth - rad then
    width = listWidth - rad
  end
  plane:SetWidth(width)
end

function MapRecommendView:ShowAuthorList(modelData, cell)
  print("MapRecommendView:ShowAuthorList()")
  self:GetChild("List", cell):Hide()
  self:GetChild("BtnType", cell):Hide()
  self:GetChild("BtnMore", cell):Hide()
  self:GetChild("Title", cell):Show()
  local listWidth = self.mModelList:GetRealWidth()
  local authorList = self:GetChild("AuthorList", cell)
  authorList:Show()
  authorList:initData(listWidth, 120, 1, #modelData.developer)
  local plane = self:GetChild("Plane", authorList)
  local width = 2142
  local rad = (listWidth - 1217) / 1.6
  if width < listWidth - rad then
    width = listWidth - rad
  end
  plane:SetWidth(width)
end

function MapRecommendView:CreateModelCell(tableView, idx)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    print("CreateModelCell-name = ", tableView:GetName() .. "ModelFrame" .. uiidx)
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", tableView:GetName() .. "ModelFrame" .. uiidx, "MapRecommendMapListSmallTemplate", tableView:GetName())
  else
    cell:Show()
  end
  local index = idx + 1
  cell:SetClientUserData(0, index)
  return cell
end

function MapRecommendView:CreateMapCell(tableView, idx)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", tableView:GetName() .. "ViewMap" .. uiidx, "MapRecommendMapListItemSmall", tableView:GetName())
  else
    cell:Show()
  end
  return cell
end

function MapRecommendView:CreateMoreMapCell(tableView, idx)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    print("CreateMoreMapCell == ", tableView:GetName() .. "ViewMap" .. uiidx)
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", tableView:GetName() .. "ModelFrame" .. uiidx, "MapRecommendMoreMapListSmallTemplate", tableView:GetName())
  else
    cell:Show()
  end
  return cell
end

function MapRecommendView:CreateAuthorCell(tableView, idx)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", tableView:GetName() .. "ViewMap" .. uiidx, "MapRecommendDeveloperAuthorTemplate", tableView:GetName())
  else
    cell:Show()
  end
  return cell
end

function MapRecommendView:ShowDeveloperItem(developerItem, cell)
  local author = self:GetChild("Author", cell)
  local name = self:GetChild("Name", cell)
  local roleInfo = developerItem.RoleInfo
  local header = developerItem.header
  if not roleInfo then
    author:SetTexture("ui/roleicons/1000.png")
    name:SetText("")
  else
    HeadCtrl:SetPlayerHeadByUin(author:GetName(), developerItem.UID, roleInfo.Model, roleInfo.SkinID, roleInfo.HasAvatar)
    InterceptWithWidth(roleInfo.NickName, name)
  end
end

local MapTextureORM = {}
local TextureDownloadCount = {}

function MapRecommendViewSiftDownLoadPic(pic_url, bkgName)
  local tmp_file_name = GetSiftTempPicPath(pic_url)
  local file_name = GetSiftLocalPicPath(pic_url)
  if not downloading and gFunc_isFileExist(tmp_file_name) then
    gFunc_deleteStdioFile(tmp_file_name)
  end
  print("=============>>>2", bkgName, pic_url)
  
  local function downloadPng_cb(textureName, cb_param)
    gFunc_renameStdioPath(tmp_file_name, file_name)
    downloading = false
    print("=============>>>6", textureName, cb_param)
    TextureDownloadCount[cb_param] = TextureDownloadCount[cb_param] + 1
    if MapTextureORM[bkgName] == cb_param then
      MapRecommendViewRefreshSiftPicture(cb_param, textureName)
    end
  end
  
  print("=============>>>3", bkgName, copy_table(MapTextureORM[bkgName]))
  downloading = true
  ns_http.func.downloadPng(pic_url, tmp_file_name, nil, bkgName, downloadPng_cb, pic_url, 1)
end

function MapRecommendViewRefreshSiftPicture(url, bkgName)
  print("=============>>>1", bkgName, url)
  MapTextureORM[bkgName] = url
  local file_name = GetSiftLocalPicPath(url)
  local fileSize = gFunc_getStdioFileSize(file_name) / 1000
  local bkgTexture = getglobal(bkgName)
  if not gFunc_isFileExist(file_name) or fileSize <= 0 then
    bkgTexture:SetTexture("ui/snap_empty.png")
    if not TextureDownloadCount[url] or TextureDownloadCount[url] <= 3 then
      TextureDownloadCount[url] = TextureDownloadCount[url] or 1
      MapRecommendViewSiftDownLoadPic(url, bkgName)
    end
    TextureDownloadCount[url] = 1
    return
  end
  print("=============>>>8", bkgName, url)
  bkgTexture:ReleaseTexture(file_name)
  bkgTexture:SetTexture(file_name)
  bkgTexture:Show()
end

function MapRecommendView:ShowMap(mapData, item)
  print("MapRecommendView:ShowMap()")
  local eventTb = {}
  eventTb.cid = mapData.WID or mapData.wid
  eventTb.standby2 = mapData.type
  if self:IsShownMore() then
    eventTb.standby3 = mapData.Mode_ID
    standReportEvent("10001", "CONTENT_PAGE_1_MORE", "game_show", "view", eventTb)
  else
    eventTb.standby3 = mapData.Mode_ID
    standReportEvent("10001", "CONTENT_PAGE_1", "game_show", "view", eventTb)
  end
  local info = mapData.info
  local titleTxt
  if mapData.Name and mapData.Name ~= "" then
    titleTxt = mapData.Name
  elseif info and info.name then
    titleTxt = info.name
  end
  titleTxt = ReplaceFilterString(titleTxt)
  local textView = self:GetChild("BottomFrameName", item)
  InterceptWithWidth(titleTxt, textView)
  local picTexture
  local actionPic = self:GetChild("ActionPic", item)
  local actionMask = self:GetChild("ActionMaskBtn", item)
  local bottomFrame = self:GetChild("BottomFrame", item)
  if mapData.category == 2 or mapData.category == 3 then
    actionPic:Show()
    actionMask:Show()
    bottomFrame:Hide()
    picTexture = actionPic
  else
    actionPic:Hide()
    actionMask:Hide()
    bottomFrame:Show()
    picTexture = self:GetChild("Pic", item)
  end
  picTexture:SetTexture("ui/snap_empty.png")
  picTexture:Show()
  if mapData.cover_5 and mapData.cover_5 ~= "" then
    picTexture:SetTexture("ui/mobile/texture2/distribution/" .. mapData.cover_5)
  else
    local url = mapData.Cover_1 or mapData.Cover_2 or mapData.Cover_3 or mapData.Cover_4
    local pName = picTexture:GetName()
    if (not url or url == "") and mapData.info then
      local server_url = mapservice.thumbnailServers[1]
      local info = mapData.info
      local tag1 = ServerUrlReplaceNode(server_url, info.download_node)
      local tag2 = tostring(info.download_node)
      local tag3 = info.download_dir or ""
      local tag4 = info.download_thumb_md5 or ""
      if tag1 and tag2 and tag3 and tag4 then
        url = tag1 .. tag2 .. "/" .. tag3 .. "/" .. tag4 .. ".png"
      end
    end
    if url and url ~= "" then
      MapRecommendViewRefreshSiftPicture(url, pName)
    end
  end
  if mapData.Hot_tag and mapData.Hot_tag == 1 then
    self:GetChild("IconSubscript", item):Show()
    self:GetChild("TextSubscript", item):Show()
  else
    self:GetChild("IconSubscript", item):Hide()
    self:GetChild("TextSubscript", item):Hide()
  end
  if mapData.download == nil or mapData.download == "" then
    self:GetChild("Heats", item):Hide()
    self:GetChild("IconHeats", item):Hide()
  else
    self:GetChild("Heats", item):Show()
    self:GetChild("IconHeats", item):Show()
    local interval = string.sub(mapData.download, 2, -2)
    local downloads = utils.split(interval, ",")
    print("MapRecommendView:ShowMap() downloads=", downloads)
    local download = math.random(tonumber(downloads[1]), tonumber(downloads[2]))
    if download < 1000 then
      self:GetChild("Heats", item):SetText(math.ceil(download) .. "")
    else
      self:GetChild("Heats", item):SetText(math.ceil(download / 1000) .. "K")
    end
  end
  local peopleNum = self:GetChild("CurPeople", item)
  local peopleBkg = self:GetChild("PeopleBkg", item)
  local icon = self:GetChild("Icon", item)
  peopleBkg:Hide()
  peopleNum:Hide()
  icon:Hide()
  print("\231\148\159\229\173\152\230\168\161\229\188\143\239\188\154", mapData.type, mapData.Name, mapData and (mapData.type == 2 or mapData.type == 99))
  if mapData and mapData.type ~= 99 then
    peopleBkg:Show()
    peopleNum:Show()
    icon:Show()
    local randomPeople = math.random(6)
    local showStr = ("#c01C010" .. tostring(randomPeople) .. "#n") .. "/6"
    peopleNum:SetText(showStr)
  end
  return item
end

function MapRecommendView:GetModelListView()
  return self.mModelList
end

function MapRecommendView:ShowMoreByMaps(mode, maps, gameTypePicName)
  local gameTypeIcon = getglobal("MapRecommendMoreFrameTitleIcon")
  self:ShowMoreMapType(gameTypeIcon, gameTypePicName)
  self.mModelList:Hide()
  self.mMoreFrame:Show()
  self:ShowMoreList(maps)
  local eventTb = {}
  eventTb.cid = mode.ID
  standReportEvent("10001", "CONTENT_PAGE_1_MORE", "", "view", eventTb)
end

function MapRecommendView:CloseMore()
  self.mModelList:Show()
  self.mMoreFrame:Hide()
end

function MapRecommendView:IsShownMore()
  return self.mMoreFrame:IsShown()
end

function MapRecommendView:RefreshModelListView(isStatic)
  local isStatic = isStatic or false
  local width = self.mModelList:GetParentFrame():GetRealWidth()
  local height = self.mModelList:GetParentFrame():GetRealHeight()
  self.mModelList:initData(width, height, 0, 1, isStatic)
end

function MapRecommendView:ShowMapType(btnType, picName, id)
  if not btnType then
    return
  end
  local btnNormal = self:GetChild("Normal", btnType)
  local btnCheckedBG = self:GetChild("CheckedBG", btnType)
  if not picName or picName == 0 then
    btnType:Hide()
    return
  end
  btnNormal:SetTextureHuiresXml("ui/mobile/texture2/index.xml")
  btnNormal:SetTexUV(picName)
  btnCheckedBG:SetTextureHuiresXml("ui/mobile/texture2/index.xml")
  btnCheckedBG:SetTexUV(picName)
  local eventTb = {}
  eventTb.standby1 = id
  standReportEvent("10001", "CONTENT_PAGE_1", "mode", "view", eventTb)
end

function MapRecommendView:ShowMoreMapType(imageView, picName, isFromModelList)
  if not imageView then
    return
  end
  if not picName or picName == 0 then
    imageView:Hide()
    return
  end
  imageView:SetTextureHuiresXml("ui/mobile/texture2/index.xml")
  imageView:SetTexUV(picName)
end

function MapRecommendView:ShowMoreCell(moreData, cell)
  print("MapRecommendView:ShowMoreCell() modeData = ", moreData)
  local listView = self:GetChild("List", cell)
  local count = #moreData
  local listWidth = self.mMoreListView:GetRealWidth()
  local listHight = self.mMoreListView:GetRealHeight()
  listView:initData(listWidth, 194, 1, count)
  local plane = self:GetChild("Plane", listView)
  local width = count * 274 - 18
  local rad = (listWidth - 1217) / 1.6
  if width < listWidth - rad then
    width = listWidth - rad
  end
  plane:SetWidth(width)
end

function MapRecommendView:ShowMoreList(data)
  print("MapRecommendView:ShowModelList() data = ", data)
  local hight = self.mMoreListView:GetParentFrame():GetRealHeight()
  if hight < 598 then
    hight = 598
  end
  local width = self.mMoreListView:GetParentFrame():GetRealWidth()
  if width < 1216 then
    width = 1216
  end
  self.mMoreListView:initData(width, hight, 0, 1)
end

function MapRecommendView:ShowGuideFinger(mapView)
  local guideIndex = GetGuideStep()
  if guideIndex ~= 3 then
    return
  end
  local fingerBtn = self:GetChild("FingerBtn", mapView)
  fingerBtn:Show()
  self.fingerBtn = fingerBtn
end

local FingerScale = 1
local ScaleSpeed = 0.1

function MapRecommendView:SetFingerAnimation(node)
  if not node then
    return
  end
  local Finger = self:GetChild("Finger", node)
  FingerScale = FingerScale + ScaleSpeed
  if 1.3 < FingerScale then
    FingerScale = 1.3
    ScaleSpeed = -0.05
  elseif FingerScale < 1 then
    FingerScale = 1
    ScaleSpeed = 0.05
  end
  local width = 100 * FingerScale
  local height = 100 * FingerScale
  Finger:SetSize(width, height)
end

function MapRecommendView:FingerOnUpdate()
  if self.fingerBtn then
    self:SetFingerAnimation(self.fingerBtn)
  end
end

function MapRecommendView:HideGuideFinger(cell)
  if cell then
    local fingerBtn = self:GetChild("FingerBtn", cell)
    fingerBtn:Hide()
    return
  end
  if self.fingerBtn and self.fingerBtn:IsShown() then
    self.fingerBtn:Hide()
  end
end
