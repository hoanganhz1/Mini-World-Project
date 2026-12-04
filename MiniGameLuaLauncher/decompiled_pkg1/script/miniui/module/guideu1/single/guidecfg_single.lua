GuideSingleTemplateStyle = {
  ARCHIVE_TIP = "GuideSingle_ARCHIVE_TIP",
  CREATE_WORLD_BTN = "GuideSingle_CREATE_WORLD_BTN",
  CREATE_WORLD_POPUP = "GuideSingle_CREATE_WORLD_POPUP",
  Stype_Focus1_V2 = "Stype_Focus1_V2"
}
GuideSingleTemplate = {
  GuideSingle_ARCHIVE_TIP = {
    cfg = {
      "GuideStep400_1",
      "GuideStep400_2",
      "GuideStep400_3"
    },
    content = {
      {
        type = EGuideU1.Mask,
        clickPass = 1,
        clickFinish = 1
      },
      {
        type = EGuideU1.ClickArea,
        clickEvent = function()
          GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):CloseBtnClicked()
        end
      },
      {
        type = EGuideU1.Bubble,
        contentIdx = 2
      }
    }
  },
  GuideSingle_CREATE_WORLD_BTN = {
    cfg = {
      "GuideStep700_1",
      "GuideStep700_2",
      "GuideStep700_3"
    },
    content = {
      {
        type = EGuideU1.Mask,
        notSkip = 1
      },
      {
        type = EGuideU1.ClickArea
      },
      {
        type = EGuideU1.Finger
      }
    }
  },
  GuideSingle_CREATE_WORLD_POPUP = {
    cfg = {
      "GuideStep800"
    },
    content = {
      {
        type = EGuideU1.PopupDialog
      }
    }
  }
}
