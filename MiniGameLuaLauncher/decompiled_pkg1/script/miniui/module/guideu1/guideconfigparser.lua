local GuideConfigParser = Class("GuideConfigParser")
local instance

local function _DebugGuideLog(...)
  DebugGuideLog("GuideConfigParser", ...)
end

function GuideConfigParser:GetInst()
  if instance == nil then
    instance = ClassList.GuideConfigParser.instance()
  end
  return instance
end

function GuideConfigParser:ParseConfig(configlist)
  local stepList = {}
  local lastStepData
  local groupId, groupIdStep = 100, 200
  for idx1, config in ipairs(configlist) do
    local groupName = config.group
    local typeName = config.type
    local configParam = config.param
    local event = config.event
    local guideIdList = self:GetGuideGroupStepList(groupName, typeName)
    if guideIdList and 0 < #guideIdList then
      if groupId <= 0 then
        error("groupId must > 0")
      end
      for idx2, guideId in ipairs(guideIdList) do
        local template = self:GetGuideTemplate(guideId)
        local stepData = deep_copy_table(template)
        assert(stepData.param == nil, "'param' key is for config param usage.")
        assert(stepData.meta == nil, "'meta' key is for template type usage.")
        stepData.event = deep_copy_table(event)
        stepData.meta = {group = groupName, type = typeName}
        stepData.param = deep_copy_table(configParam) or {}
        stepData.stepIndex = config.stepIndex
        if not stepData.stepIndex then
          stepData.stepIndex = idx1
        end
        if string.find(typeName, "bubble") then
          if not config.param then
            config.param.text = config.text
          else
            stepData.param.text = config.param["text_" .. idx2]
          end
        end
        stepData.GroupId = groupId
        lastStepData = stepData
        table.insert(stepList, stepData)
      end
      groupId = groupId + groupIdStep
    else
      _DebugGuideLog(string.format("\229\188\149\229\175\188\233\133\141\231\189\174\231\187\132\230\152\175\231\169\186\231\154\132 group:%s, type:%s", tostring(groupName), tostring(typeName)))
    end
  end
  return stepList
end

function GuideConfigParser:GetGuideTemplate(guideId)
  if guideId then
    if not self.guideStepTemplates then
      self:InitGuideStepTemplates()
    end
    local template = self.guideStepTemplates[guideId]
    return template
  end
end

function GuideConfigParser:GetGuideGroupStepList(groupName, typeName)
  if groupName and typeName then
    if not self.guideGroupStepListConfig then
      self:InitGuideGroupStepListConfig()
    end
    local groupConfig = self.guideGroupStepListConfig[groupName]
    if groupConfig then
      local guideIdList = groupConfig[typeName]
      return guideIdList
    end
  end
end

function GuideConfigParser:GetDefaultGuideConfigList()
  local DEFAULT_CONFIG
  if GetInst("MainV2Config"):isUseMainV2() then
    DEFAULT_CONFIG = {
      {
        event = {
          pagetimes = {page = "homepage", times = 1}
        },
        group = "homepage",
        type = "gotomultiplaylobby",
        param = {
          unlocktab = 1,
          autoappear = {
            "Survival",
            "Shop",
            "Friend",
            "MultiPlayer",
            "MoreGame",
            "Welfare",
            "ActivityBar",
            "DressUp",
            "MapCardTab"
          },
          componentStyleDict = {
            Skip = {status = 2},
            Bubble = {style = 2}
          },
          textId = 55411
        }
      }
    }
  else
    DEFAULT_CONFIG = {
      {
        group = "lobby",
        type = "multiplaylobby",
        param = {
          componentStyleDict = {
            Bubble = {status = 2}
          }
        }
      },
      {
        group = "multiplaylobby",
        type = "quickjoin"
      }
    }
  end
  return DEFAULT_CONFIG
end

