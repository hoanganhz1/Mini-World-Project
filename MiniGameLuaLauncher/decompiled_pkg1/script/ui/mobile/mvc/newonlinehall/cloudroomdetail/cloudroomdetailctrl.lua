local CloudRoomDetailCtrl = Class("CloudRoomDetailCtrl", ClassList.UIBaseCtrl)

function CloudRoomDetailCtrl:Create(param)
  return ClassList.CloudRoomDetailCtrl.new(param)
end

function CloudRoomDetailCtrl:Init(param)
  self.define.ReportMain = "11"
  self.define.ReportCID = "MINI_MLMAP_INTRO_1"
  self.define.ReportFunc = self:FuncHandler(self, CloudRoomDetailCtrl.ReportEvent)
end

function CloudRoomDetailCtrl:Start()
end

function CloudRoomDetailCtrl:CloseSelfFrame()
  GetInst("UIManager"):Close(self.define.uiName)
end

function CloudRoomDetailCtrl:Refresh()
  if not self.model:CheckIncomingParam() then
    self:CloseSelfFrame()
    return
  end
  self.view:Refresh()
  self.view:RefreshDetailUI(self.model:GetRoomDesc(), self.model:GetRoleProfile())
  self.view.root:AddLevelRecursive()
end

function CloudRoomDetailCtrl:Reset()
  self.view:Reset()
end

function CloudRoomDetailCtrl:FuncHandler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function CloudRoomDetailCtrl:CloseBtn_OnClick()
  Log("CloseBtn_OnClick:")
  self:ReportEvent("Close", "click")
  self:CloseSelfFrame()
end

function CloudRoomDetailCtrl:CloseFrame_OnClick()
  Log("CloseFrame_OnClick:")
  self:ReportEvent("MarginClick", "click")
  self:CloseSelfFrame()
end

function CloudRoomDetailCtrl:CopyServerID()
  self:ReportEvent("CloudIdDuplicate", "click")
  local txt_ = self.model:GetRoomDesc()._k_
  local copytext = string.gsub(txt_, "_", "-")
  GetClientInfo():clickCopy(copytext)
  ShowGameTipsWithoutFilter(copytext .. " " .. GetS(739), 3)
end

function CloudRoomDetailCtrl:LookGameBtn_OnClick()
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "RFIIGMB")
  local map_type = self.model:GetRoomDesc().fromowid
  if map_type then
    Log("map_type = " .. map_type)
    ShowMiniWorksMapDetailByMapID(map_type)
    self:ReportEvent("Maplookup", "click")
    self:CloseSelfFrame()
  end
end

function CloudRoomDetailCtrl:EnterMapBtn_OnClick()
  print("CloudRoomDetailCtrl:EnterMapBtn_OnClick()")
  Log("JoinGameBtn_OnClick:")
  self:ReportEvent("JoinButton", "click")
  local roomDesc = self.model:GetRoomDesc()
  local rdReport = AllRoomManager:CalculateRoomDescReportTb(roomDesc) or {}
  if roomDesc then
    local external_state, external_t_scheme, external_map = GetInst("ExternalRecommendMgr"):GetJumpRoomFrameInfo()
    if external_state and roomDesc and external_t_scheme and tostring(external_t_scheme.zb_wid) == tostring(roomDesc.fromowid) then
      GetInst("ExternalRecommendMgr"):SetCurZBInfo(external_map.owid, external_t_scheme, external_map.share_version)
    end
    GetInst("RoomService"):EnterRoomByDesc(self:GetReportSlot(), false, roomDesc)
  end
  EnterMapReport = {
    sceneid = self:GetReportSID(),
    cardid = self:GetReportCID(),
    compid = "JoinButton",
    slot = self:GetReportSlot(),
    cid = tostring(rdReport.cid or 0),
    standby1 = rdReport.standby1
  }
  InsertStandReportGameJoinParamArg({
    sceneid = self:GetReportSID(),
    cardid = self:GetReportCID(),
    compid = "JoinButton",
    slot = self:GetReportSlot(),
    standby1 = rdReport.standby1,
    trace_id = self.model:GetReportTraceid()
  })
  GetInst("ReportGameDataManager"):NewGameJoinParam(self:GetReportSID(), self:GetReportCID(), "JoinButton", self.model:GetReportTraceid())
  local cid = rdReport.cid or 0
  GetInst("ReportGameDataManager"):SetCId(cid)
  GetInst("ReportGameDataManager"):SetJoinSlot(self:GetReportSlot())
  self:ReportEvent("JoinButton", "click")
end

function CloudRoomDetailCtrl:RefreshViolationRef()
  self.view:UpdateReportBtnAndViolationBtn(self.model:GetRoomDesc())
end

