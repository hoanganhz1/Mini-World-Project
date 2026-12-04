local utils = GameBaseSettingUtils
local ruleId = utils.RuleId
local title = utils.Title1
local class2 = utils.Class2
local uiType = utils.UIType
local class2Type = utils.Class2Type
local detailView = utils.DetailView
navigation_setting[class2.Class2Common] = {
  class2 = class2Type.Class2NoTitle
}
navigation_setting[class2.Class2MapInit] = {
  text = GetS(6128),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2BGMusic] = {
  text = GetS(6198),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2SoundEffect] = {
  text = GetS(301293),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2Item] = {
  text = GetS(301297),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2Sky] = {
  text = GetS(301201),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2Particle] = {
  text = GetS(301223),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2PostProcess] = {
  text = GetS(301232),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2Camera] = {
  text = GetS(6179),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2RoleInitModel] = {
  text = GetS(34191),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2RoleBaseAttrs] = {
  text = GetS(34176),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2PlayerProp] = {
  text = GetS(34214),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2BlockOp] = {
  text = GetS(8650),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2RoleOp] = {
  text = GetS(34121),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2RoleAttackMode] = {
  text = GetS(301085),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2PlayerPhysSet] = {
  text = GetS(300630),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2RoleSpecialSet] = {
  text = GetS(301086),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2GameDesc] = {
  class2 = class2Type.Class2NoTitle
}
navigation_setting[class2.Class2GameStart] = {
  text = GetS(34109),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2GameEnd] = {
  text = GetS(301034),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2RoundSet] = {
  text = GetS(301046),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2Fight] = {
  text = GetS(301307),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2AttackInterval] = {
  text = "\230\148\187\233\128\159\232\174\190\229\174\154",
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2RebornSet] = {
  text = GetS(34126),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2Defeat] = {
  text = GetS(34130),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2ScoreSet] = {
  text = GetS(6164),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2ExpSet] = {
  text = GetS(34138),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2ContaminatedZone] = {
  text = GetS(301052),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2TeamSet] = {
  text = GetS(301055),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2View] = {
  text = GetS(301064),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2SceneUI] = {
  text = GetS(301075),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2Interact] = {
  text = GetS(37202),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2PlayData] = {
  text = GetS(34601),
  tip = GetS(34637),
  class2 = class2Type.Class2ShowHide,
  getChild = function(self)
    local ret = {}
    if not check_apiid_ver_conditions(ns_version.isCloud_map, false) then
      ret = {
        ruleId.GamePlayerSaveData
      }
    else
      ret = {
        ruleId.GamePlayerSaveData,
        ruleId.GameCloudMap
      }
    end
    return ret
  end
}
navigation_setting[class2.Class2MapData] = {
  text = GetS(301087),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2RankSet] = {
  text = GetS(301088),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2RankIcon] = {
  text = GetS(301109),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[class2.Class2RankVarTitle] = {
  text = GetS(301113),
  class2 = class2Type.Class2NoTitle
}
navigation_setting[class2.Class2Direction] = {
  text = GetS(301228),
  class2 = class2Type.Class2ShowHide
}
navigation_setting[title.TitleGlobal] = {
  icon = "ui://ugc_resourcesidebar/Image/icon_playsetting_global",
  iconSelected = "ui://ugc_resourcesidebar/Image/icon_playsetting_global_selected",
  title = GetS(301001)
}
navigation_setting[title.TitleRole] = {
  icon = "ui://ugc_resourcesidebar/Image/icon_playsetting_player",
  iconSelected = "ui://ugc_resourcesidebar/Image/icon_playsetting_player_selected",
  title = GetS(301002)
}
navigation_setting[title.TitlePlay] = {
  icon = "ui://ugc_resourcesidebar/Image/icon_playsetting_rule",
  iconSelected = "ui://ugc_resourcesidebar/Image/icon_playsetting_rule_selected",
  title = GetS(301003)
}
navigation_setting[title.TitleView] = {
  icon = "ui://ugc_resourcesidebar/Image/icon_playsetting_view",
  iconSelected = "ui://ugc_resourcesidebar/Image/icon_playsetting_view_selected",
  title = GetS(301004)
}
navigation_setting[title.TitleData] = {
  icon = "ui://ugc_resourcesidebar/Image/icon_playsetting_data",
  iconSelected = "ui://ugc_resourcesidebar/Image/icon_playsetting_data_selected",
  title = GetS(301005)
}
navigation_setting[title.RankData] = {
  icon = "ui://ugc_resourcesidebar/Image/icon_rank_data",
  iconSelected = "ui://ugc_resourcesidebar/Image/icon_rank_data_selected",
  title = GetS(301088)
}
navigation_setting.total = {
  {
    titleId = title.TitleGlobal,
    child = {
      {
        class2Id = class2.Class2Common,
        child = {
          ruleId.Buttons
        }
      },
      {
        class2Id = class2.Class2MapInit,
        child = {
          ruleId.GameTime,
          ruleId.GameTimePassing,
          ruleId.GameWeather,
          ruleId.GameTemperature,
          ruleId.GameGravity,
          ruleId.GameGravityHurt,
          ruleId.GameMobGen,
          ruleId.GameVehicleHurt,
          ruleId.GameBeHurt,
          ruleId.GameRoleShadow
        }
      },
      {
        class2Id = class2.Class2Sky,
        child = {
          ruleId.GameSkyTemplate
        }
      },
      {
        class2Id = class2.Class2PostProcess,
        child = {
          ruleId.GamePostProcessTemplate
        }
      },
      {
        class2Id = class2.Class2BGMusic,
        child = {
          ruleId.GameBackGroundMusic
        }
      },
      {
        class2Id = class2.Class2SoundEffect,
        child = {
          ruleId.GamePlayerStepSound,
          ruleId.GamePlayerHurtSound,
          ruleId.GameMobSound
        }
      },
      {
        class2Id = class2.Class2Item,
        child = {
          ruleId.GameChangeDurability
        }
      }
    }
  },
  {
    titleId = title.TitleRole,
    child = {
      {
        class2Id = class2.Class2Camera,
        child = {
          ruleId.CameraAngle
        }
      },
      {
        class2Id = class2.Class2RoleInitModel,
        child = {
          ruleId.PlayerOpenAttrModel
        }
      },
      {
        class2Id = class2.Class2RoleBaseAttrs,
        child = {
          ruleId.PlayerAttrMaxHP,
          ruleId.PlayerAttrHunger,
          ruleId.PlayerAttrAttackPhy,
          ruleId.PlayerAttrAttackDef,
          ruleId.PlayerAttrDefPhy,
          ruleId.PlayerAttrDefElem,
          ruleId.PlayerAttrSpeed
        }
      },
      {
        class2Id = class2.Class2PlayerProp,
        child = {
          ruleId.TurnToPlayerShort,
          ruleId.TurnToPlayerBackPack,
          ruleId.TurnToPlayerEquip
        }
      },
      {
        class2Id = class2.Class2BlockOp,
        child = {
          ruleId.PlayerBlockOperate
        }
      },
      {
        class2Id = class2.Class2RoleOp,
        child = {
          ruleId.PlayerBehaviorOperate
        }
      },
      {
        class2Id = class2.Class2RoleAttackMode,
        child = {
          ruleId.PlayerAttackModel
        }
      },
      {
        class2Id = class2.Class2PlayerPhysSet,
        child = {
          ruleId.PlayerCollision,
          ruleId.PlayerPhysType
        }
      },
      {
        class2Id = class2.Class2RoleSpecialSet,
        child = {
          ruleId.PlayerWeaponSkin,
          ruleId.PlayerRoleSpecial
        }
      }
    }
  },
  {
    titleId = title.TitlePlay,
    child = {
      {
        class2Id = class2.Class2GameDesc,
        child = {
          ruleId.Introduction
        }
      },
      {
        class2Id = class2.Class2GameStart,
        child = {
          ruleId.GameRuleStarMode
        }
      },
      {
        class2Id = class2.Class2GameEnd,
        child = {
          ruleId.GameOpenEndTime,
          ruleId.GameOpenEndScore,
          ruleId.GameOpenPlayerLife
        }
      },
      {
        class2Id = class2.Class2TeamSet,
        child = {
          ruleId.GameTeamEnable,
          ruleId.GameTeamAssign,
          [3] = not isAbroadEvn() and ruleId.GamePlayerLimitType or nil
        }
      },
      {
        class2Id = class2.Class2RebornSet,
        child = {
          ruleId.GameReviewMode,
          ruleId.GamePlayerReviewRebirth,
          ruleId.GameReviewInvulnerable,
          ruleId.GameReviewSpawnMode,
          ruleId.GameReviewCostMode,
          ruleId.GameReviewDrops
        }
      },
      {
        class2Id = class2.Class2ScoreSet,
        child = {
          ruleId.GameScoreKillPlayer,
          ruleId.GameScoreKillMob,
          ruleId.GameScoreCollstar,
          ruleId.GameScoreCollHange
        }
      },
      {
        class2Id = class2.Class2ExpSet,
        child = {
          ruleId.GameOpenLevel
        }
      },
      {
        class2Id = class2.Class2ContaminatedZone,
        child = {
          ruleId.GameOpenGpoison
        }
      },
      {
        class2Id = class2.Class2RoundSet,
        child = {
          ruleId.GameResetScoreRound
        }
      },
      {
        class2Id = class2.Class2Fight,
        child = {
          ruleId.GameKnockBack,
          ruleId.GameComboAttack
        }
      }
    }
  },
  {
    titleId = title.TitleView,
    child = {
      {
        class2Id = class2.Class2View,
        child = {
          ruleId.GameMiniMapTeams,
          ruleId.GameDisplayName,
          ruleId.GameShowSight,
          ruleId.GameDisplayScore,
          ruleId.GameKillNotify
        }
      },
      {
        class2Id = class2.Class2SceneUI,
        child = {
          ruleId.GameShowDamage,
          ruleId.GameShowBloodBar
        }
      },
      {
        class2Id = class2.Class2Interact,
        child = {
          ruleId.GameShowMusic,
          ruleId.GameShowChatBubble
        }
      }
    }
  },
  {
    titleId = title.TitleData,
    child = {
      {
        class2Id = class2.Class2MapData,
        child = {
          ruleId.GameSaveMode
        }
      },
      {
        class2Id = class2.Class2PlayData,
        child = {
          ruleId.GamePlayerSaveData,
          ruleId.GameCloudMap
        }
      }
    }
  },
  {
    titleId = title.RankData,
    child = {
      {
        class2Id = class2.Class2RankSet,
        child = {
          ruleId.GameRankShowEnable,
          ruleId.GameRankEnable
        }
      }
    }
  }
}
navigation_setting[detailView.GameDesc] = {
  text = GetS(34112),
  child = {
    {
      class2Id = class2.Class2GameDesc,
      child = {
        ruleId.GameDescShow,
        ruleId.GameDescPic,
        ruleId.GameDescInputText
      }
    }
  }
}
navigation_setting[class2.Class2GameDesc] = {
  class2 = class2Type.Class2NoTitle
}
navigation_setting[detailView.ExpSet] = {
  text = GetS(34199),
  child = {
    {
      class2Id = class2.Class2DetailExpSet,
      child = {
        ruleId.GameExpTotal,
        ruleId.GameExpQuickSet
      }
    },
    {
      class2Id = class2.Class2DetailExpList,
      child = {
        ruleId.GameExpSlider
      },
      getChild = function(self)
        local ret = game_setting[ruleId.GameMaxLevel]:getValue()
        if ret and ret.value then
          local child = {}
          for i = 1, ret.value do
            table.insert(child, ruleId.GameExpSlider)
          end
          return child
        end
      end
    }
  }
}
navigation_setting[class2.Class2DetailExpSet] = {
  class2 = class2Type.Class2NoTitle
}
navigation_setting[class2.Class2DetailExpList] = {
  class2 = class2Type.Class2NoTitle
}
navigation_setting[detailView.TeamSet] = {
  text = GetS(6131),
  child = {
    {
      class2Id = class2.Class2DetailTeamComon,
      child = {
        ruleId.GameTeamName,
        ruleId.GameTeamPlayerNum
      }
    },
    {
      class2Id = class2.Class2DetailTeamSwitch,
      child = {
        ruleId.GameTeamPremit,
        ruleId.GameTeamAttrEnable,
        ruleId.GameTeamShortcut,
        ruleId.GameTeamModel
      }
    }
  }
}
navigation_setting[class2.Class2DetailTeamComon] = {
  class2 = class2Type.Class2NoTitle
}
navigation_setting[class2.Class2DetailTeamSwitch] = {
  class2 = class2Type.Class2NoTitle
}
navigation_setting[detailView.PlayerShort] = {
  text = GetS(34187),
  child = {
    {
      class2Id = class2.Class2PlayerShort,
      child = {
        ruleId.PlayerShort
      }
    }
  }
}
navigation_setting[class2.Class2PlayerShort] = {
  class2 = class2Type.Class2NoTitle
}
navigation_setting[detailView.PlayerBackPack] = {
  text = GetS(34188),
  child = {
    {
      class2Id = class2.Class2PlayerBackPack,
      child = {
        ruleId.PlayerBackPack
      }
    }
  }
}
navigation_setting[class2.Class2PlayerBackPack] = {
  class2 = class2Type.Class2NoTitle
}
navigation_setting[detailView.PlayerEquip] = {
  text = GetS(34217),
  operateix = 1,
  child = {
    {
      class2Id = class2.Class2PlayerEquip,
      child = {
        ruleId.PlayerEquip
      }
    }
  }
}
navigation_setting[class2.Class2PlayerEquip] = {
  class2 = class2Type.Class2NoTitle
}
navigation_setting[detailView.MapRankSet] = {
  text = GetS(301088),
  child = {
    {
      class2Id = class2.Class2DetailTeamComon,
      child = {
        ruleId.GameRankName
      }
    },
    {
      class2Id = class2.Class2DetailTeamComon,
      child = {
        ruleId.GameRankScope
      }
    },
    {
      class2Id = class2.Class2RankIcon,
      child = {
        ruleId.GameRankIcon
      }
    }
  }
}
navigation_setting[detailView.MapRankVarlib] = {
  text = GetS(301088),
  child = {
    {
      class2Id = class2.Class2RankVarTitle,
      child = {
        ruleId.GameRankVaridInfo
      },
      getChild = function(self)
        local child = {}
        local datas = GetInst("VisualCodeSelectorVarlibData"):GetData(2, 3)
        if datas then
          local values = {}
          for i = 1, #datas do
            table.insert(child, ruleId.GameRankVaridInfo)
            table.insert(values, datas[i])
          end
          game_setting[ruleId.GameRankVaridInfo]:initData(values)
        end
        return child
      end
    }
  },
  operateix = 2,
  operate = function(self)
    if not GetInst("VisualCodeSelectorVarlibData"):IsCanNewVar(2, 1) then
      return
    end
    local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns("")
    if SSLibVar then
      local libvarid = SSLibVar:CalcNewLibvarid(SSLibClassVar.SCOPE.LOCAL, SSClassVar.VARTYPE.NUMBER)
      local name = GetS(300179) .. "01"
      for n = 1, 10000 do
        if SSLibVar:CheckLibvarSameName(SSLibClassVar.SCOPE.LOCAL, SSClassVar.VARTYPE.NUMBER, name) then
          name = GetS(300179) .. string.format("%02d", n)
        else
          break
        end
      end
      SSLibVar:NewVar(SSLibClassVar.SCOPE.LOCAL, SSClassVar.VARTYPE.NUMBER, libvarid, name, 0, false)
      SSLibVar:Save()
    end
  end
}
navigation_setting[detailView.SkyBoxAdvanced] = {
  text = GetS(301254),
  operateix = 3,
  child = {
    {
      class2Id = class2.Class2Sky,
      child = {
        ruleId.GameSkyTemplateName,
        ruleId.GameSkyTexShowHide,
        ruleId.GameSunTexShowHide,
        ruleId.GameMoonTexShowHide,
        ruleId.GameSkyTime,
        ruleId.GameSkyShowHide,
        ruleId.GameSunShowHide,
        ruleId.GameMoonShowHide,
        ruleId.GameStarShowHide,
        ruleId.GameCloudShowHide,
        ruleId.GameFogEnable
      }
    }
  },
  operate = function(self)
    EnvSetData:RestoreSkyTemplate()
  end
}
navigation_setting[detailView.PostProcessAdvanced] = {
  text = GetS(301254),
  operateix = 3,
  child = {
    {
      class2Id = class2.Class2PostProcess,
      child = {
        ruleId.GamePostProcessTemplateName,
        ruleId.GameColorGradingShowHide,
        ruleId.GamePostProcesssBloomIntensity,
        ruleId.GamePostProcesssExposureIntensity,
        ruleId.GamePostProcesssGammaIntensity,
        ruleId.GamePostProcesssGodRayIntensity
      }
    }
  },
  operate = function(self)
    EnvSetData:RestorePostProcessTemplate()
  end
}
