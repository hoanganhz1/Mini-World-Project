local TeachingEventHandler = Class("TeachingEventHandler")
local instance

function TeachingEventHandler:GetInst()
  if instance == nil then
    instance = ClassList.TeachingEventHandler.instance()
  end
  return instance
end

function TeachingEventHandler:Init()
  self.eventFunc = {}
  self.handlers = {}
  self:InitHandlers()
end

function TeachingEventHandler:InitHandlers()
  self:regByEventTab(self:GetEvents())
end

function TeachingEventHandler:ClearUp()
  self.eventFunc = {}
  for _, handler in ipairs(self.handlers) do
    handler:OnExit()
  end
  self.handlers = {}
end

function TeachingEventHandler:GetEvents()
  local events = {
    [TeachingDef.ui_event.send_teaching_message] = function(eventName, data)
      if AccountManager and AccountManager:getMultiPlayer() > 0 then
        return
      end
      GetInst("TeachingMessagesData"):CheckMessageVersion(data)
      if data.autoShow and data.autoShow == 1 then
        GetInst("TeachingMessagesData"):AddMessage(data)
        GetInst("TeachingMessagesData"):SetOnShowMessageData(data)
        threadpool:delay(5, function()
          self:ShowMessageDlg({
            msgtype = TeachingDef.message_type.teachFrame
          })
          self:HideMessageDlgByTime(data.showTime)
        end)
      else
        local result = GetInst("TeachingMessagesData"):IsShowMessage(data)
        if result == 1 then
          local addResult = GetInst("TeachingMessagesData"):AddMessage(data)
          if addResult then
            GetInst("TeachingMessagesData"):SetOnShowMessageData(data)
            self:ShowMessageDlg({
              msgtype = TeachingDef.message_type.frame
            })
            self:HideMessageDlgByTime(data.showTime)
          end
        elseif result == 2 then
          local addResult = GetInst("TeachingMessagesData"):AddMessage(data)
          if addResult then
            GetInst("TeachingMessagesData"):SetOnShowMessageData(data)
            self:ShowMessageDlg({
              msgtype = TeachingDef.message_type.frame
            })
            self:HideMessageDlgByTime(data.showTime)
            if data.showCount then
              GetInst("TeachingMessagesData"):SaveMessageLocalData(data.id, data, data.showCount + 1)
            else
              GetInst("TeachingMessagesData"):SaveMessageLocalData(data.id, data, 1)
            end
          end
        else
          if result == nil then
            GetInst("TeachingMessagesData"):AddMessage(data)
          else
          end
        end
      end
    end,
    [TeachingDef.ui_event.hide_message_frame] = function(eventName)
      self:HideMessageDlg()
    end,
    [TeachingDef.ui_event.hide_message_frame_with_recover] = function(eventName, isRecover)
      GetInst("TeachingMessagesData"):SetTeachingMessageRecover(isRecover)
      self:HideMessageDlg()
    end,
    [TeachingDef.ui_event.recover_message_frame] = function(eventName)
      local isRecover = GetInst("TeachingMessagesData"):GetTeachingMessageRecover()
      if isRecover then
        local messageType = GetInst("TeachingMessagesData"):GetLastShowMessageType()
        self:ShowMessageDlg(messageType)
        if GetInst("TeachingMessagesData"):GetOnShowMessageData() and GetInst("TeachingMessagesData"):GetOnShowMessageData().showTime then
          self:HideMessageDlgByTime(GetInst("TeachingMessagesData"):GetOnShowMessageData().showTime)
        end
        GetInst("TeachingMessagesData"):SetTeachingMessageRecover(false)
      end
    end,
    [TeachingDef.data_event.save_teaching_data] = function(eventName)
      self:SaveTeachingData()
    end,
    [TeachingDef.data_event.recover_teaching_data] = function(eventName)
      self:RecoverTeachingDlgPage()
    end,
    [TeachingDef.data_event.shield_local_message] = function(eventName)
      self:ShieldLocalMessage()
    end,
    [TeachingDef.data_event.cancel_shield_local_message] = function(eventName)
      self:CancelShieldLocalMessage()
    end,
    [TeachingDef.ui_event.send_create_world_templete_message] = function(eventName)
      if AccountManager and AccountManager:getMultiPlayer() > 0 then
        return
      end
      local data = GetInst("TeachingMessagesData"):GetTempleteTeachingMessageData()
      if data then
        GetInst("TeachingMessagesData"):CheckMessageVersion(data)
        if data.autoShow and data.autoShow == 1 then
          if data.openStatus and data.openStatus == 1 then
            return
          end
          GetInst("TeachingMessagesData"):AddMessage(data)
          GetInst("TeachingMessagesData"):SetOnShowMessageData(data)
          threadpool:delay(5, function()
            self:ShowMessageDlg({
              msgtype = TeachingDef.message_type.teachFrame
            })
            self:HideMessageDlgByTime(data.showTime)
          end)
        else
          local result = GetInst("TeachingMessagesData"):IsShowMessage(data)
          local addResult = GetInst("TeachingMessagesData"):AddMessage(data)
          if data.openStatus and data.openStatus == 1 then
            return
          end
          if result == 1 then
            if not addResult then
              if GetInst("TeachingMessagesData"):PutMessageToTop(data.id) then
                GetInst("TeachingMessagesData"):SetOnShowMessageData(data)
                self:ShowMessageDlg({
                  msgtype = TeachingDef.message_type.frame
                })
                self:HideMessageDlgByTime(data.showTime)
              end
            else
              GetInst("TeachingMessagesData"):SetOnShowMessageData(data)
              self:ShowMessageDlg({
                msgtype = TeachingDef.message_type.frame
              })
              self:HideMessageDlgByTime(data.showTime)
            end
          elseif result == 2 then
            if not addResult then
              if GetInst("TeachingMessagesData"):PutMessageToTop(data.id) then
                GetInst("TeachingMessagesData"):SetOnShowMessageData(data)
                self:ShowMessageDlg({
                  msgtype = TeachingDef.message_type.frame
                })
                self:HideMessageDlgByTime(data.showTime)
                if data.showCount then
                  GetInst("TeachingMessagesData"):SaveMessageLocalData(data.id, data, data.showCount + 1)
                else
                  GetInst("TeachingMessagesData"):SaveMessageLocalData(data.id, data, 1)
                end
              end
            else
              GetInst("TeachingMessagesData"):SetOnShowMessageData(data)
              self:ShowMessageDlg({
                msgtype = TeachingDef.message_type.frame
              })
              self:HideMessageDlgByTime(data.showTime)
              if data.showCount then
                GetInst("TeachingMessagesData"):SaveMessageLocalData(data.id, data, data.showCount + 1)
              else
                GetInst("TeachingMessagesData"):SaveMessageLocalData(data.id, data, 1)
              end
            end
          else
            if result == nil then
            else
            end
          end
        end
      end
    end
  }
  return events
