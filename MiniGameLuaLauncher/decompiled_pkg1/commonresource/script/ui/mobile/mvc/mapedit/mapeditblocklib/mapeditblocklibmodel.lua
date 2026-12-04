local MapEditBlockLibModel = Class("MapEditBlockLibModel", ClassList.UIBaseModel)

function MapEditBlockLibModel:Create(param)
  return ClassList.MapEditBlockLibModel.new(param)
end

function MapEditBlockLibModel:Init()
  print("MapEditBlockLibModel:Init:")
  self:ReSet()
  self.LibraryType_Block = 1
  self.LibraryType_Item = 1
  self.LibraryType_Proj = 1
  self.LibraryType_Monster = 1
  self.LibraryType_State = 1
  self.LibraryType_Act = 1
  self.customItemLib = {}
  self.customProjectleLib = {}
  self.replaceBlockIds = {}
  self.data = {
    Library = {
      {
        Type = 1,
        TitleStrID = 25019,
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
      }
    }
  }
  for i = 1, 6 do
    self:LoadDefFromCSV(i)
    self:LoadCustomDef(i)
  end
  print("******************************************************")
  print(self.data.Library[6])
  print("******************************************************")
end

function MapEditBlockLibModel:ReSet()
  print("MapEditBlockLibModel:ReSet:")
  self.curLibrary = nil
  self.curLibraryType = 0
  self.curClassIndex = 1
  self.curSelectID = 0
  self.isOnlyFillAtmosphere = true
  self.customItemLib = {}
  self.customProjectleLib = {}
end

function MapEditBlockLibModel:CreateDefStruct(nLibType, _objDef)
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
        SetItemIcon(icon, self.ID)
      end
    elseif nLibType == 2 then
      function def:SetIconFunc(icon)
        SetItemIcon(icon, self.ID)
      end
    elseif nLibType == 3 then
      local itemdef = ItemDefCsv:get(def.ID)
      if itemdef then
        def.Name = itemdef.Name
      end
      
      function def:SetIconFunc(icon)
        SetItemIcon(icon, self.ID)
      end
    elseif nLibType == 4 then
      function def:SetIconFunc(icon)
        if self.objDef.ModelType == 3 then
          local model = string.sub(self.objDef.Model, 2, string.len(self.objDef.Model))
          
          AvatarSetIconByID(self.objDef, icon)
        elseif self.objDef.ModelType == MONSTER_CUSTOM_MODEL then
          SetModelIcon(icon, self.objDef.Model, ACTOR_MODEL)
        elseif self.objDef.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
          SetModelIcon(icon, self.objDef.Model, FULLY_ACTOR_MODEL)
        elseif self.objDef.ModelType == MONSTER_IMPORT_MODEL then
          SetModelIcon(icon, self.objDef.Model, IMPORT_ACTOR_MODEL)
        else
          SetActorIcon(icon, self.objDef.ID)
        end
      end
    elseif nLibType == 5 then
      function def:SetIconFunc(icon)
        local path = "ui/bufficons/" .. self.objDef.IconName .. ".png"
        
        icon:SetTexture(path, true)
        print("path = ", path)
      end
    elseif nLibType == 6 then
      def.Name = GetS(_objDef.stringID)
      
      function def:SetIconFunc(icon)
        local path = "ui/animact/" .. self.objDef.Icon .. ".png"
        icon:SetTexture(path, true)
        print("path = ", path)
      end
    end
    def.objDef = _objDef
  else
    def = nil
  end
  return def
end

function MapEditBlockLibModel:SelectLibraryByType(nLibType)
  print("MapEditBlockLibModel:SelectLibraryByType:")
  self:ReSet()
  if nLibType == 2 or nLibType == 3 then
    self:ParseCustomProjectle()
  end
  if self.data.Library then
    for i = 1, #self.data.Library do
      if self.data.Library[i].Type == nLibType then
        print("i = ", i)
        self:LoadDefFromCSV(i)
        self:LoadCustomDef(i)
        self.curLibraryType = nLibType
        self.curLibrary = self.data.Library[i]
        break
      end
    end
  end
  return self.curLibrary
end

function MapEditBlockLibModel:GetCurLibrary()
  return self.curLibrary
end

function MapEditBlockLibModel:SetClass(index)
  self.curClassIndex = index
end

function MapEditBlockLibModel:GetClass()
  return self.curClassIndex
end

function MapEditBlockLibModel:GetTitle(isReplaceBlock)
  if isReplaceBlock then
    return GetS(25012)
  else
    return GetS(25019)
  end
  return ""
end

function MapEditBlockLibModel:LoadDefFromCSV(nLibType)
  print("MapEditBlockLibModel:LoadDefFromCSV: nLibType = ", nLibType)
  local num, getDefFunc = self:CreateCSVParserFactory(nLibType)
  print("num = ", num)
  local curLibrary = self.data.Library[nLibType]
  for i = 1, #curLibrary.Class do
    curLibrary.Class[i].IDList = {}
    curLibrary.Class[i].defList = {}
  end
  if 0 < num and getDefFunc then
    for classType = 1, #curLibrary.Class do
      for j = 1, num do
        local def = getDefFunc(j - 1)
        if def and def.TerrainEditor == classType then
          table.insert(curLibrary.Class[classType].IDList, def.ID)
          local defStruct = self:CreateDefStruct(nLibType, def)
          table.insert(curLibrary.Class[classType].defList, defStruct)
        end
      end
    end
  end
