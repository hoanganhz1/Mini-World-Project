local CloudServerCreateRoomView = Class("CloudServerCreateRoomView", ClassList.UIBaseView)

function CloudServerCreateRoomView:Create(param)
  return ClassList.CloudServerCreateRoomView.new(param)
end

function CloudServerCreateRoomView:Init()
  self.typeframe = getglobal("CloudServerCreateRoomMainTab")
  self.mapframe = getglobal("CloudServerCreateRoomMap")
  self.setframe = getglobal("CloudServerCreateRoomSet")
  getglobal("CreateRoomSetFriendAllowName"):SetText(GetS(9538))
  getglobal("CreateRoomSetWhiteListAllowName"):SetText(GetS(9539))
  self.friendallow = getglobal("CreateRoomSetFriendAllow")
  self.whitelistallow = getglobal("CreateRoomSetWhiteListAllow")
  self.roomName = getglobal("CloudServerCreateRoomSetNameEdit")
  self.roomDesc = getglobal("CloudServerCreateRoomSetDescEdit")
  self.roomPassword = getglobal("CloudServerCreateRoomSetPasswordEdit")
  self.titleName = getglobal("CloudServerCreateRoomInfoTitleName")
end

function CloudServerCreateRoomView:InitView()
  self.roomPassword:SetText("")
  local list = getglobal("CloudServerCreateRoomMapBox")
  local listWidth = list:GetRealWidth2()
  local listHeight = list:GetRealHeight2()
  list:initData(listWidth, listHeight, 5, 1)
end

function CloudServerCreateRoomView:SetTitleName(name)
  self.titleName:SetText(name)
end

function CloudServerCreateRoomView:GetRoomNameText()
  return self.roomName:GetText()
end

function CloudServerCreateRoomView:GetRoomDescText()
  return self.roomDesc:GetText()
end

function CloudServerCreateRoomView:UpdateMainTabBtn(index)
  local y = 0
  self.SliderListItems = self.SliderListItems or {}
  if next(self.SliderListItems) == nil then
    for idx, _ in ipairs(self.define.Infos) do
      local item = self.SliderListItems[idx]
      if not item then
        item = self:CreateNewSliderListItems(idx)
        if item then
          self.SliderListItems[idx] = item
        end
      end
      if item then
        item:SetClientID(idx)
        item:SetPoint("CloudServerCreateRoomMainTabBtn", "CloudServerCreateRoomMainTabBoxPlane", "topleft", 0, y)
        y = y + 72
      end
    end
  end
  for i, v in ipairs(self.define.Infos) do
    local btnname = "CloudServerCreateRoomMainTabBtn" .. i
    if not HasUIFrame(btnname) then
      break
    end
    local btn = getglobal(btnname)
    local fontobj = getglobal(btnname .. "Font")
    local icon = getglobal(btnname .. "Icon")
    btn:Disable(true)
    local checked = getglobal(btnname .. "Checked")
    local normal = getglobal(btnname .. "Normal")
    if index == i then
      normal:Hide()
      checked:Show()
      GetInst("MapKindMgr"):ShowKind(self.define.Infos[i].id, 3, 3, nil, fontobj, icon, nil)
    else
      normal:Show()
      checked:Hide()
      GetInst("MapKindMgr"):ShowKind(self.define.Infos[i].id, 3, 3, nil, fontobj, nil, icon)
    end
  end
end

function CloudServerCreateRoomView:CreateNewSliderListItems(index)
  local templateName = "CloudServerCreateRoomMainTabTemplate"
  local parentName = "CloudServerCreateRoomMainTabBoxPlane"
  local itemname = "CloudServerCreateRoomMainTabBtn" .. index
  local item = UIFrameMgr:CreateFrameByTemplate("Button", itemname, templateName, parentName)
  return item
end

function CloudServerCreateRoomView:UpdateMapSet(index, worldInfo)
  if not worldInfo then
    getglobal("RoomFrameNoMapTips"):Show()
    GetInst("UIManager"):Close("CloudServerCreateRoom")
    return
  end
  local myArchiveNum = GetInst("UIManager"):GetCtrl("CloudServerCreateRoom"):GetCellCount()
  self.roomName:SetText("")
  self.roomDesc:SetText("")
  local list = getglobal("CloudServerCreateRoomMapBox")
  if list then
    for i = 1, myArchiveNum do
      local BoxBtn = list:cellAtIndex(i - 1)
      if BoxBtn then
        local normal = self:GetChild("Normal", BoxBtn)
        local checked = self:GetChild("Checked", BoxBtn)
        if i == index then
          normal:Hide()
          checked:Show()
        else
          normal:Show()
          checked:Hide()
        end
      end
    end
  end
  return self.roomName:GetText(), self.roomDesc:GetText()
end

function CloudServerCreateRoomView:UpdateAllowSet(flag, state)
  local tick
  if flag == "AllowFriends" then
    tick = self:GetChild("Tick", self.friendallow)
  elseif flag == "AllowWhiteList" then
    tick = self:GetChild("Tick", self.whitelistallow)
  end
  if tick then
    if state then
      tick:Show()
    else
      tick:Hide()
    end
  end
end

function CloudServerCreateRoomView:UpdateOneMap(index, mapbtn, worldInfo)
  if worldInfo then
    mapbtn:Show()
    local normal = self:GetChild("Normal", mapbtn)
    local checked = self:GetChild("Checked", mapbtn)
    local pic = self:GetChild("Pic", mapbtn)
    local name = self:GetChild("NameFont", mapbtn)
    local login = self:GetChild("LoginFont", mapbtn)
    normal:Show()
    checked:Hide()
    name:SetText(worldInfo.worldname)
    local curTime = os.time()
    if curTime - worldInfo.logintime >= 86400 then
      login:SetText(GetS(512))
    else
      login:SetText(GetS(511) .. "\239\188\154" .. os.date("%X", worldInfo.logintime))
    end
    local huires = Snapshot:getSnapshotTexture(worldInfo.worldid)
    pic:SetTextureHuires(huires)
    local mapid = worldInfo.worldid
    if worldInfo.fromowid and worldInfo.fromowid ~= 0 then
      mapid = worldInfo.fromowid
    end
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(mapid)
    if mapIsBreakLaw == 1 or mapIsBreakLaw == 2 then
      pic:SetTexture("ui/snap_jubao.png")
    end
  end
end

function CloudServerCreateRoomMapBox_tableCellAtIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("CloudServerCreateRoom"):UpdateCellInfo(tableview, idx)
end

function CloudServerCreateRoomMapBox_numberOfCellsInTableView(tableview)
  return GetInst("UIManager"):GetCtrl("CloudServerCreateRoom"):GetCellCount()
end

function CloudServerCreateRoomMapBox_tableCellSizeForIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("CloudServerCreateRoom"):GetCellSize()
end

function CloudServerCreateRoomMapBox_tableCellWillRecycle(tableview, cell)
  return GetInst("UIManager"):GetCtrl("CloudServerCreateRoom"):RecycleCell(cell)
end
