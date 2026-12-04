local RewardTipsFrameCtrl = Class("RewardTipsFrameCtrl", ClassList.UIBaseCtrl)

function RewardTipsFrameCtrl:Create(param)
  return ClassList.RewardTipsFrameCtrl.new(param)
end

function RewardTipsFrameCtrl:Init(param)
  self.data = {}
  self.data.RewardTip1InfoQueue = {}
  self.data.RewardTip1InfoCur = nil
  self.data.IsRecycleShowTips = false
end

function RewardTipsFrameCtrl:Start()
end

function RewardTipsFrameCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function RewardTipsFrameCtrl:Refresh()
  print("...")
end

function RewardTipsFrameCtrl:Reset()
end

function RewardTipsFrameCtrl:AddRewardTip1InfoQueue(param)
  if not param then
    return
  end
  table.insert(self.data.RewardTip1InfoQueue, param)
  if not self.data.IsRecycleShowTips then
    self:UpdateRewardTip1()
  end
end

function RewardTipsFrameCtrl:UpdateRewardTip1()
  if #self.data.RewardTip1InfoQueue > 0 then
    if not getglobal("LoadingFrame"):IsShown() then
      if not self.view.root:IsShown() then
        self.view.root:Show()
      end
      self.data.IsRecycleShowTips = true
      self.data.RewardTip1InfoCur = table.remove(self.data.RewardTip1InfoQueue, 1)
      self.view:ShowRewardTip1(true, false, self.data.RewardTip1InfoCur)
      self:ReportCurScence("view", self.data.RewardTip1InfoCur.taskId)
    else
      self.view.root:Hide()
    end
    threadpool:delay(5, function()
      self:UpdateRewardTip1()
    end)
  else
    self.data.RewardTip1InfoCur = nil
    self.data.IsRecycleShowTips = false
    GetInst("UIManager"):Close(self.define.uiName)
  end
end

function RewardTipsFrameCtrl:ReportCurScence(event, taskId)
  local param = {}
  local curScene = 0
  if getglobal("MiniLobbyFrame"):IsShown() then
    curScene = 7
  elseif getglobal("Shop"):IsShown() then
    curScene = 8
  elseif IsRoomFrameShown() then
    curScene = 6
  elseif getglobal("MiniWorksFrame"):IsShown() then
    curScene = 5
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    if IsInHomeLandMap() then
      curScene = 4
    end
    if 0 < AccountManager:getMultiPlayer() then
      curScene = 1
    elseif CurWorld:isSurviveMode() then
      curScene = 2
    elseif CurWorld:isGodMode() then
      curScene = 3
    end
  end
  param.standby1 = curScene
  param.standby2 = taskId
  standReportEvent("9907", "NAVICETASK_MESSAGEBOX", "MessageBox", event, param)
end

function RewardTipsFrameCtrl:RewardTip1_OnClick()
  if self.data.RewardTip1InfoCur and self.view:IsShownRewardTip1ReceiveBtn() then
    local task = self.data.RewardTip1InfoCur
    if task.from == "NoviceTask" then
      local param = {}
      param.labelId = task.labelId
      param.taskId = task.taskId
      local user_data = {}
      user_data.task = task
      user_data.from = "shortmsg"
      
      function user_data.call_back(ret)
        if self.data.RewardTip1InfoCur and ret.task.labelId == self.data.RewardTip1InfoCur.labelId and ret.task.taskId == self.data.RewardTip1InfoCur.taskId and self.view:IsShownRewardTip1() then
          self.view:ShowRewardTip1(true, true)
        end
      end
      
      if param.event ~= 7 then
        GetInst("UserTaskDataManager"):ReqMissionFinish(param, user_data)
        self:ReportCurScence("click", self.data.RewardTip1InfoCur.taskId)
      else
        ShowGameTips("\229\165\151\232\163\133\229\165\150\229\138\177\232\175\183\229\156\168\228\187\187\229\138\161\231\149\140\233\157\162\232\135\170\232\161\140\233\128\137\229\143\150")
      end
    elseif task.from == "CreatorFestival" then
      self.view:ShowRewardTip1(false)
    end
    if task.click_callback and type(task.click_callback) == "function" then
      task.click_callback(task)
    end
    self.view:DisableBtn()
  end
end

function RewardTipsFrameCtrl:RewardTip1_OnUpdate()
end

function RewardTipsFrameCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end
