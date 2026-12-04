GuideCfg = {}
GuideCfg.taskCfgs = {}
GuideCfg.taskContent = {}
GuideCfg.TestGameTask = false
GuideCfg.GameEvent = {
  BlockAdd = "Block.Add",
  BlockRemove = "Block.Remove"
}
GuideCfg.Event = {
  BlockAdd = "Block.Add",
  BlockRemove = "Block.Remove",
  ResetScreenSize = "ResetScreenSize",
  ToggleGameMode = "ToggleGameMode",
  OnUpdate = "OnUpdate",
  TipsEnd = "TipsEnd",
  GoToPoint = "GoToPoint",
  BlockComplete = "BlockComplete",
  StartGuide = "StartGuide",
  OpenBackpack = "OpenBackpack",
  ChooseTemplate = "ChooseTemplate",
  OpenMapSet = "OpenMapSet",
  BasicSettingTabClick = "BasicSettingTabClick",
  BasicSettingTab2Click = "BasicSettingTab2Click",
  BasicSettingSwitchClick = "BasicSettingSwitchClick",
  ToggleGameModeSet = "ToggleGameModeSet"
}
GuideCfg.createMapGuideName = "createMap"
GuideCfg.beginMapGuideName = "beginMapGuide"
GuideCfg.Step = {Begin = 0, Finish = -1}
GuideCfg.DialogType = {A = 1, B = 2}
GuideCfg.taskCfgs.createMap = {
  "beginChoose",
  "chooseTemplate"
}
GuideCfg.taskCfgs.beginMapGuide = {}
GuideCfg.taskContent.demo = {
  tips = {
    anim = {id = 4, actionId = 100100},
    pos = {x = 100, y = 50},
    scale = 1,
    text = {
      "\230\150\135\230\156\1721111111",
      "\230\150\135\230\156\172222222"
    },
    dialogType = GuideCfg.DialogType.A,
    btnLeftText = "\229\183\166\232\190\185\230\140\137\233\146\174",
    btnRightText = "\229\143\179\232\190\185\230\140\137\233\146\174",
    BtnLeftFn = function()
      print("---------------------zzzz")
    end,
    BtnRightFn = function()
      print("---------------------yyyy")
    end
  },
  listenEventList = {
    GuideCfg.Event.StartGuide
  },
  mask = {
    isOldUi = true,
    module = "CreationCenterMain",
    widget = "m2_worksStartBtn",
    revise = {
      w = 0,
      h = 0,
      x = 0,
      y = 0
    },
    isCircle = true
  },
  OnStart = function(self)
    print("beginChoose---OnStart----")
  end,
  OnUpdate = function(self, dt)
    return true
  end,
  OnTrigger = function(self, eventType, ...)
    print("beginChoose---OnTrigger----", eventType, ...)
    if eventType == GuideCfg.Event.StartGuide then
      return true
    end
  end,
  OnFinish = function(self)
    print("beginChoose---OnFinish----")
  end
}
GuideCfg.taskContent.beginChoose = {
  tips = {
    anim = {id = 4, actionId = 100100},
    pos = {x = 100, y = 50},
    scale = 1,
    text = {
      "\230\150\135\230\156\1721111111",
      "\230\150\135\230\156\172222222"
    },
    dialogType = GuideCfg.DialogType.A
  },
  listenEventList = {
    GuideCfg.Event.StartGuide
  },
  mask = {
    module = "CreationCenterMain",
    widget = "m2_worksStartBtn"
  },
  OnStart = function(self)
    print("beginChoose---OnStart----")
  end,
  OnTrigger = function(self, eventType, ...)
    print("beginChoose---OnTrigger----", eventType, ...)
    if eventType == GuideCfg.Event.StartGuide then
      return true
    end
  end,
  OnFinish = function(self)
    print("beginChoose---OnFinish----")
  end
}
GuideCfg.taskContent.chooseTemplate = {
  listenEventList = {
    GuideCfg.Event.ChooseTemplate
  },
  mask = {
    module = "GameTemplatePanel",
    widget = "templateList",
    listIndex = 1,
    itemName = "background"
  },
  OnStart = function(self)
  end,
  OnTrigger = function(self, eventType, clickIndex)
    if clickIndex == 1 then
      return true
    end
  end,
  OnFinish = function(self)
    GetInst("GuideMgr"):SetNewMapNeedGuide()
  end
}
GuideCfg.taskContent.begin = {
  tips = {
    text = {
      "\230\172\162\232\191\142\230\157\165\229\136\176\232\191\183\228\189\160\228\184\150\231\149\140\239\188\140\230\136\145\230\152\175\232\191\183\228\189\160\233\152\159\233\149\191\239\188\140\232\191\153\230\172\161\230\136\145\228\187\172\231\142\169\231\130\185\228\184\141\228\184\128\230\160\183\231\154\132\239\188\129\233\152\159\233\149\191\230\157\165\229\184\166\228\189\160\231\156\139\228\184\128\228\184\139\229\188\128\229\143\145\232\128\133\230\152\175\229\166\130\228\189\149\228\189\156\229\155\190\231\154\132\239\188\129",
      "\229\133\182\229\174\158\228\189\156\229\155\190\229\185\182\228\184\141\233\154\190\239\188\140\232\183\159\231\157\128\233\152\159\233\149\191\229\129\154\239\188\140\228\189\160\229\190\136\229\191\171\229\176\177\229\143\175\228\187\165\230\136\144\228\184\186\228\184\128\229\144\141\229\144\136\230\160\188\231\154\132\229\156\176\229\155\190\228\189\156\232\128\133\228\186\134\239\188\129",
      "\228\184\141\232\191\135\232\191\153\228\184\170\232\191\135\231\168\139\233\156\128\232\166\129\229\135\160\229\136\134\233\146\159\239\188\140\231\155\184\228\191\161\228\189\160\231\154\132\232\129\170\230\152\142\230\137\141\230\153\186\229\190\136\229\174\185\230\152\147\229\176\177\229\143\175\228\187\165\230\136\144\229\138\159\228\186\134\239\188\129",
      "\231\142\176\229\156\168\230\136\145\228\187\172\229\136\154\229\136\154\230\157\165\229\136\176\229\156\176\229\155\190\228\184\173\239\188\140\230\136\145\228\187\172\229\186\148\232\175\165\233\166\150\229\133\136\232\174\190\231\189\174\228\184\128\228\184\170#cFF723A\230\156\128\229\136\157\231\154\132\233\155\134\229\144\136\231\130\185#n ,\229\143\175\228\187\165\232\174\169\230\137\128\230\156\137\232\191\155\229\133\165\232\191\153\229\188\160\229\156\176\229\155\190\231\154\132\231\142\169\229\174\182\233\131\189\229\156\168\229\155\186\229\174\154\231\154\132\229\156\176\231\130\185\229\135\186\231\142\176\239\188\129",
      "\233\130\163\228\185\136\230\136\145\228\187\172\229\188\128\229\167\139\229\144\167\239\188\129"
    }
  },
  mask = {},
  listenEventList = {
    GuideCfg.Event.TipsEnd
  }
}
GuideCfg.taskContent.changeModeRun = {
  tips = {
    text = {
      "\230\138\138\229\156\176\229\155\190\232\189\172\228\184\186 #cFF723A\231\142\169\230\179\149\230\168\161\229\188\143#n,\231\187\167\231\187\173\230\184\184\231\142\169\229\144\167\227\128\130"
    }
  },
  mask = {
    module = "SceneEditorMainframe",
    widget = "runModel",
    isCircle = true
  },
  listenEventList = {
    GuideCfg.Event.ToggleGameMode
  }
}
GuideCfg.taskContent.ChangeMode_edit = {
  tips = {
    text = {
      "\230\138\138\229\156\176\229\155\190\232\189\172\228\184\186 #cFFFF00\231\188\150\232\190\145\230\168\161\229\188\143#n\239\188\140\231\187\167\231\187\173\230\184\184\231\142\169\229\144\167\227\128\130"
    }
  },
  mask = {
    module = "SceneEditorMainframe",
    widget = "runModel"
  },
  listenEventList = {
    GuideCfg.Event.ToggleGameMode
  }
}
GuideCfg.taskContent.oldBackpack = {
  tips = {
    text = {
      "\230\150\135\230\156\1721111111"
    }
  },
  mask = {
    isOldUi = true,
    widget = "PlayMainFrameBackpack",
    isCircle = true
  },
  listenEventList = {
    GuideCfg.Event.OpneBackpack
  },
  OnStart = function(self)
  end,
  OnTrigger = function(self, eventType, ...)
    return true
  end,
  OnFinish = function(self)
  end
}
GuideCfg.taskContent.backpack = {
  tips = {
    text = {
      "\231\142\176\229\156\168\229\176\177\230\137\147\229\188\128\232\181\132\230\186\144\229\186\147\229\144\167"
    }
  },
  mask = {
    module = "SceneEditorShortcut",
    widget = "btn_backPack",
    isCircle = true
  },
  listenEventList = {
    GuideCfg.Event.OpenBackpack
  },
  OnStart = function(self)
  end,
  OnTrigger = function(self, eventType, ...)
    return true
  end,
  OnFinish = function(self)
  end
}
GuideCfg.taskContent.checkBackItem = {
  tips = {
    text = {
      "\230\137\190\229\136\176\226\128\156\229\133\172\229\133\177\229\136\157\229\167\139\233\155\134\229\144\136\231\130\185\226\128\157\239\188\140\230\138\138\233\129\147\229\133\183\230\148\190\229\133\165\229\191\171\230\141\183\230\160\143\239\188\140\231\132\182\229\144\142\229\133\179\233\151\173\232\181\132\230\186\144\229\186\147\227\128\130\239\188\136\229\143\175\228\187\165\229\176\157\232\175\149\228\189\191\231\148\168\229\143\179\228\184\138\232\167\146\231\154\132\230\144\156\231\180\162\229\138\159\232\131\189\239\188\140\230\155\180\229\191\171\230\137\190\229\136\176\231\137\169\229\147\129\239\188\137"
    }
  },
  OnUpdate = function(self, dt)
    if self.IsExistPackItem(1072) then
      return true
    end
  end
}
GuideCfg.taskContent.playBlock = {
  tips = {
    text = {
      "\229\129\154\229\190\151\229\190\136\229\165\189\239\188\140\231\142\176\229\156\168\229\176\177\229\143\175\228\187\165\230\138\138\226\128\156\229\133\172\229\133\177\229\136\157\229\167\139\233\155\134\229\144\136\231\130\185\226\128\157\239\188\140\230\148\190\231\189\174\229\156\168\229\156\176\233\157\162\228\184\138\228\186\134\227\128\130"
    }
  },
  listenEventList = {
    GuideCfg.Event.BlockAdd
  },
  OnStart = function(self)
  end,
  OnTrigger = function(self, eventType, param)
    if eventType == GuideCfg.Event.BlockAdd and param and param.blockid == 1072 then
      return true
    end
  end,
  OnFinish = function(self)
  end
}
GuideCfg.taskContent.introduce = {
  tips = {
    text = {
      "\230\152\175\228\184\141\230\152\175\229\190\136\231\174\128\229\141\149\229\145\162\239\188\159\232\191\153\230\160\183\229\166\130\230\158\156\230\156\137\229\133\182\228\187\150\231\142\169\229\174\182\230\184\184\231\142\169\228\189\160\229\136\182\228\189\156\229\129\154\231\154\132\229\156\176\229\155\190\239\188\140\229\176\177\229\143\175\228\187\165\229\156\168\232\191\153\233\135\140\233\155\134\229\144\136\228\186\134\227\128\130",
      "\230\136\145\228\187\172\229\174\140\230\136\144\228\186\134\231\172\172\228\184\128\228\184\170\229\184\184\231\148\168\232\174\190\229\174\154\239\188\140\229\137\141\233\157\162\232\191\152\230\156\137\228\184\128\228\186\155\230\156\137\230\132\143\230\128\157\231\154\132\228\186\139\230\131\133\227\128\130"
    }
  },
  listenEventList = {
    GuideCfg.Event.TipsEnd
  }
}
GuideCfg.taskContent.goto = {
  tips = {
    text = {
      "\232\174\169\230\136\145\228\187\172\231\187\167\231\187\173\230\142\162\231\180\162\239\188\140\229\190\128\231\174\173\229\164\180\230\140\135\229\144\145\231\154\132\230\150\185\229\144\145\229\137\141\232\191\155\229\144\167\239\188\129"
    }
  },
  goToTarget = {
    pos = {
      x = 1200,
      y = 700,
      z = 4500
    },
    dis = 100
  },
  OnStart = function(self)
  end,
  OnTrigger = function(self, eventType, ...)
    return true
  end,
  OnFinish = function(self)
  end
}
GuideCfg.taskContent.introduce_2 = {
  tips = {
    text = {
      "\229\188\128\229\167\139\231\172\172\228\186\140\230\174\181\229\137\167\230\131\133"
    }
  },
  listenEventList = {
    GuideCfg.Event.TipsEnd
  }
}
GuideCfg.taskContent.mapSet = {
  tips = {
    text = {"mapSet"}
  },
  mask = {
    isOldUi = true,
    widget = "GongNengFrameRuleSetGNBtn",
    isCircle = true
  },
  listenEventList = {
    GuideCfg.Event.OpenMapSet
  },
  OnStart = function(self)
  end
}
GuideCfg.taskContent.selectMapRule = {
  tips = {
    text = {
      "selectMapRule"
    }
  },
  mask = {
    isOldUi = true,
    widget = "BasicSettingTabsSlidingTab2"
  },
  listenEventList = {
    GuideCfg.Event.BasicSettingTabClick
  },
  OnTrigger = function(self, eventType, taName, isOpen)
    if taName == "MapRule" then
      return true
    end
  end
}
GuideCfg.taskContent.clickGameTarget = {
  tips = {
    text = {
      "clickGameTarget"
    }
  },
  mask = {
    isOldUi = true,
    widget = "BasicSettingTabsSlidingTab2Child2"
  },
  listenEventList = {
    GuideCfg.Event.BasicSettingTab2Click
  },
  OnTrigger = function(self, eventType, taName, isOpen)
    if taName == "MapRuleTarget" then
      return true
    end
  end
}
GuideCfg.taskContent.openScoreWin = {
  tips = {
    text = {
      "OpenScoreWin"
    }
  },
  mask = {
    isOldUi = true,
    widget = "MapRuleTargetSwitch2Switch"
  },
  listenEventList = {
    GuideCfg.Event.BasicSettingSwitchClick
  },
  OnStart = function(self)
  end,
  OnTrigger = function(self, eventType, taName, state)
    if taName == "MapRuleTargetSwitch2Switch" and state == 1 then
      return true
    end
  end,
  OnFinish = function(self)
  end
}
GuideCfg.taskContent.toggleGameModeSet = {
  tips = {
    text = {
      "ToggleGameModeSet"
    }
  },
  mask = {
    module = "DevTools",
    widget = "ruleConverBtn"
  },
  listenEventList = {
    GuideCfg.Event.ToggleGameMode
  },
  OnStart = function(self)
  end,
  OnTrigger = function(self, eventType, ...)
    return true
  end,
  OnFinish = function(self)
  end
}
