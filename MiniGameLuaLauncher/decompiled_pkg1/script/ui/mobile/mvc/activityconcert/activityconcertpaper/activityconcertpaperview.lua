local ActivityConcertPaperView = Class("ActivityConcertPaperView", ClassList.UIBaseView)

function ActivityConcertPaperView:Create(params)
  local obj = ClassList.ActivityConcertPaperView.new(params)
  obj:AfterInit()
  return obj
end

function ActivityConcertPaperView:Init(param)
  self.super:Init(param)
end

function ActivityConcertPaperView:AfterInit()
  print("=======ActivityConcertPaperView:Init()=======")
  self.widget = {}
  self.timeDownTick = 0
  self.playerTitleOffset = 10
  self.playerTitleSpeed = 1
  self:InitWidgets()
end

function ActivityConcertPaperView:GetDeepChild(parent, ...)
  if not parent then
    return nil
  end
  local arg = {
    ...
  }
  arg = table.concat(arg)
  return self:GetChild(arg, parent)
end

function ActivityConcertPaperView:InitWidgets()
  local contentFrame = self:GetDeepChild(self.root, "ContentFrame")
  self.widget.closeBtn = self:GetDeepChild(contentFrame, "CloseBtn")
  self.widget.dModelView = self:GetDeepChild(contentFrame, "Player3D", "ModelView")
  self.widget.actHint = self:GetDeepChild(contentFrame, "HintFrame", "Rich")
  self.widget.actHint:setCenterLine(true)
  self.widget.actPic = self:GetDeepChild(contentFrame, "RtBg", "Pic")
  self.widget.actTimeHint = self:GetDeepChild(contentFrame, "RtBg", "TimeHint")
  self.widget.actTimeHint:setCenterLine(true)
  self.widget.actDescSlide = self:GetDeepChild(contentFrame, "RtBg", "DescSlide")
  self.widget.actDescSlidePlane = self:GetDeepChild(self.widget.actDescSlide, "Plane")
  self.widget.actDesc = self:GetDeepChild(self.widget.actDescSlide, "Info")
  self.widget.mscPlayerFrame = self:GetDeepChild(contentFrame, "RtBg", "MusicPlayer")
  self.widget.mscPlayerBtn = self:GetDeepChild(self.widget.mscPlayerFrame, "Btn")
  self.widget.mscPlayerPlay = self:GetDeepChild(self.widget.mscPlayerBtn, "Normal")
  self.widget.mscPlayerStop = self:GetDeepChild(self.widget.mscPlayerBtn, "CheckedBG")
  self.widget.mscPlayerPlay:Show()
  self.widget.mscPlayerStop:Hide()
  self.widget.mscTitleFrame = self:GetDeepChild(self.widget.mscPlayerFrame, "ShowTitle")
  self.widget.mscTitles1 = self:GetDeepChild(self.widget.mscTitleFrame, "1")
  self.widget.mscTitles2 = self:GetDeepChild(self.widget.mscTitleFrame, "2")
  self.widget.mscTitles2:Hide()
  self.widget.joinBtn = self:GetDeepChild(contentFrame, "RtBg", "JoinBtn")
end

function ActivityConcertPaperView:Refresh()
  self:ShowSkinModel()
  self:RefreshContent()
  self:RefreshTimeTick()
end

function ActivityConcertPaperView:OnUpdate(dt)
  self.timeDownTick = self.timeDownTick + dt
  if self.timeDownTick % 0.2 == 0 then
    self:RefreshTimeTick()
    self.timeDownTick = 0
  end
  if self.widget.mscTitles2:IsShown() then
    local tb = {
      self.widget.mscTitles1,
      self.widget.mscTitles2
    }
    for index, txtObj in ipairs(tb) do
      local w = txtObj:GetWidth()
      local x = txtObj:GetAnchorOffsetX()
      if x < -1 * (w + self.playerTitleOffset) then
        x = w + self.playerTitleOffset
      else
        x = x - self.playerTitleSpeed
      end
      txtObj:SetPoint("left", self.widget.mscTitleFrame:GetName(), "left", x, 0)
    end
  end
end

function ActivityConcertPaperView:GetDModelRotateAngle(angle)
  return self.widget.dModelView:getRotateAngle()
end

function ActivityConcertPaperView:SetDModelRotateAngle(angle)
  self.widget.dModelView:setRotateAngle(angle)
end

function ActivityConcertPaperView:ReleaseModelActorBody()
  local modeview = self.widget.dModelView
  local actor = modeview:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  if actor then
    print("detachUIModelView ", modeview:GetName(), actor)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modeview:detachActorBody(actor)
    else
      actor:detachUIModelView(modeview)
    end
    UIActorBodyManager:releaseSkinBodyWithoutCache(actor)
    actor = nil
  end
end

