local module_resCtrl = Class("module_resCtrl", ClassList.UIBaseCtrl)

function module_resCtrl:Create(param)
  return ClassList.module_resCtrl.new(param)
end

function module_resCtrl:Init(param)
  self.super:Init(param)
  self.define = param
end

function module_resCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:SetFrameLevel(5)
  self.view.root:makeFullScreen()
end

function module_resCtrl:Refresh()
  self.super:Refresh()
  MiniLog("module_resCtrl:Refresh()")
end

function module_resCtrl:Reset()
  self.super:Reset()
end

function module_resCtrl:Remove()
  self.super:Reset()
end

function module_resCtrl:FGUIHandleEvent(eventName)
end

function module_resCtrl:Frame3TitleBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("module_resAutoGen", true)
end

function module_resCtrl:Item_listItemRenderer(comp, idx, obj)
  self.view:InitListItem(comp, idx, obj)
end
