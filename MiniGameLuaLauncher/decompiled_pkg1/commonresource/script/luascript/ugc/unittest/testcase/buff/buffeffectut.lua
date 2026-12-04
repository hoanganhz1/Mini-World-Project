local BuffEffectUt = ClassEx("BuffEffectUt", ClassList.TestCaseBase)
local PLAYERATTR = PLAYERATTR
local STATUS_EFFECT_TYPE = {
  STATUS_EFFECT_DIGGINGSPEED = 1002,
  STATUS_EFFECT_JUMP = 1004,
  STATUS_EFFECT_HUNGERLOSS = 1011,
  STATUS_EFFECT_VIEWBRIGHTNESS = 1009,
  STATUS_EFFECT_REPELSTRENGTHEN = 1013,
  STATUS_EFFECT_REPELRESIST = 1014,
  STATUS_EFFECT_ABSORBDAMAGE = 1022,
  STATUS_EFFECT_STRIKEFLY = 1024,
  STATUS_EFFECT_MODELVOLUME = 1015,
  STATUS_EFFECT_MODELCHANGE = 1016,
  STATUS_EFFECT_MOVEREVERSE = 1017,
  STATUS_EFFECT_INVULNERABLE = 1018,
  STATUS_EFFECT_BUBBLE = 1019,
  STATUS_EFFECT_CANNOTMOVE = 1020,
  STATUS_EFFECT_CLIMBWALL = 1028,
  STATUS_EFFECT_FORBIDRUN = 1040
}
local ENUM_BUFF = {
  WALK_SPEED = 1,
  DIG_SPEED = 2,
  RECOVER = 3,
  RUN_SPEED = 4,
  SWIM_SPEED = 5,
  JUMP_POWER = 6,
  CRAZY_DIG = 7,
  SLOW_BUFF = 8,
  SLOW_DIG = 9,
  ABSORB_DAMAGE = 10,
  CRITICAL_HIT = 11,
  REPEL = 12,
  REPEL_RESIST = 13,
  LUCKY_DIG = 14,
  VIEW_BRIGHT_BUFF = 16,
  ATTACK_STRONG = 17,
  SHOOT_STRONG = 18,
  EXPLODE_STRONG = 19,
  MONSTER_HUNTER = 23,
  HUMAN_HUNTER = 25,
  MELEE_DEFENSE = 26,
  RANGE_DEFENSE = 27,
  EXPLODE_DEFENSE = 28,
  FIRE_DEFENSE = 29,
  FIRE_BUFF = 33,
  POISONING = 34,
  FOOD_POSIONING = 36,
  BREATHE = 37,
  DIZZY = 38,
  ENLARGE = 40,
  SHRINK = 41,
  BUBBLE = 42,
  BEEVENOM = 44,
  FROZEN = 45,
  IMPRISON = 46,
  IGNITE = 47,
  QUICK_RECOVER = 50,
  EXTREMELY_HOT = 73,
  LESS_OXYGEN = 74,
  FREEZING = 75,
  DIARRHEA = 76,
  EXP_SPEED = 79,
  RECOVER_SPEED = 80,
  ENERGETIC = 81,
  MAX_HP_UP = 85,
  BALALA = 98,
  BURN = 200,
  CHAOS = 201,
  MELEE_INVULNERABLE = 206,
  REMOTE_INVULNERABLE = 207,
  EXPLODE_INVULNERABLE = 208,
  SWIMMY_BUFF = 230,
  INVULNERABLE_BUFF = 999,
  SPEED_REDUCE = 1000,
  VIRUS_INFECTION = 1002,
  BECOME_CHIKEN = 1003,
  BECOME_COW = 1004,
  BECOME_SHEEP = 1005,
  BECOME_DEMON = 1006,
  BECOME_PIG = 1007,
  BECOME_DUMPLING = 1008
}
local BuffAttrType = {
  BUFFATTRT_DIG_SPEED = 2001,
  BUFFATTRT_JUMP_SPEED = 2002,
  BUFFATTRT_CONTINUE_CHG_HUNGER = 2003,
  BUFFATTRT_CONTINUE_CHG_HP = 2004,
  BUFFATTRT_CONTINUE_REDUCE_HP = 2020,
  BUFFATTRT_VIEW_BRIGHT = 2005,
  BUFFATTRT_HUNGER_SPEED = 2006,
  BUFFATTRT_KNOCK = 2007,
  BUFFATTRT_KNOCK_RESIST = 2008,
  BUFFATTRT_DAMAGE_ABSORB = 2009,
  BUFFATTRT_ATTACK_FLY = 2010,
  BUFFATTRT_ATTACK_ADD = 2011,
  BUFFATTRT_DAMAGE_ADD = 2012,
  BUFFATTRT_MODEL_CHANGE = 2014,
  BUFFATTRT_INVULNERABLE = 2016,
  BUFFATTRT_BUBBLE = 2017,
  BUFFATTRT_FORBID_EAT = 2021,
  BUFFATTRT_STATE__BRGIN_DROP = 2022,
  BUFFATTRT_TIME_DROP = 2023,
  BUFFATTRT_FORBID_RUN = 2024,
  BUFFATTRT_EXP_GAIN_SPEED = 2025,
  BUFFATTRT_HP_RECOVER_SPEED = 2026,
  BUFFATTRT_CONTINUE_CHG_STRENGTH = 2027,
  BUFFATTRT_STATE_END_DROP = 2028,
  BUFFATTRT_RELEASE_TIRED = 2029,
  BUFFATTRT_MODEL_CHANGE_ROLESKIN = 2030,
  BUFFATTRT_WALK_SPEED = 1001,
  BUFFATTRT_RUN_SPEED = 1002,
  BUFFATTRT_SWIM_SPEED = 1003,
  BUFFATTRT_SNEAK_SPEED = 1004,
  BUFFATTRT_ALL_SPEED = 1005,
  BUFFATTRT_HP_MAX = 1006,
  BUFFATTRT_HUNGER_MAX = 1007,
  BUFFATTRT_MELEE_DAMAGE = 1008,
  BUFFATTRT_REMOTE_DAMAGE = 1009,
  BUFFATTRT_EXPLODE_DAMAGE = 1010,
  BUFFATTRT_FIRE_DAMAGE = 1011,
  BUFFATTRT_POISON_DAMAGE = 1012,
  BUFFATTRT_CONFUSION_DAMAGE = 1013,
  BUFFATTRT_MONSTER_DAMAGE = 1014,
  BUFFATTRT_ACTOR_DAMAGE = 1015,
  BUFFATTRT_PLAYER_DAMAGE = 1016,
  BUFFATTRT_SAVAGE_DAMAGE = 1017,
  BUFFATTRT_ALL_DAMAGE = 1018,
  BUFFATTRT_MELEE_HURT = 1019,
  BUFFATTRT_REMOTE_HURT = 1020,
  BUFFATTRT_EXPLODE_HURT = 1021,
  BUFFATTRT_FIRE_HURT = 1022,
  BUFFATTRT_POISON_HURT = 1023,
  BUFFATTRT_CONFUSION_HURT = 1024,
  BUFFATTRT_MONSTER_HURT = 1025,
  BUFFATTRT_ACTOR_HURT = 1026,
  BUFFATTRT_PLAYER_HURT = 1027,
  BUFFATTRT_SAVAGE_HURT = 1028,
  BUFFATTRT_FALL_HURT = 1029,
  BUFFATTRT_ALL_HURT = 1030,
  BUFFATTRT_MELEE_DEF = 1031,
  BUFFATTRT_REMOTE_DEF = 1032,
  BUFFATTRT_EXPLODE_DEF = 1033,
  BUFFATTRT_FIRE_DEF = 1034,
  BUFFATTRT_POISON_DEF = 1035,
  BUFFATTRT_CONFUSION_DEF = 1036,
  BUFFATTRT_ALL_DEF = 1037,
  BUFFATTRT_GOODLUCK_DIG = 1038,
  BUFFATTRT_GOODLUCK_HUNTING = 1039,
  BUFFATTRT_BODY_ALL = 1040,
  BUFFATTRT_BODY_HEAD = 1041,
  BUFFATTRT_ENV_INWATER = 1042,
  BUFFATTRT_ENV_SPACE = 1043,
  BUFFATTRT_MELEE_ATK = 1044,
  BUFFATTRT_REMOTE_ATK = 1045,
  BUFFATTRT_EXPLODE_ATK = 1046,
  BUFFATTRT_FIRE_ATK = 1047,
  BUFFATTRT_POISON_ATK = 1048,
  BUFFATTRT_CONFUSION_ATK = 1049,
  BUFFATTRT_ALL_ATK = 1050,
  BUFFATTRT_FIXED_HURT = 1051,
  BUFFATTRT_STRENGTH = 1052,
  BUFFATTRT_OVERFLOW_STRENGTH = 1053,
  BUFFATTRT_ALL_SPEND_STRENGTH = 1054,
  BUFFATTRT_RUN_SPEND_STRENGTH = 1055,
  BUFFATTRT_SWIM_SPEND_STRENGTH = 1056,
  BUFFATTRT_RUN_JUMP_SPEND_STRENGTH = 1057,
  BUFFATTRT_DIG_BLOCK_SPEND_STRENGTH = 1058,
  BUFFATTRT_FOCO_ENERGIA_TOOL_SPEND_STRENGTH = 1059,
  BUFFATTRT_JUMP_SECOND_SPEND_STRENGTH = 1064,
  BUFFATTRT_ALL_RECOVER_STRENGTH = 1060,
  BUFFATTRT_STOP_RECOVER = 1061,
  BUFFATTRT_WALK_RECOVER_STRENGTH = 1062,
  BUFFATTRT_SNEAK_RECOVER_STRENGTH = 1063
}
local BASE_CUSTOM_START = 50000001
local CUSTOM_BUFF = {
  LUCKY_DIG = BASE_CUSTOM_START + 1,
  ABSORB_DAMAGE = BASE_CUSTOM_START + 2,
  HUNGER_OVER_TIME = BASE_CUSTOM_START + 3,
  STRIKE_FLY = BASE_CUSTOM_START + 4,
  ATTACK_WITH_STATUS = BASE_CUSTOM_START + 5,
  CHANGE_DEFENSE = BASE_CUSTOM_START + 6,
  REFLECT = BASE_CUSTOM_START + 7,
  CLIMB_WALL = BASE_CUSTOM_START + 8,
  STRENGTH_OVER_TIME = BASE_CUSTOM_START + 9,
  REMOVE_FATIGUE = BASE_CUSTOM_START + 10,
  DROP_OVER_TIME = BASE_CUSTOM_START + 11,
  NO_RUNNING = BASE_CUSTOM_START + 12,
  CHANGE_ATTACK = BASE_CUSTOM_START + 13
}

