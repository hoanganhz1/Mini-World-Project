local HomeLandGuideTaskCtrl = Class("HomeLandGuideTaskCtrl", ClassList.UIBaseCtrl)
local myglobal = _G.mnw_my_global
local Cfg = myglobal:GetG("HomeLandGuideTaskCfg")

function HomeLandGuideTaskCtrl:Create(param)
  local ctrl = myglobal.interface:inherit({
    ClassList.HomeLandGuideTaskCtrl.new(param)
  })
  myglobal.interface:my_print("HomeLandGuideTaskCtrl:Create..", param)
  return ctrl
end

function HomeLandGuideTaskCtrl:SayHello()
  myglobal.interface:my_print("HomeLandGuideTaskCtrl:Hello..")
end

function HomeLandGuideTaskCtrl:Init(param)
  self.taskEffectList = {}
end

function HomeLandGuideTaskCtrl:isExit()
  return GetInst("HomeLandGuideTaskManager"):GetTaskMainState() ~= 1
end

function HomeLandGuideTaskCtrl:Start()
  myglobal.interface:my_print("HomeLandGuideTaskCtrl:Start")
  self.view:Start()
end

function HomeLandGuideTaskCtrl:RegisterEvents()
end

function HomeLandGuideTaskCtrl:Refresh()
  if self:isExit() then
    return
  end
  self:ResetTaskEvent()
  myglobal.interface:my_print("HomeLandGuideTaskCtrl:Refresh")
  self.view:RefreshTaskInfo()
end

function HomeLandGuideTaskCtrl:Reset()
  self.model:DoReset()
  self.view:DoReset()
  self:ResetTaskEvent()
  self:HideLightEffect()
end

function HomeLandGuideTaskCtrl:HandleEvent()
  if self:isExit() then
    return
  end
  myglobal.interface:my_print("HomeLandGuideTaskCtrl:HandleEvent ", tostring(arg1))
end

function HomeLandGuideTaskCtrl:OnShow()
  print("OnShowOnShowOnShowOnShow")
  GetInst("HomeLandGuideTaskManager"):SetTaskMainState(1)
end

function HomeLandGuideTaskCtrl:OnHide()
  print("OnHideOnHideOnHideOnHide")
  GetInst("HomeLandGuideTaskManager"):SetTaskMainState(0)
  GetInst("HomeLandGuideTaskManager"):StopEnterTimeHome(true)
end

function HomeLandGuideTaskCtrl:Update()
  if not (IsInHomeLandMap() and IsMyHomeMap()) or self:isExit() then
    self:ExitTask()
    return
  end
  if not self.myLastUpdateTime then
    self.myLastUpdateTime = 0
  end
  if not self.myCurUpdateTime then
    self.myCurUpdateTime = 0
  end
  self.myCurUpdateTime = self.myCurUpdateTime + arg1
  if self.myCurUpdateTime - self.myLastUpdateTime > Cfg.PlayPlotSpeed then
    self:DoRefreshPlotString()
    self.myLastUpdateTime = self.myCurUpdateTime
  end
  local pos = self.model:GetCurTaskPosTarget()
  if pos and CurMainPlayer then
    local distance = CurMainPlayer:getDistanceToPos(pos.x, pos.y, pos.z)
    if distance <= 400 and CurMainPlayer:isShowHomeTaskDir() then
      self:CallTaskFinish(self.model:getCurTaskId())
    end
  end
  self.view:RotateRewardLight()
end

function HomeLandGuideTaskCtrl:ChangeState(s)
  local taskid = self.model:getCurTaskId()
  local task = self.model:getTaskItemInfo(taskid)
  if not task then
    MessageBox(4, "error ChangeState" .. taskid)
    return
  end
  task:setState(s or 0)
  if s == 1 then
    self:ShowPlotList(taskid)
    CurMainPlayer:setActionInputActive(false)
    CurMainPlayer:setMoveInputActive(false)
  end
