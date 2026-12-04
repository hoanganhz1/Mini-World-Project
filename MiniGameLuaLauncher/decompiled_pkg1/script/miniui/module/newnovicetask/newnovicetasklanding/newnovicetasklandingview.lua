local NewNoviceTaskLandingView = Class("NewNoviceTaskLandingView", ClassList.UIBaseView)

function NewNoviceTaskLandingView:Create(param)
  return ClassList.NewNoviceTaskLandingView.new(param)
end

function NewNoviceTaskLandingView:Init(param)
  self.super:Init(param)
  local root = param.root
  if root then
    root:makeFullScreen()
    root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(6100)
end

function NewNoviceTaskLandingView:SetPageView(index)
  self.widgets.taskPage:setVisible(index == 0)
  self.widgets.mapPage:setVisible(index == 1)
end

function NewNoviceTaskLandingView:OnStart()
  if get_game_lang() == gb_enumLang.LANGUAGE_THA then
    self.widgets.txtGetAll:setFontSize(30)
    self.widgets.skinName1:setFontSize(30)
    self.widgets.skinName2:setFontSize(30)
    self.widgets.skinName3:setFontSize(30)
    self.widgets.progressTipText:setFontSize(30)
  end
end

function NewNoviceTaskLandingView:UpdateTaskTime(remaintime)
  if 0 < remaintime then
    local day = math.floor(remaintime / 86400)
    local hours = math.floor(remaintime / 3600) % 24
    local minutes = math.floor(remaintime / 60) % 60
    if not tolua.isnull(self.widgets.title) then
      self.widgets.title:setText(GetS(1001213, day, hours, minutes))
    end
  elseif not tolua.isnull(self.widgets.title) then
    self.widgets.title:setText(GetS(1001214))
  end
end

function NewNoviceTaskLandingView:UpdateTaskPageBg()
  self.root:SetFrameStrata(FS_HIGH)
  self.widgets.taskPageBg:setURL("ui/mobile/texture0/bigtex/board_welfare_activity.png")
end

function NewNoviceTaskLandingView:GetActorView()
  return self.widgets.modelview:getOrInitModelView()
end

function NewNoviceTaskLandingView:DetachView()
  local actorView = self:GetActorView()
  if actorView and self.actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:detachActorBody(self.actor)
    else
      self.actor:detachUIModelView(actorView)
    end
  end
end

function NewNoviceTaskLandingView:InitActor()
  self:DetachView()
  local actorViewDef = self.actorViewdefine
  self.actor = UIActorBodyManager:getAvatarBody(actorViewDef.actorId, false)
  self.actor:setBodyType(actorViewDef.actorBodyType)
  self.actor:setScale(actorViewDef.actorScale)
  self.actor:addAnimModel(actorViewDef.actorAnimType)
  self.actor:playAnimBySeqId(actorViewDef.actorAnimId)
  self.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[1].partId, actorViewDef.actorDefaultSkin[1].partType)
  self.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[2].partId, actorViewDef.actorDefaultSkin[2].partType)
  self.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[3].partId, actorViewDef.actorDefaultSkin[3].partType)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self:GetActorView():attachActorBody(self.actor, 0, false)
  else
    self.actor:attachUIModelView(self:GetActorView(), 0, false)
  end
  self:GetActorView():setCameraWidthFov(actorViewDef.cameraWidthFov)
  self:GetActorView():setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
  self:GetActorView():setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
  self:GetActorView():setRotateAngle(actorViewDef.actorRotateAngle)
end

function NewNoviceTaskLandingView:SetModelSkin(param_)
  local param = {
    body = self.actor,
    actorView = self:GetActorView()
  }
  for k, v in pairs(param_) do
    param[k] = v
  end
  if param.isUse then
    GetInst("AvatarBodyManager"):AddSkinPart(param)
  else
    GetInst("AvatarBodyManager"):DelSkinPart(param)
  end
end

function NewNoviceTaskLandingView:setSkinBtns(index)
  local btns = {
    self.widgets.n39N39,
    self.widgets.n39N42,
    self.widgets.n39N44
  }
  for i = 1, 3 do
    btns[i]:getChild("n7"):setVisible(i == index)
  end
end

function NewNoviceTaskLandingView:disableSkinBtns(index)
  local btns = {
    self.widgets.n39N39,
    self.widgets.n39N42,
    self.widgets.n39N44
  }
  local btnIcons = {
    self.widgets.icon1,
    self.widgets.icon2,
    self.widgets.icon3
  }
  local receivedIcons = {
    self.widgets.receivedIcon1,
    self.widgets.receivedIcon2,
    self.widgets.receivedIcon3
  }
  for i = 1, 3 do
    btns[i]:setTouchable(false)
    btnIcons[i]:setGrayed(i ~= index)
    receivedIcons[i]:setVisible(i == index)
  end
end

function NewNoviceTaskLandingView:setSkinName(index)
  local final_suit_award = GetInst("UserTaskDataManager"):GetNewNoviceTaskStatus().final_suit_award[index]
  local skinNames = {
    self.widgets.skinName1,
    self.widgets.skinName2,
    self.widgets.skinName3
  }
  local skinBgs = {
    self.widgets.skinName1Bg,
    self.widgets.skinName2Bg,
    self.widgets.skinName3Bg
  }
  for i = 1, 3 do
    v = final_suit_award[i]
    if v then
      local itemDef = DefMgr:getItemDef(v.itemId)
      skinNames[i]:setText(itemDef.Name)
      skinNames[i]:setVisible(true)
      skinBgs[i]:setVisible(true)
    else
      skinNames[i]:setVisible(false)
      skinBgs[i]:setVisible(false)
    end
  end
  if index == 1 then
    self.widgets.noviceExclusiveBg:setVisible(true)
    self.widgets.noviceExclusiveText:setVisible(true)
  elseif index == 2 then
    self.widgets.noviceExclusiveBg:setVisible(true)
    self.widgets.noviceExclusiveText:setVisible(true)
  elseif index == 3 then
    self.widgets.noviceExclusiveBg:setVisible(false)
    self.widgets.noviceExclusiveText:setVisible(false)
  end
end

function NewNoviceTaskLandingView:setGetAllBtn(tasks)
  local num = 0
  for i, v in ipairs(tasks) do
    if v.status == 1 then
      num = num + 1
    end
  end
  if 0 < num then
    self.widgets.getAllBtn:setGrayed(false)
    self.widgets.getAllBtn:setTouchable(true)
    self.widgets.getAllBtnRedDot:setVisible(true)
    self.widgets.getAllBtnNum:setVisible(true)
    self.widgets.getAllBtnNum:setText(num)
  else
    self.widgets.getAllBtn:setGrayed(true)
    self.widgets.getAllBtn:setTouchable(false)
    self.widgets.getAllBtnRedDot:setVisible(false)
    self.widgets.getAllBtnNum:setVisible(false)
  end
end

function NewNoviceTaskLandingView:setFinalAwardBtn(status, progress, target)
  self.widgets.progress:setVisible(false)
  self.widgets.claimSkinBtn:setVisible(false)
  if status == 0 then
    self.widgets.progress:setVisible(true)
    self.widgets.progressText:setText(progress .. "/" .. target)
    self.widgets.progressbar:setWidth(progress / target * 240)
  else
    self.widgets.claimSkinBtn:setVisible(true)
    if status == 2 then
      self.widgets.claimSkinBtn:setTitle(GetS(1001215))
      standReportEvent("9906", "NAVICETASK", "DressButton", "view")
    else
      standReportEvent("9906", "NAVICETASK", "GetsuitButton", "view")
    end
  end
end
