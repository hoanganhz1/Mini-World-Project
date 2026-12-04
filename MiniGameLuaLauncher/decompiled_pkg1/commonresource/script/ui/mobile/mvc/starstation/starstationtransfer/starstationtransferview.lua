local StarStationTransferView = Class("StarStationTransferView", ClassList.UIBaseView)

function StarStationTransferView:Create(param)
  return ClassList.StarStationTransferView.new(param)
end

function StarStationTransferView:Init(param)
  local head = self:GetChild("Head")
  self.title = self:GetChild("Title", head)
  local destinationSelectBox = self:GetChild("Box")
  local destinationSelectBoxData = self:GetChild("Data", destinationSelectBox)
  self.destinationSelectBoxDataPos = self:GetChild("Pos", destinationSelectBoxData)
  self.costNum = self:GetChild("CostNum", destinationSelectBoxData)
  self.Bkg = self:GetChild("Bkg")
  self.SwitchStarBtn = self:GetChild("SwitchStarBtn")
  self.ConfirmBtn = self:GetChild("ConfirmBtn")
end

function StarStationTransferView:Refresh()
end

function StarStationTransferView:InitEntry()
  self.title:SetText(self.define.SrcStarStationName)
  for i = 1, #self.define.DestStarStationList do
    local tabBtn = UIFrameMgr:CreateFrameByTemplate("Button", "DestStarStationSelectBtnItem" .. i, "DestStarStationSelectBtnTemplate", "StarStationTransfer")
    if tabBtn then
      tabBtn:SetClientID(i)
    end
  end
end

function StarStationTransferView:UpdateDestStarStationSelectBtnInfo(idx, costStar)
  if self.define.oldSelectIndex ~= nil and self.define.oldSelectIndex ~= idx then
    getglobal("StarStationTransferBoxD" .. self.define.oldSelectIndex .. "Checked"):Hide()
  end
  local starStationInfo = self.define.DestStarStationList[idx]
  if starStationInfo.consolePos then
    local strPos = "(" .. starStationInfo.consolePos.x .. "," .. starStationInfo.consolePos.z .. ")"
    self.destinationSelectBoxDataPos:SetText(GetS(80015, strPos, starStationInfo.consolePos.y))
  else
    self.destinationSelectBoxDataPos:SetText(GetS(80015, "\230\156\170\231\159\165", "\230\156\170\231\159\165"))
  end
  self.costNum:SetText(tostring(costStar or 0))
  local checked = getglobal("StarStationTransferBoxD" .. idx .. "Checked")
  checked:Show()
  self.define.oldSelectIndex = idx
end

function StarStationTransferView:LayoutDestStarStationSelectBtnInfo(boxUI, selectIndex)
  local btnNum = #self.define.DestStarStationList
  Log("LayoutTabBtns: boxUI = " .. boxUI .. ", btnNum = " .. btnNum .. ",selectIndex=" .. selectIndex)
  local planeUI = boxUI .. "Plane"
  local plane = getglobal(planeUI)
  local y = 10
  local boxInfoUI = boxUI .. "Data"
  local boxInfo = getglobal(boxInfoUI)
  for i = 1, selectIndex do
    local btnUI = boxUI .. "D" .. i
    local titleUI = btnUI .. "Title"
    if not HasUIFrame(btnUI) then
      break
    end
    local btn = getglobal(btnUI)
    local index = btn:GetClientID() or 1
    if i <= btnNum then
      btn:Show()
      getglobal(titleUI):SetText(self.define.DestStarStationList[index].starStationName)
      btn:SetPoint("top", planeUI, "top", 0, y)
      y = y + btn:GetHeight() + 10
    else
      btn:Hide()
    end
  end
  boxInfo:SetPoint("top", "StarStationTransferBoxPlane", "top", 0, selectIndex * 71)
  boxInfo:Show()
  y = y + 100
  for i = selectIndex + 1, 150 do
    local btnUI = boxUI .. "D" .. i
    local titleUI = btnUI .. "Title"
    if not HasUIFrame(btnUI) then
      break
    end
    local btn = getglobal(btnUI)
    local index = btn:GetClientID() or 1
    if btnNum >= i then
      btn:Show()
      getglobal(titleUI):SetText(self.define.DestStarStationList[index].starStationName)
      btn:SetPoint("top", planeUI, "top", 0, y)
      y = y + btn:GetHeight() + 10
    else
      btn:Hide()
    end
  end
  local iPlaneHeight = y
  iPlaneHeight = 398 < iPlaneHeight and iPlaneHeight or 398
  getglobal(planeUI):SetHeight(iPlaneHeight)
  getglobal("StarStationTransferBoxPlane"):SetPoint("top", "StarStationTransferBox", "top", 0, 0)
end

function StarStationTransferView:LayoutSanJiaoMen()
  if self.define.isOpenBySanJiaoMen then
    self.SwitchStarBtn:Hide()
    self.ConfirmBtn:SetPoint("bottom", self.Bkg:GetName(), "bottom", 0, -12)
  else
    self.SwitchStarBtn:Show()
    self.ConfirmBtn:SetPoint("bottomright", self.Bkg:GetName(), "bottomright", -23, -12)
    self.SwitchStarBtn:SetPoint("bottomleft", self.Bkg:GetName(), "bottomleft", 26, -12)
  end
end

function StarStationTransferView:UpdateBtnStatus(isRequestFinish)
  isRequestFinish = isRequestFinish or false
  if self.define.isOpenBySanJiaoMen then
    self.SwitchStarBtn:Hide()
    self.ConfirmBtn:SetPoint("bottom", self.Bkg:GetName(), "bottom", 0, -12)
    self.ConfirmBtn:Enable(isRequestFinish)
  else
    self.SwitchStarBtn:Show()
    self.SwitchStarBtn:Enable(isRequestFinish)
    self.ConfirmBtn:Enable(isRequestFinish)
    self.ConfirmBtn:SetPoint("bottomright", self.Bkg:GetName(), "bottomright", -23, -12)
    self.SwitchStarBtn:SetPoint("bottomleft", self.Bkg:GetName(), "bottomleft", 26, -12)
  end
end
