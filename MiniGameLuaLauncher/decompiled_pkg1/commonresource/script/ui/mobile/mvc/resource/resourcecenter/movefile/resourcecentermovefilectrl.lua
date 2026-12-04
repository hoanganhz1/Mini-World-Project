local ResourceCenterMoveFileCtrl = Class("ResourceCenterMoveFileCtrl", ClassList.UIBaseCtrl)

function ResourceCenterMoveFileCtrl:Create(param)
  return ClassList.ResourceCenterMoveFileCtrl.new(param)
end

function ResourceCenterMoveFileCtrl:Init(param)
  self.define.current_show_resources = {}
  self.define.agree_checked = false
end

function ResourceCenterMoveFileCtrl:Start()
end

function ResourceCenterMoveFileCtrl:Refresh()
  self.define.incomingParam = self.model:GetIncomingParam()
  self.define.agree_checked = true
  self.model:ReloadResources()
  self.view:ReloadResourceList()
  self.view:InitLayout()
  self.view:UpdateConfirmBtnState()
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(true)
  end
end

function ResourceCenterMoveFileCtrl:Reset()
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
end

function ResourceCenterMoveFileCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function ResourceCenterMoveFileCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ResourceCenterMoveFileCtrl:ConfirmBtnClicked(...)
  self:CloseBtnClicked()
  if self.define.incomingParam.uitype == ResourceCenterMoveFileUIType.MoveFile then
    self.define.incomingParam.callback(self.define.incomingParam)
  elseif self.define.incomingParam.uitype == ResourceCenterMoveFileUIType.UploadFile then
    if not self.define.agree_checked then
      return
    end
    self.define.incomingParam.callback(self.define.incomingParam.resourceData)
    local cInterface = GetInst("CreationCenterInterface")
    if cInterface then
      cInterface:SubmibTaskFinish(TaskTypeEnum.Type3, {modType = 1})
    end
  elseif self.define.incomingParam.uitype == ResourceCenterMoveFileUIType.DeleteFile then
    self.define.incomingParam.callback(self.define.incomingParam.resourceData)
  elseif self.define.incomingParam.uitype == ResourceCenterMoveFileUIType.DeleteAttention then
    self.define.incomingParam.callback(self.define.incomingParam.resourceData)
  elseif self.define.incomingParam.uitype == ResourceCenterMoveFileUIType.CancelUploadFile then
    self.define.incomingParam.callback(self.define.incomingParam.resourceData)
  elseif self.define.incomingParam.uitype == ResourceCenterMoveFileUIType.CancelUploadAttention then
    self.define.incomingParam.callback(self.define.incomingParam.resourceData)
  elseif self.define.incomingParam.uitype == ResourceCenterMoveFileUIType.UploadAttention then
    self.define.incomingParam.callback(self.define.incomingParam.resourceData)
  elseif self.define.incomingParam.uitype == ResourceCenterMoveFileUIType.OldVersionFile then
    self.define.incomingParam.callback(self.define.incomingParam.resourceData)
  elseif self.define.incomingParam.uitype == ResourceCenterMoveFileUIType.LimitMove then
  end
  reLoadBackPackDevDef = true
  OnChangeResourceData()
end

function ResourceCenterMoveFileCtrl:ResourceListUpdateCellInfo(tableView, index)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", "ResourceCenterMoveFileResource" .. uiidx, "ResourceCenterMoveFileGridTemplate", "ResourceCenterMoveFileResourceBox")
    cell:Show()
  else
    cell:Show()
  end
  self.view:UpdateGrid(cell, index + 1)
  return cell
end

function ResourceCenterMoveFileCtrl:ResourceListGetCellCount(tableView)
  local gridNum = #self.define.current_show_resources
  return gridNum
end

function ResourceCenterMoveFileCtrl:ResourceListGetCellSize(tableView, index)
  local colidx = index % 9
  return 15 + colidx * 85, 7, 78, 78
end

function ResourceCenterMoveFileCtrl:ResourceListRecycleCell(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ResourceCenterMoveFileCtrl:AgreementTipsOnClick()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(3838),
    textContent = GetS(16137)
  })
end

function ResourceCenterMoveFileCtrl:AgreementClicked()
  self.view:InvertAgreement()
end
