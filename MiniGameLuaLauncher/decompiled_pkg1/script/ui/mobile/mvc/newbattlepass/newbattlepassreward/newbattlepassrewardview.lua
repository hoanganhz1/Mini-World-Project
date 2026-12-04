local NewBattlePassRewardView = Class("NewBattlePassRewardView", ClassList.UIBaseView)

function NewBattlePassRewardView:Create(param)
  return ClassList.NewBattlePassRewardView.new(param)
end

function NewBattlePassRewardView:Init(param)
  self.panlName = "NewBattlePassReward"
  self.panelUI = getglobal(self.panlName)
  self.listView = getglobal(self.panlName .. "List")
  self.listViewPanel = getglobal(self.panlName .. "ListPlane")
  self.AllRewardBtnBtn = getglobal(self.panlName .. "GetAllRewardBtnBtn")
end

function NewBattlePassRewardView:GetRewardListView()
  return self.listView
end

function NewBattlePassRewardView:UpdateRewardListPosition(curLevel, totalLevel, count)
  local def = self.define.ListViewDefine
  local width = 0
  if 5 < curLevel and 5 <= totalLevel - curLevel then
    width = def.cellWidth * (4 - curLevel + 3 - count) - 65
  elseif totalLevel - curLevel < 5 then
    width = def.cellWidth * (4 - (totalLevel - 4) + 3 - count) - 10
  end
  self.listView:setCurOffsetX(width)
end

