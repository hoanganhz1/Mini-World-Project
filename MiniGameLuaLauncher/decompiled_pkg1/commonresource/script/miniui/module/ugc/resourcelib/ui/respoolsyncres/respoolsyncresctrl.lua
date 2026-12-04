local ResPoolSyncResCtrl = Class("ResPoolSyncResCtrl", ClassList.UIBaseCtrl)

function ResPoolSyncResCtrl:Create(param)
  return ClassList.ResPoolSyncResCtrl.new(param)
end

function ResPoolSyncResCtrl:Init(param)
  self.super:Init(param)
end

function ResPoolSyncResCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function ResPoolSyncResCtrl:Refresh()
  self.super:Refresh()
  self:RefreshUI()
end

function ResPoolSyncResCtrl:Reset()
  self.super:Reset()
end

function ResPoolSyncResCtrl:FGUIHandleEvent(eventName)
end

function ResPoolSyncResCtrl:Close()
  if self.model.data.hasClose then
    return
  end
  self.model.data.hasClose = true
  GetInst("MiniUIManager"):CloseUI("ResPoolSyncResAutoGen")
end

function ResPoolSyncResCtrl:DetailCloseClick()
  self:Close()
  if self.model.data.closeCallBack then
    self.model.data.closeCallBack(true)
  end
end

function ResPoolSyncResCtrl:DetailBottomBtnOneClick()
  self:Close()
  if self.model.data.callBack1 then
    self.model.data.callBack1(true)
  end
end

function ResPoolSyncResCtrl:DetailBottomBtnTwoClick()
  self:Close()
  if self.model.data.callBack2 then
    self.model.data.callBack2(true)
  end
end

function ResPoolSyncResCtrl:DetailBottomBtnThreeClick()
  self:Close()
end

function ResPoolSyncResCtrl:DetailListItemRenderer(comp, index, obj)
  local itemData = self.model.data.data[index + 1]
  if itemData then
    self.view:ListItemRenderer(index, obj, itemData)
  end
end

function ResPoolSyncResCtrl:DetailListItemProvider(comp, index)
  local itemData = self.model.data.data[index + 1]
  return self.view:ListItemProvider(index, itemData)
end

function ResPoolSyncResCtrl:RefreshUI()
  self.model:PrepareData()
  self.view:RefreshUI(self.model.data.manageType, self.model.data.incomingParam)
  self.view:RefreshList(self.model.data.iconFormat, self.model.data.data)
end
