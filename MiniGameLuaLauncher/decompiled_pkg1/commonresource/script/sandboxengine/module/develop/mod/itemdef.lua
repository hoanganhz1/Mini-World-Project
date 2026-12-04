local function checkItemID(str)
  if str ~= "" and string.sub(str, 1, 1) == "*" then
    local id = tonumber(string.sub(str, 2)) or 0
    
    local num = DefMgr:getAntiCrackToLoadNum()
    for i = 1, num do
      local def = DefMgr:getAntiCrackToLoadDef(i - 1)
      if def and def.Type == 2 and def.ID == id then
        return "*11001"
      end
    end
  end
  return str
end

local itemdef = Class("itemdef")

function itemdef:Init(ptr)
  self._cptr = ptr
end

function itemdef:parseObj(modpkg, jstab, filename, type, itemname)
  local mod = modpkg._cptr
  local itemId, copyid, id = -1, -1, -1
  local isIdNeedPersistent = false
  if jstab.property then
    local data = jstab.property
    local iOrignID = 0
    if data.id then
      id = data.id
      itemId = id
    end
    if data.copyid then
      copyid = data.copyid
      itemId = copyid
    end
    if data.orignid then
      iOrignID = data.orignid
    end
    if id >= USER_MOD_NEWID_BASE and iOrignID <= 0 then
      iOrignID = id
    end
    if itemId ~= -1 then
      local _cptr = GameMod:createItemDef(itemId)
      if not _cptr then
        return false
      end
      self._cptr = _cptr
      self._cptr.ID = itemId
      if jstab.mod_desc then
        self._cptr.ModDescInfo.version = jstab.mod_desc.version
        self._cptr.ModDescInfo.author = jstab.mod_desc.author
        self._cptr.ModDescInfo.uuid = jstab.mod_desc.uuid
        self._cptr.ModDescInfo.filename = jstab.mod_desc.filename
      else
        self._cptr.ModDescInfo.version = "1"
        self._cptr.ModDescInfo.filename = filename
        self._cptr.ModDescInfo.uuid = mod:getUUID()
        self._cptr.ModDescInfo.author = tostring(mod:GetAuthorUin())
      end
      if 12226 <= copyid and copyid <= 12230 then
        self._cptr.TriggerType = ITEM_TYPE_EQUIP
      end
      if self._cptr.Type == 1 then
        return false
      end
      self._cptr.iOrignID = iOrignID
      if copyid ~= -1 then
        if id ~= -1 and mod:getUUID() == ModMgr:getUserDefaultModUUID() then
          self._cptr.ID = id
          ModMgr:setUserModAllocatedId(self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename, id)
        elseif mod:isExportMod() and mod:getIsCCModType(4) then
          self._cptr.ID = mod:getLibModIdByKey(3, self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename)
        else
          self._cptr.ID = ModMgr:getAllocateId(self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename, 3, mod, type)
          if mod:getUUID() == ModMgr:getUserDefaultModUUID() then
            isIdNeedPersistent = true
          end
          ModMgr:setItemForeignAndInnerId(iOrignID, self._cptr.ID, mod)
        end
        self._cptr.CreateType = 5
      end
    end
    if data.name then
      self._cptr.Name = data.name
    end
    self._cptr.EnglishName = data.english_name or filename
    if data.copyid then
      self._cptr.CopyID = data.copyid
    end
    if data.describe then
      self._cptr.Desc = data.describe
    end
    self._cptr.iPackID = 0
    local lang = get_game_lang()
    if data.multilangname then
      local jsonText = data.multilangname
      local showtxt = GetClientInfo():parseTextFromLanguageJson(jsonText, lang) or ""
      self._cptr.MultiLangName = jsonText
      self._cptr.Name = showtxt
    end
    local itemName = itemname .. "property_name"
    self._cptr.Name = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, itemName, self._cptr.Name, data.multilangname or "")
    if data.multilangdesc then
      local jsonText = data.multilangdesc
      local showtxt = GetClientInfo():parseTextFromLanguageJson(jsonText, lang) or ""
      self._cptr.MultiLangDesc = jsonText
      self._cptr.Desc = showtxt
    end
    local itemDesc = itemname .. "property_describe"
    self._cptr.Desc = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, itemDesc, self._cptr.Desc, data.multilangdesc or "")
    if data.model then
      self._cptr.Model = checkItemID(data.model)
    end
    if data.model_type then
      self._cptr.MeshType = data.model_type
    end
    if data.icon then
      self._cptr.Icon = checkItemID(data.icon)
    end
    if data.custommodel then
      self._cptr.Model = data.custommodel
      self._cptr.Icon = "customitem"
      self._cptr.MeshType = CUSTOM_GEN_MESH
      mod:parseCustomModelLogic(type, 0, data.custommodel, self._cptr.EnglishName)
    end
    if data.fullycustommodel then
      self._cptr.Model = data.fullycustommodel
      self._cptr.Icon = "fullycustomitem"
      self._cptr.MeshType = FULLY_CUSTOM_GEN_MESH
      mod:parseCustomModelLogic(type, 2, data.fullycustommodel, self._cptr.EnglishName)
    end
    if data.importcustommodel then
      self._cptr.Model = data.importcustommodel
      self._cptr.Icon = "importcustommodel"
      self._cptr.MeshType = IMPORT_MODEL_GEN_MESH
      mod:parseCustomModelLogic(type, 3, data.importcustommodel, self._cptr.EnglishName)
    end
    if data.texture then
      self._cptr.Texture = data.texture
    end
    if data.unlock_flag then
      self._cptr.UnlockFlag = data.unlock_flag
    end
    if data.stack_max then
      self._cptr.StackMax = data.stack_max
    end
    if data.texture_id then
      self._cptr.TextureID = data.texture_id
    end
    if data.cooldown then
      self._cptr.CoolDown = data.cooldown
    end
    self._cptr.IsDefTool = data.define_tool or false
    self._cptr.IsDefProjectile = data.define_projectile or false
    self._cptr.IsDefFood = data.define_food or false
    self._cptr.IsDefGun = data.define_gun or false
    local deftype = self._cptr.Type
    if deftype == ITEM_TYPE_TOOL or deftype == ITEM_TYPE_BOW or deftype == ITEM_TYPE_PROJECTILE or deftype == ITEM_TYPE_EQUIP or deftype == ITEM_TYPE_TOOL_PROJECTILE then
      local toolId = -1
      if data.copy_toolid then
        toolId = data.copy_toolid
      elseif copyid ~= -1 then
        toolId = data.copyid
      else
        toolId = self._cptr.ID
      end
      self:parseToolsObj(toolId, self._cptr.ID, data, mod)
    end
    if deftype == ITEM_TYPE_PROJECTILE or deftype == ITEM_TYPE_TOOL_PROJECTILE then
      local projectileId = -1
      if data.copy_projectileid then
        projectileId = data.copy_projectileid
      elseif copyid ~= -1 then
        projectileId = data.copyid
      else
        projectileId = self._cptr.ID
      end
      self:parseProjectileObj(projectileId, self._cptr.ID, self._cptr.Model, data, mod)
      if jstab.PhysicsActor then
        local actorid = -1
        if copyid ~= -1 then
          actorid = data.copyid
        else
          actorid = self._cptr.ID
        end
        self:parsePhysicsActorObj(actorid, self._cptr.ID, jstab.PhysicsActor, mod)
      end
    end
    if deftype == ITEM_TYPE_FOOD then
      local foodId = -1
      if data.copy_foodid then
        foodId = data.copy_foodid
      elseif copyid ~= -1 then
        foodId = data.copyid
      else
        foodId = self._cptr.ID
      end
      self:parseFoodObj(foodId, self._cptr.ID, data, mod)
    end
    if deftype == ITEM_TYPE_GUN then
      local gunId = -1
      if data.copy_gunid then
        gunId = data.copy_gunid
      elseif data.gun_type then
        gunId = data.gun_type
      elseif copyid ~= -1 then
        gunId = data.copyid
      else
        gunId = self._cptr.ID
      end
      self:parseGunObj(gunId, self._cptr.ID, data, mod)
    end
    if deftype == ITEM_TYPE_PACK then
      if data.packid then
        self._cptr.iPackID = data.packid
      end
      self:parsePackGiftObj(data, filename, self._cptr.ID, mod)
    end
    if deftype == ITEM_TYPE_EQUIP and jstab.equipdef then
      self:parseEquipObj(jstab.equipdef, self._cptr.ID, self._cptr.EnglishName, mod)
    end
    if jstab.itemskills then
      modpkg.ItemSkills[self._cptr.ID] = copy_table(jstab.itemskills)
    end
    if jstab.foreign_ids then
      for k, v in pairs(jstab.foreign_ids) do
        if v.id and v.key and v.key ~= "" then
          self._cptr:setForeignId2Key(v.id, v.key)
        end
      end
    end
    if isIdNeedPersistent and jstab.property then
      jstab.property.id = self._cptr.ID
      local path = LuaInterface:getStdioRoot() .. mod:getModDir() .. "/behavior/item/" .. filename .. ".json"
      local file = io.open(path, "w+")
      if file then
        local content = table2json(jstab)
        if content and content ~= "" then
          file:write(content)
        end
        file:close()
      end
    end
    return true
  end
