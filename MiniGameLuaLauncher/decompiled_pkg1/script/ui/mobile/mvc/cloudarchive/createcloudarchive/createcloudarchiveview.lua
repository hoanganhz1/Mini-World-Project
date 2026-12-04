local CreateCloudArchiveView = Class("CreateCloudArchiveView", ClassList.UIBaseView)

function CreateCloudArchiveView:Create(param)
  return ClassList.CreateCloudArchiveView.new(param)
end

function CreateCloudArchiveView:Init()
  local BoxSlider = self:GetChild("Box")
  BoxSlider:setEnableState(true)
  BoxSlider:setSlidingY(true)
  BoxSlider:setCurOffsetX(0)
  self.descMaxChar = 30
  local BoxLeftTranslateName = self:GetChild("BoxLeftTranslateName")
  local BoxLeftTranslateDesc = self:GetChild("BoxLeftTranslateDesc")
  self.widget = {}
  self.widget.box = self:GetChild("Box")
  self.widget.descLine = self:GetChild("BoxLeftDescLine")
  self.widget.name = self:GetChild("BoxLeftNameEdit")
  self.widget.desc = self:GetChild("BoxLeftDescBoxDescEdit")
  self.widget.descslider = self:GetChild("BoxLeftDescBox")
  self.widget.descplane = self:GetChild("BoxLeftDescBoxPlane")
  self.widget.descTitle = self:GetChild("BoxLeftDescTitle")
  self.widget.richtext = self:GetChild("BoxLeftDescBoxContent")
  BoxLeftTranslateName:Hide()
  BoxLeftTranslateDesc:Hide()
  self:InitTickBtn()
end

function CreateCloudArchiveView:WidgetMove()
  local BoxLeft = self:GetChild("BoxLeft")
  local Playable = self:GetChild("Playable", BoxLeft)
  Playable:MoveUp(50)
  local Destroy = self:GetChild("Destroy", BoxLeft)
  Destroy:MoveUp(50)
  local Password = self:GetChild("Password", BoxLeft)
  Password:MoveUp(50)
  local nodeTable = {}
  
  local function getNode(father, name)
    local childNode = self:GetChild(name, father)
    table.insert(nodeTable, childNode)
  end
  
  getNode(BoxLeft, "Playable")
  getNode(BoxLeft, "Destroy")
  getNode(BoxLeft, "Password")
  for index, node in ipairs(nodeTable) do
    node:MoveUp(50)
    node:SetPoint("topleft", self.introduceTab:GetName(), "topleft", xPos, 399)
  end
end

function CreateCloudArchiveView:InitTickBtn()
  self.BoxLeftPasswordEdit = self:GetChild("BoxLeftPasswordEdit")
  local name = self:GetChild("BottomAgreementName")
  name:SetText(GetS(25756), 61, 69, 70)
  for i = 1, #self.define.PlayableTickBtnCfg do
    local name = self:GetChild("BoxLeftPlayableTickBtn" .. i .. "Name")
    name:SetText(self.define.PlayableTickBtnCfg[i].txtName)
  end
  for i = 1, #self.define.DestroyTickBtnCfg do
    local name = self:GetChild("BoxLeftDestroyTickBtn" .. i .. "Name")
    name:SetText(self.define.DestroyTickBtnCfg[i].txtName)
  end
  local passwordTickName = self:GetChild("BoxLeftPasswordTickBtnName")
  passwordTickName:SetText(GetS(3077))
end

function CreateCloudArchiveView:UpdatePlayersTickBtn(index, num)
  local btnName = string.format("BoxLeftPlayersAmountBtn%dName", index)
  local nameText = self:GetChild(btnName)
  if nameText then
    nameText:SetText(tostring(num))
  end
end

function CreateCloudArchiveView:UpdateBottomTickBtn(tickState)
  local tick = self:GetChild("BottomAgreementTick")
  if tickState then
    tick:Show()
  else
    tick:Hide()
  end
end

function CreateCloudArchiveView:UpdatePlayableTickBtn(index, tickState)
  local tick = self:GetChild("BoxLeftPlayableTickBtn" .. index .. "Tick")
  if tickState then
    tick:Show()
  else
    tick:Hide()
  end
end

function CreateCloudArchiveView:UpdateDestroyTickBtn(index)
  local tick1 = self:GetChild("BoxLeftDestroyTickBtn1Tick")
  local tick2 = self:GetChild("BoxLeftDestroyTickBtn2Tick")
  if index == 1 then
    tick1:Show()
    tick2:Hide()
  else
    tick1:Hide()
    tick2:Show()
  end
end

function CreateCloudArchiveView:UpdateMaxPlayersTickBtn(index)
  for i = 1, 4 do
    local name = string.format("BoxLeftPlayersAmountBtn%dTick", i)
    local tick = self:GetChild(name)
    if i == index then
      tick:Show()
    else
      tick:Hide()
    end
  end
end

function CreateCloudArchiveView:UpdatePasswordTickBtn(tickState)
  local tick = self:GetChild("BoxLeftPasswordTickBtnTick")
  local editFramebkg = self:GetChild("BoxLeftPasswordNameEditBkg")
  local editFrame = self:GetChild("BoxLeftPasswordEdit")
  local passwordCoderBtn = self:GetChild("BoxLeftPassWordCoderBtn")
  if tickState then
    tick:Show()
    editFrame:Show()
    editFramebkg:Show()
  else
    tick:Hide()
    editFrame:Hide()
    editFramebkg:Hide()
    passwordCoderBtn:Hide()
  end
