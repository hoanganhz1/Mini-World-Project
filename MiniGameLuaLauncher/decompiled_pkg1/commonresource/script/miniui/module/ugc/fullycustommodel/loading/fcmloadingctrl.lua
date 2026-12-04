local FCMLoadingCtrl = Class("FCMLoadingCtrl", ClassList.UIBaseCtrl)

function FCMLoadingCtrl:Create(param)
  return ClassList.FCMLoadingCtrl.new(param)
end

function FCMLoadingCtrl:Init(param)
  self.super:Init(param)
  self.define.DOWNLOAD = 1
  self.define.SAVE = 2
  self.define.failString = {
    GetS(12604),
    GetS(12609)
  }
  self.msgHandler = GetInst("UgcMsgHandler"):GetGameUI()
end

function FCMLoadingCtrl:Start()
  self.super:Start()
  self:RegisterEvents()
  self.view:InitView()
  if self.updateTimer then
    GetInst("MiniUIScheduler"):unreg(self.updateTimer)
    self.updateTimer = nil
  end
  self.updateTimer = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, function(dt)
    self:Update()
  end, 0.1, -1, 0, false)
end

function FCMLoadingCtrl:RegisterUIEvents()
end

function FCMLoadingCtrl:RegisterEvents()
  self.eventData = self:GetEvents()
  self.msgHandler:regByEventTab(self.eventData)
end

function FCMLoadingCtrl:UnRegisterEvents()
  self.msgHandler:unregByEventTab(self.eventData)
end

function FCMLoadingCtrl:GetEvents()
  local events = {
    [UgcGameUIDef.common.loading_run_progressbar] = function(eventName, params)
      if not self.model:GetIsBarRunning() then
        self:RunProgressBar()
      end
    end,
    [UgcGameUIDef.common.loading_stop_progressbar] = function(eventName, params)
      if self.model:GetIsBarRunning() then
        self:StopProgressBar()
      end
    end,
    [UgcGameUIDef.common.loading_set_timeout] = function(eventName, params)
      self:Timeout(params)
    end
  }
  return events
end

function FCMLoadingCtrl:Refresh()
  self.super:Refresh()
  if self.model and self.model:GetIncomingParam() then
    self.model:SetByKey("type", self.model:GetIncomingParam().type or 1)
  end
end

function FCMLoadingCtrl:Reset()
  self.super:Reset()
end

function FCMLoadingCtrl:OnRemove()
  if self.updateTimer then
    GetInst("MiniUIScheduler"):unreg(self.updateTimer)
    self.updateTimer = nil
  end
end

function FCMLoadingCtrl:FGUIHandleEvent(eventName)
end

function FCMLoadingCtrl:Update()
  if self.model:GetIsBarRunning() then
    if self.model:GetTick() == 0 then
      self.model:SetTick(os.time())
    end
    local value = self.model:GetBarValue()
    math.randomseed(tostring(os.time()):reverse():sub(1, 7))
    value = value + math.random(8, 18)
    if 100 <= value then
      self.view:SetBarValue(99)
      self.model:SetBarValue(99)
    else
      self.view:SetBarValue(value)
      self.model:SetBarValue(value)
    end
    if os.time() - self.model:GetTick() >= self.model:GetTimeOut() then
      self:Timeout()
    end
  else
    GetInst("MiniUIManager"):HideUI("FCMLoadingAutoGen")
  end
end

function FCMLoadingCtrl:Timeout(result)
  local type = self.model:GetByKey("type")
  self.model:SetIsBarRunning(false)
  ShowGameTips(self.define.failString[type])
  if type == self.define.SAVE and IsRoomClient() then
    local function func(re)
      if re == "left" then
        GetInst("UgcMsgHandler"):GetGameUI():dispatcher(UgcGameUIDef.common.loading_save_timeout)
      else
        local function exit(re)
          if re == "left" then
            FullyCustomModelMgr:clientSaveEditModelByResult(CLOSE_FCM_UI_ERR)
            
            GetInst("MiniUIManager"):CloseUI("FCMLoadingAutoGen")
            GetInst("MiniUIManager"):CloseUI("FCMEditorAutoGen")
            GetInst("MiniUIManager"):CloseUI("FCMSelectAutoGen")
          else
          end
        end
        
        MessageBox(5, GetS(12612), exit)
      end
    end
    
    if result then
      MessageBox(35, GetS(12610) .. "(" .. tostring(result) .. ")", func)
    else
      MessageBox(35, GetS(12610), func)
    end
    return
  end
  GetInst("MiniUIManager"):CloseUI("FCMLoadingAutoGen")
end

function FCMLoadingCtrl:RunProgressBar()
  self.model:SetTick(0)
  self.model:SetBarValue(0)
  self.view:UpdateBar(0, 0)
  self.view:OpenLoadingFrame(self.model:GetByKey("type"))
  self.model:SetIsBarRunning(true)
end

function FCMLoadingCtrl:StopProgressBar()
  self.model:SetBarValue(100)
  self.view:UpdateBar(446, 100)
end

function FCMLoadingCtrl:BarValueChanged()
  local value = this:GetValue()
  local width = math.floor(446 * (value / 100))
  self.view:UpdateBar(width, value)
end
