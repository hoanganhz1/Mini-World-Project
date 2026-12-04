local function checkBlockID(str)
  if str ~= "" and string.sub(str, 1, 1) == "*" then
    local id = tonumber(string.sub(str, 2)) or 0
    
    local num = DefMgr:getAntiCrackToLoadNum()
    for i = 1, num do
      local def = DefMgr:getAntiCrackToLoadDef(i - 1)
      if def and def.Type == 1 and def.ID == id then
        return "*101"
      end
    end
  end
  return str
end

local blockdef = Class("blockdef")

function blockdef:Init()
end

function blockdef:parseObj(modpkg, jstab, filename, type, blockname)
  local mod = modpkg._cptr
  local blockid, copyid, id = -1, -1, -1
  local isIdNeedPersistent = false
  if mod and jstab.geometry then
    mod:loadGeomFromJson(table2json(jstab.geometry))
  end
  local ModDescInfo = {}
  if jstab.property then
    local data = jstab.property
    if data.id then
      id = data.id
      blockid = id
    end
    if data.copyid then
      copyid = data.copyid
      blockid = copyid
    end
    if blockid == -100 and data.texture then
      mod:SetDestroyTexture("&" .. data.texture)
    end
    if blockid ~= -1 then
      local _cptr = GameMod:createBlockDef(blockid)
      if not _cptr then
        return false
      end
      self._cptr = _cptr
      if jstab.mod_desc then
        ModDescInfo.version = jstab.mod_desc.version
        ModDescInfo.author = jstab.mod_desc.author
        ModDescInfo.uuid = jstab.mod_desc.uuid
        ModDescInfo.filename = jstab.mod_desc.filename
      else
        ModDescInfo.version = "1"
        ModDescInfo.filename = filename
        ModDescInfo.uuid = mod:getUUID()
        ModDescInfo.author = tostring(mod:GetAuthorUin())
      end
      if copyid ~= -1 then
        mod:insertBlockFileName(filename)
        if id ~= -1 and mod:getUUID() == ModMgr:getUserDefaultModUUID() then
          self._cptr.ID = id
          ModMgr:setUserModAllocatedId(ModDescInfo.author, ModDescInfo.uuid, ModDescInfo.filename, id)
        elseif mod:isExportMod() and mod:getIsCCModType(4) then
          self._cptr.ID = mod:getLibModIdByKey(0, ModDescInfo.author, ModDescInfo.uuid, ModDescInfo.filename)
        else
          self._cptr.ID = ModMgr:getAllocateId(ModDescInfo.author, ModDescInfo.uuid, ModDescInfo.filename, 0, mod, type)
          if mod:getUUID() == ModMgr:getUserDefaultModUUID() then
            isIdNeedPersistent = true
          end
          if self._cptr.ID > 4096 then
            mod:SetBlockIdBeyond(true)
          else
            mod:SetBlockIdBeyond(false)
          end
        end
        self._cptr.CopyID = blockid
      end
      local itemtab = {}
      if jstab.item_property then
        itemtab = jstab.item_property
      elseif data.english_name then
        self._cptr.EnglishName = data.english_name
        if data.english_name == "" then
          return false
        end
        local path = mod:getModDir() .. "/behavior/item/" .. data.english_name .. ".json"
        local ret, content = ModMgr:readModJsonFileByPath(path, false)
        if ret then
          local tab = json2table(content)
          itemtab = tab.property
        end
      end
      local srcid = self:parseBlockItem(modpkg, itemtab, ModDescInfo, jstab.foreign_ids, blockname)
      local icondef = BlockDefCsv:get(srcid)
      if icondef then
        self._cptr.Height = icondef.Height
        self._cptr.Texture1 = icondef.Texture1
        self._cptr.Texture2 = icondef.Texture2
        self._cptr.Type = icondef.Type
        self._cptr.SrcID = srcid
      end
      local modelname = ""
      if itemtab.model and itemtab.model ~= "" then
        modelname = itemtab.model
      elseif itemtab.icon and itemtab.icon ~= "" then
        modelname = itemtab.icon
      end
      if modelname ~= "" then
        local tag1 = string.sub(modelname, 1, 1)
        local tag2 = tonumber(string.sub(modelname, 2))
        if tag1 == "*" and tag2 and tag2 ~= self._cptr.CopyID then
          local tmmode = BlockDefCsv:get(tag2)
          if tmmode then
            self._cptr.LightAtten = tmmode.LightAtten
            self._cptr.UseNeighborLight = tmmode.UseNeighborLight
          end
        end
      end
    end
    self:parseBlockAttr(data, mod, type, false)
    self._cptr.gamemod = mod
    if 0 < self._cptr.CopyID then
      self._cptr.TextureGroup = 0
    end
    if isIdNeedPersistent and jstab.property then
      jstab.property.id = self._cptr.ID
      local path = LuaInterface:getStdioRoot() .. mod:getModDir() .. "/behavior/block/" .. filename .. ".json"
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
  return false
end

