local main_tangyearCtrl = Class("main_tangyearCtrl", ClassList.UIBaseCtrl)
local isSendedReport = false

function main_tangyearCtrl:Create(param)
  return ClassList.main_tangyearCtrl.new(param)
end

function main_tangyearCtrl:Init(param)
end

function main_tangyearCtrl:Start()
  self.view:OnStart()
end

function main_tangyearCtrl:FGUIHandleEvent(eventName)
end

local serverMsg

function main_tangyearCtrl:setServerMsg(msg)
  serverMsg = msg
end

function main_tangyearCtrl:getServerMsg()
  return serverMsg
end

function main_tangyearCtrl:Reset()
  isSendedReport = false
  self.super:Reset()
  self:setServerMsg(nil)
  GetInst("timeReqMgr"):off("main_tangyearCtrl")
end

function main_tangyearCtrl:Btn_closeClick(obj, context)
  local param = self.model:GetIncomingParam()
  if param and param.callback then
    param:callback()
  end
  standReportEvent("9806", "CRYSTAL_LION", "Close", "click")
  GetInst("MiniUIManager"):CloseUI("main_tangyearAutoGen")
end

function main_tangyearCtrl:Btn_helpClick(obj, context)
  GetInst("chinesenewyearMgr"):openHelpUI(GetS(50540))
end

function main_tangyearCtrl:Refresh()
  GetInst("RoomService"):ReqMapSupportQuickupRent(GetInst("chinesenewyearMgr").configTangyear.mapId)
  self:setConfigView()
  local serverMsg = self:getServerMsg()
  if not serverMsg then
    self:getServerData()
  else
    self:setServerMsgView()
  end
  GetInst("timeReqMgr"):on("main_tangyearCtrl", bind(function()
    GetInst("chinesenewyearMgr"):reqMission(1, 1, nil, self:handler(self, self.taskDataCalBack))
  end, self), nil, 5)
end

function main_tangyearCtrl:setConfigView()
  local configTangyear = GetInst("chinesenewyearMgr").configTangyear
  local _, _, _, m, d = string.find(configTangyear.startTime, "(%d+)-(%d+)-(%d+)")
  local _, _, _, m1, d1 = string.find(configTangyear.endTime, "(%d+)-(%d+)-(%d+)")
  local lang = get_game_lang()
  if lang == GameEnum.eLang.eMSA or lang == GameEnum.eLang.eGER or lang == GameEnum.eLang.eITA or lang == GameEnum.eLang.eRUS or lang == GameEnum.eLang.eVIE or lang == GameEnum.eLang.eARA then
    self.view.widgets.timeTxt:setText(string.format(GetS(50506), d, m, d1, m1))
  else
    self.view.widgets.timeTxt:setText(string.format(GetS(50506), m, d, m1, d1))
  end
  self.view.widgets.task1Title:setText(configTangyear.mission[1].name)
  self.view.widgets.task2Title:setText(configTangyear.mission[2].name)
  self.view.widgets.task3Title:setText(configTangyear.mission[3].name)
  self.view.widgets.task1RewardNumTxt:setText("x" .. tostring(configTangyear.mission[1].bonus[1].num))
  self.view.widgets.task2RewardNumTxt:setText("x" .. tostring(configTangyear.mission[2].bonus[1].num))
  self.view.widgets.task3RewardNumTxt:setText("x" .. tostring(configTangyear.mission[3].bonus[1].num))
end

function main_tangyearCtrl:setServerMsgView()
  local serverMsg = self:getServerMsg()
  if not serverMsg then
    return
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl("main_tangyear")
  if not ctrl then
    return
  end
  local configTangyear = GetInst("chinesenewyearMgr").configTangyear
  if isSendedReport == false then
    standReportEvent("9806", "CRYSTAL_LION", "", "view", {
      stanby1 = serverMsg.exchange_num
    })
    isSendedReport = true
  end
  self.view.widgets.numTxt:setText(tostring(serverMsg.exchange_num))
  local ctrl = GetInst("MiniUIManager"):GetCtrl("main_map")
  if ctrl then
    ctrl:updateExchangeNum(serverMsg.exchange_num)
  end
  self.view.widgets.task1Ctrl:setSelectedIndex(serverMsg.tasks[1].status)
  self.view.widgets.task2Ctrl:setSelectedIndex(serverMsg.tasks[2].status)
  self.view.widgets.task3Ctrl:setSelectedIndex(serverMsg.tasks[3].status)
end

function main_tangyearCtrl:getServerData()
  GetInst("chinesenewyearMgr"):reqMission(1, 1, nil, self:handler(self, self.taskDataCalBack))
end

function main_tangyearCtrl:Task1GetBtnClick(obj, context)
  standReportEvent("9806", "CRYSTAL_LION", "RewardButton", "click", {standby1 = 1})
  GetInst("chinesenewyearMgr"):reqMission(3, 1, {taskId = 1}, self:handler(self, self.taskDataCalBack))
end

