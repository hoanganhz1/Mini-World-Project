local UGCSelectorCfg = {}
UGCSelectorCfg.selectcfg = {
  UseLibrary = {
    geticon = function(type)
      if type == 17 then
        type = 8
      end
      if type == 24 then
        type = 18
      end
      if type == 28 or type == 29 or type == 30 then
        type = 27
      end
      if type == 31 or type == 32 or type == 33 then
        type = 31
      end
      if type == 34 then
        type = 12
      end
      return {
        "ui://ugc_visualcode/icon_mat_" .. type .. "1",
        "ui://ugc_visualcode/icon_mat_" .. type .. "2"
      }
    end,
    getCtrl = function(type)
      if type == UGCSelectorDef.selectorResource.color or type == UGCSelectorDef.selectorResource.qqmisuc or type == UGCSelectorDef.selectorResource.shop or type == UGCSelectorDef.selectorResource.shopPage or type == UGCSelectorDef.selectorResource.element or type == UGCSelectorDef.selectorResource.uistatus then
        return UGCSelectorDef.selectorEnum.GoToInput
      elseif type == UGCSelectorDef.selectorResource.trigger or type == UGCSelectorDef.selectorResource.triggergroup then
        return UGCSelectorDef.selectorEnum.Triggers
      elseif type == UGCSelectorDef.selectorResource.broadcast or type == UGCSelectorDef.selectorResource.basesetrank or type == UGCSelectorDef.selectorResource.codeAnswer then
        return UGCSelectorDef.selectorEnum.Broadcast
      end
      return UGCSelectorDef.selectorEnum.MatSelect
    end,
    valueType = UGCSelectorDef.ParamType.MaterialLib,
    GetTypeName = function(type)
      local names = {
        [UGCSelectorDef.selectorResource.block] = GetS(300173),
        [UGCSelectorDef.selectorResource.item] = GetS(4478),
        [UGCSelectorDef.selectorResource.Projectile] = GetS(300174),
        [UGCSelectorDef.selectorResource.creature] = GetS(1107),
        [UGCSelectorDef.selectorResource.buff] = GetS(9550),
        [UGCSelectorDef.selectorResource.motion] = GetS(300175),
        [UGCSelectorDef.selectorResource.effect] = GetS(300176),
        [UGCSelectorDef.selectorResource.music] = GetS(595),
        [UGCSelectorDef.selectorResource.equip] = GetS(33013),
        [UGCSelectorDef.selectorResource.color] = GetS(111911),
        [UGCSelectorDef.selectorResource.model] = GetS(1104),
        [UGCSelectorDef.selectorResource.customui] = GetS(300156),
        [UGCSelectorDef.selectorResource.element] = GetS(100967),
        [UGCSelectorDef.selectorResource.priture] = GetS(101023),
        [UGCSelectorDef.selectorResource.uistatus] = GetS(100940),
        [UGCSelectorDef.selectorResource.qqmisuc] = GetS(37035),
        [UGCSelectorDef.selectorResource.shop] = GetS(300172),
        [UGCSelectorDef.selectorResource.trigger] = GetS(300167),
        [UGCSelectorDef.selectorResource.triggergroup] = GetS(13010),
        [UGCSelectorDef.selectorResource.broadcast] = GetS(300197),
        [UGCSelectorDef.selectorResource.codeObject] = GetS(300348),
        [UGCSelectorDef.selectorResource.codeAnswer] = GetS(300347),
        [UGCSelectorDef.selectorResource.shopPage] = GetS(300172),
        [UGCSelectorDef.selectorResource.blueprint] = GetS(16103),
        [UGCSelectorDef.selectorResource.basesetrank] = GetS(301088),
        [UGCSelectorDef.selectorResource.uishoweffect] = GetS(305006),
        [UGCSelectorDef.selectorResource.uihideeffect] = GetS(305007),
        [UGCSelectorDef.selectorResource.uianimeffect] = GetS(305008),
        [UGCSelectorDef.selectorResource.uitexteffect] = GetS(305009),
        [UGCSelectorDef.selectorResource.skyboxtemplate] = GetS(301285),
        [UGCSelectorDef.selectorResource.skyboxfiltertemplate] = GetS(301286),
        [UGCSelectorDef.selectorResource.skyboxfilterlut] = GetS(301237),
        [UGCSelectorDef.selectorResource.devskin] = GetS(1104),
        [UGCSelectorDef.selectorResource.material] = GetS(4777)
      }
      return names[type]
    end,
    GetParentBlockID = function(param, type)
      if type == UGCSelectorDef.selectorResource.element then
        return param.blockCfgID
      end
    end,
    CheckProject = function(parmid, projectID)
      if not projectID then
        return false
      end
      if parmid == 1075 and projectID == 40014 then
        return true
      end
      return false
    end
  },
  UseObject = {
    geticon = function(type)
      if type == 1 then
        return {
          "ui://ugc_visualcode/icon_var_21",
          "ui://ugc_visualcode/icon_obj_22"
        }
      elseif type == 2 then
        return {
          "ui://ugc_visualcode/icon_var_31",
          "ui://ugc_visualcode/icon_obj_32"
        }
      elseif type == 3 then
        return {
          "ui://ugc_visualcode/icon_var_301",
          "ui://ugc_visualcode/icon_var_302"
        }
      elseif type == 5 then
        return {
          "ui://ugc_visualcode/icon_var_241",
          "ui://ugc_visualcode/icon_var_242"
        }
      else
        return {
          "ui://ugc_visualcode/icon_obj_41",
          "ui://ugc_visualcode/icon_obj_42"
        }
      end
    end,
    getCtrl = function()
      return UGCSelectorDef.selectorEnum.GoToInput
    end,
    valueType = UGCSelectorDef.ParamType.Object,
    GetTypeName = function(type)
      local names = {
        GetS(14522),
        GetS(14523),
        GetS(14524),
        GetS(14539),
        GetS(300362)
      }
      return names[type]
    end
  },
  UseEnum = {
    geticon = function(type)
      if type == UGCSelectorDef.selectorResource.lineanim then
        return {
          "ui://ugc_visualcode/icon_curve",
          "ui://ugc_visualcode/icon_curve"
        }
      end
      return {
        "ui://ugc_visualcode/icon_enum_11",
        "ui://ugc_visualcode/icon_enum_12"
      }
    end,
    getCtrl = function(type)
      if type == UGCSelectorDef.selectorResource.lineanim then
        return UGCSelectorDef.selectorEnum.MatSelect
      end
      return UGCSelectorDef.selectorEnum.Enum
    end,
    valueType = UGCSelectorDef.ParamType.Option,
    GetTypeName = function(type)
      if type == UGCSelectorDef.selectorResource.lineanim then
        return GetS(305067)
      end
      return GetS(13023)
    end
  },
  UseInput = {
    geticon = function(type)
      if type == UGCSelectorDef.InputSelectorSubType.String then
        return {
          "ui://ugc_visualcode/icon_input_21",
          "ui://ugc_visualcode/icon_input_22"
        }
      elseif type == UGCSelectorDef.InputSelectorSubType.Script then
        return {
          "ui://ugc_visualcode/icon_input_51",
          "ui://ugc_visualcode/icon_input_52"
        }
      end
      return {
        "ui://ugc_visualcode/icon_input_11",
        "ui://ugc_visualcode/icon_input_12"
      }
    end,
    getCtrl = function(type)
      if type == UGCSelectorDef.InputSelectorSubType.Number or type == UGCSelectorDef.InputSelectorSubType.Angle or type == UGCSelectorDef.InputSelectorSubType.Float then
        return UGCSelectorDef.selectorEnum.Number
      elseif type == UGCSelectorDef.InputSelectorSubType.Script then
        return UGCSelectorDef.selectorEnum.GoToInput
      else
        return UGCSelectorDef.selectorEnum.String
      end
    end,
    valueType = UGCSelectorDef.ParamType.Input,
    GetTypeName = function(type)
      local names = {
        [1] = GetS(300170),
        [2] = GetS(300171),
        [5] = GetS(13205)
      }
      return names[type] or GetS(300171)
    end
  },
  UseBlock = {
    geticon = function(fcID)
      if not fcID then
        return {
          "ui://ugc_visualcode/icon_func_11",
          "ui://ugc_visualcode/icon_func_12"
        }
      else
        return {
          "ui://ugc_visualcode/type" .. fcID,
          "ui://ugc_visualcode/type" .. fcID .. "2"
        }
      end
    end,
    getCtrl = function(type)
      return type == 1 and UGCSelectorDef.selectorEnum.CodeParam or UGCSelectorDef.selectorEnum.MatSelect
    end,
    valueType = UGCSelectorDef.ParamType.CodeBlock,
    GetTypeName = function()
      return GetS(13021)
    end,
    CheckProject = function(parmid, projectID)
      if not projectID then
        return false
      end
      if parmid == 1075 and projectID ~= 40014 then
        return true
      end
      return false
    end
  },
  UseVariable = {
    geticon = function()
      return {
        "ui://ugc_visualcode/icon_varlib_11",
        "ui://ugc_visualcode/icon_varlib_12"
      }
    end,
    valueType = UGCSelectorDef.ParamType.Variable,
    GetTypeName = function()
      return GetS(13025)
    end,
    getCtrl = function(type)
      return UGCSelectorDef.selectorEnum.VarLib
    end,
    CheckType = function(itype)
      return itype
    end,
    GetParentBlockID = function(param, type)
      return param.blockCfgID
    end
  }
}
UGCSelectorCfg.scencecfgTabel = {
  [UGCSelectorDef.ScenceType.Default] = DefaultSelectorCfg,
  [UGCSelectorDef.ScenceType.Component] = ComponentSelectorCfg
}
_G.UGCSelectorCfg = UGCSelectorCfg
