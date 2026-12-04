if not class then
  return
end
if not class.ApiActor then
  return
end
return class.define("ApiPlayer", {
  constructor = function(self)
    self.Mini = wrapper.stub
    self.m_ApplyFriendTime = {}
  end,
  isGameMod = function(self)
    if __modpacketid__ then
      return true
    end
    return __ssmod__ and not __ssmod__.coustomuiid and next(__ssmod__)
  end,
  getAttr = function(self, objid, attrtype)
    return self.Mini.player.getAtt(objid, attrtype)
  end,
  setAttr = function(self, objid, attrtype, val)
    return self.Mini.player.setAtt(objid, val, attrtype)
  end,
  getHostUin = function(self)
    return self.Mini.player.getHostUin()
  end,
  isMainPlayer = function(self, objid)
    return self.Mini.player.isMainPlayer(objid)
  end,
  getMainPlayerUin = function(self)
    return self.Mini.player.getMainPlayerUin()
  end,
  getGameResults = function(self, objid)
    return self.Mini.player.getGameResults(objid)
  end,
  setGameResults = function(self, objid, result)
    return self.Mini.player.setGameResults(objid, result)
  end,
  getGameScore = function(self, objid)
    return self.Mini.player.getGameScore(objid)
  end,
  setGameScore = function(self, objid, score)
    return self.Mini.player.setGameScore(objid, score)
  end,
  getGameRanking = function(self, objid)
    return self.Mini.player.getGameRanking(objid)
  end,
  setGameRanking = function(self, objid, rank)
    return self.Mini.player.setGameRanking(objid, rank)
  end,
  gainItems = function(self, objid, itemid, num, prioritytype)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.player.gainItems(objid, itemid, num, prioritytype)
  end,
  teleportHome = function(self, objid)
    return self.Mini.player.teleportHome(objid)
  end,
  getCurToolID = function(self, objid)
    return self.Mini.player.getCurToolID(objid)
  end,
  getNickname = function(self, objid)
    return self.Mini.player.getNickname(objid)
  end,
  removeBackpackItem = function(self, objid, itemid, num)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.player.removeBackpackItem(objid, itemid, num)
  end,
  getDieTimes = function(self, objid)
    return self.Mini.player.getDieTimes(objid)
  end,
  getLeftLifeNum = function(self, objid)
    return self.Mini.player.getLeftLifeNum(objid)
  end,
  setTeam = function(self, objid, teamid)
    return self.Mini.player.setTeam(objid, teamid)
  end,
  getTeam = function(self, objid)
    return self.Mini.player.getTeam(objid)
  end,
  getFoodLevel = function(self, objid)
    return self.Mini.player.getFoodLevel(objid)
  end,
  setFoodLevel = function(self, objid, foodLevel)
    return self.Mini.player.setFoodLevel(objid, foodLevel)
  end,
  getCurShotcut = function(self, objid)
    return self.Mini.player.getCurShotcut(objid)
  end,
  onCurToolUsed = function(self, objid, num)
    return self.Mini.player.onCurToolUsed(objid, num)
  end,
  setSkillCD = function(self, objid, itemid, cd)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.player.setSkillCD(objid, itemid, cd)
  end,
  reviveToPos = function(self, objid, x, y, z)
    return self.Mini.player.reviveToPos(objid, x, y, z)
  end,
  setRevivePoint = function(self, objid, x, y, z)
    return self.Mini.player.setRevivePoint(objid, x, y, z)
  end,
  mountActor = function(self, playerid, objid)
    objid = objid or 0
    local posindex = -1
    return self.Mini.player.mountActor(playerid, objid, posindex - 1)
  end,
  playAct = function(self, objid, actid)
    local result = self.Mini.player.playAct(objid, actid)
    return result and ErrorCode.OK or ErrorCode.FAILED
  end,
  notifyGameInfo2Self = function(self, objid, info)
    return self.Mini.player.notifyGameInfo2Self(objid, info)
  end,
  useItem = function(self, objid, itemid, status, onshift)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.player.useItem(objid, itemid, status, onshift)
  end,
  rotateCamera = function(self, objid, yaw, pitch)
    return self.Mini.player.rotateCamera(objid, yaw, pitch)
  end,
  changeViewMode = function(self, objid, viewmode, islock)
    return self.Mini.player.changeViewMode(objid, viewmode, islock)
  end,
  setActionAttrState = function(self, objid, actionattr, switch)
    return self.Mini.player.setActionAttrState(objid, actionattr, switch)
  end,
  checkActionAttrState = function(self, objid, actionattr)
    return self.Mini.player.checkActionAttrState(objid, actionattr)
  end,
  isEquipByResID = function(self, objid, itemid)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.player.isEquipByResID(objid, itemid)
  end,
  setPosition = function(self, objid, x, y, z)
    return self.Mini.player.setPosition(objid, x, y, z)
  end,
  getAimPos = function(self, objid)
    return self.Mini.player.getAimPos(objid)
  end,
  setItemAttAction = function(self, objid, itemid, attrtype, switch)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.player.setItemAttAction(objid, itemid, attrtype, switch)
  end,
  playMusic = function(self, objid, musicId, volume, pitch, isLoop)
    return self.Mini.player.playMusic(objid, musicId, volume, pitch, isLoop)
  end,
  stopMusic = function(self, objid, musicId)
    return self.Mini.player.stopMusic(objid, musicId)
  end,
  setGameWin = function(self, objid)
    return self.Mini.player.setGameWin(objid)
  end,
  openDevStore = function(self, objid)
    if self:isGameMod() then
      return ErrorCode.FAILED
    end
    return self.Mini.player.openDevStore(objid, _G.CurEventParam.msgStr)
  end,
  openDevStoreNew = function(self, objid)
    if self:isGameMod() then
      return ErrorCode.FAILED
    end
    return self.Mini.player.openDevStoreNew(objid, _G.CurEventParam.msgStr)
  end,
  openDevStoreTab = function(self, objid, page, name)
    if self:isGameMod() then
      return ErrorCode.FAILED
    end
    return self.Mini.player.openDevStoreTab(objid, page, name)
  end,
  getPropsType = function(self, playerid)
    local ret, itemid = self.Mini.player.getPropsType(playerid)
    if ret ~= ErrorCode.OK then
      return ret
    end
    itemid = SSClassMainManager:TransfomCurrent2Origin(__modpacketid__, "item", itemid)
    return ErrorCode.OK, itemid
  end,
  playAdvertising = function(self, objid, adname, eventname, eventparams)
    if self:isGameMod() then
      return ErrorCode.FAILED
    end
    if not objid or not adname then
      return ErrorCode.FAILED
    end
    eventparams.msgStr = _G.CurEventParam.msgStr
    local callbackevent = {
      name = eventname,
      params = {def = eventparams}
    }
    return self.Mini.player.playAdvertising(objid, adname, callbackevent)
  end,
  playAdvertisingTask = function(self, objid, adname, taskname)
    if self:isGameMod() then
      return ErrorCode.FAILED
    end
    local tdata = {}
    if _G.CurEventParam then
      tdata.msgStr = _G.CurEventParam.msgStr
    end
    return self.Mini.player.playAdvertisingTask(objid, adname, taskname, tdata)
  end,
  playAdvertisingCallback = function(self, objid, adname, callback)
    if self:isGameMod() then
      return ErrorCode.FAILED
    end
    if not objid or not adname then
      return ErrorCode.FAILED
    end
    if not GameVM.Task then
      return ErrorCode.FAILED
    end
    local ret, newTaskName = GameVM.Task:createTaskName()
    if ret ~= ErrorCode.OK then
      return ret
    end
    if GameVM.Task:regOnce(newTaskName, callback) == ErrorCode.OK then
      return self:playAdvertisingTask(objid, adname, newTaskName)
    end
    return ErrorCode.FAILED
  end,
  setCheckBoxScale = function(self, objid, range)
    return self.Mini.player.setCheckBoxScale(objid, range)
  end,
  openBoxByPos = function(self, objid, x, y, z)
    return self.Mini.player.openBoxByPos(objid, x, y, z)
  end,
  forceOpenBoxUI = function(self, objid, itemid)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.player.forceOpenBoxUI(objid, itemid)
  end,
  openDevGoodsBuyDialog = function(self, objid, devGoodsId, customDesc)
    if not devGoodsId or not customDesc then
      return ErrorCode.FAILED
    end
    local tdata = {}
    if _G.CurEventParam then
      tdata.msgStr = _G.CurEventParam.msgStr
    end
    return self.Mini.player.openDevGoodsBuyDialog(objid, devGoodsId, customDesc, tdata)
  end,
  openVideoUrl = function(self, objid, url, data)
    return self.Mini.player.openVideoUrl(objid, url, data)
  end,
  openUIView = function(self, objid, uiname, effectid, time)
    effectid = effectid or 0
    time = time or 0
    return self.Mini.player.openUIView(objid, uiname, effectid, time)
  end,
  hideUIView = function(self, objid, uiname, effectid, time)
    effectid = effectid or 0
    time = time or 0
    return self.Mini.player.hideUIView(objid, uiname, effectid, time)
  end,
  changPlayerMoveType = function(self, objid, moveType)
    return self.Mini.player.changPlayerMoveType(objid, moveType)
  end,
  shakeCamera = function(self, objid, duration, power)
    if not power or not duration then
      return ErrorCode.FAILED
    end
    return self.Mini.player.shakeCamera(objid, duration, power)
  end,
  stopShakeCamera = function(self, objid)
    return self.Mini.player.stopShakeCamera(objid)
  end,
  playQQMusic = function(self, playerid, musicId, volume, isLoop)
    return self.Mini.player.playQQMusic(playerid, musicId, volume, isLoop)
  end,
  operateQQMusic = function(self, operate, playerid)
    return self.Mini.player.operateQQMusic(operate, playerid)
  end,
  OpenAppraiseView = function(self, playerid)
    return self.Mini.player.OpenAppraiseView(playerid)
  end,
  OpenCollectionView = function(self, playerid)
    return self.Mini.player.OpenCollectionView(playerid)
  end,
  IsMiniVip = function(self, playerid)
    local ret, newTaskName = GameVM.Task:createTaskName()
    if ret ~= ErrorCode.OK then
      return ErrorCode.FAILED
    end
    local reqlevel = -100
    
    local function callback(pdata)
      reqlevel = -1
      local level, eventname = unpack(pdata)
      if eventname then
        if level then
          reqlevel = level
          GameVM.threadpool:notify(eventname, ErrorCode.OK, level)
        else
          GameVM.threadpool:notify(eventname, ErrorCode.FAILED)
        end
      end
    end
    
    if GameVM.Task:regOnce(newTaskName, callback) == ErrorCode.OK then
      self.Mini.player.IsMiniVip(playerid, newTaskName)
      if reqlevel ~= -100 then
        return 0 <= reqlevel and ErrorCode.OK or ErrorCode.FAILED
      else
        local ret, level = GameVM.threadpool:wait(newTaskName, 10)
        if level and 0 <= level then
          return ErrorCode.OK
        end
      end
    end
    return ErrorCode.FAILED
  end,
  StandReportEvent = function(self, playerid, eventstr)
    return self.Mini.player.StandReportEvent(playerid, eventstr)
  end,
  SendFriendApply = function(self, playerid, playerid2)
    local curtime = os.time()
    if self.m_ApplyFriendTime[playerid] and curtime - self.m_ApplyFriendTime[playerid] < 10 then
      return ErrorCode.FAILED
    end
    self.m_ApplyFriendTime[playerid] = curtime
    if playerid ~= playerid2 then
      return self.Mini.player.SendFriendApply(playerid, playerid2)
    end
    return ErrorCode.FAILED
  end,
  HasFriend = function(self, playerid, playerid2)
    if playerid == playerid2 then
      return ErrorCode.FAILED
    end
    local ret, newTaskName = GameVM.Task:createTaskName()
    if ret ~= ErrorCode.OK then
      return ErrorCode.FAILED
    end
    local isfriend = 0
    
    local function callback(pdata)
      isfriend = 0
      local ret, eventname = unpack(pdata)
      if eventname then
        if ret then
          isfriend = ret
          GameVM.threadpool:notify(eventname, ErrorCode.OK, ret)
        else
          GameVM.threadpool:notify(eventname, ErrorCode.FAILED)
        end
      end
    end
    
    if GameVM.Task:regOnce(newTaskName, callback) == ErrorCode.OK then
      self.Mini.player.HasFriend(playerid, playerid2, newTaskName)
      if 0 < isfriend then
        return 0 < isfriend and ErrorCode.OK or ErrorCode.FAILED
      else
        local ret, friend = GameVM.threadpool:wait(newTaskName, 10)
        if friend and 0 < friend then
          return ErrorCode.OK
        else
          return ErrorCode.FAILED
        end
      end
    end
    return ErrorCode.FAILED
  end,
  PlayActInHand = function(self, playerid, animid, playmode)
    return self.Mini.player.PlayActInHand(playerid, animid, playmode)
  end,
  OpenBuiltinRank = function(self, playerid, id)
    return self.Mini.player.OpenBuiltinRank(playerid, id)
  end,
  HideBuiltinRank = function(self, playerid)
    return self.Mini.player.HideBuiltinRank(playerid)
  end,
  openDevGoodsBuyDetailedDialog = function(self, objid, devGoodsId)
    if not devGoodsId then
      return ErrorCode.FAILED
    end
    local tdata = {}
    if _G.CurEventParam then
      tdata.msgStr = _G.CurEventParam.msgStr
    end
    return self.Mini.player.openDevGoodsBuyDetailedDialog(objid, devGoodsId, tdata)
  end,
  setMobileVibrate = function(self, playerid, time, amplitude)
    if not time then
      return ErrorCode.FAILED
    end
    return self.Mini.player.setMobileVibrate(playerid, time, amplitude)
  end,
  SetCameraPosTransformBy = function(self, playerid, vec, animid, time)
    return self.Mini.player.SetCameraPosTransformBy(playerid, vec, animid, time)
  end,
  SetCameraPosTransformTo = function(self, playerid, vec, animid, time)
    return self.Mini.player.SetCameraPosTransformTo(playerid, vec, animid, time)
  end,
  SetCameraRotTransformBy = function(self, playerid, vec, animid, time)
    return self.Mini.player.SetCameraRotTransformBy(playerid, vec, animid, time)
  end,
  SetCameraRotTransformTo = function(self, playerid, vec, animid, time)
    return self.Mini.player.SetCameraRotTransformTo(playerid, vec, animid, time)
  end,
  SetCameraFovTransformBy = function(self, playerid, value, animid, time)
    return self.Mini.player.SetCameraFovTransformBy(playerid, value, animid, time)
  end,
  SetCameraFovTransformTo = function(self, playerid, value, animid, time)
    return self.Mini.player.SetCameraFovTransformTo(playerid, value, animid, time)
  end,
  SetCameraAttrState = function(self, playerid, attr, enable)
    return self.Mini.player.SetCameraAttrState(playerid, attr, enable)
  end,
  SetCameraRotMode = function(self, playerid, attr)
    return self.Mini.player.SetCameraRotMode(playerid, attr)
  end,
  SetCameraMountObj = function(self, playerid, objid)
    return self.Mini.player.SetCameraMountObj(playerid, objid)
  end,
  SetCameraMountPos = function(self, playerid, pos)
    return self.Mini.player.SetCameraMountPos(playerid, pos)
  end,
  ResetCameraAttr = function(self, playerid)
    return self.Mini.player.ResetCameraAttr(playerid)
  end,
  openDevGoodsSkinBuyDialog = function(self, playerid, skin, desc)
    if not skin or not desc then
      return ErrorCode.FAILED
    end
    return self.Mini.player.openDevGoodsSkinBuyDialog(playerid, skin, desc)
  end,
  openDevGoodsSkinDetail = function(self, playerid, skin)
    return self.Mini.player.openDevGoodsSkinDetail(playerid, skin, _G.CurEventParam.msgStr)
  end,
  openDevGoodsSkin = function(self, playerid)
    return self.Mini.player.openDevGoodsSkin(playerid, _G.CurEventParam.msgStr)
  end,
  OpenInviteBulletBox = function(self, playerid)
    return self.Mini.player.OpenInviteBulletBox(playerid)
  end,
  GetLanguageAndRegion = function(self, objid)
    if not objid then
      return ErrorCode.FAILED
    end
    return self.Mini.player.GetLanguageAndRegion(objid)
  end,
  GetFirstInviter = function(self, playerid)
    if type(playerid) ~= "number" or playerid <= 0 then
      return ErrorCode.FAILED
    end
    local curtime = os.time()
    if self.m_ApplyFriendTime[playerid] and curtime - self.m_ApplyFriendTime[playerid] < 10 then
      return ErrorCode.FAILED
    end
    self.m_ApplyFriendTime[playerid] = curtime
    return self.Mini.player.GetFirstInviter(playerid)
  end,
  GetInviteGroupS = function(self, playerid)
    return self.Mini.player.GetInviteGroupS(playerid)
  end,
  GetNewInviteGroup = function(self, playerid, pageix, pagesize, retype)
    if type(playerid) ~= "number" or playerid <= 0 then
      return ErrorCode.FAILED
    end
    local curtime = os.time()
    if self.m_ApplyFriendTime[playerid] and curtime - self.m_ApplyFriendTime[playerid] < 10 then
      return ErrorCode.FAILED
    end
    self.m_ApplyFriendTime[playerid] = curtime
    pageix = pageix or 0
    pagesize = pagesize or 200
    retype = retype or 1
    local ret, info = self.Mini.player.GetNewInviteGroup(playerid, pageix, pagesize, retype)
    local data = {}
    if ret == ErrorCode.OK and info then
      for i = 1, #info do
        if info[i].uin and 0 < info[i].uin then
          table.insert(data, info[i].uin)
        end
      end
    end
    return ret, data
  end,
  OpenMapInteractionView = function(self, playerid, code)
    return GameVM.Player:OpenMapInteractionView(playerid, code) == ErrorCode.OK
  end,
  GetPlayerRelations = function(self, playerid, code)
    return GameVM.Player:GetPlayerRelations(playerid, code) == ErrorCode.OK
  end
}, class.ApiActor)
