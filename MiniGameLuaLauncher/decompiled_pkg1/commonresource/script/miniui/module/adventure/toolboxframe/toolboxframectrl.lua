local ToolBoxFrameCtrl = Class("ToolBoxFrameCtrl", ClassList.UIBaseCtrl)

function ToolBoxFrameCtrl:Create(param)
  return ClassList.ToolBoxFrameCtrl.new(param)
end

function ToolBoxFrameCtrl:Init(param)
  self.super:Init(param)
end

function ToolBoxFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function ToolBoxFrameCtrl:Refresh()
  self.super:Refresh()
end

function ToolBoxFrameCtrl:Reset()
  self.super:Reset()
end

function ToolBoxFrameCtrl:Remove()
  self.super:Reset()
end

function ToolBoxFrameCtrl:FGUIHandleEvent(eventName)
end

function ToolBoxFrameCtrl:UpdateMainList(count)
  if not self.m_curList then
    return
  end
  GetInst("MiniUIComponents"):setCallback(self.m_curList, "GList.itemRenderer", function(comp, idx, obj)
    if self.MainListItemRenderer then
      self:MainListItemRenderer(comp, idx, obj)
    end
  end)
  self.m_curList:setMovePass(true)
  self.m_curList:setNumItems(count)
end
