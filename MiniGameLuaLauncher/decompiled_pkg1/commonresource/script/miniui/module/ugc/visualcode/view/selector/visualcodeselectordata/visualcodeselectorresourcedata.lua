local VisualCodeSelectorResourceData = ClassEx("VisualCodeSelectorResourceData")

function VisualCodeSelectorResourceData:Init()
  self.pluginAddId = -1001
  self.NewEditType = {
    [1] = {
      ID = 1,
      DefaultID = 4094,
      key = "block",
      getdef = function(id)
        return BlockDefCsv:get(id, false)
      end
    },
    [2] = {
      ID = 2,
      DefaultID = 4000,
      key = "actor",
      getdef = function(id)
        return MonsterCsv:get(id)
      end
    },
    [3] = {
      ID = 3,
      DefaultID = nil,
      key = "item",
      getdef = function(id)
        return ItemDefCsv:get(id)
      end
    },
    [4] = "",
    [5] = "customui",
    [6] = {
      ID = 7,
      DefaultID = 1001000,
      key = "status",
      getdef = function(id)
        return DefMgr:getStatusDef(id)
      end
    },
    [7] = {
      ID = 6,
      DefaultID = 4000,
      key = "plot",
      getdef = function(id)
        return ModEditorMgr:getNpcPlotDefById(id) or DefMgr:getNpcPlotDef(id)
      end
    },
    [8] = {
      ID = 4,
      DefaultID = 1000,
      key = "craft",
      getdef = function(id)
        return DefMgr:getCraftingDef(id)
      end
    },
    [9] = {
      ID = 5,
      DefaultID = 100,
      key = "furnace",
      getdef = function(id)
        return DefMgr:getFurnaceDef(id)
      end
    },
    [10] = "modpkg"
  }
  self.m_ResData = {}
  self.GetDataConfig = {
    [VisualCodeDef.selectorResource.block] = {
      GetDefaultCount = function()
        return BlockDefCsv:getNum()
      end,
      GetDefaultDef = function(ix)
        return BlockDefCsv:get(ix - 1, false)
      end,
      CheckDef = function(def)
        if def then
          if def.TriggerType > 0 then
            if 0 < def.CopyID then
              if self.m_selectuuid ~= "" and def.gamemod and def.gamemod.GetUUID and self.m_selectuuid ~= def.gamemod:GetUUID() then
                return
              end
              return 6
            end
            if def.TriggerType <= 6 then
              return def.TriggerType
            end
          elseif def.Texture2 ~= "" and string.len(def.Texture2) > 10 and tonumber(def.Texture2) then
            return 6
          end
        end
      end,
      isPlugin = function(def)
        return def.gamemod ~= nil
      end,
      GetTypeName = function(type)
        local names = {
          GetS(15351),
          GetS(15352),
          GetS(15353),
          GetS(15354),
          GetS(15355),
          GetS(34224)
        }
        return names[type]
      end,
      GetTabIconPath = function(type)
        if type == 6 then
          return {
            "ui://ugc_visualcode/icon_custom_1",
            "ui://ugc_visualcode/icon_custom_2"
          }
        end
        return {
          "ui://ugc_visualcode/icon_block_" .. type .. "1",
          "ui://ugc_visualcode/icon_block_" .. type .. "2"
        }
      end,
      GetCustomPluginAddDef = function()
        local def = {
          ID = self.pluginAddId,
          Name = GetS(4093),
          gamemod = {},
          CopyID = 1,
          TriggerType = 1,
          type = -1,
          addflag = true,
          FirstClassifyID = 1,
          SecondClassifyID = 19
        }
        return def
      end,
      IsEdited = function(def, itype)
        if itype and itype == 6 then
          return true
        elseif def.EditType ~= nil and def.EditType > 0 then
          return true
        end
        return false
      end,
      GetUUID = function(def)
        if def and def.gamemod then
          return def.gamemod:getUUID()
        end
      end
    },
    [VisualCodeDef.selectorResource.creature] = {
      GetDefaultCount = function()
        return MonsterCsv:getNum()
      end,
      GetDefaultDef = function(ix)
        return MonsterCsv:getByIndex(ix - 1)
      end,
      CheckDef = function(def)
        if def then
          if def.CopyID > 0 then
            if self.m_selectuuid ~= "" and def.gamemod and def.gamemod.GetUUID and self.m_selectuuid ~= def.gamemod:GetUUID() then
              return
            end
            return 6
          end
          if 0 < def.TriggerType and def.TriggerType < 7 then
            return def.TriggerType
          elseif def.Model ~= "" and string.len(def.Model) > 10 then
            return 6
          end
        end
      end,
      isPlugin = function(def)
        return def.gamemod ~= nil
      end,
      GetTypeName = function(type)
        local names = {
          GetS(15366),
          GetS(15367),
          GetS(15368),
          GetS(15369),
          GetS(15370),
          GetS(34224)
        }
        return names[type]
      end,
      GetTabIconPath = function(type)
        if type == 6 then
          return {
            "ui://ugc_visualcode/icon_custom_1",
            "ui://ugc_visualcode/icon_custom_2"
          }
        end
        return {
          "ui://ugc_visualcode/icon_actor_" .. type .. "1",
          "ui://ugc_visualcode/icon_actor_" .. type .. "2"
        }
      end,
      GetCustomCount = function()
        return ModMgr:getMonsterCountEx()
      end,
      GetCustomDef = function(ix)
        local def = ModMgr:tryGetMonsterDefByIndexEx(ix - 1)
        if def and def.gamemod then
          if self.m_selectuuid ~= "" and self.m_selectuuid ~= def.gamemod:GetUUID() then
            return nil
          end
          return def
        end
      end,
      GetCustomPluginAddDef = function()
        local def = {
          ID = self.pluginAddId,
          Name = GetS(4093),
          gamemod = {},
          CopyID = 1,
          TriggerType = 1,
          type = -1,
          addflag = true,
          FirstClassifyID = 2,
          SecondClassifyID = 29
        }
        return def
      end,
      IsEdited = function(def, itype)
        if itype and itype == 6 then
          return true
        elseif def.EditType ~= nil and def.EditType > 0 then
          return true
        end
        return false
      end,
      GetUUID = function(def)
        if def and def.gamemod then
          return def.gamemod:getUUID()
        end
      end
    },
    [VisualCodeDef.selectorResource.item] = {
      GetDefaultCount = function()
        return ItemDefCsv:getNum()
      end,
      GetDefaultDef = function(ix)
        return ItemDefCsv:get(ix - 1)
      end,
      CheckDef = function(def)
        if def then
          if def.ID == 10114 or def.ID == 10103 or def.ID == 12226 or def.ID == 12227 or def.ID == 12228 or def.ID == 12229 or def.ID == 12230 then
            return
          end
          if def.Name and def.Name ~= "" then
            if def.CopyID > 0 then
              if self.m_selectuuid ~= "" and def.gamemod and def.gamemod.GetUUID and self.m_selectuuid ~= def.gamemod:GetUUID() then
                return
              end
              return 13
            end
            if 0 < def.TriggerType and 13 > def.TriggerType then
              return def.TriggerType
            elseif def.Model ~= "" and string.len(def.Model) > 10 then
              return 13
            end
          end
        end
      end,
      isPlugin = function(def)
        return def.gamemod ~= nil
      end,
      GetTypeName = function(type)
        local names = {
          GetS(15351),
          GetS(15352),
          GetS(15353),
          GetS(15354),
          GetS(15355),
          GetS(15357),
          GetS(15358),
          GetS(15359),
          GetS(15360),
          GetS(15361),
          GetS(15362),
          GetS(15363),
          GetS(34224)
        }
        return names[type]
      end,
      GetTabIconPath = function(type)
        if type == 13 then
          return {
            "ui://ugc_visualcode/icon_custom_1",
            "ui://ugc_visualcode/icon_custom_2"
          }
        elseif type <= 5 then
          return {
            "ui://ugc_visualcode/icon_block_" .. type .. "1",
            "ui://ugc_visualcode/icon_block_" .. type .. "2"
          }
        else
          return {
            "ui://ugc_visualcode/icon_item_" .. type - 5 .. "1",
            "ui://ugc_visualcode/icon_item_" .. type - 5 .. "2"
          }
        end
      end,
      GetCustomCount = function()
        return ModMgr:getItemCountEx()
      end,
      GetCustomDef = function(ix)
        local def = ModMgr:tryGetItemDefByIndexEx(ix - 1)
        if def and def.TriggerType < 5 and def.gamemod then
          if self.m_selectuuid ~= "" and self.m_selectuuid ~= def.gamemod:GetUUID() then
            return nil
          end
          return def
        end
      end,
      GetCustomPluginAddDef = function()
        local def = {
          ID = self.pluginAddId,
          Name = GetS(4093),
          gamemod = {},
          CopyID = 1,
          TriggerType = 1,
          type = -1,
          addflag = true,
          FirstClassifyID = 3,
          SecondClassifyID = 39
        }
        return def
      end,
      IsEdited = function(def, itype)
        if itype and itype == 13 then
          return true
        elseif def.EditType ~= nil and def.EditType > 0 then
          return true
        end
        return false
      end,
      GetUUID = function(def)
        if def and def.gamemod then
          return def.gamemod:getUUID()
        end
      end
    },
    [VisualCodeDef.selectorResource.Projectile] = {
      GetDefaultCount = function()
        return ItemDefCsv:getNum()
      end,
      GetDefaultDef = function(ix)
        return ItemDefCsv:get(ix - 1)
      end,
      CheckDef = function(def)
        if def then
          if def.ID == 10103 then
            return
          end
          if def.Name and def.Name ~= "" and def.TriggerType == 12 then
            if def.CopyID > 0 then
              if self.m_selectuuid ~= "" and def.gamemod and def.gamemod.GetUUID and self.m_selectuuid ~= def.gamemod:GetUUID() then
                return
              end
              return 2
            end
            return 1
          end
        end
      end,
      isPlugin = function(def)
        return def.gamemod ~= nil
      end,
      GetTypeName = function(type)
        return type == 1 and GetS(15363) or GetS(34224)
      end,
      GetTabIconPath = function(type)
        if type == 2 then
          return {
            "ui://ugc_visualcode/icon_custom_1",
            "ui://ugc_visualcode/icon_custom_2"
          }
        end
        return {
          "ui://ugc_visualcode/icon_item_71",
          "ui://ugc_visualcode/icon_item_72"
        }
      end,
      GetCustomPluginAddDef = function()
        local def = {
          ID = self.pluginAddId,
          Name = GetS(4093),
          gamemod = {},
          CopyID = 1,
          TriggerType = 12,
          type = -1,
          addflag = true,
          FirstClassifyID = 3,
          SecondClassifyID = 39
        }
        return def
      end,
      IsEdited = function(def, itype)
        if itype and itype == 2 then
          return true
        elseif def.EditType ~= nil and def.EditType > 0 then
          return true
        end
        return false
      end,
      GetUUID = function(def)
        if def and def.gamemod then
          return def.gamemod:getUUID()
        end
      end
    },
    [VisualCodeDef.selectorResource.equip] = {
      GetDefaultCount = function()
        return ItemDefCsv:getNum()
      end,
      GetDefaultDef = function(ix)
        return ItemDefCsv:get(ix - 1)
      end,
      CheckDef = function(def)
        if def then
          if def.ID == 10114 then
            return
          end
          if def.Name and def.Name ~= "" and def.TriggerType == 9 then
            if def.CopyID > 0 then
              if self.m_selectuuid ~= "" and def.gamemod and def.gamemod.GetUUID and self.m_selectuuid ~= def.gamemod:GetUUID() then
                return
              end
              return 2
            end
            return 1
          end
        end
      end,
      isPlugin = function(def)
        return def.gamemod ~= nil
      end,
      GetTypeName = function(type)
        return type == 1 and GetS(15360) or GetS(34224)
      end,
      GetTabIconPath = function(type)
        if type == 2 then
          return {
            "ui://ugc_visualcode/icon_custom_1",
            "ui://ugc_visualcode/icon_custom_2"
          }
        end
        return {
          "ui://ugc_visualcode/icon_item_41",
          "ui://ugc_visualcode/icon_item_42"
        }
      end,
      GetCustomPluginAddDef = function()
        local def = {
          ID = self.pluginAddId,
          Name = GetS(4093),
          gamemod = {},
          CopyID = 1,
          TriggerType = 9,
          type = -1,
          addflag = true,
          FirstClassifyID = 3,
          SecondClassifyID = 39
        }
        return def
      end,
      IsEdited = function(def, itype)
        if itype and itype == 2 then
          return true
        elseif def.EditType ~= nil and def.EditType > 0 then
          return true
        end
        return false
      end,
      GetUUID = function(def)
        if def and def.gamemod then
          return def.gamemod:getUUID()
        end
      end
    },
    [VisualCodeDef.selectorResource.effect] = {
      GetDefaultCount = function()
        return DefMgr:getParticleDefNum()
      end,
      GetDefaultDef = function(ix)
        return DefMgr:getParticleDefByIndex(ix - 1)
      end,
      CheckDef = function(def)
        if def and def.TriggerType > 0 and 0 < def.Type and def.Type < 8 then
          return def.Type
        end
      end,
      GetIconPath = function(def)
        return "ui/particlesicons/" .. def.IconName .. ".png"
      end,
      GetTypeName = function(type)
        local names = {
          GetS(15379),
          GetS(15380),
          GetS(15381),
          GetS(15382),
          GetS(15383),
          GetS(15384),
          GetS(15385)
        }
        return names[type]
      end,
      GetTabIconPath = function(type)
        return {
          "ui://ugc_visualcode/icon_effect_" .. type .. "1",
          "ui://ugc_visualcode/icon_effect_" .. type .. "2"
        }
      end
    },
    [VisualCodeDef.selectorResource.music] = {
      GetDefaultCount = function()
        return DefMgr:getSoundDefNum()
      end,
      GetDefaultDef = function(ix)
        return DefMgr:getSoundDefByIndex(ix - 1)
      end,
      CheckDef = function(def)
        if def and def.TriggerType > 0 and 0 < def.Type and def.Type <= 10 then
          return def.Type
        end
      end,
      GetIconPath = function(def)
        return "ui/sounds/" .. def.IconName .. ".png"
      end,
      GetTypeName = function(type)
        local names = {
          GetS(15389),
          GetS(15390),
          GetS(15391),
          GetS(15392),
          GetS(15393),
          GetS(15394),
          GetS(15395),
          GetS(15385),
          GetS(15399),
          GetS(16159)
        }
        return names[type]
      end,
      GetTabIconPath = function(type)
        if type == 10 then
          return {
            "ui://ugc_visualcode/icon_custom_1",
            "ui://ugc_visualcode/icon_custom_2"
          }
        elseif type == 6 then
          return {
            "ui://ugc_visualcode/icon_effect_61",
            "ui://ugc_visualcode/icon_effect_62"
          }
        elseif type == 8 then
          return {
            "ui://ugc_visualcode/icon_effect_71",
            "ui://ugc_visualcode/icon_effect_72"
          }
        end
        return {
          "ui://ugc_visualcode/icon_music_" .. type .. "1",
          "ui://ugc_visualcode/icon_music_" .. type .. "2"
        }
      end,
      GetCustomCount = function()
        local list = GetInst("ResourceDataManager"):GetCustomAudioList(true)
        local ret = {}
        local SoundPath = GetInst("ResourceDataManager"):GetDownloadDir()
        for index, value in ipairs(list) do
          local def = {
            TriggerType = 1,
            Type = 10,
            ID = value.uuid,
            Name = value.name,
            IconName = "sounds09",
            SoundPath = SoundPath
          }
          table.insert(ret, def)
        end
        return #ret, ret
      end,
      GetCustomDef = function(ix)
        local list = GetInst("ResourceDataManager"):GetCustomAudioList(true)
        local tmp = list[ix]
        if tmp then
          local def = {
            TriggerType = 1,
            Type = 10,
            ID = tmp.uuid,
            Name = tmp.name,
            IconName = "sounds09",
            SoundPath = GetInst("ResourceDataManager"):GetDownloadDir()
          }
          return def
        end
      end
    },
    [VisualCodeDef.selectorResource.motion] = {
      GetDefaultCount = function()
        return DefMgr:getTriggerActDefNum()
      end,
      GetDefaultDef = function(ix)
        return DefMgr:getTriggerActDefByIndex(ix - 1)
      end,
      CheckDef = function(def)
        if def and def.TriggerType > 0 and def.Icon ~= "" and def.TriggerType < 4 then
          return def.TriggerType
        end
      end,
      GetIconPath = function(def)
        return "ui/animact/" .. def.Icon .. ".png"
      end,
      GetTypeName = function(type)
        local names = {
          GetS(15376),
          GetS(15377),
          GetS(15378)
        }
        return names[type]
      end,
      GetTabIconPath = function(type)
        if type == 1 then
          return {
            "ui://ugc_visualcode/icon_music_21",
            "ui://ugc_visualcode/icon_music_22"
          }
        else
          return {
            "ui://ugc_visualcode/icon_motion_31",
            "ui://ugc_visualcode/icon_motion_32"
          }
        end
      end
    },
    [VisualCodeDef.selectorResource.buff] = {
      GetDefaultCount = function()
        return DefMgr:getStatusNum()
      end,
      GetDefaultDef = function(ix)
        return DefMgr:getStatusDefByIndex(ix - 1)
      end,
      CheckDef = function(def)
        if def then
          if def.CopyID > 0 then
            if self.m_selectuuid ~= "" and def.ModDescInfo and self.m_selectuuid ~= def.ModDescInfo.uuid then
              return
            end
            return 4
          end
          if 0 < def.TriggerType and 4 > def.TriggerType then
            return def.TriggerType
          end
        end
      end,
      GetIconPath = function(def)
        local iconLibDef = DefMgr:getIconLibDef(def.Status.IconID)
        if iconLibDef then
          local statusIconFilePath = {
            "bufficons",
            "itemskillicons",
            "aiicons",
            "animact"
          }
          local buffFilePath = statusIconFilePath[iconLibDef.Type]
          return "ui/" .. buffFilePath .. "/" .. iconLibDef.IconName .. ".png"
        end
      end,
      GetTypeName = function(type)
        local names = {
          GetS(15372),
          GetS(15373),
          GetS(15374),
          GetS(34224)
        }
        return names[type]
      end,
      GetTabIconPath = function(type)
        if type == 4 then
          return {
            "ui://ugc_visualcode/icon_custom_1",
            "ui://ugc_visualcode/icon_custom_2"
          }
        end
        return {
          "ui://ugc_visualcode/icon_buff_" .. type .. "1",
          "ui://ugc_visualcode/icon_buff_" .. type .. "2"
        }
      end,
      GetCustomCount = function()
        return ModMgr:getStatusCount()
      end,
      GetCustomDef = function(ix)
        local def = ModMgr:tryGetStatusDefByIndexEx(ix - 1)
        if def then
          if self.m_selectuuid ~= "" and self.m_selectuuid ~= def.ModDescInfo.uuid then
            return nil
          end
          return def
        end
      end,
      GetCustomPluginAddDef = function()
        local def = {
          ID = self.pluginAddId,
          Name = GetS(4093),
          gamemod = {},
          CopyID = 1,
          TriggerType = 1,
          type = -1,
          addflag = true,
          FirstClassifyID = 6,
          SecondClassifyID = 69
        }
        return def
      end,
      IsEdited = function(def, itype)
        if itype and itype == 4 then
          return true
        elseif def and def.ModDescInfo and def.ModDescInfo.uuid and def.ModDescInfo.uuid ~= "" then
          return true
        elseif def and def.AtkEffectTypeSID and def.AtkEffectTypeSID > 0 then
          return true
        end
        return false
      end,
      GetUUID = function(def)
        if def then
          return def.ModDescInfo.uuid
        end
      end
    },
    [VisualCodeDef.selectorResource.uishoweffect] = {
      GetDefaultCount = function()
        return GetInst("CsvConfig"):GetLineNum("DevUIAnimation")
      end,
      GetDefaultDef = function(ix)
        return GetInst("CsvConfig"):GetOneLineValues("DevUIAnimation", ix)
      end,
      CheckDef = function(def)
        if def and def.Open > 0 and def.Type == 1 then
          return 1
        end
      end,
      GetIconPath = function(def)
        return ""
      end,
      GetTypeName = function(type)
        return GetS(3820)
      end,
      GetTabIconPath = function(type)
        return {
          "ui://ugc_visualcode/icon_uianim_1",
          "ui://ugc_visualcode/icon_uianim_2"
        }
      end
    },
    [VisualCodeDef.selectorResource.uihideeffect] = {
      GetDefaultCount = function()
        return GetInst("CsvConfig"):GetLineNum("DevUIAnimation")
      end,
      GetDefaultDef = function(ix)
        return GetInst("CsvConfig"):GetOneLineValues("DevUIAnimation", ix)
      end,
      CheckDef = function(def)
        if def and def.Open > 0 and def.Type == 2 then
          return 1
        end
      end,
      GetIconPath = function(def)
        return ""
      end,
      GetTypeName = function(type)
        return GetS(3820)
      end,
      GetTabIconPath = function(type)
        return {
          "ui://ugc_visualcode/icon_uianim_1",
          "ui://ugc_visualcode/icon_uianim_2"
        }
      end
    },
    [VisualCodeDef.selectorResource.uianimeffect] = {
      GetDefaultCount = function()
        return GetInst("CsvConfig"):GetLineNum("DevUIAnimation")
      end,
      GetDefaultDef = function(ix)
        return GetInst("CsvConfig"):GetOneLineValues("DevUIAnimation", ix)
      end,
      CheckDef = function(def)
        if def and def.Open > 0 and def.Type == 3 then
          return 1
        end
      end,
      GetIconPath = function(def)
        return ""
      end,
      GetTypeName = function(type)
        return GetS(3820)
      end,
      GetTabIconPath = function(type)
        return {
          "ui://ugc_visualcode/icon_uianim_1",
          "ui://ugc_visualcode/icon_uianim_2"
        }
      end
    },
    [VisualCodeDef.selectorResource.uitexteffect] = {
      GetDefaultCount = function()
        return GetInst("CsvConfig"):GetLineNum("DevUIAnimation")
      end,
      GetDefaultDef = function(ix)
        return GetInst("CsvConfig"):GetOneLineValues("DevUIAnimation", ix)
      end,
      CheckDef = function(def)
        if def and def.Open > 0 and def.Type == 4 then
          return 1
        end
      end,
      GetIconPath = function(def)
        return ""
      end,
      GetTypeName = function(type)
        return GetS(3820)
      end,
      GetTabIconPath = function(type)
        return {
          "ui://ugc_visualcode/icon_uianim_1",
          "ui://ugc_visualcode/icon_uianim_2"
        }
      end
    },
    [VisualCodeDef.selectorResource.customui] = {
      GetDefaultCount = function()
        return UIProjectLibMgr:GetProjectCount(1)
      end,
      GetDefaultDef = function(ix)
        local project = UIProjectLibMgr:GetProjcetByIndex(1, ix)
        if project then
          local data = {}
          data.Name = project:GetName()
          data.ID = project:GetId()
          return data
        end
      end,
      CheckDef = function(def)
        if def then
          return 1
        end
      end,
      GetIconPath = function(def)
        return ""
      end,
      GetTypeName = function(type)
        return GetS(3820)
      end,
      GetTabIconPath = function(type)
        return {
          "ui://ugc_visualcode/icon_uianim_1",
          "ui://ugc_visualcode/icon_uianim_2"
        }
      end
    },
    [VisualCodeDef.selectorResource.lineanim] = {
      GetDefaultCount = function()
        return 20
      end,
      GetDefaultDef = function(ix)
        local sortix = {
          3,
          4,
          5,
          6,
          7,
          8,
          9,
          10,
          11,
          12,
          13,
          14,
          15,
          16,
          17,
          18,
          19,
          20,
          1,
          2
        }
        local paramid = 850000 + sortix[ix]
        local tmcfg = GetInst("CsvConfig"):GetOneLineById("CodeBlockEnum", paramid)
        if tmcfg then
          local data = {}
          data.Name = tmcfg.Name
          data.ID = paramid
          return data
        end
      end,
      CheckDef = function(def)
        if def then
          return 1
        end
      end,
      GetIconPath = function(def)
        return ""
      end,
      GetTypeName = function(type)
        return GetS(3820)
      end,
      GetTabIconPath = function(type)
        return {
          "ui://ugc_visualcode/icon_curve",
          "ui://ugc_visualcode/icon_curve"
        }
      end
    },
    [VisualCodeDef.selectorResource.devskin] = {
      GetDefaultCount = function()
        return GetInst("NewDeveloperStoreSkinDataHelper"):GetSkinCfgNum()
      end,
      GetDefaultDef = function(ix)
        local itemData = GetInst("NewDeveloperStoreSkinDataHelper"):GetSkinCfgByIdx(ix)
        if itemData and itemData.modelInfo and itemData.state == 1 then
          local data = {}
          data.Name = itemData.name
          data.ID = itemData.modelInfo.modelID
          return data
        end
      end,
      CheckDef = function(def)
        if def then
          return 1
        end
      end,
      GetIconPath = function(def)
        return ""
      end,
      GetTypeName = function(type)
        return GetS(3627)
      end,
      GetTabIconPath = function(type)
        return {
          "ui://ugc_visualcode/icon_model_31",
          "ui://ugc_visualcode/icon_model_32"
        }
      end
    }
  }
  self.ModelDataConfig = {
    tcount = 5,
    [1] = {
      name = GetS(31006),
      tabicon = {
        "ui://ugc_visualcode/icon_mat_41",
        "ui://ugc_visualcode/icon_mat_42_selector"
      },
      subtab = 5,
      [1] = {
        subName = GetS(3820)
      },
      [2] = {
        subName = GetS(15366)
      },
      [3] = {
        subName = GetS(15367)
      },
      [4] = {
        subName = GetS(15368)
      },
      [5] = {
        subName = GetS(15369)
      }
    },
    [2] = {
      name = GetS(31004),
      tabicon = {
        "ui://ugc_visualcode/icon_var_171",
        "ui://ugc_visualcode/icon_var_172"
      },
      subtab = 4,
      [1] = {
        subName = GetS(3820)
      },
      [2] = {
        subName = GetS(30107)
      },
      [3] = {
        subName = GetS(30104)
      },
      [4] = {
        subName = GetS(9246)
      }
    },
    [3] = {
      name = GetS(3627),
      tabicon = {
        "ui://ugc_visualcode/icon_model_31",
        "ui://ugc_visualcode/icon_model_32"
      },
      subtab = 3,
      [1] = {
        subName = GetS(3820)
      },
      [2] = {
        subName = GetS(16101)
      },
      [3] = {
        subName = GetS(16100)
      }
    },
    [4] = {
      name = GetS(34604),
      tabicon = {
        "ui://ugc_visualcode/icon_mat_21",
        "ui://ugc_visualcode/icon_mat_22_selector"
      },
      subtab = 5,
      [1] = {
        subName = GetS(3820)
      },
      [2] = {
        subName = GetS(16282)
      },
      [3] = {
        subName = GetS(16284)
      },
      [4] = {
        subName = GetS(8508)
      },
      [5] = {
        subName = GetS(9062)
      }
    },
    [5] = {
      name = GetS(3528),
      tabicon = {
        "ui://ugc_visualcode/icon_mat_11",
        "ui://ugc_visualcode/icon_mat_12_selector"
      },
      subtab = 5,
      [1] = {
        subName = GetS(3820)
      },
      [2] = {
        subName = GetS(15351)
      },
      [3] = {
        subName = GetS(15352)
      },
      [4] = {
        subName = GetS(15353)
      },
      [5] = {
        subName = GetS(15354)
      }
    }
  }
  self.CUSTOMPIC_MAPLIB = 11
  self.PicDataConfig = {
    [10] = {
      name = GetS(111801),
      tabicon = {
        "ui://ugc_visualcode/icon_img_11",
        "ui://ugc_visualcode/icon_img_12"
      }
    },
    [DEVUI_ICONRES_TYPE_CUSTOMPIC] = {
      name = GetS(16101),
      tabicon = {
        "ui://ugc_visualcode/icon_custom_1",
        "ui://ugc_visualcode/icon_custom_2"
      }
    },
    [DEVUI_ICONRES_TYPE_NORMAL] = {
      name = GetS(111803),
      tabicon = {
        "ui://ugc_visualcode/icon_img_21",
        "ui://ugc_visualcode/icon_img_22"
      }
    },
    [DEVUI_ICONRES_TYPE_ITEM] = {
      name = GetS(15356),
      tabicon = {
        "ui://ugc_visualcode/icon_mat_21",
        "ui://ugc_visualcode/icon_mat_22_selector"
      }
    },
    [DEVUI_ICONRES_TYPE_BLOCK] = {
      name = GetS(8544),
      tabicon = {
        "ui://ugc_visualcode/icon_mat_11",
        "ui://ugc_visualcode/icon_mat_12_selector"
      }
    },
    [DEVUI_ICONRES_TYPE_MONSTER] = {
      name = GetS(15365),
      tabicon = {
        "ui://ugc_visualcode/icon_mat_41",
        "ui://ugc_visualcode/icon_mat_42_selector"
      }
    },
    [DEVUI_ICONRES_TYPE_ICONBANK] = {
      name = GetS(11094),
      tabicon = {
        "ui://ugc_visualcode/icon_img_61",
        "ui://ugc_visualcode/icon_img_62"
      }
    },
    [self.CUSTOMPIC_MAPLIB] = {
      name = GetS(16100),
      tabicon = {
        "ui://ugc_visualcode/icon_custom_1",
        "ui://ugc_visualcode/icon_custom_2"
      }
    }
  }
