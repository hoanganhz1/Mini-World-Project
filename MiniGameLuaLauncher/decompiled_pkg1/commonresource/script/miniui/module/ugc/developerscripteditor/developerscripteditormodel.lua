local DeveloperScriptEditorModel = Class("DeveloperScriptEditorModel", ClassList.UIBaseModel)

function DeveloperScriptEditorModel:Create(param)
  return ClassList.DeveloperScriptEditorModel.new(param)
end

function DeveloperScriptEditorModel:Init(param)
  self.super:Init(param)
  self.data.scriptContentFocusGained = false
  self.data.isShowAPIPanel = false
  self.data.isShowAPIDetailPanel = false
  self.data.scriptData = {}
  self.data.apiListData = {}
  self.data.apiTypeOpenStateList = {}
  self.data.scriptCursors = {}
  if self.define.TestHtmlEditor then
    self:InitIDLibrary()
  end
end

function DeveloperScriptEditorModel:SetIncomingParam(param)
  self.super:SetIncomingParam(param)
  self.scriptCtrl = param.scriptCtrl
end

function DeveloperScriptEditorModel:SetApiTypeOpenState(state, typeIndex)
  self.data.apiTypeOpenStateList[typeIndex] = state
end

function DeveloperScriptEditorModel:GetApiTypeOpenStateList()
  return self.data.apiTypeOpenStateList
end

function DeveloperScriptEditorModel:GetScriptContentFocusGained()
  return self.data.scriptContentFocusGained
end

function DeveloperScriptEditorModel:SetScriptContentFocusGained(isGained)
  self.data.scriptContentFocusGained = isGained
end

function DeveloperScriptEditorModel:GetIsShowAPIPanel()
  return self.data.isShowAPIPanel
end

function DeveloperScriptEditorModel:SetIsShowAPIPanel(isShow)
  self.data.isShowAPIPanel = isShow
end

function DeveloperScriptEditorModel:GetIsShowAPIDetailPanel()
  return self.data.isShowAPIDetailPanel
end

function DeveloperScriptEditorModel:SetIsShowAPIDetailPanel(isShow)
  self.data.isShowAPIDetailPanel = isShow
end

function DeveloperScriptEditorModel:GetAPIListData()
  return self.data.apiListData
end

function DeveloperScriptEditorModel:OrganizeAPIListData()
  self.data.apiListData = {}
  for i = 1, self.define.apiTypeCount do
    for j = 1, self.define.apiCount do
      local id = i * self.define.apiBaseID + j
      local aData = DefMgr:getScriptAPIDef(id)
      if aData then
        if not self.data.apiListData[i] then
          self.data.apiListData[i] = {}
        end
        table.insert(self.data.apiListData[i], aData)
      end
    end
  end
end

function DeveloperScriptEditorModel:GetScriptData()
  return self.data.scriptData
end

function DeveloperScriptEditorModel:SetScriptCursor(cursor)
  local scriptData = self.data.scriptData
  local triggerId = scriptData and scriptData.triggerid or 0
  if triggerId ~= 0 then
    self.data.scriptCursors[triggerId] = cursor
  end
end

function DeveloperScriptEditorModel:GetScriptCursor()
  local scriptData = self.data.scriptData
  local triggerId = scriptData and scriptData.triggerid or 0
  if triggerId ~= 0 then
    return self.data.scriptCursors[triggerId]
  end
end

function DeveloperScriptEditorModel:SetScriptDataTitle(title)
  self.data.scriptData.title = title
end

function DeveloperScriptEditorModel:SetScriptDataContent(content)
  self.data.scriptData.content = content
end