end

function itemdef:parseToolsObjAttr(jstab, itemToolDef)
  if jstab.tool_type then
    itemToolDef.Type = jstab.tool_type
  end
  if jstab.tool_attacktype then
    itemToolDef.AttackType = jstab.tool_attacktype
  end
  if jstab.tool_level then
    itemToolDef.Level = jstab.tool_level
  end
  if jstab.tool_efficient then
    itemToolDef.Efficiency = jstab.tool_efficient
  end
  if jstab.tool_duration then
    itemToolDef.Duration = jstab.tool_duration
  end
  if jstab.tool_repareid1 then
    itemToolDef.RepairId[0] = jstab.tool_repareid1
  end
  if jstab.tool_repare_amount1 then
    itemToolDef.RepairAmount[0] = jstab.tool_repare_amount1
  end
  if jstab.collect_consume then
    itemToolDef.CollectDuration = jstab.collect_consume
  end
  if jstab.attack_consume then
    itemToolDef.AtkDuration = jstab.attack_consume
  end
  if jstab.attack then
    if itemToolDef.AttackType == 0 then
      itemToolDef.Attacks[0] = jstab.attack
    else
      itemToolDef.Attacks[1] = jstab.attack
    end
  end
  if jstab.consume_itemid then
    itemToolDef.ConsumeID = jstab.consume_itemid
  end
  if jstab.attackMagic then
    itemToolDef.Attacks[9] = jstab.attackMagic
  end
  if jstab.attackWither then
    itemToolDef.Attacks[6] = jstab.attackWither
  end
  if jstab.attackFire then
    itemToolDef.Attacks[4] = jstab.attackFire
  end
  if jstab.attackPoison then
    itemToolDef.Attacks[5] = jstab.attackPoison
  end
  if jstab.attackIce then
    itemToolDef.Attacks[8] = jstab.attackIce
  end
  itemToolDef.ConsumeCount = jstab.consume_count or 1
  if jstab.accumulate_time then
    itemToolDef.AccumulatorTime = jstab.accumulate_time
  end
  if jstab.speed_add then
    itemToolDef.SpeedAdd = jstab.speed_add
  end
  if jstab.can_throw ~= nil then
    itemToolDef.CanThrow = jstab.can_throw
  end
  if jstab.accumulator_type then
    itemToolDef.AccumulatorType = jstab.accumulator_type
  end
  if jstab.EquipArmorPhysical then
    itemToolDef.Armors[3] = jstab.EquipArmorPhysical
  end
  if jstab.EquipArmorPunch then
    itemToolDef.Armors[0] = jstab.EquipArmorPunch
  end
  if jstab.EquipArmorRange then
    itemToolDef.Armors[1] = jstab.EquipArmorRange
  end
  if jstab.EquipArmorExplosion then
    itemToolDef.Armors[2] = jstab.EquipArmorExplosion
  end
  if jstab.EquipArmorMagic then
    itemToolDef.Armors[9] = jstab.EquipArmorMagic
  end
  if jstab.EquipArmorBurn then
    itemToolDef.Armors[4] = jstab.EquipArmorBurn
  end
  if jstab.EquipArmorToxin then
    itemToolDef.Armors[5] = jstab.EquipArmorToxin
  end
  if jstab.EquipArmorChaos then
    itemToolDef.Armors[6] = jstab.EquipArmorChaos
  end
