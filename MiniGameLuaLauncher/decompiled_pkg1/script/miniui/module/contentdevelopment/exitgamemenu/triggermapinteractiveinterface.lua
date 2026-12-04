local TriggerMapInteractiveInterFace = Class("TriggerMapInteractiveInterFace")
local instance

function TriggerMapInteractiveInterFace:GetInst()
  if instance == nil then
    instance = ClassList.TriggerMapInteractiveInterFace.instance()
  end
  return instance
end

function TriggerMapInteractiveInterFace:Init()
  self.GetInGameMapInfoFun = nil
  self.mapinfo = nil
  self.owid = 0
  self.ThumbupTime = 600
  self.CollectTime = 600
  self.StartTime = 180
  self.localDate = false
  self.isable = false
  self.StartGameTime = nil
  self.likestate = false
  self.dislikestate = false
  self.mapcollected = false
  self.Currentfun = nil
end

function TriggerMapInteractiveInterFace:GetTime()
  if ns_version and ns_version.TriggerMapInteractive and ns_version.TriggerMapInteractive.TriggerMapInteractive_time then
    return ns_version.TriggerMapInteractive.TriggerMapInteractive_time * 60
  end
  return 600
end

function TriggerMapInteractiveInterFace:GetGameStartTime()
  if ns_version and ns_version.TriggerMapInteractive and ns_version.TriggerMapInteractive.TriggerMapInteractive_startTime then
    return ns_version.TriggerMapInteractive.TriggerMapInteractive_startTime * 60
  end
  return 180
end

function TriggerMapInteractiveInterFace:InGame()
  self.owid = G_GetFromMapid()
  if self.ThumbupNextShow then
    GetInst("MiniUIScheduler"):unreg(self.ThumbupNextShow)
    self.ThumbupNextShow = nil
  end
  if self.CollectNextShow then
    GetInst("MiniUIScheduler"):unreg(self.CollectNextShow)
    self.CollectNextShow = nil
  end
  self.StartTime = self:GetGameStartTime()
  self.initlikeStateCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "INIT_LIKESTATE", function(context)
    local paramData = context:GetParamData()
    if paramData and paramData.like ~= nil and paramData.dislike ~= nil then
      self.likestate = paramData.like
      self.dislikestate = paramData.dislike
      if self.Currentfun then
        self.Currentfun(self.mapinfo, self.localDate)
      end
    end
    self.Currentfun = nil
  end)
  self.cancelLikeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "CANCEL_LIKE", function(context)
    self.likestate = false
  end)
  self.addDislikeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "ADD_DISLIKE", function(context)
    self.dislikestate = true
    self.likestate = false
  end)
  self.cancelDislikeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "CANCEL_DISLIKE", function(context)
    self.dislikestate = false
  end)
  self.addLikeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "ADD_LIKE", function(context)
    self.dislikestate = false
    self.likestate = true
  end)
  self.updatecollectCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "UPDATE_COLLECT", function(context)
    local paramData = context:GetParamData()
    self.mapcollected = paramData.isCollect
  end)
  if not self.isable then
    if self.StartTime > 0 and not self:IsSelfMap() then
      self.StartGameTime = GetInst("MiniUIScheduler"):regGloabel(function()
        if ClientCurGame and ClientCurGame:getGameStage() == 3 then
          self.StartTime = self.StartTime - 1
          if 0 == self.StartTime then
            self.isable = true
            GetInst("MiniUIScheduler"):unreg(self.StartGameTime)
            self.StartGameTime = nil
          end
        end
      end, 1, nil, 0, false)
    else
      self.isable = true
    end
  end
  if self.owid > 0 then
    ReqMapInfo({
      self.owid
    }, function(maps)
      if maps and 0 < #maps then
        self.mapinfo = maps[1]
      else
        self.mapinfo = nil
      end
    end)
  end
end

function TriggerMapInteractiveInterFace:LeveGameGame()
  if GetInst("MiniUIManager"):GetCtrl("collectFrom") then
    GetInst("MiniUIManager"):GetCtrl("collectFrom"):CloseClick()
  end
  if GetInst("MiniUIManager"):GetCtrl("thumbupFrom") then
    GetInst("MiniUIManager"):GetCtrl("thumbupFrom"):CloseClick()
  end
  if self.ThumbupNextShow then
    GetInst("MiniUIScheduler"):unreg(self.ThumbupNextShow)
    self.ThumbupNextShow = nil
  end
  if self.CollectNextShow then
    GetInst("MiniUIScheduler"):unreg(self.CollectNextShow)
    self.CollectNextShow = nil
  end
  if self.StartGameTime then
    GetInst("MiniUIScheduler"):unreg(self.StartGameTime)
    self.StartGameTime = nil
  end
  if self.initlikeStateCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "INIT_LIKESTATE", self.initlikeStateCall)
  end
  if self.cancelLikeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "CANCEL_LIKE", self.cancelLikeCall)
  end
  if self.addDislikeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "ADD_DISLIKE", self.addDislikeCall)
  end
  if self.cancelDislikeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "CANCEL_DISLIKE", self.cancelDislikeCall)
  end
  if self.addLikeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "ADD_LIKE", self.addLikeCall)
  end
  if self.updatecollectCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "UPDATE_COLLECT", self.updatecollectCall)
  end
  self.localDate = false
  self.owid = 0
  self.mapinfo = nil
  self.likestate = false
  self.dislikestate = false
  self.mapcollected = false
  self.isable = false
end