function DeveloperScriptEditorModel:OrganizeScriptData()
  print("DeveloperScriptEditorModel:OrganizeScriptData:")
  if self:GetIncomingParam().scriptType and self:GetIncomingParam().scriptType == "action" then
    print("action:")
    local scriptData = self:GetIncomingParam().scriptData
    if scriptData then
      self.data.scriptData = scriptData
    else
      self.data.scriptData = {}
      self.data.scriptData.title = ""
      self.data.scriptData.content = ""
    end
  elseif self:GetIncomingParam().owid ~= nil then
    local owid = self:GetIncomingParam().owid
    local content = GetClientInfo():getMiniCode(owid)
    self.data.scriptData.title = GetS(13205)
    self.data.scriptData.content = content
  else
    local handleItemType = self:GetIncomingParam().curType or self.define.typeGame
    local groupIndex = self:GetIncomingParam().groupIndex
    local itemIndex = self:GetIncomingParam().itemIndex
    local index = {}
    index.groupidx = groupIndex
    index.dataidx = itemIndex
    local data = ScriptSupportCtrl:getScriptData(handleItemType, index)
    if data then
      self.data.scriptData = data.scriptData
    else
      self.data.scriptData = {}
      self.data.scriptData.title = ""
      self.data.scriptData.content = ""
    end
  end
end

function DeveloperScriptEditorModel:SaveScriptData()
  print("DeveloperScriptEditorModel:SaveScriptData:")
  local cid = tostring(G_GetFromMapid() or ScriptSupportCtrl:getCurOwid())
  if UIDisplayStatisticsForShowEndNew then
    UIDisplayStatisticsForShowEndNew("DeveloperEditScriptItem", {owid = cid})
  end
  if self:GetIncomingParam().scriptType and self:GetIncomingParam().scriptType == "action" then
    print("action:")
    local scriptData = self:GetScriptData()
    if self:GetIncomingParam().callback then
      if nil == scriptData.title or "" == scriptData.title then
        scriptData.title = GetS(13218)
      end
      self:GetIncomingParam().callback(scriptData)
    end
  elseif self:GetIncomingParam().owid then
  else
    local curType = self:GetIncomingParam().curType
    local scriptData = self:GetScriptData()
    local groupIndex = self:GetIncomingParam().groupIndex
    local itemIndex = self:GetIncomingParam().itemIndex
    local index = {}
    index.groupidx = groupIndex
    index.dataidx = itemIndex
    local handleItemType = curType or self.define.typeGame
    local data = {}
    data.scriptData = scriptData
    local ret, errorcode = ScriptSupportCtrl:setScriptData(handleItemType, index, data)
    if ret and curType.modpacketid and curType.modpacketid ~= "" then
      GetInst("ModsLibPkgManager"):SetPluginModify(true)
    end
  end
end

