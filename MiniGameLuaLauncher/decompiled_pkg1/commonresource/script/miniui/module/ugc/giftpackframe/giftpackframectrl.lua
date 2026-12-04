local GiftPackFrameCtrl = ClassEx("GiftPackFrameCtrl", ClassList.UIBaseCtrl)

function GiftPackFrameCtrl:Create(param)
  return ClassList.GiftPackFrameCtrl.new(param)
end

function GiftPackFrameCtrl:Init(param)
end

function GiftPackFrameCtrl:Start()
  self.view:InitView()
end

function GiftPackFrameCtrl:Refresh()
  self.super.Refresh(self)
  self:GiftPackFrame_OnShow()
end

function GiftPackFrameCtrl:Reset()
  self.super.Reset(self)
end

function GiftPackFrameCtrl:FGUIHandleEvent(eventName)
end

function GiftPackFrameCtrl:GiftPackFrame_OnShow()
  local color = "#c15a815"
  local costdescLab = self.view.widgets.giftPackFrameCostDesc
  local str = ""
  local mgr = GetInst("GiftPackFrameMgr")
  if not mgr.gPackDef then
    return
  end
  local gOpenType = mgr.gOpenType
  local selectIdx = mgr.selectIdx
  local gPackDef = mgr.gPackDef
  local gItemID = mgr.gItemID
  local gPackShorCutIdx = mgr.gPackShorCutIdx
  local c1 = self.view.root:getController("c1")
  c1:setSelectedIndex(1)
  if gPackDef.iNeedCostItem ~= 0 then
    local def = ItemDefCsv:getAutoUseForeignID(math.floor(gPackDef.iCostItemInfo / 1000))
    local costname = def and def.Name or "\229\156\159\229\157\151"
    local costnum = gPackDef.iCostItemInfo % 1000
    local costinfo = color .. costname .. "*" .. costnum .. "#n"
    if gPackDef.iPackType == 0 then
      str = GetS(21771, costinfo)
    else
      str = GetS(21773, costinfo, gPackDef.iMaxOpenNum)
    end
  elseif gPackDef.iPackType == 0 then
    str = GetS(21770)
  else
    str = GetS(21772, gPackDef.iMaxOpenNum)
  end
  costdescLab:setText(GenerateUBBStr(str))
  costdescLab:setColor({
    r = 152,
    g = 108,
    b = 85
  })
  local itemDef = ItemDefCsv:getAutoUseForeignID(gItemID)
  if itemDef then
    self.view.widgets.giftPackFrameTitleBkgTitle:setText(itemDef.Name)
  end
  local openbtnlab = self.view.widgets.giftPackFrameOpenBtnName
  if gOpenType == 0 then
    openbtnlab:setText(GetS(969))
  else
    openbtnlab:setText(GetS(21774))
    local openbtn = self.view.widgets.giftPackFrameOpenBtn
    if (not isAbroadEvn or not isAbroadEvn()) and 1 < ClientBackpack:getGridNum(gPackShorCutIdx) then
      local openbtnlab2 = self.view.widgets.giftPackFrameOpenAllBtnName
      openbtnlab2:setText(GetS(21774) .. GetS(23047))
      c1:setSelectedIndex(0)
    else
      c1:setSelectedIndex(1)
    end
  end
  if 0 < selectIdx then
    self:showCheckEff(selectIdx, false)
    mgr.selectIdx = 0
  end
  self:updatePackItemList()
end

function GiftPackFrameCtrl:showCheckEff(idx, bShow)
  local checkEff = self.view.widgets.giftPackFrameItemListPlane:getChildByPath("GiftPackFrameItemListItem" .. idx .. ".Checked")
  if checkEff then
    if bShow then
      checkEff:setVisible(true)
    else
      checkEff:setVisible(false)
    end
  end
end