function NewBattlePassRewardView:ResetCellData(cell, rewardData, level, curLevel, count, isResetPanel)
  if cell and rewardData then
    local Level = self:GetChild("Level", cell)
    local ProgressLight = self:GetChild("ProgressLight", cell)
    local ProgressIconLight = self:GetChild("ProgressIconLight", cell)
    local ProgressDark = self:GetChild("ProgressDark", cell)
    local ProgressIconDark = self:GetChild("ProgressIconDark", cell)
    local RewardBtn = self:GetChild("RewardBtn", cell)
    local RewardBtn_Icon = self:GetChild("Icon", RewardBtn)
    local RewardBtn_Num = self:GetChild("Num", RewardBtn)
    local levelColor
    if level <= curLevel then
      levelColor = self.define.ProgressDefine.darkColor
      ProgressLight:Show()
      ProgressIconLight:Show()
      ProgressDark:Hide()
      ProgressIconDark:Hide()
    else
      levelColor = self.define.ProgressDefine.lightColor
      ProgressLight:Hide()
      ProgressIconLight:Hide()
      ProgressDark:Show()
      ProgressIconDark:Show()
    end
    Level:SetText(level)
    Level:SetTextColor(levelColor.r, levelColor.g, levelColor.b)
    local LevelReward = rewardData.LevelReward
    SetItemIcon(RewardBtn_Icon, LevelReward.ItemId)
    RewardBtn_Num:SetText("x" .. LevelReward.ItemNum)
    RewardBtn:SetClientString(level .. "_0")
    local state = GetInst("NewBattlePassDataManager"):GetBPPlayerRewardStateByLevel(level, 0)
    if state and state == 1 then
      RewardBtn:Show()
    else
      RewardBtn:Hide()
    end
    local AddedReward = rewardData.AddedReward
    local isHaveCard = GetInst("NewBattlePassDataManager"):IsBPPlayerHaveCard()
    if level == 1 and 1 < count and AddedReward then
      for i = 1, 3 do
        local ExRewardBtn = self:GetChild("ExRewardBtn" .. i, cell)
        if ExRewardBtn and AddedReward[i] then
          local ExRewardBtn_Bg = self:GetChild("Bg", ExRewardBtn)
          local ExRewardBtn_Gray = self:GetChild("Gray", ExRewardBtn)
          local ExRewardBtn_Check = self:GetChild("Check", ExRewardBtn)
          local ExRewardBtn_Light = self:GetChild("Light", ExRewardBtn)
          local ExRewardBtn_Icon = self:GetChild("Icon", ExRewardBtn)
          local ExRewardBtn_Num = self:GetChild("Num", ExRewardBtn)
          local ExRewardBtn_Lock = self:GetChild("Lock", ExRewardBtn)
          local ExRewardBtn_FreeBg = self:GetChild("FreeBg", ExRewardBtn)
          local ExRewardBtn_FreeTip = self:GetChild("FreeTip", ExRewardBtn)
          local ExRewardBtn_Receive = self:GetChild("Receive", ExRewardBtn)
          SetItemIcon(ExRewardBtn_Icon, AddedReward[i].ItemId)
          ExRewardBtn_Num:SetText("x" .. AddedReward[i].ItemNum)
          ExRewardBtn_Light:Hide()
          if rewardData.Quality == 1 then
            ExRewardBtn_Bg:SetTexUV("frame_Unselected_yellow")
          elseif rewardData.Quality == 2 then
            ExRewardBtn_Bg:SetTexUV("frame_Unselected_purple")
          else
            ExRewardBtn_Bg:SetTexUV("frame_Unselected_bule")
          end
          if rewardData.Quality <= 2 then
            ExRewardBtn:SetSize(111, 97)
          else
            ExRewardBtn:SetSize(96, 84)
          end
          local isRecived = false
          local state = GetInst("NewBattlePassDataManager"):GetBPPlayerRewardStateByLevel(level, i)
          if state and state == 1 or level <= curLevel and not isHaveCard and rewardData.IsPay == 1 then
            ExRewardBtn_Check:Hide()
            ExRewardBtn_Gray:Hide()
            ExRewardBtn_Receive:SetTexture("ui/mobile/effect/plant_fruit_1.png")
            ExRewardBtn_Receive:SetUVAnimation(100, true)
            ExRewardBtn_Receive:Show()
          elseif level <= curLevel and (rewardData.IsPay == 0 or isHaveCard and rewardData.IsPay == 1) then
            isRecived = true
            ExRewardBtn_Check:Show()
            ExRewardBtn_Gray:Show()
            ExRewardBtn_Receive:Hide()
          else
            ExRewardBtn_Check:Hide()
            ExRewardBtn_Gray:Hide()
            ExRewardBtn_Receive:Hide()
          end
          if rewardData.ItemTag == 0 then
            ExRewardBtn_FreeBg:Hide()
            ExRewardBtn_FreeTip:Hide()
          elseif rewardData.ItemTag == 1 then
            ExRewardBtn_FreeBg:Show()
            ExRewardBtn_FreeTip:Show()
            ExRewardBtn_FreeTip:SetText(GetS(70426))
          end
          if rewardData.IsPay == 1 and not isHaveCard then
            ExRewardBtn_Lock:SetTexUV("icon_lock_small")
            ExRewardBtn_Lock:SetColor(255, 255, 255, 255)
            ExRewardBtn_Lock:SetSize(27, 29)
            ExRewardBtn_Lock:SetAngle(0)
            ExRewardBtn_Lock:Show()
          elseif rewardData.IsPay == 0 and not isHaveCard and not isRecived then
            ExRewardBtn_FreeBg:Show()
            ExRewardBtn_FreeTip:Show()
            ExRewardBtn_FreeTip:SetText(GetS(362))
          else
            ExRewardBtn_Lock:Hide()
          end
          ExRewardBtn:SetClientString(level .. "_" .. i)
        end
      end
    elseif AddedReward and AddedReward[1] then
      local ExRewardBtn
      if rewardData.Quality == 1 or rewardData.Quality == 2 then
        ExRewardBtn = self:GetChild("ExRewardBtn1", cell)
        ExRewardBtn:Show()
        self:GetChild("ExRewardBtn2", cell):Hide()
      else
        ExRewardBtn = self:GetChild("ExRewardBtn2", cell)
        ExRewardBtn:Show()
        self:GetChild("ExRewardBtn1", cell):Hide()
      end
      local ExRewardBtn_Check = self:GetChild("Check", ExRewardBtn)
      local ExRewardBtn_Gray = self:GetChild("Gray", ExRewardBtn)
      local ExRewardBtn_Bg = self:GetChild("Bg", ExRewardBtn)
      local ExRewardBtn_Light = self:GetChild("Light", ExRewardBtn)
      local ExRewardBtn_Receive = self:GetChild("Receive", ExRewardBtn)
      local ExRewardBtn_Icon = self:GetChild("Icon", ExRewardBtn)
      local ExRewardBtn_Num = self:GetChild("Num", ExRewardBtn)
      local ExRewardBtn_Lock = self:GetChild("Lock", ExRewardBtn)
      local ExRewardBtn_FreeBg = self:GetChild("FreeBg", ExRewardBtn)
      local ExRewardBtn_FreeTip = self:GetChild("FreeTip", ExRewardBtn)
      ExRewardBtn_Light:Hide()
      if rewardData.Quality == 1 then
        ExRewardBtn_Icon:SetSize(64, 64)
        ExRewardBtn_Bg:SetTexUV("frame_Unselected_yellow")
      elseif rewardData.Quality == 2 then
        ExRewardBtn_Icon:SetSize(64, 64)
        ExRewardBtn_Bg:SetTexUV("frame_Unselected_purple")
      else
        ExRewardBtn_Icon:SetSize(54, 54)
        ExRewardBtn_Bg:SetTexUV("frame_Unselected_bule")
      end
      if rewardData.Quality <= 2 then
        ExRewardBtn:SetSize(111, 97)
      else
        ExRewardBtn:SetSize(96, 84)
      end
      SetItemIcon(ExRewardBtn_Icon, AddedReward[1].ItemId)
      ExRewardBtn_Num:SetText("x" .. AddedReward[1].ItemNum)
      local isRecived = false
      local state = GetInst("NewBattlePassDataManager"):GetBPPlayerRewardStateByLevel(level, 1)
      if state and state == 1 or level <= curLevel and not isHaveCard and rewardData.IsPay == 1 then
        ExRewardBtn_Check:Hide()
        ExRewardBtn_Gray:Hide()
        ExRewardBtn_Receive:SetTexture("ui/mobile/effect/plant_fruit_1.png")
        ExRewardBtn_Receive:SetUVAnimation(100, true)
        ExRewardBtn_Receive:Show()
      elseif level <= curLevel and (rewardData.IsPay == 0 or isHaveCard and rewardData.IsPay == 1) then
        isRecived = true
        ExRewardBtn_Check:Show()
        ExRewardBtn_Gray:Show()
        ExRewardBtn_Receive:Hide()
      else
        ExRewardBtn_Check:Hide()
        ExRewardBtn_Gray:Hide()
        ExRewardBtn_Receive:Hide()
      end
      if rewardData.ItemTag == 0 then
        ExRewardBtn_FreeBg:Hide()
        ExRewardBtn_FreeTip:Hide()
      elseif rewardData.ItemTag == 1 then
        ExRewardBtn_FreeBg:Show()
        ExRewardBtn_FreeTip:Show()
        ExRewardBtn_FreeTip:SetText(GetS(70426))
      end
      if rewardData.IsPay == 1 and not isHaveCard then
        ExRewardBtn_Lock:SetTexUV("icon_lock_small")
        ExRewardBtn_Lock:SetColor(255, 255, 255, 255)
        ExRewardBtn_Lock:SetSize(27, 29)
        ExRewardBtn_Lock:SetAngle(0)
        ExRewardBtn_Lock:Show()
      elseif rewardData.IsPay == 0 and not isHaveCard and not isRecived then
        ExRewardBtn_FreeBg:Show()
        ExRewardBtn_FreeTip:Show()
        ExRewardBtn_FreeTip:SetText(GetS(362))
      else
        ExRewardBtn_Lock:Hide()
      end
      ExRewardBtn:SetClientString(level .. "_1")
    end
  end
  local def = self.define.ListViewDefine
  if 9 <= level and isResetPanel then
    local width = def.cellWidth * count + def.cellWidth * (level - 1)
    self.listViewPanel:SetWidth(width)
  end
