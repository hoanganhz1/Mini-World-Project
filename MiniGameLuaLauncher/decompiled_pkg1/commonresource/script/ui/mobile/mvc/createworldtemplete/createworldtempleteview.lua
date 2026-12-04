local createWorldTempleteView = Class("createWorldTempleteView", ClassList.UIBaseView)

function createWorldTempleteView:Create(param)
  return ClassList.createWorldTempleteView.new(param)
end

function createWorldTempleteView:Init()
  print("createWorldTempleteView init........")
  self.widget = {}
  self.widget.btnNum = 7
  self.widget.tableview = getglobal("createWorldTempleteBox")
  self.widget.selectCell = nil
  self.showBtnNum = 0
end

function createWorldTempleteView:refreshTabButton(tabCfg)
  local num = #tabCfg
  self.showBtnNum = num
  for i = 1, self.widget.btnNum do
    local btn = getglobal("createWorldTempleteBtn" .. i)
    if i <= num then
      btn:Show()
      local btnName = getglobal(btn:GetName() .. "Name")
      btnName:SetText(tabCfg[i].name or "")
    else
      btn:Hide()
    end
  end
end

function createWorldTempleteView:updateTabButtonStatus(btnId)
  btnId = btnId or 1
  local num = self.showBtnNum
  for i = 1, num do
    local Normal = getglobal("createWorldTempleteBtn" .. i .. "Normal")
    local Pushed = getglobal("createWorldTempleteBtn" .. i .. "Pushed")
    if i == btnId then
      Normal:Hide()
      Pushed:Show()
    else
      Normal:Show()
      Pushed:Hide()
    end
  end
end

function createWorldTempleteView:InitTableView(num)
  self.widget.selectCell = nil
  local row = math.ceil(num / 4)
  local listWidth = self.widget.tableview:GetRealWidth2()
  local listHeight = self.widget.tableview:GetRealHeight2()
  self.widget.tableview:initData(listWidth, listHeight, row, 4, false)
end

function createWorldTempleteView:EnableTableView()
  self.widget.tableview:setDealMsg(true)
end

function createWorldTempleteView:DisableTableView()
  self.widget.tableview:setDealMsg(false)
end

function createWorldTempleteView:UpdateTableViewCell(data, index, isSelect)
  local templateName = "createWorldTempleteListItem"
  local cell, uiIndex = self.widget.tableview:dequeueCell(0)
  if cell == nil then
    local itemName = self.widget.tableview:GetName() .. "Btn" .. uiIndex
    local tableViewName = self.widget.tableview:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate("Button", itemName, templateName, tableViewName)
  end
  cell:Show()
  cell:SetClientID(index)
  self:UpdatePartCellInfo(cell, data, index, isSelect)
  return cell
end

function createWorldTempleteView:UpdatePartCellInfo(cell, data, index, isSelect)
  local img = self:GetChild("Img", cell)
  local name = self:GetChild("Name", cell)
  local setBtn = self:GetChild("SetBtn", cell)
  local checkBkg = self:GetChild("CheckBkg", cell)
  if name then
    name:SetText(data.mapName)
  else
    name:SetText("")
  end
  setBtn:SetClientID(index + 1)
  if checkBkg and setBtn then
    setBtn:Hide()
    checkBkg:Hide()
    if isSelect then
      if data.worldParam ~= 0 then
        setBtn:Show()
      end
      checkBkg:Show()
      self.widget.selectCell = cell
    end
  end
end

function createWorldTempleteView:SelectCell(name, data)
  if self.widget.selectCell then
    local setBtn = self:GetChild("SetBtn", self.widget.selectCell)
    local checkBkg = self:GetChild("CheckBkg", self.widget.selectCell)
    setBtn:Hide()
    checkBkg:Hide()
  end
  self.widget.selectCell = getglobal(name)
  if self.widget.selectCell then
    local setBtn = self:GetChild("SetBtn", self.widget.selectCell)
    local checkBkg = self:GetChild("CheckBkg", self.widget.selectCell)
    if data and data.worldParam ~= 0 then
      setBtn:Show()
    end
    checkBkg:Show()
  end
end