function ActivityConcertPaperView:ShowSkinModel()
  self:ReleaseModelActorBody()
  local modeview = self.widget.dModelView
  modeview:setCameraWidthFov(30)
  modeview:setCameraLookAt(0, 220, -1200, 0, 128, 0)
  modeview:setActorPosition(0, 90, -600)
  local skinModel = AccountManager:getRoleSkinModel()
  local model = AccountManager:getRoleModel()
  if 0 < skinModel then
    player = UIActorBodyManager:getSkinBodyWithoutCache(skinModel)
  else
    player = UIActorBodyManager:getRoleBodyWithoutCache(model - 1)
  end
  if player then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modeview:attachActorBody(player, 0, false)
    else
      player:attachUIModelView(modeview, 0, false)
    end
    player:setScale(1)
    modeview:playActorAnim(100100, 0)
    self:SetDModelRotateAngle(0)
  else
    return
  end
end

function ActivityConcertPaperView:RefreshContent()
  local contentCfg = ActivityConcertMgr:GetContentCfg()
  ActivityConcertMgr:DownloadPic(contentCfg.spreadImg, self.widget.actPic)
  self.widget.actHint:SetText(contentCfg.activityHint, 255, 242, 255)
  self.widget.actDesc:SetText(contentCfg.concertDesc, 61, 69, 70)
  local defaultHeight = self.widget.actDescSlide:GetHeight()
  local totalHeight = self.widget.actDesc:GetTotalHeight()
  local heightEx = defaultHeight < totalHeight and totalHeight / defaultHeight + 0.1 or 1
  self.widget.actDescSlidePlane:SetHeightEx(heightEx)
  self.widget.actDesc:SetHeightEx(heightEx)
end

function ActivityConcertPaperView:RefreshTimeTick()
  if ActivityConcertMgr:CheckIsInActivityPeroid() then
    local concertStep, lefttime = ActivityConcertMgr:GetConcertPlayPeroid()
    if concertStep == -1 then
      self.widget.actTimeHint:SetText("#c00f3ff\229\188\128\229\167\139\229\128\146\232\174\161\230\151\182:#cfdffca" .. ActivityConcertMgr:Time2HourMinSec(lefttime))
      self.widget.joinBtn:Disable()
    elseif concertStep == 0 then
      self.widget.actTimeHint:SetText("#c00f3ff\230\188\148\229\135\186\229\128\146\232\174\161\230\151\182:#cfdffca" .. ActivityConcertMgr:Time2HourMinSec(lefttime))
    else
      self.widget.actTimeHint:SetText("#c00f3ff\230\188\148\229\135\186\229\183\178\231\187\147\230\157\159")
    end
    if ActivityConcertMgr:CheckIsInConcertJoinPeroid() then
      self.widget.joinBtn:Enable()
    else
      self.widget.joinBtn:Disable()
    end
  else
    self.widget.actTimeHint:SetText("#c00f3ff\230\180\187\229\138\168\230\156\170\229\188\128\229\144\175")
  end
end

function ActivityConcertPaperView:SetMusicTitle(text)
  if text == self.widget.mscTitles1:GetText() then
    return
  end
  local widthLimit = self.widget.mscTitleFrame:GetWidth() + 4
  local tb = {
    self.widget.mscTitles1,
    self.widget.mscTitles2
  }
  local h = tb[1]:GetHeight()
  local scy = h / tb[1]:GetTextExtentHeight(text)
  local desw = tb[1]:GetTextExtentWidth(text) * scy
  for index, txtObj in ipairs(tb) do
    txtObj:SetText(text)
    txtObj:SetSize(desw, h)
    txtObj:SetPoint("left", self.widget.mscTitleFrame:GetName(), "left", 0, 0)
  end
  if widthLimit >= desw then
    self.widget.mscTitles2:Hide()
  else
    self.widget.mscTitles2:Show()
    self.widget.mscTitles2:SetPoint("left", self.widget.mscTitleFrame:GetName(), "left", desw + self.playerTitleOffset, 0)
  end
end

function ActivityConcertPaperView:MusicPlayerPlaying(text)
  self.widget.mscPlayerPlay:Show()
  self.widget.mscPlayerStop:Hide()
  self:SetMusicTitle(text)
end

function ActivityConcertPaperView:MusicPlayerLoading(text)
  text = text and text .. " \229\138\160\232\189\189\228\184\173" or "\229\138\160\232\189\189\228\184\173"
  self.widget.mscPlayerPlay:Show()
  self.widget.mscPlayerStop:Hide()
  self:SetMusicTitle(text)
end

function ActivityConcertPaperView:MusicPlayerStoped()
  self.widget.mscPlayerPlay:Hide()
  self.widget.mscPlayerStop:Show()
end

function ActivityConcertPaperView:MusicPlayerPaused()
  self.widget.mscPlayerPlay:Hide()
  self.widget.mscPlayerStop:Show()
end
