local monsterdef = Class("monsterdef")

function monsterdef:Init()
end

function monsterdef:parseObj(modpkg, jstab, filename, itype, actorname)
  local mod = modpkg._cptr
  local actorid, copyid, id = -1, -1, -1
  local isIdNeedPersistent = false
  self._cptr = nil
  if jstab.property then
    local data = jstab.property
    if data.id then
      id = data.id
      actorid = id
    end
    if data.copyid then
      copyid = modpkg:checkActorCopyID(data.copyid)
      actorid = copyid
    end
    if actorid ~= -1 then
      local _cptr = GameMod:createMonsterDef(actorid)
      if not _cptr then
        return false
      end
      self._cptr = _cptr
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
      if copyid ~= -1 then
        self._cptr.IsPlayerCustom = true
        ModMgr:setNpcShopRealId(self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename, actorid)
        if id ~= -1 and mod:getUUID() == ModMgr:getUserDefaultModUUID() then
          self._cptr.ID = id
          ModMgr:setUserModAllocatedId(self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename, id)
        elseif mod:isExportMod() and mod:getIsCCModType(4) then
          if id >= USER_MOD_NEWID_BASE then
            self._cptr.ID = mod:getLibModIdByKey(CustomMonster, self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename)
          else
            self._cptr.ID = id
          end
        else
          self._cptr.ID = ModMgr:getAllocateId(self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename, CustomMonster, mod, itype)
          if mod:getUUID() == ModMgr:getUserDefaultModUUID() then
            isIdNeedPersistent = true
          end
        end
      end
    else
      return false
    end
    self._cptr.EnglishName = data.english_name or filename
    self:parseMosterAttr(data, itype, modpkg, actorname, false)
  end
  local AICompatible = {
    fish_attack = 3,
    fish_beg = 3,
    rand_swim = 3,
    wizard_fly = 8,
    wizard_attack = 8,
    wizard_projectile_attack = 8
  }
  if jstab.set_ai then
    self:parseAI(modpkg, self._cptr.ID, jstab.set_ai)
    for s, v in pairs(jstab.set_ai) do
      if type(v) == "table" and AICompatible[v.name] then
        self._cptr.Type = AICompatible[v.name]
        break
      end
    end
  end
  if jstab.avatarInfo then
    mod:setModAvatarInfo(self._cptr.ID, table2json(jstab.avatarInfo))
  end
  if jstab.foreign_ids then
    local tab = {}
    for k, v in pairs(jstab.foreign_ids) do
      tab[v.id] = v.key
      self._cptr:setForeignId2Key(v.id, v.key)
    end
  end
  if isIdNeedPersistent and isIdNeedPersistent and jstab.property then
    jstab.property.id = self._cptr.ID
    local path = LuaInterface:getStdioRoot() .. mod:getModDir() .. "/behavior/actor/" .. filename .. ".json"
    local file = io.open(path, "w+")
    if file then
      local content = table2json(jstab)
      if content and content ~= "" then
        file:write(content)
      end
      file:close()
    end
  end
  self._cptr.gamemod = mod
  return true
end

