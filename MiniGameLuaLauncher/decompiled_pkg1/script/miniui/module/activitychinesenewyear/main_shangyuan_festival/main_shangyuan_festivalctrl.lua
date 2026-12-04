local main_shangyuan_festivalCtrl = Class("main_shangyuan_festivalCtrl", ClassList.UIBaseCtrl)

function main_shangyuan_festivalCtrl:Create(param)
  return ClassList.main_shangyuan_festivalCtrl.new(param)
end

function main_shangyuan_festivalCtrl:Init(param)
  self.super:Init(param)
end

function main_shangyuan_festivalCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function main_shangyuan_festivalCtrl:Refresh()
  self.super:Refresh()
  self.view:UpdateTaskPageBg()
  GetInst("RoomService"):ReqMapSupportQuickupRent(GetInst("TangDynastyDataManager").shangyuan_config.mapId)
  self:init_lantern()
  self:init_data()
  if isSendedReport == false then
    standReportEvent("9806", "SNIPER_GOD", "", "view", {
      standby1 = GetInst("TangDynastyDataManager").shangyuan_status.exchange_num
    })
    isSendedReport = true
  end
  local _trans = self.view.root:getTransition("shangdengba")
  GetInst("MiniUIComponents"):run(_trans, "Transition.play")
  local configMarket = GetInst("chinesenewyearMgr").configShangyuan
  if configMarket then
    local _, _, _, m, d = string.find(configMarket.startTime, "(%d+)-(%d+)-(%d+)")
    local _, _, _, m1, d1 = string.find(configMarket.endTime, "(%d+)-(%d+)-(%d+)")
    local lang = get_game_lang()
    if lang == GameEnum.eLang.eMSA or lang == GameEnum.eLang.eGER or lang == GameEnum.eLang.eITA or lang == GameEnum.eLang.eRUS or lang == GameEnum.eLang.eVIE or lang == GameEnum.eLang.eARA then
      self.view.root:getChild("title_time"):setText(string.format(GetS(50506), d, m, d1, m1))
    else
      self.view.root:getChild("title_time"):setText(string.format(GetS(50506), m, d, m1, d1))
    end
  end
  GetInst("timeReqMgr"):on("main_shangyuan_festivalCtrl", bind(function()
    GetInst("TangDynastyDataManager"):ReqLanternStatus(function(ret)
      if not GetInst("MiniUIManager"):GetCtrl("main_shangyuan_festival") then
        return
      end
      if ret and ret.ret == 0 then
        self:Refresh()
      end
    end)
  end, self), nil, 5)
end

function main_shangyuan_festivalCtrl:Reset()
  isSendedReport = false
  self.super:Reset()
  GetInst("timeReqMgr"):off("main_shangyuan_festivalCtrl")
end

function main_shangyuan_festivalCtrl:FGUIHandleEvent(eventName)
end

function main_shangyuan_festivalCtrl:Btn_rulesClick(obj, context)
  GetInst("chinesenewyearMgr"):openHelpUI(GetS(50530))
end

function main_shangyuan_festivalCtrl:Btn_closeClick(obj, context)
  standReportEvent("9806", "SNIPER_GOD", "Close", "click")
  GetInst("MiniUIManager"):CloseUI("main_shangyuan_festivalAutoGen")
end

function main_shangyuan_festivalCtrl:Btn_enterClick(obj, context)
  threadpool:work(function()
    standReportEvent("9806", "SNIPER_GOD", "EnterButton", "click")
    InsertStandReportGameJoinParamArg({
      sceneid = "9806",
      cardid = "SNIPER_GOD",
      compid = "EnterButton"
    })
    GetInst("ReportGameDataManager"):NewGameJoinParam("9806", "SNIPER_GOD", "EnterButton")
    if SetCurrentSceneForCloudServer and type(SetCurrentSceneForCloudServer) == "function" then
      SetCurrentSceneForCloudServer(CloudEnterGameScene.activity)
    end
    local mapId = GetInst("TangDynastyDataManager").shangyuan_config.mapId
    ReqMapInfo({mapId}, function(maps)
      EnterMap(maps, nil, function(ret)
        if not ret then
          ShowGameTips(GetS(35888))
        else
          GetInst("chinesenewyearMgr"):SetBackUI(71)
        end
      end)
    end)
  end)
  standReportEvent("9806", "LANTREN_FESTIVAL", "EnterButton", "click")
end

function main_shangyuan_festivalCtrl:lantern_onClick(obj, context)
  obj:getChild("n7"):setVisible(true)
  obj:getChild("n7"):setFrame(0)
  threadpool:delay(0.5, function()
    obj:getChild("n7"):setVisible(false)
  end)
  local lantern_tasks = GetInst("TangDynastyDataManager").shangyuan_status.tasks
  for k, v in ipairs(lantern_tasks) do
    if v.status ~= 2 then
      local lantern_mission = GetInst("TangDynastyDataManager").shangyuan_config.mission
      standReportEvent("9806", "SNIPER_GOD", "WaterBool", "click", {
        standby1 = lantern_mission[k].target
      })
      GetInst("MiniUIManager"):OpenUI("main_popup_dlxyzh", "miniui/miniworld/activity_Water_Carnival", "main_popup_dlxyzhAutoGen", {
        index = k,
        cb = function()
          self:init_lantern()
          self:init_data()
        end
      })
      break
    end
  end
end

function main_shangyuan_festivalCtrl:init_lantern()
  local shangyuan_status = GetInst("TangDynastyDataManager").shangyuan_status
  local lantern_tasks = GetInst("TangDynastyDataManager").shangyuan_config.mission
  local lighting = 0
  for k, v in ipairs(shangyuan_status.tasks) do
    self.view:SetLantern(k, v.status)
    if v.status ~= 2 then
      lighting = k
      break
    end
  end
  if lighting == 0 then
    return
  end
  if lighting <= 5 then
    self.view:SetLantern(lighting, 1, lantern_tasks[lighting].target)
  end
  for k = lighting + 1, 5 do
    self.view:SetLantern(k, 0)
  end
end

function main_shangyuan_festivalCtrl:init_data()
  local shangyuan_status = GetInst("TangDynastyDataManager").shangyuan_status
  local shangyuan_config = GetInst("TangDynastyDataManager").shangyuan_config
  self.view:init_data(shangyuan_status, shangyuan_config)
end
