local HomelandShopOpenBoxView = Class("HomelandShopOpenBoxView", ClassList.UIBaseView)

function HomelandShopOpenBoxView:Create(param)
  return ClassList.HomelandShopOpenBoxView.new(param)
end

function HomelandShopOpenBoxView:Init(param)
  self.root = getglobal(param.define.uiName)
  self.define = param.define
  self.define.ItemWidgetNum = 20
  self.Begin = {}
  self.Begin.Frame = self:GetChild("Begin")
  self.Begin.BoxView = self:GetChild("BoxView", self.Begin.Frame)
  self.Begin.OpenBoxBtn = self:GetChild("OpenBoxBtn", self.Begin.Frame)
  self.Begin.OpenBoxBtnView = self:GetChild("OpenBoxBtnView", self.Begin.Frame)
  self.Begin.OpenBoxPetBtn = self:GetChild("OpenBoxPetBtn", self.Begin.Frame)
  self.Begin.OpenBoxPetBtnView = self:GetChild("OpenBoxPetBtnView", self.Begin.Frame)
  self.Detail = {}
  self.Detail.Frame = self:GetChild("Detail")
  self.Detail.Bkg = self:GetChild("Bkg", self.Detail.Frame)
  self.Detail.ItemView = self:GetChild("ItemView", self.Detail.Frame)
  self.Detail.ItemEffect = self:GetChild("ItemEffect", self.Detail.Frame)
  self.Detail.Fadein = self:GetChild("Fadein", self.Detail.Frame)
  self.Detail.FullTips = self:GetChild("FullTips", self.Detail.Frame)
  self.Detail.RightDesc = self:GetChild("RightDesc", self.Detail.Frame)
  self.Detail.TopName = self:GetChild("TopName", self.Detail.Frame)
  self.Detail.TopDesc = self:GetChild("TopDesc", self.Detail.Frame)
  self.Result = {}
  self.Result.Frame = self:GetChild("Result")
  self.Result.BottomDesc = self:GetChild("BottomDesc", self.Result.Frame)
  self.Result.DrawCountTip = self:GetChild("DrawCountTip", self.Result.Frame)
  self.Result.LeftPageBtn = self:GetChild("LeftPageBtn", self.Result.Frame)
  self.Result.RightPageBtn = self:GetChild("RightPageBtn", self.Result.Frame)
  self.Result.Big = {
    Cell = self:GetChild("BigCell", self.Result.Frame),
    Btn = self:GetChild("BigCellBtn", self.Result.Frame),
    Icon = self:GetChild("BigCellBtnIcon", self.Result.Frame),
    Name = self:GetChild("BigCellBigDesc", self.Result.Frame),
    Effect = self:GetChild("BigCellBtnEffect", self.Result.Frame),
    Label = self:GetChild("BigCellBtnLabel", self.Result.Frame),
    LabelName = self:GetChild("BigCellBtnLabelName", self.Result.Frame)
  }
  self.Result.Small = self:GetChild("Small", self.Result.Frame)
  self.Result.SmallCells = {
    Cell = {},
    Btn = {},
    Icon = {},
    Name = {},
    Effect = {},
    Label = {},
    LabelName = {}
  }
  for i = 1, self.define.ItemWidgetNum do
    local tcell = self:GetChild("Cell" .. i, self.Result.Small)
    local tbtn = self:GetChild("Cell" .. i .. "Btn", self.Result.Small)
    local ticon = self:GetChild("Cell" .. i .. "BtnIcon", self.Result.Small)
    local tname = self:GetChild("Cell" .. i .. "SmallDesc", self.Result.Small)
    local teffect = self:GetChild("Cell" .. i .. "BtnEffect", self.Result.Small)
    local tlabel = self:GetChild("Cell" .. i .. "BtnLabel", self.Result.Small)
    local tlname = self:GetChild("Cell" .. i .. "BtnLabelName", self.Result.Small)
    if tcell then
      table.insert(self.Result.SmallCells.Cell, i, tcell)
      table.insert(self.Result.SmallCells.Btn, i, tbtn)
      table.insert(self.Result.SmallCells.Icon, i, ticon)
      table.insert(self.Result.SmallCells.Name, i, tname)
      table.insert(self.Result.SmallCells.Effect, i, teffect)
      table.insert(self.Result.SmallCells.Label, i, tlabel)
      table.insert(self.Result.SmallCells.LabelName, i, tlname)
    end
  end
  self.Result.ConfirmBtn = self:GetChild("ConfirmBtn", self.Result.Frame)
  self.Result.AgainBtn = self:GetChild("AgainBtn", self.Result.Frame)
  self.Result.AgainBtnPrice = self:GetChild("AgainBtnPrice", self.Result.Frame)
  self.Result.AgainBtnBeanIcon = self:GetChild("AgainBtnBeanIcon", self.Result.Frame)
  self.Result.DrawCountShadow = self:GetChild("DrawCountShadow", self.Result.Frame)
  self.Result.DrawCountShadow:SetPoint("bottom", self.Result.AgainBtn:GetName(), "top", -200, 0)
  self.ItemInfo = {}
  self.ItemInfo.Frame = getglobal("ShopOpenBoxItemInfo")
  self.ItemInfo.Num = self:GetChild("Num", self.ItemInfo.Frame)
  self.ItemInfo.Icon = self:GetChild("Icon", self.ItemInfo.Frame)
  self.ItemInfo.Name = self:GetChild("Name", self.ItemInfo.Frame)
  self.ItemInfo.Desc = self:GetChild("Desc", self.ItemInfo.Frame)
  self.DetailPet = {}
  self.DetailPet.Frame = self:GetChild("DetailPet")
  self.DetailPet.Bkg = self:GetChild("Bkg", self.DetailPet.Frame)
  self.DetailPet.ItemView = self:GetChild("ItemView", self.DetailPet.Frame)
  self.DetailPet.ItemEffect = self:GetChild("ItemEffect", self.DetailPet.Frame)
  self.DetailPet.Fadein = self:GetChild("Fadein", self.DetailPet.Frame)
  self.DetailPet.FullTips = self:GetChild("FullTips", self.DetailPet.Frame)
  self.DetailPet.RightDesc = self:GetChild("RightDesc", self.DetailPet.Frame)
  self.DetailPet.TopName = self:GetChild("TopName", self.DetailPet.Frame)
  self.DetailPet.TopDesc = self:GetChild("TopDesc", self.DetailPet.Frame)
  self.tagBg = getglobal("HomelandShopOpenBoxDetailPetTagBg")
  self.tagDesc = getglobal("HomelandShopOpenBoxDetailPetTag")
  self.attribute = {}
  self.attribute.Frame = getglobal("HomelandShopOpenBoxAttributes")
  self.attribute.StaminaNumText = getglobal("HomelandShopOpenBoxAttributesStaminaNumText")
  self.attribute.StaminaText = getglobal("HomelandShopOpenBoxAttributesStaminaText")
  self.attribute.StaminaText:SetText(GetS(41680))
  self.attribute.StaminaText:SetBlendAlpha(0.5)
  self.attribute.StaminaNumText:SetBlendAlpha(0.5)
  self.attribute.bearloadNumText = getglobal("HomelandShopOpenBoxAttributesBearloadNumText")
  self.attribute.bearloadText = getglobal("HomelandShopOpenBoxAttributesBearloadText")
  self.attribute.bearloadText:SetText(GetS(41679))
  self.attribute.bearloadText:SetBlendAlpha(0.5)
  self.attribute.bearloadNumText:SetBlendAlpha(0.5)
  self.attribute.SpeedText = getglobal("HomelandShopOpenBoxAttributesSpeedText")
  self.attribute.SpeedNumText = getglobal("HomelandShopOpenBoxAttributesSpeedNumText")
  self.attribute.SpeedText:SetText(GetS(41276))
  self.attribute.SpeedText:SetBlendAlpha(0.5)
  self.attribute.SpeedNumText:SetBlendAlpha(0.5)
  getglobal("HomelandShopOpenBoxAttributesLineH"):SetBlendAlpha(0.5)
  self.curDetail = self.Detail
  self.define.IsDetailRotate = false
  self.define.DetailItemAngle = 0
  self.define.QualityUI = {
    DetailBkg = {
      [3] = "ui/mobile/texture0/bigtex/bg_box_show.png",
      [4] = "ui/mobile/texture0/bigtex/bg_box_show1.png"
    },
    EffectPng = {
      [1] = "ui/mobile/effect/jiayuan_cjtx_44.png",
      [2] = "ui/mobile/effect/jiayuan_cjtx_33.png",
      [3] = "ui/mobile/effect/jiayuan_cjtx_22.png",
      [4] = "ui/mobile/effect/jiayuan_cjtx_11.png"
    },
    Color = {
      [3] = {
        r = 218,
        g = 111,
        b = 255
      },
      [4] = {
        r = 255,
        g = 223,
        b = 74
      }
    },
    BoxEmo = {
      [1] = "reward2",
      [2] = "reward3",
      [3] = "reward4",
      [4] = "reward"
    },
    BoxPetEmo = {
      [1] = "reward02",
      [2] = "reward03",
      [3] = "reward04",
      [4] = "reward00"
    },
    ItemLabelUV = {
      [1] = "label_map_gray",
      [2] = "label_map_blue",
      [3] = "label_map_purple",
      [4] = "label_map_orange"
    },
    ItemLabelStringId = {
      [1] = 41005,
      [2] = 41006,
      [3] = 41007,
      [4] = 41008
    },
    BoxBgm = {
      [3] = "sounds/item/homelottery.ogg",
      [4] = "sounds/item/homelottery1.ogg"
    },
    TagBg = {
      [1] = "lable_homeland_gray",
      [2] = "lable_homeland_blue",
      [3] = "lable_homeland_purple",
      [4] = "lable_homeland_orange"
    },
    TagColor = {
      [1] = {
        r = 217,
        g = 217,
        b = 217
      },
      [2] = {
        r = 210,
        g = 232,
        b = 254
      },
      [3] = {
        r = 248,
        g = 225,
        b = 255
      },
      [4] = {
        r = 255,
        g = 234,
        b = 179
      }
    },
    TagDesc = {
      [1] = 41005,
      [2] = 41006,
      [3] = 41007,
      [4] = 41008
    },
    QualityWuTai = {
      [3] = "particles/wutai_zi.ent",
      [4] = "particles/wutai_cheng.ent"
    }
  }
  self.define.BoxScale = 1
  self.define.ItemScale = 1
  self.define.rotateSpeed = 100
  self.define.IconTS = 100
  self.define.OggDelay = 0
  self.define.PetBoxScale = 8
  self.CellsItemInfo = {}
  self.Begin.OpenBoxBtnView:addBackgroundEffect("particles/shouhuo.ent", -20, 100, -250)
  self.Begin.OpenBoxPetBtnView:addBackgroundEffect("particles/yindao.ent", 0, 100, 0)
  self.BoxHandMoving = false
