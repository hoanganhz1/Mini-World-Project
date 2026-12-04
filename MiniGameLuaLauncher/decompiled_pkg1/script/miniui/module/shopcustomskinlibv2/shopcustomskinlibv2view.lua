local ShopCustomSkinLibv2View = Class("ShopCustomSkinLibv2View", ClassList.UIBaseView)

function ShopCustomSkinLibv2View:Create(param)
  return ClassList.ShopCustomSkinLibv2View.new(param)
end

function ShopCustomSkinLibv2View:onHide()
  self.reportAdvert = {}
end

function ShopCustomSkinLibv2View:Init(param)
  DebugRechargeActivityPrint("ShopCustomSkinLibv2View:Init")
  self.root:SetFrameLevel(1100)
  self.activityTitleList = {}
  self.moduleList = {}
  self.pkgpath = "miniui/miniworld/CustomAvatar"
  UIPackage:addPackage(self.pkgpath)
  self.imgUrlHead = "ui://ShopCustomSkinLibv2/"
end

function ShopCustomSkinLibv2View:Start()
  self.reportAdvert = {}
  self.define.part = {
    iconPath = "ui/roleicons/avatar_icon1000_%s.png",
    defaultIconPath = "ui/roleicons/sdjm_bd07_no.png",
    sortBase1 = 1000000,
    sortBase2 = 10000,
    sortBase3 = 100,
    sortBase4 = 1
  }
  self.searchInputCtrl = self.widgets.node_skinPartSelect:getController("searchInput")
  self.listEmptyStatusCtrl = self.widgets.node_skinPartSelect:getController("listEmptyStatus")
  self.skinPartSelectTypeCtrl = self.widgets.node_skinPartSelect:getController("skinPartSelectType")
  self.avatarModule = self:addAvatarModule({})
  self:ChangeAvatarScale(1.05)
  self:SetAvatarSize(500, 600)
  self.widgets.lbl_watchADTimes:setText("--")
end

function ShopCustomSkinLibv2View:onUpdate(dt)
  for key, module in pairs(self.moduleList) do
    if module.code and module.code.OnUpdate and module.node:isVisible() then
      module.code:OnUpdate(dt)
    end
  end
end

function ShopCustomSkinLibv2View:addAvatarModule(moduleData)
  DebugRechargeActivityPrint("ShopCustomSkinLibv2View:addAvatarModule start =")
  local classlua = "CustomAvatarAutoGen"
  local packageName = "CustomAvatar"
  local fuiNodeName = "CustomAvatar"
  local newNode = UIPackage:createObject(packageName, fuiNodeName)
  if not newNode then
    DebugRechargeActivityPrint("addAvatarModule createObject fail name =", packageName, fuiNodeName)
    return
  end
  self.widgets.avatarArea:addChild(newNode)
  local pos = self.widgets.avatarArea:getPosition()
  newNode:setPosition(0, 0)
  DebugRechargeActivityPrint("newNode:setPosition", pos.x, pos.y)
  newNode:setName(classlua)
  if not ClassList[classlua] then
    DebugRechargeActivityPrint("addFirstRechargeModule ClassList[classlua] = nil", classlua)
    return
  end
  local nodecode = ClassList[classlua].new(moduleData)
  nodecode:setRoot(newNode)
  nodecode:onLoad()
  nodecode:init(moduleData)
  nodecode:onShow()
  newNode:addRelation(self.widgets.avatarArea, Center_Center_RelationType)
  return {node = newNode, code = nodecode}
end

function ShopCustomSkinLibv2View:SetARTexture(texInfo)
  if self.avatarModule and self.avatarModule.code then
    self.avatarModule.code.ctrl:SetARTexture(texInfo)
  else
    print("ShopCustomSkinLibv2View:TryOnSkinPart no avatar")
  end
end

function ShopCustomSkinLibv2View:TryOnSkinPart(skinPartDef, ingoreAnim)
  if self.avatarModule and self.avatarModule.code then
    self.avatarModule.code.ctrl:TryOnSkinPart(skinPartDef, ingoreAnim)
  else
    print("ShopCustomSkinLibv2View:TryOnSkinPart no avatar")
  end