function GiftPackFrameCtrl:updatePackItemList()
  local iMaxNum = 20
  local mgr = GetInst("GiftPackFrameMgr")
  local gPackListData = mgr.gPackListData
  local gPackDef = mgr.gPackDef
  gPackListData = {}
  local allbet = 0
  local listsize = gPackDef:getPackItemListSize()
  for i = 1, listsize do
    if i < iMaxNum then
      table.insert(gPackListData, gPackDef:getPackItemDefByIdx(i - 1))
      allbet = allbet + gPackListData[i].iRatio
    end
  end
  allbet = gPackDef.iPackType == 1 and allbet or 0
  for index = 1, #gPackListData do
    local fuluiname = "GiftPackFrameItemListItem" .. index
    local uiFrame = self.view.widgets.giftPackFrameItemListPlane:getChild(fuluiname)
    local uiFrameCustomData = {index = index}
    if uiFrame then
    else
      uiFrame = UIPackage:createObject("ugc_giftPackFrame", "GiftPackFrameItemListItem1")
      uiFrame:setName(fuluiname)
      self.view.widgets.giftPackFrameItemListPlane:addChild(uiFrame)
      uiFrame:addRelation(self.view.widgets.giftPackFrameItemListPlane, Top_Top_RelationType)
      uiFrame:addRelation(self.view.widgets.giftPackFrameItemListPlane, Left_Left_RelationType)
      self.view:addEventListener(uiFrame, UIEventType_Click, "GiftPackItemBtn_OnClick")
      self.view:addEventListener(uiFrame, UIEventType_RollOver, "GiftPackItemBtn_OnMouseEnter_PC")
      self.view:addEventListener(uiFrame, UIEventType_RollOut, "GiftPackItemBtn_OnMouseLeave_PC")
    end
    local w, h, offsetx, offsety = 8, 10, 4, 0
    local loadnum = index - 1
    local itemwidth, itemheight = uiFrame:getWidth(), uiFrame:getHeight()
    local itemdata = gPackListData[index]
    uiFrame:setPosition(offsetx + loadnum % 8 * (w + itemwidth), offsety + math.floor(loadnum / 8) * (h + itemheight))
    uiFrame:setVisible(true)
    self:setPackListItemData(index, itemdata, allbet)
    uiFrameCustomData.userData0 = math.floor(itemdata.iItemInfo / 1000)
    uiFrame:setCustomData(uiFrameCustomData)
    if index == #gPackListData then
      local listFrame = self.view.widgets.giftPackFrameItemList
      local listPanel = self.view.widgets.giftPackFrameItemListPlane
      local height = offsety + (itemheight + h) * math.floor((loadnum + 1) / 8) + 85
      if height < listFrame:getHeight() then
        height = listFrame:getHeight()
      end
      listPanel:setHeight(height)
    end
  end
end

function GiftPackFrameCtrl:setPackListItemData(idx, data, allbet)
  local fuluiname = "GiftPackFrameItemListItem" .. idx
  local uiFrame = self.view.widgets.giftPackFrameItemListPlane:getChild(fuluiname)
  local icon = uiFrame:getChild("Icon")
  local itemid = math.floor(data.iItemInfo / 1000)
  local def = ItemDefCsv:getAutoUseForeignID(itemid)
  itemid = def and def.ID or 101
  MiniuiSetItemIcon(itemid, icon)
  local itemnum = data.iItemInfo % 1000 or 1
  local lab = uiFrame:getChild("Count")
  if itemnum < 2 then
    lab:setVisible(false)
  else
    lab:setText("" .. itemnum)
    lab:setVisible(true)
  end
  local iRat = uiFrame:getChild("iRatio")
  if allbet == 0 then
    iRat:setText("")
  else
    local value = data.iRatio
    if allbet <= 100 then
      iRat:setText(string.format("%d%%", value))
    else
      local v1 = math.floor(value / 100)
      local v2 = value % 100
      if v2 == 0 then
        iRat:setText(string.format("%d%%", v1))
      else
        iRat:setText(string.format("%d.%02d%%", v1, v2))
      end
    end
  end
end

function GiftPackFrameCtrl:GiftPackFrameCloseBtnClick(obj, context)
  local mgr = GetInst("GiftPackFrameMgr")
  mgr:CloseUI()
end

