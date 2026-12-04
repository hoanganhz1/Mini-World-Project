local newItemTipsFrameCtrl = ClassEx("newItemTipsFrameCtrl", ClassList.UIBaseCtrl)

function newItemTipsFrameCtrl:Create(param)
  return ClassList.newItemTipsFrameCtrl.new(param)
end

function newItemTipsFrameCtrl:Init(param)
  self.super:Init(param)
end

function newItemTipsFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function newItemTipsFrameCtrl:GetCraftingInfo(craftingDef)
  t_info = {}
  for i = 1, 9 do
    local stuffSum = craftingDef.GridX * craftingDef.GridY
    if craftingDef.MaterialID[i - 1] ~= 0 and i <= stuffSum then
      local hasItem = false
      for j = 1, #t_info do
        if craftingDef.MaterialID[i - 1] == t_info[j].id then
          t_info[j].num = t_info[j].num + craftingDef.MaterialCount[i - 1]
          hasItem = true
          break
        end
      end
      if not hasItem then
        table.insert(t_info, {
          id = craftingDef.MaterialID[i - 1],
          num = craftingDef.MaterialCount[i - 1]
        })
      end
    end
  end
  return t_info
end

function GetRuneItemDisplayName(runeid, runeval1, runeval2)
  if not (runeid and runeval1) or not runeval2 then
    return nil
  end
  local runeDef = DefMgr:getRuneDef(runeid)
  if runeDef then
    local trueId = math.floor(runeid / 100)
    if trueId == 10 or trueId == 11 or trueId == 32 or trueId == 42 then
      runeval2 = math.floor(runeval2 + 0.5)
      runeval1 = math.floor(runeval1 + 0.5)
    end
    if runeDef.DisplayType == 0 then
      return string.format("%s%d", runeDef.AttrDesc, runeval1)
    elseif runeDef.DisplayType == 1 then
      return string.format("%s%d", runeDef.AttrDesc, runeval2)
    elseif runeDef.DisplayType == 2 then
      return string.format("%s%d%%", runeDef.AttrDesc, runeval1 * 100)
    elseif runeDef.DisplayType == 4 then
      return runeDef.AttrDesc
    elseif runeDef.DisplayType == 5 then
      local num = runeval1 / 100
      local result = string.gsub(tostring(num), "%.?0*$", "")
      return string.format("%s%s", runeDef.AttrDesc, result)
    else
      return string.format("%s%d%%", runeDef.AttrDesc, runeval1)
    end
  end
  return nil
end

function newItemTipsFrameCtrl:GetRuneDisplayName(grid_index)
  local ret = {}
  if not grid_index or grid_index < 0 then
    return ret
  end
  local backpack = ClientBackpack
  if not backpack then
    return ret
  end
  local itemId = backpack:getGridItem(grid_index)
  if isRuneStoneAuthed(itemId) and itemId ~= 11653 then
    local details = backpack:getGridUserdataStr(grid_index)
    local attrs = JSON:decode(details)
    if attrs then
      local itemDesc = GetRuneItemDisplayName(attrs.runeid, attrs.val0, attrs.val1)
      if itemDesc then
        print("runestone:", grid_index, itemDesc)
        table.insert(ret, itemDesc)
      end
    end
  else
    local runeNum = backpack:getRuneNum(grid_index)
    if 0 < runeNum then
      for i = 0, runeNum - 1 do
        local gridRuneItemData = backpack:getRuneItem(grid_index, i)
        if gridRuneItemData then
          local itemDesc = GetRuneItemDisplayName(gridRuneItemData:getRuneId(), gridRuneItemData:getRuneVal0(), gridRuneItemData:getRuneVal1())
          if itemDesc then
            print("rune:", grid_index, itemDesc)
            table.insert(ret, itemDesc)
          end
        end
      end
    end
  end
  return ret
end