end

function itemdef:parseToolsObj(toolid, itemid, jstab, mod)
  local itemToolDef = GameMod:createToolDef(toolid)
  if not itemToolDef then
    return
  end
  itemToolDef.ID = itemid
  self:parseToolsObjAttr(jstab, itemToolDef)
  mod:addToolDef(itemToolDef)
end

function itemdef:parseProjectileAttr(jstab, model, projectileDef)
  if model and model ~= "" then
    local ret = string.find(model, "*")
    if ret then
      projectileDef.Model = string.sub(model, ret + 1)
    end
  end
  if jstab.attack_type then
    projectileDef.AttackType = jstab.attack_type
  end
  if jstab.damage_type then
    projectileDef.DamageType = jstab.damage_type
  end
  if jstab.gravity then
    projectileDef.Gravity = jstab.gravity
  end
  if jstab.locomotion_type then
    projectileDef.LocomotionType = jstab.locomotion_type
  end
  if jstab.speed_init then
    projectileDef.InitSpeed = jstab.speed_init
  end
  if jstab.speed_decay then
    projectileDef.SpeedDecay = jstab.speed_decay
  end
  if jstab.trigger_delay then
    projectileDef.TriggerDelay = jstab.trigger_delay
  end
  if jstab.pickable ~= nil then
    projectileDef.Pickable = jstab.pickable
  end
  if jstab.trigger_condition then
    projectileDef.TriggerCondition = jstab.trigger_condition
  end
  if jstab.trigger_bound then
    projectileDef.Bounds = jstab.trigger_bound
  end
  if jstab.projectile_attack then
    projectileDef.AttackValue = jstab.projectile_attack
  end
  if jstab.projectile_buff_id then
    projectileDef.BuffId = jstab.projectile_buff_id
  end
  if jstab.projectile_buff_level then
    projectileDef.BuffLevel = jstab.projectile_buff_level
  end
  if jstab.projectile_model then
    projectileDef.Model = jstab.projectile_model
  end
  if jstab.projectile_model_rid then
    projectileDef.ModelRelevantID = jstab.projectile_model_rid
  end
  if jstab["break"] ~= nil then
    projectileDef.Break = jstab["break"]
  end
