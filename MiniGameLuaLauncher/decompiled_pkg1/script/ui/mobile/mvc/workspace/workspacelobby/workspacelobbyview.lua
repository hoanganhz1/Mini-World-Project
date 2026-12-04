local WorkSpaceLobbyView = Class("WorkSpaceLobbyView", ClassList.UIBaseView)

function WorkSpaceLobbyView:Create(param)
  return ClassList.WorkSpaceLobbyView.new(param)
end

local function getName(subfix)
  local prefix = "WorkSpaceLobby"
  return prefix .. subfix
end

function WorkSpaceLobbyView:Init(param)
  self.widget = {}
  self.widget.ActiveSliderListItems = {}
  self.widget.AllSliderListItems = {}
  self.widget.GZS_Box = getglobal(getName("BodyExhibitionGZS_Box"))
  self.widget.GZS_BoxBkg = getglobal(getName("BodyExhibitionGZS_BoxBkg"))
  self.widget.GZS_BoxPlane = getglobal(getName("BodyExhibitionGZS_BoxPlane"))
  self.widget.TitleFrame = getglobal(getName("BodyTitleFrame"))
  self.widget.CloseBtn = getglobal(getName("CloseBtn"))
  self.widget.BodyFrame = getglobal(getName("Body"))
  self.widget.Mask = getglobal(getName("Mask"))
  self.widget.BodyBkg = getglobal(getName("BodyBkg"))
  self.widget.BodyBkg2 = getglobal(getName("BodyBkg2"))
  self.widget.Banner = getglobal(getName("BodyBannerPic"))
end

function WorkSpaceLobbyView:Refresh(viewType)
  if viewType == 2 then
    self.widget.Mask:Hide()
    self.widget.BodyBkg:Hide()
    self.widget.BodyBkg2:Hide()
    self.widget.TitleFrame:Hide()
    self.widget.CloseBtn:Hide()
    self.widget.BodyFrame:SetPoint("topleft", "PlayerExhibitionCenterBkgWhite", "topleft", 0, 0)
    self.widget.BodyBkg:SetSize(1094, 663)
    self.widget.BodyBkg2:SetSize(1094, 663)
    self.widget.GZS_Box:SetSize(1072, 389)
    self.widget.GZS_BoxBkg:SetSize(1072, 389)
    self.widget.BodyFrame:SetSize(1104, 659)
  else
    self.widget.Mask:Show()
    self.widget.BodyBkg:Show()
    self.widget.BodyBkg2:Show()
    self.widget.TitleFrame:Show()
    self.widget.CloseBtn:Show()
    self.widget.BodyFrame:SetPoint("topleft", "PlayerExhibitionCenterBkgWhite", "topleft", -60, 10)
    self.widget.BodyBkg:SetSize(1094, 653)
    self.widget.BodyBkg2:SetSize(1094, 653)
    self.widget.GZS_Box:SetSize(1072, 379)
    self.widget.GZS_BoxBkg:SetSize(1072, 379)
    self.widget.BodyFrame:SetSize(1104, 649)
  end
end

function WorkSpaceLobbyView:SetMyWorkSpaceFlag(flag)
  self.showMyWorkSpace = flag
end

function WorkSpaceLobbyView:HideAllSliderListItems()
  for k, v in ipairs(self.widget.ActiveSliderListItems) do
    v:Hide()
  end
  self.widget.ActiveSliderListItems = {}
  local originX = self.widget.GZS_Box:GetWidth()
  self.widget.GZS_Box:setSlidingPlaneSize(originX, 425)
  self.widget.GZS_Box:resetOffsetPos()
end

function WorkSpaceLobbyView:UpdateSliderListItems(datas)
  for k, v in pairs(datas) do
    local item = self:GetSliderListItem(k)
    self:SetItemPosition(item, k)
    self.widget.ActiveSliderListItems[k] = item
    item:Show()
    self:UpdateWorkSpaceItem(item:GetName(), v)
  end
  local parentName = "WorkSpaceLobbyBodyExhibitionGZS_Box"
  local planeName = parentName .. "Plane"
  local offsetX, offsetY = 13, 15
  local itemWidth, itemHeight = 512, 130
  local ActiveItemNums = #self.widget.ActiveSliderListItems
  local y = math.ceil(ActiveItemNums / 2) * (itemHeight + offsetY)
  if self.showMyWorkSpace then
    y = y + 220
  else
    y = y + 45
  end
  y = 425 < y and y or 425
  local originX = getglobal(planeName):GetWidth()
  getglobal(parentName):setSlidingPlaneSize(originX, y)
  getglobal(parentName):ReSetSliderBarSize()