function DeveloperScriptEditorModel:InitIDLibrary()
  self.data.LibraryTypeDef = {
    Block = 1,
    Props = 2,
    Creature = 3,
    ParticleEffect = 4,
    SoundEffect = 5,
    GeneralBuff = 6,
    Enchant = 7,
    Expression = 8
  }
  self.data.Library = {
    [1] = {
      Type = 1,
      TitleStrId = 15350,
      CustomClassIndex = 6,
      IsLoaded = false,
      Class = {
        [1] = {
          TabBtnStrId = 15351,
          IDList = {},
          defList = {}
        },
        [2] = {
          TabBtnStrId = 15352,
          IDList = {},
          defList = {}
        },
        [3] = {
          TabBtnStrId = 15353,
          IDList = {},
          defList = {}
        },
        [4] = {
          TabBtnStrId = 15354,
          IDList = {},
          defList = {}
        },
        [5] = {
          TabBtnStrId = 15355,
          IDList = {},
          defList = {}
        },
        [6] = {
          TabBtnStrId = 4544,
          strType = "custom",
          IDList = {},
          defList = {}
        }
      }
    },
    [2] = {
      Type = 2,
      TitleStrId = 15356,
      CustomClassIndex = 8,
      IsLoaded = false,
      Class = {
        [1] = {
          TabBtnStrId = 15357,
          IDList = {},
          defList = {}
        },
        [2] = {
          TabBtnStrId = 15358,
          IDList = {},
          defList = {}
        },
        [3] = {
          TabBtnStrId = 15359,
          IDList = {},
          defList = {}
        },
        [4] = {
          TabBtnStrId = 15360,
          IDList = {},
          defList = {}
        },
        [5] = {
          TabBtnStrId = 15361,
          IDList = {},
          defList = {}
        },
        [6] = {
          TabBtnStrId = 15362,
          IDList = {},
          defList = {}
        },
        [7] = {
          TabBtnStrId = 15363,
          IDList = {},
          defList = {}
        },
        [8] = {
          TabBtnStrId = 4544,
          strType = "custom",
          IDList = {},
          defList = {}
        }
      }
    },
    [3] = {
      Type = 3,
      TitleStrId = 15365,
      CustomClassIndex = 6,
      IsLoaded = false,
      Class = {
        [1] = {
          TabBtnStrId = 15366,
          IDList = {},
          defList = {}
        },
        [2] = {
          TabBtnStrId = 15367,
          IDList = {},
          defList = {}
        },
        [3] = {
          TabBtnStrId = 15368,
          IDList = {},
          defList = {}
        },
        [4] = {
          TabBtnStrId = 15369,
          IDList = {},
          defList = {}
        },
        [5] = {
          TabBtnStrId = 15370,
          IDList = {},
          defList = {}
        },
        [6] = {
          TabBtnStrId = 4544,
          strType = "custom",
          IDList = {},
          defList = {}
        }
      }
    },
    [4] = {
      Type = 4,
      TitleStrId = 15386,
      IsLoaded = false,
      Class = {
        [1] = {
          TabBtnStrId = 15379,
          IDList = {},
          defList = {}
        },
        [2] = {
          TabBtnStrId = 15380,
          IDList = {},
          defList = {}
        },
        [3] = {
          TabBtnStrId = 15381,
          IDList = {},
          defList = {}
        },
        [4] = {
          TabBtnStrId = 15382,
          IDList = {},
          defList = {}
        },
        [5] = {
          TabBtnStrId = 15383,
          IDList = {},
          defList = {}
        },
        [6] = {
          TabBtnStrId = 15384,
          IDList = {},
          defList = {}
        },
        [7] = {
          TabBtnStrId = 15385,
          IDList = {},
          defList = {}
        }
      }
    },
    [5] = {
      Type = 5,
      TitleStrId = 15388,
      IsLoaded = false,
      Class = {
        [1] = {
          TabBtnStrId = 15389,
          IDList = {},
          defList = {}
        },
        [2] = {
          TabBtnStrId = 15390,
          IDList = {},
          defList = {}
        },
        [3] = {
          TabBtnStrId = 15391,
          IDList = {},
          defList = {}
        },
        [4] = {
          TabBtnStrId = 15392,
          IDList = {},
          defList = {}
        },
        [5] = {
          TabBtnStrId = 15393,
          IDList = {},
          defList = {}
        },
        [6] = {
          TabBtnStrId = 15394,
          IDList = {},
          defList = {}
        },
        [7] = {
          TabBtnStrId = 15395,
          IDList = {},
          defList = {}
        },
        [8] = {
          TabBtnStrId = 13058,
          IDList = {},
          defList = {}
        },
        [9] = {
          TabBtnStrId = 15399,
          IDList = {},
          defList = {}
        }
      }
    },
    [6] = {
      Type = 6,
      TitleStrId = 15371,
      CustomClassIndex = 4,
      IsLoaded = false,
      Class = {
        [1] = {
          TabBtnStrId = 15372,
          IDList = {},
          defList = {}
        },
        [2] = {
          TabBtnStrId = 15373,
          IDList = {},
          defList = {}
        },
        [3] = {
          TabBtnStrId = 15374,
          IDList = {},
          defList = {}
        },
        [4] = {
          TabBtnStrId = 4544,
          strType = "custom",
          IDList = {},
          defList = {}
        }
      }
    },
    [7] = {
      Type = 7,
      TitleStrId = 34001,
      IsLoaded = false,
      Class = {
        [1] = {
          TabBtnStrId = 3001,
          IDList = {},
          defList = {}
        }
      }
    },
    [8] = {
      Type = 8,
      TitleStrId = 15375,
      IsLoaded = false,
      Class = {
        [1] = {
          TabBtnStrId = 16108,
          IDList = {},
          defList = {}
        }
      }
    }
  }
