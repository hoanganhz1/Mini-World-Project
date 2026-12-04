local ResourceSelectorFrameModel = ClassEx("ResourceSelectorFrameModel", ClassList.UIBaseModel)

function ResourceSelectorFrameModel:Create(param)
  return ClassList.ResourceSelectorFrameModel.new(param)
end

function ResourceSelectorFrameModel:Init()
  print("ResourceSelectorFrameModel:Init:")
  self:ReSet()
  self.LibraryType_Block = 1
  self.LibraryType_Item = 1
  self.LibraryType_Proj = 1
  self.LibraryType_Monster = 1
  self.LibraryType_State = 1
  self.LibraryType_Act = 1
  self.customItemLib = {}
  self.customProjectleLib = {}
  self.data = {
    Library = {
      {
        Type = 1,
        TitleStrID = 15350,
        coustomix = 6,
        Class = {
          {
            TabBtnStrID = 15351,
            IDList = {
              100,
              101,
              102,
              103,
              104,
              105,
              106,
              107,
              108,
              109
            },
            defList = {}
          },
          {
            TabBtnStrID = 15352,
            IDList = {
              200,
              201,
              202,
              203,
              204,
              205,
              206,
              207,
              208,
              209,
              210,
              211,
              212,
              213
            }
          },
          {
            TabBtnStrID = 15353,
            IDList = {
              250,
              251,
              252
            }
          },
          {
            TabBtnStrID = 15354,
            IDList = {
              250,
              251,
              252
            }
          },
          {
            TabBtnStrID = 15355,
            IDList = {
              250,
              251,
              252
            }
          },
          {
            strType = "custom",
            TabBtnStrID = 4544,
            IDList = {250}
          }
        }
      },
      {
        Type = 2,
        TitleStrID = 15356,
        coustomix = 13,
        Class = {
          {
            TabBtnStrID = 15351,
            IDList = {11001}
          },
          {
            TabBtnStrID = 15352,
            IDList = {11003, 11004}
          },
          {
            TabBtnStrID = 15353,
            IDList = {
              11011,
              11012,
              11003
            }
          },
          {
            TabBtnStrID = 15354,
            IDList = {11001}
          },
          {
            TabBtnStrID = 15355,
            IDList = {11001}
          },
          {
            TabBtnStrID = 15357,
            IDList = {11001}
          },
          {
            TabBtnStrID = 15358,
            IDList = {11001}
          },
          {
            TabBtnStrID = 15359,
            IDList = {11001}
          },
          {
            TabBtnStrID = 15360,
            IDList = {11001}
          },
          {
            TabBtnStrID = 15361,
            IDList = {11001}
          },
          {
            TabBtnStrID = 15362,
            IDList = {11001}
          },
          {
            TabBtnStrID = 15363,
            IDList = {11001}
          },
          {
            strType = "custom",
            TabBtnStrID = 4544,
            IDList = {250}
          }
        }
      },
      {
        Type = 3,
        TitleStrID = 15364,
        coustomix = 2,
        Class = {
          {
            TabBtnStrID = 15363,
            IDList = {12002}
          },
          {
            strType = "custom",
            TabBtnStrID = 4544,
            IDList = {250}
          }
        }
      },
      {
        Type = 4,
        TitleStrID = 15365,
        coustomix = 6,
        Class = {
          {
            TabBtnStrID = 15366,
            IDList = {
              3001,
              3002,
              3003,
              3004
            }
          },
          {
            TabBtnStrID = 15367,
            IDList = {
              3501,
              3502,
              3503
            }
          },
          {
            TabBtnStrID = 15368,
            IDList = {3510, 3512}
          },
          {
            TabBtnStrID = 15369,
            IDList = {3510, 3512}
          },
          {
            TabBtnStrID = 15370,
            IDList = {3510, 3512}
          },
          {
            strType = "custom",
            TabBtnStrID = 4544,
            IDList = {250}
          }
        }
      },
      {
        Type = 5,
        TitleStrID = 15371,
        Class = {
          {
            TabBtnStrID = 15372,
            IDList = {}
          },
          {
            TabBtnStrID = 15373,
            IDList = {}
          },
          {
            TabBtnStrID = 15374,
            IDList = {}
          }
        }
      },
      {
        Type = 6,
        TitleStrID = 15375,
        Class = {
          {
            TabBtnStrID = 15376,
            IDList = {}
          },
          {
            TabBtnStrID = 15377,
            IDList = {}
          },
          {
            TabBtnStrID = 15378,
            IDList = {}
          }
        }
      },
      {},
      {},
      {
        Type = 9,
        TitleStrID = 6600,
        coustomix = 2,
        Class = {
          {
            TabBtnStrID = 15360,
            IDList = {}
          },
          {
            strType = "custom",
            TabBtnStrID = 4544,
            IDList = {}
          }
        }
      }
    }
  }
  self.data.searchData = {}
  self.data.loadSearchData = {}
