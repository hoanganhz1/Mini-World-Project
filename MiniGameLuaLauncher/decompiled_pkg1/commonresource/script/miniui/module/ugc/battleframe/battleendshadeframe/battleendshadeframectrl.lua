local BattleEndShadeFrameCtrl = Class("BattleEndShadeFrameCtrl", ClassList.UIBaseCtrl)

function BattleEndShadeFrameCtrl:Create(param)
  return ClassList.BattleEndShadeFrameCtrl.new(param)
end

function BattleEndShadeFrameCtrl:Init(param)
  if param and param.CloseCallBack and type(param.CloseCallBack) == "function" then
    self.CloseCallBack = param.CloseCallBack
  end
  self.needResult = false
  self.BattleResultChangeNum = 0
  self.BattleEndShadeFrameShowTime = 0
  self.forceBattleEndShadeFrameUpdate = false
  self.interval = 0.05
  self.repeatTimes = 128
end

function BattleEndShadeFrameCtrl:Start()
end

function BattleEndShadeFrameCtrl:Refresh()
  if MiniBaseManager and MiniBaseManager:isMiniBaseGame() then
    pcall(function()
      MiniBaseManager:groupRentAdventureTopRank()
    end)
  end
  self.BattleResultChangeNum = -1
  self.BattleEndShadeFrameShowTime = 3
  if isEducationalVersion and _G.MiniCodeGuanQiaFrame then
    self.BattleEndShadeFrameShowTime = 0.01
  end
  local myBriefInfo
  if ClientCurGame and ClientCurGame.getPlayerBriefInfo then
    myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
  end
  if myBriefInfo ~= nil and myBriefInfo.cgamevar[1] == 1 then
    GetMusicManager():PlaySound2D("sounds/pvp/win.ogg", 1)
    standReportEvent("413", "GAME_VICTORY", "Victory", "view", G_GetGameStandReportDataA())
  else
    GetMusicManager():PlaySound2D("sounds/pvp/defeat.ogg", 1)
    standReportEvent("414", "GAME_FAIL", "Fail", "view", G_GetGameStandReportDataA())
  end
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    self:OnUpdate()
  end, self.interval, self.repeatTimes, 0, false)
  self.view:InitView()
end

function BattleEndShadeFrameCtrl:OnUpdate()
  if not ClientCurGame or not ClientCurGame:isInGame() then
    if GetInst("MiniUIManager"):IsShown("BattleEndShadeFrameAutoGen") then
      GetInst("MiniUIManager"):CloseUI("BattleEndShadeFrameAutoGen")
    end
    return
  end
  local alpha = self.view.widgets.bg:getAlpha() + 0.03
  if 0.5 <= alpha and self.BattleResultChangeNum == -1 then
    self.BattleResultChangeNum = 0
    self.needResult = false
    if ClientCurGame.getPlayerBriefInfo then
      local playmates = {}
      local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
      if myBriefInfo.teamid ~= 999 then
        if myBriefInfo ~= nil and myBriefInfo.cgamevar[1] == 1 then
          self.needResult = true
          self.view:setResultText(GetS(270))
          self.view:addBackgroundEffect("particles/Ribbon_1.ent", 0, 80, 150)
        else
          self.view:setResultText(GetS(749))
          self.view:addBackgroundEffect("particles/Ribbon_2.ent", 0, 80, 150)
        end
      else
        local playernum = ClientCurGame:getNumPlayerBriefInfo()
        local team_win = {}
        local count = 0
        for i = 1, playernum do
          local BriefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
          if BriefInfo ~= nil and myBriefInfo.cgamevar[1] == 1 then
            table.insert(team_win, BriefInfo)
          end
        end
        count = #team_win
        if count == playernum then
          self.view:setResultText(GetS(270))
          self.view:addBackgroundEffect("particles/Ribbon_1.ent", 0, 80, 150)
        elseif 0 < count then
          if 0 < team_win[1].teamid then
            self.needResult = true
            local text = KillInfoFrame_TeamInfo[team_win[1].teamid].name .. GetS(270)
            self:setResultText(text)
            self.view:addBackgroundEffect("particles/Ribbon_1.ent", 0, 80, 150)
          elseif count == 1 then
            self.needResult = true
            local text = team_win[1].nickname .. GetS(270)
            self:setResultText(text)
            self.view:addBackgroundEffect("particles/Ribbon_1.ent", 0, 80, 150)
          end
        else
          self.view:setResultText(GetS(749))
          self.view:addBackgroundEffect("particles/Ribbon_2.ent", 0, 80, 150)
        end
      end
    end
  end
  if 0.75 <= alpha then
    self.view.widgets.bg:setAlpha(0.75)
    self.view.widgets.result:setVisible(true)
    if self.BattleResultChangeNum == 0 then
      self.view.widgets.result:setScale(1, 1)
      self.BattleResultChangeNum = 1
    elseif self.BattleResultChangeNum == 1 then
      self.BattleResultChangeNum = 2
      self.view.widgets.result:setScale(0.9, 0.9)
    elseif self.BattleResultChangeNum == 2 then
      self.BattleResultChangeNum = 3
      self.view.widgets.result:setScale(1, 1)
    end
  else
    self.view.widgets.bg:setAlpha(alpha)
  end
  if 0 < self.BattleEndShadeFrameShowTime or self.forceBattleEndShadeFrameUpdate == true then
    self.BattleEndShadeFrameShowTime = self.BattleEndShadeFrameShowTime - self.interval
    if 0 >= self.BattleEndShadeFrameShowTime and not MiniUI_GameSettlement.IsShown() then
      GetInst("MiniUIManager"):CloseUI("BattleEndShadeFrameAutoGen")
      if not isAbroadEvn() then
        GetInst("IndenturesManager"):gameEnd(self.needResult)
      end
      if not self.CloseCallBack then
        if isAbroadEvn() then
          MiniUI_GameSettlement.ShowUI()
        elseif not GetInst("IndenturesManager").from_trial_map and not GetInst("IndenturesManager").from_exam_map then
          MiniUI_GameSettlement.ShowUI()
        else
          BattleFrameBackMenu_OnClick(true)
        end
      else
        self.CloseCallBack()
      end
    end
  end
end

function BattleEndShadeFrameCtrl:Reset()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function BattleEndShadeFrameCtrl:FGUIHandleEvent(eventName)
end