end

function VisualCodeSelectorResourceData:Clear()
  self.m_ResData = {}
end

function VisualCodeSelectorResourceData:GetModel()
  if self.m_ResData[VisualCodeDef.selectorResource.model] then
    return self.m_ResData[VisualCodeDef.selectorResource.model]
  end
  if GetInst("GeniusMgr"):IsOpenGeniusSys() then
    self.ModelDataConfig[2] = {
      name = GetS(31004),
      tabicon = {
        "ui://ugc_visualcode/icon_var_171",
        "ui://ugc_visualcode/icon_var_172"
      },
      subtab = 3,
      [1] = {
        subName = GetS(3820)
      },
      [2] = {
        subName = GetS(30104)
      },
      [3] = {
        subName = GetS(9246)
      }
    }
  end
  local Data = {}
  Data.tcount = self.ModelDataConfig.tcount
  for i = 1, Data.tcount do
    if i == 1 then
      Data[i] = self:GetModelByTab({ix = i, ingoreadd = true})
    else
      Data[i] = copy_table(self.ModelDataConfig[i])
      Data[i].next = {ix = i}
    end
  end
  if not self.m_ResData[VisualCodeDef.selectorResource.model] then
    self.m_ResData[VisualCodeDef.selectorResource.model] = Data
  end
  return Data
