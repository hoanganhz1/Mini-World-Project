local main_mapCtrl = Class("main_mapCtrl", ClassList.UIBaseCtrl)
local isSendedReport = false

function main_mapCtrl:Create(param)
  return ClassList.main_mapCtrl.new(param)
end

function main_mapCtrl:Init(param)
end

function main_mapCtrl:Start()
end

function main_mapCtrl:Refresh()
  self:setConfigView()
  GetInst("chinesenewyearMgr"):reqMission(5, 5, {event = 1, value = 1}, function(retstr)
    local ret = safe_string2table(retstr)
    if ret and ret.ret and ret.ret == 0 then
      if ret.msg and ret.msg.exchange_num then
        local ctrl = GetInst("MiniUIManager"):GetCtrl("main_map")
        if ctrl then
          ctrl:updateExchangeNum(ret.msg.exchange_num)
        end
      end
    elseif not ret or ret.msg then
    end
  end)
  GetInst("chinesenewyearMgr"):reqMission(1, 3, nil, function(retstr)
    local ret = safe_string2table(retstr)
    threadpool:work(function()
      if ret.ret ~= 0 then
        return
      end
      local ctrl = GetInst("MiniUIManager"):GetCtrl("main_map")
      if not ctrl then
        return
      end
      local dataMgr = GetInst("TangDynastyDataManager")
      dataMgr.itemNum = ret.msg.exchange_num
      dataMgr:UpdateTangPeopleTask(ret.msg)
      local taskData = dataMgr:GetXiaoTangRenList()[1]
      local isClicked = getkv("main_map_isClicked")
      if taskData.status == 1 and not isClicked then
        ctrl.view.widgets.ctrl_newbie:setSelectedIndex(1)
      else
        ctrl.view.widgets.ctrl_newbie:setSelectedIndex(0)
      end
    end)
  end)
end

function main_mapCtrl:updateExchangeNum(exchange_num)
  if self.view then
    self.view.widgets.itemNum:setText(tostring(exchange_num))
    if isSendedReport == false then
      standReportEvent("9806", "CARNIVAL_MAINPAGE", "MainPage", "view", {standby1 = exchange_num})
      isSendedReport = true
    end
  end
end

function main_mapCtrl:Reset()
  isSendedReport = false
end

function main_mapCtrl:FGUIHandleEvent(eventName)
end

function main_mapCtrl:Btn_marketClick(obj, context)
  GetInst("chinesenewyearMgr"):openMarketUI()
end

function main_mapCtrl:Btn_yearbeastClick(obj, context)
  GetInst("chinesenewyearMgr"):openYearbeastUI()
end

function main_mapCtrl:Btn_mlbxtrClick(obj, context)
  GetInst("chinesenewyearMgr"):openMlbxtrUI()
end

function main_mapCtrl:Btn_mlbxtrNewbieClick(obj, context)
  GetInst("chinesenewyearMgr"):openMlbxtrUI()
end

function main_mapCtrl:Btn_moneyGodClick(obj, context)
end

function main_mapCtrl:Btn_tangyearClick(obj, context)
end

function main_mapCtrl:Btn_shangyuanClick(obj, context)
  GetInst("chinesenewyearMgr"):openShangyuanUI()
end

function main_mapCtrl:CloseButtonClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_mapAutoGen")
  standReportEvent("9806", "CARNIVAL_MAINPAGE", "Close", "click")
end

function main_mapCtrl:BtnHelpClick(obj, context)
  GetInst("chinesenewyearMgr"):openHelpUI(GetS(50548))
  standReportEvent("9806", "CARNIVAL_MAINPAGE", "HelpButton", "click")
end

function main_mapCtrl:setConfigView()
end

function main_mapCtrl:refreshLabelByTime(label, ctrl, configData, titleStr)
  local stateNum = GetInst("chinesenewyearMgr"):getActivityTimeState(configData.startTime, configData.endTime)
  ctrl:setSelectedIndex(stateNum)
  if stateNum == 0 then
    local _, _, y1, m1, d1, _, _, _ = string.find(configData.startTime, "(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)")
    label:setText(string.format(GetS(102044), m1, d1))
  elseif stateNum == 1 then
    label:setText(titleStr)
  else
    label:setText(GetS(102043))
  end
end