end

function ResourceSelectorFrameModel:ReSet()
  print("ResourceSelectorFrameModel:ReSet:")
  self.curLibrary = nil
  self.curLibraryType = 0
  self.curClassIndex = 1
  self.curSelectID = 0
  self.customItemLib = {}
  self.customProjectleLib = {}
end

function ResourceSelectorFrameModel:CreateDefStruct(nLibType, _objDef)
  local def = {
    ID = 0,
    Name = "",
    iconPath = "",
    objDef = nil,
    SetIconFunc = nil
  }
  if _objDef then
    def.Name = _objDef.Name
    def.ID = _objDef.ID
    if nLibType == 1 then
      local itemdef = ItemDefCsv:get(def.ID)
      if itemdef and 0 < itemdef.Type then
        def.Name = itemdef.Name
      end
      
      function def:SetIconFunc(icon)
        MiniuiSetItemIcon(self.ID, icon)
      end
    elseif nLibType == 2 or nLibType == 9 then
      function def:SetIconFunc(icon)
        MiniuiSetItemIcon(self.ID, icon)
      end
    elseif nLibType == 3 then
      local itemdef = ItemDefCsv:get(def.ID)
      if itemdef then
        def.Name = itemdef.Name
      end
      
      function def:SetIconFunc(icon)
        MiniuiSetItemIcon(self.ID, icon)
      end
    elseif nLibType == 4 then
      function def:SetIconFunc(icon)
        if self.objDef.ModelType == 3 then
          local model = string.sub(self.objDef.Model, 2, string.len(self.objDef.Model))
          
          MiniuiAvatarSetIconByID(self.objDef, icon)
        elseif self.objDef.ModelType == MONSTER_CUSTOM_MODEL then
          MiniuiSetModelIcon(icon, self.objDef.Model, ACTOR_MODEL)
        elseif self.objDef.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
          MiniuiSetModelIcon(icon, self.objDef.Model, FULLY_ACTOR_MODEL)
        elseif self.objDef.ModelType == MONSTER_IMPORT_MODEL then
          MiniuiSetModelIcon(icon, self.objDef.Model, IMPORT_ACTOR_MODEL)
        else
          MiniuiSetActorIcon(icon, self.objDef.ID)
        end
      end
    elseif nLibType == 5 then
      function def:SetIconFunc(icon)
        local path = "ui/bufficons/" .. self.objDef.IconName .. ".png"
        
        icon:setIcon(path)
      end
    elseif nLibType == 6 then
      def.Name = GetS(_objDef.stringID)
      
      function def:SetIconFunc(icon)
        local path = "ui/animact/" .. self.objDef.Icon .. ".png"
        icon:setIcon(path)
      end
    end
    def.objDef = _objDef
  else
    def = nil
  end
  return def
end

function ResourceSelectorFrameModel:SelectLibraryByType(nLibType)
  print("ResourceSelectorFrameModel:SelectLibraryByType:")
  self:ReSet()
  self.curLibraryType = nLibType
  if nLibType == 2 or nLibType == 3 or nLibType == 9 then
    self:ParseCustomProjectle()
  end
  if self.data.Library then
    for i = 1, #self.data.Library do
      if self.data.Library[i].Type == nLibType then
        local curLibrary = self.data.Library[i]
        for i = 1, #curLibrary.Class do
          curLibrary.Class[i].IDList = {}
          curLibrary.Class[i].defList = {}
        end
        self:LoadDefFromCSV(i)
        if i ~= 1 and i ~= 2 and i ~= 9 then
          self:LoadCustomDef(i)
        end
        self.curLibrary = self.data.Library[i]
        break
      end
    end
  end
  return self.curLibrary
end

function ResourceSelectorFrameModel:GetCurLibrary()
  return self.curLibrary
end

function ResourceSelectorFrameModel:SetClass(index)
  self.curClassIndex = index
end

function ResourceSelectorFrameModel:GetClass()
  return self.curClassIndex
end