end

function CreateCloudArchiveView:ChangeCoderEditMethod()
  local editBox = self:GetChild("BoxLeftPasswordEdit")
  local coderBtn = self:GetChild("BoxLeftPassWordCoderBtn")
  if editBox.ChangeCoderEditMethod then
    editBox:ChangeCoderEditMethod()
  end
  if editBox and coderBtn and editBox.IsCoderEditMethod then
    if editBox:IsCoderEditMethod() then
      getglobal(coderBtn:GetName() .. "ShowIcon"):Hide()
      getglobal(coderBtn:GetName() .. "HideIcon"):Show()
    else
      getglobal(coderBtn:GetName() .. "ShowIcon"):Show()
      getglobal(coderBtn:GetName() .. "HideIcon"):Hide()
    end
  end
end

function CreateCloudArchiveView:SetMapName(name)
  local NameEdit = self:GetChild("BoxLeftNameEdit")
  NameEdit:SetText(name or "")
end

function CreateCloudArchiveView:GetMapName(name)
  local NameEdit = self:GetChild("BoxLeftNameEdit")
  return NameEdit:GetText()
end

function CreateCloudArchiveView:SetDescCharMax(max)
  self.descMaxChar = max
end

function CreateCloudArchiveView:SetMapDescription(desc)
  local text_final, length = GetInst("ShareArchiveInterface"):GetStringLength(desc, self.descMaxChar)
  self:SetDescText(text_final)
  self:ReFreshDescInputText(tostring(length) .. "/" .. tostring(self.descMaxChar))
end

function CreateCloudArchiveView:GetMapDescription()
  local DescEdit = self:GetChild("BoxLeftDescBoxDescEdit")
  return DescEdit:GetText()
end

function CreateCloudArchiveView:SetTitle(titleName)
  local TitleFrameTitle = self:GetChild("TitleFrameTitle")
  TitleFrameTitle:SetText(titleName)
end

function CreateCloudArchiveView:SetOKBtnText(titleName)
  local BottomOKBtn = self:GetChild("BottomOKBtn")
  BottomOKBtn:SetText(titleName)
end

function CreateCloudArchiveView:SetAgreementShow(isShow)
  local BottomAgreement = self:GetChild("BottomAgreement")
  if isShow then
    BottomAgreement:Show()
  else
    BottomAgreement:Hide()
  end
end

function CreateCloudArchiveView:GetPassWord()
  return self.BoxLeftPasswordEdit:GetPassWord()
end

function CreateCloudArchiveView:SetPassWord(pass)
  self.BoxLeftPasswordEdit:SetPassword(pass)
end

function CreateCloudArchiveView:ClearPassWord()
end

function CreateCloudArchiveView:Refresh(worldid, name, desc, open, maxchar)
  self.widget.name:SetText(name)
  local text_final, length = GetInst("ShareArchiveInterface"):GetStringLength(desc, maxchar)
  self:SetDescText(text_final)
  self:ReFreshDescInputText(tostring(length) .. "/" .. tostring(maxchar))
  if ShowTranslateBtn("mapshare_name", worldid) then
    ShowTranslateTextState("mapshare_name", worldid)
  end
  if ShowTranslateBtn("mapshare_desc", worldid) then
    ShowTranslateTextState("mapshare_desc", worldid)
  end
end

function CreateCloudArchiveView:UpdateTranslateBtn(worldid)
  if ShowTranslateBtn("mapshare_name", worldid) then
    ShowTranslateTextState("mapshare_name", worldid)
  end
  if ShowTranslateBtn("mapshare_desc", worldid) then
    ShowTranslateTextState("mapshare_desc", worldid)
  end
end

function CreateCloudArchiveView:SetDescText(text)
  self.widget.desc:SetText(text)
  self.widget.richtext:SetText(text)
  local lines = self.widget.richtext:GetTextLines()
  if 3 < lines then
    self.widget.descslider:setDealMsg(true)
  else
    self.widget.descslider:setDealMsg(false)
    lines = 3
  end
  local height = lines * 28
  self.widget.descplane:SetSize(600, height)
  if "" == text then
    self.widget.richtext:Show()
    self.widget.richtext:SetText(GetS(25758), 185, 185, 185)
  else
    self.widget.richtext:Hide()
  end
end

function CreateCloudArchiveView:InitNameEditMaxChar(nameMax)
  self.widget.name:setMaxChar(nameMax * 3)
end

function CreateCloudArchiveView:InitDescEditMaxChar(DescMax)
  self.widget.desc:setMaxChar(DescMax * 3)
end

function CreateCloudArchiveView:ReFreshDescInputText(text)
  self.widget.descLine:SetText(text)
end

function CreateCloudArchiveView:EnableSliderFrame()
  self.widget.box:setDealMsg(true)
end

function CreateCloudArchiveView:DisableSliderFrame()
  self.widget.box:setDealMsg(false)
end

function CreateCloudArchiveView:OnFocusDescEdit()
  self.widget.richtext:Hide()
end