end

function HomeLandGuideTaskCtrl:ExcuteTask(taskid, progress, callback)
  print("ExcuteTaskExcuteTask", taskid, progress)
  if not IsMyHomeMap() then
    return
  end
  local task = self.model:getTaskItemInfo(taskid)
  if not task then
    return
  end
  self.view.root:Show()
  self:ResetTaskEvent()
  if not self.model:isTaskDone(taskid) then
    task:setProgressNum(progress or 0)
    task:setState(0)
    if progress == task:getCompleteTimes() then
      task:setInExecution(false)
    else
      task:setInExecution(true)
    end
    self.model:setCurTaskId(taskid)
    self:UpdateTaskStep(taskid)
    self.view:RefreshTaskInfo(self.model:getCurTaskInfo())
    local endcallback = task:getExcuteEndCallback()
    if endcallback then
      endcallback()
    end
    if GetInst("HomeLandGuideTaskManager"):CheckTaskGuide(taskid) and not task:getPlayInfoEffectDone() then
      self.view:DoTaskDoneEffect()
      task:setPlayInfoEffectDone(true)
    end
  else
    myglobal.interface:my_print("ExcuteTask error .")
  end
end

function HomeLandGuideTaskCtrl:ShowPlotList(taskid)
  local task = self.model:getTaskItemInfo(taskid)
  local plotList = task:getPlotList()
  if CurMainPlayer and plotList and 0 < #plotList then
    if taskid == 1 and ClientCurGame and ClientCurGame.getOperateUICount and 1 <= ClientCurGame:getOperateUICount() then
      self:setOperateUI(false)
    end
    self:setOperateUI(true)
    
    local function callback()
      self:setOperateUI(false)
      task:setState(0)
      self:ResetTaskEvent()
      GetInst("HomeLandService"):ReqTaskFinishInfo(taskid)
      local endcallback = task:getExcutePlotEndCallback()
      if endcallback then
        endcallback()
      end
    end
    
    self:PopGuideTaskDialog({taskid = taskid, callback = callback})
  end
end

function HomeLandGuideTaskCtrl:ShowTaskDir(id)
  local pos = self.model:GetCurTaskPosTarget()
  if CurMainPlayer and pos then
    CurMainPlayer:setHomeTaskDir(true)
    CurMainPlayer:setHomeTaskTarget(pos.x, pos.y, pos.z)
    if ClientCurGame and ClientCurGame.playEffectVisibleBlock then
      local upPos = {}
      if 12 <= id and id <= 15 then
        upPos = self.model:GetCurTaskParticlesUpPos(0, 90, 0)
      else
        upPos = self.model:GetCurTaskParticlesUpPos()
      end
      self.model:SetParticlesFlag(upPos, 1001)
      ClientCurGame:playEffectVisibleBlock(upPos.x, upPos.y, upPos.z, "ui_home_jt.ent", self.model:GetParticlesFlag(upPos), false, 64)
    end
  end
end

function HomeLandGuideTaskCtrl:UpdateTaskStep(taskid)
  self:ShowTaskDir(taskid)
  local task = self.model:getTaskItemInfo(taskid)
  if not task:getInExecution() then
    self:setTaskDone({taskid = taskid, isDone = true})
    if GetInst("HomeLandGuideTaskManager"):CheckTaskGuide(taskid) then
      if not GetInst("HomeLandGuideTaskManager"):CheckTaskIntroduce(taskid) then
        local rewardList = task:getRewardList() or {}
        if #rewardList < 1 then
          self:NotifyTaskCommit(taskid)
        else
          self:ShowReward(taskid)
        end
      else
        self:NotifyTaskCommit(taskid)
      end
      return
    end
  end
  if GetInst("HomeLandGuideTaskManager"):CheckTaskIntroduce(taskid) then
    self:ShowPlotList(taskid)
    if CurMainPlayer then
      CurMainPlayer:setActionInputActive(false)
      CurMainPlayer:setMoveInputActive(false)
    end
  end