function monsterdef:parseMosterAttr(data, itype, modpkg, actorname, dynamicLoadModel)
  local copyid = -1
  if data.copyid then
    copyid = modpkg:checkActorCopyID(data.copyid)
  end
  if data.copyid then
    self._cptr.CopyID = data.copyid
  end
  if data.life then
    self._cptr.Life = data.life
  end
  if data.speed then
    self._cptr.Speed = data.speed
  end
  if data.name then
    self._cptr.Name = data.name
  end
  if data.type then
    self._cptr.Type = data.type
  end
  if data.nature then
    self._cptr.Nature = data.nature
  end
  if data.tick_period then
    self._cptr.TickPeriod = data.tick_period
  end
  if data.attack_type then
    self._cptr.AttackType = data.attack_type
  end
  if data.attack and (self._cptr.AttackType == 0 or self._cptr.AttackType == 1) then
    self._cptr.Attacks[self._cptr.AttackType] = data.attack
  end
  if data.attack_distance then
    self._cptr.AttackDistance = data.attack_distance
  end
  if data.attack_animticks then
    self._cptr.AttackAnimTicks = data.attack_animticks
  end
  if data.attack_fire then
    self._cptr.Attacks[4] = data.attack_fire
  end
  if data.attack_poison then
    self._cptr.Attacks[5] = data.attack_poison
  end
  if data.attack_wither then
    self._cptr.Attacks[6] = data.attack_wither
  end
  if data.armor_punch then
    self._cptr.Armors[0] = data.armor_punch
  end
  if data.armor_range then
    self._cptr.Armors[1] = data.armor_range
  end
  if data.armor_magic then
    self._cptr.Armors[9] = data.armor_magic
  end
  if data.view_distance then
    self._cptr.ViewDistance = data.view_distance
  end
  if data.reple_res then
    self._cptr.RepelRes = data.reple_res
  end
  if data.spawn_maxlight then
    self._cptr.SpawnMaxLight = data.spawn_maxlight
  end
  if data.spawn_sunlight then
    self._cptr.SpawnSunLight = data.spawn_sunlight
  end
  if data.spawn_min_height then
    self._cptr.SpawnMinHeight = data.spawn_min_height
  end
  if data.spawn_max_height then
    self._cptr.SpawnMaxHeight = data.spawn_max_height
  end
  if data.pack_number then
    self._cptr.PackNum = data.pack_number
  end
  if data.mass then
    self._cptr.Mass = data.mass
  end
  if data.height then
    self._cptr.Height = data.height
  end
  if data.width then
    self._cptr.Width = data.width
  end
  if data.thickness then
    self._cptr.Thickness = data.thickness
  end
  if data.hit_height then
    self._cptr.HitHeight = data.hit_height
  end
  if data.hit_width then
    self._cptr.HitWidth = data.hit_width
  end
  if data.hit_thickness then
    self._cptr.HitThickness = data.hit_thickness
  end
  if data.drop_item1 then
    self._cptr.DropItem[0] = data.drop_item1
  end
  if data.drop_item2 then
    self._cptr.DropItem[1] = data.drop_item2
  end
  if data.drop_item3 then
    self._cptr.DropItem[2] = data.drop_item3
  end
  if data.drop_item_prob1 then
    self._cptr.DropItemOdds[0] = 100 * (data.drop_item_prob1 or 0)
  end
  if data.drop_item_prob2 then
    self._cptr.DropItemOdds[1] = 100 * (data.drop_item_prob2 or 0)
  end
  if data.drop_item_prob3 then
    self._cptr.DropItemOdds[2] = 100 * (data.drop_item_prob3 or 0)
  end
  if data.burn_drop_item then
    self._cptr.BurnDropItem = data.burn_drop_item
  end
  if data.burn_item_prob then
    self._cptr.BurnDropItemOdds = 100 * (data.burn_item_prob or 0)
  end
  if data.drop_exp then
    self._cptr.DropExp = data.drop_exp
  end
  if data.drop_exp_prob then
    self._cptr.DropExpOdds = 100 * (data.drop_exp_prob or 0)
  end
  if data.level_exp then
    self._cptr.LevelExp = data.level_exp
  end
  if data.avoid_water ~= nil then
    self._cptr.AvoidWater = data.avoid_water
  end
  if data.sun_hurt ~= nil then
    self._cptr.SunHurt = data.sun_hurt
  end
  if data.pass_closed_door ~= nil then
    self._cptr.CanPassClosedWoodenDoors = data.pass_closed_door
  end
  if data.path_hide then
    self._cptr.PathHide = data.path_hide
  end
  if data.has_avatar ~= nil then
    self._cptr.HasAvatar = data.has_avatar
  end
  if data.texture then
    self._cptr.Texture = "$" .. (data.texture or "")
  end
  if data.model_type then
    self._cptr.ModelType = data.model_type
  end
  if data.aiconfig_type then
    self._cptr.AIConfigType = data.aiconfig_type
  end
  local mod = modpkg._cptr
  if data.model then
    if self._cptr.ModelType == MONSTER_CUSTOM_MODEL or self._cptr.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
      self._cptr.Model = data.model
    else
      local isDownMap = false
      local suin = ""
      local worldDesc = ModMgr.m_CurWorldDesc
      if worldDesc then
        suin = "" .. worldDesc.realowneruin
        if worldDesc.realowneruin ~= worldDesc.owneruin then
          isDownMap = true
        end
      else
        worldDesc = AccountManager:getCurWorldDesc()
        if worldDesc then
          suin = "" .. worldDesc.realowneruin
          if worldDesc.realowneruin ~= worldDesc.owneruin then
            isDownMap = true
          end
        end
      end
      if IsRoomClient() or self._cptr.ModDescInfo.author == suin or isDownMap then
        self._cptr.Model = data.model
      else
        self._cptr.Model = modpkg:checkActorModel(data.model or "")
      end
    end
  end
  if self._cptr.ModelType == MONSTER_CUSTOM_MODEL or self._cptr.ModelType == MONSTER_FULLY_CUSTOM_MODEL or self._cptr.ModelType == MONSTER_IMPORT_MODEL then
    local modeltype = -1
    if self._cptr.ModelType == MONSTER_CUSTOM_MODEL then
      modeltype = 1
    elseif self._cptr.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
      modeltype = 2
    elseif self._cptr.ModelType == MONSTER_IMPORT_MODEL then
      modeltype = 3
    end
    mod:parseCustomModelLogic(itype, modeltype, self._cptr.Model, self._cptr.EnglishName)
    if dynamicLoadModel then
      local owid = CurWorld and CurWorld:getOWID() or 0
      mod:dynamicLoadCustomModel(owid, 0, modeltype, self._cptr.Model)
    end
  end
  if data.Effect then
    self._cptr.Effect = data.Effect
  end
  if data.TextureID then
    self._cptr.TextureID = data.TextureID
  end
  if data.InteractionFunction then
    self._cptr.InteractionFunction = data.interaction_function
  end
  if data.model_scale then
    self._cptr.ModelScale = data.model_scale
  end
  if type(data.icon) == "string" then
    self._cptr.Icon = data.icon
  end
  if data.active_atk ~= nil then
    self._cptr.ActiveAtk = data.active_atk
  end
  if data.kill_score then
    self._cptr.KillScore = data.kill_score
  end
  if data.team_id then
    self._cptr.TeamID = data.team_id
  end
  if data.desc then
    self._cptr.Desc = data.desc
  end
  if data.buff_id then
    self._cptr.BuffId = data.buff_id
  end
  if data.bag_num then
    self._cptr.BagNum = data.bag_num
  end
  if data.food then
    self._cptr.Food = data.food
  end
  if data.food_reduce then
    self._cptr.FoodReduce = data.food_reduce
  end
  if data.name_display ~= nil then
    self._cptr.NameDisPlay = data.name_display
  end
  if data.desc_display ~= nil then
    self._cptr.DescDisplay = data.desc_display
  end
  if data.dialogue then
    self._cptr.Dialogue = data.dialogue
  end
  if data.dshop_display ~= nil then
    self._cptr.DevShopDisPlay = data.dshop_display
  end
  if data.openstore_config ~= nil then
    self._cptr.OpenStoreConfig = data.openstore_config
  end
  if actorname then
    local actorName = actorname .. "property_dialogue"
    self._cptr.Dialogue = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, actorName, self._cptr.Dialogue)
  end
  if copyid ~= -1 and itype == PARSEMODTYPE_INGAME then
    local desc = data.desc or ""
    if mod:getIsDefDiscard(SubModType_Actor, self._cptr.ID, DefDisCardType_ALL) == false then
      self:addActorEgg(mod, desc, self._cptr.EnglishName, actorname)
    end
  end
  local lang = get_game_lang()
  if data.multilangname then
    local jsonText = data.multilangname
    local showtxt = GetClientInfo():parseTextFromLanguageJson(jsonText, lang) or ""
    self._cptr.MultiLangName = jsonText
    self._cptr.Name = showtxt
  end
  if actorname then
    local actor_name = actorname .. "property_name"
    self._cptr.Name = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, actor_name, self._cptr.Name, data.multilangname or "")
  end
  if data.multilangdesc then
    local jsonText = data.multilangdesc
    local showtxt = GetClientInfo():parseTextFromLanguageJson(jsonText, lang) or ""
    self._cptr.MultiLangDesc = jsonText
    self._cptr.Desc = showtxt
  end
  if actorname then
    local actor_Desc = actorname .. "property_desc"
    self._cptr.Desc = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, actor_Desc, self._cptr.Desc, data.multilangdesc or "")
  end
