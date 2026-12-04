local SelectorTempFrameCtrl = ClassEx("SelectorTempFrameCtrl", ClassList.UIBaseCtrl)

function SelectorTempFrameCtrl:Create(param)
  return ClassList.SelectorTempFrameCtrl.new(param)
end

function SelectorTempFrameCtrl:Init(param)
  self.define.countMax = 0
end

function SelectorTempFrameCtrl:Start()
end

function SelectorTempFrameCtrl:Refresh()
  self.view:RefreshUI(self.model)
end

function SelectorTempFrameCtrl:Reset()
end

function SelectorTempFrameCtrl:CloseBtnClicked()
  self:OnClose("cancel")
  GetInst("MiniUIManager"):CloseUI("SelectorTempFrameAutoGen")
end

function SelectorTempFrameCtrl:ItemListClickItem(context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local index = self.view.widgets.itemList:getChildIndex(item)
  index = index + 1
  local incomingParam = self.model:GetIncomingParam()
  if index == 1 then
    self.view.widgets.itemList:setSelectedIndex(-1)
    self:TempBtnOnClick()
    return
  elseif index == self.define.countMax and incomingParam.hasNewBtn then
    self.view.widgets.itemList:setSelectedIndex(-1)
    self:NewBtnOnClick()
    return
  else
    index = index - 1
  end
  local celldatalist = incomingParam and incomingParam.celldatalist or {}
  if celldatalist and celldatalist[index] then
    self.model:SetByKey("curCellIndex", index)
    UpdateTipsFrame(celldatalist[index].Name, 0)
  end
end

function SelectorTempFrameCtrl:OKBtnClicked()
  self:OnClose("ok")
  GetInst("MiniUIManager"):CloseUI("SelectorTempFrameAutoGen")
end

function SelectorTempFrameCtrl:TempBtnOnClick()
  self:OnClose("selecttemplate")
  GetInst("MiniUIManager"):CloseUI("SelectorTempFrameAutoGen")
end

function SelectorTempFrameCtrl:NewBtnOnClick()
  self:OnClose("new")
  GetInst("MiniUIManager"):CloseUI("SelectorTempFrameAutoGen")
end

function SelectorTempFrameCtrl:OnClose(strType)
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

function SelectorTempFrameCtrl:OnBgMaskClicked()
  self:CloseBtnClicked()
end
