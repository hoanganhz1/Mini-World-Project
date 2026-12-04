local BlueprintItemCtrl = Class("BlueprintItemCtrl", ClassList.UIBaseCtrl)

function BlueprintItemCtrl:Create(param)
  return ClassList.BlueprintItemCtrl.new(param)
end

function BlueprintItemCtrl:Init(param)
  self.super:Init(param)
end

function BlueprintItemCtrl:Start()
  self.super:Start()
  self:RegisterEvents()
  self.view:InitView()
end

function BlueprintItemCtrl:RegisterEvents()
  self.eventData = self:GetEvents()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self.eventData)
end

function BlueprintItemCtrl:UnRegisterEvents()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self.eventData)
end

function BlueprintItemCtrl:GetEvents()
  local events = {
    [SceneEditorUIDef.common.fresh_blueprint_item_view] = function(eventName, params)
      self.view:FreshView(params)
    end
  }
  return events
end

function BlueprintItemCtrl:Refresh()
  self.super:Refresh()
end

function BlueprintItemCtrl:Reset()
  self.super:Reset()
end

function BlueprintItemCtrl:Remove()
  self.super:Reset()
end

function BlueprintItemCtrl:FGUIHandleEvent(eventName)
end