end

function VisualCodeSelectorResourceData:GetModelByTab(info)
  local Data = copy_table(self.ModelDataConfig[info.ix])
  
  local function insertData(subIndex, def)
    if subIndex and def and Data[subIndex + 1] then
      local item = {}
      if info.ix == 1 then
        item.id = "mob_" .. def.ID
        item.name = def.Name
      elseif info.ix == 2 then
        local ix = subIndex
        if GetInst("GeniusMgr"):IsOpenGeniusSys() then
          ix = ix + 1
        end
        if ix == 1 then
          item.id = "role_" .. def.Model
          item.name = def.Name
        elseif ix == 2 then
          item.id = "skin_" .. def.ID
          item.name = def.Name
        elseif ix == 3 then
          if def.addflag then
            item = def
          else
            item.id = "avator_" .. def.id
            item.def = def
            item.name = def.name
          end
        end
      elseif info.ix == 4 then
        item.id = "item_" .. def.ID
        item.name = def.Name
      elseif info.ix == 5 then
        item.id = "block_" .. def.ID
        item.name = def.Name
      elseif info.ix == 3 then
        item = def
      end
      table.insert(Data[subIndex + 1], item)
      if subIndex + 1 ~= 1 and not item.addflag then
        if info.ix ~= 3 then
          table.insert(Data[1], item)
        else
          for k, v in pairs(Data[1]) do
            if v.id == item.id then
              return
            end
          end
          table.insert(Data[1], item)
        end
      end
    end
  end
  
  if info.ix == 1 then
    local num = MonsterCsv:getNum()
    for i = 1, num do
      local def = MonsterCsv:getByIndex(i - 1)
      if def and def.Model ~= "" and def.CopyID == 0 and def.ScriptDisable ~= 1 then
        if def.TriggerType == 1 then
          insertData(1, def)
        elseif def.TriggerType == 2 then
          insertData(2, def)
        elseif def.TriggerType == 3 or def.TriggerType == 5 then
          local horseDef = DefMgr:getHorseDef(def.ID)
          if horseDef then
            if horseDef.HorseType == 2 then
              insertData(3, def)
            end
          else
            insertData(3, def)
          end
        elseif def.TriggerType == 4 and def.ID ~= 3122 then
          insertData(4, def)
        end
      end
    end
    local horseInfos = AccountManager:getAccountData():getHorse_all()
    for i = 1, #horseInfos do
      local horseInfo = horseInfos[i]
      local horseID = horseInfo.RiderID
      local level = horseInfo.RiderLevel
      for curLv = 1, level do
        local realHorseId = horseID + curLv
        local horseDef = DefMgr:getHorseDef(realHorseId)
        local monsterDef = MonsterCsv:get(realHorseId)
        if monsterDef and horseDef and horseDef.HorseType == 3 then
          insertData(3, monsterDef)
        end
      end
    end
  end
  if info.ix == 2 then
    local roleix = 1
    if not GetInst("GeniusMgr"):IsOpenGeniusSys() then
      local num = DefMgr:getRoleDefNum()
      local model = math.floor(num / 3)
      for i = 1, model do
        local def = DefMgr:getRoleDef(i, 0)
        if def and AccountManager:getAccountData():getGenuisLv(def.Model) > -1 then
          insertData(roleix, def)
        end
      end
      roleix = roleix + 1
    end
    local num = RoleSkinCsv:getNum()
    for i = 1, num do
      local skinDef = RoleSkinCsv:getByIndex(i - 1)
      if skinDef and AccountManager:getAccountData():getSkinTime(skinDef.ID) == -1 then
        insertData(roleix, skinDef)
      end
    end
    roleix = roleix + 1
    insertData(roleix, {addflag = true})
    local icount = ChangeModelManager:getAvatorCount()
    for i = 1, icount do
      local json = ChangeModelManager:getAvatorData(i - 1)
      if json ~= "" then
        local data = json2table(json)
        insertData(roleix, data)
      end
    end
  end
  if info.ix == 3 then
    local _tab = LoadResourceLibModel(RES_MODEL_CLASS)
    for index, model in ipairs(_tab) do
      insertData(1, {
        modeltype = model.modeltype,
        modelfilename = model.modelfilename,
        class = model.class,
        name = model.modelname,
        folderIndex = model.folderIndex,
        id = model.id
      })
    end
    _tab = LoadResourceLibModel(MAP_MODEL_CLASS)
    for index, model in ipairs(_tab) do
      insertData(2, {
        modeltype = model.modeltype,
        modelfilename = model.modelfilename,
        class = model.class,
        name = model.modelname,
        folderIndex = model.folderIndex,
        id = model.id
      })
    end
    _tab = LoadResourceLibModel_UGC()
    for index, model in ipairs(_tab) do
      insertData(2, model)
    end
  end
  if info.ix == 4 then
    local num = ItemDefCsv:getNum()
    for i = 4095, num do
      local def = ItemDefCsv:get(i - 1)
      if def and def.ScriptMasking and def.ScriptMasking ~= 1 and def.TriggerType >= 6 and def.TriggerType <= 12 and def.ID ~= 12781 and def.Model and def.Model ~= "" and def.CopyID == 0 then
        if def.TriggerType == 8 then
          insertData(1, def)
        elseif def.TriggerType == 10 then
          insertData(2, def)
        elseif def.TriggerType == 12 then
          insertData(3, def)
        elseif def.TriggerType == 6 or def.TriggerType == 7 or def.TriggerType == 9 then
          insertData(4, def)
        end
      end
    end
  end
  if info.ix == 5 then
    local num = BlockDefCsv:getNum()
    for i = 1, num do
      local def = BlockDefCsv:get(i - 1, false)
      if def and 1 <= def.TriggerType and def.TriggerType <= 4 and def.CopyID == 0 and def.MeshType ~= 0 then
        local ret = ChangeModelManager:hasMeshBlock(def.ID)
        if ret then
          if def.TriggerType == 1 then
            insertData(1, def)
          elseif def.TriggerType == 2 then
            insertData(2, def)
          elseif def.TriggerType == 3 then
            insertData(3, def)
          elseif def.TriggerType == 4 then
            insertData(4, def)
          end
        end
      end
    end
  end
  if not info.ingoreadd then
    self.m_ResData[VisualCodeDef.selectorResource.model][info.ix] = Data
  end
  return Data
