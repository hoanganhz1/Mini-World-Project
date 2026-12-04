local ShopGainCtrl = Class("ShopGainCtrl", ClassList.UIBaseCtrl)

function ShopGainCtrl:Create(param)
  return ClassList.ShopGainCtrl.new(param)
end

function ShopGainCtrl:Init(param)
  self.define.gainType = {
    none = 0,
    actor = 1,
    mount = 2,
    skin = 3,
    customSkin = 4,
    qrCodeSkin = 5,
    adCustomSkin = 6,
    paint = 7,
    weapon = 8,
    bubble = 9,
    entry = 10,
    activeGenius = 11
  }
  self.define.gainTypeDef = {
    {
      titleId = {908, 909},
      animId = 100108,
      effect = {
        stopId = 1038,
        path = "particles/shop_unlock.ent",
        posX = 0,
        posY = 80,
        posZ = 150,
        effectSizeW = 600,
        effectSizeH = 360
      },
      actorScale = 0.95,
      actorViewScale = 0.2,
      sound = "sounds/ui/info/shop_unlock.ogg"
    },
    {
      titleId = {632, 633},
      animId = 100108,
      effect = {
        stopId = 1038,
        path = "particles/shop_unlock.ent",
        posX = 0,
        posY = 80,
        posZ = 150,
        effectSizeW = 600,
        effectSizeH = 360
      },
      actorScale = 0.5,
      actorViewScale = 0.2,
      sound = "sounds/ui/info/shop_unlock.ogg"
    },
    {
      titleId = {907, 635},
      animId = 100108,
      effect = {
        stopId = 1038,
        path = "particles/shop_unlock.ent",
        posX = 0,
        posY = 80,
        posZ = 150,
        effectSizeW = 600,
        effectSizeH = 360
      },
      actorScale = 0.95,
      actorViewScale = 0.2,
      sound = "sounds/ui/info/shop_unlock.ogg"
    },
    {
      titleId = 9256,
      animId = 100108,
      effect = {
        stopId = 1038,
        path = "particles/shop_unlock.ent",
        posX = 0,
        posY = 80,
        posZ = 150,
        effectSizeW = 600,
        effectSizeH = 360
      },
      actorScale = 0.95,
      actorViewScale = 0.2,
      sound = "sounds/ui/info/shop_unlock.ogg",
      texPath = "ui/roleicons/avatar_icon1000_%s.png"
    }
  }
  self.define.updateTime = 0.05
  self.define.gainTypeDef[self.define.gainType.qrCodeSkin] = self.define.gainTypeDef[self.define.gainType.skin]
  self.define.gainTypeDef[self.define.gainType.adCustomSkin] = {
    titleId = {9256, 635},
    animId = 100108,
    effect = {
      stopId = 1038,
      path = "particles/shop_unlock.ent",
      posX = 0,
      posY = 80,
      posZ = 150,
      effectSizeW = 600,
      effectSizeH = 360
    },
    actorScale = 0.95,
    actorViewScale = 0.2,
    sound = "sounds/ui/info/shop_unlock.ogg",
    texPath = "ui/roleicons/avatar_icon1000_%s.png"
  }
  self.define.gainTypeDef[self.define.gainType.paint] = {
    titleId = 30618,
    animId = 100108,
    effect = {
      stopId = 1038,
      path = "particles/shop_unlock.ent",
      posX = 0,
      posY = 80,
      posZ = 150,
      effectSizeW = 600,
      effectSizeH = 360
    },
    actorScale = 0.95,
    actorViewScale = 0.2,
    sound = "sounds/ui/info/shop_unlock.ogg",
    texPath = "ui/roleicons/avatar_icon1000_%s.png"
  }
  self.define.gainTypeDef[self.define.gainType.weapon] = {
    titleId = {907, 635},
    animId = 100108,
    effect = {
      stopId = 1038,
      path = {
        "particles/shop_unlock_01.ent",
        "particles/shop_unlock_02.ent",
        "particles/shop_unlock_03.ent",
        "particles/shop_unlock_04.ent"
      },
      posX = 0,
      posY = 80,
      posZ = 150,
      effectSizeW = 600,
      effectSizeH = 360
    },
    actorScale = 0.95,
    actorViewScale = 0.2,
    sound = "sounds/ui/info/shop_unlock.ogg"
  }
  self.define.gainTypeDef[self.define.gainType.bubble] = {
    titleId = 171008,
    animId = 100108,
    effect = {
      stopId = 1038,
      path = "particles/shop_unlock.ent",
      posX = 0,
      posY = 80,
      posZ = 150,
      effectSizeW = 600,
      effectSizeH = 360
    },
    actorScale = 0.95,
    actorViewScale = 0.2,
    sound = "sounds/ui/info/shop_unlock.ogg",
    texPath = "ui/roleicons/avatar_icon1000_%s.png"
  }
  self.define.gainTypeDef[self.define.gainType.entry] = {
    titleId = 171007,
    animId = 100108,
    effect = {
      stopId = 1038,
      path = "particles/shop_unlock.ent",
      posX = 0,
      posY = 80,
      posZ = 150,
      effectSizeW = 600,
      effectSizeH = 360
    },
    actorScale = 0.95,
    actorViewScale = 0.2,
    sound = "sounds/ui/info/shop_unlock.ogg",
    texPath = "ui/roleicons/avatar_icon1000_%s.png"
  }
  self.define.gainTypeDef[self.define.gainType.activeGenius] = {
    titleId = 111339,
    animId = 100108,
    effect = {
      stopId = 1038,
      path = "particles/shop_unlock.ent",
      posX = 0,
      posY = 80,
      posZ = 150,
      effectSizeW = 600,
      effectSizeH = 360
    },
    actorScale = 0.95,
    actorViewScale = 0.2,
    sound = "sounds/ui/info/shop_unlock.ogg",
    texPath = ""
  }