end

function TeachingEventHandler:SaveTeachingData()
  if GetInst("MiniUIManager"):IsShown("TeachingAutoGen") then
    local teachingCtrl = GetInst("MiniUIManager"):GetCtrl("Teaching")
    if teachingCtrl then
      GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.video_event.pause_video_event)
      local pageData = teachingCtrl:GetCurrentPageData()
      local pos = teachingCtrl:GetDlgPos()
      local saveData = {}
      saveData.pageData = pageData
      saveData.isRecover = true
      saveData.pos = pos
      saveData.dlgSize = teachingCtrl:GetDlgSizeType()
      GetInst("TeachingMessagesData"):SaveTeachingMessageData(saveData)
    end
  end
end

function TeachingEventHandler:RecoverTeachingDlgPage()
  local saveData = GetInst("TeachingMessagesData"):GetTeachingMessageData()
  if saveData and saveData.isRecover then
    if not GetInst("MiniUIManager"):IsShown("TeachingAutoGen") then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/ugc_videoplayer"
      })
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/ugc_teaching"
      })
      GetInst("MiniUIManager"):OpenUI("teachingsystemui", "miniui/miniworld/ugc_teaching", "TeachingAutoGen")
      local teachingCtrl = GetInst("MiniUIManager"):GetCtrl("Teaching")
      if teachingCtrl then
        teachingCtrl:RecoverTeachingDlg(saveData)
        GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.video_event.fast_forward, saveData.pageData.currentVideoTime)
      end
    else
      local teachingCtrl = GetInst("MiniUIManager"):GetCtrl("Teaching")
      if teachingCtrl then
        teachingCtrl:RecoverTeachingDlg(saveData)
        GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.video_event.fast_forward, saveData.pageData.currentVideoTime)
      end
    end
    saveData.isRecover = false
    GetInst("TeachingMessagesData"):SaveTeachingMessageData(saveData)
  end