function GuideConfigParser:InitGuideStepTemplates()
  _DebugGuideLog("[InitGuideStepTemplates]\229\136\157\229\167\139\229\140\150\230\168\161\230\157\191\233\133\141\231\189\174")
  local GuideStepView_CreateRole = ClassList.GuideStepView_CreateRole
  local GuideStepView_Single = ClassList.GuideStepView_Single
  local GuideStepView_Lobby = ClassList.GuideStepView_Lobby
  local GuideStepView_MultiLobby = ClassList.GuideStepView_MultiLobby
  local temp = {
    {
      GuideId = EGuideId.CreateRole_Talk_All,
      SceneId = EGuideScene.CreateRole,
      ResType = GuideCreateRole_TemplateStyle.Style_CreateRoleQA,
      IsPrimaryStep = 1,
      FinishConditions = {
        SceneId = EGuideScene.CreateRole
      }
    },
    {
      GuideId = EGuideId.CreateRole_Dialog,
      SceneId = EGuideScene.CreateRole,
      ResType = GuideCommonTemplateStyle.Style_Dialog,
      IsPrimaryStep = 1,
      FinishConditions = {
        SceneId = EGuideScene.CreateRole
      },
      FinishOnView = 1
    },
    {
      GuideId = EGuideId.Lobby_Focus_Archive,
      SceneId = EGuideScene.Lobby,
      ResType = GuideCommonTemplateStyle.Style_Mask_Focus,
      IsPrimaryStep = 1,
      FinishConditions = {
        SceneId = EGuideScene.Lobby
      },
      ComponentEventDict = {
        ClickArea = GuideStateEvent.OpenArchive_Func
      },
      ComponentStyleDict = {
        Bubble = {Style = 5},
        ClickArea = {IsForce = 1}
      }
    },
    {
      GuideId = EGuideId.Lobby_Focus_Multi,
      SceneId = EGuideScene.Lobby,
      ResType = GuideCommonTemplateStyle.Style_Mask_Focus,
      IsPrimaryStep = 1,
      FinishConditions = {
        SceneId = EGuideScene.Lobby
      },
      ComponentStyleDict = {
        Bubble = {Style = 5},
        ClickArea = {IsForce = 1}
      },
      ComponentEventDict = {
        ClickArea = GuideStateEvent.OpenMulti_Func
      }
    },
    {
      GuideId = EGuideId.Lobby_Deeplink,
      SceneId = EGuideScene.Lobby,
      ResType = GuideCommonTemplateStyle.Style_Deeplink,
      IsPrimaryStep = 1,
      FinishConditions = {
        SceneId = EGuideScene.Lobby
      }
    },
    {
      GuideId = EGuideId.Lobby_Bubble_Archive,
      SceneId = EGuideScene.Lobby,
      ResType = GuideCommonTemplateStyle.Style_Mask_Focus,
      IsPrimaryStep = 1,
      FinishConditions = {
        SceneId = EGuideScene.Lobby
      },
      ComponentStyleDict = {
        Bubble = {Style = 4},
        Finger = {Status = 2}
      }
    },
    {
      GuideId = EGuideId.Lobby_Bubble_Multi,
      SceneId = EGuideScene.Lobby,
      ResType = GuideCommonTemplateStyle.Style_Bubble,
      IsPrimaryStep = 1,
      FinishConditions = {
        SceneId = EGuideScene.Lobby
      },
      ComponentStyleDict = {
        Bubble = {Style = 5, IsFadeout = 1},
        Mask = {Style = 2, IsClickPass = 0},
        Skip = {Status = 2}
      }
    },
    {
      GuideId = EGuideId.Lobby_Dialog_V2,
      SceneId = EGuideScene.Lobby,
      ResType = GuideCommonTemplateStyle.Style_Dialog,
      IsPrimaryStep = 1,
      FinishConditions = {
        SceneId = EGuideScene.Lobby
      },
      OnEnterEvent = GuideStateEvent.LockLobby_Func,
      OnExitEvent = GuideStateEvent.UnFocusLobby_Func
    },
    {
      GuideId = EGuideId.Lobby_Unlock_Archive_V2,
      SceneId = EGuideScene.Lobby,
      ResType = GuideCommonTemplateStyle.Style_Unlock,
      FinishOnView = 0,
      IsPrimaryStep = 0,
      FinishConditions = {
        SceneId = EGuideScene.Lobby
      },
      ComponentStyleDict = {
        Unlock = {Style = 1}
      }
    },
    {
      GuideId = EGuideId.Lobby_Focus_Archive_V2,
      SceneId = EGuideScene.Lobby,
      ResType = GuideCommonTemplateStyle.Style_Focus,
      IsPrimaryStep = 1,
      FinishConditions = {
        SceneId = EGuideScene.Lobby
      },
      ComponentStyleDict = {
        ClickArea = {IsClickPass = 1},
        Mask = {IsClickPass = 1}
      },
      OnEnterEvent = GuideStateEvent.FocusLobby_Func,
      OnExitEvent = GuideStateEvent.UnFocusLobby_Func
    },
    {
      GuideId = EGuideId.Lobby_Unlock_Multi_V2,
      SceneId = EGuideScene.Lobby,
      ResType = GuideCommonTemplateStyle.Style_Unlock,
      FinishOnView = 0,
      IsPrimaryStep = 0,
      ComponentStyleDict = {
        Unlock = {Style = 1}
      }
    },
    {
      GuideId = EGuideId.Lobby_Focus_Multi_V2,
      SceneId = EGuideScene.Lobby,
      ResType = GuideCommonTemplateStyle.Style_Focus,
      IsPrimaryStep = 1,
      FinishConditions = {
        SceneId = EGuideScene.Lobby
      },
      ComponentStyleDict = {
        ClickArea = {IsClickPass = 1},
        Mask = {IsClickPass = 1}
      },
      OnEnterEvent = GuideStateEvent.FocusLobby_Func,
      OnExitEvent = GuideStateEvent.UnFocusLobby_Func
    },
    {
      GuideId = EGuideId.Lobby_Unlock_Moregame_V2,
      SceneId = EGuideScene.Lobby,
      ResType = GuideCommonTemplateStyle.Style_Unlock,
      FinishOnView = 1,
      IsPrimaryStep = 0,
      FinishConditions = {
        SceneId = EGuideScene.Lobby
      },
      ComponentStyleDict = {
        Unlock = {Style = 1}
      }
    },
    {
      GuideId = EGuideId.Lobby_Focus_Moregame_V2,
      SceneId = EGuideScene.Lobby,
      ResType = GuideCommonTemplateStyle.Style_Focus,
      IsPrimaryStep = 1,
      FinishConditions = {
        SceneId = EGuideScene.Lobby
      },
      ComponentStyleDict = {
        ClickArea = {IsClickPass = 1},
        Mask = {IsClickPass = 1}
      },
      OnEnterEvent = GuideStateEvent.FocusLobby_Func,
      OnExitEvent = GuideStateEvent.UnFocusLobby_Func
    },
    {
      GuideId = EGuideId.Multi_Focus_MapCard,
      SceneId = EGuideScene.MultiLobby,
      ResType = GuideCommonTemplateStyle.Style_Mask_Focus,
      FinishConditions = {
        SceneId = EGuideScene.MultiLobby,
        GuideId = EGuideId.Multi_Focus_MapCard
      },
      SkipCondition = {
        ActionId = EGuideAction.LeaveMultiLobbyWithoutEnterGame
      },
      frameLevel = 2000,
      FinishOnView = 1,
      IsPrimaryStep = 1,
      ComponentStyleDict = {
        Mask = {Status = 2},
        ClickArea = {IsForce = 1}
      },
      ComponentEventDict = {
        ClickArea = GuideStateEvent.QuickJoinMapCard_Func
      }
    },
    {
      GuideId = EGuideId.Multi_Popup_All,
      SceneId = EGuideScene.MultiLobby,
      ResType = GuideMultiLobbyTemplateStyle.JOIN_WORLD_POPUP,
      FinishConditions = {
        SceneId = EGuideScene.MultiLobby
      },
      frameLevel = 6100,
      FinishOnView = 1,
      IsPrimaryStep = 1
    },
    {
      GuideId = EGuideId.Multi_Focus_QuickJoin,
      SceneId = EGuideScene.MultiLobby,
      ResType = GuideCommonTemplateStyle.Style_ClickMask_Focus,
      FinishConditions = {
        SceneId = EGuideScene.MultiLobby,
        Entrance = EEntrance.Multi_to_MultiGame
      },
      SkipCondition = {
        ActionId = EGuideAction.LeaveMultiLobbyWithoutEnterGame
      },
      frameLevel = 2000,
      FinishOnView = 1,
      IsPrimaryStep = 1,
      ComponentStyleDict = {
        Mask = {IsClickPass = 2, Style = 2}
      },
      ComponentEventDict = {
        ClickArea = GuideStateEvent.QuickJoinRoom_Func
      }
    },
    {
      GuideId = EGuideId.Multi_ForceFocus_QuickJoin,
      SceneId = EGuideScene.MultiLobby,
      ResType = GuideCommonTemplateStyle.Style_Mask_Focus,
      FinishConditions = {
        SceneId = EGuideScene.MultiLobby,
        Entrance = EEntrance.Multi_to_MultiGame
      },
      SkipCondition = {
        ActionId = EGuideAction.LeaveMultiLobbyWithoutEnterGame
      },
      frameLevel = 2000,
      FinishOnView = 1,
      IsPrimaryStep = 1,
      ComponentStyleDict = {
        Mask = {Status = 2},
        ClickArea = {IsForce = 1}
      },
      ComponentEventDict = {
        ClickArea = GuideStateEvent.QuickJoinRoom_Func
      }
    },
    {
      GuideId = EGuideId.Multi_Dialog_V2,
      SceneId = EGuideScene.MultiLobby,
      ResType = GuideCommonTemplateStyle.Style_Dialog,
      FinishOnView = 0,
      IsPrimaryStep = 1
    },
    {
      GuideId = EGuideId.Multi_Focus_MapCard_V2,
      SceneId = EGuideScene.MultiLobby,
      ResType = GuideCommonTemplateStyle.Style_Mask_Focus,
      FinishOnView = 0,
      IsPrimaryStep = 1,
      OnEnterEvent = GuideStateEvent.LockMultiScrollView,
      OnExitEvent = GuideStateEvent.UnLockMultiScrollView,
      ComponentStyleDict = {
        ClickArea = {IsClickPass = 1}
      }
    },
    {
      GuideId = EGuideId.Multi_Focus_SmallGame_V2,
      SceneId = EGuideScene.MultiLobby,
      ResType = GuideCommonTemplateStyle.Style_Mask_Focus,
      FinishOnView = 0,
      IsPrimaryStep = 1,
      OnEnterEvent = GuideStateEvent.LockMultiScrollView,
      OnExitEvent = GuideStateEvent.UnLockMultiScrollView,
      ComponentStyleDict = {
        ClickArea = {IsClickPass = 1}
      }
    },
    {
      GuideId = EGuideId.Multi_Unlock_Recent_V2,
      SceneId = EGuideScene.MultiLobby,
      ResType = GuideCommonTemplateStyle.Style_Unlock,
      FinishOnView = 0,
      IsPrimaryStep = 1,
      OnExitEvent = GuideStateEvent.EnableMultiRecentTab_Func
    },
    {
      GuideId = EGuideId.Multi_Focus_Recent_V2,
      SceneId = EGuideScene.MultiLobby,
      ResType = GuideCommonTemplateStyle.Style_Mask_Focus,
      FinishOnView = 0,
      IsPrimaryStep = 1
    },
    {
      GuideId = EGuideId.Multi_Focus_CreateRoom_V2,
      SceneId = EGuideScene.MultiLobby,
      ResType = GuideCommonTemplateStyle.Style_Mask_Focus,
      FinishOnView = 0,
      IsPrimaryStep = 1,
      ComponentStyleDict = {
        ClickArea = {IsClickPass = 2}
      },
      ComponentEventDict = {
        ClickArea = GuideStateEvent.CreateMultiRoom_Func
      }
    },
    {
      GuideId = EGuideId.Archive_Focus_CreateMap,
      SceneId = EGuideScene.Single,
      ResType = GuideCommonTemplateStyle.Style_Mask_Focus,
      FinishOnView = 1,
      IsPrimaryStep = 1,
      ComponentEventDict = {
        ClickArea = GuideStateEvent.OpenCreateWorld_Func
      },
      ComponentStyleDict = {
        Mask = {Status = 2},
        ClickArea = {IsForce = 1}
      }
    },
    {
      GuideId = EGuideId.Archive_Popup_All,
      SceneId = EGuideScene.Single,
      ResType = GuideSingleTemplateStyle.CREATE_WORLD_POPUP,
      FinishOnView = 1,
      IsPrimaryStep = 1,
      SkipGroups = {
        {
          group = "archive",
          type = "archivebubble"
        }
      }
    },
    {
      GuideId = EGuideId.Archive_Bubble_MyMap,
      SceneId = EGuideScene.Single,
      ResType = GuideSingleTemplateStyle.ARCHIVE_TIP,
      FinishOnView = 1,
      IsPrimaryStep = 1,
      NextId = EGuideId.Archive_Bubble_CreateMap,
      ComponentStyleDict = {
        Bubble = {Style = 4, IsFadeout = 1}
      }
    },
    {
      GuideId = EGuideId.Archive_Bubble_CreateMap,
      SceneId = EGuideScene.Single,
      ResType = GuideSingleTemplateStyle.ARCHIVE_TIP,
      FinishOnView = 1,
      IsPrimaryStep = 0,
      NextId = EGuideId.Archive_Bubble_Close,
      ComponentStyleDict = {
        Bubble = {Style = 4, IsFadeout = 1}
      }
    },
    {
      GuideId = EGuideId.Archive_Bubble_Close,
      SceneId = EGuideScene.Single,
      ResType = GuideSingleTemplateStyle.ARCHIVE_TIP,
      FinishOnView = 1,
      IsPrimaryStep = 0,
      ComponentStyleDict = {
        Bubble = {Style = 4, IsFadeout = 1}
      }
    },
    {
      GuideId = EGuideId.Archive_Dialog_V2,
      SceneId = EGuideScene.Single,
      ResType = GuideCommonTemplateStyle.Style_Dialog,
      IsPrimaryStep = 1
    },
    {
      GuideId = EGuideId.Archive_Focus_CreateMap_V2,
      SceneId = EGuideScene.Single,
      ResType = GuideCommonTemplateStyle.Style_Mask_Focus,
      IsPrimaryStep = 1,
      ComponentStyleDict = {
        ClickArea = {IsClickPass = 1}
      }
    },
    {
      GuideId = EGuideId.Archive_Focus_CreateType_V2,
      SceneId = EGuideScene.SingleCreateWorld,
      ResType = GuideCommonTemplateStyle.Style_Mask_Focus,
      IsPrimaryStep = 1,
      ComponentEventDict = {
        ClickArea = GuideStateEvent.OpenCreateWorld_Func
      },
      OnExitEvent = GuideStateEvent.CheckGuide_Func
    },
    {
      GuideId = EGuideId.Archive_Focus_StartGame_V2,
      SceneId = EGuideScene.SingleCreateWorld,
      ResType = GuideCommonTemplateStyle.Style_Mask_Focus,
      IsPrimaryStep = 1,
      ComponentEventDict = {
        ClickArea = GuideStateEvent.StartSingleGame_Func
      }
    },
    {
      GuideId = EGuideId.Archive_Unlock_MyMap_V2,
      SceneId = EGuideScene.Single,
      ResType = GuideCommonTemplateStyle.Style_Unlock,
      FinishOnView = 1,
      IsPrimaryStep = 1
    },
    {
      GuideId = EGuideId.Archive_Focus_MyMap_Exit_V2,
      SceneId = EGuideScene.Single,
      ResType = GuideCommonTemplateStyle.Style_Mask_Bubble,
      IsPrimaryStep = 1,
      ComponentStyleDict = {
        ClickArea = {isclickpass = 2}
      }
    },
    {
      GuideId = EGuideId.Archive_Focus_CreateMap_Exit_V2,
      SceneId = EGuideScene.Single,
      ResType = GuideCommonTemplateStyle.Style_Mask_Bubble,
      IsPrimaryStep = 1,
      ComponentEventDict = {
        ClickArea = GuideStateEvent.OpenCreateWorld_Func
      },
      ComponentStyleDict = {
        ClickArea = {isclickpass = 2}
      }
    },
    {
      GuideId = EGuideId.Archive_Focus_DownloadMap_V2,
      SceneId = EGuideScene.Single,
      ResType = GuideCommonTemplateStyle.Style_Mask_Bubble,
      IsPrimaryStep = 1
    },
    {
      GuideId = EGuideId.MoreGame_Dialog_V2,
      SceneId = EGuideScene.MoreGame,
      ResType = GuideCommonTemplateStyle.Style_Dialog,
      IsPrimaryStep = 1
    },
    {
      GuideId = EGuideId.MoreGame_Tips_V2,
      SceneId = EGuideScene.MoreGame,
      ResType = GuideCommonTemplateStyle.Style_Tips,
      IsPrimaryStep = 1
    }
  }
  local allSteps = {}
  for idx, template in ipairs(temp) do
    assert(template.GuideId)
    assert(allSteps[template.GuideId] == nil)
    allSteps[template.GuideId] = template
  end
  self.guideStepTemplates = allSteps
