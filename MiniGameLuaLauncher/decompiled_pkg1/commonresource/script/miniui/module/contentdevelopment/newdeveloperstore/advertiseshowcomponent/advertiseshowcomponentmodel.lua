local AdvertiseShowComponentModel = Class("AdvertiseShowComponentModel", ClassList.UIBaseModel)

function AdvertiseShowComponentModel:Create(param)
  return ClassList.AdvertiseShowComponentModel.new(param)
end

function AdvertiseShowComponentModel:Init(param)
  self.super:Init(param)
end

function AdvertiseShowComponentModel:GetIsUpLoad()
  return self.data.incomingParam.isUpload
end

function AdvertiseShowComponentModel:GetStoreType()
  return self.data.incomingParam.Storetype
end

function AdvertiseShowComponentModel:GetMapid()
  return self.data.incomingParam.mapid
end

function AdvertiseShowComponentModel:GetAuthorUin()
  return self.data.incomingParam.authorUin
end

function AdvertiseShowComponentModel:GetParams()
  return self.data.incomingParam.para
end

function AdvertiseShowComponentModel:InitData()
  self:InitTaskConfig()
  if self.data.incomingParam.para.adInfo.Adinfo.Adinfo.config then
    local ret, result = pcall(JSON.decode, JSON, self.data.incomingParam.para.adInfo.Adinfo.Adinfo.config)
    if ret and result then
      self.config = result
      self.Upconfig = {}
      for k, v in pairs(self.config) do
        if v.open == 1 then
          table.insert(self.Upconfig, v)
        end
      end
      self:Sort()
      return
    end
  end
  self.Upconfig = {}
  self.config = {}
end

function AdvertiseShowComponentModel:InitTaskConfig()
  threadpool:work(function()
    while not ns_minidian_lottery_config do
      WWW_file_minidian_lottery_config()
      threadpool:wait(3)
    end
    local progressCfg = ns_minidian_lottery_config.shop_lottery_cfg.progress
    local task
    for k, v in pairs(progressCfg.base) do
      local now = getServerNow()
      if now >= v.start_time and now < v.end_time then
        local cfgIndex = v.conf
        local taskCfg = progressCfg.conf[cfgIndex]
        task = {}
        task.start_time = v.start_time
        task.end_time = v.end_time
        task.opentype = taskCfg.opentype
        task.taskAwardList = {}
        for i = 1, #taskCfg.award do
          local taskInfo = taskCfg.award[i]
          if taskInfo then
            if not task.taskAwardList[i] then
              task.taskAwardList[i] = {}
            end
            task.taskAwardList[i].needNum = taskInfo[1]
            task.taskAwardList[i].awardid = progressCfg.award[taskInfo[2]].itemId
            task.taskAwardList[i].index = k
            task.taskAwardList[i].awardnum = progressCfg.award[taskInfo[2]].num
          end
        end
        break
      end
    end
    self.task_config = task
  end)
end

function AdvertiseShowComponentModel:GetTaskFreshTime()
  if self.task_config then
    return self.task_config.end_time
  end
end

function AdvertiseShowComponentModel:GetTaskConfig()
  return self.task_config
end

function AdvertiseShowComponentModel:GetTaskConfigByIndex(index)
  if self.task_config and self.task_config.taskAwardList then
    return self.task_config.taskAwardList[index]
  end
end

function AdvertiseShowComponentModel:GetTaskOpenType()
  if self.task_config then
    return self.task_config.opentype
  end
end

function AdvertiseShowComponentModel:SetTaskData(data)
  self.task_data = {
    award = data.award,
    num = data.num
  }
end

function AdvertiseShowComponentModel:UpdateTaskState(data)
  if self.task_data then
    self.task_data.award = data.award
  end
end

function AdvertiseShowComponentModel:UpdateTaskNum(data)
  if self.task_data then
    self.task_data.num = data.num
  end
end

function AdvertiseShowComponentModel:GetTaskData()
  return self.task_data
end

function AdvertiseShowComponentModel:GetTaskDataByIndex(index)
  if self.task_data and self.task_data.award then
    return self.task_data.award[index] or 0
  end
end

function AdvertiseShowComponentModel:GetTaskDataProgress()
  if self.task_data then
    return self.task_data.num or 0
  end
end

function AdvertiseShowComponentModel:GetDataNum()
  return #self.Upconfig
end

function AdvertiseShowComponentModel:GetDataByIndex(index)
  if self.Upconfig then
    return self.Upconfig[index]
  end
end

function AdvertiseShowComponentModel:GetPara()
  return self.data.incomingParam.para
end

function AdvertiseShowComponentModel:Sort()
  table.sort(self.Upconfig, function(a, b)
    return a.cost_num < b.cost_num
  end)
end

function AdvertiseShowComponentModel:GetMinipoint()
  local miniPoint = 0
  if AccountManager.getAccountData then
    local accData = AccountManager:getAccountData()
    if accData and accData.getADPoint then
      miniPoint = accData:getADPoint() or 0
    end
  end
  return miniPoint
end

function AdvertiseShowComponentModel:Receive(index, callfun)
  local cdata = self:GetDataByIndex(index)
  if cdata and cdata.id then
    GetInst("NewDeveloperStoreServer"):RecRewards(self:GetMapid(), 3, cdata.id, self:GetAuthorUin(), function(code, msg, ldata)
      if code ~= 0 then
        ShowGameTipsWithoutFilter(msg)
      end
      if callfun then
        callfun(code)
      end
    end)
  end
end
