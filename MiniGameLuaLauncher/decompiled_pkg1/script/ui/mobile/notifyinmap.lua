local workState = {working = 1, stop = 2}
_G.NotifyInMapMgr = {
  state = workState.stop
}

function NotifyInMapMgr:StartEvent()
  if self.state ~= workState.working then
    self.state = workState.working
  end
end

function NotifyInMapMgr:StopEvent()
  self.state = workState.stop
end

function NotifyInMapMgr:PostEvent(eventName, params)
  if self.state ~= workState.working then
    return
  end
  if self.registerEvent[eventName] then
    self.registerEvent[eventName](params)
  end
end

local function ShowTestTips(params)
  ShowGameTips(params.tipstr)
end

local function OgcSkinDefaultUseFunc(params)
  convertTokenMallService:OgcSkinDefaultUse(params)
end

NotifyInMapMgr.registerEvent = {notify_show_game_tips = ShowTestTips, notify_ogc_buy_skin_action = OgcSkinDefaultUseFunc}