function blockdef:parseBlockAttr(data, mod, type, dynamicLoadModel)
  if data.name then
    self._cptr.Name = data.name
  end
  if data.english_name then
    self._cptr.EnglishName = data.english_name
  end
  if data.type then
    self._cptr.Type = data.type
  end
  if data.anti_explode then
    self._cptr.AntiExplode = data.anti_explode
  end
  if data.sample_mode then
    self._cptr.SampleMode = data.sample_mode
  end
  if data.hardness then
    self._cptr.Hardness = data.hardness
  end
  if data.slipperiness then
    self._cptr.Slipperiness = data.slipperiness
  end
  if data.burn_speed then
    self._cptr.BurnSpeed = data.burn_speed
  end
  if data.cover_neighbor then
    self._cptr.CoverNeighbor = data.cover_neighbor
  end
  if data.click_collide then
    self._cptr.ClickCollide = data.click_collide
  end
  if data.move_collide then
    self._cptr.MoveCollide = data.move_collide
    if self._cptr.MoveCollide == 1 or self._cptr.MoveCollide == 3 then
    else
      self._cptr.PhyCollide = 0
    end
  end
  if data.block_flow then
    self._cptr.BlockFlow = data.block_flow
  end
  if data.push_flag then
    self._cptr.PushFlag = data.push_flag
  end
  if data.gravity_effect then
    self._cptr.GravityEffect = data.gravity_effect
  end
  if data.place_dir then
    self._cptr.PlaceDir = data.place_dir
  end
  if data.replaceable then
    self._cptr.Replaceable = data.replaceable
  end
  if data.catch_fire then
    self._cptr.CatchFire = data.catch_fire
  end
  if data.tool_mine_drop1 then
    self._cptr.ToolMineDrops[0].item = data.tool_mine_drop1
    self._cptr.ToolMineDrops[0].odds = 10000
  end
  if data.tool_mine_prob1 then
    self._cptr.ToolMineDrops[0].odds = 100 * data.tool_mine_prob1
  end
  if data.tool_mine_drop2 then
    self._cptr.ToolMineDrops[1].item = data.tool_mine_drop2
  end
  if data.tool_mine_prob2 then
    self._cptr.ToolMineDrops[1].odds = 100 * data.tool_mine_prob2
  end
  if data.hand_mine_drop then
    self._cptr.HandMineDrops.item = data.hand_mine_drop
  end
  if data.hand_mine_prob1 then
    self._cptr.HandMineDrops.odds = 100 * data.hand_mine_prob1
  end
  if data.drop_exp then
    self._cptr.DropExp = data.drop_exp
  end
  if data.drop_exp_prob then
    self._cptr.DropExp = 100 * data.drop_exp_prob
  end
  if data.light_src then
    self._cptr.LightSrc = data.light_src
  end
  if data.light_atten then
    self._cptr.LightAtten = data.light_atten
  end
  if data.mine_tool then
    self._cptr.MineTool = data.mine_tool
  end
  if data.precise_drop then
    self._cptr.PreciseDrop = data.precise_drop
  end
  if data.texture1 then
    self._cptr.Texture1 = "$" .. data.texture1
  end
  if data.texture2 then
    self._cptr.Texture2 = "$" .. data.texture2
  end
  if data.geometry then
    self._cptr.Texture2 = "$" .. data.geometry
  end
  if data.breakable ~= nil then
    self._cptr.Breakable = data.breakable
  end
  local owid = CurWorld and CurWorld:getOWID() or 0
  if data.custommodel then
    self._cptr.Texture2 = data.custommodel
    self._cptr.Texture1 = "block"
    self._cptr.LightAtten = 0
    self._cptr.Type = "custombasic"
    self._cptr.PhyCollide = 0
    mod:parseCustomModelLogic(type, 0, data.custommodel, self._cptr.EnglishName)
    if dynamicLoadModel then
      mod:dynamicLoadCustomModel(owid, type, 0, data.custommodel)
    end
  end
  if data.fullycustommodel then
    self._cptr.Texture2 = data.fullycustommodel
    self._cptr.Texture1 = "block"
    self._cptr.LightAtten = 0
    self._cptr.Type = "fullycustomblock"
    self._cptr.PhyCollide = 0
    self._cptr.PushFlag = 2
    mod:parseCustomModelLogic(type, 2, data.fullycustommodel, self._cptr.EnglishName)
    if dynamicLoadModel then
      mod:dynamicLoadCustomModel(owid, type, 2, data.fullycustommodel)
    end
  end
  if data.customtexture1 then
    self._cptr.Texture1 = data.customtexture1
  end
  if data.importcustommodel then
    self._cptr.Texture2 = data.importcustommodel
    self._cptr.Texture1 = "block"
    self._cptr.LightAtten = 0
    self._cptr.Type = "importmodel"
    self._cptr.PhyCollide = 0
    self._cptr.PushFlag = 2
    mod:parseCustomModelLogic(type, 3, data.importcustommodel, self._cptr.EnglishName)
    if dynamicLoadModel then
      mod:dynamicLoadCustomModel(owid, type, 3, data.importcustommodel)
    end
  end
