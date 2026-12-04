local myglobal = _G.mnw_my_global
local HomeLandGuideTaskInterface = {}

local function isHadCtrl()
  return GetInst("UIManager"):GetCtrl("HomeLandGuideTask")
end

function HomeLandGuideTaskInterface:__isHadCtrl()
  self.__ctrl = isHadCtrl()
  return self.__ctrl
end

function HomeLandGuideTaskInterface:SayHello()
  if not self:__isHadCtrl() then
    return
  end
  self.__ctrl:SayHello()
end

function HomeLandGuideTaskInterface:PopGuideTaskDialog(t)
  if not self:__isHadCtrl() then
    return
  end
  self.__ctrl:PopGuideTaskDialog(t)
end

function HomeLandGuideTaskInterface:isTaskDone(taskid)
  if not self:__isHadCtrl() then
    return
  end
  return self.__ctrl:isTaskDone(taskid)
end

function HomeLandGuideTaskInterface:setTaskDone(t)
  if not self:__isHadCtrl() then
    return
  end
  return self.__ctrl:setTaskDone(t)
end

function HomeLandGuideTaskInterface:getCurTaskInfo()
  if not self:__isHadCtrl() then
    return
  end
  return self.__ctrl.model:getCurTaskInfo()
end

function HomeLandGuideTaskInterface:getTaskItem(taskid)
  if not self:__isHadCtrl() then
    return
  end
  return self.__ctrl.model:getTaskItemInfo(taskid)
end

function HomeLandGuideTaskInterface:IsGuideTaskEnd()
  return false
end

function HomeLandGuideTaskInterface:CreateLighgtEffect(parentName, relativePointName, touchCallback, taskid, useCircle)
  if not self:__isHadCtrl() then
    return
  end
  return self.__ctrl:CreateLighgtEffect(parentName, relativePointName, touchCallback, taskid, useCircle)
end

function HomeLandGuideTaskInterface:HideLightEffect(taskid, parentName)
  if not self:__isHadCtrl() then
    return
  end
  return self.__ctrl:HideLightEffect(taskid, parentName)
end

function HomeLandGuideTaskInterface:ExcuteTask(taskid, progress, callback)
  if not self:__isHadCtrl() then
    return
  end
  return self.__ctrl:ExcuteTask(taskid, progress, callback)
end

function HomeLandGuideTaskInterface:CheckShowTaskDialog(taskid)
  local isGuideTaskEnd = false
  local ctrl = self:__isHadCtrl()
  if not isGuideTaskEnd and ctrl and IsMyHomeMap() and GetInst("HomeLandGuideTaskManager"):CheckDialogue(taskid) then
    GetInst("HomeLandGuideTaskManager"):ChangeDialogueState(1)
    return true
  end
  return false
end

function HomeLandGuideTaskInterface:IsDoingGuidTask(taskid)
  if not CurWorld or not IsMyHomeMap() then
    return false
  end
  if self:IsGuideTaskEnd() then
    return false
  end
  local task = self:getCurTaskInfo()
  if not task then
    return false
  end
  if task:getTaskId() == taskid and task:isInExecution() then
    return true
  end
  return false
end

function HomeLandGuideTaskInterface:CheckShowCurTask()
end

function HomeLandGuideTaskInterface:ShowUi(bShow)
  if not self:__isHadCtrl() then
    return
  end
  if bShow then
    if GetInst("HomeLandGuideTaskManager"):GetShowTaskId() == 0 then
      self.__ctrl:ExitTask()
      return
    end
    self.__ctrl:ShowUi(true)
    GetInst("HomeLandGuideTaskManager"):UpdateShowGuideTask()
    return
  end
  self.__ctrl:ShowUi(false)
end

function HomeLandGuideTaskInterface:AddSelectEffect(cell, cellData, taskid, selectItemId, taskItemid, w, h, bIgnorComp)
  if not self:__isHadCtrl() then
    return
  end
  self.__ctrl:AddSelectEffect(cell, cellData, taskid, selectItemId, taskItemid, w, h, bIgnorComp)
end

function HomeLandGuideTaskInterface:RealClose()
  if not self:__isHadCtrl() then
    return
  end
  self.__ctrl:RealClose()
end

local __obj = HomeLandGuideTaskInterface

function HomeLandGuideTaskCall(funName, ...)
  if not __obj or not type(__obj.funName) == "function" then
    ShowGameTips(funName)
    myglobal.interface:my_print("HomeLandGuideTaskCall error ", tostring(__obj), "-", tostring(funName), "-", ...)
    return
  end
  return __obj[funName](__obj, ...)
end