end

function WorkSpaceLobbyView:SetItemPosition(item, index)
  local node = "WorkSpaceLobbyBodyExhibitionGZS_BoxPlane"
  local offsetX, offsetY = 13, 15
  local itemWidth, itemHeight = 512, 130
  local x, y = 0, 0
  x = math.floor((index - 1) % 2) * (itemWidth + offsetX) + 17
  y = math.floor((index - 1) / 2) * (itemHeight + offsetY)
  if self.showMyWorkSpace then
    y = y + 220
  else
    y = y + 45
  end
  item:SetPoint("topleft", node, "topleft", x, y)
end

function WorkSpaceLobbyView:UpdateWorkSpaceItem(frame_name, info)
  if "" ~= frame_name and nil ~= frame_name and nil ~= info then
    local HeadBtnIcon = getglobal(frame_name .. "HeadBtnIcon")
    local name = getglobal(frame_name .. "Name")
    local Icon = getglobal(frame_name .. "Icon")
    local ID = getglobal(frame_name .. "ID")
    local MasterName = getglobal(frame_name .. "MasterName")
    local NumberCount = getglobal(frame_name .. "NumberCount")
    local DownCount = getglobal(frame_name .. "DownCount")
    local MapCount = getglobal(frame_name .. "MapCount")
    name:SetText(info.name)
    local namewidth = name:GetTextExtentWidth(info.name) or 120
    ID:SetText(string.format("ID:%s", info.studio_id))
    MasterName:SetText(string.format(GetS(60001) .. ":%s", info.leader_name))
    NumberCount:SetText(string.format("%s/%s", info.member_count, info.vip == 1 and 200 or 100))
    DownCount:SetText(self:MapDownloadCountsAdapt(info.map_download))
    MapCount:SetText(info.map_count)
    if info.head and info.cachePath then
      DownloadThumbnail({
        info.head
      }, info.cachePath, HeadBtnIcon:GetName(), nil)
    end
    if info.vip == 1 then
      Icon:Show()
      Icon:SetPoint("Left", frame_name .. "Name", "Left", namewidth + 10, -3)
    else
      Icon:Hide()
    end
    getglobal(frame_name .. "DownCountIcon"):Hide()
    DownCount:Hide()
    getglobal(frame_name .. "MapCountIcon"):Hide()
    MapCount:Hide()
  end
end

function WorkSpaceLobbyView:GetSliderListItem(Index)
  local parentName = "WorkSpaceLobbyBodyExhibitionGZS_Box"
  local itemname = parentName .. Index
  if self.widget.ActiveSliderListItems[Index] then
    print(string.format("\231\172\172%s\233\161\185\229\183\178\231\187\143\230\152\175\230\152\190\231\164\186\231\154\132", Index))
  elseif not self.widget.AllSliderListItems[Index] and HasUIFrame(itemname) then
    print(string.format("error \231\172\172%s\233\161\185\230\178\161\232\174\176\229\189\149\228\184\139\230\157\165\228\189\134\230\152\175\229\173\152\229\156\168\232\191\153\228\184\170\233\161\185", Index))
  end
  if not self.widget.AllSliderListItems[Index] then
    self:CreateNewSliderListItems(Index, Index)
  end
  return self.widget.AllSliderListItems[Index]
end

function WorkSpaceLobbyView:CreateNewSliderListItems(startIndex, endIndex)
  local templateName = "GZS_WorkSpaceInfoTemplate"
  local parentName = "WorkSpaceLobbyBodyExhibitionGZS_Box"
  local planeName = parentName .. "Plane"
  for i = startIndex, endIndex do
    local itemname = parentName .. i
    local item = UIFrameMgr:CreateFrameByTemplate("Button", itemname, templateName, parentName)
    if item then
      self.widget.AllSliderListItems[i] = item
      item:Hide()
      item:SetClientID(i)
      getglobal(itemname .. "Detail"):SetClientID(i)
    else
      ShowGameTips(string.format("\229\136\155\229\187\186\231\172\172%s\233\161\185\229\164\177\232\180\165", i))
    end
  end
end

