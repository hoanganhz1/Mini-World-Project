local BiomeConfigList = {}
local biomeDef = {
  seed = 2021,
  rangeX = 16,
  rangeZ = 16,
  probGen = 1000,
  shapemap = "",
  step = 4,
  startpos = 1000,
  interval = 3,
  highInterpolationType = 0
}
table.insert(BiomeConfigList, {
  active = true,
  genmode = 1,
  biomeid = BIOME_ICE_PLAINS,
  rangeX = 32,
  rangeZ = 32,
  seed = 2048,
  shapemap = "BiomeRegionShapeMapIceBreg",
  step = 4,
  highInterpolationType = 1,
  iceGenProb = 3,
  mountainRangeX = 32,
  mountainRangeZ = 32,
  mainPeakRadius = 1,
  mainPeakAwayFromMainPeakRangeMax = 4,
  mainPeakAwayFromMainPeakRangeMin = 3,
  peakParaBolaFactor = 0.1,
  secondDaryPeakMinNum = 1,
  secondDaryPeakMaxNum = 2,
  secondDaryPeakRadius = 2,
  secondDaryPeakNoiceHigh = 0.075,
  secondDaryPeakAway = 4,
  mountainMiddleRange = 12,
  mountainSecondMiddleRange = 8,
  mountainSmallContinous = 1,
  mountainAnglesLarge = {60, 70},
  mountainAnglesSmall = {60, 70},
  mountainLenMin = 80,
  mountainLenMax = 100,
  mountainDropHeight = -0.9,
  mountainFarestHalfWidthMin = 5,
  mountainFarestHalfWidthMax = 8,
  mountainNearestHalfWidthMin = 9,
  mountainNearestHalfWidthMax = 9,
  mountainBezierControlPoints = {
    {
      196,
      200,
      65,
      149,
      60,
      211,
      0,
      0,
      187,
      252,
      65,
      35,
      84,
      119
    },
    {
      260,
      200,
      27,
      179,
      63,
      193,
      0,
      22,
      75,
      297,
      119,
      175,
      5,
      0
    },
    {
      300,
      200,
      28,
      118,
      210,
      195,
      0,
      48,
      166,
      0,
      273,
      137,
      19,
      82
    },
    {
      247,
      200,
      30,
      178,
      2,
      264,
      125,
      0,
      30,
      0,
      300,
      224,
      3,
      66
    },
    {
      283,
      200,
      37,
      182,
      89,
      55,
      154,
      94,
      178,
      156,
      179,
      65,
      200,
      0
    },
    {
      249,
      200,
      109,
      136,
      0,
      132,
      68,
      0,
      262,
      151,
      74,
      47,
      222,
      16
    },
    {
      300,
      200,
      98,
      145,
      31,
      69,
      108,
      204,
      78,
      1,
      202,
      220,
      210,
      24
    }
  },
  mountainHighBezierControlPoints = {
    {
      300,
      0,
      64,
      0,
      83,
      66,
      154,
      52,
      57,
      0,
      200,
      51
    },
    {
      300,
      0,
      106,
      0,
      162,
      50,
      204,
      68,
      224,
      0
    }
  },
  mountainExtendBezierControlPoints = {
    {
      300,
      179,
      151,
      140,
      0,
      0,
      300,
      217,
      0,
      49
    }
  },
  mountainPeakAngles = {30, 50},
  mountainPeakLenRandMax = 8,
  mountainSecondPeakLenRandMax = 4,
  mountainStartHeight = 0,
  mountainCoverHeight = 0.6,
  mountainNoiseFrequency = 0.1,
  mountainNoiseAmplitude = 1,
  mountainNoiseLacunarity = 2,
  mountainNoisePersistence = 0.8,
  mountainNoiseOverLayTime = 4,
  mountainNoiceHigh = 0.18,
  mountainPeakNoiseFrequency = 0.5,
  mountainPeakNoiseAmplitude = 2,
  mountainPeakNoiseLacunarity = 0.5,
  mountainPeakNoisePersistence = 0.5,
  mountainPeakNoiseOverLayTime = 4,
  mainPeakNoiceHigh = 0.25,
  mountainCurveAmplitude = 15,
  mountainHalfPeriodMinFactor = 0.6,
  mountainHalfPeriodMaxFactor = 2,
  mountainPeakAxiesAccuracy = 3,
  mountainPeakHeighNeedNoisy = -1.975,
  iceAltarGenPro = 100,
  mountainDropHeightIceAltar = 0,
  iceAltarRange = 2,
  antreCreateParam = {
    cavernFillStartPercentage = 1.05,
    cavernIrregularityFactor = 0.15,
    passageData = {
      passageRandomProbability = 200,
      Bottom = {
        {
          31,
          0,
          750
        },
        {
          32,
          750,
          1500
        },
        {
          150009,
          1500,
          2500
        },
        {
          110,
          2500,
          3500
        },
        {
          763,
          3500,
          4500
        },
        {
          150012,
          4500,
          5500
        }
      },
      Top = {
        {
          31,
          0,
          3500
        },
        {
          32,
          3500,
          8000
        }
      }
    },
    stoneCavernData = {
      cavernRandomProbability = 1000,
      cavernWallProbability = 1000,
      Bottom = {
        {
          31,
          0,
          750
        },
        {
          32,
          750,
          1500
        },
        {
          150009,
          1500,
          2500
        },
        {
          110,
          2500,
          3500
        },
        {
          763,
          3500,
          4500
        },
        {
          150012,
          4500,
          5500
        }
      },
      Top = {
        {
          31,
          0,
          3500
        },
        {
          32,
          3500,
          8000
        }
      },
      Wall = {
        {
          34,
          0,
          6000
        },
        {
          402,
          6000,
          6500
        }
      }
    },
    spaceCavernData = {
      cavernRandomProbability = 1000,
      cavernWallProbability = 1000,
      Bottom = {
        {
          31,
          0,
          1500
        },
        {
          32,
          1500,
          3000
        },
        {
          110,
          3000,
          4000
        },
        {
          763,
          4000,
          5000
        },
        {
          150012,
          5000,
          6500
        }
      },
      Top = {
        {
          31,
          0,
          3500
        },
        {
          32,
          3500,
          8000
        }
      },
      Wall = {
        {
          34,
          0,
          3000
        },
        {
          402,
          3000,
          4500
        }
      }
    },
    hotspringCavernData = {
      cavernRandomProbability = 1000,
      cavernWallProbability = 1000,
      Bottom = {
        {
          31,
          0,
          2000
        },
        {
          32,
          2000,
          4000
        }
      },
      Top = {
        {
          31,
          0,
          3500
        },
        {
          32,
          3500,
          8000
        }
      },
      Wall = {
        {
          34,
          0,
          0
        }
      }
    },
    MainBigCavernData = {
      cavernRandomProbability = 1000,
      cavernWallProbability = 1000,
      Bottom = {
        {
          31,
          0,
          550
        },
        {
          32,
          550,
          1000
        },
        {
          150009,
          1000,
          1250
        },
        {
          110,
          1250,
          2500
        },
        {
          763,
          2500,
          3500
        },
        {
          150012,
          3500,
          8000
        }
      },
      Top = {
        {
          31,
          0,
          2500
        },
        {
          32,
          2500,
          8000
        }
      },
      Wall = {
        {
          34,
          0,
          2000
        },
        {
          402,
          2000,
          3500
        }
      }
    }
  }
})
table.insert(BiomeConfigList, {
  active = true,
  biomeid = BIOME_VOLCANO,
  seed = 2048,
  rangeX = 32,
  rangeZ = 32,
  probGen = 10,
  shapemap = "BiomeRegionShapeMapVolcano",
  startpos = 30,
  interval = 2,
  ventCoreR = 8,
  ventR = 38,
  ventParabolaNum = 12,
  ventParabolaCurvature = 0.7,
  ventFlatness = 1,
  ventNoiceHigh = 0.075,
  ventCoreActiveHigh = 0.8,
  mountainSpaceSize = 4,
  mountainAnglesLarge = {75, 270},
  mountainAnglesSmall = {15, 30},
  mountainSmallContinous = 1,
  mountainOffsetByCenter = 5,
  mountainLenMin = 50,
  mountainLenMax = 80,
  mountainDropHeight = -0.9,
  mountainFarestHalfWidthMin = 4,
  mountainFarestHalfWidthMax = 8,
  mountainNearestHalfWidthMin = 12,
  mountainNearestHalfWidthMax = 18,
  mountainNoiceHigh = 0.08,
  ventMountainBlendFactor = 0.25,
  ventMountainBlentHigh = 0.3,
  riverMapSize = 12,
  riverMapComplexity = 100,
  riverContinuous = 50,
  riverBreakageProc1 = 10,
  riverBreakageProc2 = 20,
  VolcanoAltarProb = 0,
  VolcanoAltarOffset = {
    -3,
    -20,
    -3
  },
  VolcanoAltarBlockKey = 0,
  VolcanoAltarBlockDig = 206,
  MOB3881_SpawnHeightLimit = 40,
  MOB3881_SpawnUndergroundDepth = {3, 10},
  magmaTrailLen = {18, 22},
  magmaTrailInitialWidth = {1.5, 2.5},
  magmaTrailWidthIncrement = {0.1, 0.5},
  magmaTrailWidthLimit = {1, 5},
  magmaTrailGenPreb_Mountain = 0,
  magmaTrailGenCount_Mountain = 1,
  magmaTrailLimitMinY_Mountain = 0,
  magmaTrailGenPreb_Volcano = 3,
  magmaTrailGenCount_Volcano = 8,
  magmaTrailLimitMinY_Volcano = 50
})
table.insert(BiomeConfigList, {
  active = true,
  biomeid = BIOME_AIR_PLAINS_H,
  generatePercent = 65,
  loopTimes = 3,
  shrineRange = 320,
  cloudProbability = 90,
  highCloudProb = 60,
  highCloudHeight = {1, 8},
  lowCloudProb = 60,
  lowCloudHeight = {1, 8},
  rosyCloudProb = 5,
  waterProb = 10
})
table.insert(BiomeConfigList, {
  active = true,
  biomeid = BIOME_DESERT_OASIS,
  interval = 4,
  rate = 0.6
})
table.insert(BiomeConfigList, {
  active = true,
  biomeid = BIOME_DESERT_LAKE,
  edgeThickness = 4
})
table.insert(BiomeConfigList, {
  active = true,
  biomeid = BIOME_DEEPOCEAN,
  edgeThickness = 1,
  rate = 0.7,
  island_rate = 0.5,
  island_thickness = 3,
  island_shore_thickness = 2,
  island_interval = 10
})
table.insert(BiomeConfigList, {
  active = true,
  biomeid = BIOME_ICE_PLAINS_FRIZEB_LAKE,
  random = 1
})
table.insert(BiomeConfigList, {
  active = true,
  biomeid = BIOME_ICE_PLAINS_CONIFEROUS_FOREST,
  minFactor = 1,
  maxFactor = 2
})

function GetCustomBiomeCount()
  return #BiomeConfigList
end

function GetCustomBiomeConfig(idx)
  local cfg = BiomeConfigList[idx]
  if not cfg or not cfg.active then
    return ""
  end
  local data = copy_table(cfg)
  for k, v in pairs(biomeDef) do
    if data[k] == nil then
      data[k] = v
    end
  end
  local ok, json = pcall(JSON.encode, JSON, data)
  if not ok then
    return ""
  end
  if string.len(json) > 4095 then
    print("ERROR! Custom Biome Config -> json is too long!")
    return ""
  end
  return json
end

local DebugBiomeCmdBiomeColor = {
  [8] = {
    170,
    255,
    255
  }
}

function GetDebugBiomeCmdConfig(i)
  if DebugBiomeCmdBiomeColor[i] then
    return DebugBiomeCmdBiomeColor[i][1], DebugBiomeCmdBiomeColor[i][2], DebugBiomeCmdBiomeColor[i][3]
  end
  return 0, 0, 0
end