end

function HomelandShopOpenBoxView:Refresh(IsPet, btnAginData)
  if IsPet then
    self.curDetail = self.DetailPet
    getglobal("HomelandShopOpenBoxBeginBkg"):SetTexture("ui/mobile/texture0/bigtex/bg_garden_lottery.png")
  else
    self.curDetail = self.Detail
    getglobal("HomelandShopOpenBoxBeginBkg"):SetTexture("ui/mobile/texture0/bigtex/bg_garden_lottery1.png")
  end
  self.IsPet = IsPet
  self.Begin.OpenBoxBtnView:Hide()
  self.Begin.OpenBoxPetBtnView:Hide()
  if self.IsPet then
    self.Begin.OpenBoxPetBtn:Show()
    threadpool:work(function()
      threadpool:wait(1)
      self.Begin.OpenBoxPetBtnView:Show()
      threadpool:wait(3)
      if self.Begin.OpenBoxPetBtnView:IsShown() then
        GetInst("UIManager"):GetCtrl("HomelandShopOpenBox"):OpenBoxBtn_OnClick()
      end
    end)
  else
    self.Begin.OpenBoxBtn:Show()
    threadpool:work(function()
      threadpool:wait(3)
      self.Begin.OpenBoxBtnView:Show()
    end)
  end
  self.BoxBody = self.Begin.BoxView:getActorBody(0)
  if self.BoxBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.Begin.BoxView:detachActorBody(self.BoxBody, 0)
    else
      self.BoxBody:detachUIModelView(nil, 0)
    end
  end
  if IsPet then
    self.BoxBody = UIActorBodyManager:getMonsterBody(30000)
  else
    self.BoxBody = UIActorBodyManager:getItemsBody(49101)
  end
  if self.BoxBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.Begin.BoxView:attachActorBody(self.BoxBody, 0, false)
    else
      self.BoxBody:attachUIModelView(self.Begin.BoxView, 0, false)
    end
    if IsPet then
      self.BoxBody:setScale(self.define.PetBoxScale)
      self.Begin.BoxView:setCameraPosition(0, 850, -2250)
      self.Begin.BoxView:setRotateAngle(0, 0)
      self.Begin.BoxView:setCameraWidthFov(30)
      self.Begin.BoxView:setActorPosition(-130, -25, 0)
      self.Begin.BoxView:setCameraLookAt(1400, 850, -2250, 0, 750, 0)
    else
      self.BoxBody:setScale(self.define.BoxScale)
      self.BoxBody:setAnimSwitchIsCall(true)
      self.Begin.BoxView:setCameraPosition(0, 1000, -5000)
      self.Begin.BoxView:setCameraWidthFov(100)
      self.Begin.BoxView:setCameraLookAt(1000, 900, -550, 0, 80, 0)
      self.Begin.BoxView:setRotateAngle(-25, 0)
    end
    if IsPet then
      self.BoxBody:playAnimBySeqId(100100, 0)
    else
      self.BoxBody:playAnimBySeqId(500100, 0)
    end
  end
  if btnAginData and btnAginData.costNum and btnAginData.costType and btnAginData.costId then
    self.Result.ConfirmBtn:SetPoint("bottom", self.Result.Frame:GetName(), "bottom", -200, -37)
    self.Result.AgainBtn:SetPoint("bottom", self.Result.Frame:GetName(), "bottom", 200, -37)
    self.Result.AgainBtn:Show()
    homelandFrameCostIconDeal(self.Result.AgainBtnBeanIcon, btnAginData.costType, btnAginData.costId)
    self.Result.AgainBtnPrice:SetText(btnAginData.costNum)
    local textw = self.Result.AgainBtnPrice:GetTextExtentWidth(self.Result.AgainBtnPrice:GetText())
    self.Result.AgainBtnBeanIcon:SetPoint("bottom", self.Result.AgainBtn:GetName(), "bottom", -textw / 2 - 1, -16)
  else
    self.Result.ConfirmBtn:SetPoint("bottom", self.Result.Frame:GetName(), "bottom", 0, -37)
    self.Result.AgainBtn:Hide()
  end