end

function VisualCodeSelectorResourceData:GetPirture(isWorldSkyCB, foreReload)
  if self.m_ResData[VisualCodeDef.selectorResource.priture] and not foreReload then
    return self.m_ResData[VisualCodeDef.selectorResource.priture]
  end
  local Data = {}
  if not GetInst("UIEditorPicSelectorMgr").data.curLayerOneTab or foreReload then
    GetInst("UIEditorPicSelectorMgr"):getLayerOneTab(isWorldSkyCB)
  end
  local tabs = GetInst("UIEditorPicSelectorMgr").data.curLayerOneTab
  local ix = 1
  for i = 1, #tabs do
    if tabs[i] == 10 or tabs[i] == 11 or tabs[i] == 8 or tabs[i] == 0 then
      local tmdata = copy_table(self.PicDataConfig[tabs[i]])
      local cfg = GetInst("UIEditorPicSelectorMgr"):getSelectorData(i, isWorldSkyCB)
      local data = GetInst("UIEditorPicSelectorMgr"):GetPirtureByTab(i, isWorldSkyCB)
      if data and cfg then
        tmdata.subtab = #cfg
        if data.tableList and 0 < #data.tableList then
          for j = 1, #data.tableList do
            tmdata[j] = data.tableList[j]
            tmdata[j].subName = cfg[j].name
          end
          if tabs[i] == 11 or tabs[i] == 8 then
            table.insert(tmdata[1], 1, {addflag = true})
          end
          Data[ix] = tmdata
          ix = ix + 1
        end
      end
    elseif self.PicDataConfig[tabs[i]] then
      Data[ix] = copy_table(self.PicDataConfig[tabs[i]])
      Data[ix].next = {
        ix = i,
        type = tabs[i]
      }
      ix = ix + 1
    end
  end
  if not self.m_ResData[VisualCodeDef.selectorResource.priture] then
    self.m_ResData[VisualCodeDef.selectorResource.priture] = Data
  end
  Data.tcount = #Data
  return Data
