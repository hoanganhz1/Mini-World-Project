local ResPoolManageResCtrl = Class("ResPoolManageResCtrl", ClassList.UIBaseCtrl)

function ResPoolManageResCtrl:Create(param)
  return ClassList.ResPoolManageResCtrl.new(param)
end

function ResPoolManageResCtrl:Init(param)
  self.super:Init(param)
end

function ResPoolManageResCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function ResPoolManageResCtrl:Refresh()
  self.super:Refresh()
  self:RefreshUI()
end

function ResPoolManageResCtrl:Reset()
  self.super:Reset()
end

function ResPoolManageResCtrl:FGUIHandleEvent(eventName)
end

function ResPoolManageResCtrl:Close()
  if self.model.data.hasClose then
    return
  end
  self.model.data.hasClose = true
  GetInst("MiniUIManager"):CloseUI("ResPoolManageResAutoGen")
end

function ResPoolManageResCtrl:DetailCloseClick()
  if self.model.data.manageType == SceneEditorResourceDef.manage.move then
  end
  self:Close()
end

function ResPoolManageResCtrl:DetailBottomCheckBtnClick()
  self.model.data.check = not self.model.data.check
  self.view:RefreshCheckBtn(self.model.data.check)
end

function ResPoolManageResCtrl:DetailBottomBtnOKClick()
  if self.model.data.manageType == SceneEditorResourceDef.manage.move then
    if self.model.data.callBack then
      self.model.data.callBack(true)
    end
  elseif self.model.data.manageType == SceneEditorResourceDef.manage.UploadAttention then
    self:Close()
    if self.model.data.callBack then
      self.model.data.callBack(true)
    end
    return
  elseif self.model.data.manageType == SceneEditorResourceDef.manage.OldVersionFile then
    if self.model.data.callBack then
      self.model.data.callBack(true)
    end
  elseif self.model.data.manageType == SceneEditorResourceDef.manage.upload then
    if not self.model.data.check then
      return
    end
    self:Close()
    if self.model.data.callBack then
      self.model.data.callBack(true)
    end
    return
  elseif self.model.data.manageType == SceneEditorResourceDef.manage.cancelUpload then
    self:Close()
    if self.model.data.callBack then
      self.model.data.callBack(true)
    end
    return
  elseif self.model.data.manageType == SceneEditorResourceDef.manage.cancelUploadAttention then
    self:Close()
    if self.model.data.callBack then
      self.model.data.callBack(true)
    end
    return
  elseif self.model.data.manageType == SceneEditorResourceDef.manage.delete then
    self:Close()
    if self.model.data.callBack then
      self.model.data.callBack(true)
    end
    return
  end
  self:Close()
end

function ResPoolManageResCtrl:DetailBottomBtnCancelClick()
  if self.model.data.manageType == SceneEditorResourceDef.manage.move then
  end
  self:Close()
end

function ResPoolManageResCtrl:DetailRuleBtnClick()
  getglobal("CommonHelpFrame1TitleName"):SetText(GetS(3838))
  getglobal("CommonHelpFrame1BoxContent"):SetText(GetS(16137), 61, 69, 70)
  getglobal("CommonHelpFrame1"):Show()
end

function ResPoolManageResCtrl:DetailListItemRenderer(comp, index, obj)
  local itemData = self.model.data.data[index + 1]
  if itemData then
    self.view:ListItemRenderer(index, obj, itemData)
  end
end

function ResPoolManageResCtrl:DetailListItemProvider(comp, index)
  local itemData = self.model.data.data[index + 1]
  return self.view:ListItemProvider(index, itemData)
end

function ResPoolManageResCtrl:RefreshUI()
  self.model:PrepareData()
  self.view:RefreshUI(self.model.data.manageType, self.model.data.incomingParam)
  self.view:RefreshCheckBtn(self.model.data.check)
  self.view:RefreshList(self.model.data.iconFormat, self.model.data.data)
end