end

function monsterdef:parseAI(mod, ID, jstab)
  local jsonstr = table2json(jstab)
  if jsonstr ~= "" then
    mod:AddMonsterAiString(ID, jsonstr)
    mod.MonsterAIs[ID] = copy_table(jstab)
  end
end

function monsterdef:parseEggAttr(itemdef, desc, actorname)
  itemdef.Name = GetS(3673) .. self._cptr.Name
  if actorname then
    local actoregg_name = actorname .. "property_name"
    itemdef.Name = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, actoregg_name, itemdef.Name)
  end
  local type = math.floor(self._cptr.ModelType / 10000)
  if self._cptr.ModelType == MONSTER_NORMAL_MODEL or type == MONSTER_NORMAL_MODEL then
    local id = tonumber(self._cptr.Icon) or 0
    if id and 0 < id and DefMgr:isNpcTrade(id) then
      itemdef.Icon = "r" .. id
    else
      itemdef.Icon = "icon" .. self._cptr.Icon
      local path = "res/items/" .. itemdef.Icon .. ".png"
      if not gFunc_isStdioFileExist(path) and 0 < id and id < 10000 then
        local szIcon = "icon" .. 10000 + id
        path = "res/items/" .. szIcon .. ".png"
        if gFunc_isStdioFileExist(path) then
          itemdef.Icon = szIcon
        end
      end
    end
  elseif self._cptr.ModelType == MONSTER_CUSTOM_MODEL then
    itemdef.Model = self._cptr.Model
    itemdef.MeshType = CUSTOM_GEN_MESH
    itemdef.Icon = "customegg"
  elseif self._cptr.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
    itemdef.Model = self._cptr.Model
    itemdef.MeshType = FULLY_CUSTOM_GEN_MESH
    itemdef.Icon = "fullycustomegg"
  elseif self._cptr.ModelType == MONSTER_IMPORT_MODEL then
    itemdef.Model = self._cptr.Model
    itemdef.MeshType = IMPORT_MODEL_GEN_MESH
    itemdef.Icon = "importcustommodel"
  else
    local iconval = math.floor(self._cptr.ModelType % 10000)
    if type == MONSTER_SKIN_MODEL then
      local def = RoleSkinCsv:get(iconval)
      if def then
        itemdef.Icon = "r" .. def.Head
      end
    elseif type == MONSTER_HORSE_MODEL then
      local def = DefMgr:getStoreHorseByID(iconval)
      if def then
        itemdef.Icon = "@" .. def.HeadID
      end
    else
      itemdef.Icon = "r" .. iconval
    end
  end
  itemdef.Desc = desc
  if actorname then
    local actoregg_desc = actorname .. "property_desc"
    itemdef.Desc = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, actoregg_desc, itemdef.Desc)
  end