end

local CodeObjectCfg = {
  [1] = {
    name = GetS(300344),
    tabicon = {
      "ui://ugc_visualcode/icon_custom_1",
      "ui://ugc_visualcode/icon_custom_2"
    },
    subtab = 1,
    [1] = {
      subName = GetS(41215)
    }
  },
  [2] = {
    name = GetS(300345),
    tabicon = {
      "ui://ugc_visualcode/icon_var_61",
      "ui://ugc_visualcode/icon_var_62"
    },
    subtab = 7,
    [1] = {
      subName = GetS(41215)
    },
    [2] = {
      subName = GetS(3528)
    },
    [3] = {
      subName = GetS(31006)
    },
    [4] = {
      subName = GetS(34604)
    },
    [5] = {
      subName = GetS(1231)
    },
    [6] = {
      subName = GetS(1230)
    },
    [7] = {
      subName = GetS(11006)
    },
    [8] = {
      subName = GetS(34606)
    }
  },
  [3] = {
    name = GetS(300346),
    tabicon = {
      "ui://ugc_visualcode/icon_ui",
      "ui://ugc_visualcode/icon_ui_select"
    },
    subtab = 1,
    [1] = {
      subName = GetS(41215)
    }
  },
  tcount = 3
}

function VisualCodeSelectorResourceData:GetCodeObject()
  local cfg = UgcDeepCopy(CodeObjectCfg)
  local workspaceDB = GetInst("CodeActorMgr"):GetWorkSpaceList()
  local codeObjs = {}
  for id, workspace in pairs(workspaceDB or {}) do
    local actorType = workspace.VCEnterEnv.actorType
    local actorId = workspace.VCEnterEnv.actorId
    if actorType == VisualCodeDef.ActorType.UI then
      actorId = workspace.VCEnterEnv.uiid
    end
    if not codeObjs[actorType] then
      codeObjs[actorType] = {}
    end
    if not codeObjs[actorType][actorId] then
      codeObjs[actorType][actorId] = {}
    end
    codeObjs[actorType][actorId] = workspace
  end
  for actorType, workspaceList in pairs(codeObjs or {}) do
    for actorId, workspace in pairs(workspaceList) do
      local list
      if actorType == VisualCodeDef.ActorType.Global then
        list = cfg[1][1]
        table.insert(list, workspace)
      elseif actorType == VisualCodeDef.ActorType.UI then
        list = cfg[3][1]
        table.insert(list, workspace)
      else
        local idx = actorType + 1
        list = cfg[2][idx]
        table.insert(cfg[2][1], workspace)
        table.insert(list, workspace)
      end
    end
  end
  return cfg