end

function HomelandShopOpenBoxView:PlayBeginPage(bestQuality)
  self.BoxHandMoving = false
  self.Begin.OpenBoxBtn:Hide()
  self.Begin.OpenBoxPetBtn:Hide()
  if self.IsPet then
    self.BoxBody:playAnimBySeqId(100806, 1)
    threadpool:wait(1.33)
    self.BoxBody:playAnimBySeqId(100807, 1)
    threadpool:wait(1.4)
    self.BoxBody:playAnimBySeqId(100808, 1)
    UIActorBodyManager:playMotion(self.BoxBody, self.define.QualityUI.BoxPetEmo[bestQuality], 0)
    threadpool:wait(1.7)
    GetMusicManager():PlaySound2D(self.define.QualityUI.BoxBgm[bestQuality] or self.define.QualityUI.BoxBgm[3], 1)
    threadpool:wait(2.7)
    UIActorBodyManager:stopMotion(self.BoxBody, self.define.QualityUI.BoxEmo[bestQuality])
  else
    self.BoxBody:playAnimBySeqId(500101, 2)
    UIActorBodyManager:playMotion(self.BoxBody, self.define.QualityUI.BoxEmo[bestQuality], 0)
    threadpool:wait(self.define.OggDelay)
    GetMusicManager():PlaySound2D(self.define.QualityUI.BoxBgm[bestQuality] or self.define.QualityUI.BoxBgm[3], 1)
    threadpool:wait(3.2 - self.define.OggDelay)
    UIActorBodyManager:stopMotion(self.BoxBody, self.define.QualityUI.BoxEmo[bestQuality])
  end
