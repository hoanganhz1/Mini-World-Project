local WeaponSkin_PlayModule = IModuleBase("WeaponSkin_PlayModule")
_G.WeaponSkin_PlayModule = WeaponSkin_PlayModule
local CONST_ZIP_PATH_FORMAT = "%sdata/http/weapon/2000_%d.zip"

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function WeaponSkin_PlayModule:OnAwake()
  return true
end

function WeaponSkin_PlayModule:OnInit()
  self.define = {}
  self.define.gunAnimId = 100813
  self.define.key_atkAdd = "fAtkAdd"
  self.define.key_add_value = "fvalue"
  self.define.key_add_percent = "fpercent"
  self._events = {
    {
      name = "WeaponSkin_System_UseCustomTailEffect",
      callback = handler(self, self.WeaponSkin_System_UseCustomTailEffect)
    },
    {
      name = "WeaponSkin_System_CalAtkAdd",
      callback = handler(self, self.WeaponSkin_System_CalAtkAdd)
    },
    {
      name = "WeaponSkin_System_PlayFireEffect",
      callback = handler(self, self.WeaponSkin_System_PlayFireEffect)
    },
    {
      name = "WeaponSkin_System_PlayFireSound",
      callback = handler(self, self.WeaponSkin_System_PlayFireSound)
    },
    {
      name = "WeaponSkin_System_reloadTime",
      callback = handler(self, self.WeaponSkin_System_reloadTime)
    },
    {
      name = "WeaponSkin_System_magazines",
      callback = handler(self, self.WeaponSkin_System_magazines)
    },
    {
      name = "WeaponSkin_System_firingrate",
      callback = handler(self, self.WeaponSkin_System_firingrate)
    },
    {
      name = "WeaponSkin_System_fightmagazines",
      callback = handler(self, self.WeaponSkin_System_fightmagazines)
    },
    {
      name = "WeaponSkin_System_firrange",
      callback = handler(self, self.WeaponSkin_System_firrange)
    },
    {
      name = "WeaponSkin_System_attachment",
      callback = handler(self, self.WeaponSkin_System_attachment)
    },
    {
      name = "WeaponSkin_System_Durability",
      callback = handler(self, self.WeaponSkin_System_Durability)
    },
    {
      name = "WeaponSkin_System_Efficiency",
      callback = handler(self, self.WeaponSkin_System_Efficiency)
    },
    {
      name = "WeaponSkin_System_HealthPoint",
      callback = handler(self, self.WeaponSkin_System_HealthPoint)
    },
    {
      name = "WeaponSkin_System_OnWaterBreathe",
      callback = handler(self, self.WeaponSkin_System_OnWaterBreathe)
    },
    {
      name = "WeaponSkin_System_AttackDamage",
      callback = handler(self, self.WeaponSkin_System_AttackDamage)
    },
    {
      name = "WeaponSkin_System_ReduceDamage",
      callback = handler(self, self.WeaponSkin_System_ReduceDamage)
    },
    {
      name = "WeaponSkin_System_SkillCD",
      callback = handler(self, self.WeaponSkin_System_SkillCD)
    },
    {
      name = "WeaponSkin_System_SkillTime",
      callback = handler(self, self.WeaponSkin_System_SkillTime)
    },
    {
      name = "WeaponSkin_System_SkillAttack",
      callback = handler(self, self.WeaponSkin_System_SkillAttack)
    },
    {
      name = "WeaponSkin_System_PhysicalPower",
      callback = handler(self, self.WeaponSkin_System_PhysicalPower)
    },
    {
      name = "WeaponSkin_System_CapableDamage",
      callback = handler(self, self.WeaponSkin_System_CapableDamage)
    }
  }
  self:SubscibeModuleEvents()
  self.helper = WeaponSkin_HelperModule
  return true
end

function WeaponSkin_PlayModule:OnUpdate(dtime)
  return true
end

function WeaponSkin_PlayModule:OnFixedTick()
  if self.helper then
    self.helper:Tick()
  end
  return true
end

function WeaponSkin_PlayModule:OnShut()
  return true
end