end

local BluePrintObj = {
  [1] = {
    name = GetS(6032),
    tabicon = {
      "ui://ugc_visualcode/icon_blueprint_official",
      "ui://ugc_visualcode/icon_blueprint_official_sel"
    }
  },
  [2] = {
    name = "\232\135\170\229\174\154\228\185\137",
    tabicon = {
      "ui://ugc_visualcode/icon_custom_1",
      "ui://ugc_visualcode/icon_custom_2"
    }
  },
  tcount = 2
}

function VisualCodeSelectorResourceData:GetBluePrint()
  local types = {
    [1] = OfficialBluePrint,
    [2] = CustomBluePrint
  }
  local cfg = UgcDeepCopy(BluePrintObj)
  if UGCBluePrintMgrIns then
    for index = 1, 2 do
      local typ = types[index]
      local num = UGCBluePrintMgrIns:GetBluePrintNums(typ)
      for i = 1, num do
        local idx = i - 1
        local blueprint = UGCBluePrintMgrIns:GetBluePrint(typ, idx)
        if blueprint then
          table.insert(cfg[index], {
            type = typ,
            key = blueprint:GetKey(),
            id = string.format("%d,%s", typ, blueprint:GetKey()),
            name = blueprint:GetName()
          })
        end
      end
    end
  end
  return cfg