end

function itemdef:parseProjectileObj(projectileId, itemid, model, jstab, mod)
  local projectileDef = GameMod:createProjectileDef(projectileId)
  if not projectileDef then
    return
  end
  projectileDef.ID = itemid
  self:parseProjectileAttr(jstab, model, projectileDef)
  mod:addProjectileDef(projectileDef)
end

function itemdef:parsePhysicsActorAttr(jstab, physisdef)
  if jstab.ActorType then
    physisdef.ActorType = jstab.ActorType
  end
  if jstab.AngularDrag then
    physisdef.AngularDrag = jstab.AngularDrag
  end
  if jstab.Center then
    physisdef.Center = jstab.Center
  end
  if jstab.Drag then
    physisdef.Drag = jstab.Drag
  end
  if jstab.FreezePositionX then
    physisdef.FreezePositionX = jstab.FreezePositionX
  end
  if jstab.FreezePositionY then
    physisdef.FreezePositionY = jstab.FreezePositionY
  end
  if jstab.FreezePositionZ then
    physisdef.FreezePositionZ = jstab.FreezePositionZ
  end
  if jstab.FreezeRotationX then
    physisdef.FreezeRotationX = jstab.FreezeRotationX
  end
  if jstab.FreezeRotationY then
    physisdef.FreezeRotationY = jstab.FreezeRotationY
  end
  if jstab.FreezeRotationZ then
    physisdef.FreezeRotationZ = jstab.FreezeRotationZ
  end
  if jstab.Mass then
    physisdef.Mass = jstab.Mass
  end
  if jstab.MaterialID then
    physisdef.MaterialID = jstab.MaterialID
  end
  if jstab.ShapeID then
    physisdef.ShapeID = jstab.ShapeID
  end
  if jstab.ShapeVal1 then
    physisdef.ShapeVal1 = jstab.ShapeVal1
  end
  if jstab.ShapeVal2 then
    physisdef.ShapeVal2 = jstab.ShapeVal2
  end
  if jstab.ShapeVal3 then
    physisdef.ShapeVal3 = jstab.ShapeVal3
  end
  if jstab.EditType then
    physisdef.EditType = jstab.EditType
  end
  if jstab.UseGravity then
    physisdef.UseGravity = jstab.UseGravity
  end
  if jstab.ModelScale then
    physisdef.ModelScale = jstab.ModelScale
  end