end

function ShopCustomSkinLibv2View:TakeOffSkinPart(skinPartDef, noNeedFillDefault)
  if self.avatarModule and self.avatarModule.code then
    self.avatarModule.code.ctrl:TakeOffSkinPart(skinPartDef, noNeedFillDefault)
  else
    print("ShopCustomSkinLibv2View:TakeOffSkinPart no avatar")
  end
end

function ShopCustomSkinLibv2View:ClearSkinPart(empty)
  if self.avatarModule and self.avatarModule.code then
    if empty then
      self.avatarModule.code.ctrl:ClearPart()
    else
      self.avatarModule.code.ctrl:SetDefaulAvatarPart()
    end
  else
    print("ShopCustomSkinLibv2View:ClearSkinPart no avatar")
  end
end

function ShopCustomSkinLibv2View:PlayDefaultAnim()
  if self.avatarModule and self.avatarModule.code then
    self.avatarModule.code.ctrl:PlayDefaultAnim()
  else
    print("ShopCustomSkinLibv2View:PlayDefaultAnim no avatar")
  end
end

function ShopCustomSkinLibv2View:ChangeAvatarScale(newScale)
  if self.avatarModule and self.avatarModule.code then
    self.avatarModule.code.ctrl:ChangeAvatarScale(newScale)
  else
    print("ShopCustomSkinLibv2View:ChangeAvatarScale no avatar")
  end
end

function ShopCustomSkinLibv2View:SetAvatarSize(w, h)
  if self.avatarModule and self.avatarModule.code then
    self.avatarModule.code.ctrl:SetAvatarSize(w, h)
  else
    print("ShopCustomSkinLibv2View:SetAvatarSize no avatar")
  end
end

function ShopCustomSkinLibv2View:ModuleOnRemove()
  print("ShopCustomSkinLibv2View:ModuleOnRemove")
  if self.avatarModule then
    if self.avatarModule.code and self.avatarModule.code.onRemove then
      self.avatarModule.code:onRemove()
    end
    self.avatarModule = nil
  end
end

function ShopCustomSkinLibv2View:SetSkinPartSelectVirtual()
  self.widgets.list_partSelect:setVirtual()
end

function ShopCustomSkinLibv2View:SkinPartSelectNum(num)
  self.partSelectNum = num
  self.widgets.list_partSelect:setNumItems(num)
  self.listEmptyStatusCtrl:setSelectedIndex(0 < num and 0 or 1)
  self:UpdatePageNum()
end

function ShopCustomSkinLibv2View:SkinPartTypeNum(num)
  self.widgets.list_partType:setNumItems(num)
end

function ShopCustomSkinLibv2View:SetSkinPartSelectType(index)
  self.skinPartSelectTypeCtrl:setSelectedIndex(index)
end

function ShopCustomSkinLibv2View:GetSkinPartSelectType()
  return self.skinPartSelectTypeCtrl:getSelectedIndex()
end

function ShopCustomSkinLibv2View:UpdateSkinPartTypeButton(index, obj, itemData)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  local text = itemObj:getChild("lbl_idx")
  local icon = itemObj:getChild("icon")
  text:setText(GetS(itemData.nameID))
  icon:setURL("ui://ShopCustomSkinLibv2/icon/" .. itemData.icon)
  DebugRechargeActivityPrint("setURL", itemData.icon)
end