end

function GuideConfigParser:InitGuideGroupStepListConfig()
  local groupConfig = {
    createrole = {
      talk = {
        EGuideId.CreateRole_Talk_All
      },
      introduce1 = {
        EGuideId.CreateRole_Dialog
      }
    },
    lobby = {
      multiplaylobby = {
        EGuideId.Lobby_Focus_Multi
      },
      archive = {
        EGuideId.Lobby_Focus_Archive
      },
      mappopup = {
        EGuideId.Lobby_Deeplink
      },
      lobbybubble = {
        EGuideId.Lobby_Bubble_Archive
      },
      lobbybubble2multi = {
        EGuideId.Lobby_Bubble_Multi
      }
    },
    multiplaylobby = {
      mapcard = {
        EGuideId.Multi_Focus_MapCard
      },
      typepopup = {
        EGuideId.Multi_Popup_All
      },
      quickjoin = {
        EGuideId.Multi_Focus_QuickJoin
      },
      quickjoinforce = {
        EGuideId.Multi_ForceFocus_QuickJoin
      },
      introduce4 = {
        EGuideId.Multi_Dialog_V2
      },
      mapcardguide1 = {
        EGuideId.Multi_Focus_MapCard_V2
      },
      mapcardguide2 = {
        EGuideId.Multi_Focus_SmallGame_V2
      },
      unlockrecent = {
        EGuideId.Multi_Unlock_Recent_V2
      },
      recentguide = {
        EGuideId.Multi_Focus_Recent_V2
      },
      createroomguide = {
        EGuideId.Multi_Focus_CreateRoom_V2
      }
    },
    archive = {
      createworld = {
        EGuideId.Archive_Focus_CreateMap
      },
      createpopup = {
        EGuideId.Archive_Popup_All
      },
      archivebubble = {
        EGuideId.Archive_Bubble_MyMap,
        EGuideId.Archive_Bubble_CreateMap,
        EGuideId.Archive_Bubble_Close
      }
    },
    myworld = {
      introduce3 = {
        EGuideId.Archive_Dialog_V2
      },
      createworldguide = {
        EGuideId.Archive_Focus_CreateMap_V2
      },
      exitmapeffect = {
        EGuideId.Archive_Unlock_MyMap_V2
      },
      exitmapbubble1 = {
        EGuideId.Archive_Focus_MyMap_Exit_V2
      },
      exitmapbubble2 = {
        EGuideId.Archive_Focus_CreateMap_Exit_V2
      },
      downloadguide = {
        EGuideId.Archive_Focus_DownloadMap_V2
      }
    },
    createworld = {
      survivalguide = {
        EGuideId.Archive_Focus_CreateType_V2
      },
      startgameguide = {
        EGuideId.Archive_Focus_StartGame_V2
      }
    },
    homepage = {
      introduce2 = {
        EGuideId.Lobby_Dialog_V2
      },
      unlockmyworld = {
        EGuideId.Lobby_Unlock_Archive_V2
      },
      unlockmultiplay = {
        EGuideId.Lobby_Unlock_Multi_V2
      },
      unlockmoreworlds = {
        EGuideId.Lobby_Unlock_Moregame_V2
      },
      gotomultiplaylobby = {
        EGuideId.Lobby_Focus_Multi_V2
      },
      gotomyworld = {
        EGuideId.Lobby_Focus_Archive_V2
      },
      gotomoreworlds = {
        EGuideId.Lobby_Focus_Moregame_V2
      }
    },
    moreworlds = {
      introduce5 = {
        EGuideId.MoreGame_Dialog_V2
      },
      downloadtips = {
        EGuideId.MoreGame_Tips_V2
      }
    }
  }
  for groupName, config in pairs(groupConfig) do
    for typeName, guideIdList in pairs(config) do
      for _, guideId in ipairs(guideIdList) do
        if not self:GetGuideTemplate(guideId) then
          error("guidId template is nil: " .. tostring(guideId))
        end
      end
    end
  end
  self.guideGroupStepListConfig = groupConfig
