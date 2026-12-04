local model = Class("activityWholeCreateVoteModel", ClassList.UIBaseModel)
local defaultLimitNum = 10

function model:Create(param)
  return ClassList.activityWholeCreateVoteModel.new(param)
end

function model:SetCurrentFindContent(content)
  self.currentFindContent = content
end

function model:GetCurrentFindContent()
  return self.currentFindContent
end

function model:GetFindContent()
  if self.currentFindContent == "" or not self.currentFindContent then
    return self.define.mapData
  end
  local mapData = self.define.mapData
  local findMapData = {}
  for i, mapInfo in ipairs(mapData) do
    if tostring(mapInfo.map_info.owid) == self.currentFindContent then
      table.insert(findMapData, mapInfo)
    elseif tostring(mapInfo.map_info.author_uin) == self.currentFindContent then
      table.insert(findMapData, mapInfo)
    elseif tostring(mapInfo.map_name) == self.currentFindContent then
      table.insert(findMapData, mapInfo)
    else
      if tostring(mapInfo.map_info.author_name) == self.currentFindContent then
        table.insert(findMapData, mapInfo)
      else
      end
    end
  end
  return findMapData
end

function model:SetVoteLimit(num)
  self.limitNum = num
  self.process = num
end

function model:OnVoteSuccess()
  if self.process < self.limitNum then
    self.process = self.process + 1
  end
end

function model:GetLimitNum()
  return self.limitNum or defaultLimitNum
end

function model:SetVoteProcess(num)
  self.process = num
end

function model:GetVoteProcess()
  return self.process
end

function model:GetLastNum()
  if self.process and self.limitNum then
    local ret = self.limitNum - self.process
    return ret
  end
  return 0
end

function model:SetTaskId(taskId)
  self.taskId = taskId
end

function model:GetTaskId()
  return self.taskId or 0
end
