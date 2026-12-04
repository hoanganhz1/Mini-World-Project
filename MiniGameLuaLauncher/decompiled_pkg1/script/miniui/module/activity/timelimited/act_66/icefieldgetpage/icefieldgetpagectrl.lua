local IceFieldGetPageCtrl = Class("IceFieldGetPageCtrl", ClassList.UIBaseCtrl)

function IceFieldGetPageCtrl:Create(param)
  return ClassList.IceFieldGetPageCtrl.new(param)
end

function IceFieldGetPageCtrl:Init(param)
  self.super:Init(param)
end

function IceFieldGetPageCtrl:Start()
  self.super:Start()
  self.view:InitView()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.click, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("IceFieldGetPageAutoGen")
  end)
end

function IceFieldGetPageCtrl:Refresh()
  self.super:Refresh()
  self:RefreshView()
end

function IceFieldGetPageCtrl:RefreshView()
  if GetInst("MiniUIManager"):IsShown("IceFieldGetPageAutoGen") then
    local awards = self.model:GetIncomingParam()
    self.view.widgets.list_props:setNumItems(#awards)
  end
end

function IceFieldGetPageCtrl:List_propsItemRenderer(comp, idx, obj)
  idx = idx + 1
  local award = {}
  local awards = self.model:GetIncomingParam()
  self.view:List_propsItemRenderer(comp, idx, obj, awards[idx])
end

function IceFieldGetPageCtrl:Reset()
  self.super:Reset()
end

function IceFieldGetPageCtrl:Remove()
  self.super:Reset()
end

function IceFieldGetPageCtrl:FGUIHandleEvent(eventName)
end

function IceFieldGetPageCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("IceFieldGetPageAutoGen")
end
