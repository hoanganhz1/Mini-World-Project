local WorkSpaceSearchLobbyView = Class("WorkSpaceSearchLobbyView", ClassList.UIBaseView)

function WorkSpaceSearchLobbyView:Create(param)
  return ClassList.WorkSpaceSearchLobbyView.new(param)
end

local function getName(subfix)
  local prefix = "WorkSpaceSearchLobby"
  return prefix .. subfix
end

function WorkSpaceSearchLobbyView:Init()
  self.widget = {}
  self.widget.SearchEdit = getglobal(getName("InputEdit"))
  self.widget.ActiveSliderListItems = {}
  self.widget.AllSliderListItems = {}
  self.widget.GZS_Box = getglobal(getName("BodyExhibitionGZS_Box"))
  self.widget.GZS_BoxBkg = getglobal(getName("BodyExhibitionGZS_BoxBkg"))
  self.widget.GZS_BoxPlane = getglobal(getName("BodyExhibitionGZS_BoxPlane"))
  self.widget.EmptyFrame = getglobal(getName("BodyExhibitionGZS_BoxEmptyFrame"))
  self.widget.CloseBtn = getglobal(getName("CloseBtn"))
  self.widget.BodyFrame = getglobal(getName("Body"))
  self.widget.Mask = getglobal(getName("Mask"))
  self.widget.BodyBkg = getglobal(getName("BodyBkg"))
  self.widget.BodyBkg2 = getglobal(getName("BodyBkg2"))
  self.widget.SearchInput = getglobal(getName("Input"))
  self.widget.ClearBtn = getglobal((getName("InputClearBtn")))
end

function WorkSpaceSearchLobbyView:Refresh(viewType)
  local viewType = viewType or 2
  if viewType == 2 then
    self.widget.Mask:Hide()
    self.widget.BodyBkg:Hide()
    self.widget.BodyBkg2:Hide()
    self.widget.CloseBtn:Hide()
    self.widget.BodyFrame:SetPoint("topleft", "PlayerExhibitionCenterBkgWhite", "topleft", 0, 0)
    self.widget.BodyBkg:SetSize(1094, 663)
    self.widget.BodyBkg2:SetSize(1094, 663)
    self.widget.GZS_Box:SetSize(1072, 516)
    self.widget.GZS_BoxBkg:SetSize(1072, 516)
    self.widget.BodyFrame:SetSize(1104, 659)
    self.widget.SearchInput:SetPoint("topleft", "PlayerExhibitionCenterBkgWhite", "topleft", 0, 35)
  else
    self.widget.Mask:Show()
    self.widget.BodyBkg:Show()
    self.widget.BodyBkg2:Show()
    self.widget.CloseBtn:Show()
    self.widget.BodyFrame:SetPoint("topleft", "PlayerExhibitionCenterBkgWhite", "topleft", -60, 10)
    self.widget.BodyBkg:SetSize(1094, 653)
    self.widget.BodyBkg2:SetSize(1094, 653)
    self.widget.GZS_Box:SetSize(1070, 653)
    self.widget.GZS_BoxBkg:SetSize(1070, 653)
    self.widget.BodyFrame:SetSize(1104, 649)
    self.widget.SearchInput:SetPoint("topleft", "PlayerExhibitionCenterBkgWhite", "topleft", -66, 32)
  end
end

function WorkSpaceSearchLobbyView:UpdateSliderListItems(datas)
  if 0 < #datas then
    self.widget.GZS_BoxPlane:Show()
    self.widget.EmptyFrame:Hide()
  else
    self.widget.GZS_BoxPlane:Hide()
    self.widget.EmptyFrame:Show()
    return
  end
  for k, v in pairs(datas) do
    local item = self:GetSliderListItem(k)
    self:SetItemPosition(item, k)
    self.widget.ActiveSliderListItems[k] = item
    item:Show()
    self:UpdateWorkSpaceItem(item:GetName(), v)
  end
  local parentName = "WorkSpaceSearchLobbyBodyExhibitionGZS_Box"
  local planeName = parentName .. "Plane"
  local offsetX, offsetY = 13, 15
  local itemWidth, itemHeight = 512, 130
  local ActiveItemNums = #self.widget.ActiveSliderListItems
  local y = math.ceil(ActiveItemNums / 2) * (itemHeight + offsetY) + 30
  y = 516 < y and y or 516
  local originX = getglobal(planeName):GetWidth()
  getglobal(parentName):setSlidingPlaneSize(originX, y)
  getglobal(parentName):ReSetSliderBarSize()
end

function WorkSpaceSearchLobbyView:GetSliderListItem(Index)
  local parentName = "WorkSpaceSearchLobbyBodyExhibitionGZS_Box"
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

function WorkSpaceSearchLobbyView:UpdateWorkSpaceItem(frame_name, info)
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

function WorkSpaceSearchLobbyView:CreateNewSliderListItems(startIndex, endIndex)
  local templateName = "GZS_WorkSpaceInfoTemplate"
  local parentName = "WorkSpaceSearchLobbyBodyExhibitionGZS_Box"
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

function WorkSpaceSearchLobbyView:SetItemPosition(item, index)
  local node = "WorkSpaceSearchLobbyBodyExhibitionGZS_BoxPlane"
  local offsetX, offsetY = 13, 15
  local itemWidth, itemHeight = 512, 130
  local x, y = 0, 0
  x = math.floor((index - 1) % 2) * (itemWidth + offsetX) + 17
  y = math.floor((index - 1) / 2) * (itemHeight + offsetY) + 16
  item:SetPoint("topleft", node, "topleft", x, y)
end

function WorkSpaceSearchLobbyView:MapDownloadCountsAdapt(download_count)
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

function WorkSpaceSearchLobbyView:SetSearchEditText(str)
  self.widget.SearchEdit:SetText(str)
end

function WorkSpaceSearchLobbyView:ClearInputEdit()
  self.widget.SearchEdit:SetText("")
end

function WorkSpaceSearchLobbyView:GetInputStr()
  return self.widget.SearchEdit:GetText()
end

function WorkSpaceSearchLobbyView:OnTextChangedShowInputClearBtn()
  local str = self:GetInputStr()
  if str ~= "" then
    self.widget.ClearBtn:Show()
  else
    self.widget.ClearBtn:Hide()
  end
end

function WorkSpaceSearchLobbyView:HideAllSliderListItems()
  for k, v in ipairs(self.widget.ActiveSliderListItems) do
    v:Hide()
  end
  self.widget.ActiveSliderListItems = {}
  local originX = self.widget.GZS_Box:GetWidth()
  self.widget.GZS_Box:setSlidingPlaneSize(originX, 425)
  self.widget.GZS_Box:resetOffsetPos()
end
