local ArchiveUseActionView = Class("ArchiveUseActionView", ClassList.UIBaseView)

function ArchiveUseActionView:Create(param)
  return ClassList.ArchiveUseActionView.new(param)
end

function ArchiveUseActionView:Init(param)
  self.listView = getglobal("ArchiveUseActionListView")
  self.actionVerify = getglobal("ArchiveUseActionActionVerify")
  self.actors = {}
end

function ArchiveUseActionView:GetListView()
  return self.listView
end

function ArchiveUseActionListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ArchiveUseAction"):UpdateCell(index)
end

function ArchiveUseActionListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ArchiveUseAction"):NumberOfCellsInListView()
end

function ArchiveUseActionListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ArchiveUseAction"):ListViewCellSizeForIndex(index)
end

function ArchiveUseActionListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ArchiveUseActionView:RefreshListView(isStatic)
  local isStatic = isStatic or false
  local width = self.listView:GetRealWidth2()
  local height = self.listView:GetRealHeight2()
  self.listView:initData(width, height, 2, 2, isStatic)
end

function ArchiveUseActionView:UpdateCell(index, seatInfo)
  local listView = self:GetListView()
  local cell, uiIndex = listView:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local itemName = listView:GetName() .. "Cell" .. uiIndex
    local templateName = "ArchiveUseActionCell"
    local tableViewName = listView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdateCellItem(index, cell, seatInfo)
  return cell
end

function ArchiveUseActionView:HideAllBtn(cell)
  local nameBkg = self:GetChild("NameBkg", cell)
  local name = self:GetChild("Name", cell)
  local addFrame = self:GetChild("Add", cell)
  local unlockFrame = self:GetChild("Unlock", cell)
  local useBtn = self:GetChild("UseBtn", cell)
  local modeView = self:GetChild("ModeView", cell)
  local modeBtn = self:GetChild("ModeBtn", cell)
  local deleteBtn = self:GetChild("DeleteBtn", cell)
  local uploadBtn = self:GetChild("UploadBtn", cell)
  local auditText = self:GetChild("AuditText", cell)
  local violationsIcon = self:GetChild("ViolationsIcon", cell)
  nameBkg:Hide()
  name:Hide()
  modeBtn:Hide()
  modeView:Hide()
  addFrame:Hide()
  unlockFrame:Hide()
  useBtn:Hide()
  deleteBtn:Hide()
  uploadBtn:Hide()
  auditText:Hide()
  violationsIcon:Hide()
end

function ArchiveUseActionView:UpdateCellItem(index, cell, seatInfo)
  if cell and seatInfo and seatInfo.itemType then
    self:HideAllBtn(cell)
    local addFrame = self:GetChild("Add", cell)
    local unlockFrame = self:GetChild("Unlock", cell)
    if seatInfo.itemType == self.define.ItemType.none then
      self:UpdateHasDataCell(index, cell, seatInfo)
      cell:SetClientString(seatInfo.seatid)
    elseif seatInfo.itemType == self.define.ItemType.add then
      self:UpdateAddCell(addFrame, seatInfo)
      cell:SetClientString("0")
    elseif seatInfo.itemType == self.define.ItemType.unlock and seatInfo.seatConfig then
      self:UpdateUnlockCell(unlockFrame, seatInfo)
      cell:SetClientString("0")
    end
  end
end

function ArchiveUseActionView:UpdateHasDataCell(index, cell, seatInfo)
  local nameBkg = self:GetChild("NameBkg", cell)
  local name = self:GetChild("Name", cell)
  local modeView = self:GetChild("ModeView", cell)
  local modeBtn = self:GetChild("ModeBtn", cell)
  local useBtn = self:GetChild("UseBtn", cell)
  local useBtnBg = self:GetChild("UseBtnBg", cell)
  local useBtnName = self:GetChild("UseBtnName", cell)
  local deleteBtn = self:GetChild("DeleteBtn", cell)
  local actor = modeView:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modeView:detachActorBody(actor)
    else
      actor:detachUIModelView(modeView)
    end
    actor = nil
    self.actors[modeView:GetName()] = nil
  end
  local actorId = 7500 + index
  actor = UIActorBodyManager:getAvatarBody(actorId, false)
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modeView:attachActorBody(actor, 0, false)
    else
      actor:attachUIModelView(modeView, 0, false)
    end
    self.actors[modeView:GetName()] = {actorView = modeView, actorBodyId = actorId}
  end
  if next(seatInfo.Motion) then
    local curMotion
    for k, v in pairsByKeys(seatInfo.Motion) do
      if type(v) == "table" and v.motionID then
        curMotion = tonumber(v.motionID)
        break
      end
    end
    if curMotion and actor and actor.playAnimByMotionId then
      actor:stopAllAnim()
      actor:playAnimByMotionId(curMotion, true)
    end
  end
  if seatInfo.isUsed then
    useBtnBg:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
    useBtnBg:SetTexUV("btn_middle_empty")
    useBtnName:SetText(GetS(620))
  else
    useBtnBg:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
    useBtnBg:SetTexUV("btn_middle_blue")
    useBtnName:SetText(GetS(13212))
  end
  name:SetText(seatInfo.Name or "")
  modeView:Show()
  modeBtn:Show()
  useBtn:Show()
  deleteBtn:Show()
  local canEdit = true
  if checkSafetyCustomSkinEdit and not checkSafetyCustomSkinEdit() then
    canEdit = false
  end
  if canEdit then
    nameBkg:Show()
    name:Show()
  else
    nameBkg:Hide()
    name:Hide()
  end
  self:UpdateCellAuditStatus(cell, seatInfo)