end

function DeveloperScriptEditorModel:CreateDefStruct(nLibType, _objDef, customType)
  local def = {
    ID = 0,
    Level = 0,
    Name = "",
    Icon = "",
    ObjDef = nil,
    SetIconFunc = nil
  }
  if _objDef then
    def.ID = _objDef.ID
    def.Name = _objDef.Name
    def.ObjDef = _objDef
    if nLibType == self.data.LibraryTypeDef.Block then
      local itemDef = ItemDefCsv:get(def.ID)
      if itemDef and 0 < itemDef.Type then
        def.Name = itemDef.Name
      end
      
      function def:SetIconFunc(Icon)
        SetItemIcon(Icon, self.ID)
      end
    elseif nLibType == self.data.LibraryTypeDef.Props then
      function def:SetIconFunc(Icon)
        SetItemIcon(Icon, self.ID)
      end
    elseif nLibType == self.data.LibraryTypeDef.Creature then
      function def:SetIconFunc(Icon)
        if self.ObjDef.ModelType == 3 then
          local model = string.sub(self.ObjDef.Model, 2, string.len(self.ObjDef.Model))
          
          AvatarSetIconByID(self.ObjDef, Icon)
        elseif self.ObjDef.ModelType == MONSTER_CUSTOM_MODEL then
          SetModelIcon(Icon, self.ObjDef.Model, ACTOR_MODEL)
        elseif self.ObjDef.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
          SetModelIcon(Icon, self.ObjDef.Model, FULLY_CUSTOM_MODEL)
        elseif self.ObjDef.ModelType == MONSTER_IMPORT_MODEL then
          SetModelIcon(Icon, self.ObjDef.Model, IMPORT_ACTOR_MODEL)
        else
          SetActorIcon(Icon, self.ObjDef.ID)
        end
      end
    elseif nLibType == self.data.LibraryTypeDef.ParticleEffect then
      def.EffectName = _objDef.EffectName
      
      function def:SetIconFunc(Icon)
        local path = "ui/particlesicons/" .. self.ObjDef.IconName .. ".png"
        Icon:SetTexture(path, true)
      end
    elseif nLibType == self.data.LibraryTypeDef.SoundEffect then
      function def:SetIconFunc(Icon)
        local path = "ui/sounds/" .. self.ObjDef.IconName .. ".png"
        
        Icon:SetTexture(path, true)
      end
    elseif nLibType == self.data.LibraryTypeDef.GeneralBuff then
      local temp = _objDef.ID
      temp = tonumber(temp)
      temp = temp / 1000
      temp = math.floor(temp)
      temp = tostring(temp)
      def.ID = temp
      def.ID = tostring(math.floor(tonumber(_objDef.ID) / 1000))
      def.Level = _objDef.Level
      if customType then
        function def:SetIconFunc(Icon)
          local filePath = {
            [1] = "bufficons",
            
            [2] = "itemskillicons",
            [3] = "aiicons",
            [4] = "animact"
          }
          local iconDef = DefMgr:getIconLibDef(_objDef.Status.IconID)
          if iconDef and iconDef.Type then
            local path = "ui/" .. filePath[iconDef.Type] .. "/" .. iconDef.IconName .. ".png"
            Icon:SetTexture(path, true)
          end
        end
      else
        function def:SetIconFunc(Icon)
          local path = "ui/bufficons/" .. self.ObjDef.IconName .. ".png"
          
          Icon:SetTexture(path, true)
        end
      end
    elseif nLibType == self.data.LibraryTypeDef.Enchant then
      def.Level = _objDef.EnchantLevel
      
      function def:SetIconFunc(Icon)
        local pp = self.ObjDef.IconName
        local path = "ui/bufficons/" .. self.ObjDef.IconName .. ".png"
        Icon:SetTexture(path, true)
      end
    elseif nLibType == self.data.LibraryTypeDef.Expression then
      def.Name = GetS(_objDef.stringID)
      
      function def:SetIconFunc(Icon)
        local path = "ui/animact/" .. self.ObjDef.Icon .. ".png"
        Icon:SetTexture(path, true)
      end
    end
  else
    return nil
  end
  return def