end

function HomelandShopOpenBoxView:SetDetailItem(detailItem)
  self.define.IsDetailRotate = false
  self.define.DetailItemAngle = -25
  self.ItemBody = self.curDetail.ItemView:getActorBody(1)
  if self.ItemBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.curDetail.ItemView:detachActorBody(self.ItemBody, 1)
    else
      self.ItemBody:detachUIModelView(nil, 1)
    end
  end
  local itemName = ""
  local itemDesc = ""
  if detailItem.ItemDef then
    itemName = detailItem.ItemDef.Name
  end
  if detailItem.HomeItemDef and detailItem.HomeItemDef.Series and detailItem.HomeItemDef.Series > 0 then
    itemDesc = "<" .. GetS(detailItem.HomeItemDef.Series) .. ">"
  end
  self.curDetail.TopName:SetText(itemName)
  self.curDetail.TopDesc:SetText(itemDesc)
  if detailItem.HomeItemDef.Quality and self.define.QualityUI.Color[detailItem.HomeItemDef.Quality + 1] then
    self.curDetail.Bkg:SetTexture(self.define.QualityUI.DetailBkg[detailItem.HomeItemDef.Quality + 1])
    self.curDetail.TopName:SetTextColor(self.define.QualityUI.Color[detailItem.HomeItemDef.Quality + 1].r, self.define.QualityUI.Color[detailItem.HomeItemDef.Quality + 1].g, self.define.QualityUI.Color[detailItem.HomeItemDef.Quality + 1].b)
    if self.IsPet then
      self.tagBg:SetTexUV(self.define.QualityUI.TagBg[detailItem.HomeItemDef.Quality + 1])
      self.tagDesc:SetText(GetS(self.define.QualityUI.TagDesc[detailItem.HomeItemDef.Quality + 1]))
      local color = self.define.QualityUI.TagColor[detailItem.HomeItemDef.Quality + 1]
      self.tagDesc:SetTextColor(color.r, color.g, color.b)
      self.curDetail.TopDesc:SetText(detailItem.ItemDef.Name)
      self.curDetail.Bkg:SetTexture(self.define.QualityUI.DetailBkg[3])
      self.curDetail.TopName:SetTextColor(255, 255, 255)
      self.curDetail.TopDesc:SetBlendAlpha(0.5)
      getglobal("HomelandShopOpenBoxDetailPetItemShadow1"):SetBlendAlpha(0.3)
      getglobal("HomelandShopOpenBoxJumpBtn"):Show()
    end
  end
  self.curDetail.ItemView:detachRootNode(1)
  if detailItem.isPetUse == nil or detailItem.isPetUse == -1 then
    GetClientInfo():setBlockNode(self.curDetail.ItemView, detailItem.ItemID, 1, self.define.ItemScale * 0.6 * detailItem.HomeItemDef.ModelSize)
    self.curDetail.ItemView:setActorPosition(0, 45, 0, 1)
    self.curDetail.ItemEffect:deleteBackgroundEffect("particles/jiayuan_mh_03.ent")
    self.curDetail.ItemEffect:addBackgroundEffect("particles/jiayuan_mh_03.ent", 0, 100, 0)
  else
    local homeItemDef = DefMgr:getHomeItemDef(detailItem.ItemID)
    local petDef
    if homeItemDef then
      petDef = DefMgr:getPetDef(homeItemDef.Function1_val1, homeItemDef.Function1_val2, homeItemDef.Function1_val3)
    end
    local monsterID = petDef and petDef.MonsterID or 52101
    self.ItemBody = UIActorBodyManager:getMonsterBody(monsterID)
    if self.ItemBody then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        self.curDetail.ItemView:attachActorBody(self.ItemBody, 1, false)
      else
        self.ItemBody:attachUIModelView(self.curDetail.ItemView, 1, false)
      end
      self.ItemBody:setAnimSwitchIsCall(true)
      self.ItemBody:setScale(2)
    end
    self.curDetail.ItemView:setActorPosition(0, 0, 0, 1)
    local monsterDef = MonsterCsv:get(monsterID)
    if monsterDef then
      self.curDetail.TopDesc:SetText(monsterDef.Desc)
    end
    self.attribute.StaminaNumText:SetText("18-" .. petDef.StaminaMax)
    self.attribute.SpeedNumText:SetText("18-" .. petDef.SpeedMax)
    self.attribute.bearloadNumText:SetText("18-" .. petDef.LuckMax)
    self.attribute.Frame:Show()
    self:ScaleTag()
    self.curDetail.ItemEffect:deleteBackgroundEffect(self.define.QualityUI.QualityWuTai[3])
    self.curDetail.ItemEffect:deleteBackgroundEffect(self.define.QualityUI.QualityWuTai[4])
    self.curDetail.ItemEffect:addBackgroundEffect(self.define.QualityUI.QualityWuTai[detailItem.HomeItemDef.Quality + 1], 0, 100, 0, 0.6)
    self.curDetail.ItemView:setRotateAngle(-30, 1)
    GetMusicManager():PlaySound2D("sounds/ui/info/book_seriesunlock.ogg", 1)
  end
  self.define.IsDetailRotate = true
