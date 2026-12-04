local ResItemTipsCtrl = ClassEx("ResItemTipsCtrl", ClassList.UIBaseCtrl)

function ResItemTipsCtrl:Create(param)
  return ClassList.ResItemTipsCtrl.new(param)
end

function ResItemTipsCtrl:Init(param)
  self.super:Init(param)
  self.msgHandler = GetInst("SceneEditorMsgHandler")
end

function ResItemTipsCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function ResItemTipsCtrl:Refresh()
  self.super:Refresh()
  self.m_events = self:GetEvents()
  self.msgHandler:regByEventTab(self.m_events)
  self.view:RefreshUI(self.model:getIncomingParam())
end

function ResItemTipsCtrl:Reset()
  self.super:Reset()
  self.msgHandler:unregByEventTab(self.m_events)
end

function ResItemTipsCtrl:GetEvents()
  local events = {
    [SceneEditorResourceDef.event.resource_item_tips_close] = function(eventName, param)
      self:Close()
    end
  }
  return events
end

function ResItemTipsCtrl:Close()
  GetInst("MiniUIManager"):CloseUI("ResItemTipsAutoGen")
end

function ResItemTipsCtrl:SetTipsPos(note)
  self.view:SetTipsPos(note)
end

function ResItemTipsCtrl:GetTipsIcon()
  return self.view:GetIcon()
end

function ResItemTipsCtrl:BtnCloseClick()
  self:Close()
end

function ResItemTipsCtrl:FGUIHandleEvent(eventName)
end
