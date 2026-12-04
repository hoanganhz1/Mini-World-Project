_G.strongPopQueueCfg = {
  pageCd = 0.2,
  maxPopViewNum = 3,
  groupNum = 5,
  maxPopNum = 7,
  maxDownLoadNum = 2,
  downLoadWaitTime = 2,
  groupWaitTime = 600,
  nextWaitTime = 0,
  minSelfTime = 1,
  defaultSelfTime = 86400,
  groupTime = 30,
  popType_strongPopView = 2,
  popType_activity = 1,
  popType_fineActivity = 3,
  popType_newerWindow = 4,
  fineActivity_Order_Num = 100000,
  newer_Task_Order_Num = -1,
  sortType_AllData = "sortType_AllData",
  sortType_DownLoadData = "sortType_DownLoadData"
}
local strongPopCfg = {
  cfg = nil,
  index = 1,
  popType = strongPopQueueCfg.popType_strongPopView,
  addPopFunc = function(cfg)
  end
}
local strongPopRecord = {
  popTime = 10,
  outTime = 0,
  groupNum = 1
}