end

function HomeLandGuideTaskCtrl:DoRefreshPlotString(bForceShowAll)
  if self.model:isPlayPlotDescDone() then
    self.model:setPlayingPlotDesc(false)
    return
  end
  local plot = {}
  local curIdx = self.model:getCurPlotPlayIdx() or 1
  local curArray = self.model:getCurPlotArray() or {}
  local arrayLen = #curArray
  plot.title = curArray.title
  plot.id = curArray.id
  if bForceShowAll then
    curIdx = arrayLen + 1
  end
  if curArray[curIdx] == "#" then
    curIdx = curIdx + 8
  end
  if arrayLen >= curIdx then
    local array = {}
    for index, value in ipairs(curArray) do
      if index > curIdx then
        break
      end
      table.insert(array, value)
    end
    plot.content = table.concat(array, "")
    self.view:SetGuideTaskDialog(plot)
    self.model:setCurPlotPlayIdx(curIdx + 1)
  else
    plot.content = table.concat(curArray, "")
    self.view:SetGuideTaskDialog(plot)
  end
  if arrayLen < curIdx then
    self.model:setPlayingPlotDesc(false)
    self.model:SetCurPlayPlotData(plot, true)
  end
end

function HomeLandGuideTaskCtrl:RefreshGuideTaskView(t)
  t = t or {}
  local taskid = t.taskid
  if not taskid then
    myglobal.interface:my_print("RefreshGuideTaskView error:" .. tostring(taskid))
    return
  end
end

function HomeLandGuideTaskCtrl:PopGuideTaskDialog(t)
  t = t or {}
  local taskid = t.taskid
  if not taskid then
    myglobal.interface:my_print("PopGuideTaskDialog error:" .. tostring(taskid))
    return
  end
  self.plotStayTime = os.time()
  self.model:generateCurPlotList(taskid, t.callback)
  self:ShowCurPlotDialog(true)
end

function HomeLandGuideTaskCtrl:ShowCurPlotDialog(isDoPlotAnim)
  local list = self.model:getCurTaskPlotList()
  if list and 0 < #list then
    local plot = table.remove(list, 1)
    self.model:SetCurPlayPlotData(plot, nil)
    plot.layoutStr = plot.content
    if isDoPlotAnim then
      plot.content = ""
    end
    self.view:SetGuideTaskDialog(plot)
  else
    local stayTime = os.time() - (self.plotStayTime or 0)
    self:reportPlotEvent(self.model:getCurTaskId(), "view", stayTime)
    self.view:SetGuideTaskDialog(nil)
    if list.callback then
      list.callback()
    end
  end
end

function HomeLandGuideTaskCtrl:isTaskDone(taskid)
  return self.model:isTaskDone(taskid)
end

function HomeLandGuideTaskCtrl:setTaskDone(t)
  self.model:setTaskDone(t)
end

function HomeLandGuideTaskCtrl:PlotContent_OnClick()
  myglobal.interface:my_print("PlotContent_OnClick..", tostring(self.model:getCurTaskId()))
  self:reportPlotEvent(self.model:getCurTaskId(), "click", 0)
  if self.model:isPlayingPlotDesc() then
    self:DoRefreshPlotString(true)
  else
    self:ShowCurPlotDialog(true)
  end
end

function HomeLandGuideTaskCtrl:setOperateUI(isOperateUI)
  if ClientCurGame and ClientCurGame:isInGame() then
    ClientCurGame:setOperateUI(isOperateUI)
  end
end