end

function TeachingEventHandler:HideMessageDlg()
  local teachingCtrl = GetInst("MiniUIManager"):GetCtrl("TeachingMessage")
  if teachingCtrl then
    teachingCtrl:CloseTeachingUI()
  end
end

function TeachingEventHandler:HideMessageDlgByTime(time)
  local teachingCtrl = GetInst("MiniUIManager"):GetCtrl("TeachingMessage")
  if teachingCtrl then
    teachingCtrl:HideMessageFrameByTime(time)
  end
end

function TeachingEventHandler:ShowMessageDlg(messageType)
  if GetInst("MiniUIManager"):IsShown("SceneEditorMainframeAutoGen") then
    self:InitTeachingMessageDlg("SceneEditorMainframe", 8, messageType)
  end
  if GetInst("MiniUIManager"):IsShown("VisualCodeMainViewAutoGen") then
    self:InitTeachingMessageDlg("VisualCodeMainView", 8, messageType)
  end
end

function TeachingEventHandler:InitTeachingMessageDlg(UIName, offsetY, messageType)
  local uiCtrl = GetInst("MiniUIManager"):GetCtrl(UIName)
  if uiCtrl then
    if not GetInst("MiniUIManager"):IsShown("TeachingMessageAutoGen") then
      local frameParam = {}
      frameParam.strata = FS_MEDIUM
      frameParam.level = 13
      frameParam.disableOperateUI = true
      if UIName == "VisualCodeMainView" then
        frameParam.from = "visualCode"
      end
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/ugc_teaching"
      })
      GetInst("MiniUIManager"):OpenUI("teachingmessage", "miniui/miniworld/ugc_teaching", "TeachingMessageAutoGen", frameParam)
      local teachingCtrl = GetInst("MiniUIManager"):GetCtrl("TeachingMessage")
      if teachingCtrl then
        local btnParent, questionBtn = uiCtrl.view:GetQuestionBtnAndParent()
        if questionBtn and btnParent then
          local pos = questionBtn:getPosition()
          local worldPos = btnParent:localToGlobal(pos)
          local size = questionBtn:getSize()
          if UIName == "VisualCodeMainView" then
            teachingCtrl:SetMessageFramePos(worldPos.x + 4, worldPos.y)
          else
            teachingCtrl:SetMessageFramePos(worldPos.x + size.width + 4, worldPos.y - offsetY)
          end
          if messageType.msgtype == TeachingDef.message_type.frame then
            teachingCtrl:ShowMessageFrame(GetInst("TeachingMessagesData"):GetOnShowMessageData())
          elseif messageType.msgtype == TeachingDef.message_type.page then
            teachingCtrl:ShowMessagePage(messageType.isShowTips)
          elseif messageType.msgtype == TeachingDef.message_type.teachFrame then
            teachingCtrl:ShowMessageFrameDlg(GetInst("TeachingMessagesData"):GetOnShowMessageData())
          end
        end
      end
    else
      GetInst("MiniUIManager"):CloseUI("TeachingMessageAutoGen")
      local frameParam = {}
      frameParam.disableOperateUI = true
      frameParam.strata = FS_MEDIUM
      frameParam.level = 13
      if UIName == "VisualCodeMainView" then
        frameParam.from = "visualCode"
      end
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/ugc_teaching"
      })
      GetInst("MiniUIManager"):OpenUI("teachingmessage", "miniui/miniworld/ugc_teaching", "TeachingMessageAutoGen", frameParam)
      local teachingCtrl = GetInst("MiniUIManager"):GetCtrl("TeachingMessage")
      if teachingCtrl then
        local btnParent, questionBtn = uiCtrl.view:GetQuestionBtnAndParent()
        if questionBtn and btnParent then
          local pos = questionBtn:getPosition()
          local worldPos = btnParent:localToGlobal(pos)
          local size = questionBtn:getSize()
          teachingCtrl:SetMessageFramePos(worldPos.x + size.width + 4, worldPos.y - offsetY)
          if messageType.msgtype == TeachingDef.message_type.frame then
            teachingCtrl:ShowMessageFrame(GetInst("TeachingMessagesData"):GetOnShowMessageData())
          elseif messageType.msgtype == TeachingDef.message_type.page then
            teachingCtrl:ShowMessagePage(messageType.isShowTips)
          elseif messageType.msgtype == TeachingDef.message_type.teachFrame then
            teachingCtrl:ShowMessageFrameDlg(GetInst("TeachingMessagesData"):GetOnShowMessageData())
          end
        end
      end
    end
  end
