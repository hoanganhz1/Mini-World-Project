local m_StateID = 16
local m_ReloadStartMark = -1
local m_FireStartMark = -1
local m_PullingStartMark = -1
local m_bHavePulled = false
local m_IdleStateReady = false
local m_FireOnceAnimDuration = 0
local m_GunCoolDown = 0
local m_GunDef
local m_FireStartTime = -1
local m_Host
local m_CurToolID = 0
local m_CurShortcut
local VK_LBUTTON = 1
local VK_RBUTTON = 2

local function getMagazines()
  local fMagazines = m_GunDef.Magazines
  local resultObj = SandboxLua.eventDispatcher:Emit(nil, "WeaponSkin_System_magazines", MNSandbox.SandboxContext():SetData_Number("itemid", m_GunDef.ID):SetData_Number("uin", m_Host:getUin()))
  if resultObj:IsExecSuccessed() then
    fMagazines = fMagazines + resultObj:GetData_Number("nvalue")
  end
  return fMagazines
end

local function getReloadTime()
  local reloadTime = m_GunDef.ReloadTime
  local resultObj = SandboxLua.eventDispatcher:Emit(nil, "WeaponSkin_System_reloadTime", MNSandbox.SandboxContext():SetData_Number("itemid", m_GunDef.ID):SetData_Number("uin", m_Host:getUin()))
  if resultObj:IsExecSuccessed() then
    local opera = resultObj:GetData_Number("fvalue") > 0 and 1 or -1
    local addNum = math.abs(resultObj:GetData_Number("fvalue")) * 0.01 * reloadTime
    reloadTime = reloadTime + opera * addNum
  end
  if reloadTime < 0 then
    reloadTime = 0
  end
  return reloadTime
end

local function getFiringrate()
  local reloadTime = m_GunDef.ReloadTime
  local resultObj = SandboxLua.eventDispatcher:Emit(nil, "WeaponSkin_System_firingrate", MNSandbox.SandboxContext():SetData_Number("itemid", m_GunDef.ID):SetData_Number("uin", m_Host:getUin()))
  local fireInterval = m_GunDef.FireInterval
  if resultObj:IsExecSuccessed() then
    fireInterval = fireInterval - fireInterval * resultObj:GetData_Number("fvalue")
  end
  return fireInterval
end

local function getFirinmagazines()
  local resultObj = SandboxLua.eventDispatcher:Emit(nil, "WeaponSkin_System_fightmagazines", MNSandbox.SandboxContext():SetData_Number("itemid", m_GunDef.ID):SetData_Number("uin", m_Host:getUin()))
  if resultObj:IsExecSuccessed() then
    return resultObj:GetData_Number("nvalue")
  end
  return 0
end

local function bulletReload()
  if not m_Host:getGunLogical():canReload() then
    return false
  end
  if CurWorld:isGodMode() or m_GunDef.NeedBullet == 0 then
    m_ReloadStartMark = CommonUtil:getSystemTick()
    m_Host:getPlayerAnimation():performReloadGun()
    m_Host:getGunLogical():setIsReload(true)
    ActorComponentCallModule(m_Host, "SoundComponent", "playSound", m_GunDef.ReloadSound, 1, 1 + (BlockMaterialUtil:GenRandomFloat() - BlockMaterialUtil:GenRandomFloat()) * 0.4)
    return true
  else
    local bulletCount = m_Host:getGunLogical():getBulletNum()
    local fMagazines = getMagazines()
    if bulletCount == 0 then
      return false
    elseif bulletCount < fMagazines - m_Host:getGunLogical():getMagazine() or bulletCount >= fMagazines - m_Host:getGunLogical():getMagazine() then
      m_ReloadStartMark = CommonUtil:getSystemTick()
      m_Host:getPlayerAnimation():performReloadGun()
      m_Host:getGunLogical():setIsReload(true)
      ActorComponentCallModule(m_Host, "SoundComponent", "playSound", m_GunDef.ReloadSound, 1, 1 + (BlockMaterialUtil:GenRandomFloat() - BlockMaterialUtil:GenRandomFloat()) * 0.4)
      return true
    end
  end
  return false
