local ActivityTimeLimitRechargeModel = Class("ActivityTimeLimitRechargeModel", ClassList.UIBaseModel)

function ActivityTimeLimitRechargeModel:Create(param)
  return ClassList.ActivityTimeLimitRechargeModel.new(param)
end

function ActivityTimeLimitRechargeModel:Init(param)
  self.data = {}
  self.data.listData = {}
  self:setIncomingParam(param)
  self.data.ownInfo = {}
  self.currentTabIndex = 1
  self.sortViewConfig = {}
end

function ActivityTimeLimitRechargeModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function ActivityTimeLimitRechargeModel:getIncomingParam()
  return self.data.incomingParam
end

function ActivityTimeLimitRechargeModel:getOwnInfo()
  return self.data.ownInfo
end

function ActivityTimeLimitRechargeModel:setOwnInfo(data)
  self.data.ownInfo = data
end

function ActivityTimeLimitRechargeModel:getSmallTitleData(index)
  if not self.sortViewConfig then
    return
  end
  local oneActivityCfg = self.sortViewConfig[index]
  local baseCfg = oneActivityCfg.basicConfig
  local langcfg = GetInst("ActivityTimeLimitRechargeManager"):GetLangConfigFromList(oneActivityCfg.basicConfig and oneActivityCfg.basicConfig.langConfig)
  local itemData = {
    titleName = langcfg and langcfg.labelName
  }
  return itemData
end

function ActivityTimeLimitRechargeModel:SetCurrentTabIndex(index)
  self.currentTabIndex = index
end

function ActivityTimeLimitRechargeModel:GetCurrentTabIndex()
  return self.currentTabIndex
end

function ActivityTimeLimitRechargeModel:SortActivityByFinishStatus()
  local viewConfig = deep_copy_table(GetInst("ActivityTimeLimitRechargeManager"):GetViewConfig())
  self:FilterViewData(viewConfig)
  GetInst("ActivityTimeLimitRechargeManager"):sortByDisplayOrder(viewConfig.list)
  local finishGroup = {}
  local unFinishGroup = {}
  if viewConfig.list then
    for idx, activityCfg in ipairs(viewConfig.list) do
      local taskGroupStatus = GetInst("ActivityTimeLimitRechargeManager"):GetTaskGroupStatus(activityCfg.itemConfig)
      if taskGroupStatus == TaskStatueTreasureEnum.TaskRewardReceived then
        table.insert(finishGroup, activityCfg)
      else
        table.insert(unFinishGroup, activityCfg)
      end
    end
  end
  TableListMerge(unFinishGroup, finishGroup)
  self.sortViewConfig = unFinishGroup
end

function ActivityTimeLimitRechargeModel:FilterViewData(viewConfig)
  if not viewConfig.list or not self:GetIncomingParam() then
    MiniLog("not viewConfig.list invoke")
    return
  end
  local activityId = self:GetIncomingParam().entryId
  if not activityId then
    MiniLog("not activityId invoke")
    return
  end
  viewConfig.list = {}
  for i, v in pairs(GetInst("ActivityTimeLimitRechargeManager").entryGroupInfo[activityId]) do
    table.insert(viewConfig.list, v)
  end
end

function ActivityTimeLimitRechargeModel:GetActivityIdByTaskId(taskId)
  if not taskId then
    return 1
  end
  for key, activityCfg in ipairs(self.sortViewConfig) do
    if activityCfg.itemConfig then
      for index, taskCfg in ipairs(activityCfg.itemConfig) do
        if taskCfg.itemId == taskId then
          DebugRechargeActivityPrint("ActivityTimeLimitRechargeModel:GetActivityIdByTaskId taskId:", taskCfg.itemId, " index:", key)
          return key
        end
      end
    end
  end
  return 1
end