function TriggerMapInteractiveInterFace:ShowCollect()
  if self.CollectNextShow then
    return
  end
  if ClientCurGame and ClientCurGame:isInGame() and not GetInst("MiniUIManager"):GetCtrl("collectFrom") then
    if self.mapinfo then
      self:PrivteShowCollect()
    else
      self:GetInGameMapInfo(function()
        self:PrivteShowCollect()
      end)
    end
  end
end

function TriggerMapInteractiveInterFace:PrivteShowCollect()
  if not self.isable then
    return
  end
  if not self.mapinfo or CurWorld and CurWorld:isGameMakerMode() then
    return
  end
  self.localDate = self:IsSelfMap()
  if not self.localDate then
    self.mapcollected = IsMapCollected(self.mapinfo.owid)
    if self.mapcollected then
      return
    end
  end
  self.CollectTime = self:GetTime()
  local para = {}
  para.mapinfo = self.mapinfo
  if WorldMgr and WorldMgr.getCurWorldName then
    para.mapname = WorldMgr:getCurWorldName()
  else
    para.mapname = ""
  end
  para.ispc = false
  para.ispc = GetClientInfo():isPC()
  para.localDate = self.localDate
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/c_exitgamemenu",
    "miniui/miniworld/c_guobaoplan"
  })
  GetInst("MiniUIManager"):OpenUI("collectFrom", "miniui/miniworld/ExitGameMenu", "collectFromAutoGen", para)
  if self.CollectTime > 0 and not self:IsSelfMap() then
    self.CollectNextShow = GetInst("MiniUIScheduler"):regGloabel(function()
      self.CollectNextShow = nil
    end, self.CollectTime, self.CollectTime, nil, false)
  else
    self.CollectNextShow = nil
  end
end

function TriggerMapInteractiveInterFace:ShowThumbup()
  if self.ThumbupNextShow then
    return
  end
  if ClientCurGame and ClientCurGame:isInGame() and not GetInst("MiniUIManager"):GetCtrl("thumbupFrom") then
    if self.mapinfo then
      self:PrivteShowThumbup()
    else
      self:GetInGameMapInfo(function()
        self:PrivteShowThumbup()
      end)
    end
  end
end

function TriggerMapInteractiveInterFace:PrivteShowThumbup()
  if not self.isable then
    return
  end
  if not self.mapinfo or CurWorld and CurWorld:isGameMakerMode() then
    return
  end
  self.localDate = self:IsSelfMap()
  if not self.localDate and (self.likestate or self.dislikestate) then
    return
  end
  self.ThumbupTime = self:GetTime()
  local para = {}
  para.mapinfo = self.mapinfo
  local like_count, dislikecount = FindLikeCount(para.mapinfo.owid)
  if WorldMgr and WorldMgr.getCurWorldName then
    para.mapname = WorldMgr:getCurWorldName()
  else
    para.mapname = ""
  end
  para.ispc = false
  para.ispc = GetClientInfo():isPC()
  para.like_count = like_count
  para.dislikecount = dislikecount
  para.localDate = self.localDate
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_miniwork",
    "miniui/miniworld/c_exitgamemenu"
  })
  GetInst("MiniUIManager"):OpenUI("thumbupFrom", "miniui/miniworld/ExitGameMenu", "thumbupFromAutoGen", para)
  if self.ThumbupTime > 0 and not self:IsSelfMap() then
    self.ThumbupNextShow = GetInst("MiniUIScheduler"):regGloabel(function()
      self.ThumbupNextShow = nil
    end, self.ThumbupTime, self.ThumbupTime, nil, false)
  else
    self.ThumbupNextShow = nil
  end
end

function TriggerMapInteractiveInterFace:Report(id, view, action, cid, para1, para2)
  local reportParam = {}
  reportParam.cid = cid
  reportParam.standby1 = para1
  reportParam.standby2 = para2
  standReportEvent(1012, id, view, action, reportParam)
end

function TriggerMapInteractiveInterFace:IsSelfMap()
  local wdesc = AccountManager:getCurWorldDesc()
  if wdesc and wdesc.realowneruin == wdesc.owneruin then
    local worldopen = wdesc.open
    if not worldopen then
      return true
    end
    if worldopen ~= 1 then
      return true
    end
  end
  return false
end

function TriggerMapInteractiveInterFace:GetInGameMapInfo(fun)
  if self.mapinfo then
    fun(self.mapinfo)
    return
  end
  local wdesc = AccountManager:getCurWorldDesc()
  if wdesc then
    self.owid = wdesc.fromowid
    if wdesc.fromowid == 0 then
      self.owid = wdesc.worldid
    end
  else
    self.owid = G_GetFromMapid()
  end
  ReqMapInfo({
    self.owid
  }, function(maps)
    local isLocalDate = self:IsSelfMap()
    if maps and 0 < #maps then
      self.mapinfo = maps[1]
      if self.mapinfo.fromHttp then
        self.mapcollected = IsMapCollected(self.mapinfo.owid)
      end
      self.localDate = isLocalDate
      self.Currentfun = fun
      ReqMapLikeState(self.mapinfo)
    else
      local wdesc = AccountManager:getCurWorldDesc()
      if wdesc then
        if isLocalDate then
          self.mapinfo = CreateMapInfoFromTdrResp(wdesc)
        end
      else
        self.mapinfo = nil
      end
    end
    if not self.Currentfun then
      self.localDate = isLocalDate
      fun(self.mapinfo, self.localDate)
    end
  end)
end
