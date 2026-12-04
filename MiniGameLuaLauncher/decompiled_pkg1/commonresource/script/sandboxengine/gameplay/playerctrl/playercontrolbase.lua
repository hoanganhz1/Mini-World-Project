PlayerControlLuaBase = ClassNative("PlayerControlLuaBase", function()
  return PlayerControlLua:new()
end)
local __private = {}

function PlayerControlLuaBase:ctor()
  __private.autoBindCallBack(self)
end

function PlayerControlLuaBase:initCallBack(pContent)
  local param = pContent:GetParamData()
  if param.nickname == "auto__$NULL$__" then
    param.nickname = nil
  end
  if param.customjson == "auto__$NULL$__" then
    param.customjson = nil
  end
  local ret = self:initBase(param.uin, param.nickname, param.playerindex, param.customjson)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:enterWorldCallBack(pContent)
  local param = pContent:GetParamData()
  self:enterWorldBase(param)
end

function PlayerControlLuaBase:leaveWorldCallBack(pContent)
  local param = pContent:GetParamData()
  self:leaveWorldBase(param)
end

function PlayerControlLuaBase:tickCallBack(pContent)
  self:tickBase()
end

function PlayerControlLuaBase:updateCallBack(pContent)
  local param = pContent:GetParamData()
  self:updateBase(param)
end

function PlayerControlLuaBase:onDieCallBack(pContent)
  self:onDieBase()
end

function PlayerControlLuaBase:onBuffChangeCallBack(pContent)
  local param = pContent:GetParamData()
  self:onBuffChangeBase(param.chgtype, param.buffid, param.bufflv, param.buffticks, param.buffInstanceId)
end

function PlayerControlLuaBase:onSetCurShortcutCallBack(pContent)
  local param = pContent:GetParamData()
  self:onSetCurShortcutBase(param)
end

function PlayerControlLuaBase:addAchievementCallBack(pContent)
  local param = pContent:GetParamData()
  self:addAchievementBase(param.flags, param.achievetype, param.target_id, param.num)
end

function PlayerControlLuaBase:addOWScoreCallBack(pContent)
  local param = pContent:GetParamData()
  self:addOWScoreBase(param)
end

function PlayerControlLuaBase:interactActorCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:interactActorBase(param.target, param.interactType, param.interactplot)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:interactBlockCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:interactBlockBase(param.targetblock, param.targetface, param.colpoint)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:attackRangedFreeCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:attackRangedFreeBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:useItemCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:useItemBase(param.itemid, param.status, param.onshift, param.useTick)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:usePackingFCMItemCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:usePackingFCMItemBase(param.itemid, param.usepos)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:useSpecialItemCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:useSpecialItemBase(param.grid_index, param.itemId, param.num)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:starConvertCallBack(pContent)
  local param = pContent:GetParamData()
  self:starConvertBase(param)
end

function PlayerControlLuaBase:changePlayerModelCallBack(pContent)
  local param = pContent:GetParamData()
  if param.customskins == "auto__$NULL$__" then
    param.customskins = nil
  end
  if param.custommodel == "auto__$NULL$__" then
    param.custommodel = nil
  end
  self:changePlayerModelBase(param.playerindex, param.mutatemob, param.customskins, param.custommodel, param.itemid, param.blockid, param.force)
end

function PlayerControlLuaBase:checkNewbieWorldProgressCallBack(pContent)
  local param = pContent:GetParamData()
  if param.name == "auto__$NULL$__" then
    param.name = nil
  end
  self:checkNewbieWorldProgressBase(param.curprogress, param.name)
end

function PlayerControlLuaBase:checkNewbieWorldProgress2CallBack(pContent)
  local param = pContent:GetParamData()
  self:checkNewbieWorldProgressBase(param.curLv, param.curStep)
end

function PlayerControlLuaBase:checkNewbieWorldTaskCallBack(pContent)
  local param = pContent:GetParamData()
  self:checkNewbieWorldTaskBase(param)
end

function PlayerControlLuaBase:hasUIControlCallBack(pContent)
  local ret = self:hasUIControlBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:tryMountActorCallBack(pContent)
  local param = pContent:GetParamData()
  self:tryMountActorBase(param.actor, param.shapeshiftid)
end

