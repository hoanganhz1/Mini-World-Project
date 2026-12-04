local WorkSpaceApplyListView = Class("WorkSpaceApplyListView", ClassList.UIBaseView)

function WorkSpaceApplyListView:Create(param)
  return ClassList.WorkSpaceApplyListView.new(param)
end

function WorkSpaceApplyListView:Init()
  self.widget = {}
  self.widget.tabs = self:GetChild("Tabs")
  self.widget.tableview = self:GetChild("Box")
  self.widget.tableviewBkg = self:GetChild("BoxBkg")
  self.widget.empty = self:GetChild("Empty")
  self.widget.emptytip = self:GetChild("EmptyEmptyTips")
end

function WorkSpaceApplyListView:InitTabs()
  for i = 1, self.define.tabsNum do
    local ui_selected = self:GetChild("Tab" .. i, self.widget.tabs)
    local ui_Name = self:GetChild("Tab" .. i .. "Name", self.widget.tabs)
    ui_Name:SetText(self.define.tabsCfg[i])
  end
end

function WorkSpaceApplyListView:InitTableView(list)
  local row = #(list or {})
  local listWidth = self.widget.tableview:GetRealWidth2()
  local listHeight = self.widget.tableview:GetRealHeight2()
  self.widget.tableview:initData(listWidth, listHeight, row, 1, false)
end

function WorkSpaceApplyListView:ChangeTabsStatus(index)
  index = index or 1
  for i = 1, self.define.tabsNum do
    local ui_selected = self:GetChild("Tab" .. i .. "Checked", self.widget.tabs)
    local ui_text = self:GetChild("Tab" .. i .. "Name", self.widget.tabs)
    if i == index then
      ui_selected:Show()
      ui_text:SetTextColor(76, 76, 76)
    else
      ui_selected:Hide()
      ui_text:SetTextColor(191, 228, 227)
    end
  end
end

function WorkSpaceApplyListView:UpdateTableViewCell(data, index)
  local templateName = "WorkspaceApplyListItemTemplate"
  local cell, uiIndex = self.widget.tableview:dequeueCell(0)
  if cell == nil then
    local itemName = self.widget.tableview:GetName() .. "Btn" .. uiIndex
    local tableViewName = self.widget.tableview:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate("Button", itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdatePartCellInfo(cell, data, index)
  return cell
end

function WorkSpaceApplyListView:UpdatePartCellInfo(cell, data, index)
  if not data then
    cell:Hide()
    return
  end
  local name = self:GetChild("Name", cell)
  local uin = self:GetChild("Uin", cell)
  local opBtn = self:GetChild("OPBtn", cell)
  local infoBtn = self:GetChild("InfoBtn", cell)
  local sex = self:GetChild("Sex", cell)
  local accept = self:GetChild("AcceptText", cell)
  name:SetText(data.name)
  uin:SetText(GetS(359) .. tostring(data.uin))
  PEC_SetGenderPic(sex, data.sex)
  self:UpdateHeadPic(data, cell)
  if 1 == data.status then
    opBtn:Show()
    infoBtn:Show()
    accept:Hide()
  elseif 2 == data.status then
    opBtn:Hide()
    infoBtn:Hide()
    accept:Show()
    accept:SetText(GetS(60026))
  elseif 3 == data.status then
    opBtn:Hide()
    infoBtn:Hide()
    accept:Show()
    accept:SetText(GetS(60025))
  elseif data.status >= 4 then
    opBtn:Hide()
    infoBtn:Hide()
    accept:Show()
    accept:SetText(GetS(60109))
  else
    opBtn:Show()
    infoBtn:Show()
    accept:Hide()
  end
  cell:Show()
  cell:SetClientID(index)
  opBtn:SetClientID(index)
  infoBtn:SetClientID(index)
  self.widget.tableview:setDealMsg(true)
end

function WorkSpaceApplyListView:UpdateHeadPic(data, cell)
  local headIcon = self:GetChild("Icon", cell)
  local headFrame = self:GetChild("Frame", cell)
  local url_ = data.head_url
  local headIndexFile = data.headIndexFile
  local frame_id = data.head_frame_id
  if url_ and 3 < #url_ then
    local function downloadPng_head_cb()
      if headIndexFile and string.find(headIndexFile, "data/http/") then
        headIcon:SetTexture(headIndexFile)
        
        showPicNoStretch(headIcon:GetName())
      else
        HeadCtrl:SetPlayerHeadByUin(headIcon:GetName(), data.uin, data.Model, data.SkinID)
      end
    end
    
    ns_http.func.downloadPng(url_, headIndexFile, nil, nil, downloadPng_head_cb)
  elseif headIndexFile and string.find(headIndexFile, "data/http/") then
    headIcon:SetTexture(headIndexFile)
    showPicNoStretch(headIcon:GetName())
  else
    HeadCtrl:SetPlayerHeadByUin(headIcon:GetName(), data.uin, data.Model, data.SkinID)
  end
  local frameFile = PEC_GetHeadFrameName(frame_id)
  headFrame:SetTexture(frameFile)
end

function WorkSpaceApplyListView:UpdateTableViewNumber(num)
  if 0 == num then
    self.widget.empty:Show()
  else
    self.widget.empty:Hide()
  end
end

function WorkSpaceApplyListView:EnableTableView()
  self.widget.tableview:setDealMsg(true)
end

function WorkSpaceApplyListView:DisableTableView()
  self.widget.tableview:setDealMsg(false)
end
