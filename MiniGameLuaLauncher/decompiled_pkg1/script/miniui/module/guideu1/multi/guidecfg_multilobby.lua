GuideMultiLobbyTemplateStyle = {
  CREATE_WORLD_POPUP = "GuideMulti_CREATE_WORLD_POPUP",
  QUICK_JOIN = "GuideMulti_QUICK_JOIN",
  MAP_CARD = "GuideMulti_MAP_CARD",
  JOIN_WORLD_POPUP = "GuideMulti_JOIN_WORLD_POPUP",
  QUICK_JOIN_FORCE = "GuideMulti_QUICK_JOIN_FORCE"
}
GuideMultiLobbyTemplate = {
  GuideMulti_CREATE_WORLD_POPUP = {
    cfg = {
      "GuideStep300"
    },
    content = {
      {
        type = EGuideU1.PopupDialog
      }
    }
  },
  GuideMulti_QUICK_JOIN = {
    cfg = {
      "GuideStep200_1",
      "GuideStep200_2",
      "GuideStep200_3"
    },
    content = {
      {
        type = EGuideU1.Mask,
        clickPass = 1,
        notSkip = 1
      },
      {
        type = EGuideU1.ClickArea,
        canClick = 1,
        clickEvent = function()
          RoomFrameBottomFastEnterBtn_OnClick()
        end
      },
      {
        type = EGuideU1.Finger
      }
    },
    hide_node = {
      "GuideStep200_2_1",
      "GuideStep200_2_2",
      "GuideStep200_2_3",
      "GuideStep200_2_4"
    }
  },
  GuideMulti_MAP_CARD = {
    cfg = {
      "GuideStep200_1",
      "GuideStep200_2",
      "GuideStep200_3"
    },
    content = {
      {
        type = EGuideU1.Mask,
        notSkip = 1
      },
      {
        type = EGuideU1.ClickArea,
        clickEvent = function()
          RoomFrameMapTypeRoomBtn_OnClick()
        end
      },
      {
        type = EGuideU1.Finger
      }
    }
  },
  GuideMulti_JOIN_WORLD_POPUP = {
    cfg = {
      "GuideStep300"
    },
    content = {
      {
        type = EGuideU1.MapTypePopupDialog
      }
    }
  },
  GuideMulti_QUICK_JOIN_FORCE = {
    cfg = {
      "GuideStep200_1",
      "GuideStep200_2",
      "GuideStep200_3"
    },
    content = {
      {
        type = EGuideU1.Mask,
        notSkip = 1
      },
      {
        type = EGuideU1.ClickArea,
        CanClick = 1,
        clickEvent = function()
          RoomFrameBottomFastEnterBtn_OnClick()
        end
      },
      {
        type = EGuideU1.Finger
      }
    }
  }
}

function GetGuideMultiViewCfg(ResType, DisplayType)
  if MiniUIGuideViewCfg[ResType] and type(MiniUIGuideViewCfg[ResType]) == "table" then
    if not DisplayType or DisplayType <= 0 then
      DisplayType = 1
    elseif DisplayType > #MiniUIGuideViewCfg[ResType] then
      DisplayType = #MiniUIGuideViewCfg[ResType]
    end
    return MiniUIGuideViewCfg[ResType][DisplayType]
  end
  return nil
end
