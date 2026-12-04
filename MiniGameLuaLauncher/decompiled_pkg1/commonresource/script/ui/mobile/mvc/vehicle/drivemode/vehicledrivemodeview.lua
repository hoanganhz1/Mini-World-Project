local VehicleDriveModeView = Class("VehicleDriveModeView", ClassList.UIBaseView)

function VehicleDriveModeView:Create(param)
  return ClassList.VehicleDriveModeView.new(param)
end

function VehicleDriveModeView:Init()
  self.Frame = getglobal("VehicleDriveModePCFrame")
  self.Btns = {}
  self.BtnsIcon = {}
  if GetClientInfo():isPC() then
    self.Frame = getglobal("VehicleDriveModePCFrame")
    for i = 1, MAX_PART_KEYS do
      local frame = getglobal("VehicleDriveModePCFrameK" .. i)
      local icon = getglobal("VehicleDriveModePCFrameK" .. i .. "Icon")
      local openicon = getglobal("VehicleDriveModePCFrameK" .. i .. "OpenIcon")
      local num = getglobal("VehicleDriveModePCFrameK" .. i .. "TextNum")
      local name = getglobal("VehicleDriveModePCFrameK" .. i .. "TextName")
      local process = getglobal("VehicleDriveModePCFrameK" .. i .. "Process")
      local bkg_process_circle = getglobal("VehicleDriveModePCFrameK" .. i .. "ProcessBkg")
      local bar_process_circle = getglobal("VehicleDriveModePCFrameK" .. i .. "ProcessBar")
      name:Show()
      num:SetPoint("center", frame:GetName(), "topright", -8, 6)
      name:SetText(self.define.KeyIdToName[i])
      table.insert(self.Btns, {
        Frame = frame,
        Icon = icon,
        OpenIcon = openicon,
        Num = num,
        Process = process,
        CircleBkg = bkg_process_circle,
        CircleBar = bar_process_circle
      })
      frame:setUpdateTime(0.5)
    end
  else
    self.Frame = getglobal("VehicleDriveModeMobileFrame")
    for i = 1, MAX_PART_KEYS do
      local frame = getglobal("VehicleDriveModeMobileFrameK" .. i)
      local icon = getglobal("VehicleDriveModeMobileFrameK" .. i .. "Icon")
      local openicon = getglobal("VehicleDriveModeMobileFrameK" .. i .. "OpenIcon")
      local num = getglobal("VehicleDriveModeMobileFrameK" .. i .. "TextNum")
      local name = getglobal("VehicleDriveModeMobileFrameK" .. i .. "TextName")
      local process = getglobal("VehicleDriveModeMobileFrameK" .. i .. "Process")
      local bkg_process_circle = getglobal("VehicleDriveModeMobileFrameK" .. i .. "ProcessBkg")
      local bar_process_circle = getglobal("VehicleDriveModeMobileFrameK" .. i .. "ProcessBar")
      bkg_process_circle:SetPoint("center", frame:GetName(), "center", -frame:GetWidth() * 0.17, -frame:GetHeight() * 0.17)
      if 19 == i then
        bar_process_circle:SetPoint("bottomright", bkg_process_circle:GetName(), "bottomright", -6, -6)
      end
      if i == MAX_PART_KEYS then
        bkg_process_circle:setUvType(4)
        bar_process_circle:setUvType(4)
        bkg_process_circle:SetPoint("center", frame:GetName(), "center", frame:GetWidth() * 0.17, frame:GetHeight() * 0.17)
      end
      name:SetText(self.define.KeyIdToName[i])
      table.insert(self.Btns, {
        Frame = frame,
        Icon = icon,
        OpenIcon = openicon,
        Num = num,
        Process = process,
        CircleBkg = bkg_process_circle,
        CircleBar = bar_process_circle
      })
      frame:setUpdateTime(0.5)
    end
    for i = 5, 12 do
      self.Btns[i].Frame:SetPoint("bottomleft", self.Frame:GetName(), "bottomleft", 350 + (i - 5) * 79, -20)
    end
  end
end

