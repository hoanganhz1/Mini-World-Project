if not class then
  return
end
return class.define("Player", {
  PLAYERATTR = {
    MAX_HP = 1,
    CUR_HP = 2,
    HP_RECOVER = 3,
    LIFE_NUM = 4,
    MAX_HUNGER = 5,
    CUR_HUNGER = 6,
    MAX_OXYGEN = 7,
    CUR_OXYGEN = 8,
    RECOVER_OXYGEN = 9,
    WALK_SPEED = 10,
    RUN_SPEED = 11,
    SNEAK_SPEED = 12,
    SWIN_SPEED = 13,
    JUMP_POWER = 14,
    DODGE = 16,
    ATK_MELEE = 17,
    ATK_REMOTE = 18,
    DEF_MELEE = 19,
    DEF_REMOTE = 20,
    DIMENSION = 21,
    SCORE = 22,
    LEVEL = 23,
    WEIGHT = 15,
    DEF_CHAOS = 24,
    PACK_SIZE = 25,
    CUR_LEVELEXP = 26,
    CUR_LEVEL = 27,
    ENABLE_MOVE = 1,
    ENABLE_PLACEBLOCK = 2,
    ENABLE_OPERATEBLOCK = 4,
    ENABLE_DESTROYBLOCK = 8,
    ENABLE_USEITEM = 16,
    ENABLE_ATTACK = 32,
    ENABLE_BEATTACKED = 64,
    ENABLE_BEKILLED = 128,
    ENABLE_PICKUP = 256,
    ENABLE_DEATHDROPITEM = 512,
    ENABLE_VEHICLEAUTOFORWARD = 1024,
    CUR_STRENGTH = 28,
    MAX_STRENGTH = 29,
    STRENGTH_RECOVER = 30,
    ATK_PHYSICAL = 31,
    ATK_MAGIC = 32,
    DEF_PHYSICAL = 33,
    DEF_MAGIC = 34
  },
  constructor = function(self)
    self.DevEventPermits = {}
    self.DevActionPermits = {}
    SandboxLuaMsg:SubscibeMsgHandle(SANDBOX_LUAMSG_NAME.UGC.TRIGGER_OPEN_DEVELOPSTORE, function(content)
      if content then
        TriggerShowDeveloperStore(content.bOpen)
      end
    end)
    SandboxLuaMsg:SubscibeMsgHandle(SANDBOX_LUAMSG_NAME.UGC.TRIGGER_OPEN_DEVELOPSTORE_NEW, function(content)
      if content then
        ShowDeveloperStore(true)
      end
    end)
    SandboxLuaMsg:SubscibeMsgHandle(SANDBOX_LUAMSG_NAME.UGC.TRIGGER_OPEN_DEVELOPSTORE_TAB, function(content)
      if content then
        ShowDeveloperStoreTab(content.page, content.name)
      end
    end)
  end,
  checkDevFunPermits = function(self, eventname, actionid)
    if not eventname then
      return true
    end
    if ns_version and ns_version.Disable_TriggerID and next(ns_version.Disable_TriggerID) and not next(self.DevEventPermits) and not next(self.DevActionPermits) then
      local tab = ns_version.Disable_TriggerID
      local relapiid = check_apiid_ver_conditions(tab)
      if relapiid then
        local eventid = utils.split(tab.ID, ",")
        if eventid then
          for k, v in pairs(eventid) do
            local id = tonumber(v)
            if TriggerFactorToEvent[id] then
              local name = TriggerFactorToEvent[id]
              if type(name) == "table" then
                name = name[1]
              end
              self.DevEventPermits[name] = true
            else
              self.DevActionPermits[id] = true
            end
          end
        end
      end
    end
    if self.DevEventPermits[eventname] and self.DevActionPermits[actionid] then
      return false
    end
    return true
  end,
  getPlayerByUin = function(self, objid)
    local player
    objid = tonumber(objid)
    if objid then
      if objid == 0 then
        player = CurMainPlayer
      elseif WorldMgr and WorldMgr.getPlayerByUin then
        player = WorldMgr:getPlayerByUin(objid)
      elseif CurWorld then
        player = CurWorld:getActorMgr():findPlayerByUin(objid)
      end
    end
    if player then
      return ErrorCode.OK, player
    else
      return ErrorCode.FAILED
    end
  end,
  getStrengthSetting = function(self, player)
    if not player then
      return false
    end
    local baseSetterMgr = WorldMgr and WorldMgr:getBaseSettingManager() or nil
    if baseSetterMgr then
      local teamid = player:getTeam()
      return baseSetterMgr:getIsStrengthUsed(teamid, false)
    end
    return true
  end,
  getHostUin = function(self)
    if ns_SRR and ns_SRR.cloud_mode == 1 and zmqMgr_ then
      if ClientCurGame and ClientCurGame.getGameLeaderUin then
        local uin = ClientCurGame:getGameLeaderUin()
        return ErrorCode.OK, uin
      end
    elseif ClientCurGame and ClientCurGame.getHostUin then
      local uin = ClientCurGame:getHostUin()
      return ErrorCode.OK, uin
    end
    return ErrorCode.FAILED
  end,
  getGameResults = function(self, objid)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(objid)
    if player then
      local ret = player:getGameResults()
      return ErrorCode.OK, ret
    end
    return ErrorCode.FAILED
  end,
  setGameResults = function(self, objid, result)
    if isTypeError("number", result) then
      return ErrorCode.FAILED
    end
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(objid)
    if player then
      player:setGameResults(result)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getGameScore = function(self, objid)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(objid)
    if player then
      local score = player:getGameScore()
      return ErrorCode.OK, score
    end
    return ErrorCode.FAILED
  end,
  setGameScore = function(self, objid, score)
    if isTypeError("number", score) then
      return ErrorCode.FAILED
    end
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(objid)
    if player and type(score) == "number" then
      player:setGameScore(score)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getGameRanking = function(self, objid)
    local rt, player = self:getPlayerByUin(objid)
    if player then
      local ret = player:getGameRanking()
      return ErrorCode.OK, ret
    end
    return ErrorCode.FAILED
  end,
  setGameRanking = function(self, objid, rank)
    if isTypeError("number", rank) then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(objid)
    if player and type(rank) == "number" then
      player:setGameRanking(rank)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  walkForward = function(self, objid, distance, exid)
    exid = exid or 0
    if _G.isTypeError("number", distance, exid) then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(objid)
    if player then
      player:walkForward(distance, exid)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  walkStrafing = function(self, objid, distance, exid)
    exid = exid or 0
    if _G.isTypeError("number", distance, exid) then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(objid)
    if player then
      player:walkStrafing(distance, exid)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  walkUp = function(self, objid, distance, exid)
    exid = exid or 0
    if _G.isTypeError("number", distance, exid) then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(objid)
    if player then
      player:walkUp(distance, exid)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  walkRight = function(self, objid, distance, exid)
    exid = exid or 0
    if _G.isTypeError("number", distance, exid) then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(objid)
    if player then
      player:walkRight(distance, exid)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  walkAlongY = function(self, objid, distance, exid)
    exid = exid or 0
    if _G.isTypeError("number", distance, exid) then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(objid)
    if player then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  gainItems = function(self, objid, itemid, num, prioritytype)
    itemid = tonumber(itemid)
    num = tonumber(num)
    prioritytype = tonumber(prioritytype)
    if _G.isTypeError("number", itemid, num, prioritytype) then
      return ErrorCode.FAILED
    end
    local def = DefMgr:getItemDef(itemid)
    if not def or def.ScriptMasking and def.ScriptMasking == 1 then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(objid)
    if player then
      local addnum = player:gainItems(itemid, num, prioritytype)
      if 0 <= addnum then
        return ErrorCode.OK, addnum
      end
    end
    return ErrorCode.FAILED
  end,
  teleportHome = function(self, objid)
    local rt, player = self:getPlayerByUin(objid)
    if player then
      player:teleportHome()
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getCurToolID = function(self, objid)
    local rt, player = self:getPlayerByUin(objid)
    if player then
      local ret = player:getCurToolID()
      return ErrorCode.OK, ret
    end
    return ErrorCode.FAILED
  end,
  getNickname = function(self, objid)
    local rt, player = self:getPlayerByUin(objid)
    if player then
      local name = player:getNickname()
      return ErrorCode.OK, name
    end
    return ErrorCode.FAILED
  end,
  removeBackpackItem = function(self, objid, itemid, num)
    if _G.isTypeError("number", itemid, num) then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(objid)
    if player then
      player:removeBackpackItem(itemid, num)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getDieTimes = function(self, objid)
    local rt, player = self:getPlayerByUin(objid)
    if player then
      local ret = player:getDieTimes()
      return ErrorCode.OK, ret
    end
    return ErrorCode.FAILED
  end,
  getLeftLifeNum = function(self, objid)
    local rt, player = self:getPlayerByUin(objid)
    if player then
      local ret = player:getLeftLifeNum()
      return ErrorCode.OK, ret
    end
    return ErrorCode.FAILED
  end,
  setTeam = function(self, objid, teamid)
    if _G.isTypeError("number", teamid) then
      return ErrorCode.FAILED
    end
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(objid)
    if player then
      player:setTeam(teamid)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getTeam = function(self, objid)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(objid)
    if player then
      local ret = player:getTeam()
      return ErrorCode.OK, ret
    end
    return ErrorCode.FAILED
  end,
  isMainPlayer = function(self, objid)
    if CurMainPlayer ~= nil and CurMainPlayer:getUin() == objid then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getMainPlayerUin = function()
    if CurMainPlayer ~= nil then
      local uin = CurMainPlayer:getUin()
      return ErrorCode.OK, uin
    end
    return ErrorCode.FAILED
  end,
  setRoleInfoForEducationMapCalledUin = nil,
  setMainPlayerUin = function(self, uin, token, sign)
    if not isEducationalVersion then
      return ErrorCode.FAILED
    end
    MiniCodeUtils:Log("zuoyou***, setMainPlayerUin begin", tostring(uin), tostring(token), tostring(sign))
    if SlsLog then
      SlsLog:logStart("lite_loading", "lite_login", {uin = uin})
    end
    if MCodeWorldStatus then
      MCodeWorldStatus:playerBeginLogin()
    end
    if not ClientMgr or not ClientMgr:isEducationLiteGame() then
      LuaInterface:log("zuoyou***, setMainPlayerUin eror")
      return ErrorCode.FAILED
    end
    local conn = _G.container.conn
    conn.authed = true
    conn.token = token
    conn.sign = sign
    reset_login_sign()
    get_login_sign()
    if not self.setRoleInfoForEducationMapCalledUin or self.setRoleInfoForEducationMapCalledUin ~= uin then
      self.setRoleInfoForEducationMapCalledUin = uin
      LuaInterface:setRoleInfoForEducationMap(1, "", 4, uin, AccountManager:getCurWorldId())
      ResourceCenterInitResLib()
    end
    threadpool:work(function()
      if _G.minicode_requestEnterGame2New_once or AccountManager:requestEnterGame2New() then
        _G.minicode_requestEnterGame2New_once = true
        local code, extraArcvNum = AccountManager:setAccountAuth_MiniCode(uin, token)
        if code ~= ErrorCode.OK then
          MiniCodeUtils:Log("zuoyou****setAccountAuth_MiniCode, login failed!!", code, extraArcvNum, Model, SkinID)
          MsgApi.loginFailed()
          MsgApi.mapLoadedFail({
            type = 2,
            msg = "\232\180\166\229\143\183\233\170\140\232\175\129\229\164\177\232\180\165\239\188\140\232\175\183\233\135\141\232\175\149",
            sceneInfo = MCodeManager:getSceneInfo()
          })
          return
        end
        conn.authed = true
        conn.token = token
        conn.sign = sign
        reset_login_sign()
        get_login_sign()
        WWW_get_cf_info()
        local uin = AccountManager:getUin()
        local nickName = AccountManager:getNickName()
        local Model = 1
        local SkinID = 4
        if MCodeManager._roleInfoWhenOnAccountDirty and next(MCodeManager._roleInfoWhenOnAccountDirty) then
          Model = MCodeManager._roleInfoWhenOnAccountDirty.Model
          SkinID = MCodeManager._roleInfoWhenOnAccountDirty.RoleSkinID
        end
        MiniCodeUtils:Log("pyf test setAccountAuth_MiniCode", code, extraArcvNum, Model, SkinID)
        LuaInterface:setRoleInfoForEducationMap(Model, nickName, SkinID, uin, AccountManager:getCurWorldId())
        if MCodeMgr then
          local tExtraArcvNumInfo = {
            0,
            uin,
            extraArcvNum
          }
          MCodeMgr:miniCodeCallBack(-17, JSON:encode(tExtraArcvNumInfo))
        end
        if SlsLog then
          SlsLog:logSuccess("lite_loading", "lite_login", {loginCode = code, extraArcvNum = extraArcvNum})
        end
        if MCodeWorldStatus then
          MCodeWorldStatus:playerLoginSuccess()
        end
      end
    end)
    return ErrorCode.OK
  end,
  setRoleInfoForEducationMap = function(self, modle, nickname, skinid, uin, wid)
    LuaInterface:setRoleInfoForEducationMap(modle, nickname, skinid, uin, wid)
    return ErrorCode.OK
  end,
  getFoodLevel = function(self, objid)
    local rt, player = self:getPlayerByUin(objid)
    if player and player.getPlayerAttrib then
      local strength = self:getStrengthSetting(player)
      if strength then
        return ErrorCode.FAILED
      end
      local value = player:getPlayerAttrib():getFoodLevel()
      return ErrorCode.OK, value
    end
    return ErrorCode.FAILED
  end,
  setFoodLevel = function(self, objid, foodLevel)
    if _G.isTypeError("number", foodLevel) then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(objid)
    if player and player.getPlayerAttrib then
      local strength = self:getStrengthSetting(player)
      if strength then
        return ErrorCode.FAILED
      end
      player:getPlayerAttrib():setFoodLevel(foodLevel)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getCurShotcut = function(self, objid)
    local rt, player = self:getPlayerByUin(objid)
    if player and player.getPlayerAttrib then
      local scutIdx = player:getPlayerAttrib():getCurShotcut()
      return ErrorCode.OK, scutIdx
    end
    return ErrorCode.FAILED, 0
  end,
  onCurToolUsed = function(self, objid, num)
    num = tonumber(num)
    if _G.isTypeError("number", num) then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(objid)
    if player and player.getPlayerAttrib then
      player:getPlayerAttrib():onCurToolUsed(num)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  setSkillCD = function(self, objid, itemid, cd)
    if _G.isTypeError("number", itemid, cd) then
      return ErrorCode.FAILED
    end
    if not cd then
      local toolDef = DefMgr:getToolDef(itemid)
      if not toolDef then
        return ErrorCode.FAILED
      end
      cd = toolDef.SkillCD
    end
    local rt, player = self:getPlayerByUin(objid)
    if player then
      player:setSkillCD(itemid, cd)
      player:syncSkillCD(itemid, cd)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  reviveToPos = function(self, objid, x, y, z)
    if _G.isTypeError("number", x, y, z) then
      return ErrorCode.FAILED
    end
    x = x * 100 + 50
    y = y * 100
    z = z * 100 + 50
    local rt, player = self:getPlayerByUin(objid)
    if player then
      if player:revive(0, x, y, z) then
        return ErrorCode.OK
      else
        return ErrorCode.FAILED
      end
    end
    return ErrorCode.FAILED
  end,
  setRevivePoint = function(self, objid, x, y, z)
    if _G.isTypeError("number", x, y, z) then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(objid)
    if player then
      player:setRevivePoint(x, y, z)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  mountActor = function(self, playerid, objid, posindex)
    if _G.isTypeError("number", objid, posindex) then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(playerid)
    if player then
      player:mountActorForTrigger(objid, posindex)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  playAct = function(self, objid, actid)
    if _G.isTypeError("number", actid) then
      return ErrorCode.FAILED
    end
    local def = DefMgr:getTriggerActDef(actid)
    if not def then
      return ErrorCode.FAILED
    end
    local tdata = {objid = objid, actid = actid}
    return ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.PLAYER_PLAY_ACT, tdata)
  end,
  notifyGameInfo2Self = function(self, objid, info)
    local rt, player = self:getPlayerByUin(objid)
    if player and info and type(info) == "string" then
      player:notifyGameInfo2Self(1, 0, 0, info)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  useItem = function(self, objid, itemid, status, onshift)
    if _G.isTypeError("number", itemid) then
      return ErrorCode.FAILED
    end
    onshift = onshift or false
    local rt, player = self:getPlayerByUin(objid)
    if player then
      if not status then
        local def = DefMgr:getItemDef(itemid)
        if def then
          if def.UseTarget == ITEM_USE_PRESSFOOD then
            status = 1
          elseif def.UseTarget == ITEM_USE_GUN then
            status = 0
          end
        end
      end
      status = status or 0
      if player:useItem(itemid, status, onshift) then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  rotateCamera = function(self, objid, yaw, pitch)
    local rt, player = self:getPlayerByUin(objid)
    yaw = tonumber(yaw)
    pitch = tonumber(pitch)
    if player and yaw and pitch then
      player:rotateCamera(yaw, pitch)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  changeViewMode = function(self, objid, viewmodel, islock)
    if _G.isTypeError("number", viewmodel) or _G.isTypeError("boolean", islock) then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(objid)
    if player then
      player:changeViewMode(viewmodel, islock)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  setActionAttrState = function(self, objid, actionattr, switch)
    if _G.isTypeError("number", actionattr) or _G.isTypeError("boolean", switch) then
      return ErrorCode.FAILED
    end
    local rt, player = self:getPlayerByUin(objid)
    if player then
      local tdata = {}
      tdata[1] = "actorattr"
      tdata[2] = {
        id = objid,
        attr = actionattr,
        switch = switch
      }
      local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.TRIGGERSTATEATTR, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  checkActionAttrState = function(self, objid, actionattr)
    if _G.isTypeError("number", actionattr) then
      return ErrorCode.FAILED
    end
    local ret, player = self:getPlayerByUin(objid)
    if player then
      local isTrue = false
      if ActorComponentCallModule then
        isTrue = ActorComponentCallModule(player, "ActionAttrStateComponent", "checkActionAttrState", actionattr)
      else
        isTrue = player:checkActionAttrState(actionattr)
      end
      if isTrue then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  isEquipByResID = function(self, objid, resid)
    if _G.isTypeError("number", resid) then
      return ErrorCode.FAILED
    end
    local ret, player = self:getPlayerByUin(objid)
    if player and player.isEquipByResID and player:isEquipByResID(resid) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getAtt = function(self, objid, atttype)
    if _G.isTypeError("number", atttype) then
      return ErrorCode.FAILED
    end
    local ret, player = self:getPlayerByUin(objid)
    if ret == ErrorCode.OK and player then
      local att = player:getAttrib()
      if atttype == self.PLAYERATTR.MAX_HP then
        return ret, att:getBasicMaxHP()
      elseif atttype == self.PLAYERATTR.CUR_HP then
        return ret, att:getHP()
      elseif atttype == self.PLAYERATTR.HP_RECOVER then
        return ret, att:getHPRecover()
      elseif atttype == self.PLAYERATTR.CUR_HUNGER then
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          local strength = self:getStrengthSetting(player)
          if strength then
            return ErrorCode.FAILED
          end
          return ret, playerAtt:getFoodLevel()
        end
      elseif atttype == self.PLAYERATTR.CUR_OXYGEN then
        local livingAtt = player:getLivingAttrib()
        if livingAtt then
          return ret, livingAtt:getOxygen()
        end
      elseif atttype == self.PLAYERATTR.WALK_SPEED then
        return ret, att:getSpeedAtt(Actor_Walk_Speed)
      elseif atttype == self.PLAYERATTR.RUN_SPEED then
        return ret, att:getSpeedAtt(Actor_Run_Speed)
      elseif atttype == self.PLAYERATTR.SWIN_SPEED then
        return ret, att:getSpeedAtt(Actor_Swim_Speed)
      elseif atttype == self.PLAYERATTR.JUMP_POWER then
        return ret, att:getSpeedAtt(Actor_Jump_Speed)
      elseif atttype == self.PLAYERATTR.SNEAK_SPEED then
        return ret, att:getSpeedAtt(Actor_Sneak_Speed)
      elseif atttype == self.PLAYERATTR.DODGE then
        return ret, player:getAiInvulnerableProb()
      elseif atttype == self.PLAYERATTR.ATK_MELEE then
        local livingAtt = player:getLivingAttrib()
        if livingAtt then
          return ret, livingAtt:getAttackBaseLua(0)
        end
      elseif atttype == self.PLAYERATTR.ATK_REMOTE then
        local livingAtt = player:getLivingAttrib()
        if livingAtt then
          return ret, livingAtt:getAttackBaseLua(1)
        end
      elseif atttype == self.PLAYERATTR.DEF_MELEE then
        local livingAtt = player:getLivingAttrib()
        if livingAtt then
          return ret, livingAtt:getArmorBaseLua(0)
        end
      elseif atttype == self.PLAYERATTR.DEF_REMOTE then
        local livingAtt = player:getLivingAttrib()
        if livingAtt then
          return ret, livingAtt:getArmorBaseLua(1)
        end
      elseif atttype == self.PLAYERATTR.LEVEL then
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          return ret, math.ceil(playerAtt:getExp() / 100)
        end
      elseif atttype == self.PLAYERATTR.DIMENSION then
        return ret, player:getCustomScale()
      elseif atttype == self.PLAYERATTR.SCORE then
        return self:getGameScore(objid)
      elseif atttype == self.PLAYERATTR.CUR_LEVELEXP then
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          return ret, playerAtt:getCurLevelExp()
        end
      elseif atttype == self.PLAYERATTR.CUR_LEVEL then
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          return ret, playerAtt:getCurLevel()
        end
      elseif atttype == self.PLAYERATTR.CUR_STRENGTH then
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          local strength = self:getStrengthSetting(player)
          if not strength then
            return ErrorCode.FAILED
          end
          return ret, playerAtt:getStrength()
        end
      elseif atttype == self.PLAYERATTR.MAX_STRENGTH then
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          local strength = self:getStrengthSetting(player)
          if not strength then
            return ErrorCode.FAILED
          end
          return ret, playerAtt:getBasicMaxStrength()
        end
      elseif atttype == self.PLAYERATTR.STRENGTH_RECOVER then
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          local strength = self:getStrengthSetting(player)
          if not strength then
            return ErrorCode.FAILED
          end
          return ret, playerAtt:getBasicStrengthRestore()
        end
      elseif atttype == self.PLAYERATTR.ATK_PHYSICAL then
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          return ret, playerAtt:getPlayerBaseAttr(PATTR_ATTACKPHY)
        end
      elseif atttype == self.PLAYERATTR.ATK_MAGIC then
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          return ret, playerAtt:getPlayerBaseAttr(PATTR_ATTACKELEM)
        end
      elseif atttype == self.PLAYERATTR.DEF_PHYSICAL then
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          return ret, playerAtt:getPlayerBaseAttr(PATTR_DEFPHY)
        end
      elseif atttype == self.PLAYERATTR.DEF_MAGIC then
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          return ret, playerAtt:getPlayerBaseAttr(PATTR_DEFELEM)
        end
      end
    end
    return ErrorCode.FAILED
  end,
  setAtt = function(self, objid, val, atttype)
    if _G.isTypeError("number", atttype, val) then
      return ErrorCode.FAILED
    end
    local ret, player = self:getPlayerByUin(objid)
    if player then
      local att = player:getAttrib()
      if not att then
        return ErrorCode.FAILED
      end
      if atttype == self.PLAYERATTR.MAX_HP then
        val = math.max(val, 0)
        att:setBasicMaxHP(val)
        return ret
      elseif atttype == self.PLAYERATTR.CUR_HP then
        val = math.max(val, 0)
        att:setHpForTrigger(val)
        return ret
      elseif atttype == self.PLAYERATTR.HP_RECOVER then
        val = math.max(val, 0)
        att:setHPRecover(val)
        return ret
      elseif atttype == self.PLAYERATTR.CUR_HUNGER then
        val = math.max(val, 0)
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          local strength = self:getStrengthSetting(player)
          if strength then
            return ErrorCode.FAILED
          end
          playerAtt:setFoodLevel(val)
          return ret
        end
      elseif atttype == self.PLAYERATTR.CUR_OXYGEN then
        val = math.max(val, 0)
        local livingAtt = player:getLivingAttrib()
        if livingAtt then
          livingAtt:setOxygen(val)
          return ret
        end
      elseif atttype == self.PLAYERATTR.WALK_SPEED then
        att:setSpeedAtt(Actor_Walk_Speed, val)
        return ret
      elseif atttype == self.PLAYERATTR.RUN_SPEED then
        att:setSpeedAtt(Actor_Run_Speed, val)
        return ret
      elseif atttype == self.PLAYERATTR.SWIN_SPEED then
        att:setSpeedAtt(Actor_Swim_Speed, val)
        return ret
      elseif atttype == self.PLAYERATTR.JUMP_POWER then
        att:setSpeedAtt(Actor_Jump_Speed, val)
        return ret
      elseif atttype == self.PLAYERATTR.SNEAK_SPEED then
        att:setSpeedAtt(Actor_Sneak_Speed, val)
        return ret
      elseif atttype == self.PLAYERATTR.DODGE then
        player:setDodge(val)
        return ret
      elseif atttype == self.PLAYERATTR.ATK_MELEE then
        local livingAtt = player:getLivingAttrib()
        if livingAtt then
          livingAtt:setAttackBaseLua(0, val)
          return ret
        end
      elseif atttype == self.PLAYERATTR.ATK_REMOTE then
        local livingAtt = player:getLivingAttrib()
        if livingAtt then
          livingAtt:setAttackBaseLua(1, val)
          return ret
        end
      elseif atttype == self.PLAYERATTR.DEF_MELEE then
        local livingAtt = player:getLivingAttrib()
        if livingAtt then
          livingAtt:setArmorBaseLua(0, val)
          return ret
        end
      elseif atttype == self.PLAYERATTR.DEF_REMOTE then
        local livingAtt = player:getLivingAttrib()
        if livingAtt then
          livingAtt:setArmorBaseLua(1, val)
          return ret
        end
      elseif atttype == self.PLAYERATTR.LEVEL then
        if val < 0 then
          return ErrorCode.FAILED
        end
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          playerAtt:setExp(val * 100)
          return ret
        end
      elseif atttype == self.PLAYERATTR.DIMENSION then
        if val <= 0 then
          return ErrorCode.FAILED
        end
        player:setCustomScale(val)
        player:syncCustomScale()
        return ret
      elseif atttype == self.PLAYERATTR.SCORE then
        if val < 0 then
          return ErrorCode.FAILED
        end
        self:setGameScore(objid, val)
        return ret
      elseif atttype == self.PLAYERATTR.CUR_LEVELEXP then
        if val < 0 then
          return ErrorCode.FAILED
        end
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          playerAtt:setCurLevelExp(val)
          return ret
        end
      elseif atttype == self.PLAYERATTR.CUR_LEVEL then
        if val < 0 then
          return ErrorCode.FAILED
        end
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          playerAtt:setCurLevel(val)
          return ret
        end
      elseif atttype == self.PLAYERATTR.CUR_STRENGTH then
        if val < 0 then
          val = 0
        end
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          local strength = self:getStrengthSetting(player)
          if not strength then
            return ErrorCode.FAILED
          end
          playerAtt:setStrength(val)
          return ret
        end
      elseif atttype == self.PLAYERATTR.MAX_STRENGTH then
        if val < 0 then
          val = 1
        end
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          local strength = self:getStrengthSetting(player)
          if not strength then
            return ErrorCode.FAILED
          end
          playerAtt:setBasicMaxStrength(val)
          return ret
        end
      elseif atttype == self.PLAYERATTR.STRENGTH_RECOVER then
        if val < 0 then
          val = 0
        end
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          local strength = self:getStrengthSetting(player)
          if not strength then
            return ErrorCode.FAILED
          end
          playerAtt:setBasicStrengthRestore(val)
          return ret
        end
      elseif atttype == self.PLAYERATTR.ATK_PHYSICAL then
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          playerAtt:setPlayerBaseAttr(PATTR_ATTACKPHY, val)
          return ret
        end
      elseif atttype == self.PLAYERATTR.ATK_MAGIC then
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          playerAtt:setPlayerBaseAttr(PATTR_ATTACKELEM, val)
          return ret
        end
      elseif atttype == self.PLAYERATTR.DEF_PHYSICAL then
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          playerAtt:setPlayerBaseAttr(PATTR_DEFPHY, val)
          return ret
        end
      elseif atttype == self.PLAYERATTR.DEF_MAGIC then
        local playerAtt = player:getPlayerAttrib()
        if playerAtt then
          playerAtt:setPlayerBaseAttr(PATTR_DEFELEM, val)
          return ret
        end
      end
    end
    return ErrorCode.FAILED
  end,
  setPosition = function(self, objid, x, y, z)
    if _G.isTypeError("number", x, y, z) then
      return ErrorCode.FAILED
    end
    local ret, player = self:getPlayerByUin(objid)
    if not player then
      return ErrorCode.FAILED
    end
    x = x and x * 100
    y = y and y * 100
    z = z and z * 100
    if not (x and y) or not z then
      local srcx, srcy, srcz = player:getPosition(0, 0, 0)
      x = x or srcx
      y = y or srcy
      z = z or srcz
    end
    if CurWorld and player.gotoPosEx then
      local world = CurWorld._cptr or CurWorld
      player:gotoPosEx(world, x, y, z)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getAimPos = function(self, objid)
    local ret, player = self:getPlayerByUin(objid)
    if player then
      local ret, x, y, z = player:getAimPos(0, 0, 0)
      if ret then
        x, y, z = x * 0.01, y * 0.01, z * 0.01
        return ErrorCode.OK, x, y, z
      end
    end
    return ErrorCode.FAILED
  end,
  setItemAttAction = function(self, objid, itemid, atttype, switch)
    if _G.isTypeError("number", itemid, atttype) or _G.isTypeError("boolean", switch) then
      return ErrorCode.FAILED
    end
    local ret, player = self:getPlayerByUin(objid)
    if player then
      local playerAtt = player:getPlayerAttrib()
      if playerAtt then
        playerAtt:setItemAttAction(itemid, atttype, switch)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getMusicPathById = function(self, soundId)
    if type(soundId) == "string" and string.sub(soundId, 1, 2) == "s_" then
      return ErrorCode.OK, soundId, 0
    end
    if DefMgr and DefMgr.getSoundDef then
      local soundDef = DefMgr:getSoundDef(soundId)
      if soundDef then
        local path = soundDef.SoundPath
        local name = string.gsub(path, "%.", "/")
        return ErrorCode.OK, "sounds/" .. name .. ".ogg"
      end
    end
    if soundId < 0 then
      local path = g_audio_root .. math.abs(soundId)
      return ErrorCode.OK, path
    end
    return ErrorCode.FAILED
  end,
  playMusic = function(self, objid, soundId, volume, pitch, isLoop)
    local ret, player = self:getPlayerByUin(objid)
    local ret, fpath = self:getMusicPathById(soundId)
    if player and fpath then
      volume = tonumber(volume) or 100
      pitch = pitch or 1
      isLoop = isLoop or false
      volume = volume * 0.01
      if type(soundId) == "string" and string.sub(soundId, 1, 2) == "s_" or soundId < 0 then
        if CurWorld and CurWorld.getEffectMgr then
          local longSound = LongSound()
          longSound.objid = objid
          longSound.type = SOUND_TYPE_OGG
          longSound.worldId = CurWorld:getCurMapID()
          longSound.volume = volume
          longSound.isLoop = isLoop
          longSound.duration = 0
          longSound:setPath(fpath)
          CurWorld:getEffectMgr():playLongSound2D(longSound)
        else
          return ErrorCode.FAILED
        end
      else
        player:playMusicByTrigger(fpath, volume, pitch, isLoop)
      end
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  stopMusic = function(self, objid, soundId)
    local ret, player = self:getPlayerByUin(objid)
    local ret, fpath = self:getMusicPathById(soundId)
    if player and fpath and soundId then
      if type(soundId) == "string" and string.sub(soundId, 1, 2) == "s_" or soundId < 0 then
        if CurWorld and CurWorld.getEffectMgr then
          CurWorld:getEffectMgr():stopLongSound2D(fpath, objid)
        else
          return ErrorCode.FAILED
        end
      else
        player:stopMusicByTrigger(fpath)
      end
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  setGameWin = function(self, objid)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FAILED
    end
    if WorldMgr then
      local GameMakerMgr = WorldMgr:getGameMakerManager()
      if GameMakerMgr and GameMakerMgr.doGameEnd ~= nil then
        local ret = GameMakerMgr:doGameEndWithWinner(objid)
        if ret then
          return ErrorCode.OK
        end
      end
    end
    return ErrorCode.FAILED
  end,
  openDevStore = function(self, objid, eventname)
    local triggerID = 3160002
    if not self:checkDevFunPermits(eventname, triggerID) then
      return ErrorCode.FAILED
    end
    ScriptSupportFunc:checkRealOwnerIsDeveloperCallback(function(cobjid)
      threadpool:work(function()
        threadpool:wait(0.1)
        local bOpen = false
        if eventname == "UI.Button.TouchBegin" or eventname == "UI.Button.Click" then
          bOpen = true
        end
        local selfUin = 0
        if GetGameInfo():GetRoomHostType() ~= ROOM_SERVER_RENT and WorldMgr then
          selfUin = WorldMgr:getWorldOwnerUin()
        end
        if selfUin == cobjid then
          TriggerShowDeveloperStore(bOpen)
        else
          local param = {}
          param.bOpen = bOpen
          param.triggerID = triggerID
          SandboxLuaMsg.sendToClient(cobjid, SANDBOX_LUAMSG_NAME.UGC.TRIGGER_OPEN_DEVELOPSTORE, param)
        end
        return ErrorCode.OK
      end)
    end, objid)
    return ErrorCode.OK
  end,
  openDevStoreNew = function(self, objid, eventname)
    local triggerID = 3160006
    if not self:checkDevFunPermits(eventname, triggerID) then
      return ErrorCode.FAILED
    end
    ScriptSupportFunc:checkRealOwnerIsDeveloperCallback(function(cobjid)
      threadpool:work(function()
        threadpool:wait(0.1)
        local selfUin = 0
        if GetClientInfo():getRoomHostType() ~= ROOM_SERVER_RENT and WorldMgr then
          selfUin = WorldMgr:getWorldOwnerUin()
        end
        if selfUin == cobjid then
          ShowDeveloperStore(true)
        else
          local param = {}
          param.triggerID = triggerID
          SandboxLuaMsg.sendToClient(cobjid, SANDBOX_LUAMSG_NAME.UGC.TRIGGER_OPEN_DEVELOPSTORE_NEW, param)
        end
        return ErrorCode.OK
      end)
    end, objid)
    return ErrorCode.OK
  end,
  openDevStoreTab = function(self, objid, page, name)
    local triggerID = 3160007
    if not self:checkDevFunPermits(eventname, triggerID) then
      return ErrorCode.FAILED
    end
    ScriptSupportFunc:checkRealOwnerIsDeveloperCallback(function(cobjid)
      threadpool:work(function()
        threadpool:wait(0.1)
        local selfUin = 0
        if GetClientInfo():getRoomHostType() ~= ROOM_SERVER_RENT and WorldMgr then
          selfUin = WorldMgr:getWorldOwnerUin()
        end
        if selfUin == cobjid then
          ShowDeveloperStoreTab(page, name)
        else
          local param = {}
          param.triggerID = triggerID
          param.page = page
          param.name = name
          SandboxLuaMsg.sendToClient(cobjid, SANDBOX_LUAMSG_NAME.UGC.TRIGGER_OPEN_DEVELOPSTORE_TAB, param)
        end
        return ErrorCode.OK
      end)
    end, objid)
    return ErrorCode.OK
  end,
  getPropsType = function(self, objid)
    local ret, player = self:getPlayerByUin(objid)
    if player and player.getCurToolID then
      local itemid = player:getCurToolID()
      if 0 < itemid then
        return ErrorCode.OK, itemid
      end
    end
    return ErrorCode.FAILED
  end,
  playAdvertising = function(self, objid, adname, callbackevent)
    local eventname = callbackevent and callbackevent.name
    local eventparams = callbackevent and callbackevent.params
    if not objid or not eventname then
      return ErrorCode.FAILED
    end
    local eventstr = eventparams and eventparams.def and eventparams.def.msgStr
    local triggerID = 3160001
    if eventparams and eventparams.def and eventparams.def.triggerID then
      triggerID = eventparams.def.triggerID
    end
    if not self:checkDevFunPermits(eventstr, triggerID) then
      return ErrorCode.FAILED
    end
    ScriptSupportFunc:checkRealOwnerIsDeveloperCallback(function(objid, adname, callbackevent)
      local tdata = {
        adname = adname,
        triggerevent = callbackevent,
        triggerid = triggerID
      }
      ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.PLAYER_ADVERTISING, tdata)
    end, objid, adname, callbackevent)
    return ErrorCode.OK
  end,
  playAdvertisingTask = function(self, objid, adname, taskname, tdata)
    if not (objid and adname) or not taskname then
      return ErrorCode.FAILED
    end
    local eventstr = tdata and tdata.msgStr
    if not self:checkDevFunPermits(eventstr, 3160001) then
      return ErrorCode.FAILED
    end
    ScriptSupportFunc:checkRealOwnerIsDeveloperCallback(function(objid, adname, taskname)
      local tdata = {
        adname = adname,
        taskname = taskname,
        msgStr = eventstr
      }
      ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.PLAYER_ADVERTISING_CALLBACK, tdata)
    end, objid, adname, taskname)
    return ErrorCode.OK
  end,
  appendSpeed = function(self, objid, vx, vy, vz)
    if _G.isTypeError("number", vx, vy, vz) then
      return ErrorCode.FAILED
    end
    local ret, player = self:getPlayerByUin(objid)
    if player then
      local tdata = {
        vx = vx * 100,
        vy = vy * 100,
        vz = vz * 100
      }
      player:addMotion(tdata.vx, tdata.vy, tdata.vz)
      if not CurMainPlayer or CurMainPlayer:getUin() ~= player:getUin() then
        local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.PLAYER_APPENDSPEED, tdata)
        if ret then
          return ErrorCode.OK
        end
      end
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  setCheckBoxScale = function(self, objid, range)
    if _G.isTypeError("number", range) then
      return ErrorCode.FAILED
    end
    local ret, player = self:getPlayerByUin(objid)
    if player and player:setCheckBoxScale(range) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  openBoxByPos = function(self, objid, x, y, z)
    if _G.isTypeError("number", x, y, z) then
      return ErrorCode.FAILED
    end
    x = math.floor(x)
    z = math.floor(z)
    local ret, player = self:getPlayerByUin(objid)
    if player and player:openBoxByPos(x, y, z) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  forceOpenBoxUI = function(self, objid, itemid)
    if _G.isTypeError("number", itemid) then
      return ErrorCode.FAILED
    end
    local ret, player = self:getPlayerByUin(objid)
    if player and player:forceOpenBoxUI(itemid) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  openDevGoodsBuyDialog = function(self, objid, devGoodsId, customDesc, tdata)
    if _G.isTypeError("number", devGoodsId) then
      return ErrorCode.FAILED
    end
    if nil == tdata then
      tdata = {}
    end
    local eventstr = tdata and tdata.msgStr
    if not self:checkDevFunPermits(eventstr, 3160003) then
      return ErrorCode.FAILED
    end
    tdata.itemid = devGoodsId
    tdata.customDesc = customDesc
    local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.PLAYER_DEVGOODS, tdata)
    if ret then
      AddTempPlayerSSDevGoods(objid, devGoodsId)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  openDevGoodsBuyDetailedDialog = function(self, objid, devGoodsId, tdata)
    if _G.isTypeError("number", devGoodsId) then
      return ErrorCode.FAILED
    end
    if nil == tdata then
      tdata = {}
    end
    local eventstr = tdata and tdata.msgStr
    local msg = ""
    if eventstr and TriggerEventToFactor then
      msg = TriggerEventToFactor(eventstr)
    end
    local bOpen = false
    if msg == "1120004" or msg == "1120001" or msg == "1120006" or msg == "1120007" then
      bOpen = true
    end
    if not bOpen and not isAbroadEvn() then
      return ErrorCode.FAILED
    end
    if not self:checkDevFunPermits(eventstr, 3160008) then
      return ErrorCode.FAILED
    end
    tdata.itemid = devGoodsId
    local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.PLAYER_DEVGOODS_DETAILS, tdata)
    if ret then
      AddTempPlayerSSDevGoods(objid, devGoodsId)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  openVideoUrl = function(self, objid, url, tdata)
    if ns_version and ns_version.video_trigger_URL then
      if not ns_version.video_trigger_URL.url then
        return ErrorCode.FAILED
      end
      local urlTab = StringSplit(ns_version.video_trigger_URL.url, ",") or {}
      for i, _url in ipairs(urlTab) do
        if url == _url then
          tdata = tdata or {}
          tdata.url = url
          local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.PLAYER_VIDEO_URL, tdata)
          if ret then
            return ErrorCode.OK
          end
          break
        end
      end
    else
      tdata = tdata or {}
      tdata.url = url
      local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.PLAYER_VIDEO_URL, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  openUIView = function(self, objid, uiname, effectid, time)
    local ret, player = self:getPlayerByUin(objid)
    if player and uiname and type(uiname) == "string" and uiname ~= "" then
      local tdata = {}
      tdata[1] = uiname
      tdata[2] = 1
      tdata[3] = effectid
      tdata[4] = time
      local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.PLAYER_SHOWUI, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  hideUIView = function(self, objid, uiname, effectid, time)
    local ret, player = self:getPlayerByUin(objid)
    if player and uiname and type(uiname) == "string" and uiname ~= "" then
      local tdata = {}
      tdata[1] = uiname
      tdata[2] = 0
      tdata[3] = effectid
      tdata[4] = time
      local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.PLAYER_SHOWUI, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  changPlayerMoveType = function(self, objid, moveType)
    local ret, player = self:getPlayerByUin(objid)
    if player then
      local tdata = {}
      tdata.objid = objid
      tdata.moveType = moveType
      local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.PLAYER_CHANGE_MOVE_TYPE, tdata)
      if ret then
        if player.isNewMoveSyncSwitchOn and player:isNewMoveSyncSwitchOn() then
          if player.changeMoveFlag then
            player:changeMoveFlag(0, moveType == MOVETYPE.FLY)
          end
        elseif player.setFlyingAndSync then
          player:setFlyingAndSync(moveType == MOVETYPE.FLY)
        end
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  shakeCamera = function(self, objid, duration, power)
    if _G.isTypeError("number", duration, power) then
      return ErrorCode.FAILED
    end
    power = power and math.floor(power) or 1
    if power <= 1 then
      power = 1
    elseif 1000 <= power then
      power = 1000
    end
    if not duration or duration <= 0 then
      duration = 1
    end
    local tdata = {}
    tdata.objid = objid
    tdata.power = power
    tdata.duration = duration
    local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.PLAYER_CAMERA_SHAKE, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  stopShakeCamera = function(self, objid)
    local tdata = {}
    tdata.objid = objid
    local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.PLAYER_CAMERA_SHAKE_STOP, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  playQQMusic = function(self, objid, musicId, volume, isLoop)
    if _G.isTypeError("number", volume) then
      return ErrorCode.FAILED
    end
    volume = volume / 100
    if volume < 0 then
      volume = 0
    end
    if 1 < volume then
      volume = 1
    end
    local tdata = {}
    tdata.objid = objid
    tdata.volume = volume
    tdata.isLoop = isLoop or false
    if type(musicId) == "string" then
      local tab = StringSplit(musicId, "|")
      if tab and tab[1] then
        tdata.musicId = tonumber(tab[1])
      else
        return ErrorCode.FAILED
      end
    elseif type(musicId) == "number" then
      tdata.musicId = musicId
    else
      return ErrorCode.FAILED
    end
    local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.PLAYER_PLAY_QQMUSIC, tdata)
    if ret then
      GetInst("QQMusicTriggerManager"):PostTriggerEvent(QQMUSICE_PLAY_BEGIN, tdata.musicId, tdata.objid)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  operateQQMusic = function(self, operate, objid)
    if _G.isTypeError("number", objid, operate) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata.objid = objid
    tdata.operate = operate
    local ret = ScriptSupportTask:sendTaskToPlayer(objid, SSTASKID.PLAYER_OP_QQMUSIC, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  OpenAppraiseView = function(self, playerid)
    return self:OpenMapInteractionView(playerid, PlayerRelations.EvaluateMaps)
  end,
  OpenCollectionView = function(self, playerid)
    return self:OpenMapInteractionView(playerid, PlayerRelations.CollectMaps)
  end,
  IsMiniVip = function(self, playerid, newTaskName)
    playerid = tonumber(playerid) or 0
    if "number" ~= type(playerid) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    table.insert(tdata, "getviplevel")
    table.insert(tdata, newTaskName)
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_OP_GAMEMSG, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  StandReportEvent = function(self, playerid, eventstr)
    if not (playerid and playerid ~= 0 and eventstr) or eventstr == "" then
      return ErrorCode.FAILED
    end
    if GameVmReport then
      GameVmReport:CollectInfo(playerid, eventstr)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SendFriendApply = function(self, playerid, playerid2)
    if _G.isTypeError("number", playerid, playerid2) then
      return ErrorCode.FAILED
    end
    if playerid == 0 or playerid2 == 0 or playerid == playerid2 then
      return ErrorCode.FAILED
    end
    local rt, player1 = self:getPlayerByUin(playerid)
    local rt, player2 = self:getPlayerByUin(playerid2)
    if not player1 or not player2 then
      return ErrorCode.FAILED
    end
    if playerid ~= playerid2 then
      local tdata = {}
      table.insert(tdata, "applyfriend")
      table.insert(tdata, playerid2)
      local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_OP_GAMEMSG, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  HasFriend = function(self, playerid, playerid2, newTaskName)
    if _G.isTypeError("number", playerid, playerid2) then
      return ErrorCode.FAILED
    end
    if playerid == 0 or playerid2 == 0 or playerid == playerid2 then
      return ErrorCode.FAILED
    end
    local rt, player1 = self:getPlayerByUin(playerid)
    local rt, player2 = self:getPlayerByUin(playerid2)
    if not player1 or not player2 then
      return ErrorCode.FAILED
    end
    local tdata = {}
    table.insert(tdata, "hasfriend")
    table.insert(tdata, newTaskName)
    table.insert(tdata, playerid2)
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_OP_GAMEMSG, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  PlayActInHand = function(self, playerid, animid, playmode)
    if _G.isTypeError("number", playerid, animid, playmode) then
      return ErrorCode.FAILED
    end
    if playerid == 0 then
      return ErrorCode.FAILED
    end
    local tdata = {}
    table.insert(tdata, "handitem")
    table.insert(tdata, playerid)
    table.insert(tdata, animid)
    table.insert(tdata, playmode)
    local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.ITEM_PLAY_ANIM, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  OpenBuiltinRank = function(self, playerid, id)
    if "number" ~= type(playerid) then
      return ErrorCode.FAILED
    end
    if id then
      local tdata = {}
      table.insert(tdata, id)
      local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_SHOWRANK, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  HideBuiltinRank = function(self, playerid)
    if "number" ~= type(playerid) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    table.insert(tdata, -1)
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_SHOWRANK, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  setMobileVibrate = function(self, playerid, time, amplitude)
    if "number" ~= type(playerid) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata.time = time
    tdata.amplitude = amplitude
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_MOBILEVIBRATE, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SetCameraPosTransformBy = function(self, playerid, vec, animid, time)
    if "number" ~= type(playerid) then
      return ErrorCode.FAILED
    end
    if "table" ~= type(vec) then
      return ErrorCode.FAILED
    end
    if "number" ~= type(animid) then
      return ErrorCode.FAILED
    end
    if "number" ~= type(time) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "CameraPosBy"
    tdata[2] = vec
    tdata[3] = animid
    tdata[4] = time
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_CAMERA, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SetCameraPosTransformTo = function(self, playerid, vec, animid, time)
    if "number" ~= type(playerid) then
      return ErrorCode.FAILED
    end
    if "table" ~= type(vec) then
      return ErrorCode.FAILED
    end
    if "number" ~= type(animid) then
      return ErrorCode.FAILED
    end
    if "number" ~= type(time) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "CameraPosTo"
    tdata[2] = vec
    tdata[3] = animid
    tdata[4] = time
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_CAMERA, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SetCameraRotTransformBy = function(self, playerid, vec, animid, time)
    if "number" ~= type(playerid) then
      return ErrorCode.FAILED
    end
    if "table" ~= type(vec) then
      return ErrorCode.FAILED
    end
    if "number" ~= type(animid) then
      return ErrorCode.FAILED
    end
    if "number" ~= type(time) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "CameraRotBy"
    tdata[2] = vec
    tdata[3] = animid
    tdata[4] = time
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_CAMERA, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SetCameraRotTransformTo = function(self, playerid, vec, animid, time)
    if "number" ~= type(playerid) then
      return ErrorCode.FAILED
    end
    if "table" ~= type(vec) then
      return ErrorCode.FAILED
    end
    if "number" ~= type(animid) then
      return ErrorCode.FAILED
    end
    if "number" ~= type(time) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "CameraRotTo"
    tdata[2] = vec
    tdata[3] = animid
    tdata[4] = time
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_CAMERA, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SetCameraFovTransformBy = function(self, playerid, value, animid, time)
    if "number" ~= type(playerid) then
      return ErrorCode.FAILED
    end
    if "number" ~= type(value) then
      return ErrorCode.FAILED
    end
    if "number" ~= type(animid) then
      return ErrorCode.FAILED
    end
    if "number" ~= type(time) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "CameraFovBy"
    tdata[2] = value
    tdata[3] = animid
    tdata[4] = time
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_CAMERA, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SetCameraFovTransformTo = function(self, playerid, value, animid, time)
    if "number" ~= type(playerid) then
      return ErrorCode.FAILED
    end
    if "number" ~= type(value) then
      return ErrorCode.FAILED
    end
    if "number" ~= type(animid) then
      return ErrorCode.FAILED
    end
    if "number" ~= type(time) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "CameraFovTo"
    tdata[2] = value
    tdata[3] = animid
    tdata[4] = time
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_CAMERA, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SetCameraAttrState = function(self, playerid, attr, enable)
    if "number" ~= type(playerid) then
      return ErrorCode.FAILED
    end
    if "number" ~= type(attr) then
      return ErrorCode.FAILED
    end
    if "boolean" ~= type(enable) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "AttrState"
    tdata[2] = attr
    tdata[3] = enable and 1 or 0
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_CAMERA, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SetCameraRotMode = function(self, playerid, attr)
    if "number" ~= type(playerid) then
      return ErrorCode.FAILED
    end
    if "number" ~= type(attr) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "RotMode"
    tdata[2] = attr
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_CAMERA, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SetCameraMountObj = function(self, playerid, objid)
    if "number" ~= type(playerid) then
      return ErrorCode.FAILED
    end
    if "number" ~= type(objid) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "MountObj"
    tdata[2] = objid
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_CAMERA, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SetCameraMountPos = function(self, playerid, pos)
    if "number" ~= type(playerid) then
      return ErrorCode.FAILED
    end
    if "table" ~= type(pos) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "MountPos"
    tdata[2] = pos
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_CAMERA, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  ResetCameraAttr = function(self, playerid)
    if "number" ~= type(playerid) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "ResetCamera"
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_CAMERA, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  openDevGoodsSkinBuyDialog = function(self, playerid, skin, desc)
    if type(playerid) ~= "number" or playerid == 0 then
      return ErrorCode.FAILED
    end
    if type(skin) ~= "string" or skin == "" then
      return ErrorCode.FAILED
    end
    local tdata = {
      skin = skin,
      desc = desc,
      itype = 1
    }
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_DEVSKIN, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  openDevGoodsSkinDetail = function(self, playerid, skin, eventstr)
    if type(playerid) ~= "number" or playerid == 0 then
      return ErrorCode.FAILED
    end
    if type(skin) ~= "string" or skin == "" then
      return ErrorCode.FAILED
    end
    local msg = ""
    if eventstr and TriggerEventToFactor then
      msg = TriggerEventToFactor(eventstr)
    end
    local bOpen = false
    if msg == "1120004" or msg == "1120001" or msg == "1120006" or msg == "1120007" then
      bOpen = true
    end
    if not bOpen and not isAbroadEvn() then
      return ErrorCode.FAILED
    end
    local tdata = {
      skin = skin,
      msg = msg,
      itype = 2
    }
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_DEVSKIN, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  openDevGoodsSkin = function(self, playerid, eventstr)
    if type(playerid) ~= "number" or playerid == 0 then
      return ErrorCode.FAILED
    end
    local msg = ""
    if eventstr and TriggerEventToFactor then
      msg = TriggerEventToFactor(eventstr)
    end
    local bOpen = false
    if msg == "1120004" or msg == "1120001" or msg == "1120006" or msg == "1120007" then
      bOpen = true
    end
    if not bOpen then
      return ErrorCode.FAILED
    end
    local tdata = {itype = 3}
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_DEVSKIN, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  OpenInviteBulletBox = function(self, playerid)
    playerid = tonumber(playerid) or 0
    if "number" ~= type(playerid) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    table.insert(tdata, "OpenInviteBulletBox")
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_OP_GAMEMSG, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  GetLanguageAndRegion = function(self, objid)
    if not objid then
      return ErrorCode.FAILED
    end
    local ret, player = self:getPlayerByUin(objid)
    if player then
      if player.hasUIControl and player:hasUIControl() then
        local lang = get_game_lang_code and get_game_lang_code() or "cn"
        local area = get_game_country and get_game_country() or "CN"
        return ErrorCode.OK, lang, area
      end
      local briefInfo = ClientCurGame.findPlayerInfoByUin and ClientCurGame:findPlayerInfoByUin(objid) or nil
      if briefInfo then
        local lang = briefInfo.lang or "0"
        local area = briefInfo.country or "CN"
        return ErrorCode.OK, lang, area
      end
    end
    return ErrorCode.FAILED
  end,
  GetFirstInviter = function(self, callback, playerid)
    if type(playerid) ~= "number" or playerid <= 0 or type(callback) ~= "function" then
      return ErrorCode.FAILED
    end
    if GetInst("InviteFriendListInterface") then
      local mapid = WorldMgr and WorldMgr:getFromWorldID() or nil
      local uin = AccountManager:getUin()
      
      local function reqcallback(ret)
        if callback then
          if ret.code == 0 then
            return callback({
              ErrorCode.OK,
              ret.data
            })
          else
            return callback({
              ErrorCode.FAILED,
              ret.code
            })
          end
        end
      end
      
      GetInst("InviteFriendListInterface"):GetInvitePlayer(uin, mapid, playerid, reqcallback)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  GetInviteGroupS = function(self, playerid)
    return ErrorCode.OK, {}
  end,
  GetNewInviteGroup = function(self, callback, playerid, pageix, pagesize, retype)
    if type(playerid) ~= "number" or playerid <= 0 or type(callback) ~= "function" then
      return ErrorCode.FAILED
    end
    if GetInst("InviteFriendListInterface") then
      local mapid = WorldMgr and WorldMgr:getFromWorldID() or nil
      local uin = AccountManager:getUin()
      
      local function reqcallback(ret)
        if callback then
          if ret.code == 0 then
            return callback({
              ErrorCode.OK,
              ret.data
            })
          else
            return callback({
              ErrorCode.FAILED,
              ret.code
            })
          end
        end
      end
      
      if pageix <= 0 then
        pageix = 0
      end
      local offset = pageix * 200
      if retype ~= 0 and retype ~= 1 then
        retype = 1
      end
      GetInst("InviteFriendListInterface"):GetInvitedPlayerList(uin, mapid, playerid, offset, retype, pagesize, reqcallback)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  OpenMapInteractionView = function(self, playerid, code)
    playerid = tonumber(playerid) or 0
    if "number" ~= type(playerid) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    if code == PlayerRelations.CollectMaps then
      table.insert(tdata, "OpenCollectionView")
    elseif code == PlayerRelations.EvaluateMaps then
      table.insert(tdata, "OpenAppraiseView")
    elseif code == PlayerRelations.FollowTheAuthor then
      table.insert(tdata, "OpenFollowAuthorView")
    end
    if next(tdata) then
      local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_OP_GAMEMSG, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  GetPlayerRelations = function(self, playerid, code)
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
