local PlayerSettingCtrl = Class("PlayerSettingCtrl", ClassList.UIBaseCtrl)

local function GetWDescExtValue(key)
  local owid = G_GetFromMapid()
  if CSOWorldMgr and owid then
    if not CSOWorldMgr:findWDescExt(owid) then
      CSOWorldMgr:loadDescExt(owid)
    end
    return CSOWorldMgr:GetWDescExtValue(owid, key)
  end
  return nil
end

local function SetWDescExtValue(key, value)
  local owid = G_GetFromMapid()
  if CSOWorldMgr and owid then
    if not CSOWorldMgr:findWDescExt(owid) then
      CSOWorldMgr:loadDescExt(owid)
    end
    CSOWorldMgr:UpdateWDescExt(owid, key, value)
    CSOWorldMgr:saveWDescExtToFile(owid)
  end
end

function PlayerSettingCtrl:Create(param)
  return ClassList.PlayerSettingCtrl.new(param)
end

function PlayerSettingCtrl:Init(param)
  self.mainCtrl = GetInst("UIManager"):GetCtrl("BasicSetting")
  self.define.gallery = {
    {
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(8650),
        pname = "PlayerSettingBehavior",
        id = 1
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        permitType = ENABLE_PLACEBLOCK,
        name = GetS(6136),
        pname = "PlayerSettingBehavior",
        id = 1,
        curState = true,
        OnInit = function(self, ctrl)
          self.curState = ctrl:getPlayerPermit(self.permitType)
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setPlayerPermit(self.permitType, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        permitType = ENABLE_OPERATEBLOCK,
        name = GetS(6137),
        pname = "PlayerSettingBehavior",
        id = 2,
        curState = true,
        OnInit = function(self, ctrl)
          self.curState = ctrl:getPlayerPermit(self.permitType)
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setPlayerPermit(self.permitType, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        permitType = ENABLE_DESTROYBLOCK,
        name = GetS(6138),
        pname = "PlayerSettingBehavior",
        id = 3,
        curState = true,
        OnInit = function(self, ctrl)
          self.curState = ctrl:getPlayerPermit(self.permitType)
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setPlayerPermit(self.permitType, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(34121),
        pname = "PlayerSettingBehavior",
        id = 2
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        permitType = ENABLE_JUMPTWICE,
        name = GetS(34122),
        pname = "PlayerSettingBehavior",
        id = 4,
        curState = true,
        OnInit = function(self, ctrl)
          self.curState = ctrl:getPlayerPermit(self.permitType)
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setPlayerPermit(self.permitType, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        permitType = ENABLE_MOVE,
        name = GetS(34123),
        pname = "PlayerSettingBehavior",
        id = 5,
        curState = true,
        OnInit = function(self, ctrl)
          self.curState = ctrl:getPlayerPermit(self.permitType)
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setPlayerPermit(self.permitType, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        permitType = ENABLE_USEITEM,
        name = GetS(34211),
        pname = "PlayerSettingBehavior",
        id = 6,
        curState = true,
        OnInit = function(self, ctrl)
          self.curState = ctrl:getPlayerPermit(self.permitType)
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setPlayerPermit(self.permitType, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        permitType = ENABLE_ATTACK,
        name = GetS(34171),
        pname = "PlayerSettingBehavior",
        id = 7,
        curState = true,
        OnInit = function(self, ctrl)
          self.curState = ctrl:getPlayerPermit(self.permitType)
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setPlayerPermit(self.permitType, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        permitType = ENABLE_BEATTACKED,
        name = GetS(34172),
        pname = "PlayerSettingBehavior",
        id = 8,
        curState = true,
        OnInit = function(self, ctrl)
          self.curState = ctrl:getPlayerPermit(self.permitType)
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setPlayerPermit(self.permitType, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        permitType = ENABLE_BEKILLED,
        name = GetS(34173),
        pname = "PlayerSettingBehavior",
        id = 9,
        curState = true,
        OnInit = function(self, ctrl)
          self.curState = ctrl:getPlayerPermit(self.permitType)
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setPlayerPermit(self.permitType, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        permitType = ENABLE_PICKUP,
        name = GetS(34174),
        pname = "PlayerSettingBehavior",
        id = 10,
        curState = true,
        OnInit = function(self, ctrl)
          self.curState = ctrl:getPlayerPermit(self.permitType)
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setPlayerPermit(self.permitType, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        permitType = ENABLE_DISCARDITEM,
        name = GetS(34175),
        pname = "PlayerSettingBehavior",
        id = 11,
        curState = true,
        OnInit = function(self, ctrl)
          self.curState = ctrl:getPlayerPermit(self.permitType)
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setPlayerPermit(self.permitType, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(34124),
        pname = "PlayerSettingBehavior",
        id = 3
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        permitType = ENABLE_CALLRINDER,
        name = GetS(34125),
        pname = "PlayerSettingBehavior",
        id = 12,
        curState = true,
        OnInit = function(self, ctrl)
          self.curState = ctrl:getPlayerPermit(self.permitType)
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setPlayerPermit(self.permitType, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(120292),
        pname = "PlayerSettingBehavior",
        id = 4
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        permitType = 65535,
        name = GetS(120293),
        pname = "PlayerSettingBehavior",
        id = 13,
        curState = true,
        OnInit = self.OnInitWeaponSkin,
        OnChanged = self.OnChangedWeaponSkin
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(34119),
        pname = "PlayerSettingBehavior",
        id = 5
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        permitType = ENABLE_SPECIALPROP,
        name = GetS(34120),
        pname = "PlayerSettingBehavior",
        id = 14,
        curState = true,
        OnInit = function(self, ctrl)
          self.curState = ctrl:getPlayerPermit(self.permitType)
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setPlayerPermit(self.permitType, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(6175),
        pname = "PlayerSettingBehavior",
        id = 6
      },
      {
        templateType = BasicSettingTemType.templateType.optionChoice,
        ruleId = GMRULE_ATTACKPLAYER,
        name = GetS(6140),
        optionIds = {
          59,
          58,
          57
        },
        optionNames = {
          GetS(6176),
          GetS(6177),
          GetS(6178)
        },
        pname = "PlayerSettingBehavior",
        id = 15,
        curIndex = 1,
        OnInit = function(self, ctrl)
          self.curIndex = ctrl:getRuleOptionIndex(self.ruleId, self.optionIds)
        end,
        OnChanged = function(self, ctrl, selIndx)
          self.curIndex = selIndx
          ctrl:setRuleOptionIndex(self.ruleId, self.optionIds, selIndx)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(301333),
        pname = "PlayerSettingBehavior",
        id = 7
      },
      {
        templateType = BasicSettingTemType.templateType.optionChoice,
        ruleId = "combo_attack",
        name = GetS(6140),
        optionIds = {0, 1},
        optionNames = {
          GetS(301334),
          GetS(301335)
        },
        pname = "PlayerSettingBehavior",
        id = 16,
        curIndex = 1,
        OnInit = function(self, ctrl)
          local value = GetWDescExtValue(self.ruleId)
          self.curIndex = value and value == 1 and 2 or 1
        end,
        OnChanged = function(self, ctrl, selIndx)
          self.curIndex = selIndx
          SetWDescExtValue(self.ruleId, self.optionIds[selIndx] or 0)
        end
      }
    },
    {
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(34126),
        pname = "PlayerSettingReBorn",
        id = 1
      },
      {
        templateType = BasicSettingTemType.templateType.slider,
        ruleId = GMRULE_REVIVE_MODE,
        optionId = 44,
        name = GetS(6205),
        minValue = 0,
        maxValue = 320,
        pname = "PlayerSettingReBorn",
        id = 2,
        curValue = 0,
        OnInit = function(self, ctrl)
          self.curValue = ctrl:getRuleOptionVal(self.ruleId)
        end,
        OnChanged = function(self, ctrl, value)
          self.curValue = value
          ctrl:setRuleOptionVal(self.ruleId, self.optionId, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.optionChoice,
        ruleId = GMRULE_PLAYER_REBIRTH,
        name = GetS(34127),
        optionIds = {71, 72},
        optionNames = {
          GetS(34128),
          GetS(34129)
        },
        pname = "PlayerSettingReBorn",
        id = 3,
        curIndex = 1,
        OnInit = function(self, ctrl)
          local def = -1
          self.curIndex = ctrl:getRuleOptionIndex(self.ruleId, self.optionIds, -1)
          if self.curIndex == def then
            local s = 0
            local reviveMode = 0
            reviveMode, s = CurWorld:getReviveMode(s)
            if reviveMode == 0 then
              self.curIndex = 2
            else
              self.curIndex = 1
            end
            ctrl:setRuleOptionIndex(self.ruleId, self.optionIds, self.curIndex)
          end
        end,
        OnChanged = function(self, ctrl, selIndx)
          self.curIndex = selIndx
          ctrl:setRuleOptionIndex(self.ruleId, self.optionIds, selIndx)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.slider,
        ruleId = GMRULE_REVIVE_INVULNERABLE,
        optionId = 44,
        name = GetS(6206),
        minValue = 1,
        maxValue = 99,
        pname = "PlayerSettingReBorn",
        id = 4,
        curValue = 0,
        OnInit = function(self, ctrl)
          self.curValue = ctrl:getRuleOptionVal(self.ruleId)
        end,
        OnChanged = function(self, ctrl, value)
          self.curValue = value
          ctrl:setRuleOptionVal(self.ruleId, self.optionId, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.optionChoice,
        ruleId = GMRULE_SPAWNPTMODE,
        name = GetS(6207),
        optionIds = {63, 64},
        optionNames = {
          GetS(6208),
          GetS(6209)
        },
        pname = "PlayerSettingReBorn",
        id = 5,
        curIndex = 1,
        OnInit = function(self, ctrl)
          self.curIndex = ctrl:getRuleOptionIndex(self.ruleId, self.optionIds)
        end,
        OnChanged = function(self, ctrl, selIndx)
          self.curIndex = selIndx
          ctrl:setRuleOptionIndex(self.ruleId, self.optionIds, selIndx)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(6199),
        pname = "PlayerSettingReBorn",
        id = 6
      },
      {
        templateType = BasicSettingTemType.templateType.optionChoice,
        ruleId = GMRULE_PLAYERDIE_DROPS,
        name = GetS(6330),
        optionIds = {
          67,
          68,
          69,
          94
        },
        optionNames = {
          GetS(6200),
          GetS(6201),
          GetS(6202),
          GetS(9088)
        },
        pname = "PlayerSettingReBorn",
        id = 7,
        curIndex = 1,
        OnInit = function(self, ctrl)
          self.curIndex = ctrl:getRuleOptionIndex(self.ruleId, self.optionIds)
        end,
        OnChanged = function(self, ctrl, selIndx)
          self.curIndex = selIndx
          ctrl:setRuleOptionIndex(self.ruleId, self.optionIds, selIndx)
        end
      }
    },
    {
      {
        templateType = BasicSettingTemType.templateType.title,
        name = GetS(34118),
        pname = "PlayerSettingLife",
        id = 1
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        ruleId = GMRULE_LIFE_NUM,
        name = GetS(6203),
        pname = "PlayerSettingLife",
        id = 2,
        curState = true,
        OnInit = function(self, ctrl)
          self.curState = ctrl:getRuleOptionVal(self.ruleId) >= 1
          self.CallBack(self)
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setRuleOptionID(self.ruleId, value and 1 or 2)
          self.CallBack(self)
        end,
        relativeIds = {
          {3, 6}
        },
        CallBack = function(widget)
          if widget.curState == true then
            BasicSetting_ShowRelativeFrame(self.define.gallery[3], widget.relativeIds)
          else
            BasicSetting_CloseRelativeFrame(self.define.gallery[3], widget.relativeIds)
          end
          BasicSetting_UpdateFrame(self.define.gallery[3], -1)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.slider,
        ruleId = GMRULE_LIFE_NUM,
        optionId = 83,
        name = GetS(6204),
        minValue = 1,
        maxValue = 99,
        pname = "PlayerSettingLife",
        id = 3,
        OnInit = function(self, ctrl)
          self.curValue = ctrl:getRuleOptionVal(self.ruleId)
        end,
        OnChanged = function(self, ctrl, value)
          self.curValue = value
          ctrl:setRuleOptionVal(self.ruleId, self.optionId, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        ruleId = GMRULE_LIFENUM_TEAMSHARE,
        name = GetS(8027),
        pname = "PlayerSettingLife",
        id = 4,
        curState = true,
        OnInit = function(self, ctrl)
          self.curState = ctrl:getRuleOptionID(self.ruleId) ~= 2
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setRuleOptionID(self.ruleId, value and 1 or 2)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        ruleId = GMRULE_SET_VIEWMODE,
        name = GetS(9067),
        pname = "PlayerSettingLife",
        id = 5,
        curState = true,
        OnInit = function(self, ctrl)
          self.curState = ctrl:getRuleOptionID(self.ruleId) ~= 2
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setRuleOptionID(self.ruleId, value and 1 or 2)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.optionChoice,
        ruleId = GMRULE_SET_VIEWTYPE,
        name = GetS(8040),
        optionIds = {
          91,
          92,
          93
        },
        optionNames = {
          GetS(8037),
          GetS(8038),
          GetS(8039)
        },
        pname = "PlayerSettingLife",
        id = 6,
        curIndex = 1,
        OnInit = function(self, ctrl)
          self.curIndex = ctrl:getRuleOptionIndex(self.ruleId, self.optionIds)
        end,
        OnChanged = function(self, ctrl, selIndx)
          self.curIndex = selIndx
          ctrl:setRuleOptionIndex(self.ruleId, self.optionIds, selIndx)
        end
      }
    }
  }
end

function PlayerSettingCtrl:Start()
end

function PlayerSettingCtrl:Reset()
end

function PlayerSettingCtrl:Refresh()
  self.view:Init()
end

function PlayerSettingCtrl:OnHandleUI(templateType, widgetIndex, curValue)
  local childIdx = self.model:GetIncomingParam().tabChildIndex
  if not childIdx then
    return
  end
  local gallery = self.define.gallery[childIdx]
  if not gallery or #gallery == 0 then
    return
  end
  local content
  for idx = 1, #gallery do
    local temp = gallery[idx]
    if temp.templateType == templateType and temp.id == widgetIndex then
      content = temp
      break
    end
  end
  if not content then
    return
  end
  if content.OnChanged then
    if content.templateType == BasicSettingTemType.templateType.switch then
      curValue = curValue == 1 and true or false
    end
    content:OnChanged(self.mainCtrl, curValue, gallery)
  end
end

function PlayerSettingCtrl:OnInitWeaponSkin(ctrl)
  local b_weaponSkin = GetWDescExtValue("WeaponSkin")
  if nil ~= b_weaponSkin then
    self.curState = b_weaponSkin
  else
    self.curState = true
  end
end

function PlayerSettingCtrl:OnChangedWeaponSkin(ctrl, value)
  self.curState = value
  SetWDescExtValue("WeaponSkin", value)
end
