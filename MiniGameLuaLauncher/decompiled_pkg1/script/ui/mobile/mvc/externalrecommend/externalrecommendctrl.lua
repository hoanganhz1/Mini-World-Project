local ExternalRecommendCtrl = Class("ExternalRecommendCtrl", ClassList.UIBaseCtrl)

function ExternalRecommendCtrl:Create(param)
  return ClassList.ExternalRecommendCtrl.new(param)
end

function ExternalRecommendCtrl:Init(param)
  self.define.defaultText = "default"
  self.define.selectTypeEnum = {
    none = 0,
    type1 = 1,
    type2 = 2
  }
end

function ExternalRecommendCtrl:Start()
  print("\231\172\172\228\184\128\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  self:AddGameEvent()
end

function ExternalRecommendCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    arg1 = GameEventType.WorldChange
    self:nEvent()
  end)
end

function ExternalRecommendCtrl:Refresh()
  print("\230\175\143\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  local param = self.model:GetIncomingParam()
  if param and param.isNormal and param.data and param.data.map_info_list then
    self.view:ReSetData()
    self:UpdateLayerByMapinfo(param.data.map_info_list)
  else
    self.view:ShowFrameIsNormal(false)
    GetInst("ExternalRecommendMgr"):StandReportEventProxy("33", "MINI_EXTERNAl_START_2", "-", "view")
    GetInst("ExternalRecommendMgr"):StandReportEventProxy("33", "MINI_EXTERNAl_START_2", "Close", "view")
    GetInst("ExternalRecommendMgr"):StandReportEventProxy("33", "MINI_EXTERNAl_START_2", "Confirm", "view")
  end
end

function ExternalRecommendCtrl:PlayGameBtnOnClick()
  local standreport_enum = {
    MapDownload = {
      map_download = "map_download",
      map_pause = "map_pause",
      map_continue = "map_continue",
      map_downloaded = "map_downloaded",
      map_download_failed = "map_download_failed"
    },
    GameStart = {click = "click", game_open = "game_open"}
  }
  
  local function standreport_call_back(componentID, event_code, tb)
    if standreport_enum[componentID] and standreport_enum[componentID][event_code] then
      GetInst("ExternalRecommendMgr"):StandReportEventProxy("33", "MINI_EXTERNAl_START_1", componentID, standreport_enum[componentID][event_code], tb)
    else
      print("ExternalRecommendCtrl:PlayGameBtnOnClick\228\184\138\230\138\165\233\148\153\232\175\175   componentID:", componentID, "   event_code:", event_code)
    end
  end
  
  self.view:PlayGameBtnOnClick(standreport_call_back)
end

function ExternalRecommendCtrl:ConnectBtnOnClick()
  local map = self.model:GetCurrentMap()
  GetInst("ExternalRecommendMgr"):StandReportEventProxy("33", "MINI_EXTERNAl_START_1", "ConnectButton", "click")
  if map then
    self.view:ConnectBtnOnClick(map)
  end
end

function ExternalRecommendCtrl:UpdateLayerByMapinfo(map_info_list)
  local flagNormal = false
  map_info_list = map_info_list or {}
  for owid, src in pairs(map_info_list) do
    if owid and src and BreakLawMapControl:VerifyMapID(owid) ~= 2 then
      local map = CreateMapInfoFromHttpResp(src, src.push_comments, src.push_up3, owid)
      flagNormal = true
      self.view:ShowFrameIsNormal(true)
      local tb = {
        cid = tostring(owid)
      }
      GetInst("ExternalRecommendMgr"):StandReportEventProxy("33", "MINI_EXTERNAl_START_1", "-", "view", tb)
      GetInst("ExternalRecommendMgr"):StandReportEventProxy("33", "MINI_EXTERNAl_START_1", "Close", "view")
      GetInst("ExternalRecommendMgr"):StandReportEventProxy("33", "MINI_EXTERNAl_START_1", "ConnectButton", "view")
      GetInst("ExternalRecommendMgr"):StandReportEventProxy("33", "MINI_EXTERNAl_START_1", "GameStart", "view")
      map.owid = owid
      self.model:SetCurrentMap(map)
      self.view:UpdateExternalRecommend(map)
    end
  end
  if not flagNormal then
    self.view:ShowFrameIsNormal(false)
    GetInst("ExternalRecommendMgr"):StandReportEventProxy("33", "MINI_EXTERNAl_START_2", "-", "view")
    GetInst("ExternalRecommendMgr"):StandReportEventProxy("33", "MINI_EXTERNAl_START_2", "Close", "view")
    GetInst("ExternalRecommendMgr"):StandReportEventProxy("33", "MINI_EXTERNAl_START_2", "Confirm", "view")
  end
end

function ExternalRecommendCtrl:UpdateLayerByMapid(owidStr)
  local function call_back(ret)
    if ret and ret.map_info_list then
      for owid, src in pairs(ret.map_info_list) do
        if owid and src and BreakLawMapControl:VerifyMapID(owid) ~= 2 then
          local map = CreateMapInfoFromHttpResp(src, src.push_comments, src.push_up3, owid)
          
          map.owid = owid
          self.model:SetCurrentMap(map)
          self.view:UpdateExternalRecommend(map)
        end
      end
    end
  end
  
  self.model:ResetCurrentMap()
  self:PEC_GetSingleMapInfo(owidStr, call_back)
end

function ExternalRecommendCtrl:getMapinfoByMapid(owidStr)
  local function call_back(ret)
    if ret.map_info_list then
      for owid, src in pairs(ret.map_info_list) do
        if BreakLawMapControl:VerifyMapID(owid) ~= 2 then
          local map = CreateMapInfoFromHttpResp(src, src.push_comments, src.push_up3, owid)
          
          map.owid = owid
          self.model:SetCurrentMap(map)
        end
      end
    end
  end
  
  self.model:ResetCurrentMap()
  self:PEC_GetSingleMapInfo(owidStr, call_back)
end

function ExternalRecommendCtrl:PEC_GetSingleMapInfo(owidStr, call_back)
  if owidStr == nil then
    return
  end
  local uin = AccountManager:getUin()
  local url = mapservice.getserver() .. "/miniw/map/?act=search_maps_list&fn_list=" .. owidStr .. "&get_memo2=1" .. "&op_uin=" .. uin
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, call_back, nil, nil, true)
end