function ResourceSelectorFrameModel:SaveTmpCurTabIndex()
  if self.tmpCurTabIndex == nil then
    self.tmpCurTabIndex = self.curClassIndex
  end
end

function ResourceSelectorFrameModel:ClearmpCurTabIndex()
  self.tmpCurTabIndex = nil
end

function ResourceSelectorFrameModel:GetTmpCurTabIndex()
  return self.tmpCurTabIndex or 0
end

function ResourceSelectorFrameModel:GetCurLibraryType()
  return self.curLibraryType
end

function ResourceSelectorFrameModel:GetCurLibraryTitle()
  if self.curLibrary and self.curLibrary.TitleStrID then
    return GetS(self.curLibrary.TitleStrID)
  end
  return ""
end

function ResourceSelectorFrameModel:getFilterList(nLibType)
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

function ResourceSelectorFrameModel:LoadDefFromCSV(nLibType)
  print("ResourceSelectorFrameModel:LoadDefFromCSV: nLibType = ", nLibType)
  local num, getDefFunc = self:CreateCSVParserFactory(nLibType)
  local modpacketid = ""
  local sstype = self:GetIncomingParam().sstype
  if sstype and sstype.modpacketid then
    modpacketid = sstype.modpacketid
  end
  local isModLib = sstype.modlib
  local canadd = false
  local needFilter = GetInst("ModsLibPkgManager"):IsNeedFilterCustomItem()
  local filterlist = self:getFilterList(nLibType)
  if 0 < num and getDefFunc then
    local curLibrary = self.data.Library[nLibType]
    for j = 1, num do
      local def = getDefFunc(j - 1)
      if def then
        canadd = true
        if modpacketid ~= "" and def.CopyID and 0 < def.CopyID and def.gamemod and def.gamemod:getUUID() ~= modpacketid then
          canadd = false
        end
        if def.CopyID and 0 < def.CopyID and needFilter then
          if filterlist[def.ID] == nil then
            canadd = false
          end
          if def.InvolvedID and 0 < def.InvolvedID and filterlist[def.InvolvedID] == true then
            canadd = MonsterCsv:get(def.InvolvedID) and true or false
          end
        end
        if def.Icon == "" and nLibType == 6 then
          canadd = false
        end
        if canadd then
          local defStruct = self:CreateDefStruct(nLibType, def)
          if nLibType ~= 9 and curLibrary.Class[def.TriggerType] then
            table.insert(curLibrary.Class[def.TriggerType].IDList, def.ID)
            table.insert(curLibrary.Class[def.TriggerType].defList, defStruct)
          elseif nLibType == 9 then
            table.insert(curLibrary.Class[1].IDList, def.ID)
            table.insert(curLibrary.Class[1].defList, defStruct)
          end
          if def.CopyID and 0 < def.CopyID and curLibrary.coustomix then
            table.insert(curLibrary.Class[curLibrary.coustomix].IDList, def.ID)
            table.insert(curLibrary.Class[curLibrary.coustomix].defList, defStruct)
          end
        end
      end
    end
  end
end

function ResourceSelectorFrameModel:LoadCustomDef(nLibType)
  local num, getDefFunc = self:CreateCustomParserFactory(nLibType)
  local curLibrary = self.data.Library[nLibType]
  if 0 < num and getDefFunc and curLibrary.coustomix then
    for j = 1, num do
      local def = getDefFunc(j - 1)
      if def then
        table.insert(curLibrary.Class[curLibrary.coustomix].IDList, def.ID)
        table.insert(curLibrary.Class[curLibrary.coustomix].defList, def)
      end
    end
  end
end