function HomeLandGuideTaskCtrl:ShowReward(taskid)
  if taskid then
    local task = self.model:getTaskItemInfo(taskid)
    if task then
      self.view.root:Show()
      self:SetRewardEndCallback(task)
      local isShown = self.view.reward.root:IsShown()
      self.view:ShowReward(task)
      if not isShown and self.view.reward.root:IsShown() then
        self:setOperateUI(true)
      end
      GetMusicManager():PlaySound2D("sounds/ui/info/book_seriesunlock.ogg", 1)
      if GetInst("MiniUIManager") then
        GetInst("MiniUIManager"):PushUIViewToHistory(self.view.reward.root, {
          enableEscapeClose = true,
          onAccelKey_Escape = function()
            self:RewardCloseBtn_OnClick()
          end
        }, true, true)
      end
    end
  else
    self.view:ShowReward(nil)
  end
end

function HomeLandGuideTaskCtrl:SetRewardEndCallback(task)
  if task then
    local list = {
      [3] = "FarmShop",
      [5] = "FarmShop",
      [10] = "PetNest",
      [11] = "PetExplore",
      [13] = "HomelandStove",
      [15] = "HomeProducer"
    }
    if task then
      local name = list[task:getTaskId()]
      if name then
        task:setRewardEndCallback(function()
          if name == "HomelandStove" and IsUIFrameShown("HomelandStove") then
            GetInst("UIManager"):GetCtrl("HomelandStove"):HomelandStoveCloseBtn_OnClick(true)
            return
          end
          if not getglobal("GameRewardFrame"):IsShown() then
            GetInst("UIManager"):Close(name)
          end
        end)
      elseif GetInst("HomeLandGuideTaskManager"):CheckTaskDaily(task:getTaskId()) then
        task:setRewardEndCallback(function()
          if GetInst("HomeLandGuideTaskManager"):GetShowTaskId() == 0 then
            self:ExitTask()
          end
        end)
      end
    end
  end
end

function HomeLandGuideTaskCtrl:RewardCloseBtn_OnClick()
  self:ShowReward(nil)
  self:setOperateUI(false)
  local id = self.model:getCurTaskId()
  if id == 0 then
    self:ExitTask()
    return
  end
  if self:isTaskDone(id) then
    resetLogIdAndSceneId()
    if GetInst("HomeLandGuideTaskManager"):CheckTaskGuide(id) then
      self:NotifyTaskCommit(id)
    end
    self:HideLightEffect(id)
    local task = self.model:getTaskItemInfo(id)
    if task then
      local func = task:getRewardEndCallback()
      if func then
        func()
      end
      local rewardListData = task:getRewardList() or {}
      for _, itemData in ipairs(rewardListData) do
        if itemData.type == 5 then
          self:TryToAddItemToShortCut(itemData.id)
        end
      end
    end
  end
end

function HomeLandGuideTaskCtrl:RewardConfirmBtn_OnClick()
  self:RewardCloseBtn_OnClick()
end

function HomeLandGuideTaskCtrl:Effect_OnClick()
  if this.callback then
    this.callback(this)
  end
end

function HomeLandGuideTaskCtrl:ShowTaskDetail(taskid)
  self.view:ShowTaskDetail(self.model:getTaskItemInfo(taskid))
end

function HomeLandGuideTaskCtrl:OnMouseEner()
  myglobal.interface:my_print("OnMouseEner..")
  self.longPressing = true
  self.mouseTime = os.time()
  self:ShowTaskDetail(self.model:getCurTaskId())
end

function HomeLandGuideTaskCtrl:OnMouseLeave()
  myglobal.interface:my_print("OnMouseLeave..")
  self.longPressing = false
  local stayTime = os.time() - (self.mouseTime or 0)
  self:reportPlotEvent(0, "view", stayTime, self.view:IsTaskDetailViewShow() and 1 or 0)
  self:ShowTaskDetail(nil)
end

function HomeLandGuideTaskCtrl:OnMouseDown()
  self.longPressing = false
end

function HomeLandGuideTaskCtrl:OnMouseUp()
  self.longPressing = false
  self:OnMouseLeave()
end

