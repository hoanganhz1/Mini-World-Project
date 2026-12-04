function nianshouboss()
  local actorMgr = CurWorld:getActorMgr()
  
  if actorMgr then
    local mob = actorMgr:spawnMonster(900, 700, 4200, 3519, 1, 10)
    if not mob then
      return
    end
    tolua.cast(mob, "ActorYearMonster")
    local param = {
      flee_hp = 10,
      flee_time = 5000,
      throwStoneDistance = 100000000,
      throwStoneRadius = 350,
      throwStoneAttackBack = 250,
      throwStoneAttackBlockWidth = 600,
      throwStoneSkillCD = 3000,
      throwStoneAttackHp = 30,
      throwStoneFireTime = 5000,
      throw_time = 600,
      skillcd = {
        5,
        50,
        30,
        180
      },
      appeal_time = 1000,
      hp_coeff = 0.1,
      add_fire_pre_time = 2000,
      add_fire_speed = 3,
      add_fire_duration_1 = 5000,
      add_fire_duration_2 = 6000,
      add_fire_end_time = 2000,
      rush_speed = 6.5,
      rush_pre_range_1 = 4000,
      rush_pre_speed_1 = 4,
      rush_pre_time_1 = 1800,
      rush_select_target_time_1 = 600,
      rush_damage_1 = 40,
      rush_attack_range_1 = 500,
      rush_attack_width_1 = 400,
      rush_knockback_1 = 300,
      rush_knockup_1 = 10,
      fire_size_x = 200,
      fire_size_z = 200,
      shoke_wave_range = 2000,
      shoke_wave_damage = 35,
      shoke_wave_height = 200,
      shoke_wave_knockup = 50000,
      shoke_wave_knockback = 10,
      shoke_wave_buffLv = 5,
      shoke_wave_buffId = 1009,
      scare_time = 5000,
      fireworksatk = {12836},
      fireworks_cnt = 3,
      jump_time = 1000
    }
    local str = JSON:encode(param)
    mob:addAIYearMonster(str)
    mob:getAttrib():setImmuneToFire(2)
    NewYearNetworkSubsystem:SendMsgBossStage(0, mob)
    YearMonsterStage(0)
  end
end

function OnYearMonsterGameStart()
  if WorldMgr and WorldMgr:getFromWorldID() == 7387343750354 and not WorldMgr:isRemote() then
    nianshouboss()
  end
end

function OnYearMonsterGameEnd()
end

local start = false

function YearMonsterGameOnStageChange(stage)
  if stage == 3 and not start then
    start = true
    OnYearMonsterGameStart()
  end
  if stage == 4 then
    OnYearMonsterGameEnd()
    start = false
  end
end

function YearMonsterStage(stage, mob)
  if not PlayMusicByBoss or not BossHpFrame_UpdateDialogue then
    return
  end
  if stage == 0 then
    if PlayMusicByBoss then
      PlayMusicByBoss(-2, 3519)
    end
  elseif stage == 1 then
    if PlayMusicByBoss then
      PlayMusicByBoss(-1, 3519)
    end
    if BossHpFrame_UpdateDialogue then
      BossHpFrame_UpdateDialogue(GetS(2136))
    end
  elseif stage == 3 and BossHpFrame_UpdateDialogue then
    BossHpFrame_UpdateDialogue(GetS(2135))
  end
end

function YearMonsterHpChange(hp, totalHp)
  if UpdateYearMonsterBossHpFrame then
    UpdateYearMonsterBossHpFrame(3519, hp, totalHp)
  end
end

function YearMonsterGameStop()
  start = false
end

function UpdateMiniMapYearMonster(x, y)
  if not getglobal then
    return
  end
  local boss = getglobal("CompassBoss")
  if not boss then
    return
  end
  if x < 0 then
    boss:Hide()
  else
    boss:Show()
    boss:SetPoint("center", "CompassBkg", "center", x, y)
    boss:SetTexUV("lzy_09")
  end
end

function BoxPlayAni(mob)
  mob:playAnimById(100814)
  mob:playMotion("baoxiangkaiqi")
  threadpool:delay(1.3, function()
    mob:playAnimById(100100)
    mob:playMotion("baoxiang")
  end)
end