function BuffEffectUt:AddBuff(id, lv)
  local buffCfg = {id = id, lvl = lv}
  GameVM.Trigger.Buff:addBuff(self.playerid, buffCfg, true)
end

function BuffEffectUt:RemoveBuff(id, lv)
  local buffCfg = {id = id, lvl = lv}
  GameVM.Trigger.Buff:removeBuff(self.playerid, buffCfg)
end

function BuffEffectUt:AddHp()
  local oldHP = 1
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HUNGER, math.floor(self.maxHunger / 2))
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HP, oldHP)
  self:AddBuff(ENUM_BUFF.RECOVER, 1)
  threadpool:wait(10)
  local newHp = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.CUR_HP)
  if oldHP < newHp then
    self:Log("AddHp true")
  else
    self:Log("AddHp false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.RECOVER, 1)
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HUNGER, self.maxHunger)
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HP, self.maxHp)
end

function BuffEffectUt:MoveSpeedFast()
  local baseSpeed = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.RUN_SPEED)
  local oldSpeed = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_WALK_SPEED, baseSpeed)
  self:AddBuff(ENUM_BUFF.RUN_SPEED, 1)
  local newSpeed = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_WALK_SPEED, baseSpeed)
  if oldSpeed < newSpeed then
    self:Log("MoveSpeedFast true")
  else
    self:Log("MoveSpeedFast false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.RUN_SPEED, 1)
end

function BuffEffectUt:JumpSpeed()
  local baseJumpPower = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.JUMP_POWER)
  local oldJumpPower = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_JUMP_SPEED, baseJumpPower)
  self:AddBuff(ENUM_BUFF.JUMP_POWER, 1)
  local newJumpPower = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_JUMP_SPEED, baseJumpPower)
  if oldJumpPower < newJumpPower then
    self:Log("JumpSpeed true")
  else
    self:Log("JumpSpeed false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.JUMP_POWER, 1)
end

function BuffEffectUt:MoveSpeedSlow()
  local baseSpeed = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.WALK_SPEED)
  local oldSpeed = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_WALK_SPEED, baseSpeed)
  self:AddBuff(ENUM_BUFF.SLOW_BUFF, 1)
  local newSpeed = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_WALK_SPEED, baseSpeed)
  local a = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_ALL_SPEED, baseSpeed)
  if oldSpeed > newSpeed then
    self:Log("MoveSpeedFast true")
  else
    self:Log("MoveSpeedFast false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.SLOW_BUFF, 1)
end

function BuffEffectUt:Repel()
  local baseRepel = 1
  local oldRepel = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_KNOCK, baseRepel)
  self:AddBuff(ENUM_BUFF.REPEL, 3)
  local newRepel = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_KNOCK, baseRepel)
  if oldRepel < newRepel then
    self:Log("Repel true")
  else
    self:Log("Repel false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.REPEL, 1)
end

function BuffEffectUt:RepelResist()
  local baseRepelResist = 1
  local oldRepelResist = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_KNOCK_RESIST, baseRepelResist)
  self:AddBuff(ENUM_BUFF.REPEL_RESIST, 1)
  local newRepelResist = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_KNOCK_RESIST, baseRepelResist)
  if oldRepelResist < newRepelResist then
    self:Log("RepelResist true")
  else
    self:Log("RepelResist false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.REPEL_RESIST, 1)
end

function BuffEffectUt:NightVision()
  local baseNightVision = GameVM.Creature:getModAttrib(self.playerid, MODATTRIB_TYPE.MODATTR_VIEW_BRIGHT)
  local oldNightVision = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_VIEW_BRIGHT, baseNightVision)
  self:AddBuff(ENUM_BUFF.VIEW_BRIGHT_BUFF, 1)
  local newNightVision = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_VIEW_BRIGHT, baseNightVision)
  if oldNightVision < newNightVision then
    self:Log("NightVision true")
  else
    self:Log("NightVision false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.VIEW_BRIGHT_BUFF, 1)
end

function BuffEffectUt:AttackStrong()
  local baseAttack = 1
  local oldAttack = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_MELEE_DAMAGE, baseAttack)
  self:AddBuff(ENUM_BUFF.ATTACK_STRONG, 1)
  local newAttack = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_MELEE_DAMAGE, baseAttack)
  if oldAttack < newAttack then
    self:Log("AttackStrong true")
  else
    self:Log("AttackStrong false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.ATTACK_STRONG, 1)
end

function BuffEffectUt:AttackShot()
  local baseShoot = 1
  local oldShoot = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_REMOTE_DAMAGE, baseShoot)
  self:AddBuff(ENUM_BUFF.SHOOT_STRONG, 1)
  local newShoot = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_REMOTE_DAMAGE, baseShoot)
  if oldShoot < newShoot then
    self:Log("AttackShot true")
  else
    self:Log("AttackShot false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.SHOOT_STRONG, 1)
end

function BuffEffectUt:AttackExplode()
  local baseExplode = 1
  local oldExplode = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_EXPLODE_DAMAGE, baseExplode)
  self:AddBuff(ENUM_BUFF.EXPLODE_STRONG, 1)
  local newExplode = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_EXPLODE_DAMAGE, baseExplode)
  if oldExplode < newExplode then
    self:Log("AttackExplode true")
  else
    self:Log("AttackExplode false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.EXPLODE_STRONG, 1)
end

function BuffEffectUt:MonsterHunter()
  local baseAttackMonster = 1
  local oldAttackMonster = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_MONSTER_DAMAGE, baseAttackMonster)
  self:AddBuff(ENUM_BUFF.MONSTER_HUNTER, 1)
  local newAttackMonster = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_MONSTER_DAMAGE, baseAttackMonster)
  if oldAttackMonster < newAttackMonster then
    self:Log("MonsterHunter true")
  else
    self:Log("MonsterHunter false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.MONSTER_HUNTER, 1)
end

function BuffEffectUt:HumanHunter()
  local baseAttackPlayer = 1
  local oldAttackPlayer = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_PLAYER_DAMAGE, baseAttackPlayer)
  self:AddBuff(ENUM_BUFF.HUMAN_HUNTER, 1)
  local newAttackPlayer = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_PLAYER_DAMAGE, baseAttackPlayer)
  if oldAttackPlayer < newAttackPlayer then
    self:Log("HumanHunter true")
  else
    self:Log("HumanHunter false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.HUMAN_HUNTER, 1)
end

function BuffEffectUt:MeleeDefense()
  local baseMeleeHurt = 1
  local oldMeleeHurt = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_MELEE_HURT, baseMeleeHurt)
  self:AddBuff(ENUM_BUFF.MELEE_DEFENSE, 1)
  local newMeleeHurt = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_MELEE_HURT, baseMeleeHurt)
  if oldMeleeHurt > newMeleeHurt then
    self:Log("MeleeDefense true")
  else
    self:Log("MeleeDefense false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.MELEE_DEFENSE, 1)
end

function BuffEffectUt:LongrangeDefense()
  local baseRemoteHurt = 1
  local oldRemoteHurt = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_REMOTE_HURT, baseRemoteHurt)
  self:AddBuff(ENUM_BUFF.RANGE_DEFENSE, 1)
  local newRemoteHurt = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_REMOTE_HURT, baseRemoteHurt)
  if oldRemoteHurt > newRemoteHurt then
    self:Log("LongrangeDefense true")
  else
    self:Log("LongrangeDefense false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.RANGE_DEFENSE, 1)
end

function BuffEffectUt:ExplodeDefense()
  local baseExplodeHurt = 1
  local oldExplodeHurt = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_EXPLODE_HURT, baseExplodeHurt)
  self:AddBuff(ENUM_BUFF.EXPLODE_DEFENSE, 1)
  local newExplodeHurt = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_EXPLODE_HURT, baseExplodeHurt)
  if oldExplodeHurt > newExplodeHurt then
    self:Log("ExplodeDefense true")
  else
    self:Log("ExplodeDefense false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.EXPLODE_DEFENSE, 1)
end

function BuffEffectUt:BurningDefense()
  local baseBurningHurt = 1
  local oldBurningHurt = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_FIRE_HURT, baseBurningHurt)
  self:AddBuff(ENUM_BUFF.FIRE_DEFENSE, 1)
  local newBurningHurt = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_FIRE_HURT, baseBurningHurt)
  if oldBurningHurt > newBurningHurt then
    self:Log("BurningDefense true")
  else
    self:Log("BurningDefense false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.FIRE_DEFENSE, 1)
end

function BuffEffectUt:OnFire()
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HP, self.maxHp)
  local oldHP = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.CUR_HP)
  self:AddBuff(ENUM_BUFF.FIRE_BUFF, 1)
  threadpool:wait(2)
  local newHp = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.CUR_HP)
  if oldHP > newHp then
    self:Log("OnFire true")
  else
    self:Log("OnFire false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.FIRE_BUFF, 1)
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HP, self.maxHp)
end