end

function itemdef:parsePhysicsActorObj(actorid, itemid, jstab, mod)
  local physisdef = GameMod:createPhysicsActorDef(actorid)
  if not physisdef then
    return
  end
  physisdef.ActorID = itemid
  self:parsePhysicsActorAttr(jstab, physisdef)
  mod:addPhysicsActorDef(physisdef)
end

function itemdef:parseFoodAttr(jstab, fooddef)
  if jstab.use_time then
    fooddef.UseTime = jstab.use_time
  end
  if jstab.add_food then
    fooddef.AddFood = jstab.add_food
  end
  if jstab.add_foodstate then
    fooddef.AddFoodSat = jstab.add_foodstate
  end
  if jstab.heal_actor then
    fooddef.HealAmount = jstab.heal_actor
  end
  if jstab.heal_animal then
    fooddef.HealAnimal = jstab.heal_animal
  end
  if jstab.buff_id1 then
    fooddef.BuffID[0] = jstab.buff_id1
  end
  if jstab.buff_level1 then
    fooddef.BuffLevel[0] = jstab.buff_level1
  end
  if jstab.buff_prop1 then
    fooddef.BuffOdds[0] = jstab.buff_prop1
  end
  if jstab.container_id then
    fooddef.Container = jstab.container_id
  end
  if jstab.heal_stamina then
    fooddef.HealStamina = jstab.heal_stamina
  end
end

function itemdef:parseFoodObj(foodid, itemid, jstab, mod)
  local fooddef = GameMod:createFoodDef(foodid)
  if not fooddef then
    return
  end
  fooddef.ID = itemid
  self:parseFoodAttr(jstab, fooddef)
  mod:addFoodDef(fooddef)
end

function itemdef:parseGunAttr(jstab, gundef)
  if jstab.gun_attack then
    gundef.Attack = jstab.gun_attack
  end
  if jstab.fire_interval then
    gundef.FireInterval = jstab.fire_interval
  end
  if jstab.continuous_fire then
    if type(jstab.continuous_fire) == "boolean" then
      gundef.ContinuousFire = jstab.continuous_fire and 1 or 0
    else
      gundef.ContinuousFire = jstab.continuous_fire
    end
  end
  if jstab.need_bullet then
    if type(jstab.need_bullet) == "boolean" then
      gundef.NeedBullet = jstab.need_bullet and 1 or 0
    else
      gundef.NeedBullet = jstab.need_bullet
    end
  end
  if jstab.magazines then
    gundef.Magazines = jstab.magazines
  end
  if jstab.reload_time then
    gundef.ReloadTime = jstab.reload_time
  end
  if jstab.weight then
    gundef.Weight = jstab.weight
  end
  if jstab.bullet_id then
    gundef.BulletID = jstab.bullet_id
  end
  if jstab.bulletid_filename then
    gundef.BulletFileName = jstab.bulletid_filename
  end
  if jstab.idle_animfps then
    gundef.IdleAnimFps = jstab.idle_animfps
  end
  if jstab.shoot_animfps then
    gundef.ShootAnimFps = jstab.shoot_animfps
  end
  if jstab.reload_animfps then
    gundef.ReloadAnimFps = jstab.reload_animfps
  end
  if jstab.draw_animfps then
    gundef.DrawAnimFps = jstab.draw_animfps
  end
  if jstab.aimshoot_animFps then
    gundef.AimShootAnimFps = jstab.aimshoot_animFps
  end
  if jstab.idle_animtps then
    gundef.IdleAnimTps = jstab.idle_animtps
  end
  if jstab.shoot_animtps then
    gundef.ShootAnimTps = jstab.shoot_animtps
  end
  if jstab.reload_animtps then
    gundef.ReloadAnimTps = jstab.reload_animtps
  end
  if jstab.gun_speed_add then
    gundef.SpeedAdd = jstab.gun_speed_add
  end