end

function DeveloperScriptEditorModel:getTypeByDef(nLibType, def)
  local Type = def.TriggerType
  if nLibType == self.data.LibraryTypeDef.ParticleEffect then
    if def.TriggerType and def.TriggerType == 0 then
      Type = nil
    else
      Type = def.Type
    end
  elseif nLibType == self.data.LibraryTypeDef.Props then
    Type = Type - 5
  elseif nLibType == self.data.LibraryTypeDef.SoundEffect then
    if def.TriggerType and def.TriggerType == 0 then
      Type = nil
    else
      Type = def.Type
    end
  elseif nLibType == self.data.LibraryTypeDef.Enchant then
    Type = 1
  elseif nLibType == self.data.LibraryTypeDef.Expression then
    Type = 1
  end
  return Type
end

function DeveloperScriptEditorModel:getFilterList(nLibType)
  local needFilter = GetInst("ModsLibPkgManager"):IsNeedFilterCustomItem()
  local filterlist = {}
  if needFilter then
    local list = {}
    if nLibType == 1 then
      list = GetInst("ModsLibPkgManager"):SelectCustomBlockPlugins()
      for index, value in ipairs(list) do
        filterlist[value.ID] = true
      end
    elseif nLibType == 2 then
      list = GetInst("ModsLibPkgManager"):SelectCustomBlockPlugins()
      for index, value in ipairs(list) do
        filterlist[value.ID] = true
      end
      list = GetInst("ModsLibPkgManager"):SelectCustomItemPlugins()
      for index, value in ipairs(list) do
        filterlist[value.ID] = true
      end
      list = GetInst("ModsLibPkgManager"):SelectCustomActorPlugins()
      for index, value in ipairs(list) do
        filterlist[value.ID] = true
      end
    elseif nLibType == 3 then
      list = GetInst("ModsLibPkgManager"):SelectCustomItemPlugins()
    elseif nLibType == 4 then
      list = GetInst("ModsLibPkgManager"):SelectCustomActorPlugins()
      for index, value in ipairs(list) do
        filterlist[value.ID] = true
      end
    elseif nLibType == 9 then
      list = GetInst("ModsLibPkgManager"):SelectCustomItemPlugins()
      for index, value in ipairs(list) do
        filterlist[value.ID] = true
      end
    end
  end
  return filterlist
end

