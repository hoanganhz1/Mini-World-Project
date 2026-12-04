local SkinShopRecommendView = Class("SkinShopRecommendView")

function SkinShopRecommendView:onLoad(_param)
  if not self.rootNode then
    return
  end
  self.actorView = {
    cameraWidthFov = 35,
    cameraLookAt = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      10,
      -240
    },
    actorScale = 1.3,
    actorId = 5000
  }
  self.costTypePic = {
    minicoin = "ui://wxmku8b8efqjf6",
    minibean = "ui://wxmku8b8efqjeo"
  }
  self.costType = {
    none = 0,
    prop_exCoin = 1,
    coin = 2,
    prop = 3,
    bean = 4,
    prop_exBean = 5
  }
  self.skinPartType = {
    head = 1,
    face = 2,
    mask = 3,
    coat = 4,
    glove = 5,
    pants = 6,
    shoes = 7,
    back = 8,
    footprint = 9
  }
  self.actors = {}
  self.avatar_list = self.rootNode:getChild("list")
  self.btn_change = self.rootNode:getChild("btn_change")
end

function SkinShopRecommendView:init(_param)
end

function SkinShopRecommendView:AvatarItemRender(obj, data, idx, skinid)
  if not data then
    return
  end
  local item = tolua.cast(obj, "miniui.GComponent")
  local selectController = item:getChild("select")
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local buyBtn = item:getChild("btn_buy")
  local buyKey = buyBtn:getCustomData() or nil
  local owned = item:getController("owned")
  local priceNum = item:getChildByPath("btn_buy.title")
  local priceIcon = item:getChildByPath("btn_buy.icon")
  local costBean = 0
  local costCoin = 0
  local isOwnedAll = true
  for k, v in pairs(data) do
    if v.ownedTime ~= -1 then
      isOwnedAll = false
      if v.CostType == self.costType.bean then
        costBean = costBean + v.Num
      elseif v.CostType == self.costType.coin then
        costCoin = costCoin + v.Num
      end
    end
  end
  owned:setSelectedIndex(isOwnedAll and 1 or 0)
  if isOwnedAll then
    local saveBtn = item:getChild("btn_save")
    local saveKey = saveBtn:getCustomData() or nil
    if saveKey then
      MiniUIEventDispatcher:removeEventListener(itemBtn, saveKey)
    end
    saveKey = MiniUIEventDispatcher:addEventListener(saveBtn, UIEventType_Click, function()
      MessageBox(5, GetS(55550), function(btn)
        if btn and btn == "left" then
          threadpool:work(function()
            local ctrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinLib")
            local customV2 = GetInst("MiniUIManager"):GetUI("ShopCustomSkinLibv2AutoGen")
            if customV2 and customV2.ctrl then
              customV2.ctrl:SaveSkin(data)
            end
          end)
        end
      end)
    end)
    saveBtn:setCustomData(saveKey)
  elseif costCoin ~= 0 then
    priceIcon:setURL(self.costTypePic.minicoin)
    priceNum:setText(costCoin)
  elseif costBean ~= 0 then
    priceIcon:setURL(self.costTypePic.minibean)
    priceNum:setText(costBean)
  end
  if buyKey then
    MiniUIEventDispatcher:removeEventListener(buyBtn, buyKey)
  end
  buyKey = MiniUIEventDispatcher:addEventListener(buyBtn, UIEventType_Click, function()
    local ctrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinLib")
    ctrl:ClearBtnClicked(false)
    local str = ""
    for i = 1, #data do
      ctrl:TryOnSkinPart(data[i], true)
      if str ~= "" then
        str = str .. ","
      end
      str = str .. data[i].ModelID
    end
    ctrl:SaveBtnClicked(false, skinid)
    standReportEvent("22", "SHOP_AVATAR_RECOMMEND", "PrePurchase", "click", {
      extra_id = skinid,
      extra_id_type = "avatar_group",
      standby1 = costCoin == 0 and costBean or costCoin,
      standby2 = str
    })
  end)
  buyBtn:setCustomData(buyKey)
  local itemBtn = item:getChild("btn_item")
  local itemKey = itemBtn:getCustomData() or nil
  if itemKey then
    MiniUIEventDispatcher:removeEventListener(itemBtn, itemKey)
  end
  itemKey = MiniUIEventDispatcher:addEventListener(itemBtn, UIEventType_Click, function()
    threadpool:work(function()
      local ctrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinLib")
      local customV2 = GetInst("MiniUIManager"):GetUI("ShopCustomSkinLibv2AutoGen")
      local str = ""
      for i = 1, #data do
        if str ~= "" then
          str = str .. ","
        end
        str = str .. data[i].ModelID
        if data[i].skin and data[i].skin.Data then
          data[i].skin.Data = nil
        end
        if data[i].serverData and data[i].serverData.Data then
          data[i].serverData.Data = nil
        end
      end
      standReportEvent("22", "SHOP_AVATAR_RECOMMEND", "Content", "click", {
        extra_id = skinid,
        extra_id_type = "avatar_group",
        standby1 = costCoin == 0 and costBean or costCoin,
        standby2 = str
      })
      local tabdata = GetInst("SkinShopRecommendConfig"):getTabData()
      ctrl:ChangeTab(tabdata.customSkinLibv2.index, true, data)
    end)
  end)
  itemBtn:setCustomData(itemKey)
  self:SetCustomSkinActor(item, data, idx)
