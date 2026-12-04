local HomeLandGuideTaskModel = Class("HomeLandGuideTaskModel", ClassList.UIBaseModel)
local myglobal = _G.mnw_my_global
local Cfg = myglobal:GetG("HomeLandGuideTaskCfg")
local TaskItem = {}

function HomeLandGuideTaskModel:Create(param)
  return ClassList.HomeLandGuideTaskModel.new(param)
end

function HomeLandGuideTaskModel:Init()
  local propList = {
    {
      "PlayingPlotDesc",
      false
    },
    {
      "CurPlotArray",
      {}
    },
    {
      "CurPlotPlayIdx",
      {}
    },
    {
      "CurTaskPlotList",
      {}
    },
    {
      "AllTaskDone",
      false
    },
    {"CurTaskId", 0}
  }
  for _, v in pairs(propList) do
    myglobal.interface:make_prop(self, v[1], v[2])
  end
  self.taskDoneList = {}
  self.taskPreList = {}
  self.taskList = {}
  self.particlesFlag = {}
  self.particlesDownFlag = {}
end

function HomeLandGuideTaskModel:DoReset()
  self.taskDoneList = {}
  self.taskPreList = {}
  self.taskList = {}
  self:setCurTaskId(0)
end

function HomeLandGuideTaskModel:DoUpdate()
end

function HomeLandGuideTaskModel:isPreTaskOk(taskid)
  return taskid == 0 or self.taskPreList[taskid] == true
end

function HomeLandGuideTaskModel:setPreTaskState(taskid)
  self.taskPreList[taskid] = true
end

function HomeLandGuideTaskModel:isTaskDone(taskid)
  return self.taskDoneList[taskid] == true
end

function HomeLandGuideTaskModel:setTaskDone(t)
  if not t or not t.taskid then
    return
  end
  self.taskDoneList[t.taskid] = t.isDone == true
end

function HomeLandGuideTaskModel:getGuideTaskDialogData(taskid)
  local t = {}
  return t
end

function HomeLandGuideTaskModel:getCurTaskInfo()
  return self:getTaskItemInfo(self:getCurTaskId())
end

function HomeLandGuideTaskModel:generateCurPlotList(taskid, callback)
  self:setCurTaskPlotList({})
  local task = self:getTaskItemInfo(taskid)
  if task then
    local list = task:getPlotList()
    list.callback = callback
    self:setCurTaskPlotList(list)
  end
end

function HomeLandGuideTaskModel:SetCurPlayPlotData(plotData, reset)
  local function setExtra(t1, t2)
    if t1 and t2 then
      t1.title = t2.title
      
      t1.id = t2.id
    end
  end
  
  if reset then
    local a = {}
    setExtra(a, self:getCurPlotArray())
    self:setCurPlotArray(a)
    self:setCurPlotPlayIdx(1)
    self:setPlayingPlotDesc(false)
    return
  end
  plotData = plotData or {}
  local str = plotData.content or ""
  str = string_trim(str)
  local array = {}
  for i = 1, Utf8StringLen(str) do
    local s = Utf8StringSub(str, 1)
    if s then
      table.insert(array, s)
      str = string.gsub(str, s, "", 1)
    end
  end
  setExtra(array, plotData)
  self:setCurPlotArray(array)
  self:setCurPlotPlayIdx(1)
  self:setPlayingPlotDesc(true)
end

function HomeLandGuideTaskModel:isPlayPlotDescDone()
  if not self:isPlayingPlotDesc() then
    return true
  end
  local curIdx = self:getCurPlotPlayIdx() or 1
  local curArray = self:getCurPlotArray() or {}
  return curIdx > #curArray
end

function HomeLandGuideTaskModel:getAllTask()
end

function HomeLandGuideTaskModel:getTaskItemInfo(taskid)
  if not taskid then
    return nil
  end
  if self.taskList[taskid] then
    return self.taskList[taskid]
  end
  local taskDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeTaskDef", taskid)
  if taskDef then
    self.taskList[taskid] = class.HomeLandGuideTaskItem.new(taskDef)
    local item = Cfg.EndCallbackList[taskid]
    if item and item.ctrl then
      local ctrl = GetInst("UIManager"):GetCtrl(item.ctrl)
      if ctrl and item.funcName then
        self.taskList[taskid]:setExcuteEndCallback(myglobal.interface:handler(ctrl, ctrl[item.funcName]))
      end
    end
    local plotItem = Cfg.EndPlotCallbackList[taskid]
    if plotItem and plotItem.ctrl then
      local ctrl = GetInst("UIManager"):GetCtrl(plotItem.ctrl)
      if ctrl and plotItem.funcName then
        self.taskList[taskid]:setExcutePlotEndCallback(myglobal.interface:handler(ctrl, ctrl[plotItem.funcName]))
      end
    end
    return self.taskList[taskid]
  end
  return nil
end

function HomeLandGuideTaskModel:GetCurTaskPosTarget()
  local task = self:getCurTaskInfo()
  if task then
    if task.x == 0 and task.y == 0 and task.z == 0 then
      return nil
    end
    return {
      x = task.x * BLOCK_SIZE,
      y = task.y * BLOCK_SIZE,
      z = task.z * BLOCK_SIZE
    }
  end
  return nil
end

function HomeLandGuideTaskModel:GetCurTaskParticlesUpPos(offsetX, offsetY, offsetZ)
  local task = self:getCurTaskInfo()
  if task then
    local pos = self:GetCurTaskParticlesDownPos(offsetX, offsetY, offsetZ)
    return {
      x = pos.x,
      y = pos.y + BLOCK_SIZE,
      z = pos.z
    }
  end
  return {}
end

function HomeLandGuideTaskModel:GetCurTaskParticlesDownPos(offsetX, offsetY, offsetZ)
  local task = self:getCurTaskInfo()
  if task then
    local x, y, z = BlockBottomCoord(task.x, task.y, task.z)
    if offsetX then
      x = x + offsetX
    end
    if offsetY then
      y = y + offsetY
    end
    if offsetZ then
      z = z + offsetZ
    end
    return {
      x = x,
      y = y,
      z = z
    }
  end
  return {}
end

function HomeLandGuideTaskModel:ClenaParticlesFlag()
  self.particlesFlag = {}
end

function HomeLandGuideTaskModel:SetParticlesFlag(pos, flag)
  self.particlesFlag[flag] = pos
end

function HomeLandGuideTaskModel:GetParticlesFlag(pos)
  for k, v in pairs(self.particlesFlag) do
    if v.x == pos.x and v.y == pos.y and v.z == pos.z then
      return k
    end
  end
  return -1
end

function HomeLandGuideTaskModel:GetAllParticlesFlagKey()
  local flag = {}
  for k, v in pairs(self.particlesFlag) do
    table.insert(flag, k)
  end
  return flag
end