end

function ShopGainCtrl:Start()
  self.view.root:setUpdateTime(self.define.updateTime)
end

function ShopGainCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  local gainType = param.gainType
  if gainType == self.define.gainType.actor then
    self.view:ShowPanel1(param)
  elseif gainType == self.define.gainType.mount then
    self.view:ShowPanel1(param)
  elseif gainType == self.define.gainType.skin then
    self.view:ShowPanel1(param)
    if not param.isShare then
      self.view:UpdateTreasureSkinInfo(param.id)
    end
  elseif gainType == self.define.gainType.customSkin then
    self.partShowIndex = 1
    self.view:ShowPanel2(param, self.partShowIndex)
  elseif gainType == self.define.gainType.qrCodeSkin then
    self.view:ShowPanel1(param)
  elseif gainType == self.define.gainType.adCustomSkin then
    self.view:ShowPanel3(param)
  elseif gainType == self.define.gainType.paint then
    self.view:ShowPaintGain(param)
  elseif gainType == self.define.gainType.weapon then
    self.view:ShowPanel1(param)
    self.view.root:setUpdateTime(0.02)
  elseif gainType == self.define.gainType.bubble then
    self.view:ShowBubbleOrEntrySell(param)
  elseif gainType == self.define.gainType.entry then
    self.view:ShowBubbleOrEntrySell(param)
  elseif gainType == self.define.gainType.activeGenius then
    self.view:ShowPanel2(param)
  end
end

function ShopGainCtrl:Reset()
  local param = self.model:GetIncomingParam()
  self.view:ReleaseActor(param)
end

function ShopGainCtrl:Update()
  local param = self.model:GetIncomingParam()
  local gainType = param.gainType
  self.view:UpdateActorView(gainType)
end

function ShopGainCtrl:ConfirmBtnClicked()
  local param = self.model:GetIncomingParam()
  local gainType = param.gainType
  if gainType == self.define.gainType.customSkin then
    self.partShowIndex = self.partShowIndex + 1
    if self.partShowIndex > #param.id then
      GetInst("UIManager"):Close(self.define.uiName)
      if param.call then
        param.call()
      end
    else
      self.view:ShowPanel2(param, self.partShowIndex)
    end
  elseif gainType == self.define.gainType.qrCodeSkin then
    local RewardDisplay = param.RewardDisplay
    GetInst("UIManager"):Close(self.define.uiName)
    RewardDisplay:onConfirm()
    param.RewardDisplay = nil
    if param.call then
      param.call()
    end
  else
    GetInst("UIManager"):Close(self.define.uiName)
    if param.call then
      param.call()
    end
  end
end

function ShopGainCtrl:ShareBtnClicked()
  if not self.view.shareTab or not self.view.shareTab.model then
    return
  end
  local param = self.model:GetIncomingParam()
  if param.shareCallback then
    param.shareCallback()
  end
  GetInst("UIManager"):Close(self.define.uiName)
  local ShopCtrl = GetInst("UIManager"):GetCtrl("Shop")
  if not ShopCtrl then
    GetInst("UIManager"):Open("Shop", {entryType = 0, tabType = 8})
    ShopCtrl = GetInst("UIManager"):GetCtrl("Shop")
  end
  ShopCtrl:PopShareView(self.view.shareTab)
end

function ShopGainCtrl:IsShopGainOpen()
  return self.view.panel1:IsShown()
end

return ShopGainCtrl