end

local WorldSkyObj = {
  [1] = {
    name = GetS(6032),
    tabicon = {
      "ui://ugc_visualcode/icon_blueprint_official",
      "ui://ugc_visualcode/icon_blueprint_official_sel"
    }
  },
  tcount = 1
}

function VisualCodeSelectorResourceData:GetSkyBoxTemplate()
  local cfg = UgcDeepCopy(WorldSkyObj)
  if EnvSetData then
    local skyTemplates = EnvSetData:GetSkyTemplates()
    if skyTemplates then
      for i = 1, #skyTemplates do
        local template = skyTemplates[i]
        if template then
          table.insert(cfg[1], {
            type = 1,
            key = i,
            id = template.TemplateIdx,
            name = EnvSetData:GetSkyTemplateName(template.TemplateIdx),
            iconPath = template.iconPath
          })
        end
      end
    end
  end
  return cfg
end

function VisualCodeSelectorResourceData:GetPostProcessLUTTemplate()
  local cfg = UgcDeepCopy(WorldSkyObj)
  if EnvSetData then
    local defTemplate = EnvSetData:GetLutTexDefaultTemplate()
    if defTemplate then
      table.insert(cfg[1], {
        type = 1,
        key = 1,
        id = 1,
        name = defTemplate.Name,
        iconPath = defTemplate.iconPath
      })
    end
    local templates = EnvSetData:GetLutTexTemplates()
    if templates then
      for i = 1, #templates do
        local t = templates[i]
        if t then
          table.insert(cfg[1], {
            type = 1,
            key = i + 1,
            id = i + 1,
            name = t.Name,
            iconPath = t.iconPath
          })
        end
      end
    end
  end
  return cfg
