local HomeLandGuideCtrl = Class("HomeLandGuideCtrl", ClassList.UIBaseCtrl)

function HomeLandGuideCtrl:Create(param)
  return ClassList.HomeLandGuideCtrl.new(param)
end

function HomeLandGuideCtrl:Init(param)
  self.define.guideIndex = 1
  self.define.guideSteps = {
    {
      bkg = {},
      mask = {framelevel = 7002},
      tips = {
        size = {width = 582, height = 277},
        anchor = {
          point = "center",
          relativePoint = "center",
          relativeTo = "HomeLandGuide",
          x = 41,
          y = -30
        },
        mask = {
          anchor = {
            point = "right",
            relativePoint = "right",
            relativeTo = "HomeLandGuideFrameTips",
            x = -3,
            y = 0
          },
          size = {width = 233, height = 268}
        },
        title = {
          anchor = {
            point = "top",
            relativePoint = "top",
            relativeTo = "HomeLandGuideFrameTips",
            x = 0,
            y = 21
          },
          size = {width = 500, height = 32},
          str = GetS(40851)
        },
        line = {
          anchor = {
            point = "top",
            relativePoint = "top",
            relativeTo = "HomeLandGuideFrameTips",
            x = 0,
            y = 65
          },
          size = {width = 500, height = 2}
        },
        desc = {
          anchor = {
            point = "topleft",
            relativePoint = "topleft",
            relativeTo = "HomeLandGuideFrameTips",
            x = 43,
            y = 101
          },
          size = {width = 493, height = 110},
          str = GetS(40853)
        },
        arrow = {
          anchor = {
            point = "topleft",
            relativePoint = "topleft",
            relativeTo = "HomeLandGuideFrameTips",
            x = -23,
            y = 123
          },
          size = {width = 32, height = 20},
          rotateAngle = 90
        },
        clicktip = {
          anchor = {
            point = "topright",
            relativePoint = "bottomright",
            relativeTo = "HomeLandGuideFrameTips",
            x = -5,
            y = 6
          },
          size = {width = 400, height = 22},
          str = GetS(40852),
          color = {
            r = 255,
            g = 255,
            b = 255
          },
          FontSize = 20
        }
      },
      role = {
        anchor = {
          point = "center",
          relativePoint = "center",
          relativeTo = "HomeLandGuideFrameRole",
          x = -336,
          y = 40
        },
        size = {width = 280, height = 345}
      }
    },
    {
      bkg = {},
      thumb = {framelevel = 7005},
      mask = {framelevel = 7002},
      tips = {
        size = {width = 644, height = 141},
        anchor = {
          point = "center",
          relativePoint = "center",
          relativeTo = "HomeLandGuide",
          x = -10,
          y = -224
        },
        mask = {
          anchor = {
            point = "right",
            relativePoint = "right",
            relativeTo = "HomeLandGuideFrameTips",
            x = -3,
            y = 0
          },
          size = {width = 233, height = 112}
        },
        desc = {
          anchor = {
            point = "topleft",
            relativePoint = "topleft",
            relativeTo = "HomeLandGuideFrameTips",
            x = 32,
            y = 24
          },
          size = {width = 582, height = 90},
          str = GetS(40854)
        },
        arrow = {
          anchor = {
            point = "top",
            relativePoint = "bottom",
            relativeTo = "HomeLandGuideFrameTips",
            x = 0,
            y = -7
          },
          size = {width = 32, height = 20},
          rotateAngle = 0
        },
        clicktip = {
          anchor = {
            point = "topright",
            relativePoint = "bottomright",
            relativeTo = "HomeLandGuideFrameThumbIcon",
            x = -8,
            y = 21
          },
          size = {width = 400, height = 22},
          str = GetS(40852),
          color = {
            r = 255,
            g = 255,
            b = 255
          },
          FontSize = 20
        }
      },
      role = {
        anchor = {
          point = "center",
          relativePoint = "center",
          relativeTo = "HomeLandGuideFrameRole",
          x = 6,
          y = -43
        },
        size = {width = 228, height = 283}
      }
    },
    {
      bkg = {},
      thumb = {framelevel = 7005},
      mask = {framelevel = 7006},
      tips = {
        size = {width = 644, height = 121},
        anchor = {
          point = "center",
          relativePoint = "center",
          relativeTo = "HomeLandGuide",
          x = -10,
          y = -224
        },
        mask = {
          anchor = {
            point = "right",
            relativePoint = "right",
            relativeTo = "HomeLandGuideFrameTips",
            x = -3,
            y = 0
          },
          size = {width = 233, height = 112}
        },
        desc = {
          anchor = {
            point = "topleft",
            relativePoint = "topleft",
            relativeTo = "HomeLandGuideFrameTips",
            x = 32,
            y = 24
          },
          size = {width = 582, height = 70},
          str = GetS(40855)
        },
        icon = {
          anchor = {
            point = "topleft",
            relativePoint = "topleft",
            relativeTo = "HomeLandGuideFrameThumbIcon",
            x = 203,
            y = 131
          },
          size = {width = 177, height = 83},
          imgpath = "ui/mobile/texture2/bigtex/bg_mapintro_home1.png"
        },
        arrow = {
          anchor = {
            point = "top",
            relativePoint = "bottom",
            relativeTo = "HomeLandGuideFrameTips",
            x = 0,
            y = -7
          },
          size = {width = 32, height = 20},
          rotateAngle = 0
        },
        clicktip = {
          anchor = {
            point = "topright",
            relativePoint = "bottomright",
            relativeTo = "HomeLandGuideFrameThumbIcon",
            x = -8,
            y = 21
          },
          size = {width = 400, height = 22},
          str = GetS(40852),
          color = {
            r = 255,
            g = 255,
            b = 255
          },
          FontSize = 20
        }
      }
    },
    {
      bkg = {},
      thumb = {framelevel = 7005},
      mask = {framelevel = 7006},
      tips = {
        size = {width = 644, height = 208},
        anchor = {
          point = "center",
          relativePoint = "center",
          relativeTo = "HomeLandGuide",
          x = -97,
          y = -162
        },
        mask = {
          anchor = {
            point = "right",
            relativePoint = "right",
            relativeTo = "HomeLandGuideFrameTips",
            x = -3,
            y = 0
          },
          size = {width = 233, height = 148}
        },
        desc = {
          anchor = {
            point = "topleft",
            relativePoint = "topleft",
            relativeTo = "HomeLandGuideFrameTips",
            x = 32,
            y = 24
          },
          size = {width = 582, height = 161},
          str = GetS(40856)
        },
        icon = {
          anchor = {
            point = "topleft",
            relativePoint = "topleft",
            relativeTo = "HomeLandGuideFrameThumbIcon",
            x = 112,
            y = 115
          },
          size = {width = 100, height = 134},
          imgpath = "ui/mobile/texture2/bigtex/bg_mapintro_home2.png"
        },
        arrow = {
          anchor = {
            point = "top",
            relativePoint = "bottom",
            relativeTo = "HomeLandGuideFrameTips",
            x = 0,
            y = -7
          },
          size = {width = 32, height = 20},
          rotateAngle = 0
        },
        clicktip = {
          anchor = {
            point = "topright",
            relativePoint = "bottomright",
            relativeTo = "HomeLandGuideFrameThumbIcon",
            x = -8,
            y = 21
          },
          size = {width = 400, height = 22},
          str = GetS(40852),
          color = {
            r = 255,
            g = 255,
            b = 255
          },
          FontSize = 20
        }
      }
    },
    {
      bkg = {},
      thumb = {framelevel = 7005},
      mask = {framelevel = 7006},
      tips = {
        size = {width = 644, height = 157},
        anchor = {
          point = "center",
          relativePoint = "center",
          relativeTo = "HomeLandGuide",
          x = 7,
          y = -205
        },
        mask = {
          anchor = {
            point = "right",
            relativePoint = "right",
            relativeTo = "HomeLandGuideFrameTips",
            x = -3,
            y = 0
          },
          size = {width = 233, height = 148}
        },
        desc = {
          anchor = {
            point = "topleft",
            relativePoint = "topleft",
            relativeTo = "HomeLandGuideFrameTips",
            x = 32,
            y = 24
          },
          size = {width = 582, height = 110},
          str = GetS(40857)
        },
        icon = {
          anchor = {
            point = "topleft",
            relativePoint = "topleft",
            relativeTo = "HomeLandGuideFrameThumbIcon",
            x = 163,
            y = 16
          },
          size = {width = 259, height = 164},
          imgpath = "ui/mobile/texture2/bigtex/bg_mapintro_home3.png"
        },
        arrow = {
          anchor = {
            point = "top",
            relativePoint = "bottom",
            relativeTo = "HomeLandGuideFrameTips",
            x = 0,
            y = -7
          },
          size = {width = 32, height = 20},
          rotateAngle = 0
        },
        clicktip = {
          anchor = {
            point = "topright",
            relativePoint = "bottomright",
            relativeTo = "HomeLandGuideFrameThumbIcon",
            x = -8,
            y = 21
          },
          size = {width = 400, height = 22},
          str = GetS(40852),
          color = {
            r = 255,
            g = 255,
            b = 255
          },
          FontSize = 20
        }
      }
    },
    {
      bkg = {},
      thumb = {framelevel = 7005},
      mask = {framelevel = 7002},
      tips = {
        size = {width = 644, height = 121},
        anchor = {
          point = "center",
          relativePoint = "center",
          relativeTo = "HomeLandGuide",
          x = -128,
          y = -223
        },
        mask = {
          anchor = {
            point = "right",
            relativePoint = "right",
            relativeTo = "HomeLandGuideFrameTips",
            x = -3,
            y = 0
          },
          size = {width = 233, height = 112}
        },
        desc = {
          anchor = {
            point = "topleft",
            relativePoint = "topleft",
            relativeTo = "HomeLandGuideFrameTips",
            x = 32,
            y = 24
          },
          size = {width = 582, height = 70},
          str = GetS(40858)
        },
        arrow = {
          anchor = {
            point = "top",
            relativePoint = "bottom",
            relativeTo = "HomeLandGuideFrameTips",
            x = -210,
            y = -7
          },
          size = {width = 32, height = 20},
          rotateAngle = 0
        },
        clicktip = {
          anchor = {
            point = "topright",
            relativePoint = "bottomright",
            relativeTo = "HomeLandGuideFrameThumbIcon",
            x = -8,
            y = 21
          },
          size = {width = 400, height = 22},
          str = GetS(40852),
          color = {
            r = 255,
            g = 255,
            b = 255
          },
          FontSize = 20
        }
      },
      role = {
        anchor = {
          point = "center",
          relativePoint = "center",
          relativeTo = "HomeLandGuideFrameRole",
          x = -340,
          y = 5
        },
        size = {width = 228, height = 283}
      }
    },
    {
      mask = {framelevel = 7002},
      tips = {
        size = {width = 578, height = 134},
        anchor = {
          point = "center",
          relativePoint = "center",
          relativeTo = "HomeLandGuide",
          x = 41,
          y = 234
        },
        mask = {
          anchor = {
            point = "right",
            relativePoint = "right",
            relativeTo = "HomeLandGuideFrameTips",
            x = -3,
            y = 0
          },
          size = {width = 233, height = 125}
        },
        desc = {
          anchor = {
            point = "topleft",
            relativePoint = "topleft",
            relativeTo = "HomeLandGuideFrameTips",
            x = 66,
            y = 17
          },
          size = {width = 478, height = 90},
          str = GetS(40859)
        },
        clicktip = {
          anchor = {
            point = "topright",
            relativePoint = "bottomright",
            relativeTo = "HomeLandGuideFrameTips",
            x = -21,
            y = -29
          },
          size = {width = 400, height = 22},
          str = GetS(40852),
          color = {
            r = 111,
            g = 145,
            b = 150
          },
          FontSize = 18
        }
      },
      role = {
        anchor = {
          point = "center",
          relativePoint = "center",
          relativeTo = "HomeLandGuideFrameRole",
          x = -336,
          y = 184
        },
        size = {width = 280, height = 345}
      }
    }
  }
