local ModsLibPkgVarSelectView = Class("ModsLibPkgVarSelectView", ClassList.UIBaseView)

function ModsLibPkgVarSelectView:Create(param)
  return ClassList.ModsLibPkgVarSelectView.new(param)
end

function ModsLibPkgVarSelectView:Init()
  self:GetChild("Bkg", self.root):SetSize(593, 645)
  self:GetChild("TitleName", self.root):SetText(GetS(33108))
  self.Plane = getglobal(self.define.uiName .. "BodyListPlane")
  self:InitTabBtns()
  self.TypeBtnList = {}
end

function ModsLibPkgVarSelectView:InitTabBtns()
  local btnName1 = self:GetChild("BodyTab1Name")
  if btnName1 then
    btnName1:SetText(GetS(15000))
  end
  local btnName1 = self:GetChild("BodyTab2Name")
  if btnName1 then
    btnName1:SetText(GetS(15001))
  end
end

function ModsLibPkgVarSelectView:InitTypeBtnList()
  self.TypeBtnList = {}
  for i = 1, self.define.TypeBtnCount do
    local TypeBtn = self:GetTypeBtnByIndex(i)
    if TypeBtn then
      for j = 1, self.define.ItemBtnCount do
        local ItemBtn = self:GetItemBtnByIndex(i, j)
      end
    end
  end
end

function ModsLibPkgVarSelectView:GetTypeBtnByIndex(index)
  if self.TypeBtnList and self.TypeBtnList[index] and self.TypeBtnList[index].typebtn then
    return self.TypeBtnList[index].typebtn
  end
  local parentName = self.define.uiName .. "BodyList"
  local TypeBtnName = parentName .. "Type" .. index
  local TypeBtnTemplate = "ModsLibPkgVarSelect_TypeBtnTemplate"
  local TypeBtn = UIFrameMgr:CreateFrameByTemplate("Button", TypeBtnName, TypeBtnTemplate, parentName)
  if TypeBtn then
    self.TypeBtnList[index] = {}
    self.TypeBtnList[index].ItemList = {}
    TypeBtn:SetClientID(index)
    self.TypeBtnList[index].typebtn = TypeBtn
  end
  return TypeBtn
end

function ModsLibPkgVarSelectView:GetItemBtnByIndex(TypeIndex, ItemIndex)
  if self.TypeBtnList and self.TypeBtnList[TypeIndex] and self.TypeBtnList[TypeIndex].ItemList and self.TypeBtnList[TypeIndex].ItemList[ItemIndex] then
    return self.TypeBtnList[TypeIndex].ItemList[ItemIndex]
  end
  local TypeBtn = self.TypeBtnList[TypeIndex].typebtn
  local parentName = TypeBtn:GetName() .. "List"
  local ItemName = parentName .. "Item" .. ItemIndex
  local ItemTemplate = "ModsLibPkgVarSelect_ItemBtnTemplate"
  local ItemBtn = UIFrameMgr:CreateFrameByTemplate("Button", ItemName, ItemTemplate, parentName)
  if ItemBtn then
    ItemBtn:SetClientID(ItemIndex)
    table.insert(self.TypeBtnList[TypeIndex].ItemList, ItemBtn)
  end
  return ItemBtn
end

function ModsLibPkgVarSelectView:ResetTabBtnState()
  for i = 1, 2 do
    local tabBtn = self:GetChild("BodyTab" .. i)
    tabBtn:DisChecked()
  end
end

function ModsLibPkgVarSelectView:HideAllTypeItemBtn()
  if self.TypeBtnList then
    for i = 1, #self.TypeBtnList do
      if self.TypeBtnList[i].ItemList then
        for j = 1, #self.TypeBtnList[i].ItemList do
          self.TypeBtnList[i].ItemList[j]:Hide()
        end
      end
      self.TypeBtnList[i].typebtn:Hide()
    end
  end
end

function ModsLibPkgVarSelectView:UpdateList(tabIndex, varList, dataTypeList, foldList, tickList)
  local y = 8
  local x = 0
  local planeName = self.define.uiName .. "BodyListPlane"
  local TypeBtnIndex = 1
  self:HideAllTypeItemBtn()
  if varList then
    for nType, data in pairs(varList) do
      local TypeBtn = self:GetTypeBtnByIndex(TypeBtnIndex)
      local arrow = self:GetChild("Dir", TypeBtn)
      local sTypeName = self:GetTypeBtnName(dataTypeList[nType])
      self:GetChild("Name", TypeBtn):SetText(sTypeName)
      TypeBtn:Show()
      TypeBtn:SetPoint("top", planeName, "top", 0, y)
      y = y + self.define.TypeBtnHeight + self.define.TypeBtnOffsetY
      if foldList[TypeBtnIndex] then
        arrow:SetAngle(90)
      else
        arrow:SetAngle(0)
      end
      for j = 1, #varList[nType] do
        local ItemBtn = self:GetItemBtnByIndex(TypeBtnIndex, j)
        local varNode = varList[nType][j]
        if foldList[TypeBtnIndex] then
          ItemBtn:Show()
          ItemBtn:SetPoint("topright", planeName, "topright", -10, y)
          y = y + self.define.ItemBtnHeight + self.define.ItemBtnOffsetY
          self:GetChild("Name", ItemBtn):SetText(varNode.name)
        else
          ItemBtn:Hide()
        end
      end
      TypeBtnIndex = TypeBtnIndex + 1
    end
  end
  y = 338 < y and y or 338
  self.Plane:SetHeight(y)
end

function ModsLibPkgVarSelectView:GetTypeBtnName(nType)
  local param = DefMgr:getTriggerParamDef(nType)
  local name = ""
  if param then
    name = param.Desc
  end
  return name
end