end

function MapEditBlockLibModel:LoadCustomDef(nLibType)
  print("MapEditBlockLibModel:LoadCustomDef: nLibType = ", nLibType)
  local num, getDefFunc = self:CreateCustomParserFactory(nLibType)
  print("num = ", num)
  if 0 < num and getDefFunc then
    local curLibrary = self.data.Library[nLibType]
    for classType = 1, #curLibrary.Class do
      if curLibrary.Class[classType].strType == "custom" then
        curLibrary.Class[classType].IDList = {}
        curLibrary.Class[classType].defList = {}
        for j = 1, num do
          local def = getDefFunc(j - 1)
          if def then
            table.insert(curLibrary.Class[classType].IDList, def.ID)
            local defStruct = self:CreateDefStruct(nLibType, def)
            table.insert(curLibrary.Class[classType].defList, defStruct)
          end
        end
        break
      end
    end
  end
end

function MapEditBlockLibModel:CreateCSVParserFactory(nLibType)
  print("CreateCSVParserFactory: nLibType = ", nLibType)
  local num = 0
  local getDefFunc
  if nLibType == 1 then
    num = BlockDefCsv:getNum()
    
    function getDefFunc(index)
      local def = BlockDefCsv:get(index, false)
      return def
    end
  elseif nLibType == 2 then
    num = ItemDefCsv:getNum()
    
    function getDefFunc(index)
      return ItemDefCsv:get(index)
    end
  elseif nLibType == 3 then
    num = ProjectileDefCsv:getNum()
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
            if key == "TerrainEditor" then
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
      local specialdef = specialIdxToDef[index]
      if specialdef then
        return specialdef
      end
      if index < ProjectileDefCsv:getNum() then
        return ProjectileDefCsv:getByIndex(index)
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
  else
    if nLibType == 6 then
      num = DefMgr:getTriggerActDefNum()
      
      function getDefFunc(index)
        return DefMgr:getTriggerActDefByIndex(index)
      end
    else
    end
  end
  return num, getDefFunc
end

function MapEditBlockLibModel:CreateCustomParserFactory(nLibType)
  print("CreateCustomParserFactory: nLibType = ", nLibType)
  local num = 0
  local getDefFunc
  if nLibType == 1 then
    num = ModMgr:getBlockCount()
    
    function getDefFunc(index)
      return ModMgr:tryGetBlockDefByIndex(index)
    end
  elseif nLibType == 2 then
    num = #self.customItemLib
    
    function getDefFunc(index)
      return self.customItemLib[index + 1]
    end
  elseif nLibType == 3 then
    num = #self.customProjectleLib
    
    function getDefFunc(index)
      return self.customProjectleLib[index + 1]
    end
  elseif nLibType == 4 then
    num = ModMgr:getMonsterCount()
    
    function getDefFunc(index)
      return ModMgr:tryGetMonsterDefByIndex(index)
    end
  elseif nLibType == 5 then
  elseif nLibType == 6 then
  end
  return num, getDefFunc
end

function MapEditBlockLibModel:ParseCustomProjectle()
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

function MapEditBlockLibModel:SetCurClassIDList(IDList)
  print("MapEditBlockLibModel:SetCurClassIDList:")
  local curLibrary = self.curLibrary
  if curLibrary and curLibrary.Class then
    local Class = curLibrary.Class[self.curClassIndex]
    if Class then
      Class.IDList = {}
      Class.IDList = IDList
    end
  end
end

function MapEditBlockLibModel:SetCurSelectID(index)
  print("MapEditBlockLibModel:SetCurSelectID: index = ", index)
  local curLibrary = self.curLibrary
  if curLibrary and curLibrary.Class then
    local Class = curLibrary.Class[self.curClassIndex]
    if Class then
      self.curSelectID = Class.IDList[index]
      print("ID = ", self.curSelectID)
      return self.curSelectID
    end
  end
  return 0
end

function MapEditBlockLibModel:GetCurSelectID()
  return self.curSelectID
end

function MapEditBlockLibModel:SetIsOnlyFillAtmosphere(isOnlyFillAtmosphere)
  self.isOnlyFillAtmosphere = isOnlyFillAtmosphere
end

function MapEditBlockLibModel:GetIsOnlyFillAtmosphere()
  return self.isOnlyFillAtmosphere
end

function MapEditBlockLibModel:UpadeReplaceBlockIds(blockId, isSelect)
  local contain, pos = IsInTable(blockId, self.replaceBlockIds)
  if not contain then
    if isSelect then
      table.insert(self.replaceBlockIds, blockId)
    end
  elseif not isSelect then
    table.remove(self.replaceBlockIds, pos)
  end
end

function MapEditBlockLibModel:GetReplaceBlockIds()
  return self.replaceBlockIds
end

function MapEditBlockLibModel:ClearReplaceBlockIds()
  self.replaceBlockIds = {}
end

function IsInTable(value, tbl)
  for k, v in ipairs(tbl) do
    if v == value then
      return true, k
    end
  end
  return false
end