end

function HomelandShopOpenBoxView:ShowResultPage(rewards, rewardNum)
  self.CellsItemInfo = {}
  Log("HomelandShopOpenBoxView:ShowResultPage")
  self.define.IsDetailRotate = false
  self.Detail.Frame:Hide()
  self.Result.LeftPageBtn:Hide()
  if rewardNum <= 10 then
    self.Result.RightPageBtn:Hide()
  else
    self.Result.RightPageBtn:Show()
  end
  if rewardNum <= 1 then
    for _, v in pairs(rewards) do
      for k, w in pairs(v) do
        if 0 < #w then
          local ItemID = w[1].HomeItemDef and w[1].HomeItemDef.ItemID or w[1].ItemDef.ID
          self.Result.Big.Btn:SetClientID(1)
          local IconName = ""
          if w[1].isPetUse == nil or w[1].isPetUse == -1 then
            SetItemIcon(self.Result.Big.Icon, ItemID)
            table.insert(self.CellsItemInfo, 1, {isPet = false, id = ItemID})
            IconName = w[1].ItemDef.Name
          else
            local petDef
            if w[1].HomeItemDef then
              petDef = DefMgr:getPetDef(w[1].HomeItemDef.Function1_val1, w[1].HomeItemDef.Function1_val2, w[1].HomeItemDef.Function1_val3)
            end
            local monsterID = petDef and petDef.MonsterID or 52101
            SetActorIcon(self.Result.Big.Icon, monsterID)
            table.insert(self.CellsItemInfo, 1, {isPet = true, id = monsterID})
            local monsterDef = MonsterCsv:get(monsterID)
            IconName = monsterDef and monsterDef.Name or ""
          end
          self.Result.Big.Name:SetText(IconName .. "x" .. w[1].ItemNum)
          self.Result.Big.Effect:SetTexture(self.define.QualityUI.EffectPng[k] or self.define.QualityUI.EffectPng[4])
          self.Result.Big.Label:SetTexUV(self.define.QualityUI.ItemLabelUV[k] or self.define.QualityUI.ItemLabelUV[4])
          self.Result.Big.Effect:SetUVAnimation(50, true)
          self.Result.Big.LabelName:SetText(GetS(self.define.QualityUI.ItemLabelStringId[k]))
        end
      end
    end
    self.Result.Big.Cell:Show()
    self.Result.Small:Hide()
  else
    local wigIndex = 1
    for _, v in pairs(rewards) do
      for k, w in pairs(v) do
        if 0 < #w then
          for _, n in pairs(w) do
            local ItemID = n.HomeItemDef and n.HomeItemDef.ItemID or n.ItemDef.ID
            local effectName = self.define.QualityUI.EffectPng[k] or self.define.QualityUI.EffectPng[4]
            local IconID = ItemID
            local IconName = ""
            if n.isPetUse == nil or n.isPetUse == -1 then
              IconName = n.ItemDef.Name or ""
            else
              local petDef
              if n.HomeItemDef then
                petDef = DefMgr:getPetDef(n.HomeItemDef.Function1_val1, n.HomeItemDef.Function1_val2, n.HomeItemDef.Function1_val3)
              end
              local monsterID = petDef and petDef.MonsterID or 52101
              local monsterDef = MonsterCsv:get(monsterID)
              IconID = monsterID
              IconName = monsterDef and monsterDef.Name or ""
            end
            for i = 1, n.ItemNum do
              if wigIndex <= 20 then
                self.Result.SmallCells.Btn[wigIndex]:SetClientID(wigIndex)
                self.Result.SmallCells.Effect[wigIndex]:SetTexture(effectName)
                self.Result.SmallCells.Effect[wigIndex]:SetUVAnimation(50, true)
                self.Result.SmallCells.Cell[wigIndex]:Show()
                self.Result.SmallCells.Name[wigIndex]:SetText(IconName .. "x1")
                self.Result.SmallCells.Label[wigIndex]:SetTexUV(self.define.QualityUI.ItemLabelUV[k] or self.define.QualityUI.ItemLabelUV[4])
                self.Result.SmallCells.LabelName[wigIndex]:SetText(GetS(self.define.QualityUI.ItemLabelStringId[k]))
                if n.isPetUse == nil or n.isPetUse == -1 then
                  SetItemIcon(self.Result.SmallCells.Icon[wigIndex], IconID)
                  table.insert(self.CellsItemInfo, wigIndex, {isPet = false, id = IconID})
                else
                  SetActorIcon(self.Result.SmallCells.Icon[wigIndex], IconID)
                  table.insert(self.CellsItemInfo, wigIndex, {isPet = true, id = IconID})
                end
              end
              wigIndex = wigIndex + 1
            end
          end
        end
      end
    end
    if 11 < wigIndex then
      wigIndex = 11
    end
    while wigIndex <= self.define.ItemWidgetNum do
      self.Result.SmallCells.Cell[wigIndex]:Hide()
      wigIndex = wigIndex + 1
    end
    self.Result.Small:Show()
    self.Result.Big.Cell:Hide()
  end
  self.Result.Frame:Show()
  self.attribute.Frame:Hide()