end

function script.Event.OnInitState(context)
  local host = context:GetParamData()
  print("@@@###$$$: lua GunUse State init")
  m_Host = host
end

function script.Event.OnLeave(context)
  local host = context:GetParamData()
  print("@@@###$$$: lua GunUse State exit")
  if m_Host and m_Host:getGunLogical() then
    m_Host:getGunLogical():setIsFire(false)
  end
  m_ReloadStartMark = -1
  m_FireStartMark = -1
  m_PullingStartMark = -1
end

function script.Event.OnEnter(context)
  print("@@@###$$$: lua GunUse State enter")
  if m_Host == nil then
    return
  end
  m_GunDef = DefMgr:getGunDef(m_Host:getCurToolID())
  if m_GunDef == nil then
    return
  end
  m_CurToolID = m_Host:getCurToolID()
  m_CurShortcut = m_Host:getCurShortcut()
  local inputInfo = m_Host:getInputInfo()
  if m_GunDef.NeedBullet ~= 2 and (inputInfo.reload or m_Host:getGunLogical():getMagazine() == 0) then
    bulletReload()
  end
  if m_GunDef.ContinuousFire == 2 and m_Host:getGunLogical():getPulledGunId() ~= m_CurToolID then
    m_PullingStartMark = CommonUtil:getSystemTick()
    m_bHavePulled = false
    if m_Host:getGunLogical():getPulledGunId() == -100 then
      m_Host:getGunLogical():setPulledGunId(-1)
    else
      m_Host:getGunLogical():setIsReload(true)
    end
  end
end

