local IceFieldHomePageData = ClassEx("IceFieldHomePageData")
local instance

function IceFieldHomePageData:GetInst()
  if instance == nil then
    instance = ClassList.IceFieldHomePageData.instance()
  end
  return instance
end

function IceFieldHomePageData:Init()
end

function IceFieldHomePageData:SetUserDatas(data)
  if self.userDatas then
    for k, v in pairs(data) do
      self.userDatas[k] = v
    end
  else
    self.userDatas = data
  end
  if self.userDatas and self.userDatas.task then
    local tasks = deep_copy_table(self.userDatas.task)
    for i, task in pairs(tasks) do
      if task.status == 1 then
        task.sort = 0
      elseif task.status == 0 then
        task.sort = 1
      else
        task.sort = task.status
      end
    end
    table.sort(tasks, function(a, b)
      if a.sort == b.sort then
        return a.task_id < b.task_id
      end
      return a.sort < b.sort
    end)
    self.userDatas.task = tasks
  end
end

function IceFieldHomePageData:GetUserDatas()
  return self.userDatas
end

function IceFieldHomePageData:GetIceFieldArchives()
  local dataMgrInst = GetInst("NewArchiveLobbyDataManager")
  local cnt = dataMgrInst:GetDataCount(dataMgrInst.dataType.all)
  local archives = {}
  for i = 1, cnt do
    local data = GetInst("NewArchiveLobbyDataManager"):GetDataByIdx(dataMgrInst.dataType.all, i)
    local maplist = GetInst("IceFieldHomePageInterface"):GetMapList()
    if data.authorUin == AccountManager:getUin() and (data.worldType == g_WorldType.OWTYPE_SINGLE or data.worldType == g_WorldType.OWTYPE_EXTREMITY or data.worldType == g_WorldType.OWTYPE_FREEMODE or data.worldType == g_WorldType.OWTYPE_CREATE_RUNGAME) then
      table.insert(archives, data)
    else
    end
  end
  return archives
end

function IceFieldHomePageData:CheckMap(mapid)
  return true
end

function IceFieldHomePageData:SetEnterMapFrom(from)
  self.from = from
end

function IceFieldHomePageData:GetEnterMapFrom()
  return self.from
end

function IceFieldHomePageData:GetTaskDataFromUserData(taskid)
  local msg = self:GetUserDatas()
  if msg and msg.task then
    for index, value in ipairs(msg.task) do
      if value.task_id == taskid then
        return value
      end
    end
  end
end