end

function HomelandShopOpenBoxView:SelectResultPage(rewardNum, pageId)
  if pageId == 1 then
    self.Result.LeftPageBtn:Hide()
    self.Result.RightPageBtn:Show()
  else
    self.Result.LeftPageBtn:Show()
    self.Result.RightPageBtn:Hide()
  end
  if 10 < rewardNum then
    for i = 1, self.define.ItemWidgetNum do
      if i <= rewardNum and (pageId == 1 and i <= 10 or pageId == 2 and 10 < i) then
        self.Result.SmallCells.Cell[i]:Show()
      else
        self.Result.SmallCells.Cell[i]:Hide()
      end
    end
  end
end

function HomelandShopOpenBoxView:RotateDetailItem()
  if self.IsPet then
    threadpool:work(function()
      local cnt = 0
      while self.define.IsDetailRotate do
        threadpool:wait(0.05)
        cnt = cnt + 0.05
        if 3 < cnt then
          cnt = 0
          GetInst("UIManager"):GetCtrl("HomelandShopOpenBox"):Detail_OnClick()
        end
      end
    end)
    return
  end
  threadpool:work(function()
    while self.define.IsDetailRotate do
      self.curDetail.ItemView:setRotateAngle(self.define.DetailItemAngle, 1)
      threadpool:wait(1 / self.define.rotateSpeed)
      self.define.DetailItemAngle = self.define.DetailItemAngle + 1
      if self.define.DetailItemAngle > 200 then
        GetInst("UIManager"):GetCtrl("HomelandShopOpenBox"):Detail_OnClick()
      end
    end
  end)
