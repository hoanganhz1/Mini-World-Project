local BasicSettingsModel = Class("BasicSettingsModel", ClassList.UIBaseModel)

function BasicSettingsModel:Create(param)
  return ClassList.BasicSettingsModel.new(param)
end

function BasicSettingsModel:Init()
  self.data.settings = {
    selectTabIndex = 1,
    tabsInfo = {
      {
        index = 1,
        name = "WorldSetting",
        nameId = 6128
      },
      {
        index = 2,
        name = "StartSetting",
        nameId = 6129
      },
      {
        index = 3,
        name = "GameGoal",
        nameId = 6130
      },
      {
        index = 4,
        name = "TeamSetting",
        nameId = 6131
      },
      {
        index = 5,
        name = "DisplaySetting",
        nameId = 6132
      },
      {
        index = 6,
        name = "OtherSetting",
        nameId = 6212
      }
    },
    SwitchBtns = {
      {
        ruleId = 2,
        btnName = "BasicSettingsWorldSettingBoxBodyLockBtnSwitch",
        callback = nil,
        nameID = 6135
      },
      {
        ruleId = 6,
        btnName = "BasicSettingsWorldSettingBoxBodyPutBtnSwitch",
        callback = nil,
        nameID = 6136
      },
      {
        ruleId = 7,
        btnName = "BasicSettingsWorldSettingBoxBodyUseBtnSwitch",
        callback = nil,
        nameID = 6137
      },
      {
        ruleId = 5,
        btnName = "BasicSettingsWorldSettingBoxBodyDestroyBtnSwitch",
        callback = nil,
        nameID = 6138
      },
      {
        ruleId = 26,
        btnName = "BasicSettingsWorldSettingBoxBodyMonsterBtnSwitch",
        callback = nil,
        nameID = 6145
      },
      {
        ruleId = 35,
        btnName = "BasicSettingsWorldSettingBoxBodyOpenPollutionBtnSwitch",
        callback = nil,
        nameID = 8000,
        RedTag = "OpenPollution"
      },
      {
        ruleId = 45,
        btnName = "BasicSettingsWorldSettingBoxBodyOpenVehicleHurtBtnSwitch",
        callback = nil,
        nameID = 12034
      },
      {
        ruleId = 38,
        btnName = "BasicSettingsStartSettingBoxBodyJoinAfterBeginSwitch",
        callback = nil,
        nameID = 8003,
        RedTag = "JoinAfterBegin"
      },
      {
        ruleId = 14,
        btnName = "BasicSettingsGameGoalBoxBodyLimitTimeSwitch",
        callback = nil,
        nameID = 6158
      },
      {
        ruleId = 15,
        btnName = "BasicSettingsGameGoalBoxBodyCompleteSwitch",
        callback = nil,
        nameID = 6169
      },
      {
        ruleId = 23,
        btnName = "BasicSettingsGameGoalBoxBodyResetSwitch",
        callback = nil,
        nameID = 6172
      },
      {
        ruleId = 43,
        btnName = "BasicSettingsGameGoalBoxBodyResetRoundSwitch",
        callback = nil,
        nameID = 1346
      },
      {
        ruleId = 32,
        btnName = "BasicSettingsDisplaySettingBoxBodyHeartSwitch",
        callback = nil,
        nameID = 6195
      },
      {
        ruleId = 30,
        btnName = "BasicSettingsDisplaySettingBoxBodyPandTSwitch",
        callback = nil,
        nameID = 6195
      },
      {
        ruleId = 24,
        btnName = "BasicSettingsDisplaySettingBoxBodyStartSwitch",
        callback = nil,
        nameID = 6195
      },
      {
        ruleId = 9,
        btnName = "BasicSettingsDisplaySettingBoxBodyWatchLockBtnSwitch",
        callback = nil,
        nameID = 6185
      },
      {
        ruleId = 31,
        btnName = "BasicSettingsOtherSettingBoxBodyLifeLimitBtnSwitch",
        callback = nil,
        nameID = 6203
      },
      {
        ruleId = 39,
        btnName = "BasicSettingsOtherSettingBoxBodyCommonLifeBtnSwitch",
        callback = nil,
        RedTag = "CommonLife",
        nameID = 8027
      },
      {
        ruleId = 40,
        btnName = "BasicSettingsOtherSettingBoxBodySpectatorModeBtnSwitch",
        callback = nil,
        nameID = 9067
      }
    },
    Sliders = {
      {
        bkgtype = 1,
        maxvalue = 23,
        minvalue = 0,
        valueStep = 1,
        ruleId = 1,
        optionId = 8,
        leftNameID = 6134,
        btnName = "BasicSettingsWorldSettingBoxBodyTimeBar"
      },
      {
        bkgtype = 1,
        maxvalue = 100,
        minvalue = 1,
        valueStep = 1,
        ruleId = 8,
        optionId = 23,
        leftNameID = 6148,
        btnName = "BasicSettingsWorldSettingBoxBodyForceBar"
      },
      {
        bkgtype = 1,
        maxvalue = 100,
        minvalue = 1,
        valueStep = 1,
        ruleId = 36,
        optionId = 8,
        leftNameID = 8001,
        unitNameID = 8005,
        btnName = "BasicSettingsWorldSettingBoxBodyPollutionSetBar1Bar"
      },
      {
        bkgtype = 1,
        maxvalue = 600,
        minvalue = 1,
        valueStep = 1,
        ruleId = 37,
        optionId = 8,
        leftNameID = 8002,
        unitNameID = 6283,
        btnName = "BasicSettingsWorldSettingBoxBodyPollutionSetBar2Bar"
      },
      {
        bkgtype = 1,
        maxvalue = 40,
        minvalue = 1,
        valueStep = 1,
        ruleId = 4,
        optionId = 8,
        leftNameID = 6140,
        btnName = "BasicSettingsStartSettingBoxBodyPlayerLimitBar"
      },
      {
        bkgtype = 1,
        maxvalue = 40,
        minvalue = 1,
        valueStep = 1,
        ruleId = 11,
        optionId = 8,
        leftNameID = 6140,
        btnName = "BasicSettingsStartSettingBoxBodyNeedPlayerBar"
      },
      {
        bkgtype = 1,
        maxvalue = 100,
        minvalue = 1,
        valueStep = 1,
        ruleId = 42,
        optionId = 8,
        leftNameID = 6140,
        btnName = "BasicSettingsStartSettingBoxBodyCountdownBar"
      },
      {
        bkgtype = 1,
        maxvalue = 60,
        minvalue = 1,
        valueStep = 1,
        ruleId = 14,
        optionId = 37,
        leftNameID = 6159,
        btnName = "BasicSettingsGameGoalBoxBodyGameTimeBar"
      },
      {
        bkgtype = 1,
        maxvalue = 99,
        minvalue = 0,
        valueStep = 1,
        ruleId = 16,
        optionId = 8,
        leftNameID = 6165,
        btnName = "BasicSettingsGameGoalBoxBodyPointGet1Bar"
      },
      {
        bkgtype = 1,
        maxvalue = 99,
        minvalue = 0,
        valueStep = 1,
        ruleId = 17,
        optionId = 8,
        leftNameID = 6166,
        btnName = "BasicSettingsGameGoalBoxBodyPointGet2Bar"
      },
      {
        bkgtype = 1,
        maxvalue = 99,
        minvalue = 0,
        valueStep = 1,
        ruleId = 18,
        optionId = 8,
        leftNameID = 6167,
        btnName = "BasicSettingsGameGoalBoxBodyPointGet3Bar"
      },
      {
        bkgtype = 1,
        maxvalue = 99,
        minvalue = 0,
        valueStep = 1,
        ruleId = 33,
        optionId = 8,
        leftNameID = 21582,
        btnName = "BasicSettingsGameGoalBoxBodyPointGet4Bar"
      },
      {
        bkgtype = 1,
        maxvalue = 999,
        minvalue = 1,
        valueStep = 1,
        ruleId = 15,
        optionId = 8,
        leftNameID = 6170,
        btnName = "BasicSettingsGameGoalBoxBodyPointNeedBar"
      },
      {
        bkgtype = 1,
        maxvalue = 6,
        minvalue = 0,
        valueStep = 1,
        ruleId = 12,
        optionId = 8,
        leftNameID = 6174,
        btnName = "BasicSettingsTeamSettingBoxBodyTeamNumBar"
      },
      {
        bkgtype = 1,
        maxvalue = 99,
        minvalue = 1,
        valueStep = 1,
        ruleId = 31,
        optionId = 83,
        leftNameID = 6204,
        btnName = "BasicSettingsOtherSettingBoxBodyLifeNumBar"
      },
      {
        bkgtype = 1,
        maxvalue = 320,
        minvalue = 0,
        valueStep = 1,
        ruleId = 19,
        optionId = 44,
        leftNameID = 6205,
        btnName = "BasicSettingsOtherSettingBoxBodyReliveTimeBar"
      },
      {
        bkgtype = 1,
        maxvalue = 99,
        minvalue = 1,
        valueStep = 1,
        ruleId = 20,
        optionId = 44,
        leftNameID = 6206,
        btnName = "BasicSettingsOtherSettingBoxBodyReliveProtectBar"
      },
      {
        bkgtype = 1,
        maxvalue = 100,
        minvalue = 1,
        valueStep = 1,
        ruleId = 44,
        optionId = 8,
        leftNameID = 1347,
        btnName = "BasicSettingsGameGoalBoxBodyResetRoundScoreBar"
      }
    },
    TickBtns = {
      {
        ruleId = 3,
        optionId = 8,
        leftNameID = 6140,
        bottomTxts = {
          6141,
          6142,
          6143
        },
        optionIdList = {
          60,
          10,
          11
        },
        btnItemUI = "BasicSettingsWorldSettingBoxBodyWeather"
      },
      {
        ruleId = 10,
        optionId = 8,
        leftNameID = 6140,
        bottomTxts = {
          6154,
          6155,
          6156
        },
        optionIdList = {
          30,
          31,
          70
        },
        btnItemUI = "BasicSettingsStartSettingBoxBodyStart"
      },
      {
        ruleId = 22,
        optionId = 8,
        leftNameID = 6160,
        bottomTxts = {
          6161,
          6162,
          6163
        },
        optionIdList = {
          75,
          76,
          77
        },
        btnItemUI = "BasicSettingsGameGoalBoxBodyOver"
      },
      {
        ruleId = 13,
        optionId = 8,
        leftNameID = 6140,
        bottomTxts = {
          6176,
          6177,
          6178
        },
        optionIdList = {
          59,
          58,
          57
        },
        btnItemUI = "BasicSettingsTeamSettingBoxBodyMode"
      },
      {
        ruleId = 28,
        optionId = 8,
        leftNameID = 6140,
        bottomTxts = {6187, 6188},
        optionIdList = {65, 66},
        btnItemUI = "BasicSettingsDisplaySettingBoxBodyMapShow"
      },
      {
        ruleId = 21,
        optionId = 8,
        leftNameID = 6140,
        bottomTxts = {
          6190,
          6191,
          6192,
          6193
        },
        optionIdList = {
          71,
          72,
          73,
          74
        },
        btnItemUI = "BasicSettingsDisplaySettingBoxBodyNameShow"
      },
      {
        ruleId = 29,
        optionId = 8,
        leftNameID = 6330,
        bottomTxts = {
          6200,
          6201,
          6202,
          9088
        },
        optionIdList = {
          67,
          68,
          69,
          94
        },
        btnItemUI = "BasicSettingsOtherSettingBoxBodyDie"
      },
      {
        ruleId = 27,
        optionId = 8,
        leftNameID = 6207,
        bottomTxts = {6208, 6209},
        optionIdList = {63, 64},
        btnItemUI = "BasicSettingsOtherSettingBoxBodyRelivePoint"
      },
      {
        ruleId = 41,
        optionId = 8,
        leftNameID = 8040,
        bottomTxts = {
          8037,
          8038,
          8039
        },
        optionIdList = {
          91,
          92,
          93
        },
        btnItemUI = "BasicSettingsOtherSettingBoxBodySpectatorModeValue"
      },
      {
        ruleId = 9,
        optionId = 0,
        leftNameID = 6140,
        bottomTxts = {
          6180,
          6181,
          6182,
          29992,
          6183,
          6184
        },
        optionIdList = {
          24,
          25,
          26,
          95,
          78,
          88
        },
        btnItemUI = "BasicSettingsDisplaySettingBoxBodyWatch"
      }
    },
    Lines = {
      {
        lineNameUI = "BasicSettingsWorldSettingBoxBodyTitleName",
        nameId = 6133
      },
      {
        lineNameUI = "BasicSettingsWorldSettingBoxBodyBlockTitleName",
        nameId = 4803
      },
      {
        lineNameUI = "BasicSettingsWorldSettingBoxBodyWeatherTitleName",
        nameId = 6139
      },
      {
        lineNameUI = "BasicSettingsWorldSettingBoxBodyMonsterTitleName",
        nameId = 6144
      },
      {
        lineNameUI = "BasicSettingsWorldSettingBoxBodyForceTitleName",
        nameId = 6583
      },
      {
        lineNameUI = "BasicSettingsWorldSettingBoxBodyPollutionSetTitleName",
        nameId = 8004
      },
      {
        lineNameUI = "BasicSettingsWorldSettingBoxBodyVehicleHurtTitleName",
        nameId = 12033
      },
      {
        lineNameUI = "BasicSettingsStartSettingBoxBodyPlayerLimitTitleName",
        nameId = 6149
      },
      {
        lineNameUI = "BasicSettingsStartSettingBoxBodyNeedPlayerTitleName",
        nameId = 6211
      },
      {
        lineNameUI = "BasicSettingsStartSettingBoxBodyNeedStartTitleName",
        nameId = 6152
      },
      {
        lineNameUI = "BasicSettingsStartSettingBoxBodyCountdownTitleName",
        nameId = 1344
      },
      {
        lineNameUI = "BasicSettingsGameGoalBoxBodyGameTimeTitleName",
        nameId = 6157
      },
      {
        lineNameUI = "BasicSettingsGameGoalBoxBodyPointTitleName",
        nameId = 6164
      },
      {
        lineNameUI = "BasicSettingsGameGoalBoxBodyAimPointTitleName",
        nameId = 6168
      },
      {
        lineNameUI = "BasicSettingsGameGoalBoxBodyResetTitleName",
        nameId = 6171
      },
      {
        lineNameUI = "BasicSettingsTeamSettingBoxBodyTeamTitleName",
        nameId = 6173
      },
      {
        lineNameUI = "BasicSettingsTeamSettingBoxBodyModeTitleName",
        nameId = 6175
      },
      {
        lineNameUI = "BasicSettingsDisplaySettingBoxBodyWatchTitleName",
        nameId = 6179
      },
      {
        lineNameUI = "BasicSettingsDisplaySettingBoxBodyMapShowTitleName",
        nameId = 6186
      },
      {
        lineNameUI = "BasicSettingsDisplaySettingBoxBodyNameShowTitleName",
        nameId = 6189
      },
      {
        lineNameUI = "BasicSettingsDisplaySettingBoxBodyHeartTitleName",
        nameId = 6194
      },
      {
        lineNameUI = "BasicSettingsDisplaySettingBoxBodyPandTTitleName",
        nameId = 6196
      },
      {
        lineNameUI = "BasicSettingsDisplaySettingBoxBodyStartTitleName",
        nameId = 6197
      },
      {
        lineNameUI = "BasicSettingsOtherSettingBoxBodyMusicTitleName",
        nameId = 6198
      },
      {
        lineNameUI = "BasicSettingsOtherSettingBoxBodyDieTitleName",
        nameId = 6199
      },
      {
        lineNameUI = "BasicSettingsOtherSettingBoxBodyLifeTitleName",
        nameId = 6331
      },
      {
        lineNameUI = "BasicSettingsOtherSettingBoxBodyReliveTitleName",
        nameId = 6210
      }
    }
  }
  self.data.exampleData = {}
  self.data.exampleData.titles = nil
  self.data.exampleData.selectType = self.define.selectTypeEnum.none
  self.data.exampleData.selectTimes = 0
