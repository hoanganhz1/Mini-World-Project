local PluginChooseOriginalDlgModel = Class("PluginChooseOriginalDlgModel", ClassList.UIBaseModel)

function PluginChooseOriginalDlgModel:Create(param)
  return ClassList.PluginChooseOriginalDlgModel.new(param)
end

function PluginChooseOriginalDlgModel:Init(param)
  self.super:Init(param)
  self:InitData()
end

function PluginChooseOriginalDlgModel:ResetData()
  self.curLibrary = nil
  self.curLibraryType = 0
  self.isOnlyFillAtmosphere = true
  self.customItemLib = {}
  self.customProjectleLib = {}
end

function PluginChooseOriginalDlgModel:SetIncomingParam(param)
  self.data.incomingParam = param
end

function PluginChooseOriginalDlgModel:GetIncomingParam()
  return self.data.incomingParam
end

function PluginChooseOriginalDlgModel:InitData()
  self:ResetData()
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
end

function PluginChooseOriginalDlgModel:LoadDefFromCSV(nLibType)
  print("PluginChooseOriginalDlgModel:LoadDefFromCSV: nLibType = ", nLibType)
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

function PluginChooseOriginalDlgModel:LoadCustomDef(nLibType)
  print("PluginChooseOriginalDlgModel:LoadCustomDef: nLibType = ", nLibType)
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

function PluginChooseOriginalDlgModel:CreateCSVParserFactory(nLibType)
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

function PluginChooseOriginalDlgModel:CreateCustomParserFactory(nLibType)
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

function PluginChooseOriginalDlgModel:CreateDefStruct(nLibType, _objDef)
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
    elseif nLibType == 2 then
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
          MiniuiSetItemIcon(self.ID, icon)
        elseif self.objDef.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
          MiniuiSetItemIcon(self.ID, icon)
        elseif self.objDef.ModelType == MONSTER_IMPORT_MODEL then
          MiniuiSetItemIcon(self.ID, icon)
        else
          MiniuiSetActorIcon(icon, self.objDef.ID)
        end
      end
    elseif nLibType == 5 then
      function def:SetIconFunc(icon)
        local path = "ui/bufficons/" .. self.objDef.IconName .. ".png"
        
        icon:setIcon(path)
        print("path = ", path)
      end
    elseif nLibType == 6 then
      def.Name = GetS(_objDef.stringID)
      
      function def:SetIconFunc(icon)
        local path = "ui/animact/" .. self.objDef.Icon .. ".png"
        icon:setIcon(path)
        print("path = ", path)
      end
    end
    def.objDef = _objDef
  else
    def = nil
  end
  return def
end

function PluginChooseOriginalDlgModel:SelectLibraryByType(nLibType)
  print("PluginChooseOriginalDlgModel:SelectLibraryByType:")
  self:ResetData()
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

function PluginChooseOriginalDlgModel:ParseCustomProjectle()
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

function PluginChooseOriginalDlgModel:GetTitle(isReplaceBlock)
  if isReplaceBlock then
    return GetS(25012)
  elseif self.curLibrary and self.curLibrary.TitleStrID then
    return GetS(self.curLibrary.TitleStrID)
  end
  return ""
end
