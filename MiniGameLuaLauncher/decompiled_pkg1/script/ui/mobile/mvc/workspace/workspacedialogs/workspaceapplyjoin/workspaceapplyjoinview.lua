local WorkSpaceApplyJoinView = Class("WorkSpaceApplyJoinView", ClassList.UIBaseView)

function WorkSpaceApplyJoinView:Create(param)
  return ClassList.WorkSpaceApplyJoinView.new(param)
end

function WorkSpaceApplyJoinView:Init()
  self.topFrame = self:GetChild("Top", self.root)
  self.icon = self:GetChild("Icon", self.topFrame)
  self.workName = self:GetChild("WorkName", self.topFrame)
  self.workId = self:GetChild("WorkId", self.topFrame)
  self.signFlg = self:GetChild("SignIcon", self.topFrame)
  self.authorName = self:GetChild("AuthorName", self.topFrame)
  self.memNum = self:GetChild("MemNum", self.topFrame)
  self.productionNum = self:GetChild("ProductionNum", self.topFrame)
  self.workDesc = self:GetChild("Desc", self.topFrame)
  local bottomFrame = self:GetChild("Bottom", self.root)
  self.slidingFrame = self:GetChild("ContentBox", bottomFrame)
  self.edit = self:GetChild("Edit", self.slidingFrame)
  self.editPlane = self:GetChild("Plane", self.slidingFrame)
  self.editText = self:GetChild("Content", self.slidingFrame)
  self.tickBtnSel = self:GetChild("TickBtnTick", bottomFrame)
  self.tickTxt = self:GetChild("Agreement", bottomFrame)
  self.interface = GetInst("WorkSpaceInterface")
  self:GetChild("DescTitle", self.topFrame):SetText(GetS(60050) .. ":")
end

function WorkSpaceApplyJoinView:UpdateView(data)
  data = data or {}
  self.workName:SetText(data.workName or "")
  self.workId:SetText("id: " .. (data.uin or "") .. "")
  self.interface:ShowHide(self.signFlg, data.sign)
  self.authorName:SetText(data.chiefName or "")
  self.memNum:SetText((data.memberCount or "0") .. "")
  self.productionNum:SetText((data.mapCount or "0") .. "")
  self.workDesc:SetText(data.intro, 101, 116, 118)
  if data.workIcon then
    DownloadThumbnail({
      data.workIcon
    }, data.cachePath, self.icon:GetName(), nil)
  end
  self.tickTxt:SetText("#L#cfa7a0f" .. GetS(60097))
end

function WorkSpaceApplyJoinView:UpdateBtnIsSel(flg)
  self.interface:ShowHide(self.tickBtnSel, flg)
end

function WorkSpaceApplyJoinView:GetEditBoxText()
  return self.edit:GetText()
end

function WorkSpaceApplyJoinView:OnFocusContenEdit()
  self.editText:Hide()
end

function WorkSpaceApplyJoinView:SetContentText(text)
  self.edit:SetText(text)
  self.editText:SetText(text)
  local lines = self.editText:GetTextLines()
  if 3 < lines then
    self.slidingFrame:setDealMsg(true)
  else
    self.slidingFrame:setDealMsg(false)
    lines = 3
  end
  local height = lines * 28
  self.editPlane:SetSize(1036, height)
  if "" == text then
    self.editText:Show()
    self.editText:AddText(GetS(60059), 162, 162, 162)
  else
    self.editText:Hide()
  end
end