function GiftPackFrameCtrl:GiftPackFrameOpenBtnClick(obj, context)
  local mgr = GetInst("GiftPackFrameMgr")
  local gOpenType = mgr.gOpenType
  local gPackDef = mgr.gPackDef
  local gItemID = mgr.gItemID
  local gPackShorCutIdx = mgr.gPackShorCutIdx
  if gOpenType == 0 then
    self:GiftPackFrameCloseBtnClick()
    return
  end
  if not CurMainPlayer or not gPackDef then
    return
  end
  local ret = 1
  local addlist = ""
  ret, addlist = CurMainPlayer:openPackGift(gItemID, gPackShorCutIdx, gPackDef.iPackID, addlist)
  if ret == 0 then
    self:GiftPackFrameCloseBtnClick()
    GetMusicManager():PlaySound2D("sounds/ui/info/book_seriesunlock.ogg", 1)
  else
    local str = ""
    if ret == 1 then
      str = GetS(21799)
    elseif ret == 3 then
      str = GetS(21800)
    else
      str = GetS(21798)
    end
    ShowGameTips(str, 3)
    GetMusicManager():PlaySound2D("sounds/ui/info/crafting_error.ogg", 1)
  end
end

function GiftPackFrameCtrl:GiftPackFrameOpenAllBtnClick(obj, context)
  local mgr = GetInst("GiftPackFrameMgr")
  local gOpenType = mgr.gOpenType
  local gPackDef = mgr.gPackDef
  local gItemID = mgr.gItemID
  local gPackShorCutIdx = mgr.gPackShorCutIdx
  if gOpenType == 0 then
    self:GiftPackFrameCloseBtnClick()
    return
  end
  if not CurMainPlayer or not gPackDef then
    return
  end
  local icount = ClientBackpack:getGridNum(gPackShorCutIdx)
  if 1 < icount then
    local ret = 0
    local addlist = ""
    local opend = false
    for i = 1, icount do
      ret, addlist = CurMainPlayer:openPackGift(gItemID, gPackShorCutIdx, gPackDef.iPackID, addlist)
      if ret ~= 0 then
        break
      else
        opend = true
      end
    end
    if opend then
      self:GiftPackFrameCloseBtnClick()
      GetMusicManager():PlaySound2D("sounds/ui/info/book_seriesunlock.ogg", 1)
    end
    if ret ~= 0 then
      local str = ""
      if ret == 1 then
        str = GetS(21799)
      elseif ret == 3 then
        str = GetS(21800)
      else
        str = GetS(21798)
      end
      ShowGameTips(str, 3)
      GetMusicManager():PlaySound2D("sounds/ui/info/crafting_error.ogg", 1)
    end
  end
end

function GiftPackFrameCtrl:GiftPackItemBtn_OnClick(obj, context)
  local mgr = GetInst("GiftPackFrameMgr")
  local selectIdx = mgr.selectIdx
  local customData = obj:getCustomData()
  if not customData then
    return
  end
  local idx = customData.index
  if idx == selectIdx then
    return
  end
  if 0 < selectIdx then
    self:showCheckEff(selectIdx, false)
  end
  selectIdx = idx
  mgr.selectIdx = idx
  self:showCheckEff(selectIdx, true)
  self:GiftPackItemBtn_OnMouseEnter_PC(obj, context)
end

function GiftPackFrameCtrl:GiftPackItemBtn_OnMouseEnter_PC(obj, context)
  local mgr = GetInst("GiftPackFrameMgr")
  local customData = obj:getCustomData()
  if not customData then
    return
  end
  local idx = customData.index
  local itemid = customData.userData0
  local def = ItemDefCsv:getAutoUseForeignID(itemid)
  itemid = def and def.ID or 101
  SetMTipsInfo(-1, obj:getName(), false, itemid)
end

function GiftPackFrameCtrl:GiftPackItemBtn_OnMouseLeave_PC(obj, context)
  HideMTipsInfo()
end

function GiftPackFrameCtrl:getTipsPos(btnName, tipW, tipH)
  local plane = self.view.widgets.giftPackFrameItemListPlane
  if not plane then
    return
  end
  local btn = plane:getChild(btnName)
  if not btn then
    return
  end
  local rect = GetMiniUINodeToRootRect(btn)
  local x = rect.x - tipW / 2
  local y = rect.y - tipH
  return x, y
end