end

function HomelandShopOpenBoxView:ResetPages()
  self.define.IsDetailRotate = false
  if self.BoxBody and not tolua.isnull(self.BoxBody) then
    self.BoxBody:stopAllAnim()
  end
  self.Detail.Frame:Hide()
  self.DetailPet.Frame:Hide()
  self.Result.Frame:Hide()
  self.Begin.Frame:Show()
  self.attribute.Frame:Hide()
  getglobal("HomelandShopOpenBoxJumpBtn"):Hide()
end

function HomelandShopOpenBoxView:ShowDetailPage(isPet)
  self.Begin.Frame:Hide()
  self.curDetail.Frame:Show()
end

function HomelandShopOpenBoxView:OpenItemInfo(cellIndex, posX, posY)
  local itemInfo = self.CellsItemInfo[cellIndex]
  if not itemInfo then
    self:CloseItemInfo()
    return
  end
  local itemDef
  if itemInfo.isPet then
    itemDef = MonsterCsv:get(itemInfo.id)
  else
    itemDef = ItemDefCsv:get(itemInfo.id)
  end
  if itemDef then
    if itemInfo.isPet then
      SetActorIcon(self.ItemInfo.Icon, itemInfo.id)
    else
      SetItemIcon(self.ItemInfo.Icon, itemInfo.id)
    end
    self.ItemInfo.Name:SetText(itemDef.Name)
    self.ItemInfo.Desc:SetText(itemDef.Desc)
    self.ItemInfo.Frame:Show()
    self.ItemInfo.Frame:SetAnchorOffset(posX, posY)
  else
    self:CloseItemInfo()
  end
