local raceDetailMainCtrl = Class("raceDetailMainCtrl", ClassList.UIBaseCtrl)

function raceDetailMainCtrl:Create(param)
  return ClassList.raceDetailMainCtrl.new(param)
end

function raceDetailMainCtrl:Init(param)
  self.super:Init(param)
end

function raceDetailMainCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.dropDownVisiable = false
  local dropDown = self.view.widgets.m_dropMenu:getDropdown()
  GetInst("MiniUIEventDispatcher"):addEventListener(dropDown, UIEventType_Enter, function(obj, context)
    self.dropDownVisiable = true
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(dropDown, UIEventType_Exit, function(obj, context)
    local dropBtn = self.view.widgets.m_dropMenu:getChild("button")
    if dropBtn then
      dropBtn:setSelected(false)
    end
    self.dropDownVisiable = false
  end)
  local IncomingData = self.model:getIncomingData()
  if IncomingData and IncomingData.raceId then
    local raceId = IncomingData.raceId
    
    local function callback(ret)
      if ret then
        if ret.code == ErrorCode.OK then
          if ret.data and ret.data.event then
            self.view:RefreshList(ret.data.event)
          end
        else
          ShowGameTips(ret.msg)
        end
      end
    end
    
    GetInst("RaceSystemServer"):GetEventConfig(raceId, callback)
  end
end

function raceDetailMainCtrl:Refresh()
  self.super:Refresh()
  self.view:RefreshList()
end

function raceDetailMainCtrl:Reset()
  self.super:Reset()
end

function raceDetailMainCtrl:FGUIHandleEvent(eventName)
end

function raceDetailMainCtrl:M_closeBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("raceDetailMainAutoGen")
end

function raceDetailMainCtrl:M_shareBtnClick(obj, context)
end

function raceDetailMainCtrl:M_dropMenuClick(obj, context)
  local dropBtn = self.view.widgets.m_dropMenu:getChild("button")
  if dropBtn then
    dropBtn:setSelected(self.dropDownVisiable)
  end
end

function raceDetailMainCtrl:M_dropMenuChanged(obj, context)
  local chooseIndex = self.view.widgets.m_dropMenu:getSelectedIndex()
  self.view:setSortDataByChooseIndex(chooseIndex)
end

function raceDetailMainCtrl:M_ctrBtnClick(obj, context)
  self.view:contributeWork()
end