function VehicleDriveModeView:Refresh(modeldata)
  getglobal("PlayMainFrameDismountVehicle"):Hide()
  local BtnsShown = {}
  self.Frame:Show()
  local vehicle = CurMainPlayer:getDrivingVehicle()
  if vehicle == nil then
    return
  end
  for i = 1, #self.Btns do
    if modeldata[i] and 0 < #modeldata[i] then
      local Keydata = modeldata[i]
      self.Btns[i].Frame:Show()
      if 1 < #Keydata then
        local id = Keydata[1].PartId
        if id == BLOCK_VEHICLEENGINE or id == BLOCK_INFINITEENGINE or id == BLOCK_FRONT_LEFT_WHEEL or id == BLOCK_REAR_LEFT_WHEEL then
          self.Btns[i].Num:SetText("")
        else
          self.Btns[i].Num:SetText(tostring(#Keydata))
        end
      else
        self.Btns[i].Num:SetText("")
      end
      self:SetBtnIconTex(self.Btns[i].Icon, Keydata[1].Def.KeyIcon, Keydata[1].PartId)
      table.insert(BtnsShown, self.Btns[i].Frame)
      if vehicle:GetKeyBindPartState(Keydata[1].x, Keydata[1].y, Keydata[1].z) == true and Keydata[1].Def.KeyType == 1 then
        self.Btns[i].OpenIcon:Show()
      else
        self.Btns[i].OpenIcon:Hide()
      end
    else
      self.Btns[i].Frame:Hide()
    end
  end
  if #BtnsShown < 1 then
    return
  end
  if GetClientInfo():isPC() then
    local firstline_num = #BtnsShown
    if firstline_num > self.define.MAX_FIRST_LINE_NUM then
      firstline_num = self.define.MAX_FIRST_LINE_NUM
    end
    local fScale = UIFrameMgr:GetScreenScale()
    local iScreenWidth = GetScreenWidth() / fScale
    local interval = BtnsShown[1]:GetWidth()
    local width = interval * firstline_num
    local offset = (iScreenWidth - width) / 2
    for i = 1, firstline_num do
      BtnsShown[i]:SetPoint("bottomleft", self.Frame:GetName(), "bottomleft", offset + (i - 1) * interval, -15)
    end
    if #BtnsShown > self.define.MAX_FIRST_LINE_NUM then
      for i = self.define.MAX_FIRST_LINE_NUM + 1, #BtnsShown do
        if i <= 18 then
          BtnsShown[i]:SetPoint("bottom", BtnsShown[i - 14]:GetName(), "top", 0, -8)
        elseif i <= MAX_PART_KEYS then
          BtnsShown[i]:SetPoint("bottom", BtnsShown[i - 6]:GetName(), "top", 0, -8)
        end
      end
    end
  end
end

function VehicleDriveModeView:SetBtnIconTex(icon, name, id)
  local tBtnIcon = self.BtnsIcon[icon]
  if tBtnIcon and tBtnIcon.name == name and tBtnIcon.id == id then
    return
  end
  self.BtnsIcon[icon] = {name = name, id = id}
  if name and name ~= "" and name ~= "0" then
    local path = ""
    local ext_
    if GetClientInfo():isAndroid() then
      ext_ = ".ktx"
    elseif GetClientInfo():isApple() then
      ext_ = ".pvr"
    else
      ext_ = ".png"
    end
    local path_ = "ui/vehicle/" .. name .. ext_
    if gFunc_isFileExist then
      if gFunc_isFileExist(path_) then
        path = "ui/vehicle/" .. name .. ".png"
      else
        local path_png_ = "ui/vehicle/" .. name .. ".png"
        if gFunc_isFileExist(path_png_) then
          path = path_png_
        else
          SetItemIcon(icon, id)
          return
        end
      end
    else
      SetItemIcon(icon, id)
      return
    end
    icon:SetTexture(path)
  else
    SetItemIcon(icon, id)
  end
end

function VehicleDriveModeView:GetBtnByIndex(index)
  return self.Btns[index]
end

function VehicleDriveModeView:UpdateOverheatUI(keydata, overheatdata)
  local vehicle = CurMainPlayer:getDrivingVehicle()
  if not vehicle then
    return
  end
  for i = 1, #self.Btns do
    if self.Btns[i].Frame:IsShown() and keydata[i] and 0 < #keydata[i] and overheatdata[i] then
      local idx = overheatdata[i]
      local unit = keydata[i][idx]
      self.Btns[i].Process:SetValue(unit.Heatpercent)
      if GetClientInfo():isMobile() then
        self.Btns[i].CircleBar:SetProgressValue(unit.Heatpercent)
        if 0 < unit.Heatpercent then
          self.Btns[i].CircleBkg:Show()
        else
          self.Btns[i].CircleBkg:Hide()
        end
      end
      local keyDef = DefMgr:getPhysicsPartKeyDefByIndex(unit.PartId, unit.Index - 1) or nil
      if keyDef then
        self:SetBtnIconTex(self.Btns[i].Icon, keyDef.KeyIcon, unit.PartId)
      end
    end
  end
end

function VehicleDriveModeView:UpdateSTrusterSpeedUI(keydata, STrusterData)
  local vehicle = CurMainPlayer:getDrivingVehicle()
  if not vehicle then
    return
  end
  for i = 1, #self.Btns do
    if self.Btns[i].Frame:IsShown() and keydata[i] and 0 < #keydata[i] and STrusterData[i] then
      local idx = STrusterData[i]
      local unit = keydata[i][idx]
      self.Btns[i].Process:SetValue(unit.PowerPercent)
      if GetClientInfo():isMobile() then
        self.Btns[i].CircleBar:SetProgressValue(unit.PowerPercent)
        if 0 < unit.PowerPercent then
          self.Btns[i].CircleBkg:Show()
        else
          self.Btns[i].CircleBkg:Hide()
        end
      end
      local keyDef = DefMgr:getPhysicsPartKeyDefByIndex(unit.PartId, unit.Index - 1) or nil
      if keyDef then
        self:SetBtnIconTex(self.Btns[i].Icon, keyDef.KeyIcon, unit.PartId)
      end
    end
  end
end
