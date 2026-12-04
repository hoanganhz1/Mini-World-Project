local FCMExampleCtrl = Class("FCMExampleCtrl", ClassList.UIBaseCtrl)

function FCMExampleCtrl:Create(param)
  return ClassList.FCMExampleCtrl.new(param)
end

function FCMExampleCtrl:Init(param)
  self.super:Init(param)
  self.param = param
  self.define.EXAMPLE_FRAME_DEFAULT_ACTION_ID = 0
  self.define.defaultExample = self:GetDefaultConfig()
  self.msgHandler = GetInst("UgcMsgHandler"):GetGameUI()
end

function FCMExampleCtrl:Start()
  self.super:Start()
  self:RegisterEvents()
  self.view:InitView()
end

function FCMExampleCtrl:GetDefaultConfig()
  local cfg = edit_fullycustommodel_config.example
  if cfg then
    return cfg
  else
    Log("error : edit_fullycustommodel_config.example is nil")
    return nil
  end
end

function FCMExampleCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
    self:CloseBtnClicked()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.confirmBtn, UIEventType_Click, function(obj, context)
    self:ConfirmBtnClicked()
  end)
end

function FCMExampleCtrl:RegisterEvents()
  self.eventData = self:GetEvents()
  self.msgHandler:regByEventTab(self.eventData)
end

function FCMExampleCtrl:UnRegisterEvents()
  self.msgHandler:unregByEventTab(self.eventData)
end

function FCMExampleCtrl:Refresh()
  self.super:Refresh()
end

function FCMExampleCtrl:Reset()
  self.super:Reset()
end

function FCMExampleCtrl:OnRemove()
  self:UnRegisterEvents()
end

function FCMExampleCtrl:GetEvents()
  local events = {
    [UgcGameUIDef.common.update_example_model] = function(eventName, params)
      local index = params.index
      self.view:UpdateExampleFrameModel(index)
      self.view.exampleName = self.view.define.defaultExample[self.view.exampleTabIndex].example[index][2]
    end
  }
  return events
end

function FCMExampleCtrl:FGUIHandleEvent(eventName)
end

function FCMExampleCtrl:CloseBtnClicked()
  GetInst("MiniUIManager"):CloseUI("FCMExampleAutoGen")
end

function FCMExampleCtrl:ConfirmBtnClicked()
  if self.view then
    self.view:ConfirmBtnClicked()
  end
end
