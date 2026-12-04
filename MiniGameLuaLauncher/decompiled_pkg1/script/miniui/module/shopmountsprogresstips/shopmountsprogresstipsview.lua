local shopMountsProgressTipsView = Class("shopMountsProgressTipsView", ClassList.UIBaseView)

function shopMountsProgressTipsView:Create(param)
  return ClassList.shopMountsProgressTipsView.new(param)
end

function shopMountsProgressTipsView:Init(param)
  self.super:Init(param)
  self.ProgressLength = 390
end

function shopMountsProgressTipsView:showMountsInfo(mountsId, mountsNum, mountsAddNum)
  self:ShowOpenAni()
  self:ShowCaidaiAni()
  self:ShowNameAndProgress(mountsId, mountsNum, mountsAddNum)
  self:ShowHorseActor(mountsId)
end

function shopMountsProgressTipsView:ShowOpenAni()
  local content = self.root:getChild("content")
  GTween:to(0.1, 1, 0.3):setTarget(content, ScaleX_TweenPropType):setRepeat(0)
  local txtTitle = self.root:getChild("content"):getChild("txtTitle")
  txtTitle:setText(GetS(70743))
end

function shopMountsProgressTipsView:ShowCaidaiAni()
  local ani_caidai = self.root:getChild("ani_caidai")
  ani_caidai:setVisible(true)
  ani_caidai:setPlaying(true)
  ani_caidai:setPlaySettings(0, -1, 1)
  GetInst("MiniUIScheduler"):regPrivate(self.root, function()
    if ani_caidai then
      ani_caidai:setVisible(false)
      ani_caidai:setPlaying(false)
    end
  end, 0.7, 0, nil, false)
end

function shopMountsProgressTipsView:ShowNameAndProgress(mountsId, mountsNum, mountsAddNum)
  local horseDef = DefMgr:getStoreHorseByID(mountsId)
  if not horseDef then
    return
  end
  local monsterDef = MonsterCsv:get(mountsId)
  if not monsterDef then
    return
  end
  local txtName = self.root:getChild("content"):getChild("txtName")
  txtName:setText(monsterDef.Name)
  local needNum = horseDef.UnlockNum
  local ItemID = horseDef.UnlockItemID
  local hasNum = mountsNum
  if needNum <= hasNum then
    hasNum = needNum
  end
  local txtCount = self.root:getChild("content"):getChild("txtCount")
  txtCount:setText(hasNum .. "/" .. needNum)
  local curLen = self.ProgressLength * ((hasNum - mountsAddNum) / needNum)
  local endLen = self.ProgressLength * (hasNum / needNum)
  local progressBar = self.root:getChild("content"):getChild("progressBar")
  GTween:to(curLen, endLen, 1):setTarget(progressBar, Width_TweenPropType):setRepeat(0)
end

function shopMountsProgressTipsView:ShowHorseActor(mountsId)
  local StoreFrameRoleView = self.root:getChild("content"):getChild("mountsView")
  if not StoreFrameRoleView.getOrInitModelView then
    return
  end
  local horse = UIActorBodyManager:getHorseBodyWithoutCache(mountsId)
  local view = StoreFrameRoleView:getOrInitModelView()
  if view then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      view:attachActorBody(horse, 0, false)
    else
      horse:attachUIModelView(view, 0, false)
    end
    view:setRotateAngle(40)
  end
  local pos, scale = self:GetActorInfo(mountsId)
  view:setActorPosition(pos.x, pos.y, pos.z)
  horse:setScale(scale)
end

function shopMountsProgressTipsView:ReleaseHorseActor()
  local StoreFrameRoleView = self.root:getChild("content"):getChild("mountsView")
  local view = StoreFrameRoleView:getOrInitModelView()
  if view then
    local body = view:getActorBody()
    body = tolua.cast(body, "ActorBody")
    if body then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        view:detachActorBody()
      else
      end
      UIActorBodyManager:releaseSkinBodyWithoutCache(body)
    end
  end
end

function shopMountsProgressTipsView:GetActorInfo(mountsId)
  local pos = {
    x = 0,
    y = 0,
    z = 0
  }
  local scale = 0.5
  if 3491 <= mountsId and mountsId <= 3492 then
    scale = 0.2
  elseif 3479 <= mountsId and mountsId <= 3480 then
    pos = {
      x = 0,
      y = -70,
      z = 0
    }
  elseif mountsId == 4523 then
    pos = {
      x = 0,
      y = 50,
      z = 0
    }
  elseif mountsId == 4521 or mountsId == 4518 or mountsId == 3497 or 4536 <= mountsId and mountsId <= 4537 then
    scale = 0.4
  elseif mountsId == 3487 or 3446 <= mountsId and mountsId <= 3447 or 3443 <= mountsId and mountsId <= 3444 then
    scale = 0.7
    pos = {
      x = 0,
      y = 20,
      z = 0
    }
  elseif 3434 <= mountsId and mountsId <= 3435 then
    scale = 0.7
    pos = {
      x = 0,
      y = 50,
      z = 0
    }
  elseif 4550 <= mountsId and mountsId <= 4551 then
    scale = 0.4
    pos = {
      x = 10,
      y = -50,
      z = 0
    }
  end
  return pos, scale
end
