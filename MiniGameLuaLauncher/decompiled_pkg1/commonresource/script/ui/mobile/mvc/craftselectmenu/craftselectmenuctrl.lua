local CraftSelectMenuCtrl = Class("CraftSelectMenuCtrl", ClassList.UIBaseCtrl)

function CraftSelectMenuCtrl:Create(param)
  return ClassList.CraftSelectMenuCtrl.new(param)
end

function CraftSelectMenuCtrl:Init(param)
  self.define.defaultText = "default"
  self.define.selectTypeEnum = {
    craft = 1,
    merge = 2,
    inlay = 3,
    repair = 4,
    ldentify = 5
  }
  self.define.frameName = {
    "Craft",
    "Merge",
    "Inlay",
    "RepairFrame",
    "Ldentify"
  }
  self.define.curOpenType = 0
  self.define.btnInfo = {
    {
      uiName = "CraftSelectMenuTypeBtn1"
    },
    {
      uiName = "CraftSelectMenuTypeBtn2"
    },
    {
      uiName = "CraftSelectMenuTypeBtn3"
    },
    {
      uiName = "CraftSelectMenuTypeBtn4"
    },
    {
      uiName = "CraftSelectMenuTypeBtn5"
    }
  }
end

function CraftSelectMenuCtrl:Start()
end

function CraftSelectMenuCtrl:Refresh()
  local shows = self.model:GetIncomingParam().show or {1}
  local len = #shows
  local index = 1
  for k, v in ipairs(self.view.typeBtns) do
    v:SetClientID(0)
    if k <= len then
      v:Show()
      v:SetClientID(shows[index])
      index = index + 1
    else
      v:Hide()
    end
  end
  self:SelectType(self.model:GetIncomingParam().defaultType)
end

function CraftSelectMenuCtrl:Reset()
  if IsUIFrameShown("MItemTipsFrame") then
    getglobal("MItemTipsFrame"):Hide()
  end
  self.define.curOpenType = 0
end

function CraftSelectMenuCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function CraftSelectMenuCtrl:SelectType(chooseType)
  print("CraftSelectMenuCtrl:SelectType(chooseType)  ", chooseType)
  if self.define.curOpenType == chooseType then
    return
  end
  if self.define.curOpenType ~= 0 then
    GetInst("UIManager"):Close(self.define.frameName[self.define.curOpenType])
  end
  if self.define.curOpenType == self.define.selectTypeEnum.repair then
    getglobal("RepairFrame"):Hide()
  end
  self:UpdateAnchor(chooseType)
  self.define.curOpenType = chooseType
  self:UpdateBtnState(chooseType)
end

function CraftSelectMenuCtrl:TypeBtnClicked()
  local index = this:GetClientID()
  self:SelectType(index)
end

function CraftSelectMenuCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function CraftSelectMenuCtrl:GetNameID(curIndex)
  if curIndex == self.define.selectTypeEnum.craft then
    return 41355
  elseif curIndex == self.define.selectTypeEnum.merge then
    return 2092
  elseif curIndex == self.define.selectTypeEnum.inlay then
    return 2091
  elseif curIndex == self.define.selectTypeEnum.repair then
    return 2093
  elseif curIndex == self.define.selectTypeEnum.ldentify then
    return 2115
  end
  return 0
end

function CraftSelectMenuCtrl:UpdateBtnState(curIndex)
  local infoList = self.define.btnInfo
  if infoList and "table" == type(infoList) then
    local preUIName = infoList.preUIName
    for i = 1, #infoList do
      local btnUI = ""
      if preUIName and 0 < #preUIName then
        btnUI = preUIName .. i
      else
        btnUI = infoList[i].uiName
      end
      if not HasUIFrame(btnUI) then
        break
      end
      local btn = getglobal(btnUI)
      local name = getglobal(btnUI .. "Name")
      local checkedName = getglobal(btnUI .. "CheckedName")
      local checkedBkg = getglobal(btnUI .. "CheckedBG")
      local d = btn:GetClientID()
      name:SetText(GetS(self:GetNameID(d)))
      checkedName:SetText(GetS(self:GetNameID(d)))
      if curIndex == d then
        name:Hide()
        checkedName:Show()
        checkedBkg:Show()
      else
        name:Show()
        checkedName:Hide()
        checkedBkg:Hide()
      end
    end
  end
end

function CraftSelectMenuCtrl:UpdateAnchor(chooseType)
  if chooseType == self.define.selectTypeEnum.craft then
    GetInst("UIManager"):Open("Craft", self.model:GetIncomingParam())
    for index, value in ipairs(self.view.typeBtns) do
      value:SetPoint("right", "CraftBkg", "left", 7, -308 + index * 84)
    end
  elseif chooseType == self.define.selectTypeEnum.repair then
    getglobal("RepairFrame"):Show()
    for index, value in ipairs(self.view.typeBtns) do
      value:SetPoint("right", "RepairFrameBkg", "left", 7, -308 + index * 84)
    end
  elseif chooseType == self.define.selectTypeEnum.inlay then
    GetInst("UIManager"):Open("Inlay")
    for index, value in ipairs(self.view.typeBtns) do
      value:SetPoint("right", "InlayBkg", "left", 7, -308 + index * 84)
    end
  elseif chooseType == self.define.selectTypeEnum.merge then
    GetInst("UIManager"):Open("Merge")
    for index, value in ipairs(self.view.typeBtns) do
      value:SetPoint("right", "MergeBkg", "left", 7, -308 + index * 84)
    end
  elseif chooseType == self.define.selectTypeEnum.ldentify then
    GetInst("UIManager"):Open("Ldentify")
    for index, value in ipairs(self.view.typeBtns) do
      value:SetPoint("right", "LdentifyBkg", "left", 7, -308 + index * 84)
    end
  end
end

function CraftSelectMenuCtrl:OnUpdate()
  if self.define.curOpenType == 0 then
    return
  end
  self:UpdateAnchor(self.define.curOpenType)
end