function ExternalRecommendCtrl:onEvent()
  if GetInst("UIEvtHook"):EventHook(arg1, GameEventQue:getCurEvent()) then
    return
  end
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if eventName == "GIE_RSCONNECT_RESULT" then
  elseif eventName == "GE_WORLD_CHANGE" then
    local ge = GameEventQue:getCurEvent()
    local worldchangeevent = ge.body.worldchange
    local owid = worldchangeevent.owid
    local fromowid = worldchangeevent.fromowid
    local from_tdr = true
    if worldchangeevent.from_http == 1 then
      from_tdr = false
    end
    if getglobal("ExternalRecommend"):IsShown() then
      local map = self.model:GetCurrentMap()
      if map and map.owid and tonumber(map.owid) then
        local local_owid = tonumber(map.owid)
        if (local_owid == owid or local_owid == fromowid) and map.from_tdr == from_tdr then
          local state = GetMapDownloadBtnState(map)
          if not state then
            return
          end
          self.view:UpdateMapDownloadState(state, true)
        end
      end
    end
  end
end

function ExternalRecommendCtrl:NormalViewCloseBtnClicked()
  self:CloseFrame()
  GetInst("ExternalRecommendMgr"):StandReportEventProxy("33", "MINI_EXTERNAl_START_1", "Close", "click")
  GetInst("ExternalRecommendMgr"):ClearJumpRoomFrameInfo()
end

function ExternalRecommendCtrl:ExceptViewCloseBtnClicked()
  self:CloseFrame()
  GetInst("ExternalRecommendMgr"):StandReportEventProxy("33", "MINI_EXTERNAl_START_2", "Close", "click")
  GetInst("ExternalRecommendMgr"):ClearJumpRoomFrameInfo()
end

function ExternalRecommendCtrl:ExceptViewEnsureBtnClicked()
  self:CloseFrame()
  GetInst("ExternalRecommendMgr"):StandReportEventProxy("33", "MINI_EXTERNAl_START_2", "Confirm", "click")
  GetInst("ExternalRecommendMgr"):ClearJumpRoomFrameInfo()
end

function ExternalRecommendCtrl:CloseFrame()
  self.view:CloseFrame()
  GetInst("UIManager"):Close(self.define.uiName)
end