end

function monsterdef:addActorEgg(mod, desc, filename, actorname)
  local itemdef = GameMod:createItemDef(10124)
  if not itemdef then
    return false
  end
  itemdef.ID = ModMgr:getAllocateId(self._cptr.ModDescInfo.author, mod:getUUID(), filename, 3, mod, PARSEMODTYPE_INGAME)
  itemdef.CopyID = 10124
  self:parseEggAttr(itemdef, desc, actorname)
  itemdef.CreateType = 5
  itemdef.InvolvedID = self._cptr.ID
  itemdef.gamemod = mod
  mod:addItemDef(itemdef)
end

function monsterdef:UpdateEditAttr(cptr, mod, jstab, type, isnewplugin, actorname)
  if not cptr or not mod then
    return
  end
  self._cptr = cptr
  local data = jstab.property
  self:parseMosterAttr(data, type, mod, actorname, true)
  local findegg = false
  local icount = mod:GetItemDefSize()
  for i = 1, icount do
    local itemdef = mod:GetItemDefByIndex(i - 1)
    if itemdef and itemdef.InvolvedID == self._cptr.ID then
      self:parseEggAttr(itemdef, data.desc)
      findegg = true
      return
    end
  end
  if not findegg and self._cptr.CopyID > 0 then
    self:addActorEgg(mod._cptr, data.desc, self._cptr.EnglishName)
  end
  if jstab.avatarInfo then
    mod:setModAvatarInfo(self._cptr.ID, table2json(jstab.avatarInfo))
  end
end