function BuffEffectUt:Poisoning()
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HP, self.maxHp)
  local oldHP = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.CUR_HP)
  self:AddBuff(ENUM_BUFF.POISONING, 1)
  threadpool:wait(2)
  local newHp = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.CUR_HP)
  if oldHP > newHp then
    self:Log("Poisoning true")
  else
    self:Log("Poisoning false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.POISONING, 1)
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HP, self.maxHp)
end

function BuffEffectUt:FoodPoisoning()
  local baseHungerSpeed = 1
  local oldHungerSpeed = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_HUNGER_SPEED, baseHungerSpeed)
  self:AddBuff(ENUM_BUFF.FOOD_POSIONING, 1)
  local newHungerSpeed = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_HUNGER_SPEED, baseHungerSpeed)
  if oldHungerSpeed < newHungerSpeed then
    self:Log("FoodPoisoning true")
  else
    self:Log("FoodPoisoning false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.FOOD_POSIONING, 1)
end

function BuffEffectUt:Breathe()
  local baseRecoverOxygen = 1
  local oldRecoverOxygen = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_ENV_INWATER, baseRecoverOxygen)
  self:AddBuff(ENUM_BUFF.BREATHE, 1)
  local newRecoverOxygen = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_ENV_INWATER, baseRecoverOxygen)
  if oldRecoverOxygen < newRecoverOxygen then
    self:Log("Breathe true")
  else
    self:Log("Breathe false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.BREATHE, 1)
end

function BuffEffectUt:Dizzy()
  self:AddBuff(ENUM_BUFF.DIZZY, 1)
  local ret = self.unitTestManager:hasStatusEffect(self.playerid, STATUS_EFFECT_TYPE.STATUS_EFFECT_MOVEREVERSE)
  if ret then
    self:Log("Dizzy true")
  else
    self:Log("Dizzy false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.DIZZY, 1)
end

function BuffEffectUt:Enlarge()
  local oldModelScale = self.unitTestManager:getCustomScale(self.playerid)
  self:AddBuff(ENUM_BUFF.ENLARGE, 1)
  local newModelScale = self.unitTestManager:getCustomScale(self.playerid)
  if oldModelScale < newModelScale then
    self:Log("Enlarge true")
  else
    self:Log("Enlarge false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.ENLARGE, 1)
end

function BuffEffectUt:Shrink()
  local oldModelScale = self.unitTestManager:getCustomScale(self.playerid)
  self:AddBuff(ENUM_BUFF.SHRINK, 1)
  local newModelScale = self.unitTestManager:getCustomScale(self.playerid)
  if oldModelScale > newModelScale then
    self:Log("Enlarge true")
  else
    self:Log("Enlarge false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.SHRINK, 1)
end

function BuffEffectUt:Bubble()
  self:AddBuff(ENUM_BUFF.BUBBLE, 1)
  local ret = self.unitTestManager:hasStatusEffect(self.playerid, STATUS_EFFECT_TYPE.STATUS_EFFECT_BUBBLE)
  if ret then
    self:Log("Bubble true")
  else
    self:Log("Bubble false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.BUBBLE, 1)
end

function BuffEffectUt:BeeVenom()
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HP, self.maxHp)
  local oldHP = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.CUR_HP)
  self:AddBuff(ENUM_BUFF.BEEVENOM, 1)
  threadpool:wait(3)
  local newHp = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.CUR_HP)
  if oldHP > newHp then
    self:Log("BeeVenom true")
  else
    self:Log("BeeVenom false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.BEEVENOM, 1)
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HP, self.maxHp)
end

function BuffEffectUt:Frozen()
  local baseSpeed = 1
  local oldSpeed = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_WALK_SPEED, baseSpeed)
  self:AddBuff(ENUM_BUFF.FROZEN, 1)
  local newSpeed = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_WALK_SPEED, baseSpeed)
  if oldSpeed > newSpeed then
    self:Log("Frozen true")
  else
    self:Log("Frozen false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.FROZEN, 1)
end

function BuffEffectUt:Imprison()
  self:AddBuff(ENUM_BUFF.IMPRISON, 1)
  local ret = self.unitTestManager:hasStatusEffect(self.playerid, STATUS_EFFECT_TYPE.STATUS_EFFECT_CANNOTMOVE)
  if ret then
    self:Log("Imprison true")
  else
    self:Log("Imprison false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.IMPRISON, 1)
end

function BuffEffectUt:Ignite()
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HP, self.maxHp)
  local oldHP = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.CUR_HP)
  self:AddBuff(ENUM_BUFF.IGNITE, 1)
  threadpool:wait(2)
  local newHp = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.CUR_HP)
  if oldHP > newHp then
    self:Log("Ignite true")
  else
    self:Log("Ignite false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.IGNITE, 1)
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HP, self.maxHp)
end