end

function itemdef:parseGunObj(gunid, itemid, jstab, mod)
  local gundef = GameMod:createGunDef(gunid)
  if not gundef then
    return false
  end
  gundef.ID = itemid
  self:parseGunAttr(jstab, gundef)
  mod:addGunDef(gundef)
end

function itemdef:parsePackGiftAttr(jstab, giftdef)
  giftdef.iPackID = jstab.iPackID
  giftdef.iPackType = jstab.iPackType or 0
  giftdef.iMaxOpenNum = jstab.iMaxOpenNum or 1
  giftdef.iRepeat = jstab.iRepeat or 0
  giftdef.iNeedCostItem = jstab.iNeedCostItem or 0
  giftdef.iCostItemInfo = jstab.iCostItemInfo or 0
  giftdef:clearPackItem()
  if jstab.packItemList then
    local iret = 0
    for i = 1, #jstab.packItemList do
      local v = jstab.packItemList[i]
      if v.iItemInfo and 0 < v.iItemInfo then
        iret = iret + (v.iRatio or 0)
      end
    end
    local ibet = iret <= 100 and 100 or 1
    for i = 1, #jstab.packItemList do
      local v = jstab.packItemList[i]
      if v.iItemInfo and 0 < v.iItemInfo then
        giftdef:pushPackItemDef(v.iItemInfo, (v.iRatio or 0) * ibet)
      end
    end
  end
end

function itemdef:parsePackGiftObj(jstab, filename, itemid, mod)
  if not jstab.iPackID then
    return false
  end
  local giftdef = GameMod:createPackGiftDef(0)
  if not giftdef then
    return false
  end
  self:parsePackGiftAttr(jstab, giftdef)
  mod:addPackGiftDef(itemid, giftdef)
end

function itemdef:parseEquipAttr(jstab, equipdef, mod, englishname)
  equipdef.nPartCount = 0
  equipdef.nSlotType = 8
  if jstab.slottype then
    equipdef.nSlotType = jstab.slottype
  end
  local RelevantID = 0
  local Model = ""
  local MeshType = 0
  if jstab.partdefs then
    for k, v in pairs(jstab.partdefs) do
      local ix = equipdef.nPartCount
      equipdef.partDef[ix].nAnchorID = v.anchorid
      equipdef.partDef[ix].RelevantID = v.relevantid
      RelevantID = v.relevantid
      equipdef.partDef[ix].x = v.posx
      equipdef.partDef[ix].y = v.posy
      equipdef.partDef[ix].z = v.posz
      equipdef.partDef[ix].yaw = v.yaw
      equipdef.partDef[ix].pitch = v.pitch
      equipdef.partDef[ix].roll = v.roll
      equipdef.partDef[ix].scaleX = v.scalex
      equipdef.partDef[ix].scaleY = v.scaley
      equipdef.partDef[ix].scaleZ = v.scalez
      equipdef.partDef[ix].MeshType = v.meshtype
      MeshType = v.meshtype
      equipdef.partDef[ix].Model = v.custommodel
      Model = v.custommodel
      equipdef.partDef[ix].resClass = v.resClass
      if RelevantID == 0 and Model ~= "" then
        local modelType = -1
        if MeshType == FULLY_CUSTOM_GEN_MESH then
          modelType = 2
        elseif MeshType == IMPORT_MODEL_GEN_MESH then
          modelType = 3
        else
          modelType = 0
        end
        mod:parseCustomModelLogic(0, modelType, Model, englishname)
      end
      equipdef.nPartCount = equipdef.nPartCount + 1
    end
  end
  local ix = 0
  for a = 1, 5 do
    if jstab.effinfo and jstab.effinfo[a] then
      equipdef.EffInfo[ix].CopyID = jstab.effinfo[a].copy_id or 0
      for i = 1, #jstab.effinfo[a].values do
        if i <= 5 then
          equipdef.EffInfo[ix].Value[i - 1] = jstab.effinfo[a].values[i]
        end
      end
    else
      equipdef.EffInfo[ix].CopyID = 0
    end
    ix = ix + 1
  end
