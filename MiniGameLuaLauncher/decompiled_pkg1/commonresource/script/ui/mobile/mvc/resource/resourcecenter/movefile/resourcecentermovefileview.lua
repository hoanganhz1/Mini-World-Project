local ResourceCenterMoveFileView = Class("ResourceCenterMoveFileView", ClassList.UIBaseView)

function ResourceCenterMoveFileView:Create(param)
  return ClassList.ResourceCenterMoveFileView.new(param)
end

function ResourceCenterMoveFileView:Init()
  self.TitleName = self:GetChild("TitleName", self.root)
  self.TitleName:SetWidth(750)
  self.Tips = self:GetChild("Tip", self.root)
  self.ResourceBox = self:GetChild("ResourceBox", self.root)
  self.Agreement = self:GetChild("Agreement", self.root)
  self.AgreementTick = self:GetChild("Tick", self.Agreement)
  self.AgreementTips = self:GetChild("Tips", self.Agreement)
  self.ConfirmBtn = self:GetChild("ConfirmBtn", self.root)
end

function ResourceCenterMoveFileView:ReloadResourceList(...)
  self.ResourceBox:initData(788, 280, 4, 9)
end

function ResourceCenterMoveFileView:InitLayout(...)
  local data = self.define.incomingParam
  self.ConfirmBtn:SetPoint("bottom", self.root:GetName() .. "Bg", "bottom", 0, -19)
  self.Agreement:Hide()
  if data.uitype == ResourceCenterMoveFileUIType.MoveFile then
    self.TitleName:SetText(GetS(3910))
    local strName = data.targetName or "default"
    if data.targetIndex == 0 then
      strName = GetS(3462)
    end
    self.Tips:SetText(GetS(3911, strName))
  elseif data.uitype == ResourceCenterMoveFileUIType.UploadFile then
    self.TitleName:SetText(GetS(16120))
    self.Tips:SetText(GetS(16121))
    self.Agreement:Show()
    if self.define.agree_checked then
      self.AgreementTick:Show()
    else
      self.AgreementTick:Hide()
    end
    self.AgreementTips:SetText(GetS(16122))
    self.ConfirmBtn:SetPoint("bottom", self.root:GetName() .. "Bg", "bottom", 303, -19)
  elseif data.uitype == ResourceCenterMoveFileUIType.DeleteFile then
    self.TitleName:SetText(GetS(16141))
    self.Tips:SetText(GetS(111811))
  elseif data.uitype == ResourceCenterMoveFileUIType.DeleteAttention then
    self.TitleName:SetText(GetS(16138))
    self.Tips:SetText(GetS(16143))
  elseif data.uitype == ResourceCenterMoveFileUIType.CancelUploadFile then
    self.TitleName:SetText(GetS(16118))
    self.Tips:SetText(GetS(16139))
  elseif data.uitype == ResourceCenterMoveFileUIType.CancelUploadAttention then
    self.TitleName:SetText(GetS(16138))
    self.Tips:SetText(GetS(16140))
  elseif data.uitype == ResourceCenterMoveFileUIType.UploadAttention then
    self.TitleName:SetText(GetS(16138))
    self.Tips:SetText(GetS(16124))
  elseif data.uitype == ResourceCenterMoveFileUIType.OldVersionFile then
    self.TitleName:SetText(GetS(16138))
    self.Tips:SetText(GetS(16150))
  elseif data.uitype == ResourceCenterMoveFileUIType.LimitMove then
    self.TitleName:SetText(GetS(34185))
    self.Tips:SetText(GetS(34421))
  end
end

function ResourceCenterMoveFileView:InvertAgreement()
  self.define.agree_checked = not self.define.agree_checked
  if self.define.agree_checked then
    self.AgreementTick:Show()
  else
    self.AgreementTick:Hide()
  end
  self:UpdateConfirmBtnState()
end

function ResourceCenterMoveFileView:UpdateConfirmBtnState()
  self.ConfirmBtn:Enable(true)
  if self.define.incomingParam.uitype == ResourceCenterMoveFileUIType.UploadFile and not self.define.agree_checked then
    self.ConfirmBtn:Disable(true)
  end
end

function ResourceCenterMoveFileView:UpdateGrid(cell, index)
  local ui_icon = self:GetChild("Icon", cell)
  local data = self.define.incomingParam.resourceData[index]
  ResourceCenterSetResIcon(data.menuType, ui_icon, data.fileName, data.resType)
  self:UpdateGridResState(cell, index)
end

function ResourceCenterMoveFileView:UpdateGridResState(cell, index)
  if not cell then
    return
  end
  local data = self.define.incomingParam.resourceData[index]
  local menuType = data.menuType
  local resType = data.resType
  local status = data.resStatus or UNKNOW_STATUS
  local filename = data.fileName
  local resId = data.resId or ""
  print("ResourceCenterMoveFileView:UpdateGridResState( cell, index ) -- ", index, status, filename)
  UpdateResourceGridStatus(cell, menuType, resType, status, resId, filename)
end