function DeveloperScriptEditorModel:LoadDefFromCSV(nLibType)
  print("DeveloperEditScriptItemModel | LoadDefFromCSV, LibraryType ", nLibType)
  if not self.data.Library[nLibType] then
    print("\229\186\147" .. nLibType .. "\228\184\141\229\173\152\229\156\168")
    return
  end
  local num, getDefFunc = self:CreateCSVParserFactory(nLibType)
  local curLibraryClasses = self.data.Library[nLibType].Class
  for i = 1, #curLibraryClasses do
    curLibraryClasses[i].IDList = {}
    curLibraryClasses[i].defList = {}
  end
  local coustomix = self.data.Library[nLibType].CustomClassIndex or 0
  local modpacketid = ""
  local sstype = self:GetIncomingParam().curType
  if sstype and sstype.modpacketid then
    modpacketid = sstype.modpacketid
  end
  local needFilter = GetInst("ModsLibPkgManager"):IsNeedFilterCustomItem()
  local filterlist = self:getFilterList(nLibType)
  local isModLib = sstype.name and sstype.name ~= "game" or false
  local canadd = true
  if 0 < num and getDefFunc then
    for j = 1, num do
      local def = getDefFunc(j - 1)
      if def then
        canadd = true
        if modpacketid == "" then
          if needFilter and filterlist[def.ID] == nil then
            canadd = false
          end
        elseif modpacketid ~= "" then
          if def.CopyID and 0 < def.CopyID then
            if def.gamemod and def.gamemod:getUUID() ~= modpacketid then
              canadd = false
            end
          elseif def.InvolvedID and 0 < def.InvolvedID then
            local moster = MonsterCsv:get(def.InvolvedID)
            if moster == nil or moster.gamemod and moster.gamemod:getUUID() ~= modpacketid then
              canadd = false
            end
          end
        end
        if def.Icon == "" and nLibType == 8 then
          canadd = false
        end
        if canadd then
          local Type = self:getTypeByDef(nLibType, def)
          local curClass = curLibraryClasses[Type]
          if curClass and not curClass.strType then
            table.insert(curClass.IDList, def.ID)
            table.insert(curClass.defList, self:CreateDefStruct(nLibType, def))
          end
          if def.CopyID and 0 < def.CopyID and 0 < coustomix then
            table.insert(curLibraryClasses[coustomix].IDList, def.ID)
            table.insert(curLibraryClasses[coustomix].defList, self:CreateDefStruct(nLibType, def))
          end
        end
      end
    end
  end
  if nLibType == self.data.LibraryTypeDef.Enchant then
    table.sort(curLibraryClasses[1].IDList, function(a, b)
      return a < b
    end)
    table.sort(curLibraryClasses[1].defList, function(a, b)
      return a.ID < b.ID
    end)
  end
  self.data.Library[nLibType].IsLoaded = true
end

function DeveloperScriptEditorModel:CreateCSVParserFactory(nLibType)
  print("DeveloperScriptEditorModel | CreateCSVParserFactory, LibraryType ", nLibType)
  local num, getDefFunc = 0
  if nLibType == self.data.LibraryTypeDef.Block then
    num = BlockDefCsv:getNum()
    
    function getDefFunc(itemId)
      return BlockDefCsv:get(itemId, false)
    end
  elseif nLibType == self.data.LibraryTypeDef.Props then
    num = ItemDefCsv:getNum()
    
    function getDefFunc(itemId)
      if 10100 <= itemId and itemId <= 10111 or itemId == 10114 then
        return nil
      end
      return ItemDefCsv:get(itemId)
    end
  elseif nLibType == self.data.LibraryTypeDef.Creature then
    num = MonsterCsv:getNum()
    
    function getDefFunc(itemIndex)
      return MonsterCsv:getByIndex(itemIndex)
    end
  elseif nLibType == self.data.LibraryTypeDef.ParticleEffect then
    num = DefMgr:getParticleDefNum()
    
    function getDefFunc(itemIndex)
      return DefMgr:getParticleDefByIndex(itemIndex)
    end
  elseif nLibType == self.data.LibraryTypeDef.SoundEffect then
    num = DefMgr:getSoundDefNum()
    
    function getDefFunc(itemIndex)
      return DefMgr:getSoundDefByIndex(itemIndex)
    end
  elseif nLibType == self.data.LibraryTypeDef.GeneralBuff then
    num = DefMgr:getStatusNum()
    
    function getDefFunc(itemIndex)
      return DefMgr:getStatusDefByIndex(itemIndex)
    end
  elseif nLibType == self.data.LibraryTypeDef.Enchant then
    num = DefMgr:getEnchantNum()
    
    function getDefFunc(itemIndex)
      return DefMgr:getEnchantDefByIndex(itemIndex)
    end
  elseif nLibType == self.data.LibraryTypeDef.Expression then
    num = DefMgr:getTriggerActDefNum()
    
    function getDefFunc(itemIndex)
      return DefMgr:getTriggerActDefByIndex(itemIndex)
    end
  end
  return num, getDefFunc
end

