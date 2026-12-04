local WorkSpaceMemberListView = Class("WorkSpaceMemberListView", ClassList.UIBaseView)

function WorkSpaceMemberListView:Create(param)
  return ClassList.WorkSpaceMemberListView.new(param)
end

function WorkSpaceMemberListView:Init()
  self.title = self:GetChild("Title", self.root)
  self.bkg = self:GetChild("Bkg", self.root)
  self.bkg2 = self:GetChild("Bkg2", self.root)
  self.bkg3 = self:GetChild("Bkg3", self.root)
  self.mask = self:GetChild("Mask", self.root)
  self.minTitleBg = self:GetChild("MinTitleBg", self.root)
  self.listView = self:GetChild("MemberList", self.root)
  self.listViewPlane = self:GetChild("MemberListPlane", self.root)
  self.inviteBtn = self:GetChild("InviteBtn", self.root)
  self.checkBtn = self:GetChild("CheckBtn", self.root)
  self.checkBtnRedTag = self:GetChild("CheckBtnRedTag", self.root)
  local inviteBtnTxt = self:GetChild("Name", self.inviteBtn)
  local checkBtnTxt = self:GetChild("Name", self.checkBtn)
  inviteBtnTxt:SetText(GetS(60048))
  checkBtnTxt:SetText(GetS(9328))
  self.interface = GetInst("WorkSpaceInterface")
end

function WorkSpaceMemberListView:AdjustView(viewType)
  if viewType == 1 then
    self.title:Show()
    self.bkg:Show()
    self.bkg2:Show()
    self.mask:Show()
    self.bkg:SetSize(1160, 689)
    self.root:SetPoint("topleft", "", "topleft", 0, 0, 0)
    self.root:SetPoint("bottomright", "", "bottomright", 0, 0, 1)
    self.bkg3:SetSize(1105, 531)
    self.bkg3:SetPoint("bottom", "WorkSpaceMemberListBkg", "bottom", 0, -25, 0)
    self.minTitleBg:SetSize(1103, 43)
    self.inviteBtn:SetPoint("bottomright", "WorkSpaceMemberListBkg", "bottomright", -203, -567, 0)
    self.checkBtn:SetPoint("bottomright", "WorkSpaceMemberListBkg", "bottomright", -55, -567, 0)
  elseif viewType == 2 then
    self.title:Hide()
    self.bkg:Hide()
    self.bkg2:Hide()
    self.mask:Hide()
    self.bkg:SetSize(1100, 660)
    self.root:SetPoint("topleft", "", "topleft", 175, 60, 0)
    self.root:SetPoint("bottomright", "", "bottomright", 0, 0, 1)
    self.bkg3:SetSize(1072, 579)
    self.bkg3:SetPoint("bottom", "WorkSpaceMemberListBkg", "bottom", 0, -14, 0)
    self.minTitleBg:SetSize(1070, 43)
    self.inviteBtn:SetPoint("bottomright", "WorkSpaceMemberListBkg", "bottomright", -194, -601, 0)
    self.checkBtn:SetPoint("bottomright", "WorkSpaceMemberListBkg", "bottomright", -44, -601, 0)
  end
end

function WorkSpaceMemberListView:UpdateListView(viewType, num, oldNum, paramOffset)
  local num = num or 0
  local oldOffsetY = paramOffset or 0
  if not paramOffset and oldNum ~= num and num ~= 0 then
    oldOffsetY = self.listView:getCurOffsetY()
  end
  local tmpSize = self.define.listView[viewType]
  self.listView:SetSize(tmpSize[1], tmpSize[2])
  self.listView:initData(tmpSize[1], tmpSize[2], num, 1, true)
  self.listView:setCurOffsetY(oldOffsetY)
end

function WorkSpaceMemberListView:UpdateListViewCell(tableview, data, viewType, index)
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    local parentName = tableview:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate("Button", parentName .. "Child" .. uiidx, "WorkSpaceMemberListTemplete", parentName)
  end
  cell:Show()
  local tmpSize = self.define.cellSize[viewType]
  cell:SetSize(tmpSize[1], tmpSize[2])
  self.interface:RefreshMemberCell({
    cell = cell,
    cellIdx = uiidx,
    cellFrom = "WorkSpaceMemberListView",
    memberData = data,
    index = index
  })
  return cell
end

function WorkSpaceMemberListView:UpdateRedTag(b_show)
  if self.checkBtnRedTag then
    if b_show then
      self.checkBtnRedTag:Show()
    else
      self.checkBtnRedTag:Hide()
    end
  end
end

function WorkSpaceMemberListView:GetListCurOffset()
  return self.listView:getCurOffsetY()
end
