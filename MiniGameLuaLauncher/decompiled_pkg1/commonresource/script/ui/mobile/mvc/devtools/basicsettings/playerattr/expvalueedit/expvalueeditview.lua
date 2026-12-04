local ExpValueEditView = Class("ExpValueEditView", ClassList.UIBaseView)

function ExpValueEditView:Create(param)
  return ClassList.ExpValueEditView.new(param)
end

function ExpValueEditView:Init()
  self:GetChild("Bkg"):SetSize(602, 652)
  self:CreateSliderList()
  self.widget = {}
  self.widget.title = self:GetChild("TitleName")
  self.widget.sumvalue = self:GetChild("SumValue")
end

function ExpValueEditView:CreateSliderList()
  local templateName = "ExpValueEditSliderTemplate"
  local parentName = "ExpValueEdit" .. "List"
  local planeName = parentName .. "Plane"
  local y = 15
  for i = 1, self.define.maxLevel do
    local itemname = parentName .. i
    local item = UIFrameMgr:CreateFrameByTemplate("Frame", itemname, templateName, parentName)
    if item then
      item:Show()
      item:SetClientID(i)
      item:SetPoint("top", planeName, "top", 0, y)
      local bar = self:GetChild("Bar", item)
      local LeftTxt = self:GetChild("LeftTxt", bar)
      local RightTxt = self:GetChild("RightTxt", bar)
      LeftTxt:SetText("LV" .. i)
      bar:SetMinValue(self.define.sliderCfg.minValue)
      bar:SetMaxValue(self.define.sliderCfg.maxValue)
      bar:SetValueStep(self.define.sliderCfg.step)
      bar:SetValue(self.define.sliderCfg.defaultValue)
      y = y + self.define.sliderCfg.itemHeight
    end
  end
end

function ExpValueEditView:UpdateView(curMaxLevel, levelList)
  local y = 0
  local SumValue = 0
  for i = 1, self.define.maxLevel do
    local item = self:GetChild("List" .. i)
    if i <= curMaxLevel then
      item:Show()
      y = y + self.define.sliderCfg.itemHeight
      local bar = self:GetChild("Bar", item)
      local RightTxt = self:GetChild("RightTxt", bar)
      local edit = self:GetChild("Edit", item)
      local value = levelList[i].value
      bar:SetValue(value)
      RightTxt:SetText(value)
      edit:SetText(value)
      SumValue = SumValue + value
    else
      item:Hide()
    end
  end
  y = 425 < y and y or 425
  self:GetChild("ListPlane"):SetHeight(y)
  self:SetSumExpValue(levelList)
end

function ExpValueEditView:SetSumExpValue(levelList)
  local SumValue = 0
  for i = 1, #levelList do
    SumValue = SumValue + levelList[i].value
  end
  local text = GetS(34200, SumValue)
  self.widget.sumvalue:SetText(text)
  self.widget.title:SetText(text)
end
