local ModsLibOptionView = Class("ModsLibOptionView", ClassList.UIBaseView)

function ModsLibOptionView:Create(param)
  return ClassList.ModsLibOptionView.new(param)
end

function ModsLibOptionView:Init()
  self.widget = {}
  self.widget.title = self:GetChild("TitleFrameName")
  self.widget.desc = self:GetChild("Desc")
  self.widget.box = self:GetChild("CenterList")
  self.widget.OptionList = {}
  self:CreateOptionItemList()
end

function ModsLibOptionView:CreateOptionItemList()
  local parentname = "ModsLibOptionCenterList"
  local template = "ModsLibOption_ItemTemplate"
  local y = 0
  for i = 1, self.define.OptionItemCount do
    local cellname = parentname .. i
    local cell = UIFrameMgr:CreateFrameByTemplate("Button", cellname, template, parentname)
    if cell then
      cell:SetClientID(i)
      cell:SetPoint("top", parentname .. "Plane", "top", 0, y)
      table.insert(self.widget.OptionList, cell)
      y = y + self.define.OptionOffsetY + self.define.OptionHeight
    end
  end
end

function ModsLibOptionView:Update(param)
  self.widget.title:SetText(param.txtTitle)
  self.widget.desc:SetText(param.txtDesc)
  self:UpdateCellList(param.optionList)
end

function ModsLibOptionView:UpdateCellList(optionList)
  for i = 1, self.define.OptionItemCount do
    local cell = self.widget.OptionList[i]
    local name = self:GetChild("Name", cell)
    if i <= #optionList then
      cell:Show()
      name:SetText(optionList[i].txtName)
    else
      cell:Hide()
    end
  end
  self.widget.box:TileLayout(1, self.define.OptionOffsetY)
end