end

function ArchiveUseActionView:UpdateCellAuditStatus(cell, seatInfo)
  local uploadBtn = self:GetChild("UploadBtn", cell)
  local auditText = self:GetChild("AuditText", cell)
  local violationsIcon = self:GetChild("ViolationsIcon", cell)
  local useBtnBg = self:GetChild("UseBtnBg", cell)
  useBtnBg:SetGray(false)
  if next(seatInfo.Motion) then
    for k, v in pairsByKeys(seatInfo.Motion) do
      if type(v) == "table" and v.ID then
        local status = self:GetUploadMotionFileStatus(v.ID)
        if status == self.define.seatStatus.audit_wait then
          uploadBtn:Show()
          auditText:Hide()
          break
        elseif status == self.define.seatStatus.audit_ing then
          auditText:Show()
        elseif status == self.define.seatStatus.audit_no then
          auditText:Hide()
          violationsIcon:Show()
          useBtnBg:SetGray(true)
          break
        end
      end
    end
  end
end

function ArchiveUseActionView:UpdateAddCell(addFrame, seatInfo)
  local addFrameDesc = self:GetChild("Desc", addFrame)
  addFrameDesc:SetText(GetS(20239, seatInfo.restNum or 0))
  addFrame:Show()
end

function ArchiveUseActionView:UpdateUnlockCell(unlockFrame, seatInfo)
  local Desc = self:GetChild("Desc", unlockFrame)
  local DescIcon = self:GetChild("DescIcon", unlockFrame)
  if seatInfo.seatConfig.CostType == 1 then
    DescIcon:SetTexUV("icon_bean")
  elseif seatInfo.seatConfig.CostType == 2 then
    DescIcon:SetTexUV("icon_coin")
  end
  Desc:SetText("x" .. seatInfo.seatConfig.Num or 999)
  unlockFrame:Show()
end

function ArchiveUseActionView:DetachAllActor()
  for k, v in pairs(self.actors) do
    if v and v.actorView and v.actorBodyId then
      v.actorView:detachActorBody()
    end
  end
  self.actors = {}
end

function ArchiveUseActionView:GetUploadMotionFileStatus(MotionID)
  if MotionID and string.len(MotionID) > 8 then
    local motionData = ARMotionCapture:IDGetMotionFileData(MotionID)
    if not motionData then
      return self.define.seatStatus.none
    end
    local selfUin = AccountManager:getUin()
    if motionData.AuthUin ~= selfUin then
      return self.define.seatStatus.none
    end
    if not motionData.check_state or motionData.check_state == MotionAudit_Status.ACT_CHECK_STATE.INIT or motionData.NeedUpload == true then
      return self.define.seatStatus.audit_wait
    end
    if ARMotionCapture:MotionIsViolations(motionData) then
      return self.define.seatStatus.audit_no
    elseif motionData.check_state == MotionAudit_Status.ACT_CHECK_STATE.REVIEWING then
      return self.define.seatStatus.audit_ing
    end
  end
  return self.define.seatStatus.none
end

function ArchiveUseActionView:UpdateActionVerifyView()
  local reviewerConfig = ARMotionCapture:GetReviewerConfig()
  if reviewerConfig and reviewerConfig.flag == 1 then
    self.actionVerify:SetText("\230\159\165\231\156\139\229\174\161\230\160\184", 10, 186, 29)
    self.actionVerify:Show()
  else
    self.actionVerify:Hide()
  end
end