end

function NewBattlePassRewardView:UpdateCellSelectStatus(cell, isSelect, quality)
  if not cell then
    return
  end
  local light = self:GetChild("Light", cell)
  if light then
    if isSelect then
      if quality <= 2 then
        cell:SetSize(111, 97)
      else
        cell:SetSize(96, 84)
      end
      light:Hide()
    else
      if quality <= 2 then
        cell:SetSize(133, 116)
      else
        cell:SetSize(115, 100)
      end
      light:Show()
    end
  end
end

function NewBattlePassRewardView:AddRewardCellToList(level, cell)
  if not self.RewardCellList then
    self.RewardCellList = {}
  end
  self.RewardCellList[level] = cell
end

function NewBattlePassRewardView:GetRewardCellByLevel(level, id)
  if self.RewardCellList and self.RewardCellList[level] then
    if id and 0 < id then
      return self:GetChild("ExRewardBtn" .. id, self.RewardCellList[level])
    else
      return self.RewardCellList[level]
    end
  end
  return nil
end

function NewBattlePassRewardView:UpdateGetAllRewardBtnState()
  local isCanReceive = GetInst("NewBattlePassDataManager"):GetBPPlayerRewardList()
  if isCanReceive and next(isCanReceive) and not self.AllRewardBtnBtn:IsShown() then
    self.AllRewardBtnBtn:Show()
    standReportEvent(55, "NEW_BP_REWARD", "AllReceive", "view")
  elseif (not isCanReceive or not next(isCanReceive)) and self.AllRewardBtnBtn:IsShown() then
    self.AllRewardBtnBtn:Hide()
  end
end
