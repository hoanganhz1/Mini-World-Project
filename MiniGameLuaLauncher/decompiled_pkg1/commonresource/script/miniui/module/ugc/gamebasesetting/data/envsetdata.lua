local MapEnvSet = {
  curSkyTemplateIdx = 1,
  curPostProcessTemplateIdx = 1,
  TimePassing = 1
}
local defParticle = {}
local SkyTemplate = {
  [1] = {
    iconPath = "ui://ugc_resourcesidebar/icon_skyTemp_def",
    Name = GetS(301257),
    TemplateIdx = 1,
    Enable = false,
    SkyTex = {},
    SunTex = {},
    MoonTex = {},
    TimeNode = {
      [1] = {
        Sky = {
          TopColor = {
            r = 36,
            g = 114,
            b = 250
          },
          MidColor = {
            r = 255,
            g = 119,
            b = 0
          },
          BottomColor = {
            r = 255,
            g = 109,
            b = 0
          },
          SkyLightColor = {
            r = 157,
            g = 89,
            b = 72
          },
          AmbientColor = {
            r = 11,
            g = 29,
            b = 52
          }
        },
        Sun = {
          Color = {
            r = 227,
            g = 159,
            b = 124
          },
          Width = 1
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.5},
        Fog = {
          Enable = false,
          Color = {
            r = 255,
            g = 109,
            b = 0
          },
          RangeStart = 10,
          RangeEnd = 32
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            r = 248,
            g = 124,
            b = 6
          }
        }
      },
      [2] = {
        Sky = {
          TopColor = {
            r = 0,
            g = 131,
            b = 255
          },
          MidColor = {
            r = 165,
            g = 211,
            b = 255
          },
          BottomColor = {
            r = 177,
            g = 227,
            b = 255
          },
          SkyLightColor = {
            r = 221,
            g = 200,
            b = 156
          },
          AmbientColor = {
            r = 40,
            g = 33,
            b = 72
          }
        },
        Sun = {
          Color = {
            r = 189,
            g = 197,
            b = 248
          },
          Width = 1
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          Enable = false,
          Color = {
            r = 177,
            g = 227,
            b = 255
          },
          RangeStart = 10,
          RangeEnd = 32
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            r = 140,
            g = 140,
            b = 140
          }
        }
      },
      [3] = {
        Sky = {
          TopColor = {
            r = 39,
            g = 112,
            b = 255
          },
          MidColor = {
            r = 165,
            g = 210,
            b = 255
          },
          BottomColor = {
            r = 177,
            g = 226,
            b = 255
          },
          SkyLightColor = {
            r = 253,
            g = 253,
            b = 224
          },
          AmbientColor = {
            r = 26,
            g = 23,
            b = 54
          }
        },
        Sun = {
          Color = {
            r = 215,
            g = 216,
            b = 217
          },
          Width = 1
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          Enable = false,
          Color = {
            r = 177,
            g = 226,
            b = 255
          },
          RangeStart = 10,
          RangeEnd = 32
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            r = 134,
            g = 134,
            b = 134
          }
        }
      },
      [4] = {
        Sky = {
          TopColor = {
            r = 39,
            g = 112,
            b = 255
          },
          MidColor = {
            r = 165,
            g = 211,
            b = 255
          },
          BottomColor = {
            r = 177,
            g = 226,
            b = 255
          },
          SkyLightColor = {
            r = 239,
            g = 217,
            b = 175
          },
          AmbientColor = {
            r = 18,
            g = 16,
            b = 20
          }
        },
        Sun = {
          Color = {
            r = 249,
            g = 199,
            b = 147
          },
          Width = 1
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          Enable = false,
          Color = {
            r = 177,
            g = 226,
            b = 255
          },
          RangeStart = 10,
          RangeEnd = 32
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            r = 140,
            g = 140,
            b = 140
          }
        }
      },
      [5] = {
        Sky = {
          TopColor = {
            r = 0,
            g = 93,
            b = 255
          },
          MidColor = {
            r = 255,
            g = 163,
            b = 0
          },
          BottomColor = {
            r = 254,
            g = 128,
            b = 50
          },
          SkyLightColor = {
            r = 218,
            g = 179,
            b = 144
          },
          AmbientColor = {
            r = 31,
            g = 28,
            b = 54
          }
        },
        Sun = {
          Color = {
            r = 203,
            g = 121,
            b = 99
          },
          Width = 1
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.5},
        Fog = {
          Enable = false,
          Color = {
            r = 254,
            g = 128,
            b = 50
          },
          RangeStart = 10,
          RangeEnd = 32
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            r = 248,
            g = 124,
            b = 6
          }
        }
      },
      [6] = {
        Sky = {
          TopColor = {
            r = 0,
            g = 19,
            b = 94
          },
          MidColor = {
            r = 19,
            g = 42,
            b = 142
          },
          BottomColor = {
            r = 0,
            g = 1,
            b = 36
          },
          SkyLightColor = {
            r = 131,
            g = 120,
            b = 171
          },
          AmbientColor = {
            r = 33,
            g = 34,
            b = 64
          }
        },
        Sun = {
          Color = {
            r = 53,
            g = 70,
            b = 112
          },
          Width = 1
        },
        Moon = {
          Color = {
            r = 102,
            g = 138,
            b = 231
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          Enable = false,
          Color = {
            r = 0,
            g = 1,
            b = 36
          },
          RangeStart = 10,
          RangeEnd = 32
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            r = 26,
            g = 26,
            b = 26
          }
        }
      },
      [7] = {
        Sky = {
          TopColor = {
            r = 0,
            g = 6,
            b = 29
          },
          MidColor = {
            r = 19,
            g = 42,
            b = 142
          },
          BottomColor = {
            r = 0,
            g = 2,
            b = 41
          },
          SkyLightColor = {
            r = 30,
            g = 99,
            b = 166
          },
          AmbientColor = {
            r = 19,
            g = 17,
            b = 60
          }
        },
        Sun = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Moon = {
          Color = {
            r = 127,
            g = 165,
            b = 205
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          Enable = false,
          Color = {
            r = 0,
            g = 2,
            b = 41
          },
          RangeStart = 10,
          RangeEnd = 32
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            r = 21,
            g = 21,
            b = 21
          }
        }
      },
      [8] = {
        Sky = {
          TopColor = {
            r = 0,
            g = 19,
            b = 89
          },
          MidColor = {
            r = 19,
            g = 42,
            b = 142
          },
          BottomColor = {
            r = 0,
            g = 1,
            b = 37
          },
          SkyLightColor = {
            r = 68,
            g = 77,
            b = 91
          },
          AmbientColor = {
            r = 39,
            g = 37,
            b = 63
          }
        },
        Sun = {
          Color = {
            r = 125,
            g = 60,
            b = 244
          },
          Width = 1
        },
        Moon = {
          Color = {
            r = 129,
            g = 115,
            b = 150
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          Enable = false,
          Color = {
            r = 0,
            g = 1,
            b = 37
          },
          RangeStart = 10,
          RangeEnd = 32
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            r = 22,
            g = 22,
            b = 22
          }
        }
      }
    }
  },
  [2] = {
    iconPath = "ui://ugc_resourcesidebar/icon_skyTemp_cartoon",
    Name = GetS(301269),
    TemplateIdx = 2,
    SkyTex = {
      idx = 3,
      path = "ugcenv/sky1.png"
    },
    SunTex = {idx = 0, path = ""},
    MoonTex = {idx = 0, path = ""},
    TimeNode = {
      [1] = {
        Sun = {
          Color = {
            b = 163,
            g = 236,
            r = 255
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 178,
            g = 160,
            r = 44
          },
          SkyLightColor = {
            b = 255,
            g = 207,
            r = 63
          },
          BottomColor = {
            b = 170,
            g = 255,
            r = 235
          },
          AmbientColor = {
            b = 122,
            g = 87,
            r = 17
          },
          TopColor = {
            b = 160,
            g = 99,
            r = 0
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.5},
        Fog = {
          RangeEnd = 32,
          Enable = false,
          Color = {
            b = 0,
            g = 109,
            r = 255
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            b = 86,
            g = 240,
            r = 255
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      },
      [2] = {
        Sun = {
          Color = {
            r = 189,
            g = 197,
            b = 248
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 188,
            g = 249,
            r = 255
          },
          SkyLightColor = {
            b = 255,
            g = 241,
            r = 201
          },
          BottomColor = {
            b = 201,
            g = 240,
            r = 255
          },
          AmbientColor = {
            b = 130,
            g = 104,
            r = 112
          },
          TopColor = {
            b = 255,
            g = 250,
            r = 0
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          RangeEnd = 32,
          Enable = false,
          Color = {
            r = 177,
            g = 227,
            b = 255
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            r = 140,
            g = 140,
            b = 140
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      },
      [3] = {
        Sun = {
          Color = {
            r = 215,
            g = 216,
            b = 217
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 255,
            g = 237,
            r = 0
          },
          SkyLightColor = {
            b = 255,
            g = 249,
            r = 214
          },
          BottomColor = {
            b = 242,
            g = 252,
            r = 255
          },
          AmbientColor = {
            b = 193,
            g = 193,
            r = 193
          },
          TopColor = {
            b = 255,
            g = 97,
            r = 0
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          RangeEnd = 32,
          Enable = false,
          Color = {
            r = 177,
            g = 226,
            b = 255
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            r = 134,
            g = 134,
            b = 134
          },
          Density = 24,
          Height = 20,
          Speed = 1
        }
      },
      [4] = {
        Sun = {
          Color = {
            r = 249,
            g = 199,
            b = 147
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 255,
            g = 165,
            r = 196
          },
          SkyLightColor = {
            b = 232,
            g = 144,
            r = 104
          },
          BottomColor = {
            b = 255,
            g = 246,
            r = 244
          },
          AmbientColor = {
            b = 175,
            g = 167,
            r = 167
          },
          TopColor = {
            r = 39,
            g = 112,
            b = 255
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          RangeEnd = 32,
          Enable = false,
          Color = {
            r = 177,
            g = 226,
            b = 255
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            r = 140,
            g = 140,
            b = 140
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      },
      [5] = {
        Sun = {
          Color = {
            r = 203,
            g = 121,
            b = 99
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 255,
            g = 84,
            r = 212
          },
          SkyLightColor = {
            b = 132,
            g = 132,
            r = 132
          },
          BottomColor = {
            b = 255,
            g = 249,
            r = 254
          },
          AmbientColor = {
            b = 109,
            g = 88,
            r = 99
          },
          TopColor = {
            r = 0,
            g = 93,
            b = 255
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.5},
        Fog = {
          RangeEnd = 32,
          Enable = false,
          Color = {
            r = 254,
            g = 128,
            b = 50
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            r = 248,
            g = 124,
            b = 6
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      },
      [6] = {
        Sun = {
          Color = {
            r = 53,
            g = 70,
            b = 112
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 242,
            g = 53,
            r = 132
          },
          SkyLightColor = {
            b = 132,
            g = 80,
            r = 90
          },
          BottomColor = {
            b = 204,
            g = 32,
            r = 118
          },
          AmbientColor = {
            b = 191,
            g = 80,
            r = 96
          },
          TopColor = {
            b = 127,
            g = 27,
            r = 0
          }
        },
        Moon = {
          Color = {
            r = 102,
            g = 138,
            b = 231
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          RangeEnd = 32,
          Enable = false,
          Color = {
            r = 0,
            g = 1,
            b = 36
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            r = 26,
            g = 26,
            b = 26
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      },
      [7] = {
        Sun = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 191,
            g = 0,
            r = 50
          },
          SkyLightColor = {
            b = 160,
            g = 59,
            r = 72
          },
          BottomColor = {
            b = 94,
            g = 4,
            r = 0
          },
          AmbientColor = {
            b = 165,
            g = 41,
            r = 76
          },
          TopColor = {
            b = 201,
            g = 30,
            r = 118
          }
        },
        Moon = {
          Color = {
            r = 127,
            g = 165,
            b = 205
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          RangeEnd = 32,
          Enable = false,
          Color = {
            r = 0,
            g = 2,
            b = 41
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            r = 21,
            g = 21,
            b = 21
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      },
      [8] = {
        Sun = {
          Color = {
            r = 125,
            g = 60,
            b = 244
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            r = 19,
            g = 42,
            b = 142
          },
          SkyLightColor = {
            b = 153,
            g = 59,
            r = 4
          },
          BottomColor = {
            b = 160,
            g = 142,
            r = 3
          },
          AmbientColor = {
            b = 109,
            g = 60,
            r = 62
          },
          TopColor = {
            r = 0,
            g = 19,
            b = 89
          }
        },
        Moon = {
          Color = {
            r = 129,
            g = 115,
            b = 150
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          RangeEnd = 32,
          Enable = false,
          Color = {
            r = 0,
            g = 1,
            b = 37
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            r = 22,
            g = 22,
            b = 22
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      }
    }
  },
  [3] = {
    iconPath = "ui://ugc_resourcesidebar/icon_skyTemp_nature",
    Name = GetS(301270),
    TemplateIdx = 3,
    SkyTex = {idx = 0, path = ""},
    SunTex = {idx = 0, path = ""},
    MoonTex = {idx = 0, path = ""},
    TimeNode = {
      [1] = {
        Sun = {
          Color = {
            b = 160,
            g = 240,
            r = 255
          },
          Width = 0.63218392431736
        },
        Sky = {
          MidColor = {
            b = 187,
            g = 237,
            r = 236
          },
          SkyLightColor = {
            b = 124,
            g = 109,
            r = 62
          },
          BottomColor = {
            b = 199,
            g = 238,
            r = 249
          },
          AmbientColor = {
            b = 61,
            g = 30,
            r = 6
          },
          TopColor = {
            b = 124,
            g = 35,
            r = 13
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          Color = {
            b = 194,
            g = 240,
            r = 249
          },
          Enable = true,
          RangeEnd = 60,
          RangeStart = 14
        },
        Cloud = {
          Color = {
            b = 0,
            g = 161,
            r = 255
          },
          Speed = 1,
          Height = 21,
          Density = 2.1
        }
      },
      [2] = {
        Sun = {
          Color = {
            b = 98,
            g = 225,
            r = 229
          },
          Width = 0.51724135875702
        },
        Sky = {
          MidColor = {
            b = 255,
            g = 244,
            r = 234
          },
          SkyLightColor = {
            r = 221,
            g = 200,
            b = 156
          },
          BottomColor = {
            b = 255,
            g = 254,
            r = 226
          },
          AmbientColor = {
            b = 124,
            g = 105,
            r = 56
          },
          TopColor = {
            b = 183,
            g = 120,
            r = 18
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          Color = {
            b = 255,
            g = 250,
            r = 226
          },
          Enable = true,
          RangeEnd = 74,
          RangeStart = 38
        },
        Cloud = {
          Color = {
            b = 221,
            g = 221,
            r = 215
          },
          Speed = 2,
          Height = 33,
          Density = 4
        }
      },
      [3] = {
        Sun = {
          Color = {
            b = 255,
            g = 255,
            r = 255
          },
          Width = 0.63218392431736
        },
        Sky = {
          MidColor = {
            b = 255,
            g = 249,
            r = 206
          },
          SkyLightColor = {
            b = 255,
            g = 255,
            r = 255
          },
          BottomColor = {
            b = 255,
            g = 243,
            r = 206
          },
          AmbientColor = {
            b = 100,
            g = 173,
            r = 188
          },
          TopColor = {
            b = 255,
            g = 111,
            r = 28
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          Color = {
            b = 255,
            g = 243,
            r = 224
          },
          Enable = true,
          RangeEnd = 73,
          RangeStart = 58
        },
        Cloud = {
          Color = {
            b = 255,
            g = 255,
            r = 255
          },
          Speed = 1,
          Height = 97,
          Density = 0
        }
      },
      [4] = {
        Sun = {
          Color = {
            b = 100,
            g = 189,
            r = 244
          },
          Width = 0.59770114719868
        },
        Sky = {
          MidColor = {
            b = 196,
            g = 239,
            r = 255
          },
          SkyLightColor = {
            b = 113,
            g = 175,
            r = 196
          },
          BottomColor = {
            b = 216,
            g = 253,
            r = 255
          },
          AmbientColor = {
            b = 122,
            g = 174,
            r = 219
          },
          TopColor = {
            b = 234,
            g = 97,
            r = 18
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          Color = {
            b = 198,
            g = 252,
            r = 255
          },
          Enable = true,
          RangeEnd = 85,
          RangeStart = 71
        },
        Cloud = {
          Color = {
            b = 164,
            g = 216,
            r = 215
          },
          Speed = 1,
          Height = 33,
          Density = 13
        }
      },
      [5] = {
        Sun = {
          Color = {
            b = 81,
            g = 116,
            r = 255
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 196,
            g = 45,
            r = 138
          },
          SkyLightColor = {
            b = 63,
            g = 156,
            r = 226
          },
          BottomColor = {
            b = 89,
            g = 177,
            r = 249
          },
          AmbientColor = {
            b = 1,
            g = 35,
            r = 58
          },
          TopColor = {
            b = 255,
            g = 133,
            r = 58
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0},
        Fog = {
          Color = {
            b = 107,
            g = 173,
            r = 255
          },
          Enable = true,
          RangeEnd = 69,
          RangeStart = 37
        },
        Cloud = {
          Color = {
            b = 21,
            g = 119,
            r = 211
          },
          Speed = 1,
          Height = 17,
          Density = 26
        }
      },
      [6] = {
        Sun = {
          Color = {
            r = 53,
            g = 70,
            b = 112
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 204,
            g = 128,
            r = 77
          },
          SkyLightColor = {
            b = 204,
            g = 80,
            r = 67
          },
          BottomColor = {
            b = 165,
            g = 82,
            r = 124
          },
          AmbientColor = {
            b = 91,
            g = 50,
            r = 49
          },
          TopColor = {
            b = 109,
            g = 28,
            r = 5
          }
        },
        Moon = {
          Color = {
            b = 137,
            g = 230,
            r = 237
          },
          Width = 0.45977011322975
        },
        Star = {Density = 1},
        Fog = {
          Color = {
            b = 153,
            g = 85,
            r = 113
          },
          Enable = true,
          RangeEnd = 99,
          RangeStart = 28
        },
        Cloud = {
          Color = {
            b = 66,
            g = 66,
            r = 66
          },
          Speed = 1,
          Height = 17,
          Density = 16
        }
      },
      [7] = {
        Sun = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 142,
            g = 34,
            r = 4
          },
          SkyLightColor = {
            b = 150,
            g = 55,
            r = 20
          },
          BottomColor = {
            b = 89,
            g = 20,
            r = 23
          },
          AmbientColor = {
            b = 87,
            g = 50,
            r = 20
          },
          TopColor = {
            b = 58,
            g = 18,
            r = 7
          }
        },
        Moon = {
          Color = {
            b = 0,
            g = 0,
            r = 0
          },
          Width = 0.42528748512268
        },
        Star = {Density = 1},
        Fog = {
          Color = {
            b = 89,
            g = 20,
            r = 23
          },
          Enable = true,
          RangeEnd = 81,
          RangeStart = 39
        },
        Cloud = {
          Color = {
            b = 73,
            g = 44,
            r = 36
          },
          Speed = 1,
          Height = 17,
          Density = 0
        }
      },
      [8] = {
        Sun = {
          Color = {
            r = 125,
            g = 60,
            b = 244
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 178,
            g = 92,
            r = 0
          },
          SkyLightColor = {
            r = 0,
            g = 77,
            b = 91
          },
          BottomColor = {
            b = 86,
            g = 37,
            r = 9
          },
          AmbientColor = {
            r = 39,
            g = 37,
            b = 63
          },
          TopColor = {
            b = 81,
            g = 18,
            r = 0
          }
        },
        Moon = {
          Color = {
            b = 145,
            g = 145,
            r = 111
          },
          Width = 0.51724135875702
        },
        Star = {Density = 1},
        Fog = {
          Color = {
            b = 91,
            g = 36,
            r = 12
          },
          Enable = true,
          RangeEnd = 71,
          RangeStart = 35
        },
        Cloud = {
          Color = {
            r = 22,
            g = 22,
            b = 22
          },
          Speed = 1,
          Height = 11,
          Density = 13
        }
      }
    }
  },
  [4] = {
    iconPath = "ui://ugc_resourcesidebar/icon_skyTemp_dream",
    Name = GetS(301263),
    TemplateIdx = 4,
    SkyTex = {},
    SunTex = {
      idx = 5,
      path = "ugcenv/sun5.png"
    },
    MoonTex = {
      idx = 4,
      path = "ugcenv/moon4.png"
    },
    TimeNode = {
      [1] = {
        Sun = {
          Color = {
            b = 137,
            g = 202,
            r = 255
          },
          Width = 1.229885071516
        },
        Sky = {
          MidColor = {
            b = 226,
            g = 153,
            r = 247
          },
          SkyLightColor = {
            b = 241,
            g = 173,
            r = 255
          },
          BottomColor = {
            b = 235,
            g = 206,
            r = 255
          },
          AmbientColor = {
            b = 55,
            g = 24,
            r = 56
          },
          TopColor = {
            b = 140,
            g = 50,
            r = 98
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.5},
        Fog = {
          RangeEnd = 32,
          Enable = true,
          Color = {
            b = 233,
            g = 206,
            r = 255
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            b = 167,
            g = 184,
            r = 242
          },
          Density = 6,
          Height = 7,
          Speed = 1
        }
      },
      [2] = {
        Sun = {
          Color = {
            b = 190,
            g = 191,
            r = 247
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 193,
            g = 249,
            r = 255
          },
          SkyLightColor = {
            b = 77,
            g = 79,
            r = 155
          },
          BottomColor = {
            b = 206,
            g = 232,
            r = 255
          },
          AmbientColor = {
            b = 178,
            g = 202,
            r = 255
          },
          TopColor = {
            b = 191,
            g = 135,
            r = 255
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          RangeEnd = 66,
          Enable = true,
          Color = {
            b = 201,
            g = 231,
            r = 255
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            b = 135,
            g = 209,
            r = 255
          },
          Density = 0,
          Height = 20,
          Speed = 1
        }
      },
      [3] = {
        Sun = {
          Color = {
            b = 255,
            g = 255,
            r = 255
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 179,
            g = 124,
            r = 255
          },
          SkyLightColor = {
            b = 247,
            g = 224,
            r = 255
          },
          BottomColor = {
            b = 226,
            g = 235,
            r = 255
          },
          AmbientColor = {
            b = 193,
            g = 193,
            r = 201
          },
          TopColor = {
            b = 255,
            g = 236,
            r = 130
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          RangeEnd = 54,
          Enable = true,
          Color = {
            b = 226,
            g = 235,
            r = 255
          },
          RangeStart = 24
        },
        Cloud = {
          Color = {
            b = 235,
            g = 158,
            r = 255
          },
          Density = 25,
          Height = 28,
          Speed = 1
        }
      },
      [4] = {
        Sun = {
          Color = {
            b = 15,
            g = 140,
            r = 138
          },
          Width = 1.862068772316
        },
        Sky = {
          MidColor = {
            b = 155,
            g = 221,
            r = 255
          },
          SkyLightColor = {
            b = 255,
            g = 186,
            r = 251
          },
          BottomColor = {
            b = 237,
            g = 178,
            r = 255
          },
          AmbientColor = {
            b = 142,
            g = 171,
            r = 219
          },
          TopColor = {
            b = 255,
            g = 81,
            r = 217
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          RangeEnd = 51,
          Enable = true,
          Color = {
            b = 237,
            g = 178,
            r = 255
          },
          RangeStart = 23
        },
        Cloud = {
          Color = {
            r = 140,
            g = 140,
            b = 140
          },
          Density = 20,
          Height = 20,
          Speed = 1
        }
      },
      [5] = {
        Sun = {
          Color = {
            b = 96,
            g = 151,
            r = 247
          },
          Width = 2.1494252979755
        },
        Sky = {
          MidColor = {
            b = 255,
            g = 142,
            r = 217
          },
          SkyLightColor = {
            b = 126,
            g = 107,
            r = 219
          },
          BottomColor = {
            b = 165,
            g = 182,
            r = 255
          },
          AmbientColor = {
            b = 57,
            g = 81,
            r = 79
          },
          TopColor = {
            b = 170,
            g = 27,
            r = 103
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.5},
        Fog = {
          RangeEnd = 45,
          Enable = true,
          Color = {
            b = 163,
            g = 181,
            r = 255
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            r = 248,
            g = 124,
            b = 6
          },
          Density = 5,
          Height = 11,
          Speed = 1
        }
      },
      [6] = {
        Sun = {
          Color = {
            r = 53,
            g = 70,
            b = 112
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 221,
            g = 135,
            r = 216
          },
          SkyLightColor = {
            b = 191,
            g = 76,
            r = 116
          },
          BottomColor = {
            b = 206,
            g = 84,
            r = 176
          },
          AmbientColor = {
            b = 55,
            g = 58,
            r = 102
          },
          TopColor = {
            b = 132,
            g = 14,
            r = 32
          }
        },
        Moon = {
          Color = {
            b = 102,
            g = 199,
            r = 226
          },
          Width = 0.80459773540497
        },
        Star = {Density = 1},
        Fog = {
          RangeEnd = 48,
          Enable = true,
          Color = {
            b = 201,
            g = 84,
            r = 176
          },
          RangeStart = 13
        },
        Cloud = {
          Color = {
            b = 206,
            g = 206,
            r = 206
          },
          Density = 22,
          Height = 6,
          Speed = 1
        }
      },
      [7] = {
        Sun = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 216,
            g = 43,
            r = 153
          },
          SkyLightColor = {
            b = 52,
            g = 45,
            r = 76
          },
          BottomColor = {
            b = 107,
            g = 26,
            r = 87
          },
          AmbientColor = {
            b = 44,
            g = 63,
            r = 36
          },
          TopColor = {
            b = 114,
            g = 0,
            r = 59
          }
        },
        Moon = {
          Color = {
            b = 35,
            g = 236,
            r = 255
          },
          Width = 0.40229886770248
        },
        Star = {Density = 1},
        Fog = {
          RangeEnd = 71,
          Enable = false,
          Color = {
            b = 107,
            g = 26,
            r = 87
          },
          RangeStart = 24
        },
        Cloud = {
          Color = {
            b = 40,
            g = 39,
            r = 40
          },
          Density = 2,
          Height = 18,
          Speed = 1
        }
      },
      [8] = {
        Sun = {
          Color = {
            r = 125,
            g = 60,
            b = 244
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 175,
            g = 47,
            r = 124
          },
          SkyLightColor = {
            b = 183,
            g = 73,
            r = 141
          },
          BottomColor = {
            b = 135,
            g = 78,
            r = 129
          },
          AmbientColor = {
            b = 91,
            g = 45,
            r = 64
          },
          TopColor = {
            b = 119,
            g = 7,
            r = 57
          }
        },
        Moon = {
          Color = {
            b = 158,
            g = 103,
            r = 101
          },
          Width = 0.3678160905838
        },
        Star = {Density = 1},
        Fog = {
          RangeEnd = 32,
          Enable = true,
          Color = {
            b = 142,
            g = 75,
            r = 132
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            b = 22,
            g = 22,
            r = 22
          },
          Density = 16,
          Height = 14,
          Speed = 1
        }
      }
    }
  },
  [5] = {
    iconPath = "ui://ugc_resourcesidebar/icon_skyTemp_ice",
    Name = GetS(301264),
    TemplateIdx = 5,
    SkyTex = {idx = 0, path = ""},
    SunTex = {idx = 0, path = ""},
    MoonTex = {idx = 0, path = ""},
    TimeNode = {
      [1] = {
        Sun = {
          Color = {
            b = 0,
            g = 0,
            r = 0
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 150,
            g = 133,
            r = 51
          },
          SkyLightColor = {
            b = 104,
            g = 72,
            r = 54
          },
          BottomColor = {
            b = 173,
            g = 162,
            r = 126
          },
          AmbientColor = {
            b = 61,
            g = 44,
            r = 30
          },
          TopColor = {
            b = 147,
            g = 98,
            r = 65
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.5},
        Fog = {
          Enable = false,
          RangeEnd = 32,
          Color = {
            r = 255,
            g = 109,
            b = 0
          },
          RangeStart = 10
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            b = 102,
            g = 102,
            r = 102
          }
        }
      },
      [2] = {
        Sun = {
          Color = {
            b = 0,
            g = 0,
            r = 0
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 211,
            g = 195,
            r = 114
          },
          SkyLightColor = {
            b = 239,
            g = 164,
            r = 131
          },
          BottomColor = {
            b = 239,
            g = 220,
            r = 155
          },
          AmbientColor = {
            b = 160,
            g = 114,
            r = 83
          },
          TopColor = {
            b = 183,
            g = 126,
            r = 88
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          Enable = false,
          RangeEnd = 32,
          Color = {
            b = 239,
            g = 220,
            r = 155
          },
          RangeStart = 10
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            r = 140,
            g = 140,
            b = 140
          }
        }
      },
      [3] = {
        Sun = {
          Color = {
            b = 0,
            g = 0,
            r = 0
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 221,
            g = 212,
            r = 75
          },
          SkyLightColor = {
            b = 239,
            g = 154,
            r = 105
          },
          BottomColor = {
            b = 255,
            g = 248,
            r = 211
          },
          AmbientColor = {
            b = 234,
            g = 203,
            r = 152
          },
          TopColor = {
            b = 196,
            g = 109,
            r = 27
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          Enable = false,
          RangeEnd = 32,
          Color = {
            b = 255,
            g = 248,
            r = 211
          },
          RangeStart = 10
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            r = 134,
            g = 134,
            b = 134
          }
        }
      },
      [4] = {
        Sun = {
          Color = {
            b = 0,
            g = 0,
            r = 0
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 224,
            g = 194,
            r = 139
          },
          SkyLightColor = {
            b = 193,
            g = 116,
            r = 81
          },
          BottomColor = {
            b = 219,
            g = 211,
            r = 177
          },
          AmbientColor = {
            b = 211,
            g = 137,
            r = 91
          },
          TopColor = {
            b = 178,
            g = 55,
            r = 55
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          Enable = false,
          RangeEnd = 32,
          Color = {
            r = 177,
            g = 226,
            b = 255
          },
          RangeStart = 10
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            r = 140,
            g = 140,
            b = 140
          }
        }
      },
      [5] = {
        Sun = {
          Color = {
            b = 0,
            g = 0,
            r = 0
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 175,
            g = 144,
            r = 100
          },
          SkyLightColor = {
            b = 196,
            g = 167,
            r = 94
          },
          BottomColor = {
            b = 160,
            g = 142,
            r = 107
          },
          AmbientColor = {
            b = 132,
            g = 42,
            r = 9
          },
          TopColor = {
            b = 142,
            g = 67,
            r = 19
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.5},
        Fog = {
          Enable = false,
          RangeEnd = 32,
          Color = {
            r = 254,
            g = 128,
            b = 50
          },
          RangeStart = 10
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            b = 82,
            g = 84,
            r = 86
          }
        }
      },
      [6] = {
        Sun = {
          Color = {
            b = 0,
            g = 0,
            r = 0
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 178,
            g = 88,
            r = 66
          },
          SkyLightColor = {
            b = 198,
            g = 90,
            r = 65
          },
          BottomColor = {
            b = 124,
            g = 83,
            r = 48
          },
          AmbientColor = {
            b = 76,
            g = 47,
            r = 45
          },
          TopColor = {
            b = 94,
            g = 19,
            r = 0
          }
        },
        Moon = {
          Color = {
            b = 0,
            g = 0,
            r = 0
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          Enable = false,
          RangeEnd = 32,
          Color = {
            r = 0,
            g = 1,
            b = 36
          },
          RangeStart = 10
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            r = 26,
            g = 26,
            b = 26
          }
        }
      },
      [7] = {
        Sun = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 163,
            g = 10,
            r = 4
          },
          SkyLightColor = {
            b = 99,
            g = 55,
            r = 8
          },
          BottomColor = {
            b = 181,
            g = 132,
            r = 18
          },
          AmbientColor = {
            b = 34,
            g = 37,
            r = 25
          },
          TopColor = {
            b = 79,
            g = 17,
            r = 0
          }
        },
        Moon = {
          Color = {
            b = 0,
            g = 0,
            r = 0
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          Enable = false,
          RangeEnd = 32,
          Color = {
            r = 0,
            g = 2,
            b = 41
          },
          RangeStart = 10
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            r = 21,
            g = 21,
            b = 21
          }
        }
      },
      [8] = {
        Sun = {
          Color = {
            b = 0,
            g = 0,
            r = 0
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            r = 19,
            g = 42,
            b = 142
          },
          SkyLightColor = {
            b = 170,
            g = 63,
            r = 34
          },
          BottomColor = {
            b = 219,
            g = 181,
            r = 59
          },
          AmbientColor = {
            b = 68,
            g = 34,
            r = 30
          },
          TopColor = {
            r = 0,
            g = 19,
            b = 89
          }
        },
        Moon = {
          Color = {
            b = 0,
            g = 0,
            r = 0
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          Enable = false,
          RangeEnd = 32,
          Color = {
            r = 0,
            g = 1,
            b = 37
          },
          RangeStart = 10
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            r = 22,
            g = 22,
            b = 22
          }
        }
      }
    }
  },
  [6] = {
    iconPath = "ui://ugc_resourcesidebar/icon_skyTemp_blood",
    Name = GetS(301265),
    TemplateIdx = 6,
    SkyTex = {idx = 0, path = ""},
    SunTex = {
      idx = 2,
      path = "ugcenv/sun2.png"
    },
    MoonTex = {
      idx = 2,
      path = "ugcenv/moon2.png"
    },
    TimeNode = {
      [1] = {
        Sun = {
          Color = {
            b = 124,
            g = 167,
            r = 178
          },
          Width = 2.2068965435028
        },
        Sky = {
          MidColor = {
            b = 77,
            g = 77,
            r = 209
          },
          SkyLightColor = {
            b = 52,
            g = 52,
            r = 192
          },
          BottomColor = {
            b = 93,
            g = 93,
            r = 252
          },
          AmbientColor = {
            b = 26,
            g = 34,
            r = 76
          },
          TopColor = {
            b = 22,
            g = 22,
            r = 117
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.5},
        Fog = {
          RangeEnd = 35,
          Enable = true,
          Color = {
            b = 93,
            g = 93,
            r = 252
          },
          RangeStart = 4
        },
        Cloud = {
          Color = {
            b = 142,
            g = 142,
            r = 142
          },
          Density = 2.1,
          Height = 10,
          Speed = 1
        }
      },
      [2] = {
        Sun = {
          Color = {
            b = 91,
            g = 140,
            r = 183
          },
          Width = 2.5517240166664
        },
        Sky = {
          MidColor = {
            b = 107,
            g = 158,
            r = 255
          },
          SkyLightColor = {
            b = 43,
            g = 43,
            r = 216
          },
          BottomColor = {
            b = 74,
            g = 146,
            r = 247
          },
          AmbientColor = {
            b = 102,
            g = 102,
            r = 168
          },
          TopColor = {
            b = 71,
            g = 104,
            r = 237
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          RangeEnd = 33,
          Enable = true,
          Color = {
            b = 74,
            g = 146,
            r = 247
          },
          RangeStart = 3
        },
        Cloud = {
          Color = {
            r = 140,
            g = 140,
            b = 140
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      },
      [3] = {
        Sun = {
          Color = {
            b = 61,
            g = 216,
            r = 255
          },
          Width = 2.4942526221275
        },
        Sky = {
          MidColor = {
            b = 44,
            g = 56,
            r = 224
          },
          SkyLightColor = {
            b = 17,
            g = 17,
            r = 247
          },
          BottomColor = {
            b = 48,
            g = 91,
            r = 209
          },
          AmbientColor = {
            b = 114,
            g = 114,
            r = 160
          },
          TopColor = {
            b = 132,
            g = 181,
            r = 255
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1.0344827920198
        },
        Star = {Density = 0.001},
        Fog = {
          RangeEnd = 59,
          Enable = true,
          Color = {
            b = 48,
            g = 91,
            r = 209
          },
          RangeStart = 4
        },
        Cloud = {
          Color = {
            b = 43,
            g = 43,
            r = 43
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      },
      [4] = {
        Sun = {
          Color = {
            b = 67,
            g = 156,
            r = 219
          },
          Width = 1.9770115613937
        },
        Sky = {
          MidColor = {
            b = 124,
            g = 174,
            r = 255
          },
          SkyLightColor = {
            b = 29,
            g = 92,
            r = 186
          },
          BottomColor = {
            b = 60,
            g = 88,
            r = 232
          },
          AmbientColor = {
            b = 63,
            g = 82,
            r = 181
          },
          TopColor = {
            b = 32,
            g = 32,
            r = 216
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 0.97701147198677
        },
        Star = {Density = 0.001},
        Fog = {
          RangeEnd = 43,
          Enable = true,
          Color = {
            b = 60,
            g = 88,
            r = 232
          },
          RangeStart = 18
        },
        Cloud = {
          Color = {
            r = 140,
            g = 140,
            b = 140
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      },
      [5] = {
        Sun = {
          Color = {
            b = 84,
            g = 146,
            r = 255
          },
          Width = 1.8620690703392
        },
        Sky = {
          MidColor = {
            b = 102,
            g = 102,
            r = 255
          },
          SkyLightColor = {
            b = 32,
            g = 100,
            r = 234
          },
          BottomColor = {
            b = 28,
            g = 110,
            r = 204
          },
          AmbientColor = {
            b = 16,
            g = 16,
            r = 89
          },
          TopColor = {
            b = 0,
            g = 0,
            r = 140
          }
        },
        Moon = {
          Color = {
            b = 107,
            g = 107,
            r = 244
          },
          Width = 1
        },
        Star = {Density = 0.5},
        Fog = {
          RangeEnd = 61,
          Enable = true,
          Color = {
            b = 28,
            g = 110,
            r = 204
          },
          RangeStart = 1
        },
        Cloud = {
          Color = {
            b = 61,
            g = 61,
            r = 61
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      },
      [6] = {
        Sun = {
          Color = {
            b = 66,
            g = 44,
            r = 35
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 20,
            g = 41,
            r = 183
          },
          SkyLightColor = {
            b = 27,
            g = 27,
            r = 71
          },
          BottomColor = {
            b = 49,
            g = 88,
            r = 196
          },
          AmbientColor = {
            b = 42,
            g = 42,
            r = 117
          },
          TopColor = {
            b = 3,
            g = 3,
            r = 35
          }
        },
        Moon = {
          Color = {
            b = 0,
            g = 115,
            r = 160
          },
          Width = 1.1494252830744
        },
        Star = {Density = 1},
        Fog = {
          RangeEnd = 52,
          Enable = true,
          Color = {
            b = 49,
            g = 88,
            r = 196
          },
          RangeStart = 24
        },
        Cloud = {
          Color = {
            r = 26,
            g = 26,
            b = 26
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      },
      [7] = {
        Sun = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 5,
            g = 5,
            r = 102
          },
          SkyLightColor = {
            b = 28,
            g = 28,
            r = 140
          },
          BottomColor = {
            b = 24,
            g = 25,
            r = 100
          },
          AmbientColor = {
            b = 20,
            g = 50,
            r = 82
          },
          TopColor = {
            b = 65,
            g = 82,
            r = 168
          }
        },
        Moon = {
          Color = {
            b = 99,
            g = 99,
            r = 226
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          RangeEnd = 32,
          Enable = true,
          Color = {
            b = 24,
            g = 25,
            r = 100
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            b = 21,
            g = 21,
            r = 21
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      },
      [8] = {
        Sun = {
          Color = {
            b = 121,
            g = 121,
            r = 124
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 99,
            g = 99,
            r = 99
          },
          SkyLightColor = {
            b = 56,
            g = 56,
            r = 156
          },
          BottomColor = {
            b = 114,
            g = 114,
            r = 114
          },
          AmbientColor = {
            b = 28,
            g = 28,
            r = 28
          },
          TopColor = {
            b = 40,
            g = 40,
            r = 40
          }
        },
        Moon = {
          Color = {
            b = 173,
            g = 173,
            r = 173
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          RangeEnd = 32,
          Enable = true,
          Color = {
            b = 114,
            g = 114,
            r = 114
          },
          RangeStart = 6
        },
        Cloud = {
          Color = {
            r = 22,
            g = 22,
            b = 22
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      }
    }
  },
  [7] = {
    iconPath = "ui://ugc_resourcesidebar/icon_skyTemp_wasteland",
    Name = GetS(301267),
    TemplateIdx = 7,
    SkyTex = {},
    SunTex = {
      idx = 3,
      path = "ugcenv/sun3.png"
    },
    MoonTex = {
      idx = 3,
      path = "ugcenv/moon3.png"
    },
    TimeNode = {
      [1] = {
        Sun = {
          Color = {
            b = 120,
            g = 132,
            r = 186
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 50,
            g = 70,
            r = 91
          },
          SkyLightColor = {
            b = 51,
            g = 69,
            r = 81
          },
          BottomColor = {
            b = 102,
            g = 119,
            r = 135
          },
          AmbientColor = {
            b = 38,
            g = 45,
            r = 58
          },
          TopColor = {
            b = 13,
            g = 27,
            r = 40
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.5},
        Fog = {
          Enable = false,
          Color = {
            r = 255,
            g = 109,
            b = 0
          },
          RangeEnd = 32,
          RangeStart = 10
        },
        Cloud = {
          Density = 2.1,
          Speed = 1,
          Height = 20,
          Color = {
            b = 58,
            g = 84,
            r = 112
          }
        }
      },
      [2] = {
        Sun = {
          Color = {
            b = 44,
            g = 133,
            r = 211
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 126,
            g = 163,
            r = 204
          },
          SkyLightColor = {
            b = 77,
            g = 103,
            r = 124
          },
          BottomColor = {
            b = 87,
            g = 128,
            r = 178
          },
          AmbientColor = {
            b = 50,
            g = 73,
            r = 96
          },
          TopColor = {
            b = 148,
            g = 200,
            r = 232
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          Enable = false,
          Color = {
            r = 177,
            g = 227,
            b = 255
          },
          RangeEnd = 32,
          RangeStart = 10
        },
        Cloud = {
          Density = 2.1,
          Speed = 1,
          Height = 20,
          Color = {
            b = 58,
            g = 121,
            r = 158
          }
        }
      },
      [3] = {
        Sun = {
          Color = {
            b = 112,
            g = 192,
            r = 249
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 63,
            g = 127,
            r = 191
          },
          SkyLightColor = {
            b = 110,
            g = 174,
            r = 216
          },
          BottomColor = {
            b = 72,
            g = 120,
            r = 175
          },
          AmbientColor = {
            b = 77,
            g = 123,
            r = 160
          },
          TopColor = {
            b = 140,
            g = 206,
            r = 247
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          Enable = false,
          Color = {
            r = 177,
            g = 226,
            b = 255
          },
          RangeEnd = 32,
          RangeStart = 10
        },
        Cloud = {
          Density = 2.1,
          Speed = 1,
          Height = 20,
          Color = {
            b = 57,
            g = 128,
            r = 147
          }
        }
      },
      [4] = {
        Sun = {
          Color = {
            b = 51,
            g = 124,
            r = 234
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 124,
            g = 184,
            r = 239
          },
          SkyLightColor = {
            b = 39,
            g = 120,
            r = 196
          },
          BottomColor = {
            b = 93,
            g = 145,
            r = 193
          },
          AmbientColor = {
            b = 53,
            g = 76,
            r = 114
          },
          TopColor = {
            b = 41,
            g = 102,
            r = 178
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          Enable = false,
          Color = {
            r = 177,
            g = 226,
            b = 255
          },
          RangeEnd = 32,
          RangeStart = 10
        },
        Cloud = {
          Density = 2.1,
          Speed = 1,
          Height = 20,
          Color = {
            b = 31,
            g = 90,
            r = 124
          }
        }
      },
      [5] = {
        Sun = {
          Color = {
            b = 112,
            g = 126,
            r = 201
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 67,
            g = 130,
            r = 193
          },
          SkyLightColor = {
            b = 28,
            g = 72,
            r = 168
          },
          BottomColor = {
            b = 72,
            g = 155,
            r = 206
          },
          AmbientColor = {
            b = 10,
            g = 66,
            r = 68
          },
          TopColor = {
            b = 25,
            g = 72,
            r = 119
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.5},
        Fog = {
          Enable = false,
          Color = {
            r = 254,
            g = 128,
            b = 50
          },
          RangeEnd = 32,
          RangeStart = 10
        },
        Cloud = {
          Density = 2.1,
          Speed = 1,
          Height = 20,
          Color = {
            b = 10,
            g = 56,
            r = 119
          }
        }
      },
      [6] = {
        Sun = {
          Color = {
            r = 53,
            g = 70,
            b = 112
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 45,
            g = 77,
            r = 122
          },
          SkyLightColor = {
            b = 33,
            g = 63,
            r = 114
          },
          BottomColor = {
            b = 64,
            g = 79,
            r = 114
          },
          AmbientColor = {
            b = 12,
            g = 52,
            r = 48
          },
          TopColor = {
            b = 5,
            g = 23,
            r = 58
          }
        },
        Moon = {
          Color = {
            b = 21,
            g = 119,
            r = 211
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          Enable = false,
          Color = {
            r = 0,
            g = 1,
            b = 36
          },
          RangeEnd = 32,
          RangeStart = 10
        },
        Cloud = {
          Density = 2.1,
          Speed = 1,
          Height = 20,
          Color = {
            r = 26,
            g = 26,
            b = 26
          }
        }
      },
      [7] = {
        Sun = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 43,
            g = 56,
            r = 76
          },
          SkyLightColor = {
            b = 26,
            g = 47,
            r = 86
          },
          BottomColor = {
            b = 32,
            g = 43,
            r = 63
          },
          AmbientColor = {
            b = 10,
            g = 44,
            r = 40
          },
          TopColor = {
            b = 56,
            g = 81,
            r = 124
          }
        },
        Moon = {
          Color = {
            b = 21,
            g = 119,
            r = 211
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          Enable = false,
          Color = {
            r = 0,
            g = 2,
            b = 41
          },
          RangeEnd = 32,
          RangeStart = 10
        },
        Cloud = {
          Density = 2.1,
          Speed = 1,
          Height = 20,
          Color = {
            b = 20,
            g = 24,
            r = 43
          }
        }
      },
      [8] = {
        Sun = {
          Color = {
            b = 47,
            g = 82,
            r = 153
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 56,
            g = 63,
            r = 84
          },
          SkyLightColor = {
            b = 50,
            g = 66,
            r = 99
          },
          BottomColor = {
            b = 50,
            g = 65,
            r = 89
          },
          AmbientColor = {
            b = 32,
            g = 43,
            r = 63
          },
          TopColor = {
            b = 24,
            g = 29,
            r = 51
          }
        },
        Moon = {
          Color = {
            b = 78,
            g = 103,
            r = 114
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          Enable = false,
          Color = {
            r = 0,
            g = 1,
            b = 37
          },
          RangeEnd = 32,
          RangeStart = 10
        },
        Cloud = {
          Density = 2.1,
          Speed = 1,
          Height = 20,
          Color = {
            r = 22,
            g = 22,
            b = 22
          }
        }
      }
    }
  },
  [8] = {
    iconPath = "ui://ugc_resourcesidebar/icon_skyTemp_tech",
    Name = GetS(301268),
    TemplateIdx = 8,
    SkyTex = {idx = 0, path = ""},
    SunTex = {
      idx = 4,
      path = "ugcenv/sun4.png"
    },
    MoonTex = {
      idx = 5,
      path = "ugcenv/moon5.png"
    },
    TimeNode = {
      [1] = {
        Sun = {
          Color = {
            b = 140,
            g = 140,
            r = 140
          },
          Width = 2.2068965435028
        },
        Sky = {
          MidColor = {
            b = 173,
            g = 172,
            r = 171
          },
          SkyLightColor = {
            b = 107,
            g = 107,
            r = 107
          },
          BottomColor = {
            b = 137,
            g = 137,
            r = 137
          },
          AmbientColor = {
            r = 11,
            g = 29,
            b = 52
          },
          TopColor = {
            b = 214,
            g = 214,
            r = 214
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.5},
        Fog = {
          RangeEnd = 32,
          Enable = false,
          Color = {
            r = 255,
            g = 109,
            b = 0
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            b = 142,
            g = 142,
            r = 142
          },
          Density = 2.1,
          Height = 10,
          Speed = 1
        }
      },
      [2] = {
        Sun = {
          Color = {
            b = 86,
            g = 86,
            r = 86
          },
          Width = 2.5517240166664
        },
        Sky = {
          MidColor = {
            b = 104,
            g = 104,
            r = 104
          },
          SkyLightColor = {
            b = 168,
            g = 168,
            r = 168
          },
          BottomColor = {
            b = 109,
            g = 109,
            r = 109
          },
          AmbientColor = {
            b = 68,
            g = 48,
            r = 52
          },
          TopColor = {
            b = 214,
            g = 214,
            r = 214
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          RangeEnd = 32,
          Enable = false,
          Color = {
            r = 177,
            g = 227,
            b = 255
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            r = 140,
            g = 140,
            b = 140
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      },
      [3] = {
        Sun = {
          Color = {
            b = 76,
            g = 76,
            r = 76
          },
          Width = 2.4942526221275
        },
        Sky = {
          MidColor = {
            b = 173,
            g = 172,
            r = 171
          },
          SkyLightColor = {
            b = 242,
            g = 228,
            r = 205
          },
          BottomColor = {
            b = 137,
            g = 137,
            r = 137
          },
          AmbientColor = {
            b = 112,
            g = 96,
            r = 86
          },
          TopColor = {
            b = 214,
            g = 214,
            r = 214
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1.0344827920198
        },
        Star = {Density = 0.001},
        Fog = {
          RangeEnd = 100,
          Enable = false,
          Color = {
            r = 177,
            g = 226,
            b = 255
          },
          RangeStart = 100
        },
        Cloud = {
          Color = {
            b = 43,
            g = 43,
            r = 43
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      },
      [4] = {
        Sun = {
          Color = {
            b = 58,
            g = 58,
            r = 58
          },
          Width = 1.9770115613937
        },
        Sky = {
          MidColor = {
            b = 226,
            g = 226,
            r = 226
          },
          SkyLightColor = {
            b = 94,
            g = 94,
            r = 94
          },
          BottomColor = {
            b = 111,
            g = 111,
            r = 112
          },
          AmbientColor = {
            b = 84,
            g = 84,
            r = 84
          },
          TopColor = {
            b = 173,
            g = 173,
            r = 173
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 0.97701147198677
        },
        Star = {Density = 0.001},
        Fog = {
          RangeEnd = 32,
          Enable = false,
          Color = {
            r = 177,
            g = 226,
            b = 255
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            r = 140,
            g = 140,
            b = 140
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      },
      [5] = {
        Sun = {
          Color = {
            b = 114,
            g = 114,
            r = 114
          },
          Width = 1.8620690703392
        },
        Sky = {
          MidColor = {
            b = 137,
            g = 137,
            r = 137
          },
          SkyLightColor = {
            b = 86,
            g = 86,
            r = 86
          },
          BottomColor = {
            b = 191,
            g = 191,
            r = 191
          },
          AmbientColor = {
            b = 40,
            g = 40,
            r = 40
          },
          TopColor = {
            b = 107,
            g = 107,
            r = 107
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.5},
        Fog = {
          RangeEnd = 32,
          Enable = false,
          Color = {
            r = 254,
            g = 128,
            b = 50
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            b = 61,
            g = 61,
            r = 61
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      },
      [6] = {
        Sun = {
          Color = {
            b = 66,
            g = 44,
            r = 35
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 68,
            g = 68,
            r = 68
          },
          SkyLightColor = {
            b = 58,
            g = 58,
            r = 58
          },
          BottomColor = {
            b = 147,
            g = 147,
            r = 147
          },
          AmbientColor = {
            b = 42,
            g = 42,
            r = 48
          },
          TopColor = {
            b = 33,
            g = 33,
            r = 38
          }
        },
        Moon = {
          Color = {
            b = 221,
            g = 221,
            r = 221
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          RangeEnd = 32,
          Enable = false,
          Color = {
            r = 0,
            g = 1,
            b = 36
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            r = 26,
            g = 26,
            b = 26
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      },
      [7] = {
        Sun = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 33,
            g = 33,
            r = 33
          },
          SkyLightColor = {
            b = 89,
            g = 89,
            r = 89
          },
          BottomColor = {
            b = 48,
            g = 48,
            r = 48
          },
          AmbientColor = {
            b = 51,
            g = 51,
            r = 51
          },
          TopColor = {
            b = 145,
            g = 145,
            r = 145
          }
        },
        Moon = {
          Color = {
            b = 206,
            g = 206,
            r = 206
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          RangeEnd = 32,
          Enable = false,
          Color = {
            r = 0,
            g = 2,
            b = 41
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            b = 21,
            g = 21,
            r = 21
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      },
      [8] = {
        Sun = {
          Color = {
            b = 121,
            g = 121,
            r = 124
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 99,
            g = 99,
            r = 99
          },
          SkyLightColor = {
            b = 56,
            g = 56,
            r = 56
          },
          BottomColor = {
            b = 114,
            g = 114,
            r = 114
          },
          AmbientColor = {
            b = 28,
            g = 28,
            r = 28
          },
          TopColor = {
            b = 40,
            g = 40,
            r = 40
          }
        },
        Moon = {
          Color = {
            b = 173,
            g = 173,
            r = 173
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          RangeEnd = 32,
          Enable = false,
          Color = {
            r = 0,
            g = 1,
            b = 37
          },
          RangeStart = 10
        },
        Cloud = {
          Color = {
            r = 22,
            g = 22,
            b = 22
          },
          Density = 2.1,
          Height = 20,
          Speed = 1
        }
      }
    }
  },
  [9] = {
    iconPath = "ui://ugc_resourcesidebar/icon_skyTemp_poison",
    Name = GetS(301266),
    TemplateIdx = 9,
    SkyTex = {idx = 0, path = ""},
    SunTex = {
      idx = 3,
      path = "ugcenv/sun3.png"
    },
    MoonTex = {
      idx = 3,
      path = "ugcenv/moon3.png"
    },
    TimeNode = {
      [1] = {
        Sun = {
          Color = {
            b = 124,
            g = 226,
            r = 223
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 109,
            g = 191,
            r = 144
          },
          SkyLightColor = {
            b = 29,
            g = 91,
            r = 18
          },
          BottomColor = {
            b = 89,
            g = 178,
            r = 99
          },
          AmbientColor = {
            b = 104,
            g = 101,
            r = 38
          },
          TopColor = {
            b = 87,
            g = 145,
            r = 52
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.5},
        Fog = {
          Enable = true,
          RangeEnd = 32,
          Color = {
            b = 89,
            g = 178,
            r = 99
          },
          RangeStart = 10
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            b = 63,
            g = 170,
            r = 169
          }
        }
      },
      [2] = {
        Sun = {
          Color = {
            b = 193,
            g = 250,
            r = 255
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 156,
            g = 170,
            r = 109
          },
          SkyLightColor = {
            b = 191,
            g = 237,
            r = 142
          },
          BottomColor = {
            b = 74,
            g = 175,
            r = 43
          },
          AmbientColor = {
            b = 104,
            g = 67,
            r = 50
          },
          TopColor = {
            b = 166,
            g = 237,
            r = 220
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          Enable = true,
          RangeEnd = 34,
          Color = {
            b = 74,
            g = 175,
            r = 43
          },
          RangeStart = 18
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            r = 140,
            g = 140,
            b = 140
          }
        }
      },
      [3] = {
        Sun = {
          Color = {
            b = 181,
            g = 255,
            r = 240
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 99,
            g = 163,
            r = 57
          },
          SkyLightColor = {
            b = 255,
            g = 255,
            r = 255
          },
          BottomColor = {
            b = 34,
            g = 170,
            r = 72
          },
          AmbientColor = {
            b = 31,
            g = 130,
            r = 46
          },
          TopColor = {
            b = 118,
            g = 242,
            r = 213
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          Enable = true,
          RangeEnd = 73,
          Color = {
            b = 34,
            g = 170,
            r = 72
          },
          RangeStart = 3
        },
        Cloud = {
          Speed = 1,
          Density = 4,
          Height = 10,
          Color = {
            r = 134,
            g = 134,
            b = 134
          }
        }
      },
      [4] = {
        Sun = {
          Color = {
            r = 249,
            g = 199,
            b = 147
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 37,
            g = 140,
            r = 28
          },
          SkyLightColor = {
            b = 0,
            g = 173,
            r = 144
          },
          BottomColor = {
            b = 2,
            g = 132,
            r = 58
          },
          AmbientColor = {
            b = 11,
            g = 68,
            r = 53
          },
          TopColor = {
            b = 123,
            g = 229,
            r = 227
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.001},
        Fog = {
          Enable = true,
          RangeEnd = 40,
          Color = {
            b = 2,
            g = 132,
            r = 58
          },
          RangeStart = 12
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            b = 92,
            g = 92,
            r = 94
          }
        }
      },
      [5] = {
        Sun = {
          Color = {
            b = 10,
            g = 116,
            r = 135
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 0,
            g = 125,
            r = 150
          },
          SkyLightColor = {
            b = 1,
            g = 147,
            r = 72
          },
          BottomColor = {
            b = 0,
            g = 135,
            r = 103
          },
          AmbientColor = {
            b = 0,
            g = 51,
            r = 39
          },
          TopColor = {
            b = 59,
            g = 124,
            r = 6
          }
        },
        Moon = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Star = {Density = 0.5},
        Fog = {
          Enable = true,
          RangeEnd = 50,
          Color = {
            b = 0,
            g = 135,
            r = 103
          },
          RangeStart = 3
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            b = 86,
            g = 86,
            r = 86
          }
        }
      },
      [6] = {
        Sun = {
          Color = {
            b = 112,
            g = 70,
            r = 53
          },
          Width = 1.0000000149012
        },
        Sky = {
          MidColor = {
            b = 19,
            g = 140,
            r = 130
          },
          SkyLightColor = {
            b = 18,
            g = 81,
            r = 10
          },
          BottomColor = {
            b = 14,
            g = 94,
            r = 71
          },
          AmbientColor = {
            b = 37,
            g = 51,
            r = 6
          },
          TopColor = {
            b = 59,
            g = 81,
            r = 0
          }
        },
        Moon = {
          Color = {
            b = 103,
            g = 229,
            r = 193
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          Enable = true,
          RangeEnd = 50,
          Color = {
            b = 14,
            g = 94,
            r = 71
          },
          RangeStart = 24
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            r = 26,
            g = 26,
            b = 26
          }
        }
      },
      [7] = {
        Sun = {
          Color = {
            r = 0,
            g = 0,
            b = 0
          },
          Width = 1
        },
        Sky = {
          MidColor = {
            b = 86,
            g = 78,
            r = 4
          },
          SkyLightColor = {
            b = 46,
            g = 65,
            r = 31
          },
          BottomColor = {
            b = 51,
            g = 53,
            r = 1
          },
          AmbientColor = {
            b = 85,
            g = 94,
            r = 0
          },
          TopColor = {
            b = 39,
            g = 99,
            r = 0
          }
        },
        Moon = {
          Color = {
            b = 141,
            g = 211,
            r = 205
          },
          Width = 0.48275861889124
        },
        Star = {Density = 1},
        Fog = {
          Enable = true,
          RangeEnd = 23,
          Color = {
            b = 51,
            g = 53,
            r = 1
          },
          RangeStart = 3
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            r = 21,
            g = 21,
            b = 21
          }
        }
      },
      [8] = {
        Sun = {
          Color = {
            b = 59,
            g = 239,
            r = 65
          },
          Width = 1.1149425804615
        },
        Sky = {
          MidColor = {
            b = 153,
            g = 158,
            r = 26
          },
          SkyLightColor = {
            b = 39,
            g = 61,
            r = 0
          },
          BottomColor = {
            b = 77,
            g = 89,
            r = 8
          },
          AmbientColor = {
            b = 61,
            g = 52,
            r = 36
          },
          TopColor = {
            b = 64,
            g = 132,
            r = 0
          }
        },
        Moon = {
          Color = {
            b = 64,
            g = 160,
            r = 141
          },
          Width = 1
        },
        Star = {Density = 1},
        Fog = {
          Enable = true,
          RangeEnd = 32,
          Color = {
            b = 77,
            g = 89,
            r = 8
          },
          RangeStart = 10
        },
        Cloud = {
          Speed = 1,
          Density = 2.1,
          Height = 20,
          Color = {
            r = 22,
            g = 22,
            b = 22
          }
        }
      }
    }
  }
}
local PostProcessTemplate = {
  [1] = {
    iconPath = "ui://ugc_resourcesidebar/icon_popTemp_def",
    Name = GetS(301258),
    TemplateIdx = 1,
    ColorGrading = {
      Gain = {
        r = 255,
        g = 255,
        b = 255
      },
      Contrast = 50,
      Saturation = 50,
      LutTex = 0
    },
    Bloom = {Intensity = 0},
    Exposure = {Intensity = 50},
    Gamma = {Intensity = 50},
    Dof = {Enable = false},
    GodRay = {Intensity = 22.5}
  },
  [2] = {
    iconPath = "ui://ugc_resourcesidebar/icon_popTemp_sunday",
    Name = GetS(301276),
    TemplateIdx = 2,
    ColorGrading = {
      Gain = {
        b = 255,
        g = 255,
        r = 255
      },
      Contrast = 58,
      Saturation = 73,
      LutTex = 0
    },
    Bloom = {Intensity = 15},
    Exposure = {Intensity = 85},
    Gamma = {Intensity = 50},
    Dof = {Enable = false},
    GodRay = {Intensity = 0}
  },
  [3] = {
    iconPath = "ui://ugc_resourcesidebar/icon_popTemp_dim",
    Name = GetS(301277),
    TemplateIdx = 3,
    ColorGrading = {
      Gain = {
        b = 255,
        g = 255,
        r = 255
      },
      Contrast = 50,
      Saturation = 50,
      LutTex = 4
    },
    Bloom = {Intensity = 0},
    Exposure = {Intensity = 50},
    Gamma = {Intensity = 50},
    Dof = {Enable = false},
    GodRay = {Intensity = 0}
  },
  [4] = {
    iconPath = "ui://ugc_resourcesidebar/icon_popTemp_mountain",
    Name = GetS(301283),
    TemplateIdx = 4,
    ColorGrading = {
      Gain = {
        b = 255,
        g = 251,
        r = 135
      },
      Contrast = 53,
      Saturation = 47,
      LutTex = 0
    },
    Bloom = {Intensity = 12},
    Exposure = {Intensity = 63},
    Gamma = {Intensity = 51},
    Dof = {Enable = false},
    GodRay = {Intensity = 0}
  },
  [5] = {
    iconPath = "ui://ugc_resourcesidebar/icon_popTemp_cool",
    Name = GetS(301279),
    TemplateIdx = 5,
    ColorGrading = {
      Gain = {
        b = 239,
        g = 125,
        r = 83
      },
      Contrast = 61,
      Saturation = 39,
      LutTex = 0
    },
    Bloom = {Intensity = 9},
    Exposure = {Intensity = 100},
    Gamma = {Intensity = 73},
    Dof = {Enable = false},
    GodRay = {Intensity = 0}
  },
  [6] = {
    iconPath = "ui://ugc_resourcesidebar/icon_popTemp_blood",
    Name = GetS(301280),
    TemplateIdx = 6,
    ColorGrading = {
      Gain = {
        b = 61,
        g = 61,
        r = 255
      },
      Contrast = 82,
      Saturation = 0,
      LutTex = 0
    },
    Bloom = {Intensity = 11},
    Exposure = {Intensity = 68},
    Gamma = {Intensity = 96},
    Dof = {Enable = false},
    GodRay = {Intensity = 0}
  },
  [7] = {
    iconPath = "ui://ugc_resourcesidebar/icon_popTemp_morning",
    Name = GetS(301278),
    TemplateIdx = 7,
    ColorGrading = {
      Gain = {
        b = 103,
        g = 230,
        r = 252
      },
      Contrast = 56,
      Saturation = 56,
      LutTex = 0
    },
    Bloom = {Intensity = 14},
    Exposure = {Intensity = 72},
    Gamma = {Intensity = 53},
    Dof = {Enable = false},
    GodRay = {Intensity = 0}
  },
  [8] = {
    iconPath = "ui://ugc_resourcesidebar/icon_popTemp_old",
    Name = GetS(301281),
    TemplateIdx = 8,
    ColorGrading = {
      Gain = {
        b = 128,
        g = 134,
        r = 142
      },
      Contrast = 92,
      Saturation = 30,
      LutTex = 0
    },
    Bloom = {Intensity = 11},
    Exposure = {Intensity = 90},
    Gamma = {Intensity = 78},
    Dof = {Enable = false},
    GodRay = {Intensity = 0}
  },
  [9] = {
    iconPath = "ui://ugc_resourcesidebar/icon_popTemp_gray",
    Name = GetS(301282),
    TemplateIdx = 9,
    ColorGrading = {
      Gain = {
        b = 165,
        g = 165,
        r = 165
      },
      Contrast = 72,
      Saturation = 0,
      LutTex = 0
    },
    Bloom = {Intensity = 0},
    Exposure = {Intensity = 96},
    Gamma = {Intensity = 86},
    Dof = {Enable = false},
    GodRay = {Intensity = 0}
  }
}
local skyTexTemplate = {
  {
    iconPath = "ui://ugc_resourcesidebar/icon_sky_1",
    texPath = "ugcenv/skyCube1.png",
    isCubeTex = true
  },
  {
    iconPath = "ui://ugc_resourcesidebar/icon_sky_2",
    texPath = "ugcenv/skyCube2.png",
    isCubeTex = true
  },
  {
    iconPath = "ui://ugc_resourcesidebar/icon_sky_3",
    texPath = "ugcenv/sky1.png"
  },
  {
    iconPath = "ui://ugc_resourcesidebar/icon_sky_4",
    texPath = "ugcenv/sky2.png"
  },
  {
    iconPath = "ui://ugc_resourcesidebar/icon_sky_5",
    texPath = "ugcenv/sky3.png"
  },
  {
    iconPath = "ui://ugc_resourcesidebar/icon_sky_6",
    texPath = "ugcenv/sky5.png"
  },
  {
    iconPath = "ui://ugc_resourcesidebar/icon_sky_7",
    texPath = "ugcenv/sky6.png"
  },
  {
    iconPath = "ui://ugc_resourcesidebar/icon_sky_8",
    texPath = "ugcenv/sky7.png"
  }
}
local SunTexTemplate = {
  {
    iconPath = "ui://ugc_resourcesidebar/icon_sun_1",
    texPath = "ugcenv/sun1.png"
  },
  {
    iconPath = "ui://ugc_resourcesidebar/icon_sun_2",
    texPath = "ugcenv/sun2.png"
  },
  {
    iconPath = "ui://ugc_resourcesidebar/icon_sun_3",
    texPath = "ugcenv/sun3.png"
  },
  {
    iconPath = "ui://ugc_resourcesidebar/icon_sun_4",
    texPath = "ugcenv/sun4.png"
  },
  {
    iconPath = "ui://ugc_resourcesidebar/icon_sun_5",
    texPath = "ugcenv/sun5.png"
  }
}
local MoonTexTemplate = {
  {
    iconPath = "ui://ugc_resourcesidebar/icon_moon_1",
    texPath = "ugcenv/moon1.png"
  },
  {
    iconPath = "ui://ugc_resourcesidebar/icon_moon_2",
    texPath = "ugcenv/moon2.png"
  },
  {
    iconPath = "ui://ugc_resourcesidebar/icon_moon_3",
    texPath = "ugcenv/moon3.png"
  },
  {
    iconPath = "ui://ugc_resourcesidebar/icon_moon_4",
    texPath = "ugcenv/moon4.png"
  },
  {
    iconPath = "ui://ugc_resourcesidebar/icon_moon_5",
    texPath = "ugcenv/moon5.png"
  }
}
local LutTexDefault = {
  iconPath = "ui://ugc_resourcesidebar/icon_lut_0",
  texPath = "",
  Name = GetS(301259)
}
local LutTexTemplate = {
  {
    iconPath = "ui://ugc_resourcesidebar/icon_lut_1",
    texPath = "ugcenv/lut1.png",
    Name = GetS(301271)
  },
  {
    iconPath = "ui://ugc_resourcesidebar/icon_lut_2",
    texPath = "ugcenv/lut2.png",
    Name = GetS(301272)
  },
  {
    iconPath = "ui://ugc_resourcesidebar/icon_lut_3",
    texPath = "ugcenv/lut3.png",
    Name = GetS(301273)
  },
  {
    iconPath = "ui://ugc_resourcesidebar/icon_lut_4",
    texPath = "ugcenv/lut4.png",
    Name = GetS(301274)
  },
  {
    iconPath = "ui://ugc_resourcesidebar/icon_lut_5",
    texPath = "ugcenv/lut5.png",
    Name = GetS(301275)
  }
}
_G.EnvSetData = {
  datakey = "envSet",
  m_data = MapEnvSet,
  m_needsave = false,
  m_owid = 0,
  curTimeIx = 1,
  timeNodeTimes = {
    6,
    8,
    12,
    16,
    18,
    20,
    24,
    4
  }
}

function EnvSetData:GetSkyTemplates()
  return SkyTemplate
end

function EnvSetData.GetSkyTemplateNum()
  return #SkyTemplate
end

function EnvSetData:GetSkyTemplateIcon(templateIdx)
  if 0 < templateIdx and templateIdx <= #SkyTemplate then
    return SkyTemplate[templateIdx].iconPath
  else
    return nil
  end
end

function EnvSetData:GetSkyTemplateName(templateIdx)
  if not templateIdx then
    return nil
  end
  if self.m_data.SkyBox and self.m_data.SkyBox[templateIdx] then
    return self.m_data.SkyBox[templateIdx].Name
  elseif 0 < templateIdx and templateIdx <= #SkyTemplate then
    return SkyTemplate[templateIdx].Name
  else
    return nil
  end
end

function EnvSetData:GetSkyCurTemplateName()
  if self.curSkyBox then
    return self.curSkyBox.Name
  end
  return ""
end

function EnvSetData:SetSkyCurTemplateName(value)
  if self.curSkyBox then
    self.curSkyBox.Name = value
    self.m_needsave = true
  end
end

function EnvSetData:GetPostProcessTemplates()
  return PostProcessTemplate
end

function EnvSetData.GetPostProcessTemplateNum()
  return #PostProcessTemplate
end

function EnvSetData:GetPostProcessTemplateIcon(templateIdx)
  if 0 < templateIdx and templateIdx <= #PostProcessTemplate then
    return PostProcessTemplate[templateIdx].iconPath
  else
    return nil
  end
end

function EnvSetData:GetPostProcessTemplateName(templateIdx)
  if not templateIdx then
    return nil
  end
  if self.m_data.PostProcesss and self.m_data.PostProcesss[templateIdx] then
    return self.m_data.PostProcesss[templateIdx].Name
  elseif 0 < templateIdx and templateIdx <= #PostProcessTemplate then
    return PostProcessTemplate[templateIdx].Name
  else
    return nil
  end
end

function EnvSetData:GetPostProcessCurTemplateName()
  if self.curPostProcess then
    return self.curPostProcess.Name
  end
  return ""
end

function EnvSetData:SetPostProcessCurTemplateName(value)
  if self.curPostProcess then
    self.curPostProcess.Name = value
    self.m_needsave = true
  end
end

function EnvSetData:GetSkyTexTemplates()
  return skyTexTemplate
end

function EnvSetData:GetSunTexTemplates()
  return SunTexTemplate
end

function EnvSetData:GetMoonTexTemplates()
  return MoonTexTemplate
end

function EnvSetData:GetLutTexTemplates()
  return LutTexTemplate
end

function EnvSetData:GetLutTexDefaultTemplate()
  return LutTexDefault
end

function EnvSetData:GetSkyTexTemplateByIndex(index)
  return self:GetTexTemplate(skyTexTemplate, self:GetSkyTex(), index)
end

function EnvSetData:GetSunTexTemplateByIndex(index)
  return self:GetTexTemplate(SunTexTemplate, self:GetSunTex(), index)
end

function EnvSetData:GetMoonTexTemplateByIndex(index)
  return self:GetTexTemplate(MoonTexTemplate, self:GetMoonTex(), index)
end

function EnvSetData:GetLutTexTemplateByIndex(index)
  return self:GetTexTemplate(LutTexTemplate, self:GetPostProcesssLut(), index)
end

function EnvSetData:GetLutTexTemplateName(templateIdx)
  if not templateIdx then
    return nil
  end
  local template = self:GetLutTexTemplateByIndex(templateIdx)
  if template then
    return template.Name
  end
  return ""
end

function EnvSetData:GetTexTemplate(templates, texInfo, index)
  if index then
    if 0 < index and index <= #templates then
      return templates[index]
    end
  elseif texInfo then
    if type(texInfo) == "number" then
      return templates[texInfo]
    elseif type(texInfo) == "table" and texInfo.idx then
      return templates[texInfo.idx]
    end
  end
  return nil
end

function EnvSetData:GetTimeNodeTimes()
  return self.timeNodeTimes
end

function EnvSetData:GetTimePassing()
  return self.m_data.TimePassing
end

function EnvSetData:SetTimePassing(value)
  self.m_data.TimePassing = value
  self.m_needsave = true
end

function EnvSetData:IsSkyTemplateNotModify()
  if self.curSkyBox then
    return not self.curSkyBox.modify
  end
  return false
end

function EnvSetData:IsPostProcessTemplateNotModify()
  if self.curPostProcess then
    return not self.curPostProcess.modify
  end
  return false
end

function EnvSetData:IsDefaultSky(idx)
  if idx then
    return idx == 1
  elseif not idx and self.curSkyBox then
    return self.curSkyBox.TemplateIdx == 1
  end
  return false
end

function EnvSetData:IsCustomSky(idx)
  if idx and self.m_data.SkyBox[idx] then
    return self.m_data.SkyBox[idx].modify
  elseif not idx and self.curSkyBox then
    return self.curSkyBox.modify
  end
  return false
end

function EnvSetData:SetCustomSky()
  if self.curSkyBox then
    self.curSkyBox.modify = true
  end
  return false
end

function EnvSetData:GetSkyTemplateIdx()
  return self.m_data.curSkyTemplateIdx
end

function EnvSetData:IsCustomPostProcess(idx)
  if idx and self.m_data.PostProcesss[idx] then
    return self.m_data.PostProcesss[idx].modify
  elseif not idx and self.curPostProcess then
    return self.curPostProcess.modify
  end
  return false
end

function EnvSetData:IsDefaultPostProcess(idx)
  if idx then
    return idx == 1
  elseif not idx and self.curPostProcess then
    return self.curPostProcess.TemplateIdx == 1
  end
  return false
end

function EnvSetData:SetCustomPostProcess()
  if self.curPostProcess then
    self.curPostProcess.modify = true
  end
  return false
end

function EnvSetData:GetPostProcessTemplateIdx()
  return self.m_data.curPostProcessTemplateIdx
end

function EnvSetData:SetSkyTemplateIdx(value, disableSaveData)
  if self.m_data.SkyBox then
    if self.m_data.SkyBox[value] then
      self.curSkyBox = self.m_data.SkyBox[value]
      self.m_data.curSkyTemplateIdx = value
      if self.curSkyBox and self.curSkyBox.TimeNode then
        self.curSkyTimeNode = self.curSkyBox.TimeNode
      end
    else
      if 0 < value then
        local realI = value
        if 0 < realI and realI <= #SkyTemplate then
          self.m_data.SkyBox[value] = copy_table(SkyTemplate[realI])
        end
      end
      self.m_data.curSkyTemplateIdx = value
      if self.m_data.SkyBox[value] and self.m_data.SkyBox[value].TimeNode then
        self.curSkyTimeNode = self.m_data.SkyBox[value].TimeNode
      end
      if self.m_data.SkyBox[value] then
        self.curSkyBox = self.m_data.SkyBox[value]
      end
    end
    if not disableSaveData then
      self.m_needsave = true
    end
  end
end

function EnvSetData:RestoreSkyTemplate()
  if self.m_data.SkyBox then
    if self.m_data.curSkyTemplateIdx > 0 then
      local realI = self.m_data.curSkyTemplateIdx
      if 0 < realI and realI <= #SkyTemplate then
        self.m_data.SkyBox[self.m_data.curSkyTemplateIdx] = copy_table(SkyTemplate[realI])
      end
    end
    if self.m_data.SkyBox and self.m_data.SkyBox[self.m_data.curSkyTemplateIdx] then
      self.curSkyBox = self.m_data.SkyBox[self.m_data.curSkyTemplateIdx]
    end
    if self.curSkyBox and self.curSkyBox.TimeNode then
      self.curSkyTimeNode = self.curSkyBox.TimeNode
    end
    self.m_needsave = true
  end
end

function EnvSetData:SetPostProcessTemplateIdx(value, disableSaveData)
  if self.m_data.PostProcesss then
    if self.m_data.PostProcesss[value] then
      self.curPostProcess = self.m_data.PostProcesss[value]
      self.m_data.curPostProcessTemplateIdx = value
    else
      if 0 < value then
        local realI = value
        if 0 < realI and realI <= #PostProcessTemplate then
          self.m_data.PostProcesss[value] = copy_table(PostProcessTemplate[realI])
        end
      end
      self.m_data.curPostProcessTemplateIdx = value
      if self.m_data.PostProcesss[value] then
        self.curPostProcess = self.m_data.PostProcesss[value]
      end
    end
    if not disableSaveData then
      self.m_needsave = true
    end
  end
end

function EnvSetData:RestorePostProcessTemplate()
  if self.m_data.PostProcesss then
    if self.m_data.curPostProcessTemplateIdx > 0 then
      local realI = self.m_data.curPostProcessTemplateIdx
      if 0 < realI and realI <= #PostProcessTemplate then
        self.m_data.PostProcesss[self.m_data.curPostProcessTemplateIdx] = copy_table(PostProcessTemplate[realI])
      end
    end
    if self.m_data.PostProcesss[self.m_data.curPostProcessTemplateIdx] then
      self.curPostProcess = self.m_data.PostProcesss[self.m_data.curPostProcessTemplateIdx]
    end
    self.m_needsave = true
  end
end

function EnvSetData:GetSkyTex()
  if self.curSkyBox then
    return self.curSkyBox.SkyTex
  end
  return nil
end

function EnvSetData:SetSkyTex(value)
  if self.curSkyBox then
    self.curSkyBox.SkyTex = value
    self.m_needsave = true
  end
end

function EnvSetData:GetSunTex()
  if self.curSkyBox then
    return self.curSkyBox.SunTex
  end
  return nil
end

function EnvSetData:SetSunTex(value)
  if self.curSkyBox then
    self.curSkyBox.SunTex = value
    self.m_needsave = true
  end
end

function EnvSetData:GetMoonTex()
  if self.curSkyBox then
    return self.curSkyBox.MoonTex
  end
  return nil
end

function EnvSetData:SetMoonTex(value)
  if self.curSkyBox then
    self.curSkyBox.MoonTex = value
    self.m_needsave = true
  end
end

function EnvSetData:GetCurSkyBoxIx()
  return self.curTimeIx
end

function EnvSetData:SetCurSkyBoxIx(ix)
  self.curTimeIx = ix
end

function EnvSetData:GetSkyLightColor()
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] and self.curSkyTimeNode[self.curTimeIx].Sky then
    return self.curSkyTimeNode[self.curTimeIx].Sky.SkyLightColor
  end
  return nil
end

function EnvSetData:SetSkyLightColor(value)
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] then
    if not self.curSkyTimeNode[self.curTimeIx].Sky then
      self.curSkyTimeNode[self.curTimeIx].Sky = {}
    end
    self.curSkyTimeNode[self.curTimeIx].Sky.SkyLightColor = value
    self.m_needsave = true
  end
end

function EnvSetData:GetSkyAmbientColor()
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] and self.curSkyTimeNode[self.curTimeIx].Sky then
    return self.curSkyTimeNode[self.curTimeIx].Sky.AmbientColor
  end
  return nil
end

function EnvSetData:SetSkyAmbientColor(value)
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] then
    if not self.curSkyTimeNode[self.curTimeIx].Sky then
      self.curSkyTimeNode[self.curTimeIx].Sky = {}
    end
    self.curSkyTimeNode[self.curTimeIx].Sky.AmbientColor = value
    self.m_needsave = true
  end
end

function EnvSetData:GetSkyTopColor()
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] and self.curSkyTimeNode[self.curTimeIx].Sky then
    return self.curSkyTimeNode[self.curTimeIx].Sky.TopColor
  end
  return nil
end

function EnvSetData:SetSkyTopColor(value)
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] then
    if not self.curSkyTimeNode[self.curTimeIx].Sky then
      self.curSkyTimeNode[self.curTimeIx].Sky = {}
    end
    self.curSkyTimeNode[self.curTimeIx].Sky.TopColor = value
    self.m_needsave = true
  end
end

function EnvSetData:GetSkyMidColor()
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] and self.curSkyTimeNode[self.curTimeIx].Sky then
    return self.curSkyTimeNode[self.curTimeIx].Sky.MidColor
  end
  return nil
end

function EnvSetData:SetSkyMidColor(value)
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] then
    if not self.curSkyTimeNode[self.curTimeIx].Sky then
      self.curSkyTimeNode[self.curTimeIx].Sky = {}
    end
    self.curSkyTimeNode[self.curTimeIx].Sky.MidColor = value
    self.m_needsave = true
  end
end

function EnvSetData:GetSkyBottomColor()
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] and self.curSkyTimeNode[self.curTimeIx].Sky then
    return self.curSkyTimeNode[self.curTimeIx].Sky.BottomColor
  end
  return nil
end

function EnvSetData:SetSkyBottomColor(value)
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] then
    if not self.curSkyTimeNode[self.curTimeIx].Sky then
      self.curSkyTimeNode[self.curTimeIx].Sky = {}
    end
    self.curSkyTimeNode[self.curTimeIx].Sky.BottomColor = value
    self.m_needsave = true
  end
end

function EnvSetData:GetSkySunColor()
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] and self.curSkyTimeNode[self.curTimeIx].Sun then
    return self.curSkyTimeNode[self.curTimeIx].Sun.Color
  end
  return nil
end

function EnvSetData:SetSkySunColor(value)
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] then
    if not self.curSkyTimeNode[self.curTimeIx].Sun then
      self.curSkyTimeNode[self.curTimeIx].Sun = {}
    end
    self.curSkyTimeNode[self.curTimeIx].Sun.Color = value
    self.m_needsave = true
  end
end

function EnvSetData:GetSkySunWidth()
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] and self.curSkyTimeNode[self.curTimeIx].Sun then
    return self.curSkyTimeNode[self.curTimeIx].Sun.Width
  end
  return nil
end

function EnvSetData:SetSkySunWidth(value)
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] then
    if not self.curSkyTimeNode[self.curTimeIx].Sun then
      self.curSkyTimeNode[self.curTimeIx].Sun = {}
    end
    self.curSkyTimeNode[self.curTimeIx].Sun.Width = value
    self.m_needsave = true
  end
end

function EnvSetData:GetSkyMoonColor()
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] and self.curSkyTimeNode[self.curTimeIx].Moon then
    return self.curSkyTimeNode[self.curTimeIx].Moon.Color
  end
  return nil
end

function EnvSetData:SetSkyMoonColor(value)
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] then
    if not self.curSkyTimeNode[self.curTimeIx].Moon then
      self.curSkyTimeNode[self.curTimeIx].Moon = {}
    end
    self.curSkyTimeNode[self.curTimeIx].Moon.Color = value
    self.m_needsave = true
  end
end

function EnvSetData:GetSkyMoonWidth()
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] and self.curSkyTimeNode[self.curTimeIx].Moon then
    return self.curSkyTimeNode[self.curTimeIx].Moon.Width
  end
  return nil
end

function EnvSetData:SetSkyMoonWidth(value)
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] then
    if not self.curSkyTimeNode[self.curTimeIx].Moon then
      self.curSkyTimeNode[self.curTimeIx].Moon = {}
    end
    self.curSkyTimeNode[self.curTimeIx].Moon.Width = value
    self.m_needsave = true
  end
end

function EnvSetData:GetSkyStarDensity()
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] and self.curSkyTimeNode[self.curTimeIx].Star then
    return self.curSkyTimeNode[self.curTimeIx].Star.Density
  end
  return nil
end

function EnvSetData:SetSkyStarDensity(value)
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] then
    if not self.curSkyTimeNode[self.curTimeIx].Star then
      self.curSkyTimeNode[self.curTimeIx].Star = {}
    end
    self.curSkyTimeNode[self.curTimeIx].Star.Density = value
    self.m_needsave = true
  end
end

function EnvSetData:GetFogEnable()
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] and self.curSkyTimeNode[self.curTimeIx].Fog then
    return self.curSkyTimeNode[self.curTimeIx].Fog.Enable
  end
  return nil
end

function EnvSetData:SetFogEnable(value)
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] then
    if not self.curSkyTimeNode[self.curTimeIx].Fog then
      self.curSkyTimeNode[self.curTimeIx].Fog = {}
    end
    self.curSkyTimeNode[self.curTimeIx].Fog.Enable = value
    self.m_needsave = true
  end
end

function EnvSetData:GetFogRangeMin()
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] and self.curSkyTimeNode[self.curTimeIx].Fog then
    return self.curSkyTimeNode[self.curTimeIx].Fog.RangeStart
  end
  return nil
end

function EnvSetData:SetFogRangeMin(value)
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] then
    if not self.curSkyTimeNode[self.curTimeIx].Fog then
      self.curSkyTimeNode[self.curTimeIx].Fog = {}
    end
    self.curSkyTimeNode[self.curTimeIx].Fog.RangeStart = value
    self.m_needsave = true
  end
end

function EnvSetData:GetFogRangeMax()
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] and self.curSkyTimeNode[self.curTimeIx].Fog then
    return self.curSkyTimeNode[self.curTimeIx].Fog.RangeEnd
  end
  return nil
end

function EnvSetData:SetFogRangeMax(value)
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] then
    if not self.curSkyTimeNode[self.curTimeIx].Fog then
      self.curSkyTimeNode[self.curTimeIx].Fog = {}
    end
    self.curSkyTimeNode[self.curTimeIx].Fog.RangeEnd = value
    self.m_needsave = true
  end
end

function EnvSetData:GetFogColor()
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] and self.curSkyTimeNode[self.curTimeIx].Fog then
    return self.curSkyTimeNode[self.curTimeIx].Fog.Color
  end
  return nil
end

function EnvSetData:SetFogColor(value)
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] then
    if not self.curSkyTimeNode[self.curTimeIx].Fog then
      self.curSkyTimeNode[self.curTimeIx].Fog = {}
    end
    self.curSkyTimeNode[self.curTimeIx].Fog.Color = value
    self.m_needsave = true
  end
end

function EnvSetData:GetCloudSpeed()
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] and self.curSkyTimeNode[self.curTimeIx].Cloud then
    return self.curSkyTimeNode[self.curTimeIx].Cloud.Speed
  end
  return nil
end

function EnvSetData:SetCloudSpeed(value)
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] then
    if not self.curSkyTimeNode[self.curTimeIx].Cloud then
      self.curSkyTimeNode[self.curTimeIx].Cloud = {}
    end
    self.curSkyTimeNode[self.curTimeIx].Cloud.Speed = value
    self.m_needsave = true
  end
end

function EnvSetData:GetCloudDensity()
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] and self.curSkyTimeNode[self.curTimeIx].Cloud then
    return self.curSkyTimeNode[self.curTimeIx].Cloud.Density
  end
  return nil
end

function EnvSetData:SetCloudDensity(value)
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] then
    if not self.curSkyTimeNode[self.curTimeIx].Cloud then
      self.curSkyTimeNode[self.curTimeIx].Cloud = {}
    end
    self.curSkyTimeNode[self.curTimeIx].Cloud.Density = value
    self.m_needsave = true
  end
end

function EnvSetData:GetCloudColor()
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] and self.curSkyTimeNode[self.curTimeIx].Cloud then
    return self.curSkyTimeNode[self.curTimeIx].Cloud.Color
  end
  return nil
end

function EnvSetData:SetCloudColor(value)
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] then
    if not self.curSkyTimeNode[self.curTimeIx].Cloud then
      self.curSkyTimeNode[self.curTimeIx].Cloud = {}
    end
    self.curSkyTimeNode[self.curTimeIx].Cloud.Color = value
    self.m_needsave = true
  end
end

function EnvSetData:GetCloudHeight()
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] and self.curSkyTimeNode[self.curTimeIx].Cloud then
    return self.curSkyTimeNode[self.curTimeIx].Cloud.Height
  end
  return nil
end

function EnvSetData:SetCloudHeight(value)
  if self.curSkyTimeNode and self.curSkyTimeNode[self.curTimeIx] then
    if not self.curSkyTimeNode[self.curTimeIx].Cloud then
      self.curSkyTimeNode[self.curTimeIx].Cloud = {}
    end
    self.curSkyTimeNode[self.curTimeIx].Cloud.Height = value
    self.m_needsave = true
  end
end

function EnvSetData:GetPostProcesssGain()
  if self.curPostProcess and self.curPostProcess.ColorGrading then
    return self.curPostProcess.ColorGrading.Gain
  end
  return nil
end

function EnvSetData:SetPostProcesssGain(value)
  if self.curPostProcess then
    if not self.curPostProcess.ColorGrading then
      self.curPostProcess.ColorGrading = {}
    end
    self.curPostProcess.ColorGrading.Gain = value
    self.m_needsave = true
  end
end

function EnvSetData:GetPostProcesssContrast()
  if self.curPostProcess and self.curPostProcess.ColorGrading then
    return self.curPostProcess.ColorGrading.Contrast
  end
  return nil
end

function EnvSetData:SetPostProcesssContrast(value)
  if self.curPostProcess then
    if not self.curPostProcess.ColorGrading then
      self.curPostProcess.ColorGrading = {}
    end
    self.curPostProcess.ColorGrading.Contrast = value
    self.m_needsave = true
  end
end

function EnvSetData:GetPostProcesssSaturation()
  if self.curPostProcess and self.curPostProcess.ColorGrading then
    return self.curPostProcess.ColorGrading.Saturation
  end
  return nil
end

function EnvSetData:SetPostProcesssSaturation(value)
  if self.curPostProcess then
    if not self.curPostProcess.ColorGrading then
      self.curPostProcess.ColorGrading = {}
    end
    self.curPostProcess.ColorGrading.Saturation = value
    self.m_needsave = true
  end
end

function EnvSetData:GetPostProcesssLut()
  if self.curPostProcess and self.curPostProcess.ColorGrading then
    return self.curPostProcess.ColorGrading.LutTex
  end
  return nil
end

function EnvSetData:SetPostProcesssLut(value)
  if self.curPostProcess then
    if not self.curPostProcess.ColorGrading then
      self.curPostProcess.ColorGrading = {}
    end
    self.curPostProcess.ColorGrading.LutTex = value
    self.m_needsave = true
  end
end

function EnvSetData:GetPostProcesssBloomIntensity()
  if self.curPostProcess and self.curPostProcess.Bloom then
    return self.curPostProcess.Bloom.Intensity
  end
  return nil
end

function EnvSetData:SetPostProcesssBloomIntensity(value)
  if self.curPostProcess then
    if not self.curPostProcess.Bloom then
      self.curPostProcess.Bloom = {}
    end
    self.curPostProcess.Bloom.Intensity = value
    self.m_needsave = true
  end
end

function EnvSetData:GetPostProcesssExposureIntensity()
  if self.curPostProcess and self.curPostProcess.Exposure then
    return self.curPostProcess.Exposure.Intensity
  end
  return nil
end

function EnvSetData:SetPostProcesssExposureIntensity(value)
  if self.curPostProcess then
    if not self.curPostProcess.Exposure then
      self.curPostProcess.Exposure = {}
    end
    self.curPostProcess.Exposure.Intensity = value
    self.m_needsave = true
  end
end

function EnvSetData:GetPostProcesssGammaIntensity()
  if self.curPostProcess and self.curPostProcess.Gamma then
    return self.curPostProcess.Gamma.Intensity
  end
  return nil
end

function EnvSetData:SetPostProcesssGammaIntensity(value)
  if self.curPostProcess then
    if not self.curPostProcess.Gamma then
      self.curPostProcess.Gamma = {}
    end
    self.curPostProcess.Gamma.Intensity = value
    self.m_needsave = true
  end
end

function EnvSetData:GetPostProcesssDofEnable()
  if self.curPostProcess and self.curPostProcess.Dof then
    return self.curPostProcess.Dof.Enable
  end
  return nil
end

function EnvSetData:SetPostProcesssDofEnable(value)
  if self.curPostProcess then
    if not self.curPostProcess.Dof then
      self.curPostProcess.Dof = {}
    end
    self.curPostProcess.Dof.Enable = value
    self.m_needsave = true
  end
end

function EnvSetData:GetPostProcesssGodRayIntensity()
  if self.curPostProcess and self.curPostProcess.GodRay then
    return self.curPostProcess.GodRay.Intensity
  end
  return nil
end

function EnvSetData:SetPostProcesssGodRayIntensity(value)
  if self.curPostProcess then
    if not self.curPostProcess.GodRay then
      self.curPostProcess.GodRay = {}
    end
    self.curPostProcess.GodRay.Intensity = value
    self.m_needsave = true
  end
end

function EnvSetData:GetPostProcesssFilmicTonemapSlope()
  if self.curPostProcess and self.curPostProcess.FilmicTonemap then
    return self.curPostProcess.FilmicTonemap.Slope
  end
  return nil
end

function EnvSetData:SetPostProcesssFilmicTonemapSlope(value)
  if self.curPostProcess then
    if not self.curPostProcess.FilmicTonemap then
      self.curPostProcess.FilmicTonemap = {}
    end
    self.curPostProcess.FilmicTonemap.Slope = value
    self.m_needsave = true
  end
end

function EnvSetData:GetPostProcesssFilmicTonemapToe()
  if self.curPostProcess and self.curPostProcess.FilmicTonemap then
    return self.curPostProcess.FilmicTonemap.Toe
  end
  return nil
end

function EnvSetData:SetPostProcesssFilmicTonemapToe(value)
  if self.curPostProcess then
    if not self.curPostProcess.FilmicTonemap then
      self.curPostProcess.FilmicTonemap = {}
    end
    self.curPostProcess.FilmicTonemap.Toe = value
    self.m_needsave = true
  end
end

function EnvSetData:GetPostProcesssFilmicTonemapShoulder()
  if self.curPostProcess and self.curPostProcess.FilmicTonemap then
    return self.curPostProcess.FilmicTonemap.Shoulder
  end
  return nil
end

function EnvSetData:SetPostProcesssFilmicTonemapShoulder(value)
  if self.curPostProcess then
    if not self.curPostProcess.FilmicTonemap then
      self.curPostProcess.FilmicTonemap = {}
    end
    self.curPostProcess.FilmicTonemap.Shoulder = value
    self.m_needsave = true
  end
end

function EnvSetData:GetPostProcesssFilmicTonemapBlackClip()
  if self.curPostProcess and self.curPostProcess.FilmicTonemap then
    return self.curPostProcess.FilmicTonemap.BlackClip
  end
  return nil
end

function EnvSetData:SetPostProcesssFilmicTonemapBlackClip(value)
  if self.curPostProcess then
    if not self.curPostProcess.FilmicTonemap then
      self.curPostProcess.FilmicTonemap = {}
    end
    self.curPostProcess.FilmicTonemap.BlackClip = value
    self.m_needsave = true
  end
end

function EnvSetData:GetPostProcesssFilmicTonemapWhiteClip()
  if self.curPostProcess and self.curPostProcess.FilmicTonemap then
    return self.curPostProcess.FilmicTonemap.WhiteClip
  end
  return nil
end

function EnvSetData:SetPostProcesssFilmicTonemapWhiteClip(value)
  if self.curPostProcess then
    if not self.curPostProcess.FilmicTonemap then
      self.curPostProcess.FilmicTonemap = {}
    end
    self.curPostProcess.FilmicTonemap.WhiteClip = value
    self.m_needsave = true
  end
end

function EnvSetData:FullshData()
  local isSingle = AccountManager:getMultiPlayer() == 0 or IsRoomOwner()
  if isSingle then
    if self.m_needsave then
      self.m_needsave = false
      local owid = G_GetWorldId()
      if CSOWorldMgr and owid then
        if not CSOWorldMgr:findWDescExt(owid) then
          CSOWorldMgr:loadDescExt(owid)
        end
        local value = table2json(self.m_data)
        CSOWorldMgr:UpdateWDescExt(owid, self.datakey, value)
        CSOWorldMgr:saveWDescExtToFile(owid)
      end
    end
  else
    self.m_needsave = false
  end
end

function EnvSetData:OnLoadData(owid)
  owid = owid or G_GetWorldId()
  self.m_owid = owid
  local isLoad = false
  if CSOWorldMgr and owid then
    if not CSOWorldMgr:findWDescExt(owid) then
      CSOWorldMgr:loadDescExt(owid)
    end
    local str = CSOWorldMgr:GetWDescExtValue(owid, self.datakey)
    if str and str ~= "" then
      self.m_data = json2table(str)
      isLoad = true
    end
  end
  if not isLoad then
    self:InitData()
  end
  if self.m_data.SkyBox and self.m_data.SkyBox[self.m_data.curSkyTemplateIdx] then
    self.curSkyBox = self.m_data.SkyBox[self.m_data.curSkyTemplateIdx]
  end
  if self.curSkyBox and self.curSkyBox.TimeNode then
    self.curSkyTimeNode = self.curSkyBox.TimeNode
  end
  if self.m_data.PostProcesss and self.m_data.PostProcesss[self.m_data.curPostProcessTemplateIdx] then
    self.curPostProcess = self.m_data.PostProcesss[self.m_data.curPostProcessTemplateIdx]
  end
end

function EnvSetData:InitPostProcessInfo()
  self.m_needsave = true
  self.m_data.PostProcesss = {}
  self.m_data.PostProcesss[1] = copy_table(PostProcessTemplate[1])
  self.m_data.curPostProcessTemplateIdx = 1
  if self.m_data.PostProcesss and self.m_data.PostProcesss[self.m_data.curPostProcessTemplateIdx] then
    self.curPostProcess = self.m_data.PostProcesss[self.m_data.curPostProcessTemplateIdx]
  end
end

function EnvSetData:InitParticleInfo()
  self.m_needsave = true
  self.m_data.Particle = {}
  self.m_data.Particle = {
    Tex = "",
    Range = 1,
    Dir = {
      x = 1,
      y = 1,
      z = 1
    },
    Speed = 1
  }
end

function EnvSetData:InitData()
  self.m_data.SkyBox = {}
  self.m_data.curSkyTemplateIdx = 1
  self.m_data.SkyBox[1] = copy_table(SkyTemplate[1])
  self:InitPostProcessInfo()
  self:InitParticleInfo()
end

function EnvSetData:Clear()
  self.m_owid = nil
  self.m_data.TimePassing = 1
  self.m_needsave = false
end

function EnvSetData:HasData()
  return self.m_data and self.m_data.SkyBox and #self.m_data.SkyBox > 0 and self.m_data.PostProcesss and 0 < #self.m_data.PostProcesss
end
