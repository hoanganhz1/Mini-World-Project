local ScoreRankMainView = Class("ScoreRankMainView", ClassList.UIBaseView)

function ScoreRankMainView:Create(param)
  return ClassList.ScoreRankMainView.new(param)
end

function ScoreRankMainView:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
  self.CloseAllTime = 10
end

function ScoreRankMainView:RefreshRankList(rankListData)
  if self.widgets.m_rankList then
    self.widgets.m_rankList:removeChildren()
    local count = type(rankListData) == "table" and #rankListData or 0
    if count == 0 then
      if self.schedulerKey then
        GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
        self.schedulerKey = nil
      end
      return
    end
    table.sort(rankListData, function(a, b)
      return a.fraction > b.fraction
    end)
    for index, val in ipairs(rankListData) do
      local playerUin = val.uin
      local playerName = val.name
      local playerScore = val.fraction
      local item = self.widgets.m_rankList:addItemFromPool()
      if item then
        local bg123 = item:getChild("bg123")
        if bg123 then
          bg123:setVisible(index <= 3)
        end
        local bg4 = item:getChild("bg4")
        if bg4 then
          bg4:setVisible(3 < index)
        end
        local rank = item:getChild("rank")
        if rank then
          rank:setText("" .. index)
          rank:setVisible(3 < index)
        end
        local name = item:getChild("name")
        if name then
          name:setText(playerName)
        end
        local score = item:getChild("score")
        if score then
          score:setText("" .. playerScore .. GetS(437))
        end
        local rank_1 = item:getChild("rank_1")
        if rank_1 then
          rank_1:setVisible(index == 1)
        end
        local rank_2 = item:getChild("rank_2")
        if rank_2 then
          rank_2:setVisible(index == 2)
        end
        local rank_3 = item:getChild("rank_3")
        if rank_3 then
          rank_3:setVisible(index == 3)
        end
        if playerUin == AccountManager:getUin() then
          rank:setColor({
            r = 255,
            g = 136,
            b = 0
          })
          name:setColor({
            r = 255,
            g = 136,
            b = 0
          })
          score:setColor({
            r = 255,
            g = 136,
            b = 0
          })
        end
        if index < 100 then
          rank.fontSize = 28
        elseif index < 1000 then
          rank.fontSize = 25
        elseif index < 10000 then
          rank.fontSize = 20
        elseif index < 100000 then
          rank.fontSize = 18
        elseif index < 1000000 then
          rank.fontSize = 16
        else
          rank.fontSize = 14
        end
      end
    end
    self.CloseAllTime = 10
    if not self.schedulerKey then
      self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
        self:TimeCount()
      end, 1, self.CloseAllTime, nil, false)
    end
  end
end

function ScoreRankMainView:RankListItemRenderer(comp, idx, obj)
  print(comp, idx, obj)
end

function ScoreRankMainView:TimeCount()
  local timeStr = self.widgets.m_closeBtn:getChild("closeTitle")
  if timeStr then
    self.CloseAllTime = self.CloseAllTime - 1
    timeStr:setText(GetS(3536) .. "(" .. self.CloseAllTime .. "s)")
    if self.CloseAllTime == -1 then
      self:CloseRankUI()
    end
  end
end

function ScoreRankMainView:CloseRankUI()
  GetInst("MiniUIManager"):CloseUI("ScoreRankMainAutoGen")
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  if GetInst("MiniUIManager"):GetCtrl("clubMain") then
    GetInst("MiniUIManager"):GetCtrl("clubMain"):ResetALLFraction()
  end
end
