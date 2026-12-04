local service = Class("CompetitionLotteryService")

function service:ReqCfg()
end

function service:CreateConvertMsg()
  convertService:CreateConvertSendMsg(NoticeExchangeType.worldCub)
end

function service:SetConvertItemRecord(preIds)
  convertService:SetConvertItemRecord(preIds)
end

function service:SetConvertCountReq()
  convertService:SetConvertRecord()
end

function service:SetReqConvert(preId, num)
  convertService:SetConvertReq(preId, num, "\228\184\150\231\149\140\230\157\175", convertService_convertType.LotteryConvert)
end

function service:SendConvertMsg()
  convertService:SendTreasureMsg()
end

function service:CreateTaskMsg()
  taskService:CreateTaskSendMsg(TaskType.worldCub)
end

function service:SetGetTaskCfg()
  taskService:SetGetTaskCfg()
end

function service:SetGetGiftInfo()
  taskService:SetGetGiftInfo()
end

function service:SendTaskMsg()
  taskService:SendTaskMsg()
end

function service:SetReceiveGift(taskId)
  taskService:SetReceiveGift(taskId)
end

function service:RefreshTaskStatus()
  taskService:RefreshTaskStatus(TaskType.worldCub)
end

if not _G.CompetitionLotteryService then
  _G.CompetitionLotteryService = service:new()
end
