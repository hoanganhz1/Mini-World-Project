local HomeLandLoadingCtrl = Class("HomeLandLoadingCtrl", ClassList.UIBaseCtrl)

function HomeLandLoadingCtrl:Create(param)
  return ClassList.HomeLandLoadingCtrl.new(param)
end

function HomeLandLoadingCtrl:Init(param)
  self.startValue = 0.05
end

function HomeLandLoadingCtrl:Start()
  print("\231\172\172\228\184\128\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  self.startValue = 0.05
end

function HomeLandLoadingCtrl:Refresh()
  print("\230\175\143\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  self.startValue = 0.05
  self.tickStart = getServerTime()
  self.view:Refresh()
  if EnterHomeLandInfo.step == HomeLandInterativeStep.DOWNLOAD_MAP then
    self.view:ShowProgress(true)
    local value = self.startValue
    self.view:SetProgressValue(value)
    local strProgress = string.format("%d%%", math.ceil(100 * value))
    self.view:SetTips(GetS(16224) .. "....." .. strProgress)
  elseif EnterHomeLandInfo.step == HomeLandInterativeStep.UPLOAD_MAP then
    self.view:ShowProgress(true)
    local value = self.startValue
    self.view:SetProgressValue(value)
    local strProgress = string.format("%d%%", math.ceil(100 * value))
    self.view:SetTips(GetS(16260) .. "....." .. strProgress)
  else
    self.view:ShowProgress(false)
    self.view:SetTips(GetLoadingRandomTip())
  end
end

function HomeLandLoadingCtrl:Reset()
end

function HomeLandLoadingCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function HomeLandLoadingCtrl:CancelBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  EnterHomeLandInfo.step = HomeLandInterativeStep.DONE
  if IsInHomeLandMap() then
  elseif not IsMiniLobbyShown() then
    ShowMiniLobby()
  end
end

function HomeLandLoadingCtrl:Update()
  if not self.view.root:IsShown() then
    return
  end
  if EnterHomeLandInfo and EnterHomeLandInfo.step == HomeLandInterativeStep.WAIT_FOR_CHUNK_INIT and CurWorld and CurWorld:isGameMakerMode() and IsHomeLandChunkInitFinish() then
    local owid = CurWorld:getOWID()
    local specialId = SpecialHomeLandWorldID()
    if owid ~= tonumber(specialId) then
      EnterHomeLandInfo = {
        step = HomeLandInterativeStep.RELOAD_OWN_HOME_LAND
      }
      threadpool:work(function()
        threadpool:wait(1)
        ChangeGameModeBtn_OnClick()
        ExitHomeLandAndTurnToNextOperate()
      end)
    else
      EnterHomeLandInfo.step = HomeLandInterativeStep.DONE
      threadpool:work(function()
        threadpool:wait(1)
        HideHomeLandLoading()
        ChangeGameModeBtn_OnClick()
      end)
    end
    return
  end
  self.view:Update()
  self.startValue = math.min(0.99, self.startValue + 0.05)
  local timeNow = getServerTime()
  local passTime = timeNow - self.tickStart
  if 15 <= passTime then
    self:CancelBtnClicked()
    ShowGameTips(GetS(37), 3)
    return
  end
  if EnterHomeLandInfo.step == HomeLandInterativeStep.DOWNLOAD_MAP then
    local value = 0
    value = self.startValue
    self.view:SetProgressValue(value)
    local strProgress = string.format("%d%%", math.ceil(100 * value))
    self.view:SetTips(GetS(16224) .. "....." .. strProgress)
  elseif EnterHomeLandInfo.step == HomeLandInterativeStep.UPLOAD_MAP then
    local value = 0
    value = self.startValue
    self.view:SetProgressValue(value)
    local strProgress = string.format("%d%%", math.ceil(100 * value))
    self.view:SetTips(GetS(16260) .. "....." .. strProgress)
  end
end
