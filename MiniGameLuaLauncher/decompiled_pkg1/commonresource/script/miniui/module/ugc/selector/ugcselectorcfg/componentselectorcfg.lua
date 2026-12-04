local ComponentSelectorCfg = {}
local scenceType = UGCSelectorDef.ScenceType.Component
ComponentSelectorCfg.SelectorCfg = {
  BROADCAST = {
    {
      sourceType = UGCSelectorDef.selectorSourceType.UseLibrary,
      resource = UGCSelectorDef.selectorResource.broadcast,
      scenceType = scenceType
    }
  },
  MODEL = {
    {
      sourceType = UGCSelectorDef.selectorSourceType.UseLibrary,
      resource = UGCSelectorDef.selectorResource.model,
      scenceType = scenceType
    }
  },
  MATERIAL = {
    {
      sourceType = UGCSelectorDef.selectorSourceType.UseLibrary,
      resource = UGCSelectorDef.selectorResource.material,
      scenceType = scenceType
    }
  },
  EFFECT = {
    {
      sourceType = UGCSelectorDef.selectorSourceType.UseLibrary,
      resource = UGCSelectorDef.selectorResource.effect,
      scenceType = scenceType
    }
  }
}
ComponentSelectorCfg.ModelDataConfig = {
  tcount = 3,
  [2] = {
    name = GetS(3528),
    tabicon = {
      "ui://ugc_visualcode/icon_mat_11",
      "ui://ugc_visualcode/icon_mat_12_selector"
    },
    subtab = 5,
    type = UGCSelectorDef.ModelType.BLOCK,
    [1] = {
      subName = GetS(3820)
    },
    [2] = {
      subName = GetS(15351)
    },
    [3] = {
      subName = GetS(15352)
    },
    [4] = {
      subName = GetS(15353)
    },
    [5] = {
      subName = GetS(15354)
    }
  },
  [1] = {
    name = GetS(300444),
    tabicon = {
      "ui://ugc_visualcode/icon_model_11",
      "ui://ugc_visualcode/icon_model_12"
    },
    subtab = 4,
    type = UGCSelectorDef.ModelType.ENTITY,
    [1] = {
      subName = GetS(3820)
    },
    [2] = {
      subName = GetS(300452)
    },
    [3] = {
      subName = GetS(300453)
    },
    [4] = {
      subName = GetS(300454)
    }
  },
  [3] = {
    name = GetS(3627),
    tabicon = {
      "ui://ugc_visualcode/icon_model_31",
      "ui://ugc_visualcode/icon_model_32"
    },
    subtab = 3,
    type = UGCSelectorDef.ModelType.RESOURCE,
    [1] = {
      subName = GetS(3820)
    },
    [2] = {
      subName = GetS(16101)
    },
    [3] = {
      subName = GetS(16100)
    }
  }
}
_G.ComponentSelectorCfg = ComponentSelectorCfg
