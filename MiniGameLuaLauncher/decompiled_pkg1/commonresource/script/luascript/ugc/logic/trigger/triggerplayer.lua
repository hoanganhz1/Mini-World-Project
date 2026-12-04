if not class then
  return
end
class.define("TriggerPlayer", {
  constructor = function(self)
    self.teamBeforeChange = {}
    self.tmpImmune = {}
  end,
  stop = function(self)
    if self.tmpImmune then
      for objid, tmp in pairs(self.tmpImmune) do
        for immunetype, value in pairs(tmp) do
          if value then
            GameVM.Player:setImmuneType(objid, immunetype, false)
          end
        end
      end
    end
  end,
  getHost = function(self)
    local ret, value = GameVM.Player:getHostUin()
    if ret == ErrorCode.OK then
      return value
    end
  end,
  getAllPlayers = function(self)
    local ret, num, playerarr = GameVM.Player:getAllPlayers()
    if ret == ErrorCode.OK then
    end
  end,
  getPlayerAttr = function(self, playerid, attrtype)
    if not playerid or playerid == 0 then
      return
    end
    local ret, val = GameVM.Player:getAttr(playerid, attrtype)
    if ret == ErrorCode.OK then
      return val
    end
  end,
  setPlayerAttr = function(self, playerid, attrtype, value)
    if not playerid or playerid == 0 then
      return
    end
    GameVM.Player:setAttr(playerid, attrtype, value)
  end,
  killPlayer = function(self, playerid)
    return GameVM.Player:killSelf(playerid) == ErrorCode.OK
  end,
  getPosition = function(self, playerid)
    local ret, posx, posy, posz = GameVM.Player:getPosition(playerid)
    if ret == ErrorCode.OK then
      return {
        x = posx,
        y = posy,
        z = posz
      }
    end
    return nil
  end,
  reviveToPos = function(self, playerid, pos)
    return GameVM.Player:reviveToPos(playerid, pos.x, pos.y, pos.z) == ErrorCode.OK
  end,
  setRevivePoint = function(self, playerid, pos)
    return GameVM.Player:setRevivePoint(playerid, pos.x, pos.y, pos.z) == ErrorCode.OK
  end,
  setTeam = function(self, playerid, teamid)
    return GameVM.Team:changePlayerTeam(playerid, teamid) == ErrorCode.OK
  end,
  setPosition = function(self, playerid, pos)
    return GameVM.Player:setPosition(playerid, pos.x, pos.y, pos.z) == ErrorCode.OK
  end,
  setFaceDir = function(self, playerid, facedir)
    local t_yaw = {
      [FACE_DIRECTION.DIR_POS_X] = 90,
      [FACE_DIRECTION.DIR_NEG_Z] = -180,
      [FACE_DIRECTION.DIR_NEG_X] = -90,
      [FACE_DIRECTION.DIR_POS_Z] = 0
    }
    if not t_yaw[facedir] then
      return false
    end
    return GameVM.Player:rotateCamera(playerid, t_yaw[facedir], 0) == ErrorCode.OK
  end,
  setFaceYaw = function(self, playerid, yaw)
    return GameVM.Player:rotateCamera(playerid, yaw, 0) == ErrorCode.OK
  end,
  addItemToBackpack = function(self, itemid, num, playerid)
    GameVM.Trigger:setLastCreateItemId(itemid)
    return GameVM.Backpack:addItem(playerid, itemid, num) == ErrorCode.OK
  end,
  addVCItemToBackpack = function(self, num, itemid, playerid)
    GameVM.Trigger:setLastCreateItemId(itemid)
    return GameVM.Backpack:addItem(playerid, itemid, num) == ErrorCode.OK
  end,
  discardItem = function(self, playerid, num, itemid)
    local t_bartype = {
      BACKPACK_TYPE.SHORTCUT,
      BACKPACK_TYPE.INVENTORY
    }
    for i = 1, #t_bartype do
      local ret, hasnum, gridtable = GameVM.Backpack:getItemNumByBackpackBar(playerid, t_bartype[i], itemid)
      if ret == ErrorCode.OK then
        for k, v in pairs(gridtable) do
          local code, gridnum = GameVM.Backpack:getGridNum(playerid, v)
          gridnum = num < gridnum and num or gridnum
          GameVM.Backpack:discardItem(playerid, v, gridnum)
          num = num - gridnum
          if num <= 0 then
            return
          end
        end
      end
    end
  end,
  setGridItem = function(self, playerid, gridid, itemid, num, durability)
    return GameVM.Backpack:setGridItem(playerid, gridid, itemid, num, durability) == ErrorCode.OK
  end,
  removeGridItem = function(self, playerid, gridid, num)
    if not num or num <= 0 then
      return ErrorCode.FAILED
    end
    return GameVM.Backpack:removeGridItem(playerid, gridid, num) == ErrorCode.OK
  end,
  removeGridItemByItemID = function(self, playerid, num, itemid)
    if not num or num <= 0 then
      return ErrorCode.FAILED
    end
    return GameVM.Backpack:removeGridItemByItemID(playerid, itemid, num) == ErrorCode.OK
  end,
  clearPack = function(self, playerid, bartype)
    return GameVM.Backpack:clearPack(playerid, bartype) == ErrorCode.OK
  end,
  moveGridItem = function(self, playerid, num, gridsrc, griddst)
    if not num or num <= 0 then
      return ErrorCode.FAILED
    end
    return GameVM.Backpack:moveGridItem(playerid, gridsrc, griddst, num) == ErrorCode.OK
  end,
  swapGridItem = function(self, playerid, gridsrc, griddst)
    return GameVM.Backpack:swapGridItem(playerid, gridsrc, griddst) == ErrorCode.OK
  end,
  calcSpaceNumForItem = function(self, playerid, itemid)
    local ret, num = GameVM.Backpack:calcSpaceNumForItem(playerid, itemid)
    if ret == ErrorCode.OK then
      return num
    end
    return 0
  end,
  getGridItemID = function(self, playerid, gridid)
    local ret, itemid, num = GameVM.Backpack:getGridItemID(playerid, gridid)
    if ret == ErrorCode.OK then
      return itemid
    end
    return 0
  end,
  getGridItemNum = function(self, playerid, gridid)
    local ret, itemid, num = GameVM.Backpack:getGridItemID(playerid, gridid)
    if ret == ErrorCode.OK then
      return num
    end
    return 0
  end,
  getGridItemName = function(self, playerid, gridid)
    local ret, name = GameVM.Backpack:getGridItemName(playerid, gridid)
    if ret == ErrorCode.OK then
      return name or ""
    end
    return ""
  end,
  mountActor = function(self, playerid, objid, posindex)
    print("trigger:mountActor:111: playerid = ", playerid, ", objid = ", objid)
    objid = objid or 0
    posindex = posindex or 0
    return GameVM.Player:mountActor(playerid, objid, posindex - 1) == ErrorCode.OK
  end,
  setGameWin = function(self, playerid)
    return GameVM.Player:setGameWin(playerid) == ErrorCode.OK
  end,
  playAct = function(self, playerid, playAct)
    playAct = tonumber(playAct)
    return GameVM.Player:playAct(playerid, playAct) == ErrorCode.OK
  end,
  playAct_TriggerByPlayer = function(self, playAct, playerid)
    if playerid then
      return self:playAct(playerid, playAct)
    elseif CurEventParam then
      local playerid = CurEventParam.TriggerByPlayer
      if playerid then
        return self:playAct(playerid, playAct)
      end
    end
    return false
  end,
  notifyGameInfo2Self = function(self, playerid, value)
    GameVM.Player:notifyGameInfo2Self(playerid, value)
  end,
  notifySystemMsg2Self = function(self, playerid, value)
    GameVM.Chat:sendSystemMsg(value, playerid)
  end,
  useItem = function(self, playerid)
    local ret, curItemId = GameVM.Player:getCurToolID(playerid)
    if curItemId then
      return GameVM.Player:useItem(playerid, curItemId)
    end
  end,
  setGameDefeat = function(self, playerid)
    return GameVM.Player:setGameResults(playerid, 2)
  end,
  setJoinJudge = function(self, playerid)
    local teamBefore = self:getTeam(playerid)
    local ret = GameVM.Team:changePlayerTeam(playerid, 999)
    if ret == ErrorCode.OK then
      self.teamBeforeChange[playerid] = teamBefore
    end
    return ret
  end,
  setQuitJudge = function(self, playerid)
    local teamid = self.teamBeforeChange[playerid] or 0
    return GameVM.Team:changePlayerTeam(playerid, teamid)
  end,
  rotateCamera = function(self, playerid, yaw, pitch)
    return GameVM.Player:rotateCamera(playerid, yaw, pitch)
  end,
  changeViewMode = function(self, playerid, viewmode, islock)
    return GameVM.Player:changeViewMode(playerid, viewmode, islock)
  end,
  setActionAttrState = function(self, playerid, actionattr, switch)
    if not actionattr then
      return ErrorCode.FAILED
    end
    return GameVM.Player:setActionAttrState(playerid, actionattr, switch)
  end,
  setItemThrowAttAction = function(self, playerid, itemid, switch)
    switch = switch or false
    GameVM.Player:setItemAttAction(playerid, itemid, PLAYERATTR.ITEM_DISABLE_THROW, switch)
  end,
  setItemDropAttAction = function(self, playerid, itemid, switch)
    switch = switch or false
    GameVM.Player:setItemAttAction(playerid, itemid, PLAYERATTR.ITEM_DISABLE_DROP, switch)
  end,
  tryNavigationToPos = function(self, playerid, pos, cancontrol)
    return GameVM.Player:tryNavigationToPos(playerid, pos.x, pos.y, pos.z, cancontrol)
  end,
  getBackpackItemNum = function(self, playerid, itemid)
    local totalNum = 0
    local t_bartype = {
      BACKPACK_TYPE.SHORTCUT,
      BACKPACK_TYPE.INVENTORY
    }
    for i = 1, #t_bartype do
      local ret, hasnum, gridtable = GameVM.Backpack:getItemNumByBackpackBar(playerid, t_bartype[i], itemid)
      if ret == ErrorCode.OK then
        totalNum = totalNum + hasnum
      end
    end
    return totalNum
  end,
  getTeam = function(self, playerid)
    local ret, teamid = GameVM.Player:getTeam(playerid)
    if ret == ErrorCode.OK then
      return teamid
    end
    return -1
  end,
  getFaceYaw = function(self, playerid)
    local ret, yaw = GameVM.Player:getFaceYaw(playerid)
    if ret == ErrorCode.OK then
      return yaw
    end
    return -1
  end,
  checkActionAttrState = function(self, playerid, actionattr)
    if not actionattr then
      return false
    end
    return GameVM.Player:checkActionAttrState(playerid, actionattr) == ErrorCode.OK
  end,
  isEquipByResID = function(self, playerid, resid)
    if not resid then
      return false
    end
    return GameVM.Player:isEquipByResID(playerid, resid) == ErrorCode.OK
  end,
  getItemNumTriggerPlayer = function(self, itemid)
    local playerid = CurEventParam.TriggerByPlayer
    if playerid then
      return self:getBackpackItemNum(playerid, itemid)
    end
  end,
  getPlayerName = function(self, playerid)
    local ret, nickname = GameVM.Player:getNickname(playerid)
    if ret == ErrorCode.OK then
      return nickname
    end
    return ""
  end,
  getMountObjid = function(self, playerid)
    local ret, objid = GameVM.Player:getRidingActorObjId(playerid)
    if ret == ErrorCode.OK then
      return 0 < objid and objid or nil
    end
    return nil
  end,
  getAimPoint = function(self, playerid)
    local ret, posx, posy, posz = GameVM.Player:getAimPos(playerid)
    if ret == ErrorCode.OK then
      return {
        x = posx,
        y = posy,
        z = posz
      }
    end
    return nil
  end,
  playBodyEffectById = function(self, playerid, particleId, scale)
    GameVM.Trigger:setLastCreateEffectId(particleId)
    return GameVM.Player:playBodyEffectById(playerid, particleId, scale)
  end,
  stopBodyEffectById = function(self, playerid, particleId)
    return GameVM.Player:stopBodyEffectById(playerid, particleId)
  end,
  setBodyEffectScale = function(self, playerid, particleId, scale)
    return GameVM.Player:setBodyEffectScale(playerid, particleId, scale)
  end,
  playSoundEffectById = function(self, playerid, soundId, volume, pitch, isLoop)
    return GameVM.Actor:playSoundEffectById(playerid, soundId, volume, pitch, isLoop)
  end,
  stopSoundEffectById = function(self, playerid, soundId)
    return GameVM.Actor:stopSoundEffectById(playerid, soundId)
  end,
  playMusic = function(self, playerid, musicId, volume, pitch, isLoop)
    return GameVM.Player:playMusic(playerid, musicId, volume, pitch, isLoop)
  end,
  stopMusic = function(self, playerid, musicId)
    return GameVM.Player:stopMusic(playerid, musicId)
  end,
  getFaceDirection = function(self, playerid)
    local ret, dirx, diry, dirz = GameVM.Player:getFaceDirection(playerid)
    if ret == ErrorCode.OK then
      return {
        x = dirx,
        y = diry,
        z = dirz
      }
    end
  end,
  playAdvertising = function(self, playerid, adname, triggerid, data)
    local eventname = GameVM.Trigger:createNewEventName()
    local eventins = GameVM.Trigger:regOnceTrigger(eventname, triggerid, nil)
    if not eventins then
      return false
    end
    local eventparams = data and data.param
    eventparams.triggerID = 3160001
    if GameVM.Player:playAdvertising(playerid, adname, eventname, eventparams) ~= ErrorCode.OK then
      GameVM.Trigger:unregTrigger(eventname, eventins)
      return false
    end
    return true
  end,
  playAdvertisingNew = function(self, playerid, adname, triggerid, data)
    local eventname = GameVM.Trigger:createNewEventName()
    local eventins = GameVM.Trigger:regOnceTrigger(eventname, triggerid, nil)
    if not eventins then
      return false
    end
    local eventparams = data and data.param
    eventparams.triggerID = 3160005
    if GameVM.Player:playAdvertising(playerid, adname, eventname, eventparams) ~= ErrorCode.OK then
      GameVM.Trigger:unregTrigger(eventname, eventins)
      return false
    end
    return true
  end,
  openDevStore = function(self, playerid)
    return GameVM.Player:openDevStore(playerid) == ErrorCode.OK
  end,
  openDevStoreNew = function(self, playerid)
    return GameVM.Player:openDevStoreNew(playerid) == ErrorCode.OK
  end,
  openDevStoreTab = function(self, playerid, page, name)
    return GameVM.Player:openDevStoreTab(playerid, page, name) == ErrorCode.OK
  end,
  openDevGoodsBuyDialog = function(self, playerid, devGoodsId, customDesc)
    customDesc = customDesc or ""
    return GameVM.Player:openDevGoodsBuyDialog(playerid, devGoodsId, customDesc) == ErrorCode.OK
  end,
  openDevGoodsBuyDetailedDialog = function(self, playerid, devGoodsId)
    return GameVM.Player:openDevGoodsBuyDetailedDialog(playerid, devGoodsId) == ErrorCode.OK
  end,
  openVideoUrl = function(self, playerid, url, data)
    local eventparams = data and data.param or nil
    return GameVM.Player:openVideoUrl(playerid, url, eventparams)
  end,
  openUIView = function(self, playerid, uiid, effectid, time)
    return GameVM.Player:openUIView(playerid, uiid, effectid, time)
  end,
  hideUIView = function(self, playerid, uiid, effectid, time)
    return GameVM.Player:hideUIView(playerid, uiid, effectid, time)
  end,
  getPropsType = function(self, playerid)
    local ret, itemid = GameVM.Player:getPropsType(playerid)
    if ret == ErrorCode.OK then
      return itemid
    end
  end,
  actEquipUpByResID = function(self, objid, resid)
    return GameVM.Backpack:actEquipUpByResID(objid, resid)
  end,
  actEquipOffByEquipID = function(self, objid, equipid)
    equipid = equipid - EQUIP_START_INDEX
    return GameVM.Backpack:actEquipOffByEquipID(objid, equipid)
  end,
  actCreateEquip = function(self, resid, objid)
    return GameVM.Backpack:actCreateEquip(objid, resid)
  end,
  actDestructEquip = function(self, objid, equipid)
    equipid = equipid - EQUIP_START_INDEX
    return GameVM.Backpack:actDestructEquip(objid, equipid)
  end,
  changPlayerMoveType = function(self, objid, moveType)
    return GameVM.Player:changPlayerMoveType(objid, moveType)
  end,
  setNickName = function(self, objid, nickname)
    return GameVM.Player:setnickname(objid, nickname)
  end,
  setImmuneAttackType = function(self, objid, immunetype)
    local ret = GameVM.Player:setImmuneType(objid, immunetype, true)
    if ret == ErrorCode.OK then
      if not self.tmpImmune[objid] then
        self.tmpImmune[objid] = {}
      end
      self.tmpImmune[objid][immunetype] = true
    end
    return ret
  end,
  removeImmuneAttackType = function(self, objid, immunetype)
    local ret = GameVM.Player:setImmuneType(objid, immunetype, false)
    if ret == ErrorCode.OK then
      local tmp = self.tmpImmune[objid]
      if tmp then
        tmp[immunetype] = nil
      end
    end
    return ret
  end,
  shakeCamera = function(self, objid, duration, power)
    return GameVM.Player:shakeCamera(objid, duration, power)
  end,
  stopShakeCamera = function(self, objid)
    return GameVM.Player:stopShakeCamera(objid)
  end,
  playQQMusic = function(self, playerid, musicId, volume, isLoop)
    return GameVM.Player:playQQMusic(playerid, musicId, volume, isLoop)
  end,
  operateQQMusic = function(self, operate, playerid)
    return GameVM.Player:operateQQMusic(operate, playerid)
  end,
  OpenAppraiseView = function(self, playerid)
    return GameVM.Player:OpenAppraiseView(playerid)
  end,
  OpenCollectionView = function(self, playerid)
    return GameVM.Player:OpenCollectionView(playerid)
  end,
  OpenInviteBulletBox = function(self, playerid)
    return GameVM.Player:OpenInviteBulletBox(playerid) == ErrorCode.OK
  end,
  IsMiniVip = function(self, playerid, istrue)
    local ret = GameVM.Player:IsMiniVip(playerid)
    if istrue then
      return ret == ErrorCode.OK
    else
      return ret == ErrorCode.FAILED
    end
    return false
  end,
  StandReportEvent = function(self, playerid, eventstr)
    return GameVM.Player:StandReportEvent(playerid, eventstr)
  end,
  SendFriendApply = function(self, playerid, playerid2)
    return GameVM.Player:SendFriendApply(playerid, playerid2)
  end,
  HasFriend = function(self, playerid, playerid2, isfrind)
    local ret = GameVM.Player:HasFriend(playerid, playerid2) == ErrorCode.OK
    return ret == isfrind
  end,
  PlayShortCutIxEffect = function(self, playerid, effectid, scale)
    return GameVM.Backpack:PlayShortCutIxEffect(playerid, effectid, scale)
  end,
  StopShortCutIxEffect = function(self, playerid, effectid)
    return GameVM.Backpack:StopShortCutIxEffect(playerid, effectid)
  end,
  PlayShortCutItemEffect = function(self, playerid, itemid, effectid, scale)
    return GameVM.Backpack:PlayShortCutItemEffect(playerid, itemid, effectid, scale)
  end,
  StopShortCutItemEffect = function(self, playerid, itemid, effectid)
    return GameVM.Backpack:StopShortCutItemEffect(playerid, itemid, effectid)
  end,
  PlayActInHand = function(self, playerid, animid, playmode)
    return GameVM.Player:PlayActInHand(playerid, animid, playmode)
  end,
  enoughSpaceForItem = function(self, playerid, num, itemid, result)
    local ret = GameVM.Backpack:enoughSpaceForItem(playerid, itemid, num)
    return ret == ErrorCode.OK == result
  end,
  hasItemByBackpackBar = function(self, playerid, bartype, itemid, result)
    local ret = GameVM.Backpack:hasItemByBackpackBar(playerid, bartype, itemid)
    return ret == ErrorCode.OK == result
  end,
  GetBackPackGridID = function(self, ix)
    return ix
  end,
  GetShortCutGridID = function(self, ix)
    return ix + 1000
  end,
  GetEquipGridID = function(self, ix)
    return ix
  end,
  openBoxByPos = function(self, playerid, pos)
    return GameVM.Player:openBoxByPos(playerid, pos.x, pos.y, pos.z)
  end,
  forceOpenBoxUI = function(self, playerid, itemid)
    itemid = 797
    return GameVM.Player:forceOpenBoxUI(playerid, itemid)
  end,
  OpenBuiltinRank = function(self, playerid, id)
    return GameVM.Player:OpenBuiltinRank(playerid, id)
  end,
  HideBuiltinRank = function(self, playerid)
    return GameVM.Player:HideBuiltinRank(playerid)
  end,
  setMobileVibrate = function(self, playerid, time, amplitude)
    return GameVM.Player:setMobileVibrate(playerid, time, amplitude) == ErrorCode.OK
  end,
  MakeCamerPosAttr = function(self, playerid, dir)
    return {
      uin = playerid,
      itype = 1,
      dir = dir
    }
  end,
  MakeCamerRotAttr = function(self, playerid, dir)
    return {
      uin = playerid,
      itype = 2,
      dir = dir
    }
  end,
  MakeCamerFvoAttr = function(self, playerid)
    return {uin = playerid, itype = 3}
  end,
  SetCameraAnim = function(self, info, isadd, value, animid, time)
    if isadd == 3 then
      if info.itype == 1 then
        local vec = {}
        if info.dir then
          vec[info.dir] = value
        end
        return GameVM.Player:SetCameraPosTransformTo(info.uin, vec, animid, time) == ErrorCode.OK
      elseif info.itype == 2 then
        local vec = {}
        if info.dir then
          vec[info.dir] = value
        end
        return GameVM.Player:SetCameraRotTransformTo(info.uin, vec, animid, time) == ErrorCode.OK
      elseif info.itype == 3 then
        return GameVM.Player:SetCameraFovTransformTo(info.uin, value, animid, time) == ErrorCode.OK
      end
    else
      value = isadd == 1 and value or -value
      if info.itype == 1 then
        local vec = {}
        if info.dir then
          vec[info.dir] = value
        end
        return GameVM.Player:SetCameraPosTransformBy(info.uin, vec, animid, time) == ErrorCode.OK
      elseif info.itype == 2 then
        local vec = {}
        if info.dir then
          vec[info.dir] = value
        end
        return GameVM.Player:SetCameraRotTransformBy(info.uin, vec, animid, time) == ErrorCode.OK
      elseif info.itype == 3 then
        return GameVM.Player:SetCameraFovTransformBy(info.uin, value, animid, time) == ErrorCode.OK
      end
    end
  end,
  SetCameraAttrState = function(self, playerid, attr, enable)
    return GameVM.Player:SetCameraAttrState(playerid, attr, enable) == ErrorCode.OK
  end,
  SetCameraRotMode = function(self, playerid, attr)
    return GameVM.Player:SetCameraRotMode(playerid, attr) == ErrorCode.OK
  end,
  SetCameraMountObj = function(self, playerid, objid)
    return GameVM.Player:SetCameraMountObj(playerid, objid) == ErrorCode.OK
  end,
  SetCameraMountPos = function(self, playerid, pos)
    return GameVM.Player:SetCameraMountPos(playerid, pos) == ErrorCode.OK
  end,
  ResetCameraAttr = function(self, playerid)
    return GameVM.Player:ResetCameraAttr(playerid) == ErrorCode.OK
  end,
  openDevGoodsSkinBuyDialog = function(self, playerid, skin, desc)
    return GameVM.Player:openDevGoodsSkinBuyDialog(playerid, skin, desc) == ErrorCode.OK
  end,
  openDevGoodsSkinDetail = function(self, playerid, skin)
    return GameVM.Player:openDevGoodsSkinDetail(playerid, skin) == ErrorCode.OK
  end,
  openDevGoodsSkin = function(self, playerid)
    return GameVM.Player:openDevGoodsSkin(playerid) == ErrorCode.OK
  end,
  GetFirstInviter = function(self, playerid)
    local ret, obj = GameVM.Player:GetFirstInviter(playerid)
    if ret == ErrorCode.OK then
      return obj
    end
  end,
  GetInviteGroupS = function(self, playerid)
    local ret, objs = GameVM.Player:GetInviteGroupS(playerid)
    return objs or {}
  end,
  GetNewInviteGroup = function(self, playerid)
    local ret, objs = GameVM.Player:GetNewInviteGroup(playerid)
    if objs and next(objs) then
      local ret, pgroupid = GameVM.PlayerGroup:createGroupForTemp(objs)
      if ret == ErrorCode.OK then
        return pgroupid
      end
    end
    return nil
  end,
  OpenMapInteractionView = function(self, playerid, code)
    return GameVM.Player:OpenMapInteractionView(playerid, code) == ErrorCode.OK
  end,
  GetPlayerRelations = function(self, playerid, code)
    return GameVM.Player:GetPlayerRelations(playerid, code) == ErrorCode.OK
  end
}, class.TriggerActor)
class.define("TriggerPlayerVar", {
  constructor = function(self, uin, attr)
    self.uin = uin
    self.attr = attr
  end,
  AttrData = {
    get = function(self)
      if self.uin and self.attr then
        return GameVM.Trigger.Player:getPlayerAttr(self.uin, self.attr)
      end
    end,
    set = function(self, val)
      if self.uin and self.attr then
        GameVM.Trigger.Player:setPlayerAttr(self.uin, self.attr, val)
      end
    end
  },
  Position = {
    get = function(self)
      if self.uin then
        return GameVM.Trigger.Player:getPosition(self.uin)
      end
    end,
    set = function(self, val)
      if self.uin then
        GameVM.Trigger.Player:setPosition(self.uin, val)
      end
    end
  }
}, class.Base)