function DeveloperScriptEditorModel:LoadCustomFromCSV(nLibType, bclear)
  print("DeveloperScriptEditorModel | LoadCustomFromCSV, LibraryType ", nLibType)
  if not self.data.Library[nLibType] then
    print("\229\186\147" .. nLibType .. "\228\184\141\229\173\152\229\156\168")
    return
  end
  if not self.data.Library[nLibType].CustomClassIndex then
    print("\229\186\147" .. nLibType .. "\230\178\161\230\156\137\232\135\170\229\174\154\228\185\137\231\177\187\229\158\139")
    return
  end
  local modpacketid = ""
  local sstype = self:GetIncomingParam().curType
  if sstype and sstype.modpacketid then
    modpacketid = sstype.modpacketid
  end
  local customClassIndex = self.data.Library[nLibType].CustomClassIndex
  self:ClearCuustomMod(self.data.Library[nLibType].Class)
  self.data.Library[nLibType].Class[customClassIndex].IDList = {}
  self.data.Library[nLibType].Class[customClassIndex].defList = {}
  local curCustomLibClass = self.data.Library[nLibType].Class[customClassIndex]
  local num = 0
  if nLibType == self.data.LibraryTypeDef.Block then
    num = modpacketid ~= "" and ModEditorMgr:getCustomBlockCount() or ModMgr:getBlockCountEx()
    for i = 1, num do
      local def = modpacketid ~= "" and ModEditorMgr:getBlockDef(i - 1) or ModMgr:tryGetBlockDefByIndexEx(i - 1)
      if def then
        if def.CopyID == 0 then
          for ix, tab in pairs(self.data.Library[nLibType].Class) do
            for k, v in pairs(tab.defList) do
              if v.ID == def.ID then
                local name = self:GetModObjMultiLangName(def)
                local newdef = self:CreateDefStruct(nLibType, def)
                if name and name ~= "" then
                  newdef.Name = name
                end
                self.data.Library[nLibType].Class[ix].defList[k] = newdef
                break
              end
            end
          end
        else
          local newdef = self:CreateDefStruct(nLibType, def)
          table.insert(curCustomLibClass.IDList, def.ID)
          table.insert(curCustomLibClass.defList, newdef)
        end
      end
    end
  elseif nLibType == self.data.LibraryTypeDef.Props then
    num = modpacketid ~= "" and ModEditorMgr:getCustomItemCount() or ModMgr:getItemCountEx()
    for i = 1, num do
      local def = modpacketid ~= "" and ModEditorMgr:getItemDef(i - 1) or ModMgr:tryGetItemDefByIndexEx(i - 1)
      if def then
        if def.CopyID == 0 then
          for ix, tab in pairs(self.data.Library[nLibType].Class) do
            for k, v in pairs(tab.defList) do
              if v.ID == def.ID then
                self.data.Library[nLibType].Class[ix].defList[k] = self:CreateDefStruct(nLibType, def)
                break
              end
            end
          end
        else
          table.insert(curCustomLibClass.IDList, def.ID)
          table.insert(curCustomLibClass.defList, self:CreateDefStruct(nLibType, def))
        end
      end
    end
  elseif nLibType == self.data.LibraryTypeDef.Creature then
    num = modpacketid ~= "" and ModEditorMgr:getCustomMonsterCount() or ModMgr:getMonsterCountEx()
    for i = 1, num do
      local def = modpacketid ~= "" and ModEditorMgr:getMonsterDef(i - 1) or ModMgr:tryGetMonsterDefByIndexEx(i - 1)
      if def then
        if def.CopyID == 0 then
          for ix, tab in pairs(self.data.Library[nLibType].Class) do
            for k, v in pairs(tab.defList) do
              if v.ID == def.ID then
                self.data.Library[nLibType].Class[ix].defList[k] = self:CreateDefStruct(nLibType, def)
                break
              end
            end
          end
        else
          table.insert(curCustomLibClass.IDList, def.ID)
          table.insert(curCustomLibClass.defList, self:CreateDefStruct(nLibType, def))
        end
      end
    end
  elseif nLibType == self.data.LibraryTypeDef.GeneralBuff then
    local needFilter = GetInst("ModsLibPkgManager"):IsNeedFilterCustomItem()
    local filterlist = self:getFilterList(nLibType)
    num = modpacketid ~= "" and ModEditorMgr:getCustomStatusCount() or ModMgr:getStatusCountEx()
    for i = 1, num do
      local def = modpacketid ~= "" and ModEditorMgr:getStatusDef(i - 1) or ModMgr:tryGetStatusDefByIndexEx(i - 1)
      if not def or needFilter and filterlist[def.ID] == nil then
      elseif def.CopyID == 0 then
        for ix, tab in pairs(self.data.Library[nLibType].Class) do
          for k, v in pairs(tab.defList) do
            if v.ID == def.ID then
              self.data.Library[nLibType].Class[ix].defList[k] = self:CreateDefStruct(nLibType, def)
              break
            end
          end
        end
      else
        table.insert(curCustomLibClass.IDList, def.ID)
        table.insert(curCustomLibClass.defList, self:CreateDefStruct(nLibType, def, true))
        local type = self:getTypeByDef(nLibType, def)
        local curClass = self.data.Library[nLibType].Class[type]
        if curClass and not curClass.strType then
          table.insert(curClass.IDList, def.ID)
          table.insert(curClass.defList, self:CreateDefStruct(nLibType, def))
        end
      end
    end
  end