end

function TeachingEventHandler:ShieldLocalMessage()
  GetInst("TeachingMessagesData"):SetShieldStatus(true)
  GetInst("TeachingMessagesData"):ClearLocalMessageData()
end

function TeachingEventHandler:CancelShieldLocalMessage()
  GetInst("TeachingMessagesData"):SetShieldStatus(false)
end

function TeachingEventHandler:regEvent(eventName, callFunc)
  local tmpTab = self.eventFunc[eventName] or {}
  for _, value in ipairs(tmpTab) do
    if value == callFunc then
      return
    end
  end
  table.insert(tmpTab, callFunc)
  self.eventFunc[eventName] = tmpTab
end

function TeachingEventHandler:unRegEvent(eventName, callFunc)
  local tmpTab = self.eventFunc[eventName] or {}
  for index, value in ipairs(tmpTab) do
    if value == callFunc then
      table.remove(tmpTab, index)
      break
    end
  end
end

function TeachingEventHandler:regByEventTab(eventKeyAndCallBackTab)
  for key, value in pairs(eventKeyAndCallBackTab or {}) do
    self:regEvent(key, value)
  end
end

function TeachingEventHandler:unregByEventTab(eventKeyAndCallBackTab)
  for key, value in pairs(eventKeyAndCallBackTab or {}) do
    self:unRegEvent(key, value)
  end
end

function TeachingEventHandler:dispatcher(eventName, ...)
  if eventName == nil then
    print("event is nil,", debug.traceback())
    return
  end
  local tarTab = self.eventFunc[eventName] or {}
  for _, callFunc in ipairs(tarTab) do
    callFunc(eventName, ...)
  end
end

function TeachingEventHandler:delayDispatcher(eventName, ...)
  if eventName == nil then
    print("event is nil,", debug.traceback())
    return
  end
  local a = {
    ...
  }
  threadpool:work(function()
    threadpool:wait(0)
    local tarTab = self.eventFunc[eventName] or {}
    for _, callFunc in ipairs(tarTab) do
      callFunc(eventName, a[1], a[2], a[3], a[4], a[5])
    end
  end)
end