function WeaponSkin_PlayModule:GetSkinID(uin, itemid)
  if self.helper then
    return self.helper:GetSkinID(uin, itemid)
  end
  return 0
end

function WeaponSkin_PlayModule:SubscibeModuleEvents()
  self._events = self._events or {}
  for _, eventInfo in pairs(self._events) do
    if eventInfo.name and eventInfo.callback then
      SandboxLua.eventDispatcher:CreateEvent(nil, eventInfo.name)
      SandboxLua.eventDispatcher:SubscribeEvent(nil, eventInfo.name, function(context)
        if eventInfo.callback then
          local param = context:GetParamData()
          if not param then
            print("WeaponSkin_PlayModule Error\239\188\154 param is nil")
            return
          end
          return eventInfo.callback(param)
        end
      end)
    end
  end
end

function WeaponSkin_PlayModule:WeaponSkin_System_UseCustomTailEffect(params)
  local uin = params.uin
  local itemid = params.itemid
  local strength = params.strength
  local projectile = params.projectile
  print("WeaponSkin_PlayModule:OnEvent_UseCustomTailEffect:", itemid, strength, projectile)
  if GetClientInfo() then
    local skinid = self:GetSkinID(uin, itemid)
    if 0 < skinid then
      local zipPath = string.format(CONST_ZIP_PATH_FORMAT, GetClientInfo():getDataDir(), skinid)
      local resPath = string.format("2000_%d/%d.ent", skinid, skinid)
      projectile:playCustomMotion(GetClientInfo():getDataDir() .. zipPath, resPath, true)
      return MNSandbox.SandboxResult(nil, true)
    end
  end
  return MNSandbox.SandboxResult(nil, false)
end

function WeaponSkin_PlayModule:WeaponSkin_System_PlayFireEffect(params)
  local player = params.player
  if player then
    local skinid = self:GetSkinID(player:getUin(), player:getCurToolID())
    if 0 < skinid then
      local body = player:getBody()
      if body then
        body:playWeaponMotion("gun_smoke", true, 500, 1)
        local anim = player:getPlayerAnimation()
        if anim then
          local pModel = anim:getFPSModel()
          if pModel then
            pModel:playItemMotion("gun_smoke", true, 500, 1)
            pModel:playItemAnim(self.define.gunAnimId)
          end
        end
      end
      return MNSandbox.SandboxResult(nil, true)
    end
  end
  return MNSandbox.SandboxResult(nil, false)
end

function WeaponSkin_PlayModule:WeaponSkin_System_PlayFireSound(params)
  local player = params.player
  if player then
    local skinid = self:GetSkinID(player:getUin(), player:getCurToolID())
    if 0 < skinid and gFunc_isFileExist(string.format("sounds/gunskin/2000_%d/fire.ogg", skinid)) then
      local shootSound = string.format("gunskin.2000_%d.fire", skinid)
      ActorComponentCallModule(player, "SoundComponent", "playSound", shootSound, 1, 1 + (BlockMaterialUtil:GenRandomFloat() - BlockMaterialUtil:GenRandomFloat()) * 0.4)
      return MNSandbox.SandboxResult(nil, true)
    end
  end
  return MNSandbox.SandboxResult(nil, false)
end

function WeaponSkin_PlayModule:WeaponSkin_System_CalAtkAdd(params)
  local uin = params.uin
  local itemid = params.itemid
  local skinid = self:GetSkinID(uin, itemid)
  if 0 < skinid and self.helper then
    local gunDef = DefMgr:getGunDef(itemid)
    if gunDef then
      local fAtkAdd = self.helper:GetAttrAddNumByID(self.helper.define.attrAddType.gunDamageAdd, uin, itemid)
      return MNSandbox.SandboxResult(nil, true):SetData_Number(self.define.key_atkAdd, fAtkAdd)
    end
    local toolDef = ToolDefCsv:get(itemid)
    if toolDef then
      local fAtkAdd = self.helper:GetAttrAddNumByID(self.helper.define.attrAddType.swordDamageAdd, uin, itemid)
      return MNSandbox.SandboxResult(nil, true):SetData_Number(self.define.key_atkAdd, fAtkAdd)
    end
  end
  return MNSandbox.SandboxResult(nil, false)