end

function HomelandShopOpenBoxView:CloseItemInfo()
  self.ItemInfo.Frame:Hide()
end

function HomelandShopOpenBoxView:SetRewardTypeDesc(isPet)
  if isPet then
    self.Result.BottomDesc:SetText(GetS(41138))
  else
    self.Result.BottomDesc:SetText(GetS(41137))
  end
end

function HomelandShopOpenBoxView:UpdateTips(times, addUpNum, isPet)
  if times and addUpNum then
    local str = isPet and GetS(41007) or GetS(41006)
    if times < addUpNum - 1 then
      local txt = GetS(41577, addUpNum - times, str)
      self.Result.DrawCountTip:SetText(txt)
    else
      self.Result.DrawCountTip:SetText(GetS(41578, str))
    end
  else
    self.Result.DrawCountTip:SetText("")
  end
end

function HomelandShopOpenBoxView:ScaleTag()
  threadpool:work(function()
    local cnt = 1
    local scaleFrame = 6
    while cnt < scaleFrame do
      local scale = 1.5 - cnt * cnt / (scaleFrame * scaleFrame) * 0.5
      self.tagBg:SetWidth(scale * 143)
      self.tagBg:SetHeight(scale * 69)
      cnt = cnt + 1
      threadpool:wait(0.05)
    end
  end)
end
