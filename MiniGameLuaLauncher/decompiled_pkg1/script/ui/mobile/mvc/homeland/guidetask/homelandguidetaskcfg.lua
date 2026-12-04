local myglobal = _G.mnw_my_global
local Config = {}
Config.ClsName = "HomeLandGuideTask"
Config.Layout = {
  Dialog = {
    Bg = {
      Size = {w = 650, h = 195}
    },
    Bg1 = {
      Size = {w = 610, h = 175}
    },
    Bg2 = {
      Size = {w = 17, h = 175}
    },
    RichTxt = {
      FontSize = 20,
      FixedSize = {w = 560, h = 72},
      Color = {
        61,
        69,
        70
      }
    }
  },
  TaskInfo = {
    Bg = {
      Size = {w = 324, h = 192}
    },
    Title = {
      FixedSize = {w = 278, h = 22},
      Color = {
        255,
        218,
        10
      },
      FontSize = 20
    },
    Desc = {
      FixedSize = {w = 278, h = 24},
      Color = {
        255,
        255,
        255
      },
      FontSize = 20
    },
    RewardItem = {},
    Detail = {
      Bg = {
        Size = {w = 496, h = 375}
      },
      Bg1 = {
        Size = {w = 461, h = 343}
      },
      RichTxt = {
        FontSize = 20,
        FixedSize = {w = 419, h = 26},
        Color = {
          224,
          220,
          202
        }
      }
    }
  },
  Reward = {
    Bg = {
      Size = {w = 654, h = 410}
    },
    Bg1 = {
      Size = {w = 654, h = 579}
    },
    Title = {
      FixedSize = {w = 400, h = 80},
      Color = {
        101,
        116,
        118
      },
      FontSize = 18,
      Color2 = {
        55,
        54,
        49
      }
    },
    RewardItem = {}
  }
}
Config.TaskInfoRewardItemTemplateName = "HomeLandGuideTaskRewardItem"
Config.PlayPlotSpeed = 0.1
Config.RewardMax = 6
Config.EffectPng = {
  [1] = "ui/mobile/effect/jiayuan_cjtx_44.png",
  [2] = "ui/mobile/effect/jiayuan_cjtx_33.png",
  [3] = "ui/mobile/effect/jiayuan_cjtx_22.png",
  [4] = "ui/mobile/effect/jiayuan_cjtx_11.png"
}
Config.EndCallbackList = {
  [4] = {
    ctrl = "HomeMain",
    funcName = "DoGuideTask"
  },
  [7] = {
    ctrl = "HomeMain",
    funcName = "DoGuideTask"
  },
  [9] = {
    ctrl = "HomeMain",
    funcName = "DoGuideTask"
  },
  [16] = {
    ctrl = "HomeMain",
    funcName = "DoGuideTask"
  },
  [17] = {
    ctrl = "HomeMain",
    funcName = "DoGuideTask"
  }
}
Config.EndPlotCallbackList = {
  [2] = {
    ctrl = "HomeMain",
    funcName = "TaskOpenFarmStore"
  }
}
myglobal:SetG("HomeLandGuideTaskCfg", Config)