function CloudRoomDetailCtrl:ViolationBtn_OnClick()
  local uin, roomid = self.model:GetRoomUinAndRoomID()
  if uin ~= AccountManager:getUin() then
    return
  end
  local roomDesc = self.model:GetRoomDesc() or {}
  if IsCSRoomViolation(roomDesc.open_svr) then
    if roomDesc.appeal then
      ShowGameTipsWithoutFilter(GetS(9786))
    else
      local function cbRefreshFunc()
        if self.view.root:IsShown() then
          self.view:RefreshDetailUI(self.model:GetRoomDesc(), self.model:GetRoleProfile())
        end
      end
      
      local haveChecked = getkv("cshaveChecked_" .. key)
      if haveChecked then
        local lefttime = roomDesc.expire_time - getServerTime()
        GetInst("UIManager"):Open("CloudServerAppeal", {
          roomId = roomid,
          leftTime = lefttime,
          callbackFunc = cbRefreshFunc
        })
      else
        MessageBox(31, GetS(9780), function(btn)
          if btn == "right" then
            setkv("cshaveChecked_" .. key, true)
            self:RefreshViolationRef()
          end
        end)
      end
    end
  end
end

function CloudRoomDetailCtrl:ReportBtn_OnClick()
  local uin, roomid = self.model:GetRoomUinAndRoomID()
  local roomDesc = self.model:GetRoomDesc()
  local wid = roomDesc.fromowid
  self:ReportEvent("MapReport", "click")
  GetInst("UIManager"):Open("CloudServerReportingSys", {
    tid = 110,
    opUin = uin,
    nickname = "",
    wid = wid,
    title = GetS(10517) .. "#c1ec832" .. GetS(10569),
    roomId = roomid,
    exitCleaning = true
  })
end

function CloudRoomDetailCtrl:CollocBtn_OnClick()
  local info = self.model:GetIncomingParam()
  local serverid = self.model:GetRoomDesc()._k_
  self:ReportEvent("MapCollect", "click")
  if CSCollectRoom:IsCollectRoom(serverid) then
    threadpool:work(function()
      if ns_version and ns_version.proxy_url then
        local url = ns_version.proxy_url .. "/miniw/map?act=delCollect&uin_room_id=" .. serverid .. "&" .. http_getS1Map()
        print("CollocBtn_OnClick deleteCollect", url)
        
        local function callback(ret)
          self:RespCollectRoomDelete(ret)
        end
        
        ns_http.func.rpc(url, callback, nil, nil, true)
      end
    end)
  else
    threadpool:work(function()
      if ns_version and ns_version.proxy_url then
        local url = ns_version.proxy_url .. "/miniw/map?act=addCollect&uin_room_id=" .. serverid .. "&" .. http_getS1Map()
        print("CollocBtn_OnClick addCollect", url)
        
        local function callback(ret)
          self:RespCollectRoomAdd(ret)
        end
        
        ns_http.func.rpc(url, callback, nil, nil, true)
      end
    end)
  end
end

function CloudRoomDetailCtrl:RespCollectRoomDelete(ret)
  if ret and ret.ret and ret.ret == 0 then
    local info = self.model:GetRoomDesc()
    CSCollectRoom:DeleteCollectRoom(info._k_)
    self.view:UpCollocBtnIcon(false)
    info.collect_num = self.view:ReduceCollocNum(info.collect_num)
  else
    ns_error_msg.show(ret, 3)
  end
end

function CloudRoomDetailCtrl:RespCollectRoomAdd(ret)
  print("RespCollectRoomAdd", ret)
  if ret and ret.ret and ret.ret == 0 then
    local info = self.model:GetRoomDesc()
    CSCollectRoom:AddCollectRoom(info._k_, info)
    self.view:UpCollocBtnIcon(true)
    info.collect_num = self.view:AddCollocNum(info.collect_num)
  elseif ret and ret.msg and type(ret.msg) == "string" and ret.msg == "list_size_limit" then
    ShowGameTips(GetS(9701), 3)
  else
    ns_error_msg.show(ret, 3)
  end
end

function CloudRoomDetailCtrl:GetReportSID()
  return self.define.ReportMain
end

function CloudRoomDetailCtrl:GetReportCID()
  return self.define.ReportCID
end

function CloudRoomDetailCtrl:GetReportSlot()
  return self.model:GetReportSlot()
end

function CloudRoomDetailCtrl:GetReportEventTb()
  local roomDesc = self.model:GetRoomDesc()
  local rdReport = AllRoomManager:CalculateRoomDescReportTb(roomDesc) or {}
  return {
    cid = rdReport.cid or "0"
  }
end

function CloudRoomDetailCtrl:ReportEvent(oID, event, evtTab)
  local sID = self:GetReportSID()
  local cID = self:GetReportCID()
  local eventTb = evtTab or self:GetReportEventTb()
  eventTb.trace_id = self.model:GetReportTraceid()
  standReportEvent(sID, cID, oID, event, eventTb)
end
