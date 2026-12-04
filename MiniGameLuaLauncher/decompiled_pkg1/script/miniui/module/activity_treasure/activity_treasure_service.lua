local act_id = 13
local currentConvertID = 0
local activityTreasureService = Class("activityTreasureService")
local instance

function activityTreasureService:GetInst(treasureMgr)
  if instance == nil then
    instance = ClassList.activityTreasureService.instance()
  end
  return instance
end

function activityTreasureService:Init(treasureMgr)
end

function activityTreasureService:CreateConvertSendMsg()
  local treasureMgr = activityTreasureMgr
  convertService:CreateConvertSendMsg(NoticeExchangeType.baoKu, treasureMgr.act_id)
end

function activityTreasureService:SetConvertReq(preId, num)
  convertService:SetConvertReq(preId, num, "\229\174\157\229\186\147", convertService_convertType.TargetConvert)
end

function activityTreasureService:SetRecordReq()
  convertService:SetRecordReq()
end

function activityTreasureService:SetConvertCount()
  convertService:SetConvertRecord()
end

function activityTreasureService:SendTreasureMsg()
  convertService:SendTreasureMsg()
end

function activityTreasureService:SetGetGiftIds(gift_ids)
  self.gift_ids = gift_ids
end

function activityTreasureService:CreateTaskSendMsg()
  taskService:CreateTaskSendMsg(TaskType.baoku)
end

function activityTreasureService:SetGetTaskCfg()
  taskService:SetGetTaskCfg()
end

function activityTreasureService:SetGetTaskStatue(ids)
  taskService:SetGetTaskStatue(ids)
end

function activityTreasureService:SetGetGiftInfo()
  taskService:SetGetGiftInfo()
end

function activityTreasureService:SetReceiveGift(taskId)
  taskService:SetReceiveGift(taskId)
end

function activityTreasureService:SetTriggerTask(taskType, taskItemId, taskValue)
  taskService:SetTriggerTask(taskType, taskItemId, taskValue)
end

function activityTreasureService:SendTaskMsg()
  taskService:SendTaskMsg()
end

function activityTreasureService:RefreshTaskStatus()
  taskService:RefreshTaskStatus(TaskType.baoku)
end
