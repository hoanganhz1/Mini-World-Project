local FullyCustomModelLoadingCtrl = Class("FullyCustomModelLoadingCtrl", ClassList.UIBaseCtrl)

function FullyCustomModelLoadingCtrl:Create(param)
  return ClassList.FullyCustomModelLoadingCtrl.new(param)
end

function FullyCustomModelLoadingCtrl:Init(param)
  self.define.DOWNLOAD = 1
  self.define.SAVE = 2
  self.define.failString = {
    GetS(12604),
    GetS(12609)
  }
end

function FullyCustomModelLoadingCtrl:Start()
end

function FullyCustomModelLoadingCtrl:Refresh()
  self.model:SetByKey("type", self.model:GetIncomingParam().type or 1)
end

function FullyCustomModelLoadingCtrl:Reset()
end

function FullyCustomModelLoadingCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function FullyCustomModelLoadingCtrl:Update()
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
  elseif getglobal("FullyCustomModelLoading"):IsShown() then
    GetInst("UIManager"):Hide("FullyCustomModelLoading")
  end
end

function FullyCustomModelLoadingCtrl:Timeout(result)
  local type = self.model:GetByKey("type")
  self.model:SetIsBarRunning(false)
  ShowGameTips(self.define.failString[type])
  if type == self.define.SAVE and IsRoomClient() then
    local function func(re)
      if re == "left" then
        if getglobal("FullyCustomModelEditorSaveFrame"):IsShown() then
          GetInst("UIManager"):GetCtrl("FullyCustomModelEditor"):SaveFrameConfirmBtnClicked()
        else
          GetInst("UIManager"):GetCtrl("FullyCustomModelEditor"):CloseBtnClicked()
        end
      else
        local function exit(re)
          if re == "left" then
            FullyCustomModelMgr:clientSaveEditModelByResult(CLOSE_FCM_UI_ERR)
            
            GetInst("UIManager"):Close("FullyCustomModelLoading")
            GetInst("UIManager"):Close("FullyCustomModelEditor")
            GetInst("UIManager"):Close("FullyCustomModelSelect")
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
  GetInst("UIManager"):Close("FullyCustomModelLoading")
end

function FullyCustomModelLoadingCtrl:RunProgressBar()
  self.model:SetTick(0)
  self.model:SetBarValue(0)
  self.view:UpdateBar(0, 0)
  self.view:OpenLoadingFrame(self.model:GetByKey("type"))
  self.model:SetIsBarRunning(true)
end

function FullyCustomModelLoadingCtrl:StopProgressBar()
  self.model:SetBarValue(100)
  self.view:UpdateBar(446, 100)
end

function FullyCustomModelLoadingCtrl:BarValueChanged()
  local value = this:GetValue()
  local width = math.floor(446 * (value / 100))
  self.view:UpdateBar(width, value)
end
