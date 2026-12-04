local MisraDiscountMallView = Class("MisraDiscountMallView", ClassList.UIBaseView)

function MisraDiscountMallView:Create(param)
  return ClassList.MisraDiscountMallView.new(param)
end

function MisraDiscountMallView:Init(param)
  self.super:Init(param)
  self.allOpenIndex = 0
  self.root:SetFrameLevel(1502)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function MisraDiscountMallView:ResetAllOpenIndex()
  self.allOpenIndex = 0
end

function MisraDiscountMallView:InitView()
  self.widgets.bg:setURL("ui/mobile/texture0/bigtex/bg_misradicountbox.png")
  self.widgets.all_screen:setVisible(false)
  self:PlayEnterAnim()
end

function MisraDiscountMallView:PlayEnterAnim()
  self.widgets.box_doudong:setVisible(true)
  self.widgets.misla_text:setVisible(false)
  self.widgets.box_doudong:setPlaySettings(0, -1, 1, -1, function()
    self.widgets.box_doudong:setVisible(false)
    self.widgets.misla_jump:setVisible(true)
    self.widgets.misla_jump:setPlaySettings(0, -1, 1, -1, function()
      self.widgets.misla_text:setVisible(true)
      self.widgets.misla_jump:setVisible(false)
      self.widgets.misla_stand:setVisible(true)
      self.widgets.misla_stand:setPlaySettings(0, -1, -1, -1)
      self.widgets.misla_stand:setPlaying(true)
    end)
    self.widgets.misla_jump:setPlaying(true)
  end)
  self.widgets.box_doudong:setPlaying(true)
end

function MisraDiscountMallView:setMainView(isMain)
  self.widgets.main_controller:setSelectedIndex(isMain and 1 or 0)
  if isMain then
    self.widgets.bg:setURL("ui/mobile/texture0/bigtex/bg_misradiscountmall.png")
  else
    self.widgets.bg:setURL("ui/mobile/texture0/bigtex/bg_misradicountbox.png")
  end
end

function MisraDiscountMallView:setBuyTipsVisible(isVisible)
  self.widgets.bug_tips:setVisible(isVisible)
end

function MisraDiscountMallView:setAgainBtnVisible(isVisible)
  self.widgets.btn_again:setVisible(isVisible)
end

function MisraDiscountMallView:setAdvertBtnVisible(isVisible)
  self.widgets.btn_advert:setVisible(isVisible)
end

function MisraDiscountMallView:setBtnState(isAllOpen, isBuy)
  if isBuy then
    self.widgets.btn_allopen:setVisible(false)
    self.widgets.btn_share:setVisible(isAllOpen)
  else
    self.widgets.btn_allopen:setVisible(not isAllOpen)
    self.widgets.btn_share:setVisible(isAllOpen)
  end
end

function MisraDiscountMallView:ShowTimer(timer)
  self.widgets.text_timer:setText(timer)
end

function MisraDiscountMallView:DetachActorBody(index)
  local modeview, modelViewUI = self:GetModelView(index)
  if modeview == nil then
    return
  end
  local actor = modeview:getActorBody()
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modeview:detachActorBody(actor)
    else
      actor:detachUIModelView(modeview)
    end
    actor = nil
  end
end

function MisraDiscountMallView:GetModelView(index)
  local modeview = self.widgets.modelViewUIs[index]:getOrInitModelView()
  return modeview or nil, self.widgets.modelViewUIs[index]
end

function MisraDiscountMallView:Refresh()
end

function MisraDiscountMallView:ShowCallParnerTime()
end

function MisraDiscountMallView:SetLeftBtnVisible(isVisible)
  self.widgets.btn_left:setVisible(isVisible)
end

function MisraDiscountMallView:SetRightBtnVisible(isVisible)
  self.widgets.btn_right:setVisible(isVisible)
end

