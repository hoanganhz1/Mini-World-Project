local ModsLibSelectorTempCtrl = Class("ModsLibSelectorTempCtrl", ClassList.UIBaseCtrl)

function ModsLibSelectorTempCtrl:Create(param)
  return ClassList.ModsLibSelectorTempCtrl.new(param)
end

function ModsLibSelectorTempCtrl:Init(param)
  self.define.cellcount = 30
  self.enableEscapeClose = true
end

function ModsLibSelectorTempCtrl:Start()
end

function ModsLibSelectorTempCtrl:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorResourceMainFrame")
  if ctrl and ctrl.ShowMask then
    ctrl:ShowMask(true, 0)
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain")
  if ctrl and ctrl.ShowOldUIMask then
    ctrl:ShowOldUIMask(true)
  end
  self.model:SetByKey("curCellIndex", 0)
  self:UpdateCellList()
end

function ModsLibSelectorTempCtrl:Reset()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorResourceMainFrame")
  if ctrl and ctrl.ShowMask then
    ctrl:ShowMask(false)
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain")
  if ctrl and ctrl.ShowOldUIMask then
    ctrl:ShowOldUIMask(false)
  end
end

function ModsLibSelectorTempCtrl:CloseBtnOnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  self:OnClose("cancel")
end

function ModsLibSelectorTempCtrl:UpdateCellList()
  local incomingParam = self.model:GetIncomingParam()
  local celldatalist = incomingParam and incomingParam.celldatalist or {}
  local hasNewBtn = incomingParam and incomingParam.hasNewBtn or false
  local SetIcon = incomingParam and incomingParam.SetIcon or nil
  local tempbtnName = incomingParam and incomingParam.tempbtnName or ""
  local curCellIndex = self.model:GetByKey("curCellIndex")
  self.view:UpdateCellList(celldatalist, curCellIndex, SetIcon, tempbtnName, hasNewBtn)
end

function ModsLibSelectorTempCtrl:CellOnClick()
  local index = this:GetClientID()
  local incomingParam = self.model:GetIncomingParam()
  local celldatalist = incomingParam and incomingParam.celldatalist or {}
  if celldatalist and celldatalist[index] then
    self.model:SetByKey("curCellIndex", index)
    UpdateTipsFrame(celldatalist[index].Name, 0)
    self:UpdateCellList()
  end
end

function ModsLibSelectorTempCtrl:OkBtnOnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  self:OnClose("ok")
end

function ModsLibSelectorTempCtrl:TempBtnOnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  self:OnClose("selecttemplate")
end

function ModsLibSelectorTempCtrl:NewBtnOnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  self:OnClose("new")
end

function ModsLibSelectorTempCtrl:OnClose(strType)
  local curCellIndex = 0
  if strType == "ok" then
    curCellIndex = self.model:GetByKey("curCellIndex") or 0
  else
  end
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.OnClose then
    incomingParam.OnClose(strType, curCellIndex)
  end
end