function script.Event.OnUpdate(context)
  local host = context:GetParamData()
  print("@@@###$$$: lua GunUse State update")
  if m_Host == nil or m_GunDef == nil then
    return ""
  end
  if m_CurToolID ~= m_Host:getCurToolID() or m_CurShortcut ~= m_Host:getCurShortcut() or m_Host:isDead() then
    m_Host:setOperate(0)
    m_Host:getGunLogical():setIsFire(false)
    if GetClientInfo():isMobile() then
      m_Host:getTouchControl():ResetKey(VK_LBUTTON)
    else
      m_Host:getPCControl():ResetKey(VK_LBUTTON)
    end
    return "ToActionIdle"
  end
  if 0 < m_ReloadStartMark then
    if m_Host:getGunLogical():canReload() and CommonUtil:getSystemTick() - m_ReloadStartMark > m_GunDef.ReloadTime then
      if CurWorld:isGodMode() then
        m_Host:getGunLogical():doReload(getMagazines())
      else
        local bulletCount = m_Host:getGunLogical():getBulletNum()
        local fMagazines = getMagazines()
        local emptyBulletCount = fMagazines - m_Host:getGunLogical():getMagazine()
        if 0 ~= m_GunDef.NeedBullet and bulletCount < emptyBulletCount then
          m_Host:doReload(m_GunDef:GetCostItemId(), bulletCount)
        elseif 0 == m_GunDef.NeedBullet or bulletCount >= emptyBulletCount then
          m_Host:doReload(m_GunDef:GetCostItemId(), emptyBulletCount)
        end
      end
      m_Host:getPlayerAnimation():performIdle()
      m_Host:getGunLogical():setIsReload(false)
      m_ReloadStartMark = -1
      return "ToActionIdle"
    end
    return ""
  end
  if m_GunDef.NeedBullet ~= 2 and m_Host:getGunLogical():getMagazine() == 0 then
    if bulletReload() then
      return ""
    else
      m_Host:getGunLogical():setZoom(false)
      return "ToActionIdle"
    end
  end
  if 0 < m_PullingStartMark then
    if CommonUtil:getSystemTick() - m_PullingStartMark > m_GunDef.ManualDelayTime and not m_bHavePulled then
      m_Host:getPlayerAnimation():performPullingGun()
      ActorComponentCallModule(m_Host, "SoundComponent", "playSound", m_GunDef.ManualSound, 1, 1 + (BlockMaterialUtil:GenRandomFloat() - BlockMaterialUtil:GenRandomFloat()) * 0.4)
      m_Host:getGunLogical():setIsReload(true)
      m_bHavePulled = true
    end
    if CommonUtil:getSystemTick() - m_PullingStartMark > m_GunDef.ManualTime then
      m_ReloadStartMark = -1
      m_Host:getGunLogical():setPulledGunId(m_GunDef.ID)
      m_Host:getPlayerAnimation():performIdle()
      m_Host:getGunLogical():doReload(0)
      return "ToActionIdle"
    end
    return ""
  end
  local inputInfo = m_Host:getInputInfo()
  if inputInfo.leftClick or inputInfo.useAction then
    local usetick = CommonUtil:getSystemTick()
    if usetick - m_FireStartTime > m_GunDef.FireInterval then
      local gunlogic = m_Host:getGunLogical()
      if not gunlogic:canUseGun(m_Host:getCurToolID(), usetick) then
        return ""
      end
      if m_FireStartMark ~= -1 and m_GunDef.ContinuousFire ~= 1 then
        m_Host:getPlayerAnimation():performIdle()
        return "ToActionIdle"
      end
      m_IdleStateReady = false
      m_FireStartMark = CommonUtil:getSystemTick()
      m_FireStartTime = m_FireStartMark
      if gunlogic:fireOnce() then
        local addmagazine = getFirinmagazines()
        local maxmagazine = getMagazines()
        local magazine = 0
        if maxmagazine < gunlogic:getMagazine() + addmagazine then
          magazine = maxmagazine
        else
          magazine = gunlogic:getMagazine() + addmagazine
        end
        gunlogic:setMagazine(magazine)
        local bulletCount = gunlogic:getBulletNum()
        SetGunMagazine(magazine, bulletCount)
        m_Host:getPlayerAnimation():performFireGun()
        SandboxLua.eventDispatcher:Emit(nil, "WeaponSkin_System_PlayFireEffect", MNSandbox.SandboxContext():SetData_Userdata("PlayerControl", "player", m_Host))
        local resultObj = SandboxLua.eventDispatcher:Emit(nil, "WeaponSkin_System_PlayFireSound", MNSandbox.SandboxContext():SetData_Userdata("PlayerControl", "player", m_Host))
        if not resultObj:IsExecuted() or resultObj:IsFailed() then
          ActorComponentCallModule(m_Host, "SoundComponent", "playSound", m_GunDef.ShootSound, 1, 1 + (BlockMaterialUtil:GenRandomFloat() - BlockMaterialUtil:GenRandomFloat()) * 0.4)
        end
      else
        ActorComponentCallModule(m_Host, "SoundComponent", "playSound", m_GunDef.EmptyShootSound, 1, 1 + (BlockMaterialUtil:GenRandomFloat() - BlockMaterialUtil:GenRandomFloat()) * 0.4)
      end
      if m_GunDef.ContinuousFire == 2 then
        m_PullingStartMark = CommonUtil:getSystemTick()
        m_Host:getGunLogical():setPulledGunId(-1)
        m_bHavePulled = false
        return ""
      end
    end
  elseif inputInfo.rightClick then
    local def = ItemDefCsv:get(m_Host:getCurToolID())
    if def and def.UseTarget == 8 then
      if m_Host:getGunLogical() then
        m_Host:getGunLogical():setZoom(not m_Host:getGunLogical():getZoom())
        if GetClientInfo():isMobile() then
          m_Host:getTouchControl():ResetKey(VK_LBUTTON)
        else
          m_Host:getPCControl():ResetKey(VK_LBUTTON)
        end
      end
      return ""
    end
  else
    if not m_IdleStateReady and CommonUtil:getSystemTick() - m_FireStartMark > 500 then
      m_IdleStateReady = true
      m_Host:getPlayerAnimation():performIdle()
    end
    if CommonUtil:getSystemTick() - m_FireStartMark > m_GunDef.FireInterval then
      m_Host:getPlayerAnimation():performIdle()
      return "ToActionIdle"
    end
  end
  return ""
end
