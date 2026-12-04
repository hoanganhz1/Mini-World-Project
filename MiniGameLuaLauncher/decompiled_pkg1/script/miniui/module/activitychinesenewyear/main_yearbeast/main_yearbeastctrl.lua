local main_yearbeastCtrl = Class("main_yearbeastCtrl", ClassList.UIBaseCtrl)

function main_yearbeastCtrl:Create(param)
  return ClassList.main_yearbeastCtrl.new(param)
end

function main_yearbeastCtrl:Init(param)
end

function main_yearbeastCtrl:Start()
end

function main_yearbeastCtrl:FGUIHandleEvent(eventName)
end

local serverMsg

function main_yearbeastCtrl:setServerMsg(msg)
  serverMsg = msg
end

function main_yearbeastCtrl:getServerMsg()
  return serverMsg
end

function main_yearbeastCtrl:Reset()
  self.super:Reset()
  serverMsg = nil
end

function main_yearbeastCtrl:Refresh()
  GetInst("RoomService"):ReqMapSupportQuickupRent(GetInst("chinesenewyearMgr").configYearbeast.mapId)
  self:setConfigView()
  if not serverMsg then
    self:getServerData()
  else
    self:setServerMsgView()
  end
  standReportEvent("9806", "FIGHT_YEAR_MONSTER", "FightMonsterPage", "view")
end

function main_yearbeastCtrl:setConfigView()
  local configYearbeast = GetInst("chinesenewyearMgr").configYearbeast
  local _, _, _, m, d = string.find(configYearbeast.startTime, "(%d+)-(%d+)-(%d+)")
  local _, _, _, m1, d1 = string.find(configYearbeast.endTime, "(%d+)-(%d+)-(%d+)")
  self.view.widgets.timeTxt:setText(string.format(GetS(102021), m, d, m1, d1))
  self.view.widgets.group_task1Title_txt:setText(configYearbeast.mission[1].name)
  self.view.widgets.group_task2Title_txt:setText(configYearbeast.mission[2].name)
  self.view.widgets.group_task3Title_txt:setText(configYearbeast.mission[3].name)
  self.view.widgets.group_task4Title_txt:setText(configYearbeast.mission[4].name)
  self.view.widgets.group_task1Full_txt:setText(string.format(GetS(102018), configYearbeast.mission[1].target, configYearbeast.mission[1].target))
  self.view.widgets.group_task2Full_txt:setText(string.format(GetS(102018), configYearbeast.mission[2].target, configYearbeast.mission[2].target))
  self.view.widgets.group_task3Full_txt:setText(string.format(GetS(102018), configYearbeast.mission[3].target, configYearbeast.mission[3].target))
  self.view.widgets.group_task4Full_txt:setText(string.format(GetS(102018), configYearbeast.mission[4].target, configYearbeast.mission[4].target))
  self.view.widgets.group_task1Btn_offRedbagTxt:setText(tostring(configYearbeast.mission[1].bonus[1].num))
  self.view.widgets.group_task1Btn_onRedbagTxt:setText(tostring(configYearbeast.mission[1].bonus[1].num))
  self.view.widgets.group_task2Btn_offRedbagTxt:setText(tostring(configYearbeast.mission[2].bonus[1].num))
  self.view.widgets.group_task2Btn_onRedbagTxt:setText(tostring(configYearbeast.mission[2].bonus[1].num))
  self.view.widgets.group_task3Btn_offRedbagTxt:setText(tostring(configYearbeast.mission[3].bonus[1].num))
  self.view.widgets.group_task3Btn_onRedbagTxt:setText(tostring(configYearbeast.mission[3].bonus[1].num))
  self.view.widgets.group_task4Btn_offRedbagTxt:setText(tostring(configYearbeast.mission[4].bonus[1].num))
  self.view.widgets.group_task4Btn_onRedbagTxt:setText(tostring(configYearbeast.mission[4].bonus[1].num))
end

function main_yearbeastCtrl:setServerMsgView()
  if not serverMsg then
    return
  end
  local configYearbeast = GetInst("chinesenewyearMgr").configYearbeast
  self.view.widgets.numTxt:setText(tostring(serverMsg.exchange_num))
  local ctrl = GetInst("MiniUIManager"):GetCtrl("main_map")
  if ctrl then
    ctrl:updateExchangeNum(serverMsg.exchange_num)
  end
  self.view.widgets.group_task1Pro_txt:setText(string.format(GetS(102017), serverMsg.tasks[1].progress, configYearbeast.mission[1].target))
  self.view.widgets.group_task2Pro_txt:setText(string.format(GetS(102017), serverMsg.tasks[2].progress, configYearbeast.mission[2].target))
  self.view.widgets.group_task3Pro_txt:setText(string.format(GetS(102017), serverMsg.tasks[3].progress, configYearbeast.mission[3].target))
  self.view.widgets.group_task4Pro_txt:setText(string.format(GetS(102017), serverMsg.tasks[4].progress, configYearbeast.mission[4].target))
  self.view.widgets.group_task1Ctrl:setSelectedIndex(serverMsg.tasks[1].status)
  self.view.widgets.group_task2Ctrl:setSelectedIndex(serverMsg.tasks[2].status)
  self.view.widgets.group_task3Ctrl:setSelectedIndex(serverMsg.tasks[3].status)
  self.view.widgets.group_task4Ctrl:setSelectedIndex(serverMsg.tasks[4].status)
end

function main_yearbeastCtrl:getServerData()
  GetInst("chinesenewyearMgr"):reqMission(1, 2, nil, self:handler(self, self.taskDataCalBack))
end

function main_yearbeastCtrl:EnterBtnClick(obj, context)
  threadpool:work(function()
    standReportEvent("9806", "FIGHT_YEAR_MONSTER", "FightButton", "click")
    local mapId = GetInst("chinesenewyearMgr").configYearbeast.mapId
    ReqMapInfo({mapId}, function(maps)
      if SetCurrentSceneForCloudServer and type(SetCurrentSceneForCloudServer) == "function" then
        SetCurrentSceneForCloudServer(CloudEnterGameScene.activity)
      end
      EnterMap(maps, nil, function(ret)
        if not ret then
          ShowGameTips(GetS(35888))
        else
          GetInst("chinesenewyearMgr"):SetBackUI(67)
        end
      end)
    end)
  end)
end

function main_yearbeastCtrl:CloseBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_yearbeastAutoGen")
end

function main_yearbeastCtrl:HelpBtnClick(obj, context)
  GetInst("chinesenewyearMgr"):openHelpUI(GetS(102001))
end

function main_yearbeastCtrl:Group_task1Btn_onClick(obj, context)
  GetInst("chinesenewyearMgr"):reqMission(3, 2, {taskId = 1}, self:handler(self, self.taskDataCalBack))
end

function main_yearbeastCtrl:Group_task2Btn_onClick(obj, context)
  GetInst("chinesenewyearMgr"):reqMission(3, 2, {taskId = 2}, self:handler(self, self.taskDataCalBack))
end

function main_yearbeastCtrl:Group_task3Btn_onClick(obj, context)
  GetInst("chinesenewyearMgr"):reqMission(3, 2, {taskId = 3}, self:handler(self, self.taskDataCalBack))
end

function main_yearbeastCtrl:Group_task4Btn_onClick(obj, context)
  GetInst("chinesenewyearMgr"):reqMission(3, 2, {taskId = 4}, self:handler(self, self.taskDataCalBack))
end

function main_yearbeastCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function main_yearbeastCtrl:taskDataCalBack(retstr)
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