function BuffEffectUt:AddHpFast()
  local oldHP = 1
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HUNGER, math.floor(self.maxHunger / 2))
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HP, oldHP)
  self:AddBuff(ENUM_BUFF.QUICK_RECOVER, 1)
  threadpool:wait(3)
  local newHp = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.CUR_HP)
  if oldHP < newHp then
    self:Log("AddHpFast true")
  else
    self:Log("AddHpFast false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.QUICK_RECOVER, 1)
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HUNGER, self.maxHunger)
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HP, self.maxHp)
end

function BuffEffectUt:Burn()
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HP, self.maxHp)
  local oldHP = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.CUR_HP)
  self:AddBuff(ENUM_BUFF.BURN, 1)
  threadpool:wait(2)
  local newHp = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.CUR_HP)
  if oldHP > newHp then
    self:Log("Burn true")
  else
    self:Log("Burn false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.BURN, 1)
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HP, self.maxHp)
end

function BuffEffectUt:Chaos()
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HP, self.maxHp)
  local oldHP = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.CUR_HP)
  self:AddBuff(ENUM_BUFF.CHAOS, 1)
  threadpool:wait(2)
  local newHp = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.CUR_HP)
  if oldHP > newHp then
    self:Log("Chaos true")
  else
    self:Log("Chaos false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.CHAOS, 1)
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HP, self.maxHp)
end