end

function BasicSettingsModel:GetSelectType()
  return self.data.exampleData.selectType
end

function BasicSettingsModel:SetSelectType(selectType)
  self.data.exampleData.selectType = selectType
end

function BasicSettingsModel:GetSelectTimes()
  return self.data.exampleData.selectTimes
end

function BasicSettingsModel:SetSelectTimes(selectTimes)
  self.data.exampleData.selectTimes = selectTimes
end

function BasicSettingsModel:GetTitles()
  return self.data.exampleData.titles
end

function BasicSettingsModel:SetTitles(titles)
  self.data.exampleData.titles = titles
end

function BasicSettingsModel:GetLeftTabsInfo()
  return self.data.settings.tabsInfo
end

function BasicSettingsModel:GetSelectTabIndex()
  return self.data.settings.selectTabIndex
end

function BasicSettingsModel:SetSelectTabIndex(index)
  self.data.settings.selectTabIndex = index
end

function BasicSettingsModel:GetLeftTabBtns()
  return self.data.settings.tabBtns
end

function BasicSettingsModel:GetSwitchBtnsNum()
  if self.data and self.data.settings and self.data.settings.SwitchBtns then
    return #self.data.settings.SwitchBtns
  end
  return 0
end

function BasicSettingsModel:GetSwitchBtns()
  return self.data.settings.SwitchBtns
end

function BasicSettingsModel:GetSwitchBtnWihtIndex(index)
  return self.data.settings.SwitchBtns[index]
end

function BasicSettingsModel:SetSwitchBtnsCallback(ruleId, callback)
  for i = 1, #self.data.settings.SwitchBtns do
    local switchBtnInfo = self.data.settings.SwitchBtns[i]
    if switchBtnInfo.ruleId == ruleId then
      switchBtnInfo.callback = callback
      break
    end
  end
end

function BasicSettingsModel:GetLinesData()
  return self.data.settings.Lines
end

function BasicSettingsModel:GetSlidersData()
  return self.data.settings.Sliders
end

function BasicSettingsModel:GetTickBtnsData()
  return self.data.settings.TickBtns
end