end

function SkinShopRecommendView:SetActorView(actorView)
  self:DetachView(actorView)
  local actorViewDef = self.actorView
  local cameraWidthFov = actorViewDef.cameraWidthFov
  local cameraLookAt = actorViewDef.cameraLookAt
  local actorPosition = actorViewDef.actorPosition
  local modelView = actorView:getOrInitModelView()
  modelView:setCameraWidthFov(cameraWidthFov)
  modelView:setCameraLookAt(cameraLookAt[1], cameraLookAt[2], cameraLookAt[3], cameraLookAt[4], cameraLookAt[5], cameraLookAt[6])
  modelView:setActorPosition(actorPosition[1], actorPosition[2], actorPosition[3])
  modelView:setRotateAngle(0)
end

function SkinShopRecommendView:DetachView(actorView)
  local modelView = actorView:getOrInitModelView()
  modelView:detachActorBody()
end

function SkinShopRecommendView:SetCustomSkinActor(itemUI, customSkinDef, index)
  if customSkinDef then
    local actorView = itemUI:getChild("Avatar")
    self:SetActorView(actorView)
    local actorId = self.actorView.actorId + index + 100
    local actor = UIActorBodyManager:getAvatarBody(actorId, false)
    local modelView = actorView:getOrInitModelView()
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelView:attachActorBody(actor, 0, false)
    else
      actor:attachUIModelView(modelView, 0, false)
    end
    actor:setScale(self.actorView.actorScale)
    actor:addAnimModel(2)
    actor:setBodyType(3)
    self.actors[actorId] = {
      actor = actor,
      actorView = actorView,
      actorId = actorId
    }
    local shopCtrl = GetInst("UIManager"):GetCtrl("Shop")
    GetInst("AvatarBodyManager"):DelSkinPart({
      isAll = true,
      body = actor,
      isUse = false,
      pointBodyId = actorId
    })
    for i = 1, #customSkinDef do
      local aId = customSkinDef[i].ModelID
      GetInst("ShopService"):CheckSkinPartRes(aId, actor, nil, false)
      GetInst("AvatarBodyManager"):AddSkinPart({
        id = aId,
        body = actor,
        actorView = modelView,
        isUse = true,
        pointBodyId = actorId
      })
    end
  end
end

function SkinShopRecommendView:GetCurActorIsLoaded(actorId)
  return self.curActorIds[actorId]
end

function SkinShopRecommendView:onRemove()
  self:DetachAllActor()
end

function SkinShopRecommendView:DetachAllActor()
  for k, v in pairs(self.actors) do
    if v and v.actor and v.actorView and v.actorId then
      local modelView = v.actorView:getOrInitModelView()
      modelView:detachActorBody()
    end
  end
end