end

function WeaponSkin_PlayModule:WeaponSkin_System_reloadTime(params)
  local uin = params.uin
  local itemid = params.itemid
  local skinid = self:GetSkinID(uin, itemid)
  if self.helper and 0 < skinid then
    local attrType = self.helper.define.iattrtype.reloadTime
    local washingData = self.helper:GetWeaponSkinWashDataItemByType(uin, skinid, attrType)
    if washingData and washingData.values then
      local fvalue = washingData.values[1] or 0
      return MNSandbox.SandboxResult(nil, true):SetData_Number("fvalue", fvalue)
    end
  end
  return MNSandbox.SandboxResult(nil, false)
end

function WeaponSkin_PlayModule:WeaponSkin_System_magazines(params)
  local uin = params.uin
  local itemid = params.itemid
  local skinId = self:GetSkinID(uin, itemid)
  if self.helper and 0 < skinId then
    local attrType = self.helper.define.iattrtype.magazines
    local washingData = self.helper:GetWeaponSkinWashDataItemByType(uin, skinId, attrType)
    if washingData and washingData.values then
      local fvalue = washingData.values[1] or 0
      return MNSandbox.SandboxResult(nil, true):SetData_Number("nvalue", fvalue)
    end
  end
  return MNSandbox.SandboxResult(nil, false)
end

function WeaponSkin_PlayModule:WeaponSkin_System_firingrate(params)
  local uin = params.uin
  local itemid = params.itemid
  local skinId = self:GetSkinID(uin, itemid)
  if self.helper and 0 < skinId then
    local attrType = self.helper.define.iattrtype.firingrate
    local washingData = self.helper:GetWeaponSkinWashDataItemByType(uin, skinId, attrType)
    if washingData and washingData.values then
      local fvalue = washingData.values[1] or 0
      return MNSandbox.SandboxResult(nil, true):SetData_Number("fvalue", fvalue / 100)
    end
  end
  return MNSandbox.SandboxResult(nil, false)
end

function WeaponSkin_PlayModule:WeaponSkin_System_fightmagazines(params)
  local uin = params.uin
  local itemid = params.itemid
  local skinId = self:GetSkinID(uin, itemid)
  if self.helper and 0 < skinId then
    local attrType = self.helper.define.iattrtype.fightmagazines
    local washingData = self.helper:GetWeaponSkinWashDataItemByType(uin, skinId, attrType)
    if washingData and washingData.values then
      local random = math.random(100)
      local rate = washingData.values[1] or 0
      local value = washingData.values[2] or 0
      if 0 < random and random <= rate then
        return MNSandbox.SandboxResult(nil, true):SetData_Number("nvalue", value)
      else
        return MNSandbox.SandboxResult(nil, true):SetData_Number("nvalue", 0)
      end
    end
  end
  return MNSandbox.SandboxResult(nil, false)
end

function WeaponSkin_PlayModule:WeaponSkin_System_firrange(params)
  local uin = params.uin
  local itemid = params.itemid
  local skinId = self:GetSkinID(uin, itemid)
  if self.helper and 0 < skinId then
    local attrType = self.helper.define.iattrtype.firrange
    local washingData = self.helper:GetWeaponSkinWashDataItemByType(uin, skinId, attrType)
    if washingData and washingData.values then
      local value = washingData.values[1] or 0
      return MNSandbox.SandboxResult(nil, true):SetData_Number("fvalue", value / 100)
    end
  end
  return MNSandbox.SandboxResult(nil, false)
end

function WeaponSkin_PlayModule:WeaponSkin_System_BaseAdd(params, attrType, typeName)
  local uin = params.uin
  local itemid = params.itemid
  local skinId = self:GetSkinID(uin, itemid)
  if self.helper and 0 < skinId then
    local washingData = self.helper:GetWeaponSkinWashDataItemByType(uin, skinId, attrType)
    if washingData and washingData.values then
      local fvalue = washingData.values[1] or 0
      return MNSandbox.SandboxResult(nil, true):SetData_Number(typeName, fvalue)
    end
  end
  return MNSandbox.SandboxResult(nil, false)
end