end

function GuideConfigParser:GetGuideTemplateDesc(stepData)
  local template = self:GetGuideTemplate(stepData.GuideId)
  local templateDesc = GuideConfigTemplate[template.ResType]
  _DebugGuideLog("\230\168\161\230\157\191\233\133\141\231\189\174\230\150\135\228\187\182 GuideId=", stepData.GuideId, ",ResType=", template.ResType)
  if not templateDesc then
    if stepData.SceneId == EGuideScene.CreateRole then
      templateDesc = GuideCreateRoleTemplate[template.ResType]
      _DebugGuideLog("\230\168\161\230\157\191\233\133\141\231\189\174\230\150\135\228\187\182-\228\187\142\229\136\155\232\167\146\232\175\187\229\143\150")
    elseif stepData.SceneId == EGuideScene.Lobby then
      templateDesc = GuideLobbyTemplateStyle[template.ResType]
      _DebugGuideLog("\230\168\161\230\157\191\233\133\141\231\189\174\230\150\135\228\187\182-\228\187\142\233\166\150\233\161\181\232\175\187\229\143\150")
    elseif stepData.SceneId == EGuideScene.Single then
      templateDesc = GuideSingleTemplate[template.ResType]
      _DebugGuideLog("\230\168\161\230\157\191\233\133\141\231\189\174\230\150\135\228\187\182-\228\187\142\229\173\152\230\161\163\228\184\173\229\191\131\232\175\187\229\143\150")
    elseif stepData.SceneId == EGuideScene.MultiLobby then
      templateDesc = GuideMultiLobbyTemplate[template.ResType]
      _DebugGuideLog("\230\168\161\230\157\191\233\133\141\231\189\174\230\150\135\228\187\182-\228\187\142\232\129\148\230\156\186\229\164\167\229\142\133")
    end
  else
    _DebugGuideLog("\230\168\161\230\157\191\233\133\141\231\189\174\230\150\135\228\187\182-\228\187\142\229\133\172\229\133\177\232\175\187\229\143\150")
  end
  return templateDesc
end

return GuideConfigParser
