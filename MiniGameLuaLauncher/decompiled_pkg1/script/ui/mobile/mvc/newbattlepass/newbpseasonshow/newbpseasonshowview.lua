local NewBPSeasonShowView = Class("NewBPSeasonShowView", ClassList.UIBaseView)

function NewBPSeasonShowView:Create(param)
  return ClassList.NewBPSeasonShowView.new(param)
end

function NewBPSeasonShowView:Init(param)
  self.Panel = getglobal("NewBPSeasonShow")
  self.Bkg = self:GetChild("Bkg", self.Panel)
  self.BkgLogo = self:GetChild("BkgLogo", self.Panel)
  self.ActorPanel = self:GetChild("ActorPanel", self.Panel)
  self.ActorPanelView = self:GetChild("View", self.ActorPanel)
  self.ActorPanelView_Right = self:GetChild("ViewRight", self.ActorPanel)
  self.ActorPanelRotateBtn = self:GetChild("RotateBtn", self.ActorPanel)
  self.ActorPanelRotateRightBtn = self:GetChild("RotateRightBtn", self.ActorPanel)
  self.Logo = self:GetChild("Logo", self.ActorPanel)
  self.Name = self:GetChild("Name", self.ActorPanel)
  self.NameRight = self:GetChild("NameRight", self.ActorPanel)
  self.NameBg = self:GetChild("NameBg", self.ActorPanel)
  self.NameRightBg = self:GetChild("NameBg_Right", self.ActorPanel)
  self.ActorPanelView:setActorPosition(-80, 30, 0)
  self.ActorPanelView_Right:setActorPosition(100, 30, 0)
end

function NewBPSeasonShowView:SetTexture(url, icon)
  local filePath = g_photo_root .. getHttpUrlLastPart(url) .. "_"
  if gFunc_isFileExist(filePath) then
    icon:SetTexture(filePath)
  else
    local function downloadFinish()
      if gFunc_isFileExist(filePath) then
        icon:SetTexture(filePath)
      end
    end
    
    ns_http.func.downloadPng(url, filePath, nil, nil, downloadFinish)
  end
end

function NewBPSeasonShowView:Refresh()
  local Setting = GetInst("NewBattlePassDataManager"):GetBPConfBySeasonId()
  if Setting then
    self:onRefreshBg()
    if GetNewBpABResult() then
      if Setting.New_SeasonNamePic1 then
        self:SetTexture(Setting.New_SeasonNamePic1, self.BkgLogo)
      end
    elseif Setting.SeasonNamePic1 then
      self.BkgLogo:SetTexture(string.format("ui/mobile/texture0/bigtex/%s.png", Setting.SeasonNamePic1))
    end
    if GetNewBpABResult() then
      if Setting.New_SeasonNamePic2 then
        self:SetTexture(Setting.New_SeasonNamePic2, self.Logo)
      end
    elseif Setting.SeasonNamePic2 then
      self.Logo:SetTexture(string.format("ui/mobile/texture0/bigtex/%s.png", Setting.SeasonNamePic2))
    end
    if Setting.ModelName then
      local temp = split(Setting.ModelName, ",")
      if temp then
        self.Name:SetText(temp[1] or "")
        self.NameRight:SetText(temp[2] or "")
      end
    end
    if Setting.SeasonNamePic4 then
      local param = loadstring("return" .. Setting.SeasonNamePic4)()
      if param then
        if param[1] then
          self.NameBg:SetTexture(string.format("ui/mobile/texture0/bigtex/%s.png", param[1]))
          self.NameRightBg:SetTexture(string.format("ui/mobile/texture0/bigtex/%s.png", param[1]))
        end
        if param[2] and param[3] then
          self.NameBg:SetSize(param[2], param[3])
          self.NameRightBg:SetSize(param[2], param[3])
        end
        if param[4] and param[5] then
          self.Name:SetPoint("center", self.NameBg:GetName(), "center", param[4], param[5])
          self.NameRight:SetPoint("center", self.NameRightBg:GetName(), "center", param[4], param[5])
        end
        if param[6] and param[7] and param[8] then
          self.Name:SetTextColor(param[6], param[7], param[8])
          self.NameRight:SetTextColor(param[6], param[7], param[8])
        end
      end
    else
    end
  end
end

function NewBPSeasonShowView:SetBkg(index)
  if index == 1 then
    self.BkgLogo:Show()
    self.Bkg:Hide()
  else
    self.BkgLogo:Hide()
    self.Bkg:Show()
  end