function BuffEffectUt:MeleeInvulnerable()
  local baseMeleeHurt = 1
  local oldMeleeHurt = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_MELEE_HURT, baseMeleeHurt)
  self:AddBuff(ENUM_BUFF.MELEE_INVULNERABLE, 1)
  local newMeleeHurt = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_MELEE_HURT, baseMeleeHurt)
  if oldMeleeHurt > newMeleeHurt then
    self:Log("MeleeInvulnerable true")
  else
    self:Log("MeleeInvulnerable false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.MELEE_INVULNERABLE, 1)
end

function BuffEffectUt:RemoteInvulnerable()
  local baseRemoteHurt = 1
  local oldRemoteHurt = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_REMOTE_HURT, baseRemoteHurt)
  self:AddBuff(ENUM_BUFF.REMOTE_INVULNERABLE, 1)
  local newRemoteHurt = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_REMOTE_HURT, baseRemoteHurt)
  if oldRemoteHurt > newRemoteHurt then
    self:Log("RemoteInvulnerable true")
  else
    self:Log("RemoteInvulnerable false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.REMOTE_INVULNERABLE, 1)
end

function BuffEffectUt:ExplodeInvulnerable()
  local baseExplodeHurt = 1
  local oldExplodeHurt = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_EXPLODE_HURT, baseExplodeHurt)
  self:AddBuff(ENUM_BUFF.EXPLODE_INVULNERABLE, 1)
  local newExplodeHurt = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_EXPLODE_HURT, baseExplodeHurt)
  if oldExplodeHurt > newExplodeHurt then
    self:Log("ExplodeInvulnerable true")
  else
    self:Log("ExplodeInvulnerable false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.EXPLODE_INVULNERABLE, 1)
end

function BuffEffectUt:SwimmyBuff()
  self:AddBuff(ENUM_BUFF.SWIMMY_BUFF, 1)
  local ret = self.unitTestManager:hasStatusEffect(self.playerid, STATUS_EFFECT_TYPE.STATUS_EFFECT_CANNOTMOVE)
  if ret then
    self:Log("SwimmyBuff true")
  else
    self:Log("SwimmyBuff false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.SWIMMY_BUFF, 1)
end

function BuffEffectUt:Invulnerable()
  self:AddBuff(ENUM_BUFF.INVULNERABLE_BUFF, 1)
  local ret = self.unitTestManager:hasStatusEffect(self.playerid, STATUS_EFFECT_TYPE.STATUS_EFFECT_INVULNERABLE)
  if ret then
    self:Log("Invulnerable true")
  else
    self:Log("Invulnerable false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.INVULNERABLE_BUFF, 1)
end

function BuffEffectUt:SpeedReduce()
  local baseSpeed = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.WALK_SPEED)
  local oldSpeed = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_WALK_SPEED, baseSpeed)
  self:AddBuff(ENUM_BUFF.SPEED_REDUCE, 3)
  local newSpeed = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_WALK_SPEED, baseSpeed)
  if oldSpeed > newSpeed then
    self:Log("SpeedReduce true")
  else
    self:Log("SpeedReduce false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.SPEED_REDUCE, 3)
end

function BuffEffectUt:VirusInfection()
  self:AddBuff(ENUM_BUFF.VIRUS_INFECTION, 1)
  threadpool:wait(2)
  local id = self.unitTestManager:getPlayerMutateMob(self.playerid)
  if id == 3101 then
    self:Log("VirusInfection true")
  else
    self:Log("VirusInfection false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.VIRUS_INFECTION, 1)
end

function BuffEffectUt:BecomeChiken()
  self:AddBuff(ENUM_BUFF.BECOME_CHIKEN, 1)
  threadpool:wait(2)
  local id = self.unitTestManager:getPlayerMutateMob(self.playerid)
  if id == 3400 then
    self:Log("BecomeChiken true")
  else
    self:Log("BecomeChiken false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.BECOME_CHIKEN, 1)
end

function BuffEffectUt:BecomeCow()
  self:AddBuff(ENUM_BUFF.BECOME_COW, 1)
  threadpool:wait(2)
  local id = self.unitTestManager:getPlayerMutateMob(self.playerid)
  if id == 3401 then
    self:Log("BecomeCow true")
  else
    self:Log("BecomeCow false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.BECOME_COW, 1)
end

function BuffEffectUt:BecomeSheep()
  self:AddBuff(ENUM_BUFF.BECOME_SHEEP, 1)
  threadpool:wait(2)
  local id = self.unitTestManager:getPlayerMutateMob(self.playerid)
  if id == 3403 then
    self:Log("BecomeSheep true")
  else
    self:Log("BecomeSheep false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.BECOME_SHEEP, 1)
end

function BuffEffectUt:BecomeDemon()
  self:AddBuff(ENUM_BUFF.BECOME_DEMON, 1)
  threadpool:wait(2)
  local id = self.unitTestManager:getPlayerMutateMob(self.playerid)
  if id == 3508 then
    self:Log("BecomeDemon true")
  else
    self:Log("BecomeDemon false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.BECOME_DEMON, 1)
end

function BuffEffectUt:BecomePig()
  self:AddBuff(ENUM_BUFF.BECOME_PIG, 1)
  threadpool:wait(2)
  local id = self.unitTestManager:getPlayerMutateMob(self.playerid)
  if id == 3402 then
    self:Log("BecomePig true")
  else
    self:Log("BecomePig false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.BECOME_PIG, 1)
end

function BuffEffectUt:BecomeDumpling()
  self:AddBuff(ENUM_BUFF.BECOME_DUMPLING, 1)
  threadpool:wait(2)
  local id = self.unitTestManager:getPlayerMutateMob(self.playerid)
  if id == 3415 then
    self:Log("BecomeDumpling true")
  else
    self:Log("BecomeDumpling false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.BECOME_DUMPLING, 1)
end

function BuffEffectUt:CrazyDig()
  local baseSpeed = 1
  local oldSpeed = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_DIG_SPEED, baseSpeed)
  self:AddBuff(ENUM_BUFF.CRAZY_DIG, 1)
  local newSpeed = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_DIG_SPEED, baseSpeed)
  if oldSpeed < newSpeed then
    self:Log("CrazyDig true")
  else
    self:Log("CrazyDig false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.CRAZY_DIG, 1)
end

function BuffEffectUt:ChangeMaxHp()
  local baseValue = 1
  local oldValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_HP_MAX, baseValue)
  self:AddBuff(ENUM_BUFF.MAX_HP_UP, 1)
  local newValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_HP_MAX, baseValue)
  if oldValue < newValue then
    self:Log("ChangeMaxHp true")
  else
    self:Log("ChangeMaxHp false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.MAX_HP_UP, 1)
end

function BuffEffectUt:LuckyDig()
  local baseValue = 1
  local oldValue = self.unitTestManager:getRandomAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_GOODLUCK_DIG)
  self:AddBuff(CUSTOM_BUFF.LUCKY_DIG, 1)
  threadpool:wait(3)
  local newValue = self.unitTestManager:getRandomAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_GOODLUCK_DIG)
  if oldValue < newValue then
    self:Log("LuckyDig true")
  else
    self:Log("LuckyDig false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(CUSTOM_BUFF.LUCKY_DIG, 1)
end

function BuffEffectUt:AbsorbDamage()
  local baseValue = 1
  local oldValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_DAMAGE_ABSORB, baseValue)
  self:AddBuff(CUSTOM_BUFF.ABSORB_DAMAGE, 1)
  local newValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_DAMAGE_ABSORB, baseValue)
  if oldValue < newValue then
    self:Log("AbsorbDamage true")
  else
    self:Log("AbsorbDamage false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(CUSTOM_BUFF.ABSORB_DAMAGE, 1)
end

function BuffEffectUt:ChangeAttack()
  local baseValue = 1
  local oldValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_MELEE_ATK, baseValue)
  self:AddBuff(CUSTOM_BUFF.CHANGE_ATTACK, 1)
  local newValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_MELEE_ATK, baseValue)
  if oldValue < newValue then
    self:Log("ChangeAttack true")
  else
    self:Log("ChangeAttack false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(CUSTOM_BUFF.CHANGE_ATTACK, 1)
end

function BuffEffectUt:LessOxygen()
  local baseValue = 1
  local oldValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_STRENGTH, baseValue)
  self:AddBuff(ENUM_BUFF.LESS_OXYGEN, 1)
  local newValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_STRENGTH, baseValue)
  if oldValue > newValue then
    self:Log("LessOxygen true")
  else
    self:Log("LessOxygen false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.LESS_OXYGEN, 1)
end

function BuffEffectUt:Energetic()
  local baseValue = 1
  local oldValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_OVERFLOW_STRENGTH, baseValue)
  self:AddBuff(ENUM_BUFF.ENERGETIC, 1)
  local newValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_OVERFLOW_STRENGTH, baseValue)
  if oldValue < newValue then
    self:Log("Energetic true")
  else
    self:Log("Energetic false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.ENERGETIC, 1)
end

function BuffEffectUt:Freezing()
  local baseValue = 1
  local oldValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_ALL_SPEND_STRENGTH, baseValue)
  self:AddBuff(ENUM_BUFF.FREEZING, 1)
  local newValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_ALL_SPEND_STRENGTH, baseValue)
  if oldValue < newValue then
    self:Log("Freezing true")
  else
    self:Log("Freezing false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.FREEZING, 1)
end

function BuffEffectUt:ExtremelyHot()
  local baseValue = 1
  local oldValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_ALL_RECOVER_STRENGTH, baseValue)
  self:AddBuff(ENUM_BUFF.EXTREMELY_HOT, 1)
  local newValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_ALL_RECOVER_STRENGTH, baseValue)
  if oldValue > newValue then
    self:Log("ExtremelyHot true")
  else
    self:Log("ExtremelyHot false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.EXTREMELY_HOT, 1)
end

function BuffEffectUt:Diarrhea()
  local isEnable1 = self.unitTestManager:IsPlayerEnableEatFood(self.playerid)
  self:AddBuff(ENUM_BUFF.DIARRHEA, 1)
  local isEnable2 = self.unitTestManager:IsPlayerEnableEatFood(self.playerid)
  if isEnable1 and not isEnable2 then
    self:Log("Diarrhea true")
  else
    self:Log("Diarrhea false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.DIARRHEA, 1)
end

function BuffEffectUt:Balala()
  local oldId = self.unitTestManager:getPlayerSkinID(self.playerid)
  self:AddBuff(ENUM_BUFF.BALALA, 2)
  threadpool:wait(2)
  local newId = self.unitTestManager:getPlayerSkinID(self.playerid)
  if oldId ~= newId then
    self:Log("Balala true")
  else
    self:Log("Balala false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.BALALA, 2)
end

function BuffEffectUt:HungerOverTime()
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HUNGER, 0)
  local oldHunger = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.CUR_HUNGER)
  self:AddBuff(CUSTOM_BUFF.HUNGER_OVER_TIME, 1)
  threadpool:wait(4)
  local newHunger = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.CUR_HUNGER)
  if oldHunger < newHunger then
    self:Log("HungerOverTime true")
  else
    self:Log("HungerOverTime false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(CUSTOM_BUFF.HUNGER_OVER_TIME, 1)
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HUNGER, self.maxHunger)
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_HP, self.maxHp)
end

