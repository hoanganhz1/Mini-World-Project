local ExternalRecommendMgr = Class("ExternalRecommendMgr")
local instance

function ExternalRecommendMgr:GetInst()
  if instance == nil then
    instance = ClassList.ExternalRecommendMgr.instance()
  end
  self:LoadIDMap()
  return instance
end

function ExternalRecommendMgr:Init()
  self.ValidDay = 30
  self.FileName = "ExternalRecommend"
  self.IdMapKey = "fromowid_zbid_map"
  self.fromowid_zbid_map = {}
  self.curZBInfo = {}
  self:LoadIDMap()
end

function ExternalRecommendMgr:BindFromowidWithZBId(fromowid, scheme, mapShareVersion)
  if fromowid and mapShareVersion and scheme and scheme.zb_wid and scheme.partner_type and scheme.zb_time then
    self.fromowid_zbid_map[fromowid] = {}
    self.fromowid_zbid_map[fromowid].partner_type = scheme.partner_type
    self.fromowid_zbid_map[fromowid].zb_time = scheme.zb_time
    self.fromowid_zbid_map[fromowid].zb_acc = scheme.zb_acc or 0
    self.fromowid_zbid_map[fromowid].videoid = scheme.videoid or 0
    self.fromowid_zbid_map[fromowid].liveid = scheme.liveid or 0
    self.fromowid_zbid_map[fromowid].co_type = scheme.co_type or "broadcast"
    self.fromowid_zbid_map[fromowid].check_code = scheme.check_code or 0
    self.fromowid_zbid_map[fromowid].timestamp = os.time()
    self.fromowid_zbid_map[fromowid].mapShareVersion = mapShareVersion
    self:SaveIDMap()
  end
end

function ExternalRecommendMgr:SetCurZBInfo(fromowid, scheme, mapShareVersion)
  if fromowid and mapShareVersion and scheme and scheme.zb_wid and scheme.partner_type and scheme.zb_time then
    self.curZBInfo = {}
    self.curZBInfo.fromowid = fromowid
    self.curZBInfo.partner_type = scheme.partner_type
    self.curZBInfo.zb_time = scheme.zb_time
    self.curZBInfo.zb_acc = scheme.zb_acc or 0
    self.curZBInfo.videoid = scheme.videoid or 0
    self.curZBInfo.liveid = scheme.liveid or 0
    self.curZBInfo.co_type = scheme.co_type or "broadcast"
    self.curZBInfo.check_code = scheme.check_code or 0
    self.curZBInfo.timestamp = os.time()
    self.curZBInfo.mapShareVersion = mapShareVersion
    if ClientCurGame and ClientCurGame:isInGame() then
      self.curZBInfo.referenceCount = 2
    else
      self.curZBInfo.referenceCount = 1
    end
  end
end

function ExternalRecommendMgr:ClearCurZBInfo()
  if self.curZBInfo and self.curZBInfo.referenceCount then
    print("ExternalRecommendMgr:ClearCurZBInfo: referenceCount = ", self.curZBInfo.referenceCount)
    self.curZBInfo.referenceCount = self.curZBInfo.referenceCount - 1
    if self.curZBInfo.referenceCount <= 0 then
      print("ExternalRecommendMgr:ClearCurZBInfo:Clear:")
      self.curZBInfo = {}
    end
  end
end

function ExternalRecommendMgr:GetZBIdByFromowid(fromowid, mapShareVersion)
  local bValid = false
  local ret = {}
  if fromowid then
    local node = self.fromowid_zbid_map[fromowid]
    if node and node.zb_acc and node.partner_type and node.mapShareVersion then
      local bFinded = false
      if mapShareVersion then
        if node.mapShareVersion == mapShareVersion then
          bFinded = true
        end
      else
        bFinded = true
      end
      if bFinded then
        local curTime = os.time()
        local bindTime = node.timestamp or 0
        if curTime - bindTime > self.ValidDay * 86400 then
          self.fromowid_zbid_map[fromowid] = nil
        else
          bValid = true
          ret.partner_type = node.partner_type
          ret.zb_time = node.zb_time
          ret.zb_acc = node.zb_acc
          ret.videoid = node.videoid
          ret.liveid = node.liveid
          ret.co_type = node.co_type
          ret.check_code = node.check_code
        end
      end
    end
  end
  return bValid, ret