end

function HomeLandGuideCtrl:Start()
end

function HomeLandGuideCtrl:Refresh()
  print("\230\175\143\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  local incomingparam = self.model:GetIncomingParam()
  self.define.guideIndex = incomingparam.guideIndex or 1
  self:RefreshUI()
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(true)
  end
end

function HomeLandGuideCtrl:Reset()
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
end

function HomeLandGuideCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function HomeLandGuideCtrl:OnClick()
  local endGuide = #self.define.guideSteps
  if endGuide <= self.define.guideIndex then
    GetInst("UIManager"):Close(self.define.uiName)
    local param = {guide = endGuide, data_field = "operation"}
    local masterData = GetInst("HomeLandDataManager"):GetMasterHomeMapData()
    if masterData and masterData.comm_data and masterData.comm_data.operation then
      masterData.comm_data.operation.guide = endGuide
    end
    GetInst("HomeLandService"):ReqSetHomeLandManorData(param)
    return
  end
  self.define.guideIndex = self.define.guideIndex + 1
  self:RefreshUI()
end

function HomeLandGuideCtrl:RefreshUI()
  if IsMiniLobbyShown() or not IsInHomeLandMap() then
    GetInst("UIManager"):Close(self.define.uiName)
    return
  end
  self.view:RefreshUI()
end