end

function itemdef:parseEquipObj(jstab, itemid, englishname, mod)
  local equipdef = GameMod:createItemEquipDef(itemid)
  if not equipdef then
    return false
  end
  self:parseEquipAttr(jstab, equipdef, mod, englishname)
  mod:addItemEquipDef(itemid, equipdef)
end

function itemdef:setPackGiftInfo(jsonstr)
  if self._cptr == nil then
    return
  end
  self._cptr.iPackType = 0
  self._cptr.iMaxOpenNum = 1
  self._cptr.iRepeat = 0
  self._cptr.iNeedCostItem = 0
  self._cptr.iCostItemInfo = 0
  self._cptr:clearPackItem()
  local jstab = json2table(jsonstr)
  if jstab.property then
    local data = jstab.property
    if data.iPackType then
      self._cptr.iPackType = data.iPackType
    end
    if data.iMaxOpenNum then
      self._cptr.iMaxOpenNum = data.iMaxOpenNum
    end
    if data.iRepeat then
      self._cptr.iRepeat = data.iRepeat
    end
    if data.iNeedCostItem then
      self._cptr.iNeedCostItem = data.iNeedCostItem
    end
    if data.iCostItemInfo then
      self._cptr.iCostItemInfo = data.iCostItemInfo
    end
    if data.packItemList then
      local iret = 0
      for i = 1, #data.packItemList do
        local v = data.packItemList[i]
        if v.iItemInfo and 0 < v.iItemInfo then
          iret = iret + (v.iRatio or 0)
        end
      end
      local ibet = iret <= 100 and 100 or 1
      for i = 1, #data.packItemList do
        local v = data.packItemList[i]
        if v.iItemInfo and 0 < v.iItemInfo then
          self._cptr:pushPackItemDef(v.iItemInfo, (v.iRatio or 0) * ibet)
        end
      end
    end
  end
end

