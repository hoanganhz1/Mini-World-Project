local GameVmReport = {}

function GameVmReport:init()
  self.m_playerinfo = {}
  self.m_pool = {}
  self.m_ownmap = 0
  self.MaxLen = 1
  self.m_sendix = 0
  self.m_bEnabled = false
  self.ownuin = 0
end

function GameVmReport:OnEnterWorld()
  self.m_sendix = 0
  self.m_bEnabled = false
  local owid = WorldMgr and WorldMgr:getFromWorldID() or 0
  if 0 < owid then
    local wdesc = AccountManager:findWorldDesc(owid)
    if wdesc then
      local authorUin = wdesc.realowneruin
      if authorUin and 0 < authorUin and ns_version and ns_version.trigger_data then
        self.ownuin = authorUin
        self.m_bEnabled = check_apiid_ver_conditions_in_cloudsever(ns_version.trigger_data, false)
      end
    end
  end
end

function GameVmReport:OnLeaveWorld()
  self.m_sendix = 0
  for k, v in pairs(self.m_playerinfo) do
    self:ReportDataToSever(k, false)
  end
  self.m_playerinfo = {}
  self.ownuin = 0
end

function GameVmReport:GetBaseInfo()
  local tab = {}
  table.insert(tab, AccountManager:getUin() or "nil")
  table.insert(tab, GetClientInfo():getApiId() or "nil")
  table.insert(tab, GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "")
  table.insert(tab, get_game_session_id() or "")
  table.insert(tab, get_game_lang() or "nil")
  table.insert(tab, get_game_country() or "nil")
  return tab
end

function GameVmReport:ReqClientInfo(uin)
  if not uin then
    return
  end
  local key = tostring(uin)
  if not self.m_playerinfo[key] then
    if CurMainPlayer and CurMainPlayer:getUin() ~= uin or ns_SRR and ns_SRR.cloud_mode == 1 then
      _G.SandboxLuaMsg.sendToClient(uin, _G.SANDBOX_LUAMSG_NAME.UGC.TRIGGER_STANDREPORTT_TOCLIENT, {key = "init_info"})
    else
      local tab = self:GetBaseInfo()
      self:Handle2Host(tab)
    end
  end
end

function GameVmReport:PlayerLeaveGame(uin)
  if not uin then
    return
  end
  uin = tostring(uin)
  self:ReportDataToSever(uin, true)
  self.m_playerinfo[uin] = nil
  self.m_pool[uin] = nil
end

function GameVmReport:ReportBaseInfoToHost()
  local tab = self:GetBaseInfo()
  _G.SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.UGC.TRIGGER_STANDREPORTT_TOHOST, {key = "init_info", data = tab})
end

function GameVmReport:Handle2Client(content)
  if content.key == "init_info" then
    self:ReportBaseInfoToHost()
  end
end

function GameVmReport:Handle2Host(content)
  if content then
    local uin = content[1]
    uin = tostring(uin)
    if uin ~= "" and uin ~= "nil" and WorldMgr then
      self.m_playerinfo[uin] = {
        uin = content[1],
        apiid = content[2],
        version = content[3],
        game_session = content[4],
        lang = content[5],
        country = content[6],
        owid = WorldMgr:getFromWorldID(),
        sendcount = 0,
        chtime = os.time()
      }
      self:ReportDataToSever(uin, false)
    end
  end
end

function GameVmReport:CollectInfo(uin, eventstr)
  if self.m_bEnabled then
    local key = tostring(uin)
    if not self.m_pool[key] then
      self.m_pool[key] = {}
    end
    self.m_sendix = self.m_sendix + 1
    table.insert(self.m_pool[key], {
      value = eventstr,
      ix = self.m_sendix
    })
    if not self.m_playerinfo[key] then
      self:ReqClientInfo(uin)
    else
      self:ReportDataToSever(key, false)
    end
  end
end

function GameVmReport:ReportDataToSever(uin, bforce)
  if not self.m_pool[uin] then
    return
  end
  if #self.m_pool[uin] >= self.MaxLen or bforce then
    local curtime = os.time()
    local data = self.m_playerinfo[uin]
    if data then
      for i = 1, #self.m_pool[uin] do
        if curtime - self.m_playerinfo[uin].chtime <= 60 then
          if self.m_playerinfo[uin].sendcount <= 100 then
            local eventTb = {
              standby1 = self.m_pool[uin][i].value,
              standby2 = tostring(uin),
              standby3 = data.game_session,
              standby4 = self.m_pool[uin][i].ix,
              standby5 = self.ownuin
            }
            self.m_playerinfo[uin].sendcount = self.m_playerinfo[uin].sendcount + 1
            self:_MakeStandData("", data.owid, "", "", eventTb)
          else
          end
        else
          self.m_playerinfo[uin].sendcount = 0
          self.m_playerinfo[uin].chtime = curtime
        end
      end
      self.m_pool[uin] = {}
    end
  end
end

function GameVmReport:_MakeStandData(sID, cID, oID, event, eventTb)
  if not MiniStandInData or not self.m_bEnabled then
    return
  end
  local data = MiniStandInData()
  if data then
    data.eventinfo.report_sheet_addr = 70001
    data.sceneInfo.scene_id = sID or ""
    data.sceneInfo.card_id = cID or ""
    data.eventinfo.comp_id = oID or ""
    data.eventinfo.cid = cID or ""
    data.eventinfo.event_code = event or ""
    data.eventinfo.server_ts = getServerTime()
    for key, value in pairs(eventTb) do
      data.eventinfo[key] = value
    end
    if ReportMgr and ReportMgr.standReport then
      ReportMgr:standReport(data)
    end
  end
end

GameVmReport:init()
_G.GameVmReport = GameVmReport
