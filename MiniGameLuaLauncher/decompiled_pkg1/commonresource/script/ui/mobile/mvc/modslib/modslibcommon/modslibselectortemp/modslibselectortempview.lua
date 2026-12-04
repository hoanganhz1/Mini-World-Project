local ModsLibSelectorTempView = Class("ModsLibSelectorTempView", ClassList.UIBaseView)

function ModsLibSelectorTempView:Create(param)
  return ClassList.ModsLibSelectorTempView.new(param)
end

function ModsLibSelectorTempView:Init()
  self.widget = {}
  self.widget.title = self:GetChild("TitleFrameName")
  self.widget.title:SetText(GetS(3640))
  self.widget.cellbox = self:GetChild("BodyBox")
  self.widget.tempbtnname = self:GetChild("TempBtnName", self.widget.cellbox)
  self.widget.newbtn = nil
  self.widget.celllist = {}
  self:CreateCell()
  self:CreateNewBtn()
end

function ModsLibSelectorTempView:CreateCell()
  local parentname = "ModsLibSelectorTempBodyBox"
  local template = "ModsLibSelectorTemp_CellTemp"
  for i = 1, self.define.cellcount do
    local cellname = "ModsLibSelectorTempBodyBox" .. i
    local cell = UIFrameMgr:CreateFrameByTemplate("Button", cellname, template, parentname)
    if cell then
      cell:SetClientID(i)
      cell:Hide()
      table.insert(self.widget.celllist, cell)
    end
  end
end

function ModsLibSelectorTempView:CreateNewBtn()
  local parentname = "ModsLibSelectorTempBodyBox"
  local template = "ModsLibSelectorTemp_AddBtnTemp"
  local newbtnName = parentname .. "NewBtn"
  local newbtn = UIFrameMgr:CreateFrameByTemplate("Button", newbtnName, template, parentname)
  if newbtn then
    newbtn:SetClientID(1001)
    newbtn:Hide()
    self.widget.newbtn = newbtn
  end
end

function ModsLibSelectorTempView:UpdateCellList(cellDataList, curCellIndex, funcSetIcon, tempbtnName, hasNewBtn)
  self.widget.tempbtnname:SetText(tempbtnName)
  for i = 1, self.define.cellcount do
    local cell = self.widget.celllist[i]
    if i <= #cellDataList then
      cell:Show()
      local checked = self:GetChild("Checked", cell)
      if i == curCellIndex then
        checked:Show()
      else
        checked:Hide()
      end
      if funcSetIcon then
        local cellicon = self:GetChild("Icon", cell)
        funcSetIcon(cellicon, i)
      end
    else
      cell:Hide()
    end
  end
  if hasNewBtn then
    self.widget.newbtn:Show()
  else
    self.widget.newbtn:Hide()
  end
  self.widget.cellbox:TileLayout(11, 2)
end