end

function VisualCodeSelectorResourceData:GetPostProcessTemplate()
  local cfg = UgcDeepCopy(WorldSkyObj)
  if EnvSetData then
    local templates = EnvSetData:GetPostProcessTemplates()
    if templates then
      for i = 1, #templates do
        local t = templates[i]
        if t then
          table.insert(cfg[1], {
            type = 1,
            key = t.TemplateIdx,
            id = t.TemplateIdx,
            name = EnvSetData:GetPostProcessTemplateName(t.TemplateIdx),
            iconPath = t.iconPath
          })
        end
      end
    end
  end
  return cfg
end

function VisualCodeSelectorResourceData:GetPirtureByTab(info, isWorldSkyCB)
  local Data = copy_table(self.PicDataConfig[info.type])
  local data = GetInst("UIEditorPicSelectorMgr"):GetPirtureByTab(info.ix, isWorldSkyCB)
  local tabs = GetInst("UIEditorPicSelectorMgr").data.curLayerOneTab
  if data then
    local cfg = GetInst("UIEditorPicSelectorMgr"):getSelectorData(info.ix, isWorldSkyCB)
    if cfg then
      Data.subtab = #cfg
      if data.tableList then
        for j = 1, #data.tableList do
          if cfg[j] then
            Data[j] = data.tableList[j]
            Data[j].subName = cfg[j].name
          end
        end
        if tabs[info.ix] == 11 or tabs[info.ix] == 8 then
          table.insert(Data[1], 1, {addflag = true})
        end
      end
    end
  end
  for i = 1, #self.m_ResData[VisualCodeDef.selectorResource.priture] do
    if self.m_ResData[VisualCodeDef.selectorResource.priture][i].next and self.m_ResData[VisualCodeDef.selectorResource.priture][i].next.type == info.type then
      self.m_ResData[VisualCodeDef.selectorResource.priture][i] = Data
      break
    end
  end
  return Data
end

function VisualCodeSelectorResourceData:GetPirtureTabIdInfo()
  return GetInst("UIEditorPicSelectorMgr").data.curLayerOneTab
end

function VisualCodeSelectorResourceData:GetData(type)
  if self.m_ResData[type] then
    return self.m_ResData[type]
  end
  self.m_selectuuid = GetInst("VisualCodeUIHelper"):GetCurUUID() or ""
  if self.m_selectuuid == ModMgr:getMapDefaultModUUID() or not ModMgr:getMapModByUUID(self.m_selectuuid) then
    self.m_selectuuid = ""
  end
  local icount = 0
  local tcount = 0
  local Data = {}
  local addedData = {}
  local pluginAddId = self.pluginAddId
  local pluginAddDef
  if not self.GetDataConfig[type] then
    return Data
  end
  local cfg = self.GetDataConfig[type]
  
  local function parsedata(itype, def)
    if not def then
      return
    end
    if not Data[itype] then
      tcount = tcount + 1
      Data[itype] = {}
      Data[itype].name = cfg.GetTypeName(itype)
      Data[itype].tabicon = cfg.GetTabIconPath(itype)
    end
    icount = icount + 1
    if def.ID == pluginAddId then
      table.insert(Data[itype], {
        id = def.ID,
        name = def.Name,
        isplugn = cfg.isPlugin and cfg.isPlugin(def) or nil,
        addflag = def.addflag,
        FirstClassifyID = def.FirstClassifyID,
        SecondClassifyID = def.SecondClassifyID
      })
    else
      local FirstClassifyIDTemp
      if pluginAddDef and pluginAddDef.FirstClassifyID then
        FirstClassifyIDTemp = pluginAddDef.FirstClassifyID
      end
      if not addedData[def.ID] then
        addedData[def.ID] = true
      else
        return
      end
      table.insert(Data[itype], {
        id = def.ID,
        name = def.Name,
        isplugn = cfg.isPlugin and cfg.isPlugin(def) or nil,
        iconpath = cfg.GetIconPath and cfg.GetIconPath(def) or nil,
        edited = cfg.IsEdited and cfg.IsEdited(def, itype) or nil,
        FirstClassifyID = FirstClassifyIDTemp,
        uuid = cfg.GetUUID and cfg.GetUUID(def) or nil,
        TriggerType = def.TriggerType or nil,
        type = itype,
        CopyID = def.CopyID
      })
    end
  end
  
  if cfg.GetCustomPluginAddDef then
    pluginAddDef = cfg.GetCustomPluginAddDef()
    if self.m_selectuuid == "" and pluginAddDef then
      local addType = cfg.CheckDef(pluginAddDef)
      if addType then
        parsedata(addType, pluginAddDef)
      end
    end
  end
  if cfg.GetDefaultCount then
    local num = cfg.GetDefaultCount()
    for i = 1, num do
      local def = cfg.GetDefaultDef(i)
      self:CorrectModifyPluginData(def)
      local itype = cfg.CheckDef(def)
      if itype then
        parsedata(itype, def)
      end
    end
    if type == VisualCodeDef.selectorResource.motion and not Data[2] then
      Data[2] = Data[3]
      Data[3] = nil
    end
    if cfg.GetCustomCount and cfg.GetCustomDef then
      local num, list = cfg.GetCustomCount()
      for i = 1, num do
        local def
        if list then
          def = list[i]
        else
          def = cfg.GetCustomDef(i)
        end
        self:CorrectModifyPluginData(def)
        local itype = cfg.CheckDef(def)
        if itype then
          parsedata(itype, def)
        end
      end
    end
  end
  Data.icount = icount
  Data.tcount = tcount
  if not self.m_ResData[type] then
    self.m_ResData[type] = Data
  end
  return Data
end

function VisualCodeSelectorResourceData:ResetResDataByType(type)
  if self.m_ResData[type] then
    self.m_ResData[type] = nil
  end
end

function VisualCodeSelectorResourceData:SetModifyPluginData(data)
  self.m_modifyPluginData = data
end

function VisualCodeSelectorResourceData:CorrectModifyPluginData(def)
  if self.m_modifyPluginData and def and self.m_modifyPluginData.id and def.ID and self.m_modifyPluginData.id == def.ID then
    def.CopyID = self.m_modifyPluginData.CopyID
    self.m_modifyPluginData = nil
  end
end