function WorkSpaceLobbyView:RefreshMyWorkSpaceItems(data)
  local templateName = "GZS_TitleTemplate"
  local parentName = "WorkSpaceLobbyBodyExhibitionGZS_Box"
  local planeName = parentName .. "Plane"
  local itemname = "FirstTitleItem"
  if not self.FirstTitleItem then
    self.FirstTitleItem = UIFrameMgr:CreateFrameByTemplate("Frame", itemname, templateName, parentName)
    self.FirstTitleItem:SetPoint("topleft", planeName, "topleft", 22, 14)
    self.FirstTitleItem_Text = getglobal(itemname .. "Title")
  end
  self.FirstTitleItem_Text:SetText(data and GetS(60122) or GetS(60080))
  if data then
    if not self.MyWorkSpaceItem then
      templateName = "GZS_MyWorkSpaceTemplate"
      parentName = "WorkSpaceLobbyBodyExhibitionGZS_Box"
      planeName = parentName .. "Plane"
      itemname = "MyWorkSpaceItem"
      self.MyWorkSpaceItem = UIFrameMgr:CreateFrameByTemplate("Button", itemname, templateName, parentName)
      self.MyWorkSpaceItem:SetPoint("topleft", planeName, "topleft", 16, 45)
      self.MyWorkItem_HeadBtnIcon = getglobal(itemname .. "HeadBtnIcon")
      self.MyWorkItem_Name = getglobal(itemname .. "Name")
      self.MyWorkItem_Icon = getglobal(itemname .. "Icon")
      self.MyWorkItem_ID = getglobal(itemname .. "ID")
      self.MyWorkItem_NumberCount = getglobal(itemname .. "NumberCount")
      self.MyWorkItem_MapCount = getglobal(itemname .. "MapCount")
      self.MyWorkItem_Day = getglobal(itemname .. "Day")
    end
    local info = data
    local workSpaceId = GetInst("WorkSpaceDataManager"):GetMyWorkSpaceID()
    if data and data[workSpaceId] then
      info = data[workSpaceId]
    end
    self.MyWorkItem_Name:SetText(info.workName)
    local namewidth = self.MyWorkItem_Name:GetTextExtentWidth(info.workName) or 120
    self.MyWorkItem_ID:SetText(string.format("ID:%s", info.uin))
    self.MyWorkItem_NumberCount:SetText(string.format("%s/%s", info.memberCount, info.vip == 1 and 200 or 100))
    self.MyWorkItem_MapCount:SetText(info.mapCount)
    self.MyWorkItem_Day:SetText(GetS(60123) .. info.joinTime)
    if info.workIcon and info.cachePath then
      DownloadThumbnail({
        info.workIcon
      }, info.cachePath, self.MyWorkItem_HeadBtnIcon:GetName(), nil)
    end
    if info.vip == 1 then
      self.MyWorkItem_Icon:Show()
      self.MyWorkItem_Icon:SetPoint("Left", "MyWorkSpaceItemName", "Left", namewidth + 10, -3)
    else
      self.MyWorkItem_Icon:Hide()
    end
    if not self.NextTitleItem then
      templateName = "GZS_TitleTemplate"
      parentName = "WorkSpaceLobbyBodyExhibitionGZS_Box"
      planeName = parentName .. "Plane"
      itemname = "NextTitleItem"
      self.NextTitleItem = UIFrameMgr:CreateFrameByTemplate("Frame", itemname, templateName, parentName)
      self.NextTitleItem:SetPoint("topleft", planeName, "topleft", 22, 190)
      self.NextTitleItem_Text = getglobal(itemname .. "Title")
    end
    self.NextTitleItem_Text:SetText(GetS(60080))
    self.MyWorkSpaceItem:Show()
    self.NextTitleItem:Show()
  else
    if self.MyWorkSpaceItem then
      self.MyWorkSpaceItem:Hide()
    end
    if self.NextTitleItem then
      self.NextTitleItem:Hide()
    end
  end
end

function WorkSpaceLobbyView:MapDownloadCountsAdapt(download_count)
  local download_num = download_count or 0
  local download_num_str = ""
  if lang_show_as_K() and 1000 < download_num then
    download_num_str = string.format("%0.1f", download_num / 1000) .. "K"
  elseif 100000000 < download_num then
    download_num_str = "9999\228\184\135+"
  elseif 10000 < download_num then
    download_num_str = string.format("%0.1f", download_num / 10000) .. GetS(3841)
  else
    download_num_str = tostring(download_num)
  end
  return download_num_str
end

function WorkSpaceLobbyView:RefreshBanner(filepath)
  if not gFunc_isFileExist(filepath) then
    return
  end
  self.widget.Banner:SetTexture(filepath)
end

function WorkSpaceLobbyView:HideSearchPanel()
  self.widget.SearchPanel:Hide()
end
