local MiniUIQQMusicPlayPianoConfig = Class("MiniUIQQMusicPlayPianoConfig")
local instance

function MiniUIQQMusicPlayPianoConfig:GetInst()
  if instance == nil then
    instance = ClassList.MiniUIQQMusicPlayPianoConfig.instance()
  end
  return instance
end

function MiniUIQQMusicPlayPianoConfig:Init()
end

function MiniUIQQMusicPlayPianoConfig:GetPlayPianoSoundResConfig()
  return self.PlayPianoSoundResourceConfig
end

function MiniUIQQMusicPlayPianoConfig:GetAutoPlayPianoSoundResConfig()
  return self.PlayAutoPianoSoundResourceConfig
end

function MiniUIQQMusicPlayPianoConfig:GetShortKeyConfig()
  return self.ShortKeyConfig
end

MiniUIQQMusicPlayPianoConfig.ShortKeyConfig = {
  {
    {
      "Z",
      "X",
      "C",
      "V",
      "B",
      "N",
      "M"
    },
    {}
  },
  {
    {
      "A",
      "S",
      "D",
      "F",
      "G",
      "H",
      "J"
    },
    {}
  },
  {
    {
      "Q",
      "W",
      "E",
      "R",
      "T",
      "Y",
      "U"
    },
    {}
  }
}
MiniUIQQMusicPlayPianoConfig.PlayPianoSoundResourceConfig = {
  [1] = {
    {
      id = 1,
      path = "music.instrument.C0_1",
      pitch = 1
    },
    {
      id = 2,
      path = "music.instrument.C0_2",
      pitch = 1
    },
    {
      id = 3,
      path = "music.instrument.C0_3",
      pitch = 1
    },
    {
      id = 4,
      path = "music.instrument.C0_4",
      pitch = 1
    },
    {
      id = 5,
      path = "music.instrument.C0_5",
      pitch = 1
    },
    {
      id = 6,
      path = "music.instrument.C0_6",
      pitch = 1
    },
    {
      id = 7,
      path = "music.instrument.C0_7",
      pitch = 1
    },
    {
      id = 8,
      path = "music.instrument.C0_1#",
      pitch = 1
    },
    {
      id = 9,
      path = "music.instrument.C0_2#",
      pitch = 1
    },
    {
      id = 10,
      path = "music.instrument.C0_4#",
      pitch = 1
    },
    {
      id = 11,
      path = "music.instrument.C0_5#",
      pitch = 1
    },
    {
      id = 12,
      path = "music.instrument.C0_6#",
      pitch = 1
    }
  },
  [2] = {
    {
      id = 1,
      path = "music.instrument.C1_1",
      pitch = 1
    },
    {
      id = 2,
      path = "music.instrument.C1_2",
      pitch = 1
    },
    {
      id = 3,
      path = "music.instrument.C1_3",
      pitch = 1
    },
    {
      id = 4,
      path = "music.instrument.C1_4",
      pitch = 1
    },
    {
      id = 5,
      path = "music.instrument.C1_5",
      pitch = 1
    },
    {
      id = 6,
      path = "music.instrument.C1_6",
      pitch = 1
    },
    {
      id = 7,
      path = "music.instrument.C1_7",
      pitch = 1
    },
    {
      id = 8,
      path = "music.instrument.C1_1#",
      pitch = 1
    },
    {
      id = 9,
      path = "music.instrument.C1_2#",
      pitch = 1
    },
    {
      id = 10,
      path = "music.instrument.C1_4#",
      pitch = 1
    },
    {
      id = 11,
      path = "music.instrument.C1_5#",
      pitch = 1
    },
    {
      id = 12,
      path = "music.instrument.C1_6#",
      pitch = 1
    }
  },
  [3] = {
    {
      id = 1,
      path = "music.instrument.C2_1",
      pitch = 1
    },
    {
      id = 2,
      path = "music.instrument.C2_2",
      pitch = 1
    },
    {
      id = 3,
      path = "music.instrument.C2_3",
      pitch = 1
    },
    {
      id = 4,
      path = "music.instrument.C2_4",
      pitch = 1
    },
    {
      id = 5,
      path = "music.instrument.C2_5",
      pitch = 1
    },
    {
      id = 6,
      path = "music.instrument.C2_6",
      pitch = 1
    },
    {
      id = 7,
      path = "music.instrument.C2_7",
      pitch = 1
    },
    {
      id = 8,
      path = "music.instrument.C2_1#",
      pitch = 1
    },
    {
      id = 9,
      path = "music.instrument.C2_2#",
      pitch = 1
    },
    {
      id = 10,
      path = "music.instrument.C2_4#",
      pitch = 1
    },
    {
      id = 11,
      path = "music.instrument.C2_5#",
      pitch = 1
    },
    {
      id = 12,
      path = "music.instrument.C2_6#",
      pitch = 1
    }
  },
  [4] = {
    {
      id = 1,
      path = "music.instrument.C3_1",
      pitch = 1
    },
    {
      id = 2,
      path = "music.instrument.C3_2",
      pitch = 1
    },
    {
      id = 3,
      path = "music.instrument.C3_3",
      pitch = 1
    },
    {
      id = 4,
      path = "music.instrument.C3_4",
      pitch = 1
    },
    {
      id = 5,
      path = "music.instrument.C3_5",
      pitch = 1
    },
    {
      id = 6,
      path = "music.instrument.C3_6",
      pitch = 1
    },
    {
      id = 7,
      path = "music.instrument.C3_7",
      pitch = 1
    },
    {
      id = 8,
      path = "music.instrument.C3_1#",
      pitch = 1
    },
    {
      id = 9,
      path = "music.instrument.C3_2#",
      pitch = 1
    },
    {
      id = 10,
      path = "music.instrument.C3_4#",
      pitch = 1
    },
    {
      id = 11,
      path = "music.instrument.C3_5#",
      pitch = 1
    },
    {
      id = 12,
      path = "music.instrument.C3_6#",
      pitch = 1
    }
  },
  [5] = {
    {
      id = 1,
      path = "music.instrument.C4_1",
      pitch = 1
    },
    {
      id = 2,
      path = "music.instrument.C4_2",
      pitch = 1
    },
    {
      id = 3,
      path = "music.instrument.C4_3",
      pitch = 1
    },
    {
      id = 4,
      path = "music.instrument.C4_4",
      pitch = 1
    },
    {
      id = 5,
      path = "music.instrument.C4_5",
      pitch = 1
    },
    {
      id = 6,
      path = "music.instrument.C4_6",
      pitch = 1
    },
    {
      id = 7,
      path = "music.instrument.C4_7",
      pitch = 1
    },
    {
      id = 8,
      path = "music.instrument.C4_1#",
      pitch = 1
    },
    {
      id = 9,
      path = "music.instrument.C4_2#",
      pitch = 1
    },
    {
      id = 10,
      path = "music.instrument.C4_4#",
      pitch = 1
    },
    {
      id = 11,
      path = "music.instrument.C4_5#",
      pitch = 1
    },
    {
      id = 12,
      path = "music.instrument.C4_6#",
      pitch = 1
    }
  },
  [6] = {
    {
      id = 1,
      path = "music.instrument.C5_1",
      pitch = 1
    },
    {
      id = 2,
      path = "music.instrument.C5_2",
      pitch = 1
    },
    {
      id = 3,
      path = "music.instrument.C5_3",
      pitch = 1
    },
    {
      id = 4,
      path = "music.instrument.C5_4",
      pitch = 1
    },
    {
      id = 5,
      path = "music.instrument.C5_5",
      pitch = 1
    },
    {
      id = 6,
      path = "music.instrument.C5_6",
      pitch = 1
    },
    {
      id = 7,
      path = "music.instrument.C5_7",
      pitch = 1
    },
    {
      id = 8,
      path = "music.instrument.C5_1#",
      pitch = 1
    },
    {
      id = 9,
      path = "music.instrument.C5_2#",
      pitch = 1
    },
    {
      id = 10,
      path = "music.instrument.C5_4#",
      pitch = 1
    },
    {
      id = 11,
      path = "music.instrument.C5_5#",
      pitch = 1
    },
    {
      id = 12,
      path = "music.instrument.C5_6#",
      pitch = 1
    }
  },
  [7] = {
    {
      id = 1,
      path = "music.instrument.C6_1",
      pitch = 1
    },
    {
      id = 2,
      path = "music.instrument.C6_2",
      pitch = 1
    },
    {
      id = 3,
      path = "music.instrument.C6_3",
      pitch = 1
    },
    {
      id = 4,
      path = "music.instrument.C6_4",
      pitch = 1
    },
    {
      id = 5,
      path = "music.instrument.C6_5",
      pitch = 1
    },
    {
      id = 6,
      path = "music.instrument.C6_6",
      pitch = 1
    },
    {
      id = 7,
      path = "music.instrument.C6_7",
      pitch = 1
    },
    {
      id = 8,
      path = "music.instrument.C6_1#",
      pitch = 1
    },
    {
      id = 9,
      path = "music.instrument.C6_2#",
      pitch = 1
    },
    {
      id = 10,
      path = "music.instrument.C6_4#",
      pitch = 1
    },
    {
      id = 11,
      path = "music.instrument.C6_5#",
      pitch = 1
    },
    {
      id = 12,
      path = "music.instrument.C6_6#",
      pitch = 1
    }
  }
}
MiniUIQQMusicPlayPianoConfig.PlayAutoPianoSoundResourceConfig = {
  [1] = {
    {
      id = 1,
      path = "music.instrument.Canon",
      pitch = 1,
      particle = "particles/music02.ent",
      posX = 0,
      posY = 0,
      posZ = 0
    },
    {
      id = 2,
      path = "music.instrument.Donau",
      pitch = 1,
      particle = "particles/music02.ent",
      posX = 0,
      posY = 0,
      posZ = 0
    },
    {
      id = 3,
      path = "music.instrument.ForElise",
      pitch = 1,
      particle = "particles/music02.ent",
      posX = 0,
      posY = 0,
      posZ = 0
    },
    {
      id = 4,
      path = "music.instrument.OdeAnDieFreude",
      pitch = 1,
      particle = "particles/music02.ent",
      posX = 0,
      posY = 0,
      posZ = 0
    }
  }
}
MiniUIQQMusicPlayPianoConfig.PlayAutoPianoSoundsLen = 4
