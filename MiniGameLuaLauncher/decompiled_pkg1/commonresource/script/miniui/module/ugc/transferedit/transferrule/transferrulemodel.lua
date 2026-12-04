local TransferRuleModel = Class("TransferRuleModel", ClassList.UIBaseModel)

function TransferRuleModel:Create(param)
  return ClassList.TransferRuleModel.new(param)
end

function TransferRuleModel:Init(param)
  self.t_name = {
    "TeamColor",
    "PassItemID",
    "PassItemNum",
    "ForbidItemID",
    "IsExpendable"
  }
  self.TransferRuleSetDef = {
    ID = 0,
    Name = "",
    Attr = {
      TeamColor = {
        Name = "TeamColor",
        JsonName = "teamcolor",
        CurVal = 0,
        IsShown = false,
        GetInitVal = function(def)
          return def.TeamColor
        end,
        Save = function(def, t_attr, t_json)
          t_json.teamcolor = t_attr.CurVal
        end
      },
      PassItemID = {
        Name = "PassItemID",
        JsonName = "passitemid",
        CurVal = 0,
        IsShown = false,
        GetInitVal = function(def)
          return def.PassItemID
        end,
        Save = function(def, t_attr, t_json)
          t_json.passitemid = t_attr.CurVal
        end
      },
      PassItemNum = {
        Name = "PassItemNum",
        JsonName = "passitemnum",
        CurVal = 0,
        IsShown = false,
        GetInitVal = function(def)
          return def.PassItemNum
        end,
        Save = function(def, t_attr, t_json)
          t_json.passitemnum = t_attr.CurVal
        end
      },
      ForbidItemID = {
        Name = "ForbidItemID",
        JsonName = "forbiditemid",
        CurVal = 0,
        IsShown = false,
        GetInitVal = function(def)
          return def.ForbidItemID
        end,
        Save = function(def, t_attr, t_json)
          t_json.forbiditemid = t_attr.CurVal
        end
      },
      IsExpendable = {
        Name = "IsExpendable",
        JsonName = "isexpendable",
        CurVal = false,
        IsShown = false,
        GetInitVal = function(def)
          return def.IsExpendable
        end,
        Save = function(def, t_attr, t_json)
          t_json.isexpendable = t_attr.CurVal
        end
      }
    },
    Init = function(def)
      local t_attr = self.TransferRuleSetDef.Attr
      for i = 1, #self.t_name do
        local name = self.t_name[i]
        if t_attr[name].GetInitVal(def) then
          t_attr[name].CurVal = t_attr[name].GetInitVal(def)
        end
      end
    end
  }
  self.ruleIdxs = {
    teamCheck = 0,
    itemCheck = 1,
    expandItem = 2,
    forbidItem = 3
  }
end
