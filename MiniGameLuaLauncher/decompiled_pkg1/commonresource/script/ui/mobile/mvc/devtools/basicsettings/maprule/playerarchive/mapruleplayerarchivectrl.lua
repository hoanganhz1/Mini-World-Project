local MapRulePlayerArchiveCtrl = Class("MapRulePlayerArchiveCtrl", ClassList.UIBaseCtrl)

function MapRulePlayerArchiveCtrl:Create(param)
  return ClassList.MapRulePlayerArchiveCtrl.new(param)
end

function MapRulePlayerArchiveCtrl:Init(param)
  self.define.archiveType = {
    {
      typeName = GetS(34604),
      optionNames = {
        GetS(34608),
        GetS(34609),
        GetS(34610)
      },
      optionTypes = {
        PLAYER_ATTR_BAGCONF,
        PLAYER_ATTR_SHORTCUT,
        PLAYER_ATTR_EQUIPCUT
      }
    },
    {
      typeName = GetS(34605),
      optionNames = {
        GetS(34611),
        GetS(1566),
        GetS(34612),
        GetS(34613),
        GetS(34614),
        GetS(34615)
      },
      optionTypes = {
        PLAYER_ATTR_HP,
        PLAYER_ATTR_STRENGTH,
        PLAYER_ATTR_HUNGER,
        PLAYER_ATTR_MOVESPEED,
        PLAYER_ATTR_ATKANDDEF,
        PLAYER_ATTR_LEVELEXP
      }
    },
    {
      typeName = GetS(34606),
      optionNames = {
        GetS(34616)
      },
      optionTypes = {PLAYER_ATTR_EFFECT}
    },
    {
      typeName = GetS(34607),
      optionNames = {
        GetS(34617)
      },
      optionTypes = {PLAYER_ATTR_STARNUM}
    }
  }
end

function MapRulePlayerArchiveCtrl:Start()
  UITemplateBaseFuncMgr:registerFunc("MapRulePlayerArchiveBodyCloseBtn", function()
    self:CloseBtnClicked()
  end)
  self.model:InitAllGridState()
end

function MapRulePlayerArchiveCtrl:Refresh()
  if WorldMgr then
    self.baseSetterMgr = WorldMgr:getBaseSettingManager()
  end
  self.view:InitFrameByTemplate()
  self:RefreshGridState()
end

function MapRulePlayerArchiveCtrl:Reset()
end

function MapRulePlayerArchiveCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close("MapRulePlayerArchive")
end

function MapRulePlayerArchiveCtrl:AllChooseBtnClicked()
  local selectState = true
  local allOptions = self.model:GetAllGridState()
  for index = 1, #allOptions do
    if not allOptions[index].selectState then
      self.model:SetGridState(index, selectState)
      self.view:UpdateSwitchBtnItem(index, selectState)
      if not BasicSettingArchivePropState then
        BasicSettingArchivePropState = true
      end
    end
  end
end

function MapRulePlayerArchiveCtrl:ConfirmBtnClicked()
  local allOptions = self.model:GetAllGridState()
  for index = 1, #allOptions do
    self:SetPlayerAttrState(allOptions[index].type, allOptions[index].selectState)
  end
  self:CloseBtnClicked()
end

function MapRulePlayerArchiveCtrl:SwitchBtnClicked()
  local id = this:GetParentFrame():GetClientID()
  local selectState = true
  local gridState = self.model:GetGridState(id)
  if gridState then
    selectState = false
  end
  self.model:SetGridState(id, selectState)
  self.view:UpdateSwitchBtnItem(id, selectState)
  if not BasicSettingArchivePropState then
    BasicSettingArchivePropState = true
  end
end

function MapRulePlayerArchiveCtrl:RefreshGridState()
  local allOptions = self.model:GetAllGridState()
  local selectState = true
  for index = 1, #allOptions do
    selectState = self:GetPlayerAttrState(allOptions[index].type)
    if not selectState then
      self.model:SetGridState(index, selectState)
    end
    self.view:UpdateSwitchBtnItem(index, selectState)
  end
end

function MapRulePlayerArchiveCtrl:GetPlayerAttrState(opType)
  if self.baseSetterMgr then
    return self.baseSetterMgr:getPlayerAttrState(opType)
  end
end

function MapRulePlayerArchiveCtrl:SetPlayerAttrState(opType, enable)
  if self.baseSetterMgr then
    self.baseSetterMgr:setPlayerAttrState(opType, enable)
  end
end
