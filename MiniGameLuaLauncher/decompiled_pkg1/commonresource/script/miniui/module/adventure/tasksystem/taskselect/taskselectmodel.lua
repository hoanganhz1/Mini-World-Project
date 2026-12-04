local TaskSelectModel = Class("TaskSelectModel")

function TaskSelectModel:onLoad()
  self.m_Info = {}
  self.m_TaskList = {}
  self.m_ObjectiveID = 0
  self.m_SelectTaskDef = nil
  self.m_SelectObjectiveDef = nil
  self.m_GridX = 0
  self.m_GridY = 0
  self.m_PanelListTable = {}
end

function TaskSelectModel:init(param)
  self.m_ObjectiveID = param.objectiveID
  self.m_SelectObjectiveDef = SurviveObjectiveDefCsv:get(self.m_ObjectiveID)
  self.m_PanelListTable = {}
  self:initTaskList()
end

function TaskSelectModel:initTaskList()
  self.m_TaskList = {}
  self.m_SelectTaskDef = nil
  self.m_GridX = 0
  self.m_GridY = 0
  local size = SurviveTaskDefCsv:getSurviveTaskDefCsvNum()
  local objid = CurMainPlayer:getObjId()
  local trackID = TaskSubSystem:GetCurTrackTaskID(objid)
  local trackDef = SurviveTaskDefCsv:get(trackID)
  local isTrack = false
  if 0 < trackID and trackDef and trackDef.ObjectiveID == self.m_ObjectiveID then
    isTrack = true
  end
  for i = 0, size - 1 do
    local taskDef = SurviveTaskDefCsv:getSurviveTaskDefByIndex(i)
    if taskDef and taskDef.ObjectiveID == self.m_ObjectiveID then
      table.insert(self.m_TaskList, taskDef)
      if self.m_GridX < taskDef.GridX then
        self.m_GridX = taskDef.GridX
      end
      if self.m_GridY < taskDef.GridY then
        self.m_GridY = taskDef.GridY
      end
      if isTrack then
        if taskDef.ID == trackID then
          self.m_SelectTaskDef = taskDef
        end
      elseif TaskSubSystem:GetTaskState(objid, taskDef.ID) >= TASK_UNCOMPLETE then
        if self.m_SelectTaskDef then
          if self.m_SelectTaskDef.ID > taskDef.ID then
            self.m_SelectTaskDef = taskDef
          end
        else
          self.m_SelectTaskDef = taskDef
        end
      end
      if self.m_SelectTaskDef == nil then
        self.m_SelectTaskDef = taskDef
      end
    end
  end
end

function TaskSelectModel:getTaskList()
  return self.m_TaskList
end

function TaskSelectModel:setPanelListTable(idx, table)
  self.m_PanelListTable[idx] = table
end

function TaskSelectModel:getPanelListTable(idx, table)
  return self.m_PanelListTable[idx]
end

function TaskSelectModel:changeSelectTaskDef(taskID)
  if self.m_SelectTaskDef and self.m_SelectTaskDef.ID == taskID then
    return
  end
  self.m_SelectTaskDef = SurviveTaskDefCsv:get(taskID)
end

function TaskSelectModel:getSelectTaskDef()
  return self.m_SelectTaskDef
end