function PlayerControlLuaBase:shapeShiftCallBack(pContent)
  self:shapeShiftBase()
end

function PlayerControlLuaBase:tryWakeupCallBack(pContent)
  self:tryWakeupBase()
end

function PlayerControlLuaBase:tryStandupCallBack(pContent)
  self:tryStandupBase()
end

function PlayerControlLuaBase:castShadowCallBack(pContent)
  local ret = self:castShadowBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:switchCurrentItemCallBack(pContent)
  self:switchCurrentItemBase()
end

function PlayerControlLuaBase:completeTaskCallBack(pContent)
  local param = pContent:GetParamData()
  self:completeTaskBase(param)
end

function PlayerControlLuaBase:onInputEventCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:onInputEventBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Number("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:doSpecialSkillCallBack(pContent)
  local ret = self:doSpecialSkillBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:tryShapeShiftCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:tryShapeShiftBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:trySleepCallBack(pContent)
  self:trySleepBase()
end

function PlayerControlLuaBase:setCurShortcutCallBack(pContent)
  local param = pContent:GetParamData()
  self:setCurShortcutBase(param)
end

function PlayerControlLuaBase:reviveCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:reviveBase(param.reviveType, param.x, param.y, param.z)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:doExchangeItemsCallBack(pContent)
  local param = pContent:GetParamData()
  self:doExchangeItemsBase(param.useitemid, param.usenum, param.gainitemid, param.gainnum, param.type)
end

function PlayerControlLuaBase:closePlotDialogueCallBack(pContent)
  self:closePlotDialogueBase()
end

function PlayerControlLuaBase:lootItemCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:lootItemBase(param.fromIndex, param.num)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Number("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:swapItemCallBack(pContent)
  local param = pContent:GetParamData()
  self:swapItemBase(param.fromIndex, param.toIndex)
end

function PlayerControlLuaBase:mergeItemCallBack(pContent)
  local param = pContent:GetParamData()
  self:mergeItemBase(param.fromIndex, param.toIndex)
end

function PlayerControlLuaBase:discardItemCallBack(pContent)
  local param = pContent:GetParamData()
  self:discardItemBase(param.index, param.num)
end

function PlayerControlLuaBase:sortPackCallBack(pContent)
  local param = pContent:GetParamData()
  self:sortPackBase(param)
end

function PlayerControlLuaBase:sortStorageBoxCallBack(pContent)
  self:sortStorageBoxBase()
end

function PlayerControlLuaBase:craftItemCallBack(pContent)
  local param = pContent:GetParamData()
  self:craftItemBase(param.craftid, param.num)
end

function PlayerControlLuaBase:enchantRandomCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:enchantRandomBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Number("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:repairCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:repairBase(param.tgtGridIdx, param.materialId, param.useNum)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Number("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:setItemCallBack(pContent)
  local param = pContent:GetParamData()
  if param.sid_str == "auto__$NULL$__" then
    param.sid_str = nil
  end
  self:setItemBase(param.itemid, param.toIndex, param.num, param.sid_str)
end

function PlayerControlLuaBase:setItemWithoutLimitCallBack(pContent)
  local param = pContent:GetParamData()
  if param.userdata_str == "auto__$NULL$__" then
    param.userdata_str = nil
  end
  if param.sid_str == "auto__$NULL$__" then
    param.sid_str = nil
  end
  self:setItemWithoutLimitBase(param.itemid, param.toIndex, param.num, param.userdata_str, param.sid_str)
end

function PlayerControlLuaBase:moveItemCallBack(pContent)
  local param = pContent:GetParamData()
  self:moveItemBase(param.fromindex, param.toindex, param.num)
end

function PlayerControlLuaBase:doReloadCallBack(pContent)
  local param = pContent:GetParamData()
  self:doReloadBase(param.bulletid, param.num)
end

function PlayerControlLuaBase:takeAccountItemsToHostCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:takeAccountItemsToHostBase(param.itemid, param.num)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:playActCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:playActBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:playSkinActCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:playSkinActBase(param.act, param.inviteUin, param.acceptUin)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:switchSkinActViewCallBack(pContent)
  self:switchSkinActViewBase()
end

function PlayerControlLuaBase:doGunFireCallBack(pContent)
  local param = pContent:GetParamData()
  self:doGunFireBase(param)
end

function PlayerControlLuaBase:fallCallBack(pContent)
  local param = pContent:GetParamData()
  self:fallBase(param)
end

function PlayerControlLuaBase:setFlyingCallBack(pContent)
  local param = pContent:GetParamData()
  self:setFlyingBase(param)
end

function PlayerControlLuaBase:setJumpingCallBack(pContent)
  local param = pContent:GetParamData()
  self:setJumpingBase(param)
end

function PlayerControlLuaBase:setSneakingCallBack(pContent)
  local param = pContent:GetParamData()
  self:setSneakingBase(param)
end

function PlayerControlLuaBase:setMoveForwardCallBack(pContent)
  local param = pContent:GetParamData()
  self:setMoveForwardBase(param)
end

function PlayerControlLuaBase:setMoveStrafingCallBack(pContent)
  local param = pContent:GetParamData()
  self:setMoveStrafingBase(param)
end

function PlayerControlLuaBase:mountActorCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:mountActorBase(param.actor, param.isforce, param.seatIndex)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:tryCarryActorCallBack(pContent)
  local param = pContent:GetParamData()
  self:tryCarryActorBase(param.actor, param.pos)
end

function PlayerControlLuaBase:carryActorCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:carryActorBase(param.actor, param.pos)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Bool("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:getLangCallBack(pContent)
  local ret = self:getLangBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Number("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:getApiidCallBack(pContent)
  local ret = self:getApiidBase()
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Number("auto_return", ret)
  return auto_result
end

function PlayerControlLuaBase:setApiidCallBack(pContent)
  local param = pContent:GetParamData()
  self:setApiidBase(param)
end

function PlayerControlLuaBase:setLangCallBack(pContent)
  local param = pContent:GetParamData()
  self:setLangBase(param)
end

function PlayerControlLuaBase:setRefreshTypeCallBack(pContent)
  local param = pContent:GetParamData()
  self:setRefreshTypeBase(param)
end

function PlayerControlLuaBase:postInfoTipsCallBack(pContent)
  local param = pContent:GetParamData()
  self:postInfoTipsBase(param)
end

function __private:autoBindCallBack()
  local schedulerName = {
    "init",
    "enterWorld",
    "leaveWorld",
    "tick",
    "update",
    "onDie",
    "onBuffChange",
    "onSetCurShortcut",
    "addAchievement",
    "addOWScore",
    "interactActor",
    "interactBlock",
    "attackRangedFree",
    "useItem",
    "usePackingFCMItem",
    "useSpecialItem",
    "starConvert",
    "changePlayerModel",
    "checkNewbieWorldProgress",
    "checkNewbieWorldProgress2",
    "checkNewbieWorldTask",
    "hasUIControl",
    "tryMountActor",
    "shapeShift",
    "tryWakeup",
    "tryStandup",
    "castShadow",
    "switchCurrentItem",
    "completeTask",
    "onInputEvent",
    "doSpecialSkill",
    "tryShapeShift",
    "trySleep",
    "setCurShortcut",
    "revive",
    "doExchangeItems",
    "closePlotDialogue",
    "lootItem",
    "swapItem",
    "mergeItem",
    "discardItem",
    "sortPack",
    "sortStorageBox",
    "craftItem",
    "enchantRandom",
    "repair",
    "setItem",
    "setItemWithoutLimit",
    "moveItem",
    "doReload",
    "takeAccountItemsToHost",
    "playAct",
    "playSkinAct",
    "switchSkinActView",
    "doGunFire",
    "fall",
    "setFlying",
    "setJumping",
    "setSneaking",
    "setMoveForward",
    "setMoveStrafing",
    "mountActor",
    "tryCarryActor",
    "carryActor",
    "getLang",
    "getApiid",
    "setApiid",
    "setLang",
    "setRefreshType",
    "postInfoTips"
  }
  for k, v in pairs(schedulerName) do
    local __callfuncName = v .. "CallBack"
    if self[__callfuncName] and type(self[__callfuncName]) == "function" then
      SandboxLua.eventDispatcher:CreateEvent(self, v)
      SandboxLua.eventDispatcher:SubscribeEvent(self, v, self, function(pContent)
        return self[__callfuncName](self, pContent)
      end)
    else
      error("PlayerControlLua not find callback function" .. v)
    end
  end
end
