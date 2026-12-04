function MiniUIGetPackageNameByPath(path)
  local strname
  
  if type(path) == "string" then
    local strs = utils.split(path, "/")
    if strs then
      strname = strs[#strs]
    end
  end
  return strname
end

function GetGridItemId(grid_index, replaceID)
  local itemid = ClientBackpack:getGridItem(grid_index)
  if replaceID and ClientBackpack:getItemCountInNormalPack(replaceID) > 0 then
    itemid = replaceID
  end
  return itemid
end

function GenerateUBBStr_old(str)
  local function _generate(subStr)
    if not subStr then
      return ""
    end
    local subAabbStr = subStr or ""
    local fStart = string.find(subStr, "#c")
    if fStart and string.len(subStr) > 8 then
      subAabbStr = ""
      local colorStart = fStart + 2
      local colorEnd = fStart + 7
      local colorStr = string.sub(subStr, colorStart, colorEnd)
      local fEnd = string.find(subStr, "#n")
      local textEnd = fEnd and fEnd - 1 or string.len(subStr)
      local textStr = string.sub(subStr, colorEnd + 1, textEnd)
      if 1 < fStart then
        subAabbStr = string.sub(subStr, 1, fStart - 1)
      end
      subAabbStr = subAabbStr .. "[color=#" .. tostring(colorStr) .. "]" .. textStr .. "[/color]"
    end
    return subAabbStr
  end
  
  str = str or ""
  local colorList = {
    ["#R"] = "#cff0000",
    ["#G"] = "#c00ff00",
    ["#B"] = "#c0000ff",
    ["#K"] = "#c000000",
    ["#Y"] = "#cffff00",
    ["#W"] = "#cffffff"
  }
  for k, v in pairs(colorList) do
    if string.find(str, k) then
      str = string.gsub(str, k, v)
    end
  end
  local backupStr = str
  local aabbStr = ""
  local findN = string.find(str, "#n")
  while findN do
    aabbStr = aabbStr .. _generate(string.sub(str, 0, findN - 1))
    str = string.sub(str, findN + 2, string.len(str))
    findN = string.find(str, "#n")
  end
  aabbStr = aabbStr .. _generate(str)
  if string.len(aabbStr) < string.len(backupStr) then
    return backupStr
  end
  local replaceList = {
    ["#r"] = "\n",
    ["#b"] = "",
    ["#P"] = "",
    ["#L"] = ""
  }
  for k, v in pairs(replaceList) do
    if string.find(aabbStr, k) then
      aabbStr = string.gsub(aabbStr, k, v)
    end
  end
  return aabbStr, extendStr
end

function clearUBBStr(str)
  local function _generate(subStr)
    if not subStr then
      return ""
    end
    local subAabbStr = subStr or ""
    local fStart = string.find(subStr, "#c")
    if fStart and string.len(subStr) > 8 then
      subAabbStr = ""
      local colorStart = fStart + 2
      local colorEnd = fStart + 7
      local colorStr = string.sub(subStr, colorStart, colorEnd)
      local fEnd = string.find(subStr, "#n")
      local textEnd = fEnd and fEnd - 1 or string.len(subStr)
      local textStr = string.sub(subStr, colorEnd + 1, textEnd)
      if 1 < fStart then
        subAabbStr = string.sub(subStr, 1, fStart - 1)
      end
      subAabbStr = textStr
    end
    return subAabbStr
  end
  
  str = str or ""
  local colorList = {
    ["#R"] = "#cff0000",
    ["#G"] = "#c00ff00",
    ["#B"] = "#c0000ff",
    ["#K"] = "#c000000",
    ["#Y"] = "#cffff00",
    ["#W"] = "#cffffff"
  }
  for k, v in pairs(colorList) do
    if string.find(str, k) then
      str = string.gsub(str, k, v)
    end
  end
  local aabbStr = ""
  local findN = string.find(str, "#n")
  while findN do
    aabbStr = aabbStr .. _generate(string.sub(str, 0, findN - 1))
    str = string.sub(str, findN + 2, string.len(str))
    findN = string.find(str, "#n")
  end
  aabbStr = aabbStr .. _generate(str)
  local replaceList = {
    ["#r"] = "\n",
    ["#b"] = "",
    ["#P"] = "",
    ["#L"] = ""
  }
  for k, v in pairs(replaceList) do
    if string.find(aabbStr, k) then
      aabbStr = string.gsub(aabbStr, k, v)
    end
  end
  return aabbStr
end

function GetMiniUINodeToRootRect(node)
  local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  node = tolua.cast(node, "miniui.GObject")
  if not node or not root then
    return
  end
  local rect = {
    x = 0,
    y = 0,
    width = 0,
    height = 0
  }
  rect.width = node:getWidth()
  rect.height = node:getHeight()
  rect = node:transformRect(rect, root)
  return rect
end

function UpdateMTipsPosForMiniUINode(obj)
  local rect = GetMiniUINodeToRootRect(obj)
  local MItemTipsFrame = getglobal("MItemTipsFrame")
  if not MItemTipsFrame then
    return
  end
  local rwidth = MItemTipsFrame:GetRealWidth()
  local rheight = MItemTipsFrame:GetRealHeight()
  local screenWidth = GetScreenWidth()
  local screenHeight = GetScreenHeight()
  local leftspace = rect.x
  local rightspace = screenWidth - rect.x - rect.width
  local topspace = rect.y
  local bottomspace = screenHeight - rect.y - rect.height
  if rheight < topspace then
    if rwidth < leftspace then
      MItemTipsFrame:SetPoint("bottomright", "$parent", "topleft", leftspace, topspace)
    elseif rwidth < rightspace then
      MItemTipsFrame:SetPoint("bottomleft", "$parent", "topleft", screenWidth - rightspace, topspace)
    else
      MItemTipsFrame:SetPoint("bottom", "$parent", "topleft", screenWidth / 2, topspace)
    end
  elseif rheight < bottomspace then
    if rwidth < leftspace then
      MItemTipsFrame:SetPoint("topright", "$parent", "topleft", leftspace, topspace + rect.height)
    elseif rwidth < rightspace then
      MItemTipsFrame:SetPoint("topleft", "$parent", "topleft", screenWidth - rightspace, topspace + rect.height)
    else
      MItemTipsFrame:SetPoint("top", "$parent", "topleft", screenWidth / 2, topspace + rect.height)
    end
  elseif rwidth < leftspace then
    MItemTipsFrame:SetPoint("right", "$parent", "topleft", leftspace, screenHeight / 2)
  elseif rwidth < rightspace then
    MItemTipsFrame:SetPoint("left", "$parent", "topleft", screenWidth - rightspace, screenHeight / 2)
  else
    MItemTipsFrame:SetPoint("topleft", "$parent", "topleft", leftspace, topspace)
  end
end

function UpdateMTipsPosForMiniUINode_left(obj)
  local rect = GetMiniUINodeToRootRect(obj)
  local MItemTipsFrame = getglobal("MItemTipsFrame")
  if not MItemTipsFrame then
    return
  end
  local rwidth = MItemTipsFrame:GetRealWidth2()
  local rheight = MItemTipsFrame:GetRealHeight2()
  local screenWidth = GetScreenWidth()
  local screenHeight = GetScreenHeight()
  local leftspace = rect.x
  local rightspace = screenWidth - rect.x - rect.width
  local topspace = rect.y
  local bottomspace = screenHeight - rect.y - rect.height
  if rheight < topspace then
    MItemTipsFrame:SetPoint("bottomright", "$parent", "topleft", leftspace, topspace)
  elseif rheight < bottomspace then
    MItemTipsFrame:SetPoint("topright", "$parent", "topleft", leftspace, topspace + rect.height)
  elseif rwidth < leftspace then
    MItemTipsFrame:SetPoint("right", "$parent", "topleft", leftspace, screenHeight / 2)
  elseif rwidth < rightspace then
    MItemTipsFrame:SetPoint("left", "$parent", "topleft", screenWidth - rightspace, screenHeight / 2)
  else
    MItemTipsFrame:SetPoint("topleft", "$parent", "topleft", leftspace, topspace)
  end
end

function MiniuiGetItemDef(Id)
  if not Id or Id <= 0 then
    return nil
  end
  local def = ModEditorMgr:getBlockItemDefById(Id) or ModEditorMgr:getItemDefById(Id) or ItemDefCsv:get(Id)
  return def
end

function MiniuiSetItemIcon(itemId, gloader, userdata)
  gloader = tolua.cast(gloader, "miniui.GLoader")
  if not gloader then
    return
  end
  if itemId and type(itemId) ~= "number" then
    itemId = tonumber(itemId)
  end
  local itemDef
  local usedefault = false
  
  local function getitemdef(Id)
    if not Id or Id <= 0 then
      return nil
    end
    local def = ModEditorMgr:getBlockItemDefById(Id) or ModEditorMgr:getItemDefById(Id) or ItemDefCsv:get(Id)
    return def
  end
  
  itemDef = getitemdef(itemId)
  if itemDef == nil then
    if itemId == 0 then
      gloader:setURL("blocks/Air_wall.png")
    else
      gloader:setURL("items/unknown.png")
    end
    return
  end
  if itemDef then
    local tex, fileName
    fileName = itemDef.Model
    if itemDef.Icon == "customblock" or itemDef.Icon == "fullycustomblock" or itemDef.Icon == "importcustomblock" then
      local blockDef = ModEditorMgr:getBlockDefById(itemId)
      if blockDef == nil then
        blockDef = BlockDefCsv:get(itemId)
      end
      if blockDef then
        if itemDef.Icon == "fullycustomblock" then
          tex = MiniuiGetModelIconTexture(blockDef.Texture2, FULLY_BLOCK_MODEL) or 1
        elseif itemDef.Icon == "importcustomblock" then
          tex = MiniuiGetModelIconTexture(blockDef.Texture2, IMPORT_BLOCK_MODEL) or 1
        else
          tex = MiniuiGetModelIconTexture(blockDef.Texture2, BLOCK_MODEL) or 1
        end
        fileName = blockDef.Texture2
      end
    elseif itemDef.Icon == "customitem" then
      tex = MiniuiGetModelIconTexture(itemDef.Model, WEAPON_MODEL) or 1
    elseif itemDef.Icon == "fullycustomitem" then
      tex = MiniuiGetModelIconTexture(itemDef.Model, FULLY_ITEM_MODEL) or 1
    elseif itemDef.Icon == "fullycustompacking" then
      tex = MiniuiGetModelIconTexture(itemDef.Model, FULLY_PACKING_CUSTOM_MODEL) or 1
    elseif itemDef.Icon == "customegg" then
      tex = MiniuiGetModelIconTexture(itemDef.Model, ACTOR_MODEL) or 1
    elseif itemDef.Icon == "fullycustomegg" then
      tex = MiniuiGetModelIconTexture(itemDef.Model, FULLY_ACTOR_MODEL) or 1
    elseif itemDef.Icon == "importcustommodel" then
      tex = MiniuiGetModelIconTexture(itemDef.Model, IMPORT_ACTOR_MODEL) or tex
    elseif itemDef.Icon == "doubleweapon" then
      tex = MiniuiGetDoubleWeaponItemIconTexture(itemId, gloader) or 1
    elseif itemDef.Icon == "vehicleitem" then
      local modelname = itemDef.Model
      local userdatastr = userdata
      if userdatastr and userdatastr ~= "" then
        local posF = string.find(userdatastr, "\"filename\"")
        if posF ~= nil then
          local pos1 = string.find(userdatastr, ":", posF)
          local pos2 = string.find(userdatastr, ",", posF)
          pos1 = string.find(userdatastr, "\"", pos1)
          pos2 = string.find(userdatastr, "\"", pos1 + 1)
          local filename = string.sub(userdatastr, pos1 + 1, pos2 - 1)
          if modelname == "" and filename ~= nil and filename ~= "" then
            modelname = filename
          end
        end
      end
      local u = 0
      local v = 0
      local width = 0
      local height = 0
      local r = 255
      local g = 255
      local b = 255
      tex = VehicleMgr:getModelIcon(itemId, modelname, userdatastr, VEHICLE_MODEL, u, v, width, height, r, g, b)
    end
    if tex then
      if tex ~= 1 then
        gloader:setTexture(tex)
        return
      else
        gloader:setURL("items/unknown.png")
        print("MiniuiSetItemIcon not find tex", itemId)
      end
      return
    end
    local originIcon = true
    if itemDef.Icon and itemDef.Icon ~= "" and string.find(itemDef.Icon, "%*") then
      itemId = tonumber(string.sub(itemDef.Icon, 2, -1)) or 0
      originIcon = false
    elseif itemDef.Icon == "vehicleitem" then
    end
    local actorMapDef, monsterId
    if itemDef.UseScript == "MobEgg_OnUse" or itemDef.UseScript == "AquaticEgg_OnUse" then
      monsterId = g_EggToMonster[itemId]
      if monsterId == nil then
        if 0 < itemDef.InvolvedID then
          monsterId = itemDef.InvolvedID
        else
          monsterId = itemId - 10000
        end
      end
      actorMapDef = ModMgr:tryGetMonsterDef(monsterId)
    end
    if actorMapDef then
      MiniuiSetActorIcon(gloader, monsterId)
    elseif originIcon and userdata == true and ItemIconManager and ItemIconManager.getIconTextureAsyn then
      tex = ItemIconManager:getIconTextureAsyn(gloader, itemId)
      if tex then
        gloader:setTexture(tex)
      else
        gloader:setURL("items/unknown.png")
      end
    elseif gFunc_getItemIconTex then
      local texture = gFunc_getItemIconTex(itemId)
      if texture then
        gloader:setTexture(texture)
      else
        gloader:setURL("items/unknown.png")
      end
    end
  end
  if IsWeaponSkinIcon(itemDef) then
    local iconID = tonumber(string.sub(itemDef.Icon, 4)) or 0
    gloader:setURL("ui/gunicons/" .. iconID .. ".png")
    return
  end
  if itemDef.ShowType == 17 then
    if itemDef.Icon ~= "" then
      gloader:setIcon(string.format("ui/acticons/%s.png", itemDef.Icon))
    else
      gloader:setURL("ui/acticons/weapon_default.png")
    end
  end
end

function MiniuiSetActorIcon(gloader, monsterId)
  gloader = tolua.cast(gloader, "miniui.GLoader")
  if not gloader then
    return
  end
  local def = ModEditorMgr:getMonsterDefById(monsterId) or MonsterCsv:get(monsterId)
  if def then
    local tex
    local fileName = def.Model
    if def.ModelType == MONSTER_CUSTOM_MODEL then
      tex = MiniuiGetModelIconTexture(def.Model, ACTOR_MODEL) or 1
    elseif def.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
      tex = MiniuiGetModelIconTexture(def.Model, FULLY_ACTOR_MODEL) or 1
    elseif def.ModelType == MONSTER_IMPORT_MODEL then
      tex = MiniuiGetModelIconTexture(def.Model, IMPORT_ACTOR_MODEL) or 1
    end
    if tex then
      if tex ~= 1 then
        gloader:setTexture(tex)
        return
      else
        gloader:setURL("items/unknown.png")
        print("MiniuiSetActorIcon not find tex", itemId)
      end
      return
    end
    local _iconId = tonumber(def.Icon) or -1
    if _iconId ~= -1 then
      local _isRideIcon = DefMgr:getHorseDef(_iconId) ~= nil
      if _isRideIcon and gFunc_isFileExist("ui/rideicons/" .. def.Icon .. ".png") then
        gloader:setURL("ui/rideicons/" .. def.Icon .. ".png")
      else
        gloader:setURL("ui/roleicons/" .. def.Icon .. ".png")
      end
    end
    if type(def.Icon) == "string" and string.sub(def.Icon, 1, 1) == "a" then
      local pluginId = string.sub(def.Icon, 2, string.len(def.Icon))
      if def.gamemod then
        MiniuiAvatarSetIconByID(def, gloader)
      else
        MiniuiAvatarSetIconByIDEx(pluginId, gloader)
      end
    end
  end
end

function MiniuiSetInMapPlayerIcon(gloader, uin)
  uin = tonumber(uin)
  
  local function callBack(ret)
    if ret and ret.ret then
      if ret.ret == 1 then
        return
      elseif ret.ret == 404 then
      end
      local profile = ret.profile
      if profile and profile.RoleInfo then
        if profile.RoleInfo.HasAvatar and profile.RoleInfo.HasAvatar > 0 then
          local seatInfoDef
          if uin == AccountManager:getUin() then
            local seatInfo = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
            seatInfoDef = next(seatInfo or {}) and seatInfo.def or seatInfo
          else
            local code, seatInfo = AccountManager:avatar_other_seat_info(uin, profile.RoleInfo.HasAvatar)
            if seatInfo then
              seatInfoDef = seatInfo.def or seatInfo
            end
          end
          if CurWorld and seatInfoDef then
            local skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(seatInfoDef)
            if 0 < skin_id then
              MiniuiSetRoleIcon(gloader, skin_id, "skin")
            else
              MiniuiAvatarSetIconByIDEx(-1, gloader, seatInfoDef, seatInfoDef.seatid or 0)
            end
          end
        elseif profile.RoleInfo.SkinID then
          local id
          if profile.RoleInfo.SkinID ~= 0 then
            id = profile.RoleInfo.SkinID
          elseif profile.RoleInfo.Model ~= 0 then
            id = profile.RoleInfo.Model
          end
          id = id or 1
          MiniuiSetRoleIcon(gloader, id, "skin")
        end
      end
    end
  end
  
  t_exhibition:GetPlayerProfileByUin(uin, callBack)
end

function MiniuiSetRoleIcon(gloader, id, iconType)
  gloader = tolua.cast(gloader, "miniui.GLoader")
  if not id or not gloader then
    return
  end
  if iconType == "uin" then
    MiniuiSetInMapPlayerIcon(gloader, id)
    return
  end
  if iconType == "mob" then
    gloader:setURL("ui/roleicons/" .. id .. ".png")
  elseif iconType == "role" then
    gloader:setURL("ui/roleicons/" .. id .. ".png")
  elseif iconType == "skin" then
    local skinDef = RoleSkinCsv:get(tonumber(id))
    if skinDef and skinDef.Head then
      gloader:setURL("ui/roleicons/" .. skinDef.Head .. ".png")
    end
  elseif iconType == "avator" then
    local icount = ChangeModelManager and ChangeModelManager:getAvatorCount() or ResourceCenter:getMapAcatorCount()
    for i = 1, icount do
      local json = ChangeModelManager and ChangeModelManager:getAvatorData(i - 1) or ResourceCenter:getAvatorData(i - 1)
      if json ~= "" then
        local data = json2table(json)
        if data.id == id then
          MiniuiAvatarSetIconByIDEx(-1, gloader, data, data.id)
          break
        end
      end
    end
  end
  local tex
  if iconType == "custom" then
    tex = MiniuiGetModelIconTexture(id, ACTOR_MODEL)
  elseif iconType == "fullycustom" then
    tex = MiniuiGetModelIconTexture(id, FULLY_ACTOR_MODEL)
  elseif iconType == "importmodel" then
    tex = MiniuiGetModelIconTexture(id, IMPORT_ACTOR_MODEL)
  end
  if tex then
    gloader:setTexture(tex)
  end
end

function MiniuiSetModelIcon(icon, modelfilename, modeltype)
  modeltype = modeltype and modeltype or BLOCK_MODEL
  local tex = MiniuiGetModelIconTexture(modelfilename, modeltype) or 1
  if not tex then
    icon:setURL("items/hand.png")
  else
    icon:setTexture(tex)
  end
end

function MiniuiAvatarSetIconByID(def, gloader, id)
  if def and def.gamemod then
    local avatarJson = def.gamemod:getModAvatarInfo(def.ID)
    avatarJson = JSON:decode(avatarJson)
    local tempId
    if id then
      tempId = tonumber(id) - 30000
    else
      tempId = tonumber(def.ID) - 30000
    end
    MiniuiAvatarSetIconByIDEx(tempId, gloader, avatarJson)
  end
end

function MiniuiAvatarSetIconByIDEx(id, gloader, curPlugin, saveiconid)
  if not (id and tonumber(id)) or not gloader then
    return
  end
  id = tonumber(id)
  local plugin = curPlugin
  if not plugin then
    local avatarPlugins = AvatarGetPlugins()
    if avatarPlugins then
      for i = 1, #avatarPlugins do
        local aPlugin = avatarPlugins[i]
        if aPlugin.id == id then
          plugin = deep_copy_table(aPlugin)
          break
        end
      end
    end
  end
  if plugin then
    local tempSkin = deep_copy_table(plugin.skin)
    plugin.skin = {}
    if tempSkin then
      for k, v in pairs(tempSkin) do
        table.insert(plugin.skin, v)
      end
    end
    local model = UIActorBodyManager:getAvatarHeadBody()
    for i = 1, 10 do
      if i == 2 then
        model:exchangePartFace(0, i, false)
      elseif i == 9 then
      else
        model:hideAvatarPartModel(i)
      end
    end
    model:addAvatarPartModel(2, 1)
    model:addAvatarPartModel(3, 4)
    model:addAvatarPartModel(4, 6)
    local h, u, v = 0, 0, 0
    local width, height = 0, 0
    local r, g, b = 255, 255, 255
    local avatarJson = JSON:encode(plugin)
    local saveId = saveiconid and saveiconid or "a" .. 30000 + id
    h, u, v, width, height, r, g, b = UIActorBodyManager:GetAvatarIconInfo(u, v, width, height, r, g, b, avatarJson, saveId)
    if width == 0 then
      gloader:setURL("ui/roleicons/avatarIconDefault.png")
      return
    end
    if h then
      gloader:setTexture(h)
    else
      local tex = MiniuiGetAvatarIconTexture(avatarJson, saveId)
      gloader:setTexture(tex)
    end
    return saveId
  else
    gloader:setURL("ui/roleicons/avatarIconDefault.png")
  end
end

function MiniuiGetModelIconParams(itemId)
  local itemDef = ItemDefCsv:get(itemId)
  if itemDef and itemId then
    local modelType = -1
    if itemDef.Icon == "customblock" or itemDef.Icon == "fullycustomblock" or itemDef.Icon == "importcustomblock" then
      local blockDef = ModEditorMgr:getBlockDefById(itemId)
      if blockDef == nil then
        blockDef = BlockDefCsv:get(itemId)
      end
      if blockDef then
        if itemDef.Icon == "fullycustomblock" then
          modelType = FULLY_BLOCK_MODEL
        elseif itemDef.Icon == "importcustomblock" then
          modelType = IMPORT_BLOCK_MODEL
        else
          modelType = blockDef.Texture2
        end
      end
    elseif itemDef.Icon == "customitem" then
      modelType = WEAPON_MODEL
    elseif itemDef.Icon == "fullycustomitem" then
      modelType = FULLY_ITEM_MODEL
    elseif itemDef.Icon == "fullycustompacking" then
      modelType = FULLY_PACKING_CUSTOM_MODEL
    elseif itemDef.Icon == "customegg" then
      modelType = ACTOR_MODEL
    elseif itemDef.Icon == "fullycustomegg" then
      modelType = FULLY_ACTOR_MODEL
    elseif itemDef.Icon == "vehicleitem" then
      modelType = VEHICLE_MODEL
    elseif itemDef.Icon == "importcustommodel" then
      modelType = IMPORT_ACTOR_MODEL
    end
    if modelType ~= -1 then
      return MiniuiGetModelIconTexture(itemDef.Model, modelType)
    elseif itemDef and itemDef.Icon and itemDef.Icon ~= "" and string.find(itemDef.Icon, "%*") then
      itemId = tonumber(string.sub(itemDef.Icon, 2, -1)) or 0
      if gFunc_getItemIconTex then
        local texture = gFunc_getItemIconTex(itemId)
        if texture then
          return texture
        else
          return gFunc_getItemIconTex(101)
        end
      end
    end
  end
  return nil
end

_G.MiniUIItemIconCache = {}
_G.t_MiniUIWaitSetItemIconInfo = {}
_G.t_MiniUIWaitSetItemIconInfoCache = {}
_G.MiniUIWaitSetItemIconThreadIsRuning = false

function MiniuiSetItemIconInThread(itemId, icon, rootFrame)
  if MiniUIItemIconCache[itemId] then
    local tex = MiniuiGetItemIconTexture(itemId)
    icon:setTexture(tex)
  else
    icon:setIcon("items/unknown.png")
    if t_MiniUIWaitSetItemIconInfoCache[icon] then
      for key, value in pairs(t_MiniUIWaitSetItemIconInfo) do
        if value.icon == icon and value.itemId ~= itemId then
          table.remove(t_MiniUIWaitSetItemIconInfo, key)
        end
      end
    end
    table.insert(t_MiniUIWaitSetItemIconInfo, {
      icon = icon,
      itemId = itemId,
      rootFrame = rootFrame
    })
    t_MiniUIWaitSetItemIconInfoCache[icon] = true
    if not MiniUIWaitSetItemIconThreadIsRuning then
      threadpool:work(function()
        MiniUIWaitSetItemIconThreadIsRuning = true
        local waitNum = #t_MiniUIWaitSetItemIconInfo
        local genNum = 0
        while 0 < waitNum do
          local waitIcon = t_MiniUIWaitSetItemIconInfo[1].icon
          local rootFrame = t_MiniUIWaitSetItemIconInfo[1].rootFrame
          if waitIcon and not tolua.isnull(waitIcon) and waitIcon:isVisible() and rootFrame and not tolua.isnull(rootFrame) and rootFrame:isVisible() then
            local tex = MiniuiGetItemIconTexture(t_MiniUIWaitSetItemIconInfo[1].itemId)
            MiniUIItemIconCache[t_MiniUIWaitSetItemIconInfo[1].itemId] = true
            waitIcon:setTexture(tex)
            t_MiniUIWaitSetItemIconInfoCache[waitIcon] = nil
            table.remove(t_MiniUIWaitSetItemIconInfo, 1)
            genNum = genNum + 1
            if 10 <= genNum or waitNum == 1 then
              genNum = 0
              threadpool:wait(0.1)
            end
          else
            t_MiniUIWaitSetItemIconInfoCache[waitIcon] = nil
            table.remove(t_MiniUIWaitSetItemIconInfo, 1)
          end
          waitNum = #t_MiniUIWaitSetItemIconInfo
        end
        MiniUIWaitSetItemIconThreadIsRuning = false
      end)
    end
  end
end

function MiniuiGetItemIconTexture(itemId)
  if gFunc_getItemIconTex then
    local texture = gFunc_getItemIconTex(itemId)
    if texture then
      return texture
    end
    return MiniuiGetModelIconParams(itemId)
  else
    return Director:getInstance():getItemIconTex(itemId)
  end
end

function MiniuiGetDoubleWeaponItemIconTexture(itemId, gloader)
  if gFunc_getDoubleWeaponItemIconTex then
    gloader = tolua.cast(gloader, "fairygui::GLoader")
    if not gloader then
      return
    end
    local texture = gFunc_getDoubleWeaponItemIconTex(itemId, gloader)
    if texture then
      return texture
    end
    return MiniuiGetItemIconTexture(itemId)
  else
    return Director:getInstance():getItemIconTex(itemId)
  end
end

function MiniuiGetAvatarIconTexture(avatarInfo, saveId)
  if gFunc_getAvatarIconTex then
    local texture = gFunc_getAvatarIconTex(avatarInfo, saveId)
    if texture then
      return texture
    end
    return nil
  else
    return Director:getInstance():huiresToIconTex(avatarInfo, saveId)
  end
end

function MiniuiGetModelIconTexture(fileName, modelType)
  if gFunc_getModelIconTex then
    local texture = gFunc_getModelIconTex(fileName, modelType)
    if texture then
      return texture
    end
  end
  return nil
end

function MiniuiGetReplacePathForFuiFile(oldPath)
  local env = GetIWorldConfig():getGameData("game_env") or 0
  local tempPath = "universe/" .. oldPath
  if 10 < env and gFunc_isFileExist(tempPath .. ".fui") then
    return tempPath
  end
  return oldPath
end

function MiniuiNpcPlotSetPlotIcon(icon, strIcon)
  icon = tolua.cast(icon, "miniui.GLoader")
  if not icon then
    return
  end
  print("MiniuiNpcPlotSetPlotIcon:")
  local index = string.find(strIcon, "_")
  if index then
    local id = string.sub(strIcon, index + 1, -1)
    print("strIcon = " .. strIcon .. ", index = " .. index .. ", id = " .. id)
    if id then
      if string.find(strIcon, "mob") then
        icon:setURL("ui/roleicons/" .. id .. ".png")
      else
        MiniuiSetItemIcon(id, icon)
      end
    end
  else
    MiniuiSetItemIcon(200, icon)
  end
end

local replacelist = {
  ["#R"] = "#cff0000",
  ["#G"] = "#c00ff00",
  ["#B"] = "#c0000ff",
  ["#K"] = "#c000000",
  ["#Y"] = "#cffff00",
  ["#W"] = "#cffffff",
  ["#r"] = "\n",
  ["\\n"] = "\n",
  ["#b"] = "",
  ["#P"] = "",
  ["#L"] = "",
  ["\194\160"] = " "
}

function GenerateUBBStr(str)
  if not str or str == "" or type(str) ~= "string" then
    return ""
  end
  for k, v in pairs(replacelist) do
    str = string.gsub(str, k, v)
  end
  local ret = ""
  repeat
    local target
    local i = string.find(str, "#n", 1, true)
    if i then
      target = string.sub(str, 1, i - 1)
      str = string.sub(str, i + 2)
    else
      target = str
      str = ""
    end
    local isColorChanged = false
    ret = ret .. string.gsub(target, "#c(%x%x%x%x%x%x)", function(s)
      if not isColorChanged then
        isColorChanged = true
        return "[color=#" .. s .. "]"
      else
        isColorChanged = true
        return "[/color][color=#" .. s .. "]"
      end
    end)
    if isColorChanged then
      ret = ret .. "[/color]"
    end
  until str == "" or str == nil
  return ret
end

function ParseItemTipsString(obj, txt, nameColor, numColor, ...)
  local a = {
    ...
  }
  local idx = 1
  local desc = txt or ""
  nameColor = nameColor or "#FF8E2C"
  numColor = numColor or "#FF8E2C"
  local imgList = {}
  desc = string.gsub(desc, "@item_(%d+)#", function(id)
    local def = ItemDefCsv:get(tonumber(id))
    local name = ""
    if def then
      name = def.Name
    end
    local len = #imgList
    local t = {}
    t.name = name .. len
    t.id = id
    local str = string.format("<a href='%s'><img name=\"%s\" src='items/icon%s.png' width='30' height='30'/><font color='%s'> %s</font></a>", id, t.name, id, nameColor, name)
    table.insert(imgList, t)
    return str
  end)
  desc = string.gsub(desc, "@(%d+)", function(num)
    local n1 = a[idx] or 0
    local n2 = a[idx + 1] or 1
    if n1 > n2 then
      n1 = n2
    end
    local str = string.format("<font color='%s'>(%s/%s)</font>", numColor, n1, n2)
    idx = idx + 2
    return str
  end)
  obj:setText(GenerateUBBStr(desc))
  local richTxt = tolua.cast(obj, "miniui.GRichTextField")
  for i = 1, #imgList do
    local data = imgList[i]
    local imgObj = richTxt:getHtmlUIObject(data.name)
    if imgObj then
      local gloader = tolua.cast(imgObj, "miniui.GLoader")
      if gloader then
        gloader:setTouchable(false)
        gloader:setTexture(MiniuiGetItemIconTexture(data.id))
      end
    end
  end
end

function ParseItemDescString(itemdesc)
  if itemdesc then
    local retStr = string.gsub(itemdesc, "@item_(%d+)#", function(s)
      local itemDef = ItemDefCsv:get(tonumber(s))
      local itemName = ""
      if itemDef and itemDef.Name then
        itemName = itemDef.Name
      end
      return itemName
    end)
    return retStr
  end
end

function InputTextFilter(text)
  local text = DefMgr:filterString(text)
  return text
end

function setNeedFilterText(editor)
  if editor and editor.setNeedFilterText then
    editor:setNeedFilterText(true)
  end
end