function WeaponSkin_PlayModule:WeaponSkin_System_RateAdd(params, attrType, typeName)
  local uin = params.uin
  local itemid = params.itemid
  local skinId = self:GetSkinID(uin, itemid)
  if self.helper and 0 < skinId then
    local washingData = self.helper:GetWeaponSkinWashDataItemByType(uin, skinId, attrType)
    if washingData and washingData.values then
      local random = math.random(100)
      local rate = washingData.values[1] or 0
      local value = washingData.values[2] or 0
      if 0 < random and random <= rate then
        return MNSandbox.SandboxResult(nil, true):SetData_Number(typeName, value)
      else
        return MNSandbox.SandboxResult(nil, true):SetData_Number(typeName, 0)
      end
    end
  end
  return MNSandbox.SandboxResult(nil, false)
end

function WeaponSkin_PlayModule:WeaponSkin_System_Durability(params)
  local attrType = self.helper.define.iattrtype.durability
  local attrName = self.define.key_add_percent
  return self:WeaponSkin_System_BaseAdd(params, attrType, attrName)
end

function WeaponSkin_PlayModule:WeaponSkin_System_Efficiency(params)
  local attrType = self.helper.define.iattrtype.efficiency
  local attrName = self.define.key_add_percent
  return self:WeaponSkin_System_BaseAdd(params, attrType, attrName)
end

function WeaponSkin_PlayModule:WeaponSkin_System_HealthPoint(params)
  local attrType = self.helper.define.iattrtype.bloodvolume
  local attrName = self.define.key_add_percent
  return self:WeaponSkin_System_BaseAdd(params, attrType, attrName)
end

function WeaponSkin_PlayModule:WeaponSkin_System_OnWaterBreathe(params)
  local attrType = self.helper.define.iattrtype.underwaterbreathe
  local attrName = self.define.key_add_percent
  return self:WeaponSkin_System_BaseAdd(params, attrType, attrName)
end

function WeaponSkin_PlayModule:WeaponSkin_System_AttackDamage(params)
  local attrType = self.helper.define.iattrtype.damagepercent
  local attrName = self.define.key_add_percent
  return self:WeaponSkin_System_BaseAdd(params, attrType, attrName)
end

function WeaponSkin_PlayModule:WeaponSkin_System_ReduceDamage(params)
  local attrType = self.helper.define.iattrtype.reducedamage
  local attrName = self.define.key_add_percent
  return self:WeaponSkin_System_BaseAdd(params, attrType, attrName)
end

function WeaponSkin_PlayModule:WeaponSkin_System_SkillCD(params)
  local attrType = self.helper.define.iattrtype.accumulacooling
  local attrName = self.define.key_add_percent
  return self:WeaponSkin_System_BaseAdd(params, attrType, attrName)
end

function WeaponSkin_PlayModule:WeaponSkin_System_SkillTime(params)
  local attrType = self.helper.define.iattrtype.accumulatortimesub
  local attrName = self.define.key_add_percent
  return self:WeaponSkin_System_BaseAdd(params, attrType, attrName)
end

function WeaponSkin_PlayModule:WeaponSkin_System_SkillAttack(params)
  local attrType = self.helper.define.iattrtype.accumulatordamageadd
  local attrName = self.define.key_add_percent
  return self:WeaponSkin_System_BaseAdd(params, attrType, attrName)
end

function WeaponSkin_PlayModule:WeaponSkin_System_PhysicalPower(params)
  local attrType = self.helper.define.iattrtype.physicalpower
  local attrName = self.define.key_add_value
  return self:WeaponSkin_System_RateAdd(params, attrType, attrName)
end

function WeaponSkin_PlayModule:WeaponSkin_System_CapableDamage(params)
  local attrType = self.helper.define.iattrtype.damage
  local attrName = self.define.key_add_value
  return self:WeaponSkin_System_RateAdd(params, attrType, attrName)
end

function WeaponSkin_PlayModule:WeaponSkin_System_attachment(params)
  local attrType = self.helper.define.iattrtype.attachment
  local attrName = self.define.key_add_value
  return self:WeaponSkin_System_BaseAdd(params, attrType, attrName)
end