end

function DeveloperScriptEditorModel:LoadLibrary()
  for i = 1, 8 do
    if self.data.Library[i] then
      self:LoadDefFromCSV(i)
      if i ~= 1 and i ~= 2 and i ~= 9 then
        self:LoadCustomFromCSV(i, self:GetIncomingParam().clearCoustomMod or false)
      end
    end
  end
end

function DeveloperScriptEditorModel:GetLibraryData()
  return self.data.Library
end

function DeveloperScriptEditorModel:GetLibraryClass(nLibrary)
  if 0 < nLibrary and nLibrary <= #self.data.Library and self.data.Library[nLibrary] then
    return self.data.Library[nLibrary]
  end
  return nil
end

function DeveloperScriptEditorModel:GetLibraryDataToJson()
  local temp = {}
  local count = #self.data.Library
  for i = 1, count do
    temp[i] = {}
    temp[i].Title = GetS(self.data.Library[i].TitleStrId)
    temp[i].Class = {}
    for j = 1, #self.data.Library[i].Class do
      temp[i].Class[j] = {}
      temp[i].Class[j].Name = GetS(self.data.Library[i].Class[j].TabBtnStrId)
      temp[i].Class[j].DefList = {}
      for k = 1, #self.data.Library[i].Class[j].defList do
        temp[i].Class[j].DefList[k] = {}
        temp[i].Class[j].DefList[k].Name = self.data.Library[i].Class[j].defList[k].Name
        temp[i].Class[j].DefList[k].ID = self.data.Library[i].Class[j].defList[k].ID
        temp[i].Class[j].DefList[k].Level = self.data.Library[i].Class[j].defList[k].Level
      end
    end
  end
  local jsonData = JSON:encode(temp)
  return jsonData
end

function DeveloperScriptEditorModel:GetModObjMultiLangName(object)
  if object.MultiLangName ~= "" then
    local obj = JSON:decode(object.MultiLangName)
    if obj and obj.originalID then
      return obj.textList[tostring(obj.originalID)]
    end
  end
  return ""
end

function DeveloperScriptEditorModel:ClearCuustomMod(tablist)
  for k, v in pairs(tablist) do
    if v.strType ~= "custom" then
      local list = v.defList
      local idlist = v.IDList
      for ix = #list, 1, -1 do
        local def = list[ix].ObjDef
        if def and def.CopyID and def.CopyID > 0 then
          table.remove(list, ix)
          table.remove(idlist, ix)
        end
      end
    end
  end
end