function BuffEffectUt:StrikeFly()
  local baseValue = 1
  local oldValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_ATTACK_FLY, baseValue)
  self:AddBuff(CUSTOM_BUFF.STRIKE_FLY, 1)
  local newValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_ATTACK_FLY, baseValue)
  if oldValue < newValue then
    self:Log("StrikeFly true")
  else
    self:Log("StrikeFly false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(CUSTOM_BUFF.STRIKE_FLY, 1)
end

function BuffEffectUt:AttackWithStatus()
  self:AddBuff(CUSTOM_BUFF.ATTACK_WITH_STATUS, 1)
  local ret = self.unitTestManager:hasStatusEffect(self.playerid, 1025)
  if ret then
    self:Log("AttackWithStatus true")
  else
    self:Log("AttackWithStatus false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(CUSTOM_BUFF.ATTACK_WITH_STATUS, 1)
end

function BuffEffectUt:ChangeDefense()
  local baseValue = 1
  local oldValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_MELEE_DEF, baseValue)
  self:AddBuff(CUSTOM_BUFF.CHANGE_DEFENSE, 1)
  local newValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_MELEE_DEF, baseValue)
  if oldValue < newValue then
    self:Log("ChangeDefense true")
  else
    self:Log("ChangeDefense false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(CUSTOM_BUFF.CHANGE_DEFENSE, 1)
end

function BuffEffectUt:Reflect()
  local baseValue = 1
  local oldValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_DAMAGE_ADD, baseValue)
  self:AddBuff(CUSTOM_BUFF.REFLECT, 1)
  local newValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_DAMAGE_ADD, baseValue)
  if oldValue < newValue then
    self:Log("Reflect true")
  else
    self:Log("Reflect false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(CUSTOM_BUFF.REFLECT, 1)
end

function BuffEffectUt:ClimbWall()
  self:AddBuff(CUSTOM_BUFF.CLIMB_WALL, 1)
  local ret = self.unitTestManager:hasStatusEffect(self.playerid, STATUS_EFFECT_TYPE.STATUS_EFFECT_CLIMBWALL)
  if ret then
    self:Log("ClimbWall true")
  else
    self:Log("ClimbWall false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(CUSTOM_BUFF.CLIMB_WALL, 1)
end

function BuffEffectUt:ExpSpeed()
  local baseValue = 1
  local oldValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_EXP_GAIN_SPEED, baseValue)
  self:AddBuff(ENUM_BUFF.EXP_SPEED, 1)
  local newValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_EXP_GAIN_SPEED, baseValue)
  if oldValue < newValue then
    self:Log("ExpSpeed true")
  else
    self:Log("ExpSpeed false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.EXP_SPEED, 1)
end

function BuffEffectUt:RecoverSpeed()
  local baseValue = 1
  local oldValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_HP_RECOVER_SPEED, baseValue)
  self:AddBuff(ENUM_BUFF.RECOVER_SPEED, 1)
  local newValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_HP_RECOVER_SPEED, baseValue)
  if oldValue < newValue then
    self:Log("RecoverSpeed true")
  else
    self:Log("RecoverSpeed false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(ENUM_BUFF.RECOVER_SPEED, 1)
end

function BuffEffectUt:StrengthOverTime()
  local baseValue = 1
  local oldValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_CONTINUE_CHG_STRENGTH, baseValue)
  self:AddBuff(CUSTOM_BUFF.STRENGTH_OVER_TIME, 1)
  local newValue = self.unitTestManager:getActorAttValueWithStatus(self.playerid, BuffAttrType.BUFFATTRT_CONTINUE_CHG_STRENGTH, baseValue)
  if oldValue < newValue then
    self:Log("StrengthOverTime true")
  else
    self:Log("StrengthOverTime false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(CUSTOM_BUFF.STRENGTH_OVER_TIME, 1)
end

function BuffEffectUt:RemoveFatigue()
  self:AddBuff(CUSTOM_BUFF.REMOVE_FATIGUE, 1)
  local ret = self.unitTestManager:hasStatusEffect(self.playerid, 1036)
  if ret then
    self:Log("RemoveFatigue true")
  else
    self:Log("RemoveFatigue false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(CUSTOM_BUFF.REMOVE_FATIGUE, 1)
end

function BuffEffectUt:DropAtTheBeginning()
end

function BuffEffectUt:DropOverTime()
  GameVM.Backpack:clearAllPack(self.playerid)
  self:AddBuff(CUSTOM_BUFF.DROP_OVER_TIME, 1)
  threadpool:wait(3)
  local ret, num, arr = GameVM.Backpack:getBackpackBarItemList(self.playerid, 1)
  if ErrorCode.OK == ret and num and 0 < num then
    self:Log("DropOverTime true")
  else
    self:Log("DropOverTime false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(CUSTOM_BUFF.DROP_OVER_TIME, 1)
  threadpool:wait(2)
  GameVM.Backpack:clearAllPack(self.playerid)
end

function BuffEffectUt:DropAtTheEnd()
end

function BuffEffectUt:NoRunning()
  self:AddBuff(CUSTOM_BUFF.NO_RUNNING, 1)
  local ret = self.unitTestManager:hasStatusEffect(self.playerid, STATUS_EFFECT_TYPE.STATUS_EFFECT_FORBIDRUN)
  if ret then
    self:Log("NoRunning true")
  else
    self:Log("NoRunning false")
    self:SetIsSuccessEx(false)
  end
  self:RemoveBuff(CUSTOM_BUFF.NO_RUNNING, 1)
end

function BuffEffectUt:OnStart()
  self.playerid = GameVM.Trigger.Player:getHost()
  self.maxHp = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.MAX_HP)
  self.maxHunger = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.CUR_HUNGER)
  self.maxStrength = GameVM.Trigger.Player:getPlayerAttr(self.playerid, PLAYERATTR.CUR_STRENGTH)
  self:MoveSpeedFast()
  self:JumpSpeed()
  self:MoveSpeedSlow()
  self:Repel()
  self:RepelResist()
  self:NightVision()
  self:AttackStrong()
  self:AttackShot()
  self:AttackExplode()
  self:MonsterHunter()
  self:HumanHunter()
  self:MeleeDefense()
  self:LongrangeDefense()
  self:ExplodeDefense()
  self:BurningDefense()
  self:OnFire()
  self:Poisoning()
  self:FoodPoisoning()
  self:Breathe()
  self:Dizzy()
  self:Enlarge()
  self:Shrink()
  self:Bubble()
  self:BeeVenom()
  self:Frozen()
  self:Imprison()
  self:Ignite()
  self:Burn()
  self:Chaos()
  self:MeleeInvulnerable()
  self:RemoteInvulnerable()
  self:ExplodeInvulnerable()
  self:SwimmyBuff()
  self:Invulnerable()
  self:SpeedReduce()
  self:VirusInfection()
  self:BecomeChiken()
  self:BecomeCow()
  self:BecomeSheep()
  self:BecomeDemon()
  self:BecomePig()
  self:BecomeDumpling()
  self:CrazyDig()
  self:ChangeMaxHp()
  self:LuckyDig()
  self:AbsorbDamage()
  self:LessOxygen()
  if self.maxStrength then
    self:Energetic()
    self:ExtremelyHot()
  else
    self:AddHpFast()
    self:AddHp()
    self:HungerOverTime()
  end
  self:Freezing()
  self:Diarrhea()
  self:ChangeAttack()
  self:StrikeFly()
  self:AttackWithStatus()
  self:ChangeDefense()
  self:Reflect()
  self:ClimbWall()
  self:ExpSpeed()
  self:StrengthOverTime()
  self:RemoveFatigue()
  self:DropAtTheBeginning()
  self:DropOverTime()
  self:DropAtTheEnd()
  self:NoRunning()
end
