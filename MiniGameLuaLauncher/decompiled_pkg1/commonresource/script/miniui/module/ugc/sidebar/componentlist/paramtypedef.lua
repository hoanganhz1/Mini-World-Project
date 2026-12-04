local ParamTypeDef = {}
ParamTypeDef.paramType = {
  Value = "value",
  Switch = "switch",
  SwitchWithChildren = "switchWithChildren",
  DownDrop = "downDrop",
  DownDropWidthChildren = "DownDropWidthChildren",
  Vector3 = "position",
  Text = "text",
  Color = "color"
}
ParamTypeDef.paramLayer = {one = 1, two = 2}
ParamTypeDef.PropertyType = {
  Normal = 1,
  ArrayBase = 2,
  ArrayItem = 3,
  PathPoint = 4
}
ParamTypeDef.ArrayItemStatus = {Normal = 1, Remove = 2}
_G.ParamTypeDef = ParamTypeDef
local sort = 1

local function Sort()
  local temp = sort
  sort = sort + 1
  return temp
end

local ActionItemConfig = {
  isEnable = {
    type = "Boolean",
    default = false,
    sort = Sort(),
    hide = true
  },
  displayName = {
    type = "String",
    default = "",
    maxLength = 5,
    displayName = GetS(153),
    multiLine = false,
    sort = Sort()
  },
  actionType = {
    type = Mini.Action.ActionType,
    default = Mini.Action.ActionType.line,
    enumDef = Mini.Action.ActionType,
    displayName = GetS(300507),
    style = ComponentUIStyle.EnumController,
    sort = Sort(),
    ItemPropertys = {
      "angleX",
      "angleY",
      "angleZ",
      "speedX",
      "speedY",
      "speedZ",
      "scaleX",
      "scaleY",
      "scaleZ",
      "scale",
      "paths",
      "runTime",
      "distance",
      "delayTime",
      "relativeType",
      "isLoop",
      "startMsg",
      "stopMsg",
      "beginType"
    },
    optionDesc = {
      Line = {
        displayName = GetS(300508),
        sort = Sort(),
        group = {
          "speedX",
          "speedY",
          "speedZ",
          "runTime",
          "distance",
          "delayTime",
          "isLoop",
          "startMsg",
          "stopMsg",
          "beginType",
          "relativeType"
        }
      },
      Circle = {
        displayName = GetS(300509),
        sort = Sort(),
        group = {
          "angleX",
          "angleY",
          "angleZ",
          "runTime",
          "delayTime",
          "isLoop",
          "startMsg",
          "stopMsg",
          "beginType",
          "relativeType"
        }
      },
      Pendulum = {
        displayName = GetS(300510),
        sort = Sort(),
        group = {
          "angleX",
          "angleY",
          "angleZ",
          "runTime",
          "delayTime",
          "isLoop",
          "startMsg",
          "stopMsg",
          "beginType",
          "relativeType"
        }
      },
      Scale = {
        displayName = GetS(300640),
        sort = Sort(),
        group = {
          "scaleX",
          "scaleY",
          "scaleZ",
          "runTime",
          "relativeType",
          "isLoop",
          "startMsg",
          "stopMsg",
          "beginType"
        }
      },
      ScaleAll = {
        displayName = GetS(300641),
        sort = Sort(),
        group = {
          "scale",
          "runTime",
          "relativeType",
          "isLoop",
          "startMsg",
          "stopMsg",
          "beginType"
        }
      },
      Path = {
        displayName = GetS(300647),
        sort = Sort(),
        group = {
          "paths",
          "delayTime",
          "isLoop",
          "startMsg",
          "stopMsg",
          "beginType",
          "relativeType"
        }
      }
    }
  },
  speedX = {
    type = "Number",
    default = 0,
    minValue = -600,
    maxValue = 600,
    stride = 0.1,
    style = ComponentUIStyle.NumberButton,
    format = "%.1f",
    displayName = GetS(300511),
    sort = Sort()
  },
  speedY = {
    type = "Number",
    default = 0,
    minValue = -600,
    maxValue = 600,
    stride = 0.1,
    style = ComponentUIStyle.NumberButton,
    format = "%.1f",
    displayName = GetS(300512),
    sort = Sort()
  },
  speedZ = {
    type = "Number",
    default = 0,
    minValue = -600,
    maxValue = 600,
    stride = 0.1,
    style = ComponentUIStyle.NumberButton,
    format = "%.1f",
    displayName = GetS(300513),
    sort = Sort()
  },
  angleX = {
    type = "Number",
    default = 0,
    minValue = -360,
    maxValue = 360,
    stride = 0.1,
    style = ComponentUIStyle.NumberButton,
    format = "%.1f",
    displayName = GetS(300514),
    sort = Sort()
  },
  angleY = {
    type = "Number",
    default = 60,
    minValue = -360,
    maxValue = 360,
    stride = 0.1,
    style = ComponentUIStyle.NumberButton,
    format = "%.1f",
    displayName = GetS(300515),
    sort = Sort()
  },
  angleZ = {
    type = "Number",
    default = 0,
    minValue = -360,
    maxValue = 360,
    stride = 0.1,
    style = ComponentUIStyle.NumberButton,
    format = "%.1f",
    displayName = GetS(300516),
    sort = Sort()
  },
  scaleX = {
    type = "Number",
    default = 1,
    minValue = -100,
    maxValue = 100,
    stride = 0.1,
    style = ComponentUIStyle.NumberButton,
    format = "%.1f",
    displayName = GetS(300643),
    sort = Sort()
  },
  scaleY = {
    type = "Number",
    default = 1,
    minValue = -100,
    maxValue = 100,
    stride = 0.1,
    style = ComponentUIStyle.NumberButton,
    format = "%.1f",
    displayName = GetS(300644),
    sort = Sort()
  },
  scaleZ = {
    type = "Number",
    default = 1,
    minValue = -100,
    maxValue = 100,
    stride = 0.1,
    style = ComponentUIStyle.NumberButton,
    format = "%.1f",
    displayName = GetS(300645),
    sort = Sort()
  },
  scale = {
    type = "Number",
    default = 1,
    minValue = -100,
    maxValue = 100,
    stride = 0.1,
    style = ComponentUIStyle.NumberButton,
    format = "%.1f",
    displayName = GetS(300642),
    sort = Sort()
  },
  paths = {
    type = Mini.GroupView,
    style = ComponentUIStyle.Paths,
    displayName = GetS(300647),
    sort = Sort()
  },
  runTime = {
    type = "Number",
    default = 3,
    minValue = 0,
    maxValue = 999999,
    stride = 0.1,
    style = ComponentUIStyle.NumberButton,
    format = "%.2f",
    displayName = GetS(300517),
    sort = Sort()
  },
  distance = {
    type = "Number",
    default = 200,
    minValue = 0,
    maxValue = 999999,
    stride = 1,
    style = ComponentUIStyle.NumberButton,
    format = "%.0f",
    displayName = GetS(300518),
    sort = Sort()
  },
  relativeType = {
    type = Mini.Action.RelativeType,
    enumDef = Mini.Action.RelativeType,
    default = Mini.Action.RelativeType.Local,
    displayName = GetS(300552),
    sort = Sort(),
    style = ComponentUIStyle.EnumDrapdown,
    optionDesc = {
      Local = {
        displayName = GetS(300553),
        sort = 1
      },
      World = {
        displayName = GetS(300554),
        sort = 2
      }
    }
  },
  delayTime = {
    type = "Number",
    default = 0,
    minValue = 0,
    maxValue = 999999,
    stride = 0.1,
    style = ComponentUIStyle.NumberButton,
    format = "%.1f",
    displayName = GetS(300519),
    sort = Sort()
  },
  isLoop = {
    type = "Boolean",
    default = true,
    displayName = GetS(300520),
    ItemPropertys = {
      "goBackType",
      "endWaitTime"
    },
    sort = Sort()
  },
  goBackType = {
    type = Mini.Action.GoBackType,
    enumDef = Mini.Action.GoBackType,
    default = Mini.Action.GoBackType.None,
    displayName = GetS(300555),
    sort = Sort(),
    ItemPropertys = {"toFistTime"},
    style = ComponentUIStyle.EnumController,
    optionDesc = {
      None = {
        displayName = GetS(300556),
        sort = Sort()
      },
      ToBeginNow = {
        displayName = GetS(300557),
        sort = Sort()
      },
      GoBack = {
        displayName = GetS(300521),
        sort = Sort()
      },
      GoToBegin = {
        displayName = GetS(300559),
        sort = Sort(),
        group = {"toFistTime"}
      }
    }
  },
  endWaitTime = {
    type = "Number",
    default = 0,
    minValue = 0,
    maxValue = 999999,
    stride = 0.1,
    style = ComponentUIStyle.NumberButton,
    format = "%.1f",
    displayName = GetS(300522),
    sort = Sort()
  },
  startMsg = {
    type = "Broadcast",
    default = "",
    displayName = GetS(300524),
    sort = Sort()
  },
  stopMsg = {
    type = "Broadcast",
    default = "",
    displayName = GetS(300525),
    sort = Sort()
  },
  beginType = {
    type = Mini.Action.BeginType,
    enumDef = Mini.Action.BeginType,
    default = Mini.Action.BeginType.Now,
    displayName = GetS(300526),
    sort = Sort(),
    style = ComponentUIStyle.EnumDrapdown,
    optionDesc = {
      Now = {
        displayName = GetS(300527),
        sort = Sort()
      },
      Msg = {
        displayName = GetS(300528),
        sort = Sort()
      },
      PreActionBegin = {
        displayName = GetS(300529),
        sort = Sort()
      },
      PreActionEnd = {
        displayName = GetS(300530),
        sort = Sort()
      }
    }
  },
  toFistTime = {
    type = "Number",
    default = 0,
    minValue = 0,
    maxValue = 999999,
    stride = 0.1,
    style = ComponentUIStyle.NumberButton,
    format = "%.1f",
    displayName = GetS(300558),
    sort = Sort()
  },
  preview = {
    type = Mini.GroupView,
    style = ComponentUIStyle.PreViewButton,
    sort = Sort()
  }
}
_G.ActionItemConfig = ActionItemConfig
local ModelAttrItemConfig = {
  material = {
    itemType = SceneTreeDefine.DataType.Material.type,
    style = SceneTreeDefine.DataType.Material.type,
    displayName = UGCTools.GetS(300652)
  },
  color = {
    itemType = SceneTreeDefine.DataType.Color.type,
    style = SceneTreeDefine.DataType.Color.type,
    displayName = UGCTools.GetS(301219),
    default = Mini.Color(0, 0, 0)
  }
}
_G.ModelAttrItemConfig = ModelAttrItemConfig
local AnchorPointConfig = {
  [0] = {
    title = UGCTools.GetS(300544),
    {
      0,
      0.5,
      0
    }
  },
  [1] = {
    title = UGCTools.GetS(300545),
    {
      0.5,
      1,
      -0.5
    },
    {
      0.5,
      1,
      0
    },
    {
      0.5,
      1,
      0.5
    },
    {
      0.5,
      0.5,
      -0.5
    },
    {
      0.5,
      0.5,
      0
    },
    {
      0.5,
      0.5,
      0.5
    },
    {
      0.5,
      0,
      -0.5
    },
    {
      0.5,
      0,
      0
    },
    {
      0.5,
      0,
      0.5
    }
  },
  [2] = {
    title = UGCTools.GetS(300546),
    {
      -0.5,
      1,
      -0.5
    },
    {
      -0.5,
      1,
      0
    },
    {
      -0.5,
      1,
      0.5
    },
    {
      -0.5,
      0.5,
      -0.5
    },
    {
      -0.5,
      0.5,
      0
    },
    {
      -0.5,
      0.5,
      0.5
    },
    {
      -0.5,
      0,
      -0.5
    },
    {
      -0.5,
      0,
      0
    },
    {
      -0.5,
      0,
      0.5
    }
  },
  [3] = {
    title = UGCTools.GetS(300547),
    {
      -0.5,
      1,
      0.5
    },
    {
      0,
      1,
      0.5
    },
    {
      0.5,
      1,
      0.5
    },
    {
      -0.5,
      1,
      0
    },
    {
      0,
      1,
      0
    },
    {
      0.5,
      1,
      0
    },
    {
      -0.5,
      1,
      -0.5
    },
    {
      0,
      1,
      -0.5
    },
    {
      0.5,
      1,
      -0.5
    }
  },
  [4] = {
    title = UGCTools.GetS(300548),
    {
      -0.5,
      0,
      0.5
    },
    {
      0,
      0,
      0.5
    },
    {
      0.5,
      0,
      0.5
    },
    {
      -0.5,
      0,
      0
    },
    {
      0,
      0,
      0
    },
    {
      0.5,
      0,
      0
    },
    {
      -0.5,
      0,
      -0.5
    },
    {
      0,
      0,
      -0.5
    },
    {
      0.5,
      0,
      -0.5
    }
  },
  [5] = {
    title = UGCTools.GetS(300549),
    {
      -0.5,
      1,
      0.5
    },
    {
      0,
      1,
      0.5
    },
    {
      0.5,
      1,
      0.5
    },
    {
      -0.5,
      0.5,
      0.5
    },
    {
      0,
      0.5,
      0.5
    },
    {
      0.5,
      0.5,
      0.5
    },
    {
      -0.5,
      0,
      0.5
    },
    {
      0,
      0,
      0.5
    },
    {
      0.5,
      0,
      0.5
    }
  },
  [6] = {
    title = UGCTools.GetS(300550),
    {
      -0.5,
      1,
      -0.5
    },
    {
      0,
      1,
      -0.5
    },
    {
      0.5,
      1,
      -0.5
    },
    {
      -0.5,
      0.5,
      -0.5
    },
    {
      0,
      0.5,
      -0.5
    },
    {
      0.5,
      0.5,
      -0.5
    },
    {
      -0.5,
      0,
      -0.5
    },
    {
      0,
      0,
      -0.5
    },
    {
      0.5,
      0,
      -0.5
    }
  }
}
_G.AnchorPointConfig = AnchorPointConfig