function main_tangyearCtrl:Task2GetBtnClick(obj, context)
  standReportEvent("9806", "CRYSTAL_LION", "RewardButton", "click", {standby1 = 2})
  GetInst("chinesenewyearMgr"):reqMission(3, 1, {taskId = 2}, self:handler(self, self.taskDataCalBack))
end

function main_tangyearCtrl:Task3GetBtnClick(obj, context)
  standReportEvent("9806", "CRYSTAL_LION", "RewardButton", "click", {standby1 = 3})
  GetInst("chinesenewyearMgr"):reqMission(3, 1, {taskId = 3}, self:handler(self, self.taskDataCalBack))
end

function main_tangyearCtrl:Task4GetBtnClick(obj, context)
  standReportEvent("9806", "CRYSTAL_LION", "RewardButton", "click", {standby1 = 4})
  GetInst("chinesenewyearMgr"):reqMission(3, 1, {taskId = 4}, self:handler(self, self.taskDataCalBack))
end

function main_tangyearCtrl:reportTask3()
  GetInst("chinesenewyearMgr"):reqMission(2, 1, {event = 31, value = 1}, self:handler(self, self.taskDataCalBack))
end

function main_tangyearCtrl:Task1GoBtnClick(obj, context)
  standReportEvent("9806", "CRYSTAL_LION", "GoButton", "click", {standby1 = 1})
  InsertStandReportGameJoinParamArg({
    sceneid = "9806",
    cardid = "CRYSTAL_LION",
    compid = "GoButton"
  })
  GetInst("ReportGameDataManager"):NewGameJoinParam("9806", "CRYSTAL_LION", "GoButton")
  self:enterMap()
end

function main_tangyearCtrl:Task2GoBtnClick(obj, context)
  standReportEvent("9806", "CRYSTAL_LION", "GoButton", "click", {standby1 = 2})
  InsertStandReportGameJoinParamArg({
    sceneid = "9806",
    cardid = "CRYSTAL_LION",
    compid = "GoButton"
  })
  GetInst("ReportGameDataManager"):NewGameJoinParam("9806", "CRYSTAL_LION", "GoButton")
  self:enterMap()
end

function main_tangyearCtrl:Task3GoBtnClick(obj, context)
  standReportEvent("9806", "CRYSTAL_LION", "GoButton", "click", {standby1 = 3})
  InsertStandReportGameJoinParamArg({
    sceneid = "9806",
    cardid = "CRYSTAL_LION",
    compid = "GoButton"
  })
  GetInst("ReportGameDataManager"):NewGameJoinParam("9806", "CRYSTAL_LION", "GoButton")
  self:enterMap()
end

function main_tangyearCtrl:Task4GoBtnClick(obj, context)
  standReportEvent("9806", "CRYSTAL_LION", "GoButton", "click", {standby1 = 4})
  InsertStandReportGameJoinParamArg({
    sceneid = "9806",
    cardid = "CRYSTAL_LION",
    compid = "GoButton"
  })
  GetInst("ReportGameDataManager"):NewGameJoinParam("9806", "CRYSTAL_LION", "GoButton")
  self:enterMap()
end

function main_tangyearCtrl:Btn_goClick(obj, context)
  standReportEvent("9806", "CRYSTAL_LION", "EnterButton", "click")
  InsertStandReportGameJoinParamArg({
    sceneid = "9806",
    cardid = "CRYSTAL_LION",
    compid = "EnterButton"
  })
  GetInst("ReportGameDataManager"):NewGameJoinParam("9806", "CRYSTAL_LION", "EnterButton")
  self:enterMap()
end

function main_tangyearCtrl:enterMap()
  threadpool:work(function()
    local mapId = GetInst("chinesenewyearMgr").configTangyear.mapId
    ReqMapInfo({mapId}, function(maps)
      if SetCurrentSceneForCloudServer and type(SetCurrentSceneForCloudServer) == "function" then
        SetCurrentSceneForCloudServer(CloudEnterGameScene.activity)
      end
      EnterMap(maps, nil, function(ret)
        if not ret then
          ShowGameTips(GetS(35888))
        else
          GetInst("chinesenewyearMgr"):reqMission(2, 1, {event = 1, value = 1}, nil)
          GetInst("chinesenewyearMgr"):SetBackUI(66)
        end
      end)
    end)
  end)
end

function main_tangyearCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function main_tangyearCtrl:taskDataCalBack(retstr)
  if not GetInst("MiniUIManager"):GetCtrl("main_tangyear") then
    return
  end
  local ret = safe_string2table(retstr)
  if ret and ret.ret and ret.ret == 0 then
    self:setServerMsg(ret.msg)
    self:setServerMsgView()
    local serverMsg = self:getServerMsg()
    if serverMsg and serverMsg.bonus then
      local rewardItems = serverMsg.bonus.items or {}
      if serverMsg.bonus.share and 0 < #serverMsg.bonus.share then
        for key, value in pairs(serverMsg.bonus.share) do
          table.insert(rewardItems, value)
        end
      end
      if 0 < #rewardItems then
        for i = 1, #rewardItems do
          ChineseNewYearRewardUI(12934, rewardItems[i].num)
        end
      end
    end
  elseif not ret or ret.msg then
  end
end