function newItemTipsFrameCtrl:_UpdateToolAndFoodAndEnchantAttr(itemid, tipsGridIndex)
  local attrTable = {}
  local attrNum = #attrTable
  local toolDef = DefMgr:getToolDef(itemid)
  if toolDef ~= nil then
    local atkpoint = 0
    if 0 <= toolDef.AttackType and toolDef.AttackType <= 1 then
      atkpoint = toolDef.Attacks[toolDef.AttackType]
    end
    if 0 < atkpoint then
      table.insert(attrTable, {
        attr = GetS(4412) .. "+" .. atkpoint,
        attrType = "tool"
      })
    end
    if 0 < toolDef.Attacks[9] then
      table.insert(attrTable, {
        attr = GetS(34181) .. "+" .. toolDef.Attacks[9],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Attacks[6] then
      table.insert(attrTable, {
        attr = GetS(34238) .. "+" .. toolDef.Attacks[6],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Attacks[4] then
      table.insert(attrTable, {
        attr = GetS(34236) .. "+" .. toolDef.Attacks[4],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Attacks[5] then
      table.insert(attrTable, {
        attr = GetS(34237) .. "+" .. toolDef.Attacks[5],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Attacks[8] then
      table.insert(attrTable, {
        attr = GetS(34282) .. "+" .. toolDef.Attacks[8],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[3] then
      table.insert(attrTable, {
        attr = GetS(80304) .. "+" .. toolDef.Armors[3],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[0] then
      table.insert(attrTable, {
        attr = GetS(34239) .. "+" .. toolDef.Armors[0],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[1] then
      table.insert(attrTable, {
        attr = GetS(34240) .. "+" .. toolDef.Armors[1],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[2] then
      table.insert(attrTable, {
        attr = GetS(34241) .. "+" .. toolDef.Armors[2],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[9] then
      table.insert(attrTable, {
        attr = GetS(80305) .. "+" .. toolDef.Armors[9],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[6] then
      table.insert(attrTable, {
        attr = GetS(33051) .. "+" .. toolDef.Armors[6],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[4] then
      table.insert(attrTable, {
        attr = GetS(33049) .. "+" .. toolDef.Armors[4],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[5] then
      table.insert(attrTable, {
        attr = GetS(33050) .. "+" .. toolDef.Armors[5],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[8] then
      table.insert(attrTable, {
        attr = GetS(33060) .. "+" .. toolDef.Armors[8],
        attrType = "tool"
      })
    end
    if 0 < toolDef.RepelRes then
      table.insert(attrTable, {
        attr = GetS(34283) .. "+" .. toolDef.RepelRes / 100 + "%",
        attrType = "tool"
      })
    end
    if 0 < toolDef.MoveSpeed then
      table.insert(attrTable, {
        attr = GetS(80306) .. "+" .. toolDef.MoveSpeed,
        attrType = "tool"
      })
    end
    if 0 > toolDef.TemperatureDefense then
      table.insert(attrTable, {
        attr = GetS(80328) .. "+" .. math.abs(toolDef.TemperatureDefense),
        attrType = "tool"
      })
    end
    if 0 < toolDef.TemperatureDefense then
      table.insert(attrTable, {
        attr = GetS(80327) .. "+" .. math.abs(toolDef.TemperatureDefense),
        attrType = "tool"
      })
    end
    if 0 < toolDef.SwimSpeed then
      table.insert(attrTable, {
        attr = GetS(80310) .. "+" .. toolDef.SwimSpeed,
        attrType = "tool"
      })
    end
  end
  local foodDef = DefMgr:getFoodDef(itemid)
  if foodDef ~= nil then
    if 0 < foodDef.HealAmount then
      table.insert(attrTable, {
        attr = GetS(80312) .. "+" .. foodDef.HealAmount,
        attrType = "food"
      })
    end
    if 0 < foodDef.HealStamina then
      table.insert(attrTable, {
        attr = GetS(80313) .. "+" .. foodDef.HealStamina,
        attrType = "food"
      })
    end
    if 0 < foodDef.GetShield then
      table.insert(attrTable, {
        attr = GetS(80314) .. "+" .. foodDef.GetShield,
        attrType = "food"
      })
    end
    if 0 < foodDef.GetInsistence then
      table.insert(attrTable, {
        attr = GetS(80315) .. "+" .. foodDef.GetInsistence,
        attrType = "food"
      })
    end
    if 0 < foodDef.GetOxygen then
      table.insert(attrTable, {
        attr = GetS(80316) .. "+" .. foodDef.GetOxygen,
        attrType = "food"
      })
    end
    if 0 < foodDef.AddTemperature then
      table.insert(attrTable, {
        attr = GetS(80326) .. "+" .. foodDef.AddTemperature,
        attrType = "food"
      })
    end
    if 0 > foodDef.AddTemperature then
      table.insert(attrTable, {
        attr = GetS(80326) .. foodDef.AddTemperature,
        attrType = "food"
      })
    end
  end
  local runeDesces = self:GetRuneDisplayName(tipsGridIndex)
  local runeNum = #runeDesces
  print("grid runenum:", runeNum, tipsGridIndex)
  if runeNum == 0 then
    if ClientCurGame:isInGame() and not CurWorld:isGodMode() and tipsGridIndex ~= -1 then
      runeNum = ClientBackpack:getGridEnchantNum(tipsGridIndex)
    end
    for i = 0, runeNum - 1 do
      local id = ClientBackpack:getGridEnchantId(tipsGridIndex, i)
      local enchantDef = DefMgr:getEnchantDef(id)
      if enchantDef then
        table.insert(runeDesces, enchantDef.Name .. enchantDef.EnchantLevel)
      end
    end
  end
  runeNum = #runeDesces
  if 0 < runeNum then
    for i = 1, runeNum do
      table.insert(attrTable, {
        attr = runeDesces[i],
        attrType = "enchant"
      })
    end
  end
  attrNum = #attrTable
  local attrString = ""
  for i = 1, attrNum do
    print("show index:", i, " content:", attrTable[i].attr)
    local tmp_str = ""
    if attrTable[i].attrType == "tool" or attrTable[i].attrType == "projectile" then
      tmp_str = "<font color='#FFE446' size='17'>" .. attrTable[i].attr .. "</font><br/>"
      attrString = attrString .. tmp_str
    elseif attrTable[i].attrType == "food" then
      tmp_str = "<font color='#8DDF43' size='17'>" .. attrTable[i].attr .. "</font><br/>"
      attrString = attrString .. tmp_str
    else
      tmp_str = "<font color='#00B0F0' size='17'>" .. attrTable[i].attr .. "</font><br/>"
      attrString = attrString .. tmp_str
    end
  end
  return attrNum, attrString
end

function newItemTipsFrameCtrl:SetItemSkinIcon()
  local bkg = {
    self.view.widgets.icon_custom_bkg:getChild("bkg1"),
    self.view.widgets.icon_custom_bkg:getChild("bkg2"),
    self.view.widgets.icon_custom_bkg:getChild("bkg3"),
    self.view.widgets.icon_custom_bkg:getChild("bkg4")
  }
  for i = 1, 4 do
    if not bkg[i] then
      return false
    end
    bkg[i]:setVisible(false)
  end
  local icon = self.view.widgets.icon_custom_bkg:getChild("icon_loader")
  local uin = AccountManager:getUin()
  local skinId = 0
  if WeaponSkin_HelperModule then
    skinId = WeaponSkin_HelperModule:GetSkinID(AccountManager:getUin(), self.itemId)
    if 0 < skinId then
      local weaponDef = WeaponSkin_HelperModule:GetSkinDataById(skinId)
      if weaponDef then
        if icon then
          icon:setVisible(true)
          icon:setURL(string.format("ui/gunicons/%d.png", weaponDef.Photo))
        end
        if bkg then
          if bkg[weaponDef.Level] then
            bkg[weaponDef.Level]:setVisible(true)
          else
            bkg[1]:setVisible(true)
          end
        end
        return true
      end
    end
  end
  return false
end

function newItemTipsFrameCtrl:InitView()
  self.view.root:SetFrameStrata(FS_DIALOG)
  self.view.root:SetFrameLevel(1000)
  self.allBtnName = {}
  self.view.widgets.btn_right:setVisible(false)
  self.view.widgets.btn_left:setVisible(false)
  self.view.widgets.main_text:setText("")
  self.view.widgets.btn_close:setVisible(false)
  self.view.widgets.btn_close_small:setVisible(false)
  local tex = MiniuiGetModelIconParams(self.itemId)
  local itemDef = ItemDefCsv:get(self.itemId)
  if itemDef == nil then
    self:onCloseByclick()
    return
  end
  if not self.gridIndex or not ClientBackpack then
    self.gridIndex = -1
  end
  if self.view.widgets.icon_itemBox ~= nil then
    if tex then
      self.view.widgets.icon_itemBox:setTexture(tex)
    else
      tex = MiniuiGetItemIconTexture(self.itemId)
      if tex then
        self.view.widgets.icon_itemBox:setTexture(tex)
      end
    end
    local userdata_str = ""
    if self.gridIndex > 0 then
      userdata_str = ClientBackpack:getGridUserdataStr(self.gridIndex) or ""
    end
    if IsDyeableBlockLua(self.itemId) and userdata_str ~= "" then
      local defaultid = GetDefaultBlockId(self.itemId)
      MiniuiSetItemIcon(defaultid, self.view.widgets.icon_itemBox, userdata_str)
      local tempr = 255
      local tempg = 255
      local tempb = 255
      local color = GetColorFromBlockInfo(self.itemId, userdata_str)
      if color ~= -1 or color ~= 0 then
        tempb = color % 256
        tempg = color / 256 % 256
        tempr = color / 65536 % 256
        self.view.widgets.icon_itemBox:setColor({
          r = tempr,
          g = tempg,
          b = tempb
        })
      end
    else
      MiniuiSetItemIcon(self.itemId, self.view.widgets.icon_itemBox, userdata_str)
      self.view.widgets.icon_itemBox:setColor({
        r = 255,
        g = 255,
        b = 255
      })
    end
    self.view.widgets.icon_itemBox:setVisible(true)
  end
  local itemEditTypeName = GetItemEditTypeName(itemDef.OriginEditType) or nil
  local curDur = 0
  local totalDur = 0
  if self.gridIndex > 0 then
    curDur = ClientBackpack:getGridDuration(self.gridIndex)
    totalDur = ClientBackpack:getGridMaxDuration(self.gridIndex)
  end
  local itemName = itemDef.Name
  if curDur <= 0 and 0 < totalDur then
    itemName = itemName .. GetS(86035)
  end
  self.view.widgets.text_ItemName:setText(GenerateUBBStr(ReplaceItemIdToItemName(itemName)))
  local actorMapDef
  if itemDef.UseScript == "MobEgg_OnUse" then
    local monsterId = g_EggToMonster[self.itemId]
    if monsterId == nil then
      monsterId = self.itemId - 10000
    end
    actorMapDef = ModMgr:tryGetMonsterDef(monsterId)
  end
  local needFilter = false
  if itemDef.gamemod then
    needFilter = true
  elseif string.find(itemDef.Icon, "custom") then
    needFilter = true
  else
    local blockDef = BlockDefCsv:get(self.itemId)
    if blockDef and blockDef.Type == "custombasic" then
      needFilter = true
    end
  end
  local itemDesc = ""
  if actorMapDef ~= nil then
    local itemName = actorMapDef.Name
    local itemDesc = actorMapDef.Desc
  end
  if self.itemId == ITEM_INSTRUCTION and self.gridIndex >= 0 then
    local userdata_str = ClientBackpack:getGridUserdataStr(self.gridIndex)
    if string.len(userdata_str) ~= 0 then
      local InstructionTitle, InstructionValue, InstructionTable, InstructionSwitchTable = InstructionParse(userdata_str)
      local transTitle = TranslateMgr:getInstructionChipTranslate(InstructionTitle)
      if transTitle then
        InstructionTitle = transTitle
      end
      if Utf8StringLen(InstructionTitle) > 6 then
        itemName = Utf8StringSub(InstructionTitle, 6) .. "..."
      elseif Utf8StringLen(InstructionTitle) ~= 0 then
        itemName = InstructionTitle
      end
    end
    needFilter = true
  end
  if itemDef.Type == ITEM_TYPE_VEHICLE and self.gridIndex >= 0 then
    local def = ItemDefCsv:get(10112)
    local userdata_str = ClientBackpack:getGridUserdataStr(self.gridIndex) or ""
    gird_userdatastr = userdata_str
    local data = JSON:decode(userdata_str)
    if data and data.itemname and data.itemname ~= "" then
      itemName = data.itemname
    else
      itemName = def.Name
    end
    if data and data.itemdesc and data.itemdesc ~= "" then
      itemDesc = data.itemdesc
    else
      itemDesc = def.Desc
    end
    local transItemName = ""
    local transItemDesc = ""
    if data and data.id then
      transItemName, transItemDesc = TranslateMgr:getWorkShopTranslate(data.id, itemName, itemDesc)
      if transItemName then
        itemName = transItemName
      end
      if transItemDesc then
        itemDesc = transItemDesc
      end
    end
    needFilter = true
  end
  if self.itemId == ITEM_LETTERS and self.gridIndex >= 0 then
    local userdata_str = ClientBackpack:getGridUserdataStr(self.gridIndex)
    if string.len(userdata_str) ~= 0 then
      local uin, author, title, context, _, LetterCanSave, LetterChangeTime, OldLettersTitle, OldLettersContext = LettersParse(userdata_str)
      if not CheckEnableShow(LetterChangeTime) then
        if OldLettersTitle and OldLettersTitle ~= "" then
          if Utf8StringLen(OldLettersTitle) > 6 then
            itemName = Utf8StringSub(OldLettersTitle, 6) .. "..."
          else
            itemName = OldLettersTitle
          end
        else
          itemName = ""
        end
        if OldLettersContext and OldLettersContext ~= "" then
          if Utf8StringLen(OldLettersContext) > 40 then
            itemDesc = Utf8StringSub(OldLettersContext, 40) .. "..."
          else
            itemDesc = OldLettersContext
          end
        else
          itemDesc = GetS(321000)
        end
      else
        if Utf8StringLen(title) > 6 then
          itemName = Utf8StringSub(title, 6) .. "..."
        else
          itemName = title
        end
        if Utf8StringLen(context) > 40 then
          itemDesc = Utf8StringSub(context, 40) .. "..."
        else
          itemDesc = context
        end
      end
      self.itemId = ITEM_LETTERS_USED
      itemDef = ItemDefCsv:get(self.itemId)
      local tex = MiniuiGetModelIconParams(self.itemId)
      if itemDef == nil then
        self:onCloseByclick()
        return
      end
      if self.view.widgets.icon_itemBox ~= nil then
        if tex then
          self.view.widgets.icon_itemBox:setTexture(tex)
        else
          tex = MiniuiGetItemIconTexture(self.itemId)
          if tex then
            self.view.widgets.icon_itemBox:setTexture(tex)
          end
        end
        local userdata_str = ""
        if self.gridIndex > 0 then
          userdata_str = ClientBackpack:getGridUserdataStr(self.gridIndex) or ""
        end
        MiniuiSetItemIcon(self.itemId, self.view.widgets.icon_itemBox, userdata_str)
        self.view.widgets.icon_itemBox:setColor({
          r = 255,
          g = 255,
          b = 255
        })
      end
      self.view.widgets.icon_itemBox:setVisible(true)
    end
    needFilter = true
  end
  if self.itemId == ITEM_MUSIC_PU and self.gridIndex >= 0 then
    local userdata_str = ClientBackpack:getGridUserdataStr(self.gridIndex)
    if string.len(userdata_str) ~= 0 then
      local tabs = JSON:decode(userdata_str)
      itemName = tabs.name
      itemDesc = tabs.des
      if Utf8StringLen(itemName) > 6 then
        itemName = Utf8StringSub(itemName, 6) .. "..."
      end
      if Utf8StringLen(itemDesc) > 40 then
        itemDesc = Utf8StringSub(itemDesc, 40) .. "..."
      end
      itemDef = ItemDefCsv:get(self.itemId)
    end
    needFilter = true
  end
  if self.itemId == ITEM_BOOK and self.gridIndex >= 0 then
    local userdata_str = ClientBackpack:getGridUserdataStr(self.gridIndex)
    if string.len(userdata_str) ~= 0 then
      local bookTab = JSON:decode(userdata_str)
      print("UpdateMItemTipsFrameInfo", bookTab)
      local lang = get_game_lang()
      if bookTab and bookTab.multiLangName and bookTab.multiLangName ~= "" then
        bookTab.multiLangName = JSON:decode(bookTab.multiLangName)
        if bookTab.multiLangName.originalID and lang ~= bookTab.multiLangName.originalID and bookTab.multiLangName.textList[tostring(lang)] then
          bookTab.title = bookTab.multiLangName.textList[tostring(lang)]
        end
      end
      if bookTab and bookTab.multiLangDetails and bookTab.multiLangDetails ~= "" then
        bookTab.multiLangDetails = JSON:decode(bookTab.multiLangDetails)
        if bookTab.multiLangDetails.originalID and lang ~= bookTab.multiLangDetails.originalID and bookTab.multiLangDetails.textList[tostring(lang)] then
          bookTab.context = bookTab.multiLangDetails.textList[tostring(lang)]
        end
      end
      local transTitle = TranslateMgr:getBookTitleTranslate(bookTab.title)
      local transContent = TranslateMgr:getBookContentTranslate(bookTab.context)
      if transTitle then
        bookTab.title = transTitle
      end
      if transContent then
        bookTab.context = transContent
      end
      if 6 < Utf8StringLen(bookTab.title) then
        itemName = Utf8StringSub(bookTab.title, 6) .. "..."
      else
        itemName = bookTab.title
      end
      if 40 < Utf8StringLen(bookTab.context) then
        itemDesc = Utf8StringSub(bookTab.context, 40) .. "..."
      else
        itemDesc = bookTab.context
      end
      itemDef = ItemDefCsv:get(self.itemId)
    end
    needFilter = true
  end
  if self.itemId == ITEM_BLUEPRINT and self.gridIndex >= 0 then
    Log("UpdateMItemTipsFrameInfo: BluePrint:")
    local userdata_str = ClientBackpack:getGridUserdataStr(self.gridIndex)
    Log("tipsGridIndex = " .. self.gridIndex)
    Log("userdata_str = " .. userdata_str)
    if string.len(userdata_str) ~= 0 then
      local uin, author, title, context, filename, dimX, dimY, dimZ = BlueprintStringParse(userdata_str)
      Log("uin = " .. uin)
      Log("author = " .. author)
      Log("title = " .. title)
      Log("context = " .. context)
      Log("filename = " .. filename)
      Log("dimX = " .. dimX)
      Log("dimY = " .. dimY)
      Log("dimZ = " .. dimZ)
      if dimX then
        dimX = tonumber(dimX)
        if dimX < 0 then
          dimX = 0 - dimX
        end
      end
      if dimY then
        dimY = tonumber(dimY)
        if dimY < 0 then
          dimY = 0 - dimY
        end
      end
      if dimZ then
        dimZ = tonumber(dimZ)
        if dimZ < 0 then
          dimZ = 0 - dimZ
        end
      end
      local transTitle = TranslateMgr:getBluePrintTranslate(title)
      if transTitle then
        title = transTitle
      end
      if Utf8StringLen(title) > 6 then
        itemName = Utf8StringSub(title, 6) .. "..."
      else
        itemName = title
      end
      local desc = GetS(352) .. "\239\188\154" .. author .. "\n" .. GetS(9188) .. "\239\188\154" .. "x = " .. dimX .. ", y = " .. dimY .. ", z = " .. dimZ
      itemDesc = desc
    end
    needFilter = true
  end
  if needFilter then
    DefMgr:filterStringDirect(itemName)
    if itemName ~= "" then
      self.view.widgets.text_ItemName:setText(GenerateUBBStr(ReplaceItemIdToItemName(itemName)))
    end
    if itemDesc ~= nil then
      DefMgr:filterStringDirect(itemDesc)
    end
  end
  if g_VillageEggs[self.itemId] and self.gridIndex > 0 then
    itemName = getEggItemName(self.itemId, self.gridIndex)
    self.view.widgets.text_ItemName:setText(GenerateUBBStr(ReplaceItemIdToItemName(itemName)))
  end
  local ItemNameSize = self.view.widgets.text_ItemName:getTextSize()
  self.view.widgets.text_ItemName:setWidth(ItemNameSize.width + 10)
  if itemDef.Type == ITEM_TYPE_PACK then
    itemEditTypeName = GetS(21754)
  end
  self.view.widgets.text_itemType:setText(itemEditTypeName)
  local itemTypeSize = self.view.widgets.text_itemType:getTextSize()
  self.view.widgets.text_itemType:setWidth(itemTypeSize.width + 10)
  self.view.widgets.bkg_itemType:setWidth(itemTypeSize.width + 12)
  if itemEditTypeName == nil or itemEditTypeName == "" then
    self.view.widgets.text_itemType:setVisible(false)
    self.view.widgets.bkg_itemType:setVisible(false)
  end
  self.view.widgets.text_helpAlt:setText(GetS(3545))
  local itemUnlockWay = ""
  itemUnlockWay = itemDef.UnlockWay
  local itemGameMod
  if itemDef.gamemod then
    itemGameMod = tolua.cast(itemDef.gamemod, "GameMod")
  end
  if itemDef.gamemod and itemGameMod and itemGameMod.getIsCCModType and not itemGameMod:getIsCCModType(CCModType_National) and itemDef.gamemod.getName then
    local modname = itemDef.gamemod:getName()
    itemUnlockWay = modname
    self.view.widgets.text_itemUnlockWay:setText(GetS(4058) .. ":" .. itemUnlockWay)
  elseif actorMapDef ~= nil and actorMapDef.gamemod ~= nil and actorMapDef.gamemod.getName then
    local modname = actorMapDef.gamemod:getName()
    itemUnlockWay = modname
    self.view.widgets.text_itemUnlockWay:setText(GetS(4058) .. ":" .. itemUnlockWay)
  elseif itemUnlockWay ~= "" and itemUnlockWay ~= nil then
    self.view.widgets.text_itemUnlockWay:setText("<font color='#FF8920' size='16'>" .. GetS(667) .. ":</font>" .. itemUnlockWay)
  end
  self.view.widgets.text_itemUnlockWay:setVisible(false)
  local showText = ""
  if itemDef.Desc ~= nil and itemDef.Desc ~= "" and itemDesc == "" then
    local desc = itemDef.Desc
    local _, count = desc:gsub("%@item%_", "")
    print(count)
    local resultDesc = desc
    if 0 < count then
      for i = 1, count do
        local _, resultCount = resultDesc:gsub("%@item%_", "")
        if 0 < resultCount then
          local itemIdString = resultDesc:match("%@item%_.-%#")
          if itemIdString ~= nil and itemIdString ~= "" and string.len(itemIdString) > 7 then
            local itemId = itemIdString:sub(7, string.len(itemIdString) - 1)
            itemId = tonumber(itemId)
            if itemId == nil then
              return
            end
            local itemDef = ItemDefCsv:get(itemId)
            local num = i
            local repleaseName = itemDef and itemDef.Name or ""
            local str_tmp = string.format("<input type='button'  name='%s' width='30' height='30' />", "DescBtn_" .. itemId .. "_" .. num)
            table.insert(self.allBtnName, "DescBtn_" .. itemId .. "_" .. num)
            repleaseName = " " .. str_tmp .. "%#c0aba1d" .. "  " .. repleaseName .. "%#n"
            local repleaseDesc = string.gsub(resultDesc, itemIdString, repleaseName, 1)
            resultDesc = repleaseDesc
          end
        end
      end
    end
    showText = GenerateUBBStr(resultDesc)
  elseif itemDesc ~= nil and itemDesc ~= "" then
    showText = GenerateUBBStr(itemDesc)
  end
  showText = string.gsub(showText, "\n", "<br/>")
  showText = GenerateUBBStr(showText) .. "<br/><input type='button'  width='10' height='10' /><br/>"
  local getWayShowFlag = true
  if itemDef.CopyID and 0 < itemDef.CopyID then
    getWayShowFlag = false
  end
  if getWayShowFlag and itemDef.GetWay ~= "" then
    local tmp_str = "<font color='#FF8920' size='16'>" .. GetS(80322) .. ":" .. "</font><br/>"
    if itemDef.GetWay ~= nil and itemDef.GetWay ~= "" then
      local desc = itemDef.GetWay
      local _, count = desc:gsub("%@item%_", "")
      print(count)
      local resultDesc = desc
      if 0 < count then
        for i = 1, count do
          local _, resultCount = resultDesc:gsub("%@item%_", "")
          if 0 < resultCount then
            local itemIdString = resultDesc:match("%@item%_.-%#")
            if itemIdString ~= nil and itemIdString ~= "" and string.len(itemIdString) > 7 then
              local itemId = itemIdString:sub(7, string.len(itemIdString) - 1)
              itemId = tonumber(itemId)
              if itemId == nil then
                return
              end
              local itemDef = ItemDefCsv:get(itemId)
              local num = i
              local repleaseName = itemDef and itemDef.Name or ""
              local str_tmp = string.format("<input type='button'  name='%s' width='30' height='30' />", "GetWayBtn_" .. itemId .. "_" .. num)
              table.insert(self.allBtnName, "GetWayBtn_" .. itemId .. "_" .. num)
              repleaseName = " " .. str_tmp .. "%#c0aba1d" .. "  " .. repleaseName .. "%#n"
              local repleaseDesc = string.gsub(resultDesc, itemIdString, repleaseName, 1)
              resultDesc = repleaseDesc
            end
          end
        end
      end
      showText = showText .. tmp_str .. GenerateUBBStr(resultDesc) .. [[

<input type='button'  width='10' height='10' /><br/>]]
    end
  end
  local toolDef = DefMgr:getToolDef(self.itemId)
  if toolDef ~= "" then
    local tmp_str = "<font color='#FF8920' size='16'>" .. GetS(80323) .. ":" .. "</font><br/>"
    local num, attrString = self:_UpdateToolAndFoodAndEnchantAttr(self.itemId, self.gridIndex)
    if attrString ~= "" then
      showText = showText .. tmp_str .. attrString .. "<input type='button'  width='10' height='10' /><br/>"
    end
  end
  local furnaceDef = DefMgr:getFurnaceDefByResult(self.itemId)
  if furnaceDef ~= nil and furnaceDef.Type == 0 then
    local tmp_str = "<font color='#FF8920' size='16'>" .. GetS(80324) .. ":" .. "</font>"
    showText = showText .. tmp_str .. "<br/>"
    local itemid = furnaceDef.MaterialID
    local num = furnaceDef.ResultNum
    itemid = tonumber(itemid)
    if itemid == nil then
      return
    end
    if ItemDefCsv:get(itemid) ~= nil then
      text = "   " .. ItemDefCsv:get(itemid).Name .. "\195\151" .. num
    end
    local str_tmp = string.format("<input type='button'  name='%s' width='30' height='30' />%s<br/><input type='button'  width='10' height='10' /><br/><input type='button'  width='10' height='10' /><br/>", "furnaceBtn_" .. itemid .. "_" .. num, text)
    showText = showText .. str_tmp
    table.insert(self.allBtnName, "furnaceBtn_" .. itemid .. "_" .. num)
  end
  local craftTableCount = DefMgr:getCraftingDefNumCount(self.itemId) or 0
  local indexT = ""
  self.view.widgets.main_text:setLinkUnderLineShow(false)
  local craftItemText = {}
  if self.itemId >= 540000 and self.itemId <= 545000 then
    craftTableCount = 0
  end
  for j = 1, craftTableCount do
    local t_craftingInfo = {}
    local craftingDef = DefMgr:findCraftingBySort(self.itemId, j)
    if craftingDef ~= nil then
      t_craftingInfo = self:GetCraftingInfo(craftingDef)
    end
    if 0 < #t_craftingInfo and (not IsInHomeLandMap or not IsInHomeLandMap()) then
      if 1 < craftTableCount then
        indexT = j
      end
      local tmp_str = "<font color='#FF8920' size='16'>" .. GetS(378) .. indexT .. ":" .. "</font>"
      showText = showText .. tmp_str .. "<br/>"
      local len_str = 0
      for i = 1, #t_craftingInfo do
        local itemid = t_craftingInfo[i].id
        local num = t_craftingInfo[i].num
        local text = GetS(644) .. "\195\151" .. num
        itemid = tonumber(itemid)
        if itemid == nil then
          return
        end
        if ItemDefCsv:get(itemid) ~= nil then
          text = ItemDefCsv:get(itemid).Name .. "\195\151" .. num
        end
        local str_tmp = string.format("<input type='button'  name='%s' width='30' height='30' />", "craftBtn" .. "_" .. itemid .. "_" .. num .. "_" .. j)
        table.insert(self.allBtnName, "craftBtn" .. "_" .. itemid .. "_" .. num .. "_" .. j)
        table.insert(craftItemText, text)
        if i % 2 == 1 then
          str_tmp = str_tmp .. "<input type='button' width='190' height='30' />"
          if i == #t_craftingInfo then
            str_tmp = str_tmp .. "<br/><input type='button'  width='10' height='10' /><br/><input type='button'  width='10' height='10' /><br/>"
          end
        else
          str_tmp = str_tmp .. "<br/><input type='button'  width='10' height='10' /><br/>"
          if i == #t_craftingInfo then
            str_tmp = str_tmp .. "<br/><input type='button'  width='10' height='10' /><br/>"
          end
        end
        showText = showText .. str_tmp
      end
    end
  end
  local canRecycle = false
  local isItemLock = false
  local canUnLock = false
  local recycleDef = DefMgr:getRecycleDef(itemDef.InvolvedID)
  if recycleDef ~= nil and 0 < AccountManager:getAccountData():getAccountItemNum(recycleDef.ID) then
    canRecycle = true
  end
  if 0 < itemDef.UnlockFlag then
    if isItemUnlockByItemId(self.itemId) then
      isItemLock = false
      canUnLock = false
    else
      isItemLock = true
      if itemDef.UnlockType == 3 or itemDef.UnlockType == 5 then
        local hasNum = AccountManager:getAccountData():getAccountItemNum(itemDef.InvolvedID)
        local needNum = itemDef.ChipNum
        if hasNum >= needNum or itemDef.UnlockType == 5 then
          canUnLock = true
        else
          canUnLock = false
        end
      elseif itemDef.UnlockType == 4 then
        canUnLock = true
      end
    end
  end
  if isItemLock == true and itemUnlockWay ~= "" and itemUnlockWay ~= nil then
    self.view.widgets.text_itemUnlockWay:setVisible(true)
    local tmp_str = "<font color='#FF8920' size='16'>" .. GetS(667) .. ":" .. "</font>"
    local unlockItemDef = ItemDefCsv:get(itemDef.InvolvedID)
    local itemid = 0
    local num = 0
    if unlockItemDef ~= nil then
      itemid = unlockItemDef.ID
      num = itemDef.ChipNum
    end
    if itemid ~= 0 then
      showText = showText .. tmp_str .. "<br/>"
      local text = ""
      if ItemDefCsv:get(itemid) ~= nil then
        text = "    " .. ItemDefCsv:get(itemid).Name .. "\195\151" .. num
      end
      local str_tmp = string.format("<input type='button'  name='%s' width='30' height='30' />%s<br/><input type='button'  width='10' height='10' /><br/><input type='button'  width='10' height='10' /><br/>", "UnlockWayBtn_" .. itemid .. "_" .. num, text)
      showText = showText .. str_tmp
      table.insert(self.allBtnName, "UnlockWayBtn_" .. itemid .. "_" .. num)
    end
  elseif itemUnlockWay ~= "" and itemUnlockWay ~= nil then
    self.view.widgets.text_itemUnlockWay:setVisible(true)
  end
  if canRecycle == true and recycleDef ~= "" and recycleDef ~= nil and isItemLock == false then
    local tmp_str = "<font color='#48CC13' size='16'>" .. GetS(668) .. ":" .. "</font>"
    showText = showText .. tmp_str .. "<br/>"
    for i = 1, Max_Recycle_Get do
      local getRecycleItemDef = ItemDefCsv:get(recycleDef.GetID[i - 1])
      local price = recycleDef.GetNum[i - 1]
      local total = AccountManager:getAccountData():getAccountItemNum(itemDef.InvolvedID)
      local itemid = 0
      local num = 0
      if getRecycleItemDef ~= nil then
        itemid = getRecycleItemDef.ID
        num = total * recycleDef.GetNum[i - 1]
      end
      if itemid ~= 0 then
        local text = ""
        if ItemDefCsv:get(itemid) ~= nil then
          text = "    " .. getRecycleItemDef.Name .. "\195\151" .. num
          if i == 1 then
            local total = AccountManager:getAccountData():getAccountItemNum(itemDef.InvolvedID)
            text = text .. "   (" .. GetS(728) .. "\195\151" .. total .. ")"
          end
        end
        local str_tmp = string.format("<input type='button'  name='%s' width='30' height='30' />%s<br/><input type='button'  width='10' height='10' /><br/>", "RecycleBtn_" .. itemid .. "_" .. num, text)
        showText = showText .. str_tmp
        table.insert(self.allBtnName, "RecycleBtn_" .. itemid .. "_" .. num)
      end
    end
    showText = showText .. "<input type='button'  width='10' height='10' /><br/>"
  end
  local isPack = false
  if itemDef.Type == ITEM_TYPE_PACK then
    isPack = true
    local packDef = DefMgr:getPackGiftDefByItemID(itemDef.ID)
    if packDef then
      if packDef.iPackType == 0 then
        showText = showText .. GetS(21756) .. ":" .. GetS(21757) .. [[

<br/>]]
        showText = showText .. GetS(21808, packDef:getPackItemListSize())
      elseif packDef.iPackType == 1 then
        local pNum = packDef:getPackItemListSize()
        showText = showText .. GetS(21756) .. ":" .. GetS(21760) .. [[

<br/>]]
        showText = showText .. GetS(21807, pNum, packDef.iMaxOpenNum)
      end
      if packDef.iNeedCostItem == 0 then
      else
        local tmp_str = "<font color='#FF8920' size='16'>" .. GetS(21809) .. ":" .. "</font>"
        local itemid = math.floor(packDef.iCostItemInfo / 1000)
        local needItemDef = ItemDefCsv:get(itemid)
        if needItemDef == nil then
          return
        end
        local num = 0
        if needItemDef ~= nil then
          num = packDef.iCostItemInfo % 1000
        end
        if itemid ~= 0 then
          showText = showText .. tmp_str .. "<br/>"
          local text = ""
          if ItemDefCsv:get(itemid) ~= nil then
            text = "    " .. ItemDefCsv:get(itemid).Name .. "\195\151" .. num
          end
          local str_tmp = string.format("<input type='button'  name='%s' width='30' height='30' />%s<br/>", "NeedItemBtn_" .. itemid .. "_" .. num, text)
          showText = showText .. str_tmp
          table.insert(self.allBtnName, "NeedItemBtn_" .. itemid .. "_" .. num)
        end
        showText = showText .. "<input type='button'  width='10' height='10' /><br/>"
      end
    end
    self.allBtnName = {}
    itemDef.TypeDesc = GetS(21754)
  end
  local haveItemSkin = self:SetItemSkinIcon()
  self.view.widgets.main_text:setWidth(435)
  self.view.widgets.main_text:setText(showText)
  local craftCount = 1
  if #self.allBtnName >= 1 then
    for i = 1, #self.allBtnName do
      local btnName = self.allBtnName[i]
      local pos_beg = 1
      local pos_end = string.find(btnName, "_")
      local itemid = 0
      local num = 0
      local typeItem = string.sub(btnName, pos_beg, pos_end - 1)
      if pos_end ~= nil then
        if typeItem == "craftBtn" then
          local _, _, craftBtn, id, n, j = string.find(btnName, "(%w+)_(%w+)_(%w+)_(%w+)")
          itemid = id
          num = n
        else
          local _, _, craftBtn, id, n = string.find(btnName, "(%w+)_(%w+)_(%w+)")
          itemid = id
          num = n
        end
      end
      local btnObj = self.view.widgets.main_text:getHtmlUIObject(btnName)
      if btnObj then
        local tmpBottom = UIPackage:createObject("adventure", "newItemTipsFrame_itemBtn")
        btnObj:addChild(tmpBottom)
        btnObj:retain()
        local btn_info = btnObj:getChild("")
        GetInst("MiniUIEventDispatcher"):addEventListener(btn_info, UIEventType_Click, function(obj, context)
          tips_icon_click(obj, context, false, self.curPX, self.curPY)
        end)
        local icon = btn_info:getChild("icon")
        local text_id = btn_info:getChild("text_id")
        local richText_item = btn_info:getChild("richText_item")
        if typeItem == "craftBtn" then
          richText_item:setVisible(true)
          richText_item:setText(craftItemText[craftCount])
          craftCount = craftCount + 1
        end
        text_id:setText(itemid)
        if icon ~= nil then
          local tex = MiniuiGetModelIconParams(itemid)
          if tex then
            icon:setTexture(tex)
          else
            tex = MiniuiGetItemIconTexture(itemid)
            if tex then
              icon:setTexture(tex)
            end
          end
          icon:setVisible(true)
        end
      end
    end
  end
  local contentSize = self.view.widgets.main_text:getTextSize()
  local heigh_tmp = self.view.widgets.main_text:getHeight()
  if heigh_tmp <= 340 then
    self.view.widgets.png_scrollDown:setVisible(false)
    self.view.widgets.bkg_tips:setHeight(contentSize.height + 180)
    self.view.widgets.bkg_down:setHeight(contentSize.height + 10)
    self.view.widgets.item_scrollPane:setHeight(self.view.widgets.bkg_down:getHeight() - 5)
  else
    self.view.widgets.bkg_tips:setHeight(540)
    self.view.widgets.item_scrollPane:setHeight(365)
    self.view.widgets.bkg_down:setHeight(370)
  end
  self.ScreenWidth = GetScreenWidth()
  self.ScreenHeight = GetScreenHeight()
  local scalX = GetScreenWidth() / 1280
  local scalY = GetScreenHeight() / 720
  local x = self.curPX
  local y = self.curPY
  local a = scalX - 1
  local b = scalY - 1
  local curPX_tmp = x - x * a / 1.8
  local curPY_tmp = y - y * b / 2
  local bkg_tips_tmp = self.view.widgets.bkg_tips:getPosition()
  local bkg_tips_posG = self.view.widgets.bkg_tips:localToGlobal(self.view.widgets.bkg_tips:getPosition())
  bkg_tips_posG = bkg_tips_tmp
  local bkg_tips_heigh_tmp = self.view.widgets.bkg_tips:getHeight()
  local offset = 0
  if self.curPY > self.ScreenHeight / 2 then
    if self.curPY > self.ScreenHeight / 4 * 3 then
      bkg_tips_posG.y = curPY_tmp - bkg_tips_heigh_tmp - 30
    else
      bkg_tips_posG.y = curPY_tmp - bkg_tips_heigh_tmp / 2 - 140
    end
    if self.curPX > self.ScreenWidth / 2 then
      bkg_tips_posG.x = curPX_tmp - 550
    else
      bkg_tips_posG.x = curPX_tmp + 50
    end
  else
    if self.curPY < self.ScreenHeight / 4 then
      bkg_tips_posG.y = curPY_tmp + 60
    else
      bkg_tips_posG.y = curPY_tmp - bkg_tips_heigh_tmp / 2 + 100
    end
    if self.curPX > self.ScreenWidth / 2 then
      bkg_tips_posG.x = curPX_tmp - 550
    else
      bkg_tips_posG.x = curPX_tmp + 60
    end
  end
  local bkg_tips_pos = self.view.widgets.bkg_tips:globalToLocal(bkg_tips_posG)
  bkg_tips_pos = bkg_tips_posG
  self.view.widgets.bkg_tips:setPosition(bkg_tips_pos.x, bkg_tips_pos.y)
  self.view.widgets.item_scrollPane:setY(bkg_tips_pos.y + 110)
  self.view.widgets.icon_itemBox:setY(bkg_tips_pos.y + 20)
  self.view.widgets.bkg_down:setY(bkg_tips_pos.y + 110)
  self.view.widgets.bkg_itemIcon:setY(bkg_tips_pos.y + 15)
  self.view.widgets.text_ItemName:setY(bkg_tips_pos.y + 11)
  self.view.widgets.text_ItemName:setX(bkg_tips_pos.x + 98)
  self.view.widgets.bkg_itemType:setY(bkg_tips_pos.y + 45)
  self.view.widgets.text_itemUnlockWay:setY(bkg_tips_pos.y + 68)
  local pos_tmp_text_itemUnlockWay = self.view.widgets.text_itemUnlockWay:getPosition()
  self.view.widgets.text_itemUnlockWay:setX(pos_tmp_text_itemUnlockWay.x + -5)
  self.view.widgets.png_scrollDown:setY(bkg_tips_pos.y + bkg_tips_heigh_tmp - 100)
  self.view.widgets.text_helpAlt:setY(bkg_tips_pos.y + bkg_tips_heigh_tmp - 40)
  self.view.widgets.btn_close_small:setY(bkg_tips_pos.y + 2)
  local pos_tmp_bkg_itemType = self.view.widgets.bkg_itemType:getPosition()
  self.view.widgets.bkg_itemType:setX(pos_tmp_bkg_itemType.x - 5)
  if self.view.widgets.text_itemUnlockWay:isVisible() == false then
    self.view.widgets.text_ItemName:setY(bkg_tips_pos.y + 11 + 7)
    self.view.widgets.bkg_itemType:setY(bkg_tips_pos.y + 44 + 10)
  end
  if haveItemSkin == true then
    self.view.widgets.bkg_itemType:setX(pos_tmp_bkg_itemType.x + 50)
    self.view.widgets.icon_custom_bkg:setY(bkg_tips_pos.y + 48)
    self.view.widgets.icon_custom_bkg:setX(bkg_tips_pos.x + 100)
  end
  if GetInst("MiniUIManager"):IsShown("VehicleAssemblyTipsAutoGen") then
    if self:showPhysicsPart() == true then
      local PhysicsPartPos = bkg_tips_pos
      if bkg_tips_pos.x > self.ScreenWidth / 4 then
        PhysicsPartPos.x = PhysicsPartPos.x - 348
      else
        PhysicsPartPos.x = PhysicsPartPos.x + 494
      end
      self.view.widgets.VehicleTipsFrame:setX(PhysicsPartPos.x)
      self.view.widgets.VehicleTipsFrame:setY(PhysicsPartPos.y)
    else
      self.view.widgets.VehicleTipsFrame:setVisible(false)
    end
  else
    self.view.widgets.VehicleTipsFrame:setVisible(false)
  end
end

function newItemTipsFrameCtrl:showPhysicsPart()
  local partDef = DefMgr:getPhysicsPartsDef(self.itemId)
  if not partDef then
    return false
  end
  local BlockNum = partDef.BlockNum
  local majorType = partDef.PartsType
  local pPartsTypeDef = DefMgr:getPhysicsPartsTypeDef(majorType, 0)
  local PartsTypeDef = DefMgr:getPhysicsPartsTypeDefWithPartsId(self.itemId)
  if not PartsTypeDef or not pPartsTypeDef then
    return false
  end
  local name = GetS(pPartsTypeDef.iStringId)
  local uv = pPartsTypeDef.sPicUrl
  if PartsTypeDef.iSubType ~= 0 then
    name = name .. "\194\183" .. GetS(PartsTypeDef.iStringId)
    uv = PartsTypeDef.sPicUrl and PartsTypeDef.sPicUrl or uv
  end
  local hp = tostring(partDef.Life)
  local power = tostring(partDef.UsePower)
  local mass = 0
  local PhysicsActorDef = PhysicsActorCsv:get(self.itemId)
  if PhysicsActorDef then
    mass = tostring(PhysicsActorDef.Mass * BlockNum * _G.vehicle_config.mass_display_ratio)
  end
  if uv ~= "" then
    local uvList = split(uv, "/")
    local uvIcon = self.view.widgets.VehicleTipsFrame:getChild(uvList[2])
    if uvIcon then
      uvIcon:setVisible(true)
    end
  else
    self.view.widgets.VehicleTipsFrame_itemIcon:setVisible(false)
  end
  self.view.widgets.VehicleTipsFrame_itemName:setText(name)
  self.view.widgets.VehicleTipsFrame_textHp:setText(GetS(12028))
  self.view.widgets.VehicleTipsFrame_textPower:setText(GetS(12029))
  self.view.widgets.VehicleTipsFrame_textKg:setText(GetS(12030))
  self.view.widgets.VehicleTipsFrame_textHp_num:setText(hp)
  self.view.widgets.VehicleTipsFrame_textPower_num:setText(power)
  self.view.widgets.VehicleTipsFrame_textKg_num:setText(mass .. GetS(12016))
  self.view.widgets.VehicleTipsFrame:setVisible(true)
  return true
end

function newItemTipsFrameCtrl:onKeyEvent(param)
  if param.result == 308 and GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and self.altKeyDown == false then
    self.altKeyDown = true
    if self.view.widgets.text_helpAlt ~= nil and self.view.widgets.btn_close ~= nil then
      self.view.widgets.text_helpAlt:setVisible(false)
      self.view.widgets.btn_close:setVisible(true)
      if not self.ScreenWidth or not self.ScreenHeight then
        self.ScreenWidth = GetScreenWidth()
        self.ScreenHeight = GetScreenHeight()
      end
      self.view.widgets.btn_close:setSize(self.ScreenWidth, self.ScreenHeight)
      self.view.widgets.btn_close_small:setVisible(true)
      local itemDef = ItemDefCsv:get(self.itemId)
      local itemUnlockWay = itemDef.UnlockWay
      local canRecycle = false
      local isItemLock = false
      local recycleDef = DefMgr:getRecycleDef(itemDef.InvolvedID)
      local has2btn = 0
      if recycleDef ~= nil and 0 < AccountManager:getAccountData():getAccountItemNum(recycleDef.ID) then
        canRecycle = true
      end
      if 0 < itemDef.UnlockFlag then
        if isItemUnlockByItemId(self.itemId) then
          isItemLock = false
        else
          isItemLock = true
        end
      end
      if isItemLock == true or canRecycle == true then
        has2btn = has2btn + 1
        self.view.widgets.btn_left:setVisible(true)
        local bkg_tips_pos = self.view.widgets.bkg_tips:getPosition()
        local bkg_tips_heigh_tmp = self.view.widgets.bkg_tips:getHeight()
        local height_btn_left = self.view.widgets.btn_left:getHeight()
        self.view.widgets.btn_left:setY(bkg_tips_pos.y + bkg_tips_heigh_tmp - height_btn_left - 5)
        local width_bkg_tips = self.view.widgets.bkg_tips:getWidth()
        local width_btn_left = self.view.widgets.btn_left:getWidth()
        self.view.widgets.btn_left:setX(bkg_tips_pos.x + width_bkg_tips / 2 - width_btn_left / 2)
        local text_btn = self.view.widgets.btn_left:getChild("text_btn")
        local text_id = self.view.widgets.btn_left:getChild("text_id")
        if isItemLock == true then
          text_btn:setText(GetS(4771))
          text_id:setText("1")
        elseif canRecycle == true then
          text_btn:setText(GetS(669))
          text_id:setText("2")
        end
      end
      if GetClientInfo():isPC() and IsRoomOwner() and not GetInst("MiniUIManager"):IsShown("FruitPokedexFrameAutoGen") then
        has2btn = has2btn + 1
        self.view.widgets.btn_right:setVisible(true)
        local bkg_tips_pos = self.view.widgets.bkg_tips:getPosition()
        local bkg_tips_heigh_tmp = self.view.widgets.bkg_tips:getHeight()
        local height_btn_right = self.view.widgets.btn_right:getHeight()
        self.view.widgets.btn_right:setY(bkg_tips_pos.y + bkg_tips_heigh_tmp - height_btn_right - 5)
        local width_bkg_tips = self.view.widgets.bkg_tips:getWidth()
        local width_btn_right = self.view.widgets.btn_right:getWidth()
        self.view.widgets.btn_right:setX(bkg_tips_pos.x + width_bkg_tips / 2 - width_btn_right / 2)
        local text_btn = self.view.widgets.btn_right:getChild("text_btn")
        if CheckAllServerBan(self.itemId) or self:isBanIconShow(self.itemId) then
          text_btn:setText(GetS(3547))
        else
          text_btn:setText(GetS(3546))
        end
      end
      if not GetClientInfo():isPC() and 0 <= self.gridIndex and IsEquip(self.gridIndex) and (getglobal("RoleFrame"):IsShown() or GetInst("MiniUIManager"):IsShown("RoleFrame")) then
        has2btn = has2btn + 1
        self.view.widgets.btn_left:setVisible(true)
        local bkg_tips_pos = self.view.widgets.bkg_tips:getPosition()
        local bkg_tips_heigh_tmp = self.view.widgets.bkg_tips:getHeight()
        local height_btn_left = self.view.widgets.btn_left:getHeight()
        self.view.widgets.btn_left:setY(bkg_tips_pos.y + bkg_tips_heigh_tmp - height_btn_left - 5)
        local width_bkg_tips = self.view.widgets.bkg_tips:getWidth()
        local width_btn_left = self.view.widgets.btn_left:getWidth()
        self.view.widgets.btn_left:setX(bkg_tips_pos.x + width_bkg_tips / 2 - width_btn_left / 2)
        local text_btn = self.view.widgets.btn_left:getChild("text_btn")
        local text_id = self.view.widgets.btn_left:getChild("text_id")
        if self.gridIndex >= EQUIP_START_INDEX and self.gridIndex < EQUIP_START_INDEX + 8 then
          text_btn:setText(GetS(643))
          text_id:setText("4")
        else
          text_btn:setText(GetS(814))
          text_id:setText("5")
        end
      end
      if itemDef.Type == ITEM_TYPE_PACK then
        has2btn = has2btn + 1
        self.view.widgets.btn_right:setVisible(true)
        local bkg_tips_pos = self.view.widgets.bkg_tips:getPosition()
        local bkg_tips_heigh_tmp = self.view.widgets.bkg_tips:getHeight()
        local height_btn_right = self.view.widgets.btn_right:getHeight()
        self.view.widgets.btn_right:setY(bkg_tips_pos.y + bkg_tips_heigh_tmp - height_btn_right - 5)
        local width_bkg_tips = self.view.widgets.bkg_tips:getWidth()
        local width_btn_right = self.view.widgets.btn_right:getWidth()
        self.view.widgets.btn_right:setX(bkg_tips_pos.x + width_bkg_tips / 2 - width_btn_right / 2)
        local text_btn = self.view.widgets.btn_right:getChild("text_btn")
        text_btn:setText(GetS(4756))
        local text_id = self.view.widgets.btn_right:getChild("text_id")
        text_id:setText("3")
      end
      if has2btn == 2 then
        local bkg_tips_pos = self.view.widgets.bkg_tips:getPosition()
        local width_bkg_tips = self.view.widgets.bkg_tips:getWidth()
        local width_btn_right = self.view.widgets.btn_right:getWidth()
        local width_btn_left = self.view.widgets.btn_left:getWidth()
        self.view.widgets.btn_left:setX(bkg_tips_pos.x + width_bkg_tips / 2 - width_btn_left / 2 - 100)
        self.view.widgets.btn_right:setX(bkg_tips_pos.x + width_bkg_tips / 2 - width_btn_right / 2 + 100)
      end
      if has2btn == 0 then
        local bkg_tips_tmp = self.view.widgets.bkg_tips:getPosition()
        local bkg_tips_heigh_tmp = self.view.widgets.bkg_tips:getHeight()
        self.view.widgets.bkg_tips:setHeight(bkg_tips_heigh_tmp - 35)
      end
    end
  elseif param.result ~= 308 then
    self:onCloseByclick()
  end
end

function newItemTipsFrameCtrl:banOrUnban(obj, context, itemId)
  local itemDef = ItemDefCsv:get(itemId)
  local text_btn = self.view.widgets.btn_right:getChild("text_btn")
  local text_id = self.view.widgets.btn_right:getChild("text_id"):getText()
  text_id = tonumber(text_id, 10)
  if text_id == 3 then
    ShowGiftPackFrame(0, itemId)
    self:onCloseByclick()
  elseif itemDef ~= nil then
    local state
    if CheckAllServerBan(itemId) then
      PermitsCallModuleScript("banItem", itemId, false)
      ShowGameTips(GetS(879, itemDef.Name), 3)
      state = false
      text_btn:setText(GetS(3546))
    else
      if PermitsCallModuleScript("getIgnorePermit") then
        ShowGameTips(GetS(8044))
        return
      end
      PermitsCallModuleScript("banItem", itemId, true)
      ShowGameTips(GetS(878, itemDef.Name), 3)
      state = true
      text_btn:setText(GetS(3547))
    end
    PermitsCallModuleScript("sendPermitMsg", 0)
    self:UpdateGrid2Ban(itemId, state)
  end
end

function newItemTipsFrameCtrl:MiniBeanReplaceUnlockItem(itemId)
  local itemId = itemId or self.itemId
  itemId = itemId or getglobal("MItemTipsFrameUnLockBtn"):GetClientUserData(0)
  local itemDef = ItemDefCsv:get(itemId)
  if itemDef == nil then
    return
  end
  local needNum = itemDef.ChipNum
  local hasNum = AccountManager:getAccountData():getAccountItemNum(itemDef.InvolvedID)
  local lackNum = (needNum - hasNum) * itemDef.ChipPrice
  local hasReplace = AccountManager:getAccountData():getAccountItemNum(itemDef.ReplaceID)
  if itemDef.ReplaceID == 10000 then
    hasReplace = AccountManager:getAccountData():getMiniBean()
  end
  local canUnlock = false
  if lackNum <= hasReplace then
    canUnlock = true
  elseif itemDef.ReplaceID == 10000 then
    if not IsMiniBeanEnough(lackNum) then
      return
    end
    canUnlock = true
  end
  if canUnlock then
    local function sucUnlockItemCallback()
      if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
        GetInst("MiniUIManager"):CloseUI("newItemTipsFrameAutoGen")
      end
      GameEventQue:postSimpleEvent(GameEventType.RefreshCraftView)
      if getglobal("CreateBackpackFrame"):IsShown() then
        UpdateCreateItem2UnLock(itemId)
      elseif getglobal("CraftingTableFrame"):IsShown() then
        CraftingFrame_UpdateAllGrid()
      elseif getglobal("Craft"):IsShown() then
        GetInst("UIManager"):GetCtrl("Craft"):RefreshCraftGrid()
      end
      local t_GetItems = {
        {
          id = itemDef.ID
        }
      }
      SetGameRewardFrameInfo(GetS(4892), t_GetItems, GetS(4891))
      GetMusicManager():PlaySound2D("sounds/ui/info/book_unlock.ogg", 1)
      StatisticsTools:gameEvent("ItemUnlockEvent", "\229\155\190\233\137\180\232\167\163\233\148\129", itemDef.Name, "\232\167\163\233\148\129\230\182\136\232\128\151", "\233\129\147\229\133\183\229\138\160\232\191\183\228\189\160\232\177\134")
    end
    
    if IsEnableHomeLand and IsEnableHomeLand() then
      local id = itemId
      local isMiniBean = true
      local itemplace = 1
      local costItemList = {}
      if 0 < hasNum then
        table.insert(costItemList, {
          sid = 0,
          itemId = itemDef.InvolvedID,
          num = hasNum
        })
      end
      table.insert(costItemList, {
        sid = 0,
        itemId = itemDef.ReplaceID,
        num = lackNum
      })
      resetLogIdAndSceneId()
      GetInst("HomeLandService"):ReqBuildingBagUnlock(id, isMiniBean, itemplace, costItemList, sucUnlockItemCallback)
    else
      if AccountManager:getAccountData():notifyServerUnlockItem(itemDef.InvolvedID, itemDef.ID) == 0 then
        sucUnlockItemCallback()
      else
      end
    end
  else
    local replaceDef = ItemDefCsv:get(itemDef.ReplaceID)
    local text = GetS(703)
    if replaceDef ~= nil then
      text = string.gsub(GetS(702), "@ItemName", replaceDef.Name)
    end
    ShowGameTips(text, 3)
  end
end

function newItemTipsFrameCtrl:UnlockOrRecycle(obj, context, itemId)
  local text_id = self.view.widgets.btn_left:getChild("text_id"):getText()
  text_id = tonumber(text_id, 10)
  if IsStandAloneMode() and (text_id == 1 or text_id == 2) then
    return
  end
  itemId = self.itemId
  tipsItemId = itemId
  local itemDef = ItemDefCsv:get(itemId)
  if itemDef == nil then
    return
  end
  if text_id == 1 then
    local hasNum = 0
    local needNum = itemDef.ChipNum
    if itemDef.UnlockType == 3 or itemDef.UnlockType == 5 then
      hasNum = AccountManager:getAccountData():getAccountItemNum(itemDef.InvolvedID)
    elseif itemDef.UnlockType == 4 then
      hasNum = AccountManager:getAccountData():getMiniBean()
    end
    local canUnlock = false
    if needNum <= hasNum then
      canUnlock = true
    elseif itemDef.UnlockType == 4 then
      if not IsMiniBeanEnough(needNum) then
        return
      end
      canUnlock = true
    end
    if itemDef.UnlockType == 3 and not canUnlock then
      ShowGameTips(GetS(4893), 3)
      return
    end
    if canUnlock then
      local function sucUnlockItemCallback()
        GameEventQue:postSimpleEvent(GameEventType.RefreshCraftView)
        
        if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
          GetInst("MiniUIManager"):CloseUI("newItemTipsFrameAutoGen")
        end
        if getglobal("CreateBackpackFrame"):IsShown() then
          UpdateCreateItem2UnLock(itemId)
        elseif getglobal("CraftingTableFrame"):IsShown() then
          CraftingFrame_UpdateAllGrid()
        elseif getglobal("Craft"):IsShown() then
          GetInst("UIManager"):GetCtrl("Craft"):RefreshCraftGrid()
        end
        local t_GetItems = {
          {
            id = itemDef.ID
          }
        }
        SetGameRewardFrameInfo(GetS(4892), t_GetItems, GetS(4891))
        GetMusicManager():PlaySound2D("sounds/ui/info/book_unlock.ogg", 1)
        local tips = "\233\129\147\229\133\183"
        if itemDef.UnlockType == 4 then
          tips = "\232\191\183\228\189\160\232\177\134"
        end
        StatisticsTools:gameEvent("ItemUnlockEvent", "\229\155\190\233\137\180\232\167\163\233\148\129", itemDef.Name, "\232\167\163\233\148\129\230\182\136\232\128\151", tips)
      end
      
      if IsEnableHomeLand and IsEnableHomeLand() then
        local id = itemId
        local isMiniBean = false
        local itemplace = 1
        local costItemList = {}
        table.insert(costItemList, {
          sid = 0,
          itemId = itemDef.InvolvedID,
          num = needNum
        })
        resetLogIdAndSceneId()
        GetInst("HomeLandService"):ReqBuildingBagUnlock(id, isMiniBean, itemplace, costItemList, sucUnlockItemCallback)
      elseif AccountManager:getAccountData():notifyServerUnlockItem(itemDef.InvolvedID, itemDef.ID) == 0 then
        sucUnlockItemCallback()
      end
    elseif itemDef.UnlockType == 5 then
      local lackNum = 0
      local needItemDef = ItemDefCsv:get(itemDef.InvolvedID)
      local miniPointPrice = MiniPointUnlockPokedex(itemId)
      if miniPointPrice then
        lackNum = (needNum - hasNum) * miniPointPrice
        local lackItemNum = needNum - hasNum
        local text = GetS(70831, needItemDef.Name, lackItemNum)
        StoreMsgBox(19, text, GetS(609), itemDef.InvolvedID, lackNum, needNum, itemDef.ReplaceID, function(btn)
          if btn == "left" then
            standReportEvent("614", "NOT_ENOUGH_PROPS", "Minipoint_Unlock_Button", "click")
            local miniPoint = AccountManager:getAccountData():getADPoint()
            if miniPoint >= lackNum then
              local function sucUnlockItemCallback()
                if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
                  GetInst("MiniUIManager"):CloseUI("newItemTipsFrameAutoGen")
                end
                if getglobal("CreateBackpackFrame"):IsShown() then
                  UpdateCreateItem2UnLock(itemId)
                elseif getglobal("CraftingTableFrame"):IsShown() then
                  CraftingFrame_UpdateAllGrid()
                elseif getglobal("Craft"):IsShown() then
                  GetInst("UIManager"):GetCtrl("Craft"):RefreshCraftGrid()
                end
                local t_GetItems = {
                  {
                    id = itemDef.ID
                  }
                }
                SetGameRewardFrameInfo(GetS(4892), t_GetItems, GetS(4891))
                GetMusicManager():PlaySound2D("sounds/ui/info/book_unlock.ogg", 1)
              end
              
              local isMiniDian = 1
              local itemplace = 1
              local costItemList = {}
              if 0 < hasNum then
                table.insert(costItemList, {
                  sid = 0,
                  itemId = itemDef.InvolvedID,
                  num = hasNum
                })
              end
              table.insert(costItemList, {
                sid = 0,
                itemId = 10009,
                num = lackNum
              })
              resetLogIdAndSceneId()
              GetInst("HomeLandService"):ReqPokedexUnlock(itemId, isMiniDian, itemplace, costItemList, sucUnlockItemCallback)
            else
              StoreMsgBox(13, GetS(30113), GetS(30123), -6, 0, lackNum, nil, function(btn)
                if btn == "right" then
                  standReportEvent("614", "NOT_ENOUGH_MINIPOINT", "Ad_Button", "click")
                  if IsStoreOpen and IsStoreOpen() then
                    GetInst("ShopHelper"):PlayAdBtnClicked(nil, nil, nil, 50)
                  else
                    if not GetInst("UIManager"):GetCtrl("ShopAdvert") then
                      GetInst("UIManager"):Open("ShopAdvert")
                      GetInst("UIManager"):Hide("ShopAdvert")
                    end
                    GetInst("UIManager"):GetCtrl("ShopAdvert"):PlayAdBtnClicked(nil, nil, nil, 50)
                  end
                end
              end)
              local curWatchADType, id = t_ad_data.getWatchADIDAndType(26)
              statisticsGameEventNew(1300, id or "", 50, "", "", "", GetCurrentCSRoomId())
              standReportEvent("614", "NOT_ENOUGH_MINIPOINT", "-", "view")
              standReportEvent("614", "NOT_ENOUGH_MINIPOINT", "Ad_Button", "view")
            end
          elseif btn == "right" then
            if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
              GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):MiniBeanReplaceUnlockItem(itemId)
            end
            standReportEvent("614", "NOT_ENOUGH_PROPS", "Minibean_Unlock_Button", "click")
          end
        end)
        if getglobal("PokedexSeriesBox") then
          getglobal("PokedexSeriesBox"):setDealMsg(false)
        end
        standReportEvent("614", "NOT_ENOUGH_PROPS", "Minibean_Unlock_Button", "view")
        standReportEvent("614", "NOT_ENOUGH_PROPS", "Minipoint_Unlock_Button", "view")
      else
        lackNum = (needNum - hasNum) * itemDef.ChipPrice
        local replaceDef = ItemDefCsv:get(itemDef.ReplaceID)
        if replaceDef ~= nil then
          local lackItemNum = needNum - hasNum
          local text = GetS(670, needItemDef.Name, lackItemNum, replaceDef.Name)
          StoreMsgBox(7, text, GetS(609), itemDef.InvolvedID, lackNum, needNum, itemDef.ReplaceID)
          GetInst("UGCCommon"):DispatchStoreMsgBoxUI("\233\129\147\229\133\183\228\184\141\232\182\179\232\167\163\233\148\129\230\150\185\229\157\151")
          local str = itemDef.ID
          if getglobal("PokedexSeriesBox") then
            getglobal("PokedexSeriesBox"):setDealMsg(false)
          end
          standReportEvent("614", "NOT_ENOUGH_PROPS", "Minibean_Unlock_Button", "view")
        end
      end
      standReportEvent("614", "NOT_ENOUGH_PROPS", "-", "view")
    end
  elseif text_id == 2 then
    local recycleDef = DefMgr:getRecycleDef(itemDef.InvolvedID)
    if recycleDef == nil then
      return
    end
    local hasNum = AccountManager:getAccountData():getAccountItemNum(recycleDef.ID)
    if AccountManager:getAccountData():notifyServerOpItemReclaim(recycleDef.ID, hasNum) == 0 then
      local hasExp = false
      for i = 1, Max_Recycle_Get do
        local GetItemDef = ItemDefCsv:get(recycleDef.GetID[i - 1])
        if GetItemDef ~= nil then
          local num = recycleDef.GetNum[i - 1] * hasNum
          ShowGameTips(GetS(3800, GetItemDef.Name, num), 3)
          if recycleDef.GetID[i - 1] == 10001 then
            hasExp = true
          end
        end
      end
      self:onCloseByclick()
      if hasExp and getglobal("HomeChestFrame") and getglobal("HomeChestFrame"):IsShown() then
        if getglobal("HomeChestFrameFriendRoleInfo"):IsShown() then
          press_btn("HomeChestFrameBackBtn")
        end
        HomeChestMgr:requestChestTreeReq(AccountManager:getUin())
      end
    end
  elseif text_id == 3 then
    ShowGiftPackFrame(0, itemDef.ID)
    self:onCloseByclick()
  elseif text_id == 4 then
    DeEquip2Grid(self.gridIndex)
    self:onCloseByclick()
  elseif text_id == 5 then
    WearEquip2Grid(self.gridIndex)
    self:onCloseByclick()
  end
end

function newItemTipsFrameCtrl:UpdateGrid2Ban(itemId, state)
  if getglobal("CreateBackpackFrame"):IsShown() then
    local t_itemDef = GetItemDefTable2CreateType()
    local listview = getglobal("CreateBox")
    for i = 1, CREATE_BACKPACK_MAX do
      if i <= #t_itemDef and t_itemDef[i].ID == itemId then
        local cell = listview:cellAtIndex(i - 1)
        if cell then
          local ban = getglobal(cell:GetName() .. "Ban")
          local icon = getglobal(cell:GetName() .. "Icon")
          if state then
            ban:Show()
            icon:SetGray(true)
            break
          end
          if t_itemDef[i].UnlockFlag > 0 and not isItemUnlockByItemId(t_itemDef[i].ID) then
            icon:SetGray(true)
          else
            icon:SetGray(false)
          end
          ban:Hide()
          break
        end
      end
    end
    for i = 1, MAX_SHORTCUT do
      local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
      local gridItemId = ClientBackpack:getGridItem(grid_index)
      if gridItemId == itemId then
        local ban = getglobal("CreateBackpackFrameShortcutGrid" .. i .. "Ban")
        local icon = getglobal("CreateBackpackFrameShortcutGrid" .. i .. "Icon")
        if state then
          ban:Show()
          icon:SetGray(true)
          break
        end
        if t_itemDef[i].UnlockFlag > 0 and not isItemUnlockByItemId(t_itemDef[i].ID) then
          icon:SetGray(true)
        else
          icon:SetGray(false)
        end
        ban:Hide()
        break
      end
    end
  end
  if getglobal("RoleFrame"):IsShown() then
    for i = 1, BACK_PACK_GRID_MAX do
      local grid_index = i + BACKPACK_START_INDEX - 1
      local gridItemId = ClientBackpack:getGridItem(grid_index)
      if gridItemId == itemId then
        local ban = getglobal("RoleFrameBackpackGrid" .. i .. "Ban")
        local icon = getglobal("RoleFrameBackpackGrid" .. i .. "Icon")
        if state then
          ban:Show()
          icon:SetGray(true)
        else
          ban:Hide()
          icon:SetGray(false)
        end
      end
    end
    for i = 1, MAX_SHORTCUT do
      local grid_index = i + ClientBackpack:getShortcutStartIndex() - 1
      local gridItemId = ClientBackpack:getGridItem(grid_index)
      if gridItemId == itemId then
        local ban = getglobal("RoleFrameShortcutGrid" .. i .. "Ban")
        local icon = getglobal("RoleFrameShortcutGrid" .. i .. "Icon")
        if state then
          ban:Show()
          icon:SetGray(true)
        else
          ban:Hide()
          icon:SetGray(false)
        end
      end
    end
  elseif GetInst("MiniUIManager"):IsShown("RoleFrame") then
    GetInst("MiniUIManager"):GetCtrl("RoleFrame"):UpdateGrid2Ban(itemId, state)
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local gridItemId = ClientBackpack:getGridItem(grid_index)
    if gridItemId == itemId then
      local ban = getglobal("ToolShortcut" .. i .. "Ban")
      local icon = getglobal("ToolShortcut" .. i .. "Icon")
      if state then
        ban:Show()
        icon:SetGray(true)
      else
        ban:Hide()
        icon:SetGray(false)
      end
    end
  end
end

function newItemTipsFrameCtrl:isBanIconShow(itemId)
  local isBan = false
  if getglobal("CreateBackpackFrame"):IsShown() then
    local t_itemDef = GetItemDefTable2CreateType()
    local listview = getglobal("CreateBox")
    for i = 1, CREATE_BACKPACK_MAX do
      if i <= #t_itemDef and t_itemDef[i].ID == itemId then
        local cell = listview:cellAtIndex(i - 1)
        if cell then
          local ban = getglobal(cell:GetName() .. "Ban")
          local icon = getglobal(cell:GetName() .. "Icon")
          if ban:IsShown() then
            isBan = true
            break
          end
          isBan = false
          break
        end
      end
    end
    for i = 1, MAX_SHORTCUT do
      local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
      local gridItemId = ClientBackpack:getGridItem(grid_index)
      if gridItemId == itemId then
        local ban = getglobal("CreateBackpackFrameShortcutGrid" .. i .. "Ban")
        local icon = getglobal("CreateBackpackFrameShortcutGrid" .. i .. "Icon")
        if ban:IsShown() then
          isBan = true
          break
        end
        isBan = false
        break
      end
    end
  end
  if getglobal("RoleFrame"):IsShown() then
    for i = 1, BACK_PACK_GRID_MAX do
      local grid_index = i + BACKPACK_START_INDEX - 1
      local gridItemId = ClientBackpack:getGridItem(grid_index)
      if gridItemId == itemId then
        local ban = getglobal("RoleFrameBackpackGrid" .. i .. "Ban")
        local icon = getglobal("RoleFrameBackpackGrid" .. i .. "Icon")
        if ban:IsShown() then
          isBan = true
          break
        end
        isBan = false
        break
      end
    end
    for i = 1, MAX_SHORTCUT do
      local grid_index = i + ClientBackpack:getShortcutStartIndex() - 1
      local gridItemId = ClientBackpack:getGridItem(grid_index)
      if gridItemId == itemId then
        local ban = getglobal("RoleFrameShortcutGrid" .. i .. "Ban")
        local icon = getglobal("RoleFrameShortcutGrid" .. i .. "Icon")
        if ban:IsShown() then
          isBan = true
          break
        end
        isBan = false
        break
      end
    end
  elseif GetInst("MiniUIManager"):IsShown("RoleFrame") then
    isBan = GetInst("MiniUIManager"):GetCtrl("RoleFrame"):isBanIconShow(itemId)
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local gridItemId = ClientBackpack:getGridItem(grid_index)
    if gridItemId == itemId then
      local ban = getglobal("ToolShortcut" .. i .. "Ban")
      local icon = getglobal("ToolShortcut" .. i .. "Icon")
      if ban:IsShown() then
        isBan = true
      else
        isBan = false
      end
    end
  end
  return isBan
end

function newItemTipsFrameCtrl:onClose()
  if self.altKeyDown == true then
    return
  end
  self.altKeyDown = false
  self.allBtnName = {}
  UnsubscribeGameEvent(nil, GameEventType.LostFocus, self.LostFocus)
  UnsubscribeGameEvent(nil, GameEventType.PCKeyEvent, self.KeyEvent)
  GetInst("MiniUIManager"):CloseUI("newItemTipsFrameAutoGen")
end

function newItemTipsFrameCtrl:onCloseByclick()
  self.altKeyDown = false
  self.allBtnName = {}
  UnsubscribeGameEvent(nil, GameEventType.LostFocus, self.LostFocus)
  UnsubscribeGameEvent(nil, GameEventType.PCKeyEvent, self.KeyEvent)
  GetInst("MiniUIManager"):CloseUI("newItemTipsFrameAutoGen")
end

function newItemTipsFrameCtrl:Refresh()
  self.super.Refresh(self)
end

function newItemTipsFrameCtrl:Reset()
  self.super.Reset(self)
end

function newItemTipsFrameCtrl:FGUIHandleEvent(eventName)
end

function newItemTipsFrameCtrl:ShowCloseBtn()
  self.view.widgets.btn_close:setVisible(true)
  local width = GetScreenWidth()
  local height = GetScreenHeight()
  self.view.widgets.btn_close:setSize(width, height)
  self.view.widgets.btn_close_small:setVisible(true)
end
