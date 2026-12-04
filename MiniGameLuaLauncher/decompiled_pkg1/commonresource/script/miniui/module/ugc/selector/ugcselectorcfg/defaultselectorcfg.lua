local DefaultSelectorCfg = {}
local scenceType = UGCSelectorDef.ScenceType.Component
DefaultSelectorCfg.SelectorCfg = {
  BROADCAST = {
    {
      sourceType = UGCSelectorDef.selectorSourceType.UseLibrary,
      resource = UGCSelectorDef.selectorResource.broadcast,
      scenceType = scenceType
    }
  },
  MODEL = {
    {
      sourceType = UGCSelectorDef.selectorSourceType.UseLibrary,
      resource = UGCSelectorDef.selectorResource.model,
      scenceType = scenceType
    }
  },
  MATERIAL = {
    {
      sourceType = UGCSelectorDef.selectorSourceType.UseLibrary,
      resource = UGCSelectorDef.selectorResource.material,
      scenceType = scenceType
    }
  }
}
DefaultSelectorCfg.NewEditType = {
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
DefaultSelectorCfg.GetDataConfig = {
  [UGCSelectorDef.selectorResource.block] = {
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
  [UGCSelectorDef.selectorResource.creature] = {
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
  [UGCSelectorDef.selectorResource.item] = {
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
  [UGCSelectorDef.selectorResource.Projectile] = {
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
  [UGCSelectorDef.selectorResource.equip] = {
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
  [UGCSelectorDef.selectorResource.effect] = {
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
  [UGCSelectorDef.selectorResource.music] = {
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
      return #list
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
  [UGCSelectorDef.selectorResource.motion] = {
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
  [UGCSelectorDef.selectorResource.buff] = {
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
  [UGCSelectorDef.selectorResource.uishoweffect] = {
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
  [UGCSelectorDef.selectorResource.uihideeffect] = {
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
  [UGCSelectorDef.selectorResource.uianimeffect] = {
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
  [UGCSelectorDef.selectorResource.uitexteffect] = {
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
  [UGCSelectorDef.selectorResource.customui] = {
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
  [UGCSelectorDef.selectorResource.lineanim] = {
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
  [UGCSelectorDef.selectorResource.devskin] = {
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
  },
  [UGCSelectorDef.selectorResource.material] = {
    GetDefaultCount = function()
      local csvConfig = GetInst("CsvConfig")
      local lineSize = csvConfig:GetLineNum("ResMaterial")
      return lineSize
    end,
    GetDefaultDef = function(ix)
      local csvConfig = GetInst("CsvConfig")
      local def = csvConfig:GetOneLineValues("ResMaterial", ix)
      def.ID = "mat_" .. def.ID
      return def
    end,
    CheckDef = function(def)
      if def then
        return def.MaterialType
      end
    end,
    GetTypeName = function(type)
      local names = {
        GetS(100016),
        GetS(300398),
        GetS(100012),
        GetS(100014)
      }
      return names[type]
    end,
    GetTabIconPath = function(type)
      return {
        "ui://ugc_visualcode/icon_mat_selector_" .. type .. "1",
        "ui://ugc_visualcode/icon_mat_selector_" .. type .. "2"
      }
    end
  }
}
DefaultSelectorCfg.ModelDataConfig = {
  tcount = 6,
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
  },
  [6] = {
    name = GetS(6327),
    tabicon = {
      "ui://ugc_visualcode/icon_mat_11",
      "ui://ugc_visualcode/icon_mat_12_selector"
    },
    subtab = 1,
    [1] = {
      subName = GetS(3820)
    }
  }
}
DefaultSelectorCfg.MaterialDataConfig = {
  tcount = 1,
  [1] = {
    name = GetS(4777),
    tabicon = {
      "ui://ugc_visualcode/icon_mat_selector",
      "ui://ugc_visualcode/icon_mat_selector"
    },
    subtab = 1,
    [1] = {
      subName = GetS(3820)
    }
  }
}
DefaultSelectorCfg.PicDataConfig = {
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
  [11] = {
    name = GetS(16100),
    tabicon = {
      "ui://ugc_visualcode/icon_custom_1",
      "ui://ugc_visualcode/icon_custom_2"
    }
  }
}
DefaultSelectorCfg.EntityModelConfig = {
  tcount = 1,
  [1] = {
    name = GetS(300444),
    tabicon = {
      "ui://ugc_visualcode/icon_mat_11",
      "ui://ugc_visualcode/icon_mat_12_selector"
    },
    subtab = 1,
    [1] = {
      subName = GetS(3820)
    }
  }
}
_G.DefaultSelectorCfg = DefaultSelectorCfg