end

function ExternalRecommendMgr:OrginazeDeveloperParam()
  local fromowid = 0
  local shareversion = 0
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc then
      fromowid = wdesc.fromowid
      shareversion = wdesc.shareVersion
    end
  else
    fromowid = DeveloperFromOwid
    if self.curZBInfo and self.curZBInfo.fromowid == fromowid and self.curZBInfo.partner_type and self.curZBInfo.zb_acc and self.curZBInfo.zb_time then
      local extend_data = self.curZBInfo
      return extend_data
    end
    return nil
  end
  if self.curZBInfo and self.curZBInfo.fromowid == fromowid and self.curZBInfo.mapShareVersion == shareversion then
    if self.curZBInfo.partner_type and self.curZBInfo.zb_acc and self.curZBInfo.zb_time then
      local extend_data = self.curZBInfo
      return extend_data
    end
  else
    local bValid, extend_data = self:GetZBIdByFromowid(fromowid, shareversion)
    if bValid then
      return extend_data
    else
      return nil
    end
  end
  return nil
end

function ExternalRecommendMgr:LoadIDMap()
  print("ExternalRecommendMgr:LoadIDMap:")
  local curTime = os.time()
  local bDirty = false
  self.fromowid_zbid_map = getkv(self.IdMapKey, self.FileName) or {}
  for fromowid, node in pairs(self.fromowid_zbid_map) do
    if fromowid and node then
      local bindTime = node.timestamp or 0
      if curTime - bindTime > self.ValidDay * 86400 then
        self.fromowid_zbid_map[fromowid] = nil
        bDirty = true
      end
    end
  end
  if bDirty then
    self:SaveIDMap()
    self.fromowid_zbid_map = getkv(self.IdMapKey, self.FileName) or {}
  end
  if not self.fromowid_zbid_map then
    self.fromowid_zbid_map = {}
  end
  print(self.fromowid_zbid_map)
end

function ExternalRecommendMgr:SaveIDMap()
  setkv(self.IdMapKey, self.fromowid_zbid_map, self.FileName)
end

function ExternalRecommendMgr:Report2Server(scheme)
  if not (scheme and scheme.zb_wid) or scheme.partner_type then
  end
end

function ExternalRecommendMgr:SetReportPublicParam(strData)
  strData = strData or "default#broadcast#0#-"
  if ReportMgr and ReportMgr.setReferrer then
    print("SetReport    externalrecommend:", strData)
  end
end

function ExternalRecommendMgr:ResetReportPublicParam()
  if ReportMgr and ReportMgr.setReferrer then
    print("ResetReport    externalrecommend")
  end
end

function ExternalRecommendMgr:StandReportEventProxy(sID, cID, oID, event, eventTb)
  standReportEvent(sID, cID, oID, event, eventTb)
end

local JumpRoomFrameInfo = {
  state = false,
  t_scheme = {},
  map = {}
}

function ExternalRecommendMgr:SetJumpRoomFrameInfo(state, t_scheme, map)
  if state and t_scheme then
    JumpRoomFrameInfo = {
      state = true,
      t_scheme = t_scheme,
      map = map
    }
    print("\229\189\147\229\137\141\230\152\175\230\142\168\232\141\144\233\161\181\230\137\147\229\188\128\231\154\132\232\129\148\230\156\186\229\164\167\229\142\133: ", JumpRoomFrameInfo)
  else
    self:ClearJumpRoomFrameInfo()
  end
end

function ExternalRecommendMgr:ClearJumpRoomFrameInfo()
  JumpRoomFrameInfo = {
    state = false,
    t_scheme = {},
    map = {}
  }
end

function ExternalRecommendMgr:GetJumpRoomFrameInfo()
  return JumpRoomFrameInfo.state, JumpRoomFrameInfo.t_scheme, JumpRoomFrameInfo.map
end
