local SelectMusicFrameCtrl = Class("SelectMusicFrameCtrl", ClassList.UIBaseCtrl)

function SelectMusicFrameCtrl:Create(param)
  return ClassList.SelectMusicFrameCtrl.new(param)
end

function SelectMusicFrameCtrl:Init(param)
end

function SelectMusicFrameCtrl:Start()
  self.view:InitView()
  self.root = self.view.root
  self.widgets = self.view.widgets
  self.define.boxType = 0
  self.define.musicList = {
    9,
    49,
    50,
    51,
    52,
    53,
    54,
    55,
    56,
    48
  }
  self.define.TeamModeNameId = {
    GetS(34160),
    GetS(34161),
    GetS(34162),
    GetS(34163)
  }
  self:RegisterEvents()
end

function SelectMusicFrameCtrl:Refresh()
end

function SelectMusicFrameCtrl:RegisterEvents()
  self.evKey = {}
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.selectMusicList, "GList.itemRenderer", function(comp, idx, obj)
    if self.SelectMusicListItemRenderer then
      self:SelectMusicListItemRenderer(comp, idx, obj)
    end
  end)
  self.evKey.selectMusicListItemClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.selectMusicList, UIEventType_ClickItem, function(obj, context)
    if self.SelectMusicListItemClick then
      self:SelectMusicListItemClick()
    end
  end)
  self.evKey.selectMusicCloseBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.selectMusicCloseBtn, UIEventType_Click, function(obj, context)
    if self.SelectMusicCloseBtnClick then
      self:SelectMusicCloseBtnClick()
    end
  end)
end

function SelectMusicFrameCtrl:UnRegisterEvents()
  if not self.evKey then
    return
  end
  if self.evKey.selectMusicListItemClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.selectMusicList, self.evKey.selectMusicListItemClick)
    self.evKey.selectMusicListItemClick = nil
  end
  if self.evKey.selectMusicCloseBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.selectMusicCloseBtn, self.evKey.selectMusicCloseBtnClick)
    self.evKey.selectMusicCloseBtnClick = nil
  end
end

function SelectMusicFrameCtrl:Reset()
  self.widgets.selectMusicList:clearSelection()
end

function SelectMusicFrameCtrl:Remove()
  self:UnRegisterEvents()
end

function SelectMusicFrameCtrl:ShowRecommend()
  self.define.boxType = 0
  self.root:setVisible(true)
  self:OptionMusicShow()
end

function SelectMusicFrameCtrl:ShowOptionMusic()
  self.define.boxType = 1
  self.root:setVisible(true)
  self:OptionMusicShow()
end

function SelectMusicFrameCtrl:SelectTeamDistribute()
  self.define.boxType = 2
  self.root:setVisible(true)
  self:OptionMusicShow()
end

function SelectMusicFrameCtrl:OptionMusicShow()
  self.widgets.selectMusicTitle:setText(GetS(6140))
  local y = 0
  local frameTitle = self.widgets.selectMusicTitle
  self.musicListNames = {}
  if self.define.boxType == 0 then
    self.musicListNames = {
      GetS(752),
      GetS(753),
      GetS(9005)
    }
    frameTitle:setText(GetS(750))
  elseif self.define.boxType == 1 then
    frameTitle:setText(GetS(6198))
    for i = 1, #self.define.musicList do
      local curOpId = 0
      local val = 0
      local ruleId = 25
      local gameRuleDef = DefMgr:getGameRuleDef(ruleId)
      if gameRuleDef then
        curOpId, val = CurWorld:getRuleOptionID(ruleId, curOpId, val)
        local optionDef = DefMgr:getRuleOptionDef(gameRuleDef.OptionID[i - 1])
        if optionDef then
          table.insert(self.musicListNames, optionDef.DefaultDesc)
        end
      end
    end
  elseif self.define.boxType == 2 then
    frameTitle:setText(GetS(34158))
    for i = 1, 4 do
      table.insert(self.musicListNames, self.define.TeamModeNameId[i])
    end
  end
  self.widgets.selectMusicList:setNumItems(#self.musicListNames)
end

function SelectMusicFrameCtrl:SelectMusicListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if not item then
    return
  end
  if self.musicListNames[idx + 1] then
    item:setTitle(self.musicListNames[idx + 1])
  end
end

function SelectMusicFrameCtrl:SelectMusicListItemClick()
  local indexId = self.widgets.selectMusicList:getSelectedIndex() + 1
  if self.define.boxType == 0 then
    CurWorld:resetGameRuleOptions(indexId)
    GetInst("UIManager"):GetCtrl("BasicSetting"):Refresh()
  elseif self.define.boxType == 1 then
    local ruleId = 25
    local curOpId = self.define.musicList[indexId]
    CurWorld:setGameRule(ruleId, curOpId, 0)
    self:SetMusicBtnName()
  else
    local assignModeId = {
      TEAM_ASSIGN_BYORDER,
      TEAM_ASSIGN_RANDOM,
      TEAM_ASSIGN_NOALLOC,
      TEAM_ASSIGN_BYFREE
    }
    GetInst("UIManager"):GetCtrl("BasicSetting"):setTeamAssignMode(assignModeId[indexId])
    getglobal("MapRuleTeamEditSelectTeamDistributeEditBtText"):SetText(self.define.TeamModeNameId[indexId])
  end
  self:SelectMusicCloseBtnClick()
end

function SelectMusicFrameCtrl:SelectMusicCloseBtnClick()
  GetInst("MiniUIManager"):HideUI("SelectMusicFrameAutoGen")
end

function SelectMusicFrameCtrl:SetMusicBtnName()
  Log("SetMusicBtnName:")
  local NameObj = getglobal("MapRuleStartSettingMusicBtnTitle")
  local curOpId = 0
  local val = 0
  local ruleId = 25
  local gameRuleDef = DefMgr:getGameRuleDef(ruleId)
  if gameRuleDef then
    curOpId, val = CurWorld:getRuleOptionID(ruleId, curOpId, val)
    local optionDef = DefMgr:getRuleOptionDef(curOpId)
    if optionDef then
      NameObj:SetText(optionDef.DefaultDesc)
    end
  end
end

function SelectMusicFrameCtrl:isVisible()
  return self.root:isVisible()
end