function ShopCustomSkinLibv2View:UpdateSkinPartSelectButton(index, obj, itemData)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  local buttonSelectCtrl = itemObj:getController("button")
  local stateItemCtrl = itemObj:getController("type")
  local text = itemObj:getChild("lbl_idx")
  local icon = itemObj:getChild("loader_avatar")
  local btn_buy = itemObj:getChild("btn_buy")
  local img_ExperienceLimit = itemObj:getChild("img_ExperienceLimit")
  local img_ExperienceLimitBg = itemObj:getChild("img_ExperienceLimitBg")
  local lbl_timeLimit = itemObj:getChild("lbl_timeLimit")
  local lbl_buyLimit = itemObj:getChild("lbl_buyLimit")
  local icon_buy = btn_buy:getChild("icon")
  local num_buy = btn_buy:getChild("num")
  local btn_tryon = itemObj:getChild("btn_tryon")
  local state_tryon = btn_tryon:getController("state")
  local btn_advert = itemObj:getChild("btn_advert")
  local state_advert = btn_advert:getController("num")
  local num_advert = btn_advert:getChild("n6")
  local btn_advert_v2 = itemObj:getChild("btn_advert2")
  local num_advert_v2 = btn_advert_v2:getChild("lbl_num")
  text:setText(tostring(index))
  local partDef = itemData.partDef
  if GetInst("ShopService"):CheckSkinPartRes(partDef.ModelID, nil, icon) == 0 then
    icon:setURL(string.format(self.define.part.iconPath, partDef.ModelID))
  else
    icon:setURL(self.define.part.defaultIconPath)
  end
  icon_buy:setURL(itemData.cost_iconUrl)
  num_buy:setText(itemData.cost_text)
  buttonSelectCtrl:setSelectedIndex(itemData.isSelected and 1 or 0)
  local isOwn = false
  local ownForever = false
  if not itemData.canBuy then
    if itemData.buyLimit.buyLimitTipsIsShow then
      stateItemCtrl:setSelectedIndex(3)
      lbl_buyLimit:setText(itemData.buyLimit.buyLimitTipsStr)
    else
      isOwn = true
      stateItemCtrl:setSelectedIndex(2)
      state_tryon:setSelectedIndex(itemData.isSelected and 1 or 0)
      ownForever = true
    end
  elseif itemData.isAdvert then
    if itemData.isPc then
      stateItemCtrl:setSelectedIndex(3)
    else
      stateItemCtrl:setSelectedIndex(1)
    end
    lbl_buyLimit:setText(GenerateUBBStr(GetS(55557)))
  elseif partDef.Tag == 8 then
    stateItemCtrl:setSelectedIndex(4)
  elseif itemData.buyLimit.buyLimitTipsIsShow then
    stateItemCtrl:setSelectedIndex(3)
    lbl_buyLimit:setText(itemData.buyLimit.buyLimitTipsStr)
  else
    stateItemCtrl:setSelectedIndex(0)
  end
  if itemData.isAdvert then
    if not self.reportAdvert[partDef.AdTaskId] then
      self.reportAdvert[partDef.AdTaskId] = true
      AD_StandReportEventShow("0", 32, false)
    end
    local condition = itemData.advert_condition or 0
    local progress = itemData.advert_progress or 0
    if condition <= 1 then
      state_advert:setSelectedIndex(0)
    else
      state_advert:setSelectedIndex(1)
      num_advert:setText(progress .. "/" .. condition)
    end
  end
  if itemData.adCfg and not itemData.isAdvert and not ownForever then
    local maxCount = itemData.adCfg.count or 0
    num_advert_v2:setText(string.format("%d/%d", itemData.adPlayCount, maxCount))
    btn_advert_v2:setVisible(not itemData.isPc)
  else
    btn_advert_v2:setVisible(false)
  end
  btn_advert_v2:setGrayed(itemData.adButtonGray and true or false)
  img_ExperienceLimit:setVisible(false)
  img_ExperienceLimitBg:setVisible(itemData.ExperimentState)
  lbl_timeLimit:setVisible(itemData.ExperimentState)
  lbl_timeLimit:setText(tostring(itemData.ExperimentRemainTime))
  img_ExperienceLimit:setVisible(itemData.ExperienceState)
  self:UpdateJumpBtn(partDef.ModelID, itemObj, isOwn)
end