end

function NewBPSeasonShowView:GetActorPanelView()
  return self.ActorPanelView
end

function NewBPSeasonShowView:GetActorPanelView_Right()
  return self.ActorPanelView_Right
end

function NewBPSeasonShowView:GetActorPanel()
  return self.ActorPanel
end

function NewBPSeasonShowView:SetActorVisible(isShow)
  if isShow then
    self.ActorPanelView:Show()
    self.ActorPanelRotateBtn:Enable()
    local modelId = GetInst("NewBattlePassDataManager"):GetCurSeasonBigReward(1)
    if modelId then
      local skinDef = RoleSkinCsv:get(modelId)
      if skinDef then
        self.ActorBody = UIActorBodyManager:getSkinBodyWithoutCache(skinDef.ID)
        if self.ActorBody then
          if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
            self.ActorPanelView:attachActorBody(self.ActorBody, 0, false)
          else
            self.ActorBody:attachUIModelView(self.ActorPanelView, 0, false)
          end
          self.ActorBody:setScale(self.define.ShowSkinSetting.actorScale)
          GetInst("UIManager"):GetCtrl("NewBattlePass"):PlayRoleSkinSound(string.format(self.define.ShowSkinSetting.soundPath, skinDef.Sound))
        end
        threadpool:work(function()
          threadpool:wait(0.01)
        end)
      end
    end
  else
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.ActorPanelView:detachActorBody(self.ActorBody, 0)
    else
      self.ActorBody:detachUIModelView(self.ActorPanelView, 0)
    end
    if self.ActorBody then
      UIActorBodyManager:releaseSkinBodyWithoutCache(self.ActorBody)
      self.ActorBody = nil
    end
    self.ActorPanelView:Hide()
    self.ActorPanelRotateBtn:Disable()
  end
end

function NewBPSeasonShowView:SetActorVisible_Right(isShow)
  if isShow then
    self.ActorPanelView_Right:Show()
    self.ActorPanelRotateRightBtn:Enable()
    local modelId = GetInst("NewBattlePassDataManager"):GetCurSeasonBigReward(2)
    if modelId then
      local skinDef = RoleSkinCsv:get(modelId)
      if skinDef then
        self.ActorBody_Right = UIActorBodyManager:getSkinBodyWithoutCache(skinDef.ID)
        if self.ActorBody_Right then
          if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
            self.ActorPanelView_Right:attachActorBody(self.ActorBody_Right, 0, false)
          else
            self.ActorBody_Right:attachUIModelView(self.ActorPanelView_Right, 0, false)
          end
          self.ActorBody_Right:setScale(self.define.ShowSkinSetting.actorScale)
          GetInst("UIManager"):GetCtrl("NewBattlePass"):PlayRoleSkinSound(string.format(self.define.ShowSkinSetting.soundPath, skinDef.Sound))
          threadpool:work(function()
            threadpool:wait(0.01)
          end)
        end
      end
    end
  else
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.ActorPanelView_Right:detachActorBody(self.ActorBody_Right, 0)
    else
      self.ActorBody_Right:detachUIModelView(self.ActorPanelView_Right, 0)
    end
    if self.ActorBody_Right then
      UIActorBodyManager:releaseSkinBodyWithoutCache(self.ActorBody_Right)
      self.ActorBody_Right = nil
    end
    self.ActorPanelView_Right:Hide()
    self.ActorPanelRotateRightBtn:Disable()
  end
end

function NewBPSeasonShowView:onRefreshBg()
  if not self.Bkg then
    return
  end
  local Setting = GetInst("NewBattlePassDataManager"):GetBPConfBySeasonId()
  if Setting.Seasonal and Setting.Seasonal ~= "" and BPDownLoadImgType.Bg and BPDownLoadImgType.Bg ~= "" then
    local ret = GetInst("NewBattlePassDataManager"):SetPicOldUI(BPDownLoadImgType.Bg, self.Bkg)
    if ret then
      return
    end
  end
  if Setting.SeasonBg and Setting.SeasonBg ~= "" then
    local bgPath = string.format("ui/mobile/texture0/bigtex/%s.png", Setting.SeasonBg)
    if gFunc_isFileExist(bgPath) then
      self.Bkg:SetTexture(bgPath)
      return
    end
  end
  local nativePath = "ui/mobile/texture0/bigtex/bg_battlepass.png"
  if gFunc_isFileExist(nativePath) then
    self.Bkg:SetTexture(nativePath)
    return
  end
end