function ResourceSelectorFrameModel:CreateCSVParserFactory(nLibType)
  print("CreateCSVParserFactory: nLibType = ", nLibType)
  local num = 0
  local getDefFunc
  if nLibType == 1 then
    num = BlockDefCsv:getNum()
    
    function getDefFunc(index)
      return BlockDefCsv:get(index, false)
    end
  elseif nLibType == 2 then
    num = ItemDefCsv:getNum()
    
    function getDefFunc(index)
      if 10100 <= index and index <= 10111 or index == 10114 then
        return nil
      end
      return ItemDefCsv:get(index)
    end
  elseif nLibType == 3 then
    local defnum = ProjectileDefCsv:getNum()
    num = defnum
    local specialID = {
      ActorBasketBall:getitemid(),
      ActorBall:getitemid()
    }
    local specialIdxToDef = {}
    for _, itemid in ipairs(specialID) do
      local def = ItemDefCsv:get(itemid)
      if def then
        local defex = {}
        setmetatable(defex, {
          __index = function(self, key)
            if key == "TriggerType" then
              return 1
            end
            return def and def[key]
          end
        })
        specialIdxToDef[num] = defex
        num = num + 1
      end
    end
    
    function getDefFunc(index)
      if index < defnum then
        return ProjectileDefCsv:getByIndex(index)
      elseif index < num then
        return specialIdxToDef[index]
      else
        assert(false)
      end
    end
  elseif nLibType == 4 then
    num = MonsterCsv:getNum()
    
    function getDefFunc(index)
      return MonsterCsv:getByIndex(index)
    end
  elseif nLibType == 5 then
    num = DefMgr:getStatusNum()
    
    function getDefFunc(index)
      return DefMgr:getStatusDefByIndex(index)
    end
  elseif nLibType == 6 then
    num = DefMgr:getTriggerActDefNum()
    
    function getDefFunc(index)
      return DefMgr:getTriggerActDefByIndex(index)
    end
  else
    if nLibType == 9 then
      num = ItemDefCsv:getNum()
      
      function getDefFunc(index)
        if 10100 <= index and index <= 10111 or index == 10114 then
          return nil
        end
        local def = ItemDefCsv:get(index)
        if def and def.TriggerType == 9 then
          return def
        end
        return nil
      end
    else
    end
  end
  return num, getDefFunc
end

function ResourceSelectorFrameModel:CreateCustomParserFactory(nLibType)
  print("CreateCustomParserFactory: nLibType = ", nLibType)
  local num = 0
  local getDefFunc
  local modpacketid = ""
  local sstype = self:GetIncomingParam().sstype
  if sstype and sstype.modpacketid then
    modpacketid = sstype.modpacketid
  end
  if nLibType == 1 then
    num = modpacketid ~= "" and ModEditorMgr:getCustomBlockCount() or ModMgr:getBlockCount()
    
    function getDefFunc(index)
      local moddef = modpacketid ~= "" and ModEditorMgr:getBlockDef(index) or ModMgr:tryGetBlockDefByIndex(index)
      if moddef and moddef.CopyID == 0 then
        local defStruct = self:CreateDefStruct(nLibType, moddef)
        local name = self:GetModObjMultiLangName(moddef)
        if name and name ~= "" then
          defStruct.Name = name
        end
        for ix, tab in pairs(self.data.Library[nLibType].Class) do
          for k, v in pairs(tab.defList) do
            if v.ID == defStruct.ID then
              self.data.Library[nLibType].Class[ix].defList[k] = defStruct
              break
            end
          end
        end
        return nil
      end
      return self:CreateDefStruct(nLibType, moddef)
    end
  elseif nLibType == 2 then
    local itemcount = 0
    local itemblock = 0
    local itemmonster = 0
    if modpacketid ~= "" then
      itemcount = ModEditorMgr:getCustomItemCount()
      itemblock = ModEditorMgr:getCustomBlockCount()
      itemmonster = ModEditorMgr:getCustomMonsterCount()
      num = itemcount + itemblock + itemmonster
    else
      num = #self.customItemLib
    end
    
    function getDefFunc(index)
      local moddef
      local curtype = nLibType
      if modpacketid == "" then
        moddef = self.customItemLib[index + 1]
      elseif index < itemcount then
        moddef = ModEditorMgr:getItemDef(index)
        curtype = 2
      elseif index < itemcount + itemblock then
        moddef = ModEditorMgr:getBlockDef(index - itemcount)
        if moddef and moddef.CopyID > 0 then
          local name = self:GetModObjMultiLangName(moddef)
          if name and name ~= "" then
            moddef.Name = name
          end
        end
        curtype = 1
      elseif index < itemcount + itemblock + itemmonster then
      end
      if moddef and moddef.CopyID == 0 then
        local defStruct = self:CreateDefStruct(curtype, moddef)
        for ix, tab in pairs(self.data.Library[nLibType].Class) do
          for k, v in pairs(tab.defList) do
            if v.ID == defStruct.ID then
              self.data.Library[nLibType].Class[ix].defList[k] = defStruct
              break
            end
          end
        end
        return nil
      end
      return self:CreateDefStruct(curtype, moddef)
    end
  elseif nLibType == 3 then
    num = #self.customProjectleLib
    
    function getDefFunc(index)
      return self:CreateDefStruct(nLibType, self.customProjectleLib[index + 1])
    end
  elseif nLibType == 4 then
    num = modpacketid ~= "" and ModEditorMgr:getCustomMonsterCount() or ModMgr:getMonsterCountEx()
    
    function getDefFunc(index)
      local moddef = modpacketid ~= "" and ModEditorMgr:getMonsterDef(index) or ModMgr:tryGetMonsterDefByIndexEx(index)
      if moddef and moddef.CopyID == 0 then
        local defStruct = self:CreateDefStruct(nLibType, moddef)
        for ix, tab in pairs(self.data.Library[nLibType].Class) do
          for k, v in pairs(tab.defList) do
            if v.ID == defStruct.ID then
              self.data.Library[nLibType].Class[ix].defList[k] = defStruct
              break
            end
          end
        end
        return nil
      end
      return self:CreateDefStruct(nLibType, moddef)
    end
  elseif nLibType == 5 then
  elseif nLibType == 6 then
  elseif nLibType == 9 then
    num = #self.customItemLib
    
    function getDefFunc(index)
      local def = self.customItemLib[index + 1]
      if def and def.Type == 9 then
        return self:CreateDefStruct(nLibType, def)
      end
      return nil
    end
  end
  return num, getDefFunc