function HomeLandGuideTaskCtrl:MouseDownUpdate()
  self.longPressing = false
  if arg1 > 0.3 and not self.longPressing then
    if not self.longPressing then
      self:OnMouseEner()
    end
    self.longPressing = true
  end
end

function HomeLandGuideTaskCtrl:ExcuteTask1()
  self:ExcuteTask(1)
end

function HomeLandGuideTaskCtrl:ResetTaskEvent()
  if CurMainPlayer then
    CurMainPlayer:setHomeTaskDir(false)
    CurMainPlayer:setActionInputActive(true)
    CurMainPlayer:setMoveInputActive(true)
    local flag = self.model:GetAllParticlesFlagKey()
    for index = 1, #flag do
      ClientCurGame:stopEffect(flag[index])
    end
  end
end

function HomeLandGuideTaskCtrl:CallTaskFinish(id)
end

function HomeLandGuideTaskCtrl:ExitTask()
  self:ResetTaskEvent()
  self:RealClose()
end

function HomeLandGuideTaskCtrl:reportPlotEvent(taskid, event, time, standby2)
  event = event or ""
  time = time or 0
  local cID = "MINI_MY_HOMELAND_NEWPLAYER_GUIDE"
  local oIdlist = {
    [1] = "PreIntroduction",
    [2] = "FarmBusinessmanDialogue",
    [6] = "PastureBusinessmanDialogue",
    [8] = "PetExpeditionLeaderDialogue",
    [12] = "HomChefDialogue",
    [14] = "HomeCraftsmanDialogue",
    [0] = "TaskList"
  }
  local oId = oIdlist[taskid]
  local myglobal = _G.mnw_my_global
  myglobal.interface:my_print("report:", taskid, 621, cID, oId, event, time, standby2)
  if oId then
    standReportEvent(621, cID, oId, event, {standby1 = time, standby2 = standby2})
    if oId == "PreIntroduction" and (event == "view" or event == "click") then
      ReportEventToAppsFlyer("621", cID, oId, event)
    end
  end
end

function HomeLandGuideTaskCtrl:CreateLighgtEffect(parentName, relativePointName, touchCallback, taskid, useCircle)
  if not parentName then
    return nil
  end
  taskid = taskid or 0
  if not self.taskEffectList[taskid] then
    self.taskEffectList[taskid] = {}
  end
  if self.taskEffectList[taskid][parentName] then
    self.taskEffectList[taskid][parentName]:Show()
    return self.taskEffectList[taskid][parentName]
  end
  local itemName = parentName .. "Effect"
  local templateName = "HomeLandGuideTaskEffectItem"
  local effect = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, parentName)
  if effect then
    effect:Show()
    effect:SetPoint("center", relativePointName, "center", 0, 0)
    effect.callback = touchCallback
    local effetImg = getglobal(effect:GetName() .. "Effect")
    effetImg:Show()
    effetImg:SetTexture("ui/mobile/effect/ui_4kuang.png")
    if useCircle or taskid == 17 then
      effetImg:SetTexture("ui/mobile/effect/ui_yuan.png")
      local handEffect = getglobal(effect:GetName() .. "HandEffect")
      handEffect:addBackgroundEffect("particles/ui_yindao.ent", 2, 200, 0)
    end
    effetImg:SetUVAnimation(100, true)
    effect:SetInputTransparent(touchCallback == nil)
  end
  if GetClientInfo():GetAppId() == 999 and not getglobal(parentName) then
    error("parentName is nil")
  end
  self.taskEffectList[taskid][parentName] = effect
  return effect
end

function HomeLandGuideTaskCtrl:HideLightEffect(taskid, parentName)
  if taskid then
    for _, effect in pairs(self.taskEffectList[taskid] or {}) do
      effect:Hide()
    end
    return
  end
  if parentName then
    for _, effectList in pairs(self.taskEffectList or {}) do
      for name, effect in pairs(effectList) do
        if name == parentName then
          effect:Hide()
        end
      end
    end
    return
  end
  if not taskid and not parentName then
    for _, list in pairs(self.taskEffectList) do
      for _, effect in pairs(list) do
        effect:Hide()
      end
    end
  end