function ShopCustomSkinLibv2View:UpdateJumpBtn(avatarId, itemObj, isOwn)
  if not ShopJumpData or not ShopJumpManager then
    return
  end
  local stringId, jumpId = ShopJumpData:GetCfg(avatarId, ShopJumpCfgType.Avata)
  local btn_jump2 = itemObj:getChildByPath("btn_jump2")
  local btn_buy = itemObj:getChildByPath("btn_buy")
  local lbl_buyLimit = itemObj:getChildByPath("lbl_buyLimit")
  local btn_tryon = itemObj:getChildByPath("btn_tryon")
  local btn_jump = itemObj:getChildByPath("btn_jump")
  
  local function ShowJump2(isShow)
    btn_buy:setVisible(not isShow)
    lbl_buyLimit:setVisible(not isShow)
    btn_tryon:setVisible(not isShow)
    btn_jump:setVisible(not isShow)
    btn_jump2:setVisible(isShow)
  end
  
  if isOwn then
    ShowJump2(false)
    return
  end
  if not stringId and not jumpId then
    ShowJump2(false)
    return
  end
  ShowJump2(true)
  local txt = itemObj:getChildByPath("btn_jump2.content")
  if stringId then
    txt:setText(GetS(stringId))
  else
    txt:setText("")
  end
end

function ShopCustomSkinLibv2View:UpdatePartTypeTab(curPartTabType)
  if curPartTabType then
    curPartTabType = curPartTabType - 1
    if 0 <= curPartTabType then
      self.widgets.list_partType:setSelectedIndex(curPartTabType)
    else
    end
  end
end

function ShopCustomSkinLibv2View:SetSortText(curPartSortText)
  print("ShopCustomSkinLibv2View:SetSortText ", curPartSortText)
end

function ShopCustomSkinLibv2View:UpdatePageNum()
  local totalNum = self.widgets.list_partSelect:getNumItems()
  local fullPage = math.floor(totalNum / 9)
  print("ceshi getFirstChildInView 1111")
  local firstChildIndex = self.widgets.list_partSelect:getFirstChildInView()
  local curPage = math.floor(firstChildIndex / 9) + 1
  print("ceshi getFirstChildInView 2222")
  local str = tostring(curPage) .. "/" .. tostring(fullPage)
  self.widgets.lbl_partPageNum:setText(str)
end

function ShopCustomSkinLibv2View:UpdatePartListView()
  self.widgets.list_partSelect:refreshVirtualList()
end

function ShopCustomSkinLibv2View:InitSkinPartSortTypeBox(sortTextList)
  print("InitSkinPartSortTypeBox", sortTextList)
  self.widgets.cb_skinPartSel:setItems(sortTextList)
  self.widgets.cb_skinPartSel:refresh()
  self.widgets.cb_skinPartSel:setSelectedIndex(0)
end

function ShopCustomSkinLibv2View:RemoveSkinPartSortTypeDropPopup()
end

function ShopCustomSkinLibv2View:ShowSkinPartSortTypeDropPopup(isShow)
  self.widgets.cb_skinPartSel:setVisible(isShow)
end

function ShopCustomSkinLibv2View:getSkinPartSelIndex()
  local selectIndex = self.widgets.cb_skinPartSel:getSelectedIndex() + 1
  return selectIndex
end

function ShopCustomSkinLibv2View:ShowSearchBox(isShow)
  self.searchInputCtrl:setSelectedIndex(isShow and 1 or 0)
end

function ShopCustomSkinLibv2View:ShowSearchRedPoint(isShow)
  self.widgets.img_redpoint:setVisible(isShow)
end

