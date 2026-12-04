local CreateCloudArchiveV2View = Class("CreateCloudArchiveV2View", ClassList.UIBaseView)

function CreateCloudArchiveV2View:Create(param)
  return ClassList.CreateCloudArchiveV2View.new(param)
end

function CreateCloudArchiveV2View:Init()
  self.descMaxChar = 30
end

local function string_insert(str, index, insertStr)
  local first = string.sub(str, 1, index - 1)
  local second = string.sub(str, index, -1)
  local newStr = string.format("%s%s%s", first, insertStr, second)
  return newStr
end

local function MakePolicyData()
  local policyText = GenerateUBBStr(GetS(25756))
  DebugCloudArchiveLog(policyText)
  local idx1 = string.find(policyText, "color")
  local newPolicyText = string_insert(policyText, idx1 - 1, "<a href='1'>")
  DebugCloudArchiveLog(newPolicyText)
  local idx2 = string.find(newPolicyText, "/color]")
  newPolicyText = string_insert(newPolicyText, idx2 + 7, "</a>")
  DebugCloudArchiveLog(newPolicyText)
  local idx3 = string.find(newPolicyText, "color", idx2 + 7)
  if idx3 then
    newPolicyText = string_insert(newPolicyText, idx3 - 1, "<a href='2'>")
  end
  DebugCloudArchiveLog(newPolicyText)
  local idx4 = string.find(newPolicyText, "/color]", idx2 + 7)
  if idx4 then
    newPolicyText = string_insert(newPolicyText, idx4 + 7, "</a>")
  end
  DebugCloudArchiveLog(newPolicyText)
  return newPolicyText
end

function CreateCloudArchiveV2View:Start()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self:TipsButtonAutoFit()
  self.widgets.rlb_Agreement:setText(MakePolicyData())
end

function CreateCloudArchiveV2View:TipsButtonAutoFit()
  local titleFrame = self.root:getChild("titleFrame")
  local title = titleFrame:getChild("title")
  local lblTitle = title:getChild("title")
  local w = lblTitle:getWidth()
  self.widgets.btn_Tips:setX(w + 100)
  self.widgets.btn_Tips:addRelation(lblTitle, Left_Right_RelationType)
  self.widgets.edit_desc:setPlaceHolder(GetS(25758))
end

function CreateCloudArchiveV2View:WidgetMove()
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

function CreateCloudArchiveV2View:InitTickBtn()
end

function CreateCloudArchiveV2View:SetMaxPlayerItemNum(num)
  self.widgets.list_BoxLeftPlayersAmountBtn:setNumItems(num)
end

function CreateCloudArchiveV2View:SetPlayAbleItemNum(num)
  self.widgets.list_BoxLeftPlayableTick:setNumItems(num)
end

function CreateCloudArchiveV2View:SetDestroyAbleItemNum(num)
  self.widgets.list_BoxLeftDestroyTick:setNumItems(num)
end

function CreateCloudArchiveV2View:UpdatePlayAbleItem(index, item, cellData)
  local nameText = item:getChild("title")
  DebugCloudArchiveLog("UpdatePlayAbleItem", index, cellData)
  if nameText then
    nameText:setText(tostring(cellData))
  end
end

function CreateCloudArchiveV2View:UpdateDestroyAbleItem(index, item, cellData)
  local nameText = item:getChild("title")
  DebugCloudArchiveLog("UpdateDestroyAbleItem", index, cellData)
  if nameText then
    nameText:setText(tostring(cellData))
  end
end

function CreateCloudArchiveV2View:UpdatePlayersTickBtn(index, item, num)
  local btnAmount = item
  local nameText = btnAmount:getChild("title")
  DebugCloudArchiveLog("UpdatePlayersTickBtn", index, num)
  if nameText then
    nameText:setText(tostring(num))
  end
end

function CreateCloudArchiveV2View:UpdateBottomTickBtn(tickState)
  local tick = self.widgets.btn_AgreementTick
  if tickState then
    tick:setSelected(true)
  else
    tick:setSelected(false)
  end
end

function CreateCloudArchiveV2View:UpdatePlayableTickBtn(index, tickState)
  local tick = self.widgets.list_BoxLeftPlayableTick:getChildAt(index - 1)
  if tickState then
    tick:setSelected(true)
  else
    tick:setSelected(false)
  end
end