end

function ResourceSelectorFrameModel:ParseCustomProjectle()
  self.customItemLib = {}
  self.customProjectleLib = {}
  local customItemCount = ModMgr:getItemCount()
  for i = 1, customItemCount do
    local def = ModMgr:tryGetItemDefByIndex(i - 1)
    if def then
      if def.Type == ITEM_TYPE_PROJECTILE then
        table.insert(self.customProjectleLib, def)
      end
      table.insert(self.customItemLib, def)
    end
  end
end

function ResourceSelectorFrameModel:SetCurClassIDList(IDList)
  print("ResourceSelectorFrameModel:SetCurClassIDList:")
  local curLibrary = self.curLibrary
  if curLibrary and curLibrary.Class then
    local Class = curLibrary.Class[self.curClassIndex]
    if Class then
      Class.IDList = {}
      Class.IDList = IDList
    end
  end
end

function ResourceSelectorFrameModel:SetCurSelectID(ID)
  print("ResourceSelectorFrameModel:SetCurSelectID: ID = ", ID)
  self.curSelectID = ID
  return self.curSelectID
end

function ResourceSelectorFrameModel:GetCurSelectID()
  return self.curSelectID
end

function ResourceSelectorFrameModel:GetModObjMultiLangName(object)
  if object.MultiLangName ~= "" then
    local obj = JSON:decode(object.MultiLangName)
    if obj and obj.originalID then
      return obj.textList[tostring(obj.originalID)]
    end
  end
  return ""
end

function ResourceSelectorFrameModel:loadSearchData()
  local curLibrary = self.curLibrary
  if not curLibrary or not curLibrary.Class then
    return
  end
  self.data.searchData = {}
  for index1, tab in ipairs(curLibrary.Class) do
    for index2, def in ipairs(tab.defList) do
      def.index1 = index1
      def.index2 = index2
      self.data.searchData[def.ID] = def
    end
  end
  local data = {}
  data.ItemNameList = {}
  data.ItemNamePinyinList = {}
  data.ItemNamePinyinInitialsList = {}
  for _, def in pairs(self.data.searchData) do
    local index = def.ID
    data.ItemNameList[index] = def.Name
    if get_game_lang() == 0 or get_game_lang() == 2 then
      if def.pinyin == nil or def.pinyinInitials == nil then
        def.pinyin, def.pinyinInitials = SearchAlgorithm.chineseToPinyin(def.Name)
      end
      data.ItemNamePinyinList[index], data.ItemNamePinyinInitialsList[index] = def.pinyin, def.pinyinInitials
    end
  end
  return data
end

function ResourceSelectorFrameModel:getDataByIdList(itemIdList)
  local itemList = {}
  for index, ID in ipairs(itemIdList) do
    if self.data.searchData[ID] then
      table.insert(itemList, self.data.searchData[ID])
    end
  end
  table.sort(itemList, function(a, b)
    if a.index1 == nil or a.index2 == nil then
      return true
    end
    if b.index1 == nil or b.index2 == nil then
      return false
    end
    if a.index1 == b.index1 then
      return a.index2 < b.index2
    else
      return a.index1 < b.index1
    end
  end)
  return itemList
end