end

function blockdef:parseBlockItemAttr(jstab, itemdef, blockname)
  if jstab.icon then
    itemdef.Icon = checkBlockID(jstab.icon)
  end
  if jstab.name then
    itemdef.Name = jstab.name
    self._cptr.Name = jstab.name
  end
  if jstab.describe then
    itemdef.Desc = jstab.describe
  end
  if jstab.model_type then
    itemdef.MeshType = jstab.model_type
  end
  if jstab.fullycustommodel then
    itemdef.Model = jstab.fullycustommodel
  end
  if jstab.importcustommodel then
    itemdef.Model = jstab.importcustommodel
  end
  if jstab.unlock_flag then
    itemdef.UnlockFlag = jstab.unlock_flag
  end
  local lang = AccountManager:getArchiveLang()
  if jstab.multilangname then
    local jsonText = jstab.multilangname
    local showtxt = GetClientInfo():parseTextFromLanguageJson(jsonText, lang) or ""
    self._cptr.MultiLangName = jsonText
    itemdef.Name = showtxt
  end
  if jstab.multilangdesc then
    local jsonText = jstab.multilangdesc
    local showtxt = GetClientInfo():parseTextFromLanguageJson(jsonText, lang) or ""
    self._cptr.MultiLangDesc = jsonText
    itemdef.Desc = showtxt
  end
  if blockname then
    local block_name = blockname .. "item_property_" .. "name"
    itemdef.Name = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, block_name, itemdef.Name, jstab.multilangname or "")
    local block_desc = blockname .. "item_property_" .. "describe"
    itemdef.Desc = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, block_desc, itemdef.Desc, jstab.multilangdesc or "")
  end
end

function blockdef:parseBlockItem(modpkg, jstab, moddesc, foreign_ids, blockname)
  local mod = modpkg._cptr
  local itemdef
  local def = self._cptr
  local itemid = def.CopyID > 0 and def.CopyID or def.ID
  itemdef = GameMod:createItemDef(itemid)
  if itemdef == nil then
    return -1
  end
  itemdef.ID = def.ID
  if def.CopyID > 0 then
    itemdef.CreateType = 5
    itemdef.CopyID = def.CopyID
  end
  self:parseBlockItemAttr(jstab, itemdef, blockname)
  local iOrignID = 0
  if jstab.orignid then
    iOrignID = jstab.orignid
  end
  if itemdef.ID > 100000 and iOrignID == 0 then
    iOrignID = itemdef.ID
  end
  itemdef.iOrignID = iOrignID
  ModMgr:setItemForeignAndInnerId(iOrignID, itemdef.ID, mod)
  itemdef.ModDescInfo.version = moddesc.version
  itemdef.ModDescInfo.filename = moddesc.filename
  itemdef.ModDescInfo.uuid = moddesc.uuid
  itemdef.ModDescInfo.author = moddesc.author
  if foreign_ids then
    for k, v in pairs(foreign_ids) do
      itemdef:setForeignId2Key(v.id, v.key)
    end
  end
  local srcid = itemdef.CopyID > 0 and itemdef.CopyID or itemdef.ID
  if itemdef.Icon ~= nil and string.len(itemdef.Icon) > 1 then
    local id = tonumber(string.sub(itemdef.Icon, 2, -1))
    if id then
      srcid = id
    end
  end
  mod:addItemDef(itemdef, true)
  return srcid
end

function blockdef:UpdateEditAttr(cptr, mod, jstab, type, isnewplugin)
  if not cptr or not mod then
    return
  end
  self._cptr = cptr
  local data = jstab.property
  if not data then
    return
  end
  self:parseBlockAttr(data, mod, type, true)
  local itemtab = {}
  if jstab.item_property then
    itemtab = jstab.item_property
  elseif data.english_name then
    self._cptr.EnglishName = data.english_name
    if data.english_name == "" then
      return false
    end
    local path = mod:getModDir() .. "/behavior/item/" .. data.english_name .. ".json"
    local ret, content = ModMgr:readModJsonFileByPath(path, false)
    if ret then
      local tab = json2table(content)
      itemtab = tab.property
    end
  end
  local itemdef = mod:GetBlockItemDefById(self._cptr.ID)
  if itemdef then
    self:parseBlockItemAttr(itemtab, itemdef)
  else
    local ModDescInfo = {}
    if jstab.mod_desc then
      ModDescInfo.version = jstab.mod_desc.version
      ModDescInfo.author = jstab.mod_desc.author
      ModDescInfo.uuid = jstab.mod_desc.uuid
      ModDescInfo.filename = jstab.mod_desc.filename
    else
      ModDescInfo.version = "1"
      ModDescInfo.filename = data.english_name
      ModDescInfo.uuid = mod:getUUID()
      ModDescInfo.author = tostring(mod:GetAuthorUin())
    end
    self:parseBlockItem(mod, itemtab, ModDescInfo, jstab.foreign_ids, "")
  end
end