function CreateCloudArchiveV2View:UpdateDestroyTickBtn(index)
  DebugCloudArchiveLog("CreateCloudArchiveV2View:UpdateDestroyTickBtn", index)
  local tick1 = self.widgets.list_BoxLeftDestroyTick:getChildAt(0)
  local tick2 = self.widgets.list_BoxLeftDestroyTick:getChildAt(1)
  if index == 1 then
    tick2:setSelected(false)
    tick1:setSelected(true)
  else
    tick1:setSelected(false)
    tick2:setSelected(true)
  end
end

function CreateCloudArchiveV2View:UpdateMaxPlayersTickBtn(index)
  for i = 1, 4 do
    DebugCloudArchiveLog("CreateCloudArchiveV2View:UpdateMaxPlayersTickBtn", i, index)
    local tick = self.widgets.list_BoxLeftPlayersAmountBtn:getChildAt(i - 1)
    if i == index then
      tick:setSelected(true)
    else
      tick:setSelected(false)
    end
  end
end

function CreateCloudArchiveV2View:UpdatePasswordTickBtn(tickState)
  self.openPassword = self.widgets.content:getController("openPassword")
  self.openPassword:setSelectedIndex(tickState and 1 or 0)
end

function CreateCloudArchiveV2View:ChangeCoderEditMethod(isCoder)
  self.widgets.edit_passwordInput:setPassword(isCoder)
end

function CreateCloudArchiveV2View:SetMapName(name)
  self.widgets.name:setText(name or "")
end

function CreateCloudArchiveV2View:GetMapName(name)
  return self.widgets.name:getText()
end

function CreateCloudArchiveV2View:SetDescCharMax(max)
  self.descMaxChar = max
end

function CreateCloudArchiveV2View:SetMapDescription(desc)
  local text_final, length = GetInst("ShareArchiveInterface"):GetStringLength(desc, self.descMaxChar)
  self:SetDescText(text_final)
  self:ReFreshDescInputText(tostring(length) .. "/" .. tostring(self.descMaxChar))
end

function CreateCloudArchiveV2View:GetMapDescription()
  return self:GetDescText()
end

function CreateCloudArchiveV2View:SetTitle(titleName)
  self.widgets.lbl_title:setText(titleName)
end

function CreateCloudArchiveV2View:SetOKBtnText(titleName)
  self.widgets.lbl_OKBtn:setText(titleName)
end

function CreateCloudArchiveV2View:SetAgreementShow(isShow)
  if isShow then
    self.widgets.btn_AgreementTick:setVisible(true)
    self.widgets.rlb_Agreement:setVisible(true)
  else
    self.widgets.btn_AgreementTick:setVisible(false)
    self.widgets.rlb_Agreement:setVisible(false)
  end
end

function CreateCloudArchiveV2View:GetPassWord()
  return self.widgets.edit_passwordInput:getText()
end

function CreateCloudArchiveV2View:SetPassWord(pass)
  self.widgets.edit_passwordInput:setText(pass)
end

function CreateCloudArchiveV2View:ClearPassWord()
end

function CreateCloudArchiveV2View:Refresh(worldid, name, desc, open, maxchar)
  self.widgets.name:setText(name)
  local text_final, length = GetInst("ShareArchiveInterface"):GetStringLength(desc, maxchar)
end

function CreateCloudArchiveV2View:UpdateTranslateBtn(worldid)
  if ShowTranslateBtn("mapshare_name", worldid) then
    ShowTranslateTextState("mapshare_name", worldid)
  end
  if ShowTranslateBtn("mapshare_desc", worldid) then
    ShowTranslateTextState("mapshare_desc", worldid)
  end
end

function CreateCloudArchiveV2View:GetDescText()
  return self.widgets.edit_desc:getText()
end

function CreateCloudArchiveV2View:SetDescText(text)
  self.widgets.edit_desc:setText(text)
end

function CreateCloudArchiveV2View:InitNameEditMaxChar(nameMax)
  self.widgets.name:setMaxChar(nameMax * 3)
end

function CreateCloudArchiveV2View:InitDescEditMaxChar(DescMax)
  self.widgets.desc:setMaxChar(DescMax * 3)
end

function CreateCloudArchiveV2View:ReFreshDescInputText(text)
  self.widgets.descLine:setText(text)
end

function CreateCloudArchiveV2View:EnableSliderFrame()
  self.widgets.box:setDealMsg(true)
end

function CreateCloudArchiveV2View:DisableSliderFrame()
  self.widgets.box:setDealMsg(false)
end

function CreateCloudArchiveV2View:OnFocusDescEdit()
  self.widgets.richtext:Hide()
end