function ShopCustomSkinLibv2View:ShowColorBlockBtns(skinPart)
  if skinPart and skinPart.RGBA then
    for i = 1, 3 do
      local blockBtn = self.widgets.btn_color[i]
      local blockBg = self.widgets.btn_color_bg[i]
      local partColor = loadstring("return " .. skinPart.RGBA)()
      if partColor and 0 < #partColor and partColor[i] then
        blockBtn:setVisible(true)
        if skinPart.skin and skinPart.skin.Data and skinPart.skin.Data.DyeInfo and 0 < #skinPart.skin.Data.DyeInfo and skinPart.skin.Data.DyeInfo[i] and #skinPart.skin.Data.DyeInfo[i] == 4 then
          local dyeInfo = skinPart.skin.Data.DyeInfo
          local useSingleColor = {}
          useSingleColor.r = math.floor(dyeInfo[i][2] * 255)
          useSingleColor.g = math.floor(dyeInfo[i][3] * 255)
          useSingleColor.b = math.floor(dyeInfo[i][4] * 255)
          blockBg:setColor(useSingleColor)
        else
          local useSingleColor = {}
          if #partColor[i] == 4 then
            useSingleColor.r = partColor[i][2]
            useSingleColor.g = partColor[i][3]
            useSingleColor.b = partColor[i][4]
          else
            useSingleColor.r = 255
            useSingleColor.g = 255
            useSingleColor.b = 255
          end
          blockBg:setColor(useSingleColor)
        end
      else
        blockBtn:setVisible(false)
      end
    end
  end
end

function ShopCustomSkinLibv2View:ShowColorPanel(blockIndex, blockHSB)
  self.widgets.slider_hue:setValue(blockHSB[1] * 100)
  self.widgets.slider_saturation:setValue(blockHSB[2] * 100)
  self.widgets.slider_lightness:setValue(blockHSB[3] * 100)
end

function ShopCustomSkinLibv2View:SetActorPartColor(hsb, partId, partType, colorBlockIndex)
  local param = {}
  param.colorInfo = {}
  param.colorInfo[1] = {}
  param.colorInfo[1].color = {}
  param.colorInfo[1].color[colorBlockIndex] = {}
  param.colorInfo[1].color[colorBlockIndex][1] = colorBlockIndex
  param.colorInfo[1].color[colorBlockIndex][2] = hsb[1]
  param.colorInfo[1].color[colorBlockIndex][3] = hsb[2]
  param.colorInfo[1].color[colorBlockIndex][4] = hsb[3]
  param.colorInfo[1].partId = partId
  param.colorInfo[1].partType = partType
  param.body = self.avatarModule and self.avatarModule.code.ctrl.view:GetActor()
  param.isAsyn = false
  GetInst("AvatarBodyManager"):SetSkinPartColor(param)
end

function ShopCustomSkinLibv2View:ScrollPartListView(modelId_index)
  self.widgets.list_partSelect:scrollToView(modelId_index - 1)
end

function ShopCustomSkinLibv2View:RefreshBindSkinView(skipID, nameBg)
  self.widgets.btn_skin_detail:setVisible(false)
  self.widgets.bind_skin_name:setVisible(false)
  self.widgets.bind_skin_ani:setVisible(false)
  if skipID then
    local skinDef = RoleSkinCsv:get(skipID)
    if skinDef then
      self.widgets.btn_skin_detail:setVisible(true)
      self.widgets.bind_skin_name:setVisible(true)
      self.widgets.bind_skin_name:setText(skinDef.Name)
    end
  end
  if nameBg and nameBg ~= "" then
    self.widgets.bind_skin_ani:setVisible(true)
    self.widgets.bind_skin_ani:setURL(string.format("ui/mobile/texture0/bigtex/%s.gif", nameBg))
  end
end

function ShopCustomSkinLibv2View:RefreshAvatarBg(bg_url)
  self.widgets.avatar_bg:setVisible(false)
  if bg_url and bg_url ~= "" then
    self.widgets.avatar_bg:setVisible(true)
    self.widgets.avatar_bg:setURL(string.format("ui/mobile/texture0/bigtex/%s.png", bg_url))
  end
end

function ShopCustomSkinLibv2View:SetTodayTotalADPlayTimes(timesNum, totalAmount)
  if not timesNum or not totalAmount then
    self.widgets.lbl_watchADTimes:setText("")
    return
  end
  local remainTimes = totalAmount - timesNum
  if remainTimes < 0 then
    remainTimes = 0
  end
  local str = GetS(70568, tostring(remainTimes))
  self.widgets.lbl_watchADTimes:setText(str)
end