function itemdef:UpdateEditAttr(cptr, mod, jstab, type, isnewplugin)
  if not cptr or not mod then
    return
  end
  self._cptr = cptr
  local data = jstab.property
  if not data then
    return
  end
  if data.name then
    self._cptr.Name = data.name
  end
  if data.describe then
    self._cptr.Desc = data.describe
  end
  self._cptr.iPackID = 0
  local lang = AccountManager:getArchiveLang()
  if jstab.multilangname then
    local jsonText = jstab.multilangname
    local showtxt = GetClientInfo():parseTextFromLanguageJson(jsonText, lang) or ""
    self._cptr.MultiLangName = jsonText
    self._cptr.Name = showtxt
  end
  if jstab.multilangdesc then
    local jsonText = jstab.multilangdesc
    local showtxt = GetClientInfo():parseTextFromLanguageJson(jsonText, lang) or ""
    self._cptr.MultiLangDesc = jsonText
    self._cptr.Desc = showtxt
  end
  if data.model then
    self._cptr.Model = checkItemID(data.model)
  end
  if data.model_type then
    self._cptr.MeshType = data.model_type
  end
  if data.icon then
    self._cptr.Icon = checkItemID(data.icon)
  end
  local modeltype = -1
  if data.custommodel then
    self._cptr.Model = data.custommodel
    self._cptr.Icon = "customitem"
    self._cptr.MeshType = CUSTOM_GEN_MESH
    mod:parseCustomModelLogic(type, 0, data.custommodel, self._cptr.EnglishName)
    modeltype = 1
  end
  if data.fullycustommodel then
    self._cptr.Model = data.fullycustommodel
    self._cptr.Icon = "fullycustomitem"
    self._cptr.MeshType = FULLY_CUSTOM_GEN_MESH
    mod:parseCustomModelLogic(type, 2, data.fullycustommodel, self._cptr.EnglishName)
    modeltype = 2
  end
  if data.importcustommodel then
    self._cptr.Model = data.importcustommodel
    self._cptr.Icon = "importcustommodel"
    self._cptr.MeshType = IMPORT_MODEL_GEN_MESH
    mod:parseCustomModelLogic(type, 3, data.importcustommodel, self._cptr.EnglishName)
    modeltype = 3
  end
  if 0 < modeltype then
    local owid = CurWorld and CurWorld:getOWID() or 0
    mod:dynamicLoadCustomModel(owid, 0, modeltype, self._cptr.Model)
  end
  if data.texture then
    self._cptr.Texture = data.texture
  end
  if data.unlock_flag then
    self._cptr.UnlockFlag = data.unlock_flag
  end
  if data.stack_max then
    self._cptr.StackMax = data.stack_max
  end
  if data.texture_id then
    self._cptr.TextureID = data.texture_id
  end
  if data.cooldown then
    self._cptr.CoolDown = data.cooldown
  end
  self._cptr.IsDefTool = data.define_tool or false
  self._cptr.IsDefProjectile = data.define_projectile or false
  self._cptr.IsDefFood = data.define_food or false
  self._cptr.IsDefGun = data.define_gun or false
  local deftype = self._cptr.Type
  if deftype == ITEM_TYPE_TOOL or deftype == ITEM_TYPE_BOW or deftype == ITEM_TYPE_PROJECTILE or deftype == ITEM_TYPE_EQUIP or deftype == ITEM_TYPE_TOOL_PROJECTILE then
    local toolsdef = mod:GetToolDefById(self._cptr.ID)
    if toolsdef then
      self:parseToolsObjAttr(data, toolsdef)
    end
  end
  if deftype == ITEM_TYPE_PROJECTILE or deftype == ITEM_TYPE_TOOL_PROJECTILE then
    local projectileObj = mod:GetProjectileDefById(self._cptr.ID)
    if projectileObj then
      self:parseProjectileAttr(data, self._cptr.Model, projectileObj)
    end
    if jstab.PhysicsActor then
      local projectileActor = mod:GetPhysicsActorDefById(self._cptr.ID)
      if projectileActor then
        self:parsePhysicsActorAttr(jstab.PhysicsActor, projectileActor)
      end
    end
  end
  if deftype == ITEM_TYPE_FOOD then
    local fooddef = mod:GetFoodDefById(self._cptr.ID)
    if fooddef then
      self:parseFoodAttr(data, fooddef)
    end
  end
  if deftype == ITEM_TYPE_GUN then
    local gundef = mod:GetGunDefById(self._cptr.ID)
    if gundef then
      self:parseGunAttr(data, gundef)
    end
  end
  if deftype == ITEM_TYPE_PACK then
    if data.packid then
      self._cptr.iPackID = data.packid
    end
    local giftdef = mod:GetPackGiftDefById(self._cptr.ID)
    if giftdef then
      self:parsePackGiftAttr(data, giftdef)
    end
  end
  if deftype == ITEM_TYPE_EQUIP and jstab.equipdef then
    if data.packid then
      self._cptr.iPackID = data.packid
    end
    local equipdef = mod:GetItemEquipDefById(self._cptr.ID)
    if equipdef then
      self:parseEquipAttr(jstab.equipdef, equipdef, mod, self._cptr.EnglishName)
    end
  end
  if jstab.itemskills then
    mod.ItemSkills[self._cptr.ID] = copy_table(jstab.itemskills)
  end
end