function MisraDiscountMallView:CheckLeftRightBtnState(groupData, index)
  local data = GetInst("DiscountMallDataManager"):getDiscountMallData()
  if data.msl_data.index ~= -1 then
    self.widgets.btn_left:setVisible(false)
    self.widgets.btn_right:setVisible(false)
  else
    self.widgets.btn_left:setVisible(1 < index and 1 < #groupData)
    self.widgets.btn_right:setVisible(index < #groupData)
  end
end

function MisraDiscountMallView:SetActorView(actorView)
  self:DetachView(actorView)
  local actorViewDef = self.define.modelView
  local cameraWidthFov = actorViewDef.cameraWidthFov
  local cameraLookAt = actorViewDef.cameraLookAt
  local actorPosition = actorViewDef.actorPosition
  local angle = actorViewDef.actorRotateAngle
  local modelView = actorView:getOrInitModelView()
  modelView:setCameraWidthFov(cameraWidthFov)
  modelView:setCameraLookAt(cameraLookAt[1], cameraLookAt[2], cameraLookAt[3], cameraLookAt[4], cameraLookAt[5], cameraLookAt[6])
  modelView:setActorPosition(actorPosition[1], actorPosition[2], actorPosition[3])
  modelView:setRotateAngle(angle)
end

function MisraDiscountMallView:DetachView(actorView)
  local modelView = actorView:getOrInitModelView()
  if modelView then
    modelView:detachActorBody()
  end
end

function MisraDiscountMallView:ShowModelItem(data, index, buyItem, allOpen)
  if data then
    self.widgets.modelItem[index]:setVisible(true)
    self.widgets.btn_box[index]:setVisible(true)
    self.widgets.skin_open_ctroller[index]:setSelectedIndex(data.skin_id ~= 0 and 1 or 0)
    local modelView = self.widgets.modelViewUIs[index]
    if data.skin_id == 0 then
      self:DetachView(modelView)
      self.widgets.box_color[index]:setSelectedIndex(data.quality)
    else
      self:SetActorView(modelView)
      self:ShowModelView(index, modelView, data.skin_id)
      self:ShowItem(index, data, buyItem, allOpen)
    end
  else
    self.widgets.modelItem[index]:setVisible(false)
  end
end

function MisraDiscountMallView:FindQuality(discount)
  local quality = 0
  for index = 0, 4 do
    if discount >= self.define.discountQuality[index].max then
      quality = index + 1
      if 4 < quality then
        quality = 4
      end
    end
  end
  return quality
end

function MisraDiscountMallView:setBuyBtnText(index, isUse)
  if isUse then
    self.widgets.btn_buy_text[index]:setText(GetS(970))
  else
    self.widgets.btn_buy_text[index]:setText(GetS(186))
  end
end

function MisraDiscountMallView:PlayBoxAnim(data, index)
  local boxType = self.define.boxType[index]
  self.widgets.box_anim[index]:setURL("ui://MisraDiscountMall/ani/manghe_dakai")
  local animName = self.define.boxAnimName[boxType][data.quality]
  self.widgets.box_anim[index]:setAnimationName(animName)
  self.widgets.box_anim[index]:setPlaying(true)
  self.widgets.box_anim[index]:setLoop(false)
end

function MisraDiscountMallView:CloseAllOpenAllScreen()
  local time = 0.5
  local index = self.allOpenIndex
  threadpool:work(function()
    threadpool:wait(index * time)
    self.widgets.all_screen:setVisible(false)
  end)
end

function MisraDiscountMallView:HideBoxByIndex(index)
  self.widgets.btn_box[index]:setVisible(false)
end

function MisraDiscountMallView:ShowItem(index, data, buyItem, allOpen)
  local time = 0.5
  threadpool:work(function()
    if allOpen then
      threadpool:wait(self.allOpenIndex * time)
      self.allOpenIndex = self.allOpenIndex + 1
    end
    if data.new_open then
      if not buyItem then
        self.widgets.model_anim[index]:play()
      end
      data.new_open = false
      self:PlayBoxAnim(data, index)
    end
  end)
  local itemDef = ItemDefCsv:get(data.skin_id)
  local skinId = itemDef.ShowId
  local skinDef = RoleSkinCsv:get(skinId)
  if skinDef then
    self.widgets.modelName[index]:setText(skinDef.Name)
  end
  local skinTime = AccountManager:getAccountData():getSkinTime(skinId)
  local isHave = data.is_buy or skinTime == -1 or data.buy_fromShopSkin
  self.widgets.model_have[index]:setSelectedIndex(isHave and 1 or 0)
  if isHave then
    local curUseSkinId = AccountManager:getRoleSkinModel()
    self:setBuyBtnText(index, curUseSkinId == skinId)
  end
  self.widgets.skin_discount[index]:setText("-" .. data.discount .. "%")
  local quality = self:FindQuality(data.discount)
  self.widgets.price_color[index]:setSelectedIndex(quality)
  self.widgets.have_controler[index]:setSelectedIndex(isHave and 1 or 0)
  self.widgets.model_quality[index]:setSelectedIndex(data.quality)
  local dataMgr = GetInst("DiscountMallDataManager")
  local goodsConfig = dataMgr:getMisraDiscountGoodsByGoodsId(data.skin_id)
  local costType = dataMgr:getMisraDiscountCostType()
  if goodsConfig then
    local price = goodsConfig.goods_price - math.floor(data.discount / 100 * goodsConfig.goods_price)
    self.widgets.skin_price[index]:setText(price)
    self.widgets.skin_originprice[index]:setText(goodsConfig.goods_price)
    if costType and costType == E_TokenMallCoinId.MiniCoin then
      self.widgets.skin_cost[index]:setURL("ui://z59qvtrvflzv1t")
    elseif costType and costType == E_TokenMallCoinId.MiniBean then
      self.widgets.skin_cost[index]:setURL("ui://z59qvtrv7ew82x")
    end
  end
end

function MisraDiscountMallView:ShowModelView(index, actorView, itemId)
  local itemDef = ItemDefCsv:get(itemId)
  local skinId = itemDef.ShowId
  local modelView = actorView:getOrInitModelView()
  local skinDef = RoleSkinCsv:get(skinId)
  local actorViewDef = self.define.modelView
  if skinDef then
    local actorBody = UIActorBodyManager:getSkinBody(skinDef.ID)
    if actorBody then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        modelView:attachActorBody(actorBody, 0, false)
      else
        actorBody:attachUIModelView(modelView, 0, false)
      end
      actorBody:setScale(actorViewDef.actorScale)
    end
  end
end

function MisraDiscountMallView:ShowFinger(index)
  self.widgets.finger_controller:setSelectedIndex(index)
end

function MisraDiscountMallView:HideFinger()
  self.widgets.finger_controller:setSelectedIndex(0)
end

function MisraDiscountMallView:setAgainCost(cost)
  self.widgets.again_cost:setText(cost)
end

function MisraDiscountMallView:setAgainText(obj, title)
  obj:setText(title)
end

function MisraDiscountMallView:setIsAdvert(obj, isAdvert)
  obj:setSelectedIndex(isAdvert and 1 or 0)
end

function MisraDiscountMallView:setIsFree(obj, isFree)
  obj:setSelectedIndex(isFree and 1 or 0)
end

function MisraDiscountMallView:setCostCounts(isCounts)
  self.widgets.costcount:setSelectedIndex(isCounts and 1 or 0)
end