end

function HomeLandGuideTaskCtrl:ShowUi(bShow)
  if bShow then
    if not IsInHomeLandMap() or not IsMyHomeMap() then
      return
    end
    GetInst("UIManager"):Show("HomeLandGuideTask")
  else
    GetInst("UIManager"):Hide("HomeLandGuideTask")
  end
end

function HomeLandGuideTaskCtrl:AddSelectEffect(cell, cellData, taskid, selectItemId, taskItemid, w, h, bIgnorComp)
  if not IsMyHomeMap() then
    return
  end
  if HomeLandGuideTaskCall("IsGuideTaskEnd") then
    return
  end
  local task = HomeLandGuideTaskCall("getCurTaskInfo")
  if not (task and cell and cellData) or not taskItemid then
    return
  end
  local parentName = cell:GetName()
  self:HideLightEffect(nil, parentName)
  if task:getTaskId() == taskid and task:isInExecution() and 0 < taskItemid and cellData.ItemID == taskItemid then
    local bShow = selectItemId ~= cellData.ItemID
    if bIgnorComp then
      bShow = true
    end
    if bShow then
      local effect = self:CreateLighgtEffect(parentName, parentName, nil, taskid)
      effect:SetSize(w, h)
      effect:Show()
      cell.effect = effect
    end
  end
end

function HomeLandGuideTaskCtrl:TryToAddItemToShortCut(itemid)
  if not ClientBackpack or not itemid then
    return
  end
  local hasNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(itemid)
  local bHaveShort = false
  local bHaveItem = false
  local grid_index = 0
  local begin_index = 999
  for index = 1, MAX_SHORTCUT do
    grid_index = begin_index + index
    local grid = ClientBackpack:index2Grid(grid_index)
    if grid and 0 < grid:getItemID() then
      if grid:getItemID() == itemid then
        bHaveShort = false
        break
      end
    else
      bHaveShort = true
      break
    end
  end
  if bHaveShort then
    ClientBackpack:setItem(itemid, grid_index)
  end
end

function HomeLandGuideTaskCtrl:RealClose()
  GetInst("UIManager"):Close("HomeLandGuideTask")
end

function HomeLandGuideTaskCtrl:NotifyTaskCommit(taskid)
  resetLogIdAndSceneId()
  GetInst("HomeLandService"):ReqTaskCommit(taskid)
end

function HomeLandGuideTaskCtrl:GiveBtn_OnClick()
  local taskid = self.model:getCurTaskId()
  print("GiveBtn_OnClickGiveBtn_OnClick", taskid)
  GetInst("HomeLandGuideTaskManager"):ShowGiveupMessage(taskid)
end

function HomeLandGuideTaskCtrl:Daily_OnClick()
  local taskid = self.model:getCurTaskId()
  print("Daily_OnClickDaily_OnClick", taskid)
  local main = GetInst("UIManager"):GetCtrl("HomeMain")
  if main and main:IsMorePanelVisible() then
    return
  end
  if 0 < taskid and GetInst("HomeLandGuideTaskManager"):CheckTaskDaily(taskid) then
    UIPackage:addPackage("miniui/miniworld/common_comp")
    UIPackage:addPackage("miniui/miniworld/common")
    UIPackage:addPackage("miniui/miniworld/c_ingame")
    UIPackage:addPackage("miniui/miniworld/c_homechest")
    GetInst("MiniUIManager"):OpenUI("main_hometask", "miniui/miniworld/homechest", "MiniUITaskMain")
  end
end

function GetHomeLandGuideTaskCtrl()
  return HomeLandGuideTaskCtrl
end
