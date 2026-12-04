local ShopARScoreView = Class("ShopARScoreView", ClassList.UIBaseView)

function ShopARScoreView:Create(param)
  return ClassList.ShopARScoreView.new(param)
end

function ShopARScoreView:Init()
  self.ARScoreModelView = getglobal("ShopARScoreModelViewRole")
  self.ARScoreEvaluateFrontGradeView = getglobal("ShopARScoreEvaluateFrontGradeView")
  self.ARScoreSkipHint = getglobal("ShopARScoreSkipHint")
  self.ARScoreEvaluateGradeDes = getglobal("ShopARScoreEvaluateGradeDes")
  self.ARScoreEvaluateRemark = getglobal("ShopARScoreEvaluateRemark")
  self.ARScoreEvaluateGradeScore1 = getglobal("ShopARScoreEvaluateGradeScore1")
  self.ARScoreEvaluateGradeScore2 = getglobal("ShopARScoreEvaluateGradeScore2")
  self.ARScoreEvaluateGradeView = getglobal("ShopARScoreEvaluateGradeView")
  self.ARScoreEvaluateRemarkTitle = getglobal("ShopARScoreEvaluateRemarkTitle")
  self.ARScoreModelViewBg = getglobal("ShopARScoreGradeBg")
  if GetClientInfo():isPC() then
    local icon = getglobal("ShopARScoreRephotographIcon")
    icon:SetTextureHuiresXml("ui/mobile/texture0/shop.xml")
    icon:SetTexUV("icon_open_ar_w")
    icon:SetPoint("left", "ShopARScoreRephotograph", "left", 14, 0)
    local label = getglobal("ShopARScoreRephotographName")
    label:SetText(GetS(20340))
  end
end

function ShopARScoreView:Start()
  self.root:setUpdateTime(1)
end

function ShopARScoreView:ShowARScoreView(CloseTime, texturePath)
  Log("ShowARScoreView")
  local path = texturePath
  local model
  if path then
    if not string.find(path, "/") then
      path = "data/arcamera/" .. path .. ".png_"
    end
    model = UIActorBodyManager:getAvatarBody(99, false)
    model:addAnimModel(2)
    model:setARTexPaht(path)
    model:resetAcotorTexture()
  end
  local path = "particles/ui_df_ar.ent"
  if gFunc_isFileExist(path) then
    self.ARScoreModelViewBg:addBackgroundEffect(path, -1, 100, -295)
  end
  if GetClientInfo().prepareCameraBackground then
    GetClientInfo():prepareCameraBackground()
  end
  GetMusicManager():PlaySound2D("sounds/ar/Marking.ogg", 1)
  local modelView = self.ARScoreModelView
  modelView:setCameraWidthFov(40)
  modelView:setCameraLookAt(0, 220, -1200, 0, 128, 0)
  modelView:setActorPosition(0, 40, -320)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    modelView:attachActorBody(model, 0, false)
  else
    model:attachUIModelView(modelView, 0, false)
  end
  model:setScale(1.2)
  model:playAnimBySeqId(100212)
  model:showSkin("part1", false)
  model:setNeedUpdateSkin(true)
  local fGradeView = self.ARScoreEvaluateFrontGradeView
  local pointModel = UIActorBodyManager:getPointBody(1, false)
  fGradeView:setCameraWidthFov(40)
  fGradeView:setCameraLookAt(0, 0, -500, 0, 0, 0)
  fGradeView:setActorPosition(-20, 10, 0)
  pointModel:stopEffectParticle(true)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    fGradeView:attachActorBody(pointModel, 0, false)
    pointModel:playEffectParticle(1, "ui_fenshu")
  else
    pointModel:attachUIModelView(fGradeView, 0, false)
    pointModel:playEffectParticle(1, "ui_fenshu", fGradeView, -10, 0, 0)
  end
  self.ARScoreSkipHint:SetText(GetS(430) .. " " .. CloseTime .. "s")
  local desText = self.ARScoreEvaluateGradeDes
  desText:SetText("")
  desText:Show()
  local erText = self.ARScoreEvaluateRemark
  local language = get_game_lang()
  erText:Hide()
end

function ShopARScoreView:DetachARBodyModelView()
  local modelView = self.ARScoreModelView
  if pointModel then
    pointModel:stopEffectParticle(true)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelView:detachActorBody()
    else
    end
  end
  if model then
    model:stopEffectParticle(true)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelView:detachActorBody()
    else
    end
  end
end

function ShopARScoreView:stopLoopEffect()
  local gradeView = self.ARScoreEvaluateGradeView
  gradeView:setCameraWidthFov(40)
  gradeView:setCameraLookAt(0, 0, -500, 0, 0, 0)
  gradeView:setActorPosition(-60, 40, 0)
  local pointModel = UIActorBodyManager:getPointBody(2, false)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    gradeView:attachActorBody(pointModel, 0, false)
    pointModel:playEffectParticle(1, "ui_fenshu2")
    gradeView:attachActorBodyToScene(pointModel, 0, 0, 0)
  else
    pointModel:attachUIModelView(gradeView, 0, false)
    pointModel:playEffectParticle(1, "ui_fenshu2", gradeView, 0, 0, 0)
  end
end

function ShopARScoreView:GetARScoreModelView()
  return self.ARScoreModelView
end

function ShopARScoreView:SetSkipHintText(text)
  self.ARScoreSkipHint:SetText(text)
end

function ShopARScoreView:SetGradeDesText(text)
  self.ARScoreEvaluateGradeDes:SetText(text)
end

function ShopARScoreView:SetRemarkTitleText(text)
  self.ARScoreEvaluateRemarkTitle:SetText(text)
end

function ShopARScoreView:SetGradeScore1TextUV(textUV)
  self.ARScoreEvaluateGradeScore1:SetTexUV(textUV)
end

function ShopARScoreView:SetGradeScore2TextUV(textUV)
  self.ARScoreEvaluateGradeScore2:SetTexUV(textUV)
end

function ShopARScoreView:ShowEvaluateRemarkView()
  self.ARScoreEvaluateRemark:Show()
end
