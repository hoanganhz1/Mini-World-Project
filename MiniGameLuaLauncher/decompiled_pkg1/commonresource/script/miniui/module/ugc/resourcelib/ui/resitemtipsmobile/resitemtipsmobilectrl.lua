local ResItemTipsMobileCtrl = Class("ResItemTipsMobileCtrl", ClassList.UIBaseCtrl)

function ResItemTipsMobileCtrl:Create(param)
  return ClassList.ResItemTipsMobileCtrl.new(param)
end

function ResItemTipsMobileCtrl:Init(param)
  self.super:Init(param)
  self.msgHandler = GetInst("SceneEditorMsgHandler")
end

function ResItemTipsMobileCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function ResItemTipsMobileCtrl:Refresh()
  self.super:Refresh()
  self.m_events = self:GetEvents()
  self.msgHandler:regByEventTab(self.m_events)
  self.view:RefreshUI(self.model:getIncomingParam())
end

function ResItemTipsMobileCtrl:Reset()
  self.super:Reset()
  self.msgHandler:unregByEventTab(self.m_events)
end

function ResItemTipsMobileCtrl:GetEvents()
  local events = {
    [SceneEditorResourceDef.event.resource_item_tips_close] = function(eventName, param)
      self:Close()
    end
  }
  return events
end

function ResItemTipsMobileCtrl:Close()
  GetInst("MiniUIManager"):CloseUI("ResItemTipsMobileAutoGen")
end

function ResItemTipsMobileCtrl:GetTipsIcon()
  return self.view:GetIcon()
end

function ResItemTipsMobileCtrl:BtnEmptyClick()
  self:Close()
end

function ResItemTipsMobileCtrl:TipsBtnCloseClick()
  self:Close()
end
