local ToolBoxFrameAutoGen = Class("ToolBoxFrameAutoGen", ClassList.MiniUICommonNodeClass)
local ToolBoxFrameCtrl, ToolBoxFrameModel, ToolBoxFrameView = GetInst("MiniUIManager"):GetMVC("ToolBoxFrameAutoGen")
local ID, CurIndexH, CurIndexW, curTag, curTagIndex, curTagObj, cursinData, curFatherSingle, curChildSingle, curKonwn
local TagList = {
  {
    Title = GetS(2135),
    Index = COMMON_PRODUCT_LIST_INDEX
  },
  {
    Title = GetS(2136),
    Index = EQUIP_PRODUCT_LIST_INDEX
  },
  {
    Title = GetS(2137),
    Index = PROPS_PRODUCT_LIST_INDEX
  },
  {
    Title = GetS(2138),
    Index = MATERIAL_PRODUCT_LIST_INDEX
  },
  {
    Title = GetS(2139),
    Index = BUILD_PRODUCT_LIST_INDEX
  },
  {
    Title = GetS(2141),
    Index = DECORATE_PRODUCT_LIST_INDEX
  }
}
local PoolURL = {
  FatherUrl = "ui://wypxe6zzrpkrw1za7",
  ChildUrl1 = "ui://wypxe6zzrpkrw1za8",
  ChildUrl2 = "ui://wypxe6zzrpkrw1zad",
  ChildUrl3 = "ui://wypxe6zzrpkrw1zae",
  ChildUrl4 = "ui://wypxe6zzrpkrw1zaf",
  ChildUrlBig1 = "ui://wypxe6zzravnw1zb4",
  ChildUrlBig2 = "ui://wypxe6zzravnw1zb6",
  FatherSingle = "ui://wypxe6zzrpkrw1za9",
  ChildSingle = "ui://wypxe6zzrpkrw1za6"
}
local RealSelect = 1
local CurCraftID, curCallBack, curChildCallBack, curClickTagCallBack, RPCallBack, RenderAll
local searching = false
local searchHistory = {}

function ToolBoxFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ToolBoxFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.ctrl:UpdateAllGrid()
  self.firstInit = 0
  self.ctrl.m_timer = nil
  self.ctrl:SetNodeStr()
  self.ctrl:SetInit()
end

function ToolBoxFrameAutoGen:onShow()
  self.ctrl:Refresh()
  if not CurMainPlayer or CurMainPlayer:isSightMode() then
  end
  self.ctrl:UpdateAllGrid()
  self.ctrl:SetInit()
end

function ToolBoxFrameAutoGen:onHide()
  self.ctrl:Reset()
  if not CurMainPlayer or CurMainPlayer:isSightMode() then
  end
end

function ToolBoxFrameAutoGen:onRemove()
  self.ctrl:Remove()
  self:_Unreg()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
  if not CurMainPlayer or CurMainPlayer:isSightMode() then
  end
  if self.ctrl.BTNRecipeId then
    GetInst("MiniUIScheduler"):unreg(self.ctrl.BTNRecipeId)
    self.ctrl.BTNRecipeId = nil
  end
  self.ctrl:unregMatStar()
end

function ToolBoxFrameAutoGen:_Unreg()
  GetInst("MiniUIScheduler"):unreg(self.ctrl.m_timer)
  self.ctrl.m_timer = nil
end

function ToolBoxFrameCtrl:RegisterUIEvents()
  local muied = GetInst("MiniUIEventDispatcher")
  muied:addEventListener(self.view.widgets.Close, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("ToolBoxFrameAutoGen")
  end)
  muied:addEventListener(self.view.widgets.AllTagBtn, UIEventType_Click, function(obj, context)
    self:ChangeAllTagBtn()
  end)
  muied:addEventListener(self.view.widgets.SearchBTN, UIEventType_Click, function(obj, context)
    self:DoSearch(nil)
  end)
  muied:addEventListener(self.view.widgets.BackBtn, UIEventType_Click, function(obj, context)
    self:UnDoSearch()
  end)
  muied:addEventListener(self.view.widgets.CloseMakeTipsBTN, UIEventType_Click, function(obj, context)
    self:CloseMakeTips()
  end)
  muied:addEventListener(self.view.widgets.makeTipsBTN, UIEventType_Click, function(obj, context)
    self:MakeTipsBtn()
  end)
  self:SetTagEvent()
  self:SetUDEvent()
  self:SetSelectEvent()
  self:SetRpEvent()
  self:SetPallEvent()
end

function ToolBoxFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.WillDeleteSave = self.root:getChild("TestSave")
  self.widgets.WillDeleteLoad = self.root:getChild("TestLoad")
  self.widgets.WillDeleteInput = self.root:getChild("TestInput")
  self.widgets.Mask = self.root:getChild("btn_mask")
  self.widgets.LU = self.root:getChild("btn_LU")
  self.widgets.LD = self.root:getChild("btn_LD")
  self.widgets.Close = self.root:getChildByPath("gp_title.btn_close")
  self.widgets.BlockName = self.root:getChildByPath("gp_title.title")
  self.widgets.T1zd = self.root:getChild("T1zd")
  self.widgets.T2zz = self.root:getChild("T2zz")
  self.widgets.T3yz = self.root:getChild("T3yz")
  self.widgets.T4jx = self.root:getChild("T4jx")
  self.widgets.T5jz = self.root:getChild("T5jz")
  self.widgets.T6qt = self.root:getChild("T6qt")
  self.widgets.TagAll = {
    self.widgets.T1zd,
    self.widgets.T2zz,
    self.widgets.T3yz,
    self.widgets.T4jx,
    self.widgets.T5jz,
    self.widgets.T6qt
  }
  self.widgets.MainList = self.root:getChild("MainList")
  self.widgets.ItemName = self.root:getChild("ItemName")
  self.widgets.ItemBox = self.root:getChild("ItemBox")
  self.widgets.ItemIcon = self.root:getChildByPath("ItemBox.icon")
  self.widgets.ItemDesc = self.root:getChild("ItemDesc")
  self.widgets.ListAll = self.root:getChild("RP_ListAll")
  self.widgets.SearchBox = self.root:getChild("SearchBox")
  self.widgets.SearchBTN = self.root:getChildByPath("SearchBox.buttonSearch")
  self.widgets.SearchEdit = self.root:getChildByPath("SearchBox.edit")
  self.widgets.AllTagBtn = self.root:getChild("AllTagBtn")
  self.widgets.BackBtn = self.root:getChild("BackBtn")
  self.widgets.makeTips = self.root:getChild("makeTips")
  self.widgets.CloseMakeTipsBTN = self.root:getChildByPath("makeTips.btn_close_small")
  self.widgets.makeTipsBTN = self.root:getChildByPath("makeTips.btn_right")
  self.widgets.Pall = {
    self.root:getChild("p1"),
    self.root:getChild("p2"),
    self.root:getChild("p3"),
    self.root:getChild("p4"),
    self.root:getChild("p5"),
    self.root:getChild("p6")
  }
  self.widgets.CountSelect = {
    Icon = self.root:getChildByPath("CountSelect.Icon"),
    Btn = self.root:getChildByPath("CountSelect.Btn"),
    Text = self.root:getChildByPath("CountSelect.Select.inputtext"),
    Less = self.root:getChildByPath("CountSelect.Select.btn_less"),
    More = self.root:getChildByPath("CountSelect.Select.btn_more"),
    Max = self.root:getChildByPath("CountSelect.Select.btn_max")
  }
  self.widgets.RP = {
    BG = {
      self.root:getChild("RP_icon_bg1"),
      self.root:getChild("RP_icon_bg2"),
      self.root:getChild("RP_icon_bg21"),
      self.root:getChild("RP_icon_bg22"),
      self.root:getChild("RP_ltext")
    },
    ListAll = self.root:getChild("RP_ListAll"),
    Name = self.root:getChild("RP_Name"),
    Group = self.root:getChild("RP_Group"),
    AddBtn = self.root:getChildByPath("RP_Group.RP_add"),
    LessBtn = self.root:getChildByPath("RP_Group.RP_less"),
    MakeBtn = self.root:getChildByPath("RP_Group.Make"),
    MatBtn = self.root:getChildByPath("RP_Group.RP_mat"),
    StarBtn = self.root:getChildByPath("RP_Group.RP_star"),
    RpBar = self.root:getChildByPath("RP_Group.RPBar"),
    RpBarU = self.root:getChildByPath("RP_Group.RPBar.BarUp")
  }
end

function ToolBoxFrameCtrl:ChangeAllTagBtn()
  local old = self.view.widgets.AllTagBtn:getController("classify"):getSelectedIndex()
  if old == 0 then
    old = 1
  else
    old = 0
  end
  self.view.widgets.AllTagBtn:getController("classify"):setSelectedIndex(old)
  self:ReRenderMake(old)
end

function ToolBoxFrameCtrl:ReRenderMake(tag)
  RenderAll = tag == 1
  if curClickTagCallBack then
    self:ClickTag(curClickTagCallBack.obj, curClickTagCallBack.tagindex, curClickTagCallBack.index)
  end
end

function ToolBoxFrameCtrl:ShowMake(tag)
  self.view.widgets.T1zd:setVisible(tag)
  self.view.widgets.T2zz:setVisible(tag)
  self.view.widgets.T3yz:setVisible(tag)
  self.view.widgets.T4jx:setVisible(tag)
  self.view.widgets.T5jz:setVisible(tag)
  self.view.widgets.T6qt:setVisible(tag)
  self.view.widgets.BackBtn:setVisible(false)
  self.view.root:getChild("icon_bg1"):setVisible(tag)
  self.view.root:getChild("icon_bgup"):setVisible(tag)
  self.view.root:getChild("icon_bgdown"):setVisible(tag)
  self.view.root:getChild("CountSelect"):setVisible(tag)
  self.view.root:getChild("MDesc"):setVisible(tag)
  self.view.widgets.AllTagBtn:setVisible(tag)
  for i = 1, #self.view.widgets.Pall do
    self.view.widgets.Pall[i]:setVisible(tag)
  end
  self.view.widgets.MainList:setVisible(tag)
  self.view.widgets.ItemName:setVisible(tag)
  self.view.widgets.ItemBox:setVisible(tag)
  self.view.widgets.ItemDesc:setVisible(tag)
  self.view.widgets.SearchBox:setVisible(tag)
  self.view.widgets.makeTips:setVisible(false)
end

function ToolBoxFrameCtrl:ShowRepair(tag)
  for i = 1, #self.view.widgets.RP.BG do
    self.view.widgets.RP.BG[i]:setVisible(tag)
  end
  self.view.widgets.RP.ListAll:setVisible(tag)
  self.view.widgets.RP.Name:setVisible(tag)
  self.view.widgets.RP.Name:setText("")
  self.view.widgets.RP.Group:setVisible(tag)
  if not tag then
    self:ClearList(self.view.widgets.RP.Group:getChild("RP_list"))
  end
end

function ToolBoxFrameCtrl:SetNodeStr()
  self.view.widgets.BlockName:setText(ItemDefCsv:get(self.model:GetIncomingParam().id).Name)
  self.view.widgets.makeTips:getChild("btn_right"):getChild("text_btn"):setText(GetS(3084))
  self.view.widgets.T1zd:getChild("title"):setText(TagList[1].Title)
  self.view.widgets.T2zz:getChild("title"):setText(TagList[2].Title)
  self.view.widgets.T3yz:getChild("title"):setText(TagList[3].Title)
  self.view.widgets.T4jx:getChild("title"):setText(TagList[4].Title)
  self.view.widgets.T5jz:getChild("title"):setText(TagList[5].Title)
  self.view.widgets.T6qt:getChild("title"):setText(TagList[6].Title)
  self.view.widgets.LU:getChild("lbl_Text"):setText(GetS(41355))
  self.view.widgets.LD:getChild("lbl_Text"):setText(GetS(2093))
  self.view.widgets.RP.Group:getChild("RP_mat"):getChild("Text"):setText(GetS(2138))
  self.view.widgets.RP.Group:getChild("RP_star"):getChild("Text"):setText(GetS(73))
  self.view.widgets.RP.MakeBtn:getChild("title"):setText(GetS(3085))
end

function ToolBoxFrameCtrl:getCurCraftList()
  return LuaCraftMgr:getCurCraftList(false)
end

function ToolBoxFrameCtrl:ClickTag(obj, tagindex, index)
  curTag = tagindex
  curTagIndex = index
  curTagObj = obj
  CurIndexH = nil
  CurIndexW = nil
  CurCraftID = nil
  curCallBack = nil
  curChildCallBack = nil
  curFatherSingle = nil
  curChildSingle = nil
  curClickTagCallBack = {}
  curClickTagCallBack.obj = obj
  curClickTagCallBack.tagindex = tagindex
  curClickTagCallBack.index = index
  searchHistory.curTag1 = obj
  searchHistory.curTag2 = tagindex
  searchHistory.curTag3 = index
  searching = false
  self.view.widgets.T1zd:getController("select"):setSelectedIndex(1)
  self.view.widgets.T2zz:getController("select"):setSelectedIndex(1)
  self.view.widgets.T3yz:getController("select"):setSelectedIndex(1)
  self.view.widgets.T4jx:getController("select"):setSelectedIndex(1)
  self.view.widgets.T5jz:getController("select"):setSelectedIndex(1)
  self.view.widgets.T6qt:getController("select"):setSelectedIndex(1)
  obj:getController("select"):setSelectedIndex(0)
  GetInst("MiniUIScheduler"):unreg(self.m_timer)
  self.m_timer = nil
  self.view.widgets.BackBtn:setVisible(false)
  if not RenderAll then
    self:RenderTag(index, tagindex)
    if curCallBack then
      curCallBack.func(curCallBack.single, nil, self, curCallBack.i, curCallBack.j, curCallBack.tagindex, curCallBack.id)
    end
    if curChildCallBack then
      curChildCallBack.func(curChildCallBack.single, nil, self, curChildCallBack.result, curChildCallBack.craft)
    end
  else
    self:RenderAllTag(index, tagindex)
    if curChildCallBack then
      curChildCallBack.func(curChildCallBack.single, nil, self, curChildCallBack.result, curChildCallBack.craft)
    end
  end
end

local function EventFuncChild(obj, context, self, resultID, craftID)
  if obj == nil then
    return
  end
  if curChildSingle then
    curChildSingle:getController("isSelect"):setSelectedIndex(0)
  end
  curChildSingle = obj
  curChildSingle:getController("isSelect"):setSelectedIndex(1)
  CurCraftID = craftID
  RealSelect = 1
  self:RenderRU(resultID)
  self:SetCraft(obj, resultID, craftID, 1)
  if not searching then
    searchHistory.C4 = resultID
    searchHistory.C5 = craftID
    searchHistory.Cindex = obj:getCustomData()
  end
end

function ToolBoxFrameCtrl:SetCraft(obj, resultID, craftID, idx)
  if not craftID then
    return
  end
  local craftDef = DefMgr:getCraftingDef(craftID)
  local ResultCount = craftDef.ResultCount
  local count, matInfo = self:GetMaterialNum(craftDef)
  if not craftDef or count == 0 then
    return
  end
  self.view.widgets.CountSelect.Text:setText(RealSelect * ResultCount)
  if obj then
    curKonwn = obj:getController("unKonw"):getSelectedIndex()
  end
  if curKonwn == 1 then
    self:LockPall(count)
    return
  end
  self:ResetPall()
  local itemList = {}
  for i = 1, count do
    self:SetSingleCraft(self.view.widgets.Pall[i], matInfo[i], craftDef, itemList)
    table.insert(itemList, matInfo[i])
  end
end

function ToolBoxFrameCtrl:GetGText(text)
  return GenerateUBBStr("#c0aba1d" .. text .. "#n")
end

function ToolBoxFrameCtrl:GetRText(text)
  return GenerateUBBStr("#ce36253" .. text .. "#n")
end

function ToolBoxFrameCtrl:SetSingleCraft(obj, matInfo, craftDefInfo)
  local itemDef = ItemDefCsv:get(matInfo.id)
  if matInfo.id == 0 or itemDef == nil then
    return
  end
  obj:setCustomData(matInfo.id)
  obj:getChild("Name"):setText(itemDef.Name)
  obj:getChild("Group"):getChild("icon"):setVisible(true)
  self:SetIcon(obj:getChild("Group"):getChild("icon"), matInfo.id)
  local realGroup = RealSelect * matInfo.count
  local have = self:GetCount(matInfo, craftDefInfo)
  if realGroup <= have then
    obj:getChild("Count"):setText(self:GetGText(have) .. "/" .. realGroup)
  else
    obj:getChild("Count"):setText(self:GetRText(have) .. "/" .. realGroup)
  end
end

function ToolBoxFrameCtrl:GetCount(matInfo, craftDefInfo)
  local itemDef = ItemDefCsv:get(matInfo.id)
  local isGroup = false
  local def = craftDefInfo
  if def and def.IsGroup and itemDef and itemDef.ItemGroup ~= 0 then
    isGroup = true
  end
  local have = 0
  if isGroup then
    local groupNum = LuaCraftMgr and LuaCraftMgr:getSameGroupItemNum(itemDef.ItemGroup) or CraftHelper:GetSameGroupItemNum(itemDef.ItemGroup)
    for i = 1, groupNum do
      local tempId = LuaCraftMgr and LuaCraftMgr:getSameGroupItemID(itemDef.ItemGroup, i - 1) or CraftHelper:GetSameGroupItemID(itemDef.ItemGroup, i - 1)
      if 0 < ClientBackpack:getItemCountInNormalPack(tempId) then
        have = have + ClientBackpack:getItemCountInNormalPack(tempId)
      end
    end
  else
    have = ClientBackpack:getItemCountInNormalPack(matInfo.id)
  end
  return have
end

function ToolBoxFrameCtrl:ResetPall()
  for i = 1, #self.view.widgets.Pall do
    local obj = self.view.widgets.Pall[i]
    obj:getChild("Name"):setText("")
    obj:getChild("Count"):setText("")
    obj:getChild("Group"):getChild("icon"):setVisible(false)
    obj:getChild("Group"):getController("light"):setSelectedIndex(1)
    obj:getChild("Group"):getController("unKonw"):setSelectedIndex(0)
    obj:setCustomData(0)
  end
end

function ToolBoxFrameCtrl:LockPall(count)
  self:ResetPall()
  for i = 1, count do
    local obj = self.view.widgets.Pall[i]
    obj:getChild("Name"):setText("????")
    obj:getChild("Count"):setText("")
    obj:getChild("Group"):getChild("icon"):setVisible(false)
    obj:getChild("Group"):getController("light"):setSelectedIndex(1)
    obj:getChild("Group"):getController("unKonw"):setSelectedIndex(1)
    obj:getChild("Group"):getChild("n13"):setPosition(13, 4)
  end
  self.view.widgets.ItemName:setText("????")
end

local function EventFunc(obj, context, self, i, j, type, subType)
  if obj == nil then
    return
  end
  local muied = GetInst("MiniUIEventDispatcher")
  if CurIndexH == i and CurIndexW == j then
    self.view.widgets.MainList:removeChildAt(i)
    CurIndexH = nil
    CurIndexW = nil
    curChildSingle = nil
  else
    if CurIndexH == i then
      self.view.widgets.MainList:removeChildAt(i)
      curChildSingle = nil
    elseif CurIndexH ~= nil then
      self.view.widgets.MainList:removeChildAt(CurIndexH)
      curChildSingle = nil
    end
    local ChildClip = {}
    local CraftinChildData
    if subType == 21558 then
      local CraftingCount = ModMgr:getCraftCount()
      for i = 0, CraftingCount - 1 do
        local Craftdef = ModMgr:tryGetCraftingDefByIndex(i)
        if Craftdef and 0 < Craftdef.CopyID and (Craftdef.Type[0] == type or Craftdef.Type[0] == 5 and type == 4) then
          table.insert(ChildClip, Craftdef.ID)
        end
      end
    else
      CraftinChildData = CraftHelper:GetCraftingChildBySubType(type, subType)
      ChildClip = ClipCraftData(CraftinChildData)
    end
    if ChildClip == nil then
      return
    end
    ChildClip = self:CheckCanAdd(ChildClip, true)
    if curFatherSingle then
      curFatherSingle:getController("select"):setSelectedIndex(0)
    end
    obj:getController("select"):setSelectedIndex(1)
    curFatherSingle = obj
    local child
    if #ChildClip <= 0 then
      return
    elseif #ChildClip <= 6 then
      child = self:GetObjFromUrl(PoolURL.ChildUrl1)
    elseif #ChildClip <= 12 then
      child = self:GetObjFromUrl(PoolURL.ChildUrl2)
    elseif #ChildClip <= 18 then
      child = self:GetObjFromUrl(PoolURL.ChildUrl3)
    else
      child = self:GetObjFromUrl(PoolURL.ChildUrl4)
    end
    self:ClearList(child:getChild("List"))
    local first
    local jump = 0
    for k = 1, #ChildClip do
      local childSingle = self:GetObjFromUrl(PoolURL.ChildSingle)
      local craftID = ChildClip[k]
      local craftDef = DefMgr:getCraftingDef(craftID)
      local resultID = craftDef.ResultID
      local itemdef = ItemDefCsv:get(resultID)
      local canadd = true
      if canadd then
        child:getChild("List"):addChildAt(childSingle, k - 1 - jump)
        self:SetIcon(childSingle:getChild("icon"), resultID)
        self:SetLock(childSingle, resultID)
        childSingle:setCustomData(k)
        self:SetChildType(childSingle, craftID)
        muied:addEventListener(childSingle, UIEventType_Click, function(obj, context)
          EventFuncChild(obj, context, self, resultID, craftID)
        end)
        if k == 1 and curChildCallBack == nil then
          curChildCallBack = {}
          curChildCallBack.func = EventFuncChild
          curChildCallBack.single = childSingle
          curChildCallBack.result = resultID
          curChildCallBack.craft = craftID
        end
        if first == nil then
          first = k
          EventFuncChild(childSingle, nil, self, resultID, craftID)
        end
      else
        jump = jump + 1
      end
    end
    self.view.widgets.MainList:addChildAt(child, i)
    CurIndexH = i
    CurIndexW = j
    searchHistory.CurIndexH = CurIndexH
    searchHistory.CurIndexW = CurIndexW
    searchHistory.F4 = i
    searchHistory.F5 = j
    searchHistory.F6 = type
    searchHistory.F7 = subType
    searchHistory.Findex = obj:getChild("n0"):getCustomData()
  end
end

function ToolBoxFrameCtrl:SetInit()
  curTag = nil
  curTagIndex = nil
  RenderAll = false
  searchHistory = {}
  self.view.widgets.ItemBox:getController("light"):setSelectedIndex(1)
  self.view.widgets.LU:getController("editLeftCtrl"):setSelectedIndex(1)
  self.view.widgets.AllTagBtn:getController("classify"):setSelectedIndex(0)
  self.view.widgets.ListAll:setVisible(false)
  self.view.widgets.BackBtn:setVisible(false)
  self.view.widgets.LD:getController("editLeftCtrl"):setSelectedIndex(0)
  self:ShowMake(true)
  self:ShowRepair(false)
  self:ResetPall()
  self:ClickTag(self.view.widgets.T1zd, 0, TagList[1].Index)
end

function ToolBoxFrameCtrl:RenderTag(index, tagindex)
  local muied = GetInst("MiniUIEventDispatcher")
  self:ClearList(self.view.widgets.MainList)
  LuaCraftMgr:resetSavaData()
  ClientBackpack:updateProductContainer(index)
  local FatherClip = {}
  local CraftinFatherData = CraftHelper:GetCraftingFatherByType(tagindex)
  FatherClip = ClipCraftData(CraftinFatherData)
  if FatherClip == nil then
    return
  end
  local CraftingCount = ModMgr:getCraftCount()
  local HaveCurIndexCustomCraft = false
  for i = 0, CraftingCount - 1 do
    local Craftdef = ModMgr:tryGetCraftingDefByIndex(i)
    if Craftdef and 0 < Craftdef.CopyID and (Craftdef.Type[0] == tagindex or Craftdef.Type[0] == 5 and tagindex == 4) then
      HaveCurIndexCustomCraft = true
      break
    end
  end
  if HaveCurIndexCustomCraft then
    table.insert(FatherClip, 1, 21558)
  end
  local H = #FatherClip / 6
  H = math.floor(H)
  local W = #FatherClip % 6
  for i = 1, H do
    local father = self:GetObjFromUrl(PoolURL.FatherUrl)
    self:ClearList(father:getChild("List"))
    self.view.widgets.MainList:addChildAt(father, i - 1)
    for j = 1, 6 do
      local fathersingle = self:GetObjFromUrl(PoolURL.FatherSingle)
      local index = (i - 1) * 6 + j
      local ID = FatherClip[index]
      local craftDef = DefMgr:getCraftingDef(ID)
      muied:addEventListener(fathersingle, UIEventType_Click, function(obj, context)
        EventFunc(obj, context, self, i, j, tagindex, ID)
      end)
      if i == 1 and j == 1 and curCallBack == nil then
        curCallBack = {}
        curCallBack.func = EventFunc
        curCallBack.single = fathersingle
        curCallBack.i = i
        curCallBack.j = j
        curCallBack.tagindex = tagindex
        curCallBack.id = ID
      end
      local Itemdef = ItemDefCsv:get(craftDef.ResultID)
      fathersingle:getChild("Name"):setText(Itemdef.Name)
      father:getChild("List"):addChildAt(fathersingle, j - 1)
      self:SetIcon(fathersingle:getChild("Icon"), craftDef.ResultID)
      fathersingle:setCustomData(craftDef.ResultID)
      fathersingle:getChild("n0"):setCustomData(i)
    end
  end
  if W ~= 0 then
    local father = self.view.widgets.MainList:addItemFromPool(PoolURL.FatherUrl)
    self:ClearList(father:getChild("List"))
    for i = 1, W do
      local fathersingle = self:GetObjFromUrl(PoolURL.FatherSingle)
      local index = H * 6 + i
      local ID = FatherClip[index]
      local craftDef = DefMgr:getCraftingDef(ID)
      muied:addEventListener(fathersingle, UIEventType_Click, function(obj, context)
        EventFunc(obj, context, self, H + 1, i, tagindex, ID)
      end)
      if i == 1 and curCallBack == nil then
        curCallBack = {}
        curCallBack.func = EventFunc
        curCallBack.single = fathersingle
        curCallBack.i = H + 1
        curCallBack.j = i
        curCallBack.tagindex = tagindex
        curCallBack.id = ID
      end
      local Itemdef = ItemDefCsv:get(craftDef.ResultID)
      fathersingle:getChild("Name"):setText(Itemdef.Name)
      father:getChild("List"):addChildAt(fathersingle, i - 1)
      self:SetIcon(fathersingle:getChild("Icon"), craftDef.ResultID)
      fathersingle:setCustomData(craftDef.ResultID)
    end
  end
end

function ToolBoxFrameCtrl:RenderAllTag(index, tagindex)
  local muied = GetInst("MiniUIEventDispatcher")
  self:ClearList(self.view.widgets.MainList)
  LuaCraftMgr:resetSavaData()
  ClientBackpack:updateProductContainer(index)
  local ChildClip = {}
  ChildDta = CraftHelper:GetCraftingChildByType(tagindex)
  local tChildClip = ClipCraftData(ChildDta)
  if tChildClip then
    for si = 1, #tChildClip do
      table.insert(ChildClip, tChildClip[si])
    end
  else
    return
  end
  local child
  ChildClip = self:CheckCanAdd(ChildClip, true)
  if #ChildClip <= 30 then
    child = self:GetObjFromUrl(PoolURL.ChildUrlBig2)
  else
    child = self:GetObjFromUrl(PoolURL.ChildUrlBig2)
  end
  if child == nil then
    return
  end
  
  local function sortT(a, b)
    local canMake1 = self:GetCanMake(a)
    local canMake2 = self:GetCanMake(b)
    if canMake1 == canMake2 then
      return a < b
    else
      return canMake1
    end
  end
  
  local useNewSort = false
  if useNewSort then
    table.sort(ChildClip, sortT)
  end
  local customCid = self:GetCustomCraftingCID(tagindex)
  for _, value in ipairs(ChildClip) do
    table.insert(customCid, value)
  end
  ChildClip = customCid
  self.m_curList = child:getChild("List")
  self.m_curData = ChildClip
  self.view.widgets.MainList:addChildAt(child, 0)
  self:UpdateMainList(#self.m_curData)
end

function ClipCraftData(data)
  if data == "" then
    return nil
  end
  local resultTable = {}
  for clipdata in data:gmatch("([^S]+)") do
    table.insert(resultTable, tonumber(clipdata))
  end
  return resultTable
end

function ToolBoxFrameCtrl:SetLock(obj, id)
  local isUnlock, _, strID = isItemUnlockByItemId(id, true)
  if not isUnlock then
    obj:getController("isLock"):setSelectedIndex(1)
    return
  end
  obj:getController("isLock"):setSelectedIndex(0)
end

function ToolBoxFrameCtrl:ClearList(obj)
  local count = obj:getNumItems()
  for i = 1, count do
    obj:removeChildAt(0)
  end
end

function ToolBoxFrameCtrl:RenderFather(data)
end

function ToolBoxFrameCtrl:RenderChild(data)
end

function ToolBoxFrameCtrl:SetIcon(Icon, Id)
  local itemDef = ItemDefCsv:get(Id)
  if Id ~= 0 and itemDef ~= nil then
    if Icon then
      Icon:setVisible(true)
    end
    local tex = MiniuiGetModelIconParams(Id)
    if tex then
      Icon:setTexture(tex)
    else
      tex = MiniuiGetItemIconTexture(Id)
      if tex then
        Icon:setTexture(tex)
      end
    end
  else
    if Icon then
      Icon:setVisible(false)
    end
    return
  end
end

function ToolBoxFrameCtrl:SetDurBar(bar, index)
  local maxdurVal = ClientBackpack:getGridMaxDuration(index)
  if 0 < maxdurVal then
    local durVal = ClientBackpack:getGridDuration(index)
    if durVal < 0 then
      durVal = 0
    end
    local durBar = bar:getChild("bar")
    local itemVal = durVal / maxdurVal
    if 0.8 < itemVal then
      durBar:setColor({
        r = 0,
        g = 144,
        b = 0
      })
    elseif 0.6 < itemVal then
      durBar:setColor({
        r = 1,
        g = 72,
        b = 1
      })
    elseif 0.4 < itemVal then
      durBar:setColor({
        r = 128,
        g = 72,
        b = 0
      })
    elseif 0.2 < itemVal then
      durBar:setColor({
        r = 255,
        g = 144,
        b = 0
      })
    else
      durBar:setColor({
        r = 255,
        g = 0,
        b = 0
      })
    end
    bar:setVisible(true)
    bar:setMax(maxdurVal)
    bar:setMin(0)
    bar:setValue(durVal)
  else
    bar:setVisible(false)
  end
end

function ToolBoxFrameCtrl:SetTagEvent()
  local muied = GetInst("MiniUIEventDispatcher")
  muied:addEventListener(self.view.widgets.T1zd, UIEventType_Click, function(obj, context)
    self:ClickTag(obj, 0, TagList[1].Index)
  end)
  muied:addEventListener(self.view.widgets.T2zz, UIEventType_Click, function(obj, context)
    self:ClickTag(obj, 1, TagList[2].Index)
  end)
  muied:addEventListener(self.view.widgets.T3yz, UIEventType_Click, function(obj, context)
    self:ClickTag(obj, 2, TagList[3].Index)
  end)
  muied:addEventListener(self.view.widgets.T4jx, UIEventType_Click, function(obj, context)
    self:ClickTag(obj, 3, TagList[4].Index)
  end)
  muied:addEventListener(self.view.widgets.T5jz, UIEventType_Click, function(obj, context)
    self:ClickTag(obj, 4, TagList[5].Index)
  end)
  muied:addEventListener(self.view.widgets.T6qt, UIEventType_Click, function(obj, context)
    self:ClickTag(obj, 6, TagList[6].Index)
  end)
end

function ToolBoxFrameCtrl:GetObjFromUrl(url)
  return self.view.widgets.MainList:getFromPool(url)
end

function ToolBoxFrameCtrl:ClickUD(obj, index)
  RPCallBack = nil
  self.view.widgets.LU:getController("editLeftCtrl"):setSelectedIndex(0)
  self.view.widgets.LD:getController("editLeftCtrl"):setSelectedIndex(0)
  if index == 1 then
    self.view.widgets.LU:getController("editLeftCtrl"):setSelectedIndex(1)
    self:ShowMake(true)
    self:ShowRepair(false)
    self:SetInit()
  else
    self.view.widgets.LD:getController("editLeftCtrl"):setSelectedIndex(1)
    self:ShowMake(false)
    self:ShowRepair(true)
    self:SetRepairInit()
  end
end

function ToolBoxFrameCtrl:SetUDEvent()
  local muied = GetInst("MiniUIEventDispatcher")
  muied:addEventListener(self.view.widgets.LU, UIEventType_Click, function(obj, context)
    self:ClickUD(obj, 1)
  end)
  muied:addEventListener(self.view.widgets.LD, UIEventType_Click, function(obj, context)
    self:ClickUD(obj, 2)
  end)
end

function ToolBoxFrameCtrl:RenderRU(id)
  local itemDef = ItemDefCsv:get(id)
  if itemDef then
    self.allBtnName = {}
    self:SetIcon(self.view.widgets.ItemIcon, id)
    self:SetIcon(self.view.widgets.CountSelect.Icon, id)
    self.view.widgets.ItemName:setText(itemDef.Name)
    self.view.widgets.ItemDesc:getChild("title"):setText(GenerateUBBStr(self:ReplaceItemIdToItemNameAndIcon(itemDef.Desc .. "\n" .. itemDef.GetWay)))
    local showText = self.view.widgets.ItemDesc:getChild("title"):getText()
    local tmp_str = [[

<font color='#FF8920' size='16'>]] .. GetS(80323) .. ":" .. "</font><br/>"
    local num, attrString = self:GetAttr(id)
    if attrString ~= "" then
      showText = showText .. tmp_str .. attrString .. "<input type='button'  width='10' height='10' /><br/>"
    end
    self.view.widgets.ItemDesc:getChild("title"):setText(showText)
    self:setAllIconBtn(self.view.widgets.ItemDesc:getChild("title"))
  end
end

function ToolBoxFrameCtrl:SetSelectEvent()
  local muied = GetInst("MiniUIEventDispatcher")
  muied:addEventListener(self.view.widgets.CountSelect.Less, UIEventType_Click, function(obj, context)
    self:SelectEvent(obj, -1)
  end)
  muied:addEventListener(self.view.widgets.CountSelect.More, UIEventType_Click, function(obj, context)
    self:SelectEvent(obj, 1)
  end)
  muied:addEventListener(self.view.widgets.CountSelect.Max, UIEventType_Click, function(obj, context)
    self:MaxEvent(obj)
  end)
  muied:addEventListener(self.view.widgets.CountSelect.Btn, UIEventType_Click, function(obj, context)
    self:onMakeBtnClick(obj, context)
  end)
  muied:addEventListener(self.view.widgets.CountSelect.Text, UIEventType_LostFocus, function(obj, context)
    RealSelect = tonumber(self.view.widgets.CountSelect.Text:getText())
    if 1000 <= RealSelect then
      RealSelect = 999
    end
    self:SelectEvent(nil, 0)
  end)
end

function ToolBoxFrameCtrl:SelectEvent(obj, val)
  if curKonwn == 1 then
    return
  end
  local maxCount = self:GetMaxCount(CurCraftID) or 1
  RealSelect = RealSelect + val
  if maxCount <= RealSelect then
    RealSelect = maxCount
  end
  if RealSelect <= 0 then
    RealSelect = 1
  end
  self:SetCraft(nil, 0, CurCraftID, 0)
end

function ToolBoxFrameCtrl:MaxEvent(obj)
  if curKonwn == 1 then
    return
  end
  if CurCraftID == nil then
    return
  end
  RealSelect = self:GetMaxCount(CurCraftID) or 1
  if RealSelect <= 0 then
    RealSelect = 1
  end
  self:SetCraft(nil, 0, CurCraftID, 0)
end

function ToolBoxFrameCtrl:ReplaceItemIdToItemNameAndIcon(InputStr)
  if InputStr ~= nil and InputStr ~= "" then
    local desc = InputStr
    local _, count = desc:gsub("%@item%_", "")
    local resultDesc = desc
    if 0 < count then
      for i = 1, count do
        local _, resultCount = resultDesc:gsub("%@item%_", "")
        if 0 < resultCount then
          local itemIdString = resultDesc:match("%@item%_.-%#")
          if itemIdString ~= nil and itemIdString ~= "" and string.len(itemIdString) > 7 then
            local itemId = itemIdString:sub(7, string.len(itemIdString) - 1)
            local itemDef = ItemDefCsv:get(itemId)
            local num = i
            local repleaseName = itemDef and itemDef.Name or ""
            local str_tmp = string.format("<input type='button'  name='%s' width='30' height='30' />", "DescBtn_" .. itemId .. "_" .. num)
            table.insert(self.allBtnName, "DescBtn_" .. itemId .. "_" .. num)
            repleaseName = " " .. str_tmp .. "%#c0aba1d" .. "  " .. repleaseName .. "%#n"
            local repleaseDesc = string.gsub(resultDesc, itemIdString, repleaseName, 1)
            resultDesc = repleaseDesc
          end
        end
      end
    end
    return resultDesc
  end
  return ""
end

function ToolBoxFrameCtrl:setAllIconBtn(obj)
  if obj == nil then
    return
  end
  if #self.allBtnName >= 1 then
    for i = 1, #self.allBtnName do
      local btnName = self.allBtnName[i]
      local pos_beg = 1
      local pos_end = string.find(btnName, "_")
      local itemid = 0
      local num = 0
      if pos_end ~= nil then
        pos_beg = pos_end + 1
        pos_end = string.find(btnName, "_", pos_beg)
        itemid = tonumber(string.sub(btnName, pos_beg, pos_end - 1), 10)
        pos_beg = pos_end + 1
        num = tonumber(string.sub(btnName, pos_beg), 10)
      end
      local btnObj = obj:getHtmlUIObject(btnName)
      local tmpBottom = UIPackage:createObject("adventure", "newItemTipsFrame_itemBtn")
      btnObj:addChild(tmpBottom)
      btnObj:retain()
      local btn_info = btnObj:getChild("")
      GetInst("MiniUIEventDispatcher"):addEventListener(btn_info, UIEventType_Click, function(obj, context)
        ToolBoxFrameCtrl.BTNRecipeId = GetInst("MiniUIScheduler"):regGloabel(function()
          local text_id_obj = obj:getChild("text_id")
          local itemid = tonumber(text_id_obj:getText())
          local param = {
            id = itemid,
            index = 0,
            isOutSideCall = false,
            mousePx = 0,
            mousePy = 0
          }
          if not GetClientInfo():isPC() then
            param.isOutSideCall = true
          end
          SetNewTips(param)
        end, 0, 0)
      end)
      GetInst("MiniUIEventDispatcher"):addEventListener(btn_info, UIEventType_RollOut, function(obj, context)
        if not ToolBoxFrameCtrl.isAltKeyDown then
          HideMTipsInfo()
        end
        if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
          GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
        end
        if ToolBoxFrameCtrl.BTNRecipeId then
          GetInst("MiniUIScheduler"):unreg(ToolBoxFrameCtrl.BTNRecipeId)
          ToolBoxFrameCtrl.BTNRecipeId = nil
        end
      end)
      local icon = btn_info:getChild("icon")
      local text_id = btn_info:getChild("text_id")
      text_id:setText(itemid)
      if icon ~= nil then
        local tex = MiniuiGetModelIconParams(itemid)
        if tex then
          icon:setTexture(tex)
        else
          tex = MiniuiGetItemIconTexture(itemid)
          if tex then
            icon:setTexture(tex)
          end
        end
        icon:setVisible(true)
      end
    end
  end
end

function ToolBoxFrameCtrl:CheckEnoughItem(craftID)
  craftID = craftID or CurCraftID
  local craftDef = DefMgr:getCraftingDef(craftID)
  local count, matInfo = self:GetMaterialNum(craftDef)
  if not craftDef or count == 0 then
    return
  end
  local minusList = {}
  for i = 1, count do
    local mid = matInfo[i].id
    local mcount = matInfo[i].count
    if not minusList[mid] then
      minusList[mid] = 0
    end
    local minus = minusList[mid]
    local have = self:GetCount(matInfo[i], craftDef) - minus
    if have < RealSelect * mcount then
      local itemdef = ItemDefCsv:get(mid)
      return false, itemdef.Name
    end
    minusList[mid] = minusList[mid] + RealSelect * mcount
  end
  return true
end

function ToolBoxFrameCtrl:onMakeBtnClick(obj, context)
  if not CurCraftID then
    return
  end
  if curKonwn == 1 then
    return
  end
  local craftingId = CurCraftID
  local crafDef = DefMgr:getCraftingDef(craftingId, false, false)
  if not crafDef then
    return
  end
  local itemId = crafDef.ResultID
  local isUnlock, _, strID = isItemUnlockByItemId(itemId, true)
  if not isUnlock then
    ShowGameTips(GetS(strID), 1)
    return
  end
  local canMake, lackItem = self:CheckEnoughItem(craftingId)
  if not canMake then
    local text = GetS(61, lackItem)
    ShowGameTips(text, 2)
    GetMusicManager():PlaySound2D("sounds/ui/info/crafting_error.ogg", 1)
    return
  end
  CurMainPlayer:craftItem(craftingId, RealSelect)
  local item = ItemDefCsv:get(itemId)
  local itemName = item.Name
  local itemNum = crafDef.ResultCount * RealSelect
  local text = GetS(62, itemName, itemNum)
  ShowGameTips(text, 1)
  GetMusicManager():PlaySound2D("sounds/ui/info/crafting_success.ogg", 1)
  if RealSelect <= 0 then
    RealSelect = 1
  end
  self:SetCraft(nil, 0, CurCraftID, 0)
  if IsKeyPropComposeItem and IsKeyPropComposeItem(itemId) then
    local param = {}
    local ret, standby1, standby2, standby3 = userTaskReportGetWorldParam2(nil, param)
    local tb = {}
    tb.standby1 = standby1
    tb.standby2 = standby2
    tb.standby3 = standby3
    tb.game_session_id = get_game_session_id()
    tb.cid = param.tureWorldId
    tb.ctype = param.ctype
    tb.extra_id_type = "prop"
    tb.extra_id = tostring(itemId)
    standReportEvent("1003", "SURVIVAL_MODE_INFO", "KeyPropCompose", "success", tb)
  end
  self:SetChildType(curChildSingle, CurCraftID)
  self:SelectEvent(nil, 0)
  
  local function doubleFreshCheck()
    self:SetChildType(curChildSingle, CurCraftID)
    self:SelectEvent(nil, 0)
  end
  
  self.m_timer = GetInst("MiniUIScheduler"):regPrivate(self.root, doubleFreshCheck, 0.1, 1, nil, false)
end

function ToolBoxFrameCtrl:GetMaxCount(craftID)
  local craftDef = DefMgr:getCraftingDef(craftID)
  local count, matInfo = self:GetMaterialNum(craftDef)
  if not craftDef or count == 0 or not matInfo then
    return
  end
  local resCount = {}
  local min = 999
  local minusList = {}
  for i = 1, count do
    local mid = matInfo[i].id
    local mcount = matInfo[i].count
    if not minusList[mid] then
      minusList[mid] = 0
    end
    local minus = minusList[mid]
    local have = self:GetCount(matInfo[i], craftDef) - minus
    resCount[i] = math.floor(have / mcount)
    if min > resCount[i] then
      min = resCount[i]
    end
    minusList[mid] = minusList[mid] + RealSelect * mcount
  end
  return min
end

function ToolBoxFrameCtrl:SetChildType(obj, craftID)
  local craftDef = DefMgr:getCraftingDef(craftID)
  local ResultCount = craftDef.ResultCount
  local Info = {}
  Info.unKnown = false
  Info.have = false
  local midList = {}
  for i = 0, self:GetMaterialNum(craftDef) - 1 do
    local mid = craftDef.MaterialID[i]
    table.insert(midList, mid)
    if CheckItemHistory(mid) or self.model:GetIncomingParam().id == 797 then
      Info.unKnown = true
      break
    end
  end
  if craftDef.IsGroup and not Info.unKnown then
    for i = 1, #midList do
      local itemDef = ItemDefCsv:get(midList[i])
      local haved = false
      if itemDef then
        local groupNum = LuaCraftMgr and LuaCraftMgr:getSameGroupItemNum(itemDef.ItemGroup) or CraftHelper:GetSameGroupItemNum(itemDef.ItemGroup)
        for i = 1, groupNum do
          local tempId = LuaCraftMgr and LuaCraftMgr:getSameGroupItemID(itemDef.ItemGroup, i - 1) or CraftHelper:GetSameGroupItemID(itemDef.ItemGroup, i - 1)
          if CheckItemHistory(tempId) then
            Info.unKnown = true
            haved = true
            break
          end
        end
      end
      if haved then
        break
      end
    end
  end
  if not Info.unKnown then
    obj:getController("light"):setSelectedIndex(1)
    obj:getController("unKonw"):setSelectedIndex(1)
    obj:getChild("icon"):setGrayed(true)
    return true
  end
  if 1 <= self:GetMaxCount(craftID) then
    Info.have = true
  end
  if Info.have then
    obj:getController("light"):setSelectedIndex(1)
    obj:getController("unKonw"):setSelectedIndex(0)
    return true
  end
  obj:getController("light"):setSelectedIndex(0)
  obj:getController("unKonw"):setSelectedIndex(0)
  return true
end

function ToolBoxFrameCtrl:GetItemInfo(craftID)
  local Info = {}
  Info.unKnown = false
  Info.have = false
  if craftID == nil then
    return Info
  end
  local craftDef = DefMgr:getCraftingDef(craftID)
  if craftDef == nil then
    return Info
  end
  local count, matInfo = self:GetMaterialNum(craftDef)
  for i = 1, count do
    local mid = matInfo[i].id
    if CheckItemHistory(mid) or self.model:GetIncomingParam().id == 797 then
      Info.unKnown = true
      break
    end
  end
  if craftDef.IsGroup and not Info.unKnown then
    for i = 1, count do
      local mid = matInfo[i].id
      local itemDef = ItemDefCsv:get(mid)
      local haved = false
      if itemDef then
        local groupNum = LuaCraftMgr and LuaCraftMgr:getSameGroupItemNum(itemDef.ItemGroup) or CraftHelper:GetSameGroupItemNum(itemDef.ItemGroup)
        for i = 1, groupNum do
          local tempId = LuaCraftMgr and LuaCraftMgr:getSameGroupItemID(itemDef.ItemGroup, i - 1) or CraftHelper:GetSameGroupItemID(itemDef.ItemGroup, i - 1)
          if CheckItemHistory(tempId) then
            Info.unKnown = true
            haved = true
            Info.have = true
            break
          end
        end
      end
      if haved then
        break
      end
    end
  end
  return Info
end

function ToolBoxFrameCtrl:GetCanMake(craftID)
  local Info = self:GetItemInfo(craftID)
  if Info.unKnown then
    return true
  end
  if self:GetMaxCount(craftID) >= 1 then
    return true
  end
  return false
end

function ToolBoxFrameCtrl:SetCraftType(obj, type)
end

function ToolBoxFrameCtrl:getWillRepairItemsData()
  local t_waitRepairItem = {}
  
  local function funcCanAdd(list, grid_index)
    table.insert(list, grid_index)
  end
  
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local durable = ClientBackpack:getGridDuration(grid_index)
    local toolDef = ToolDefCsv:get(itemId)
    if toolDef ~= nil and itemId ~= 1000 and durable < ClientBackpack:getGridMaxDuration(grid_index) and itemId ~= 12580 and toolDef.RepairId[0] ~= 0 then
      funcCanAdd(t_waitRepairItem, grid_index)
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local durable = ClientBackpack:getGridDuration(grid_index)
    local toolDef = ToolDefCsv:get(itemId)
    if toolDef ~= nil and durable < ClientBackpack:getGridMaxDuration(grid_index) and itemId ~= 12580 and toolDef.RepairId[0] ~= 0 then
      funcCanAdd(t_waitRepairItem, grid_index)
    end
  end
  return t_waitRepairItem
end

local function EventFunRepairChildClick(obj, index, allCount, click)
  RPCallBack = {}
  RPCallBack.obj = obj
  RPCallBack.index = index
  RPCallBack.allCount = allCount
  local Id = ClientBackpack:getGridItem(index)
  local itemDef = ItemDefCsv:get(Id)
  ToolBoxFrameCtrl.view.widgets.RP.Name:setText(itemDef.Name)
  for i = 0, allCount - 1 do
    ToolBoxFrameCtrl.view.widgets.RP.ListAll:getChild("List"):getChildAt(i):getController("isSelect"):setSelectedIndex(0)
  end
  obj:getController("isSelect"):setSelectedIndex(1)
  local muied = GetInst("MiniUIEventDispatcher")
  local toolDef = ToolDefCsv:get(Id)
  local RID1 = toolDef.RepairId[0]
  local RAmount1 = toolDef.RepairAmount[0]
  local RID2 = toolDef.RepairId[1]
  local RAmount2 = toolDef.RepairAmount[1]
  local StarAmount = toolDef.RepairExp
  local mattype = ToolBoxFrameCtrl.view.widgets.RP.Group:getChild("RP_mat"):getController("select"):getSelectedIndex() == 1
  local curAmount = ClientBackpack:getGridDuration(index)
  local durbar = obj:getChild("duration_bar")
  ToolBoxFrameCtrl:SetDurBar(durbar, index)
  local maxAmount = ClientBackpack:getGridMaxDuration(index)
  if click ~= nil then
    ToolBoxFrameCtrl.view.widgets.RP.Group:setCustomData(1)
  end
  local fixGroupCount = tonumber(ToolBoxFrameCtrl.view.widgets.RP.Group:getCustomData())
  local maxcount = ToolBoxFrameCtrl:GetRepairMax(RPCallBack.index)
  if fixGroupCount > maxcount then
    fixGroupCount = maxcount
    ToolBoxFrameCtrl.view.widgets.RP.Group:setCustomData(fixGroupCount)
  end
  ToolBoxFrameCtrl.view.widgets.RP.RpBar:setVisible(true)
  ToolBoxFrameCtrl.view.widgets.RP.RpBarU:setMax(maxAmount)
  ToolBoxFrameCtrl.view.widgets.RP.RpBarU:setMin(0)
  ToolBoxFrameCtrl.view.widgets.RP.RpBarU:setValue(curAmount)
  ToolBoxFrameCtrl.view.widgets.RP.RpBar:setMax(maxAmount)
  ToolBoxFrameCtrl.view.widgets.RP.RpBar:setMin(0)
  ToolBoxFrameCtrl.view.widgets.RP.RpBar:setValue(curAmount)
  local needList = {}
  if mattype then
    if RID1 == 0 then
      return
    end
    table.insert(needList, RID1)
    local Gridcount = 2
    if RID2 == 0 then
      Gridcount = 1
    else
      table.insert(needList, RID2)
    end
    ToolBoxFrameCtrl.view.widgets.RP.Group:getChild("RP_list"):setNumItems(Gridcount)
    local isSame = false
    if RID1 == RID2 then
      isSame = true
    end
    local isGroup = toolDef.IsGroup
    for i = 1, Gridcount do
      local mat = ToolBoxFrameCtrl.view.widgets.RP.Group:getChild("RP_list"):getChildAt(i - 1)
      mat:getChild("Count"):setVisible(true)
      mat:getChild("group"):getController("unKonw"):setSelectedIndex(0)
      mat:getChild("group"):getController("light"):setSelectedIndex(1)
      local have = 0
      local needId = needList[i]
      ToolBoxFrameCtrl:SetIcon(mat:getChild("group"):getChild("icon"), needId)
      local itemDef = ItemDefCsv:get(needId)
      mat:setCustomData(needId)
      if isGroup then
        have = ToolBoxFrameCtrl:GetToolCount(itemDef.ItemGroup, isGroup)
      else
        have = ToolBoxFrameCtrl:GetToolCount(needId, isGroup)
      end
      mat:getChild("Count"):setVisible(true)
      if isSame and i == 2 then
        have = have - fixGroupCount
      end
      if have < 0 then
        have = 0
      end
      if fixGroupCount <= have then
        mat:getChild("Count"):setText(ToolBoxFrameCtrl:GetGText(have) .. "/" .. fixGroupCount)
      else
        mat:getChild("Count"):setText(ToolBoxFrameCtrl:GetRText(have) .. "/" .. fixGroupCount)
      end
      muied:addEventListener(mat:getChild("group"), UIEventType_Click, function(obj, context)
        ToolBoxFrameCtrl.TimeRecipeId = GetInst("MiniUIScheduler"):regGloabel(function()
          local itemid = tonumber(mat:getCustomData())
          if itemid and 0 < itemid then
            local param = {
              id = itemid,
              index = 0,
              isOutSideCall = false,
              mousePx = 0,
              mousePy = 0
            }
            if not GetClientInfo():isPC() then
              param.isOutSideCall = true
            end
            SetNewTips(param)
          end
        end, 0, 0)
        muied:addEventListener(mat:getChild("group"), UIEventType_RollOut, function(obj, context)
          if not ToolBoxFrameCtrl.isAltKeyDown then
            HideMTipsInfo()
          end
          if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
            GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
          end
          ToolBoxFrameCtrl:unregMatStar()
        end)
      end)
    end
    ToolBoxFrameCtrl.view.widgets.RP.Group:getChild("tx_add"):setText("+" .. (RAmount1 + RAmount2) * fixGroupCount)
    ToolBoxFrameCtrl.view.widgets.RP.RpBar:setValue(curAmount + (RAmount1 + RAmount2) * fixGroupCount)
  else
    ToolBoxFrameCtrl.view.widgets.RP.Group:getChild("RP_list"):setNumItems(1)
    local mat = ToolBoxFrameCtrl.view.widgets.RP.Group:getChild("RP_list"):getChildAt(0)
    muied:addEventListener(mat:getChild("group"), UIEventType_Click, function(obj, context)
      ToolBoxFrameCtrl.StarRecipeId = GetInst("MiniUIScheduler"):regGloabel(function()
        if 14001 > 0 then
          local param = {
            id = 14001,
            index = 0,
            isOutSideCall = false,
            mousePx = 0,
            mousePy = 0
          }
          if not GetClientInfo():isPC() then
            param.isOutSideCall = true
          end
          SetNewTips(param)
        end
      end, 0, 0)
    end)
    muied:addEventListener(mat:getChild("group"), UIEventType_RollOut, function(obj, context)
      if not ToolBoxFrameCtrl.isAltKeyDown then
        HideMTipsInfo()
      end
      if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
        GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
      end
      ToolBoxFrameCtrl:unregMatStar()
    end)
    local have = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
    mat:getChild("Count"):setVisible(true)
    if StarAmount <= have then
      mat:getChild("Count"):setText(ToolBoxFrameCtrl:GetGText(have) .. "/" .. StarAmount)
    else
      mat:getChild("Count"):setText(ToolBoxFrameCtrl:GetRText(have) .. "/" .. StarAmount)
    end
    ToolBoxFrameCtrl:SetIcon(mat:getChild("group"):getChild("icon"), 14001)
    ToolBoxFrameCtrl.view.widgets.RP.Group:getChild("tx_add"):setText("+" .. maxAmount)
    ToolBoxFrameCtrl.view.widgets.RP.RpBar:setValue(curAmount + maxAmount)
  end
  ToolBoxFrameCtrl:SetIcon(ToolBoxFrameCtrl.view.widgets.RP.Group:getChild("box"):getChild("icon"), Id)
  ToolBoxFrameCtrl.view.widgets.RP.Group:getChild("tx_cur"):setVisible(true)
  ToolBoxFrameCtrl.view.widgets.RP.Group:getChild("tx_add"):setVisible(true)
  ToolBoxFrameCtrl.view.widgets.RP.Group:getChild("tx_all"):setVisible(true)
  ToolBoxFrameCtrl.view.widgets.RP.Group:getChild("tx_cur"):setText(curAmount)
  ToolBoxFrameCtrl.view.widgets.RP.Group:getChild("tx_all"):setText("/" .. maxAmount)
end

function ToolBoxFrameCtrl:unregMatStar()
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
    GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
  end
  if self.TimeRecipeId then
    GetInst("MiniUIScheduler"):unreg(self.TimeRecipeId)
    self.TimeRecipeId = nil
  end
  if self.StarRecipeId then
    GetInst("MiniUIScheduler"):unreg(self.StarRecipeId)
    self.StarRecipeId = nil
  end
end

function ToolBoxFrameCtrl:SetRepairInit()
  local muied = GetInst("MiniUIEventDispatcher")
  local RepairItem = self:getWillRepairItemsData()
  RPCallBack = nil
  self.view.widgets.RP.Group:getChild("RP_mat"):getController("select"):setSelectedIndex(1)
  self.view.widgets.RP.Group:getChild("RP_star"):getController("select"):setSelectedIndex(0)
  self:ClearList(self.view.widgets.RP.ListAll:getChild("List"))
  self.view.widgets.RP.ListAll:getChild("List"):setNumItems(#RepairItem)
  self.view.widgets.RP.Group:setCustomData(1)
  self.view.widgets.RP.Group:getChild("RP_list"):setNumItems(2)
  for i = 1, 2 do
    local mat = self.view.widgets.RP.Group:getChild("RP_list"):getChildAt(i - 1)
    mat:getChild("Count"):setVisible(false)
    mat:getChild("group"):getController("unKonw"):setSelectedIndex(0)
    mat:getChild("group"):getController("light"):setSelectedIndex(1)
    mat:getChild("group"):getChild("icon"):setVisible(false)
  end
  self.view.widgets.RP.Group:getChild("box"):getController("unKonw"):setSelectedIndex(0)
  self.view.widgets.RP.Group:getChild("box"):getController("light"):setSelectedIndex(1)
  self.view.widgets.RP.RpBar:setVisible(false)
  self.view.widgets.RP.Group:getChild("tx_cur"):setVisible(false)
  self.view.widgets.RP.Group:getChild("tx_add"):setVisible(false)
  self.view.widgets.RP.Group:getChild("tx_all"):setVisible(false)
  self.view.widgets.RP.Group:getChild("box"):getChild("icon"):setVisible(false)
  self.view.widgets.RP.LessBtn:setVisible(true)
  self.view.widgets.RP.AddBtn:setVisible(true)
  self.view.widgets.RP.Group:getChild("RP_list"):setNumItems(1)
  for i = 1, #RepairItem do
    local child = self.view.widgets.RP.ListAll:getChild("List"):getChildAt(i - 1)
    child:getController("unKonw"):setSelectedIndex(0)
    child:getController("light"):setSelectedIndex(1)
    local icon = child:getChild("icon")
    self:SetIcon(icon, ClientBackpack:getGridItem(RepairItem[i]))
    local durbar = child:getChild("duration_bar")
    self:SetDurBar(durbar, RepairItem[i])
    muied:addEventListener(child, UIEventType_Click, function(obj, context)
      EventFunRepairChildClick(obj, RepairItem[i], #RepairItem, true)
    end)
  end
end

function ToolBoxFrameCtrl:GetToolCount(ID, Group)
  local itemDef = ItemDefCsv:get(ID)
  local isGroup = Group
  local have = ClientBackpack:getItemCountInNormalPack(ID)
  local count = have
  if isGroup then
    local start = 1
    if itemDef then
      local groupNum = LuaCraftMgr and LuaCraftMgr:getSameGroupItemNum(itemDef.ItemGroup) or CraftHelper:GetSameGroupItemNum(itemDef.ItemGroup)
      local replaceItemID
      for i = start + 1, groupNum do
        local tempId = LuaCraftMgr and LuaCraftMgr:getSameGroupItemID(itemDef.ItemGroup, i - 1) or CraftHelper:GetSameGroupItemID(itemDef.ItemGroup, i - 1)
        count = ClientBackpack:getItemCountInNormalPack(tempId) + count
        if 0 < count then
          start = i
          replaceItemID = tempId
        end
      end
      if not replaceItemID then
        for i = 1, start do
          local tempId = LuaCraftMgr and LuaCraftMgr:getSameGroupItemID(itemDef.ItemGroup, i - 1) or CraftHelper:GetSameGroupItemID(itemDef.ItemGroup, i - 1)
          count = ClientBackpack:getItemCountInNormalPack(tempId) + count
          if 0 < count then
            start = i
            replaceItemID = tempId
          end
        end
      end
    end
  end
  have = count
  return have
end

function ToolBoxFrameCtrl:GetRepairMax(index)
  local Id = ClientBackpack:getGridItem(index)
  local itemDef = ItemDefCsv:get(Id)
  local toolDef = ToolDefCsv:get(Id)
  local RID1 = toolDef.RepairId[0]
  local RAmount1 = toolDef.RepairAmount[0]
  local RID2 = toolDef.RepairId[1]
  local RAmount2 = toolDef.RepairAmount[1]
  local curAmount = ClientBackpack:getGridDuration(index)
  local maxAmount = ClientBackpack:getGridMaxDuration(index)
  local tempAmount = RAmount1 + RAmount2
  return math.ceil((maxAmount - curAmount) / tempAmount)
end

function ToolBoxFrameCtrl:RPCount(obj, context, val)
  self:unregMatStar()
  local count = tonumber(self.view.widgets.RP.Group:getCustomData())
  count = count + val
  if count <= 0 then
    count = 1
  end
  self.view.widgets.RP.Group:setCustomData(count)
  if RPCallBack then
    local maxcount = self:GetRepairMax(RPCallBack.index)
    if count > maxcount then
      count = maxcount
      self.view.widgets.RP.Group:setCustomData(count)
    end
    EventFunRepairChildClick(RPCallBack.obj, RPCallBack.index, RPCallBack.allCount)
  end
end

function ToolBoxFrameCtrl:SetRpEvent()
  local muied = GetInst("MiniUIEventDispatcher")
  muied:addEventListener(self.view.widgets.RP.AddBtn, UIEventType_Click, function(obj, context)
    self:RPCount(obj, context, 1)
  end)
  muied:addEventListener(self.view.widgets.RP.LessBtn, UIEventType_Click, function(obj, context)
    self:RPCount(obj, context, -1)
  end)
  muied:addEventListener(self.view.widgets.RP.MakeBtn, UIEventType_Click, function(obj, context)
    self:RpMakeEvent()
  end)
  muied:addEventListener(self.view.widgets.RP.MatBtn, UIEventType_Click, function(obj, context)
    self:MatStar(1)
  end)
  muied:addEventListener(self.view.widgets.RP.StarBtn, UIEventType_Click, function(obj, context)
    self:MatStar(2)
  end)
end

function ToolBoxFrameCtrl:SetPallEvent()
  local muied = GetInst("MiniUIEventDispatcher")
  for i = 1, 6 do
    muied:addEventListener(self.view.widgets.Pall[i], UIEventType_Click, function(obj, context)
      self:ClickPall(obj)
    end)
  end
end

function ToolBoxFrameCtrl:CloseMakeTips()
  self.view.widgets.makeTips:setVisible(false)
end

function ToolBoxFrameCtrl:MakeTipsBtn()
  self:CloseMakeTips()
  local id = self.view.widgets.makeTips:getCustomData()
  if id == nil or id == 0 then
    return
  end
  self:DoSearch(id)
end

function ToolBoxFrameCtrl:ClickPall(obj)
  local id = obj:getCustomData()
  if id == nil or id == 0 then
    return
  end
  self.allBtnName = {}
  local itemdef = ItemDefCsv:get(id)
  local maketipe = self.view.widgets.makeTips
  self.view.widgets.makeTips:setCustomData(id)
  local showtext = self:GetShowText(id)
  showtext = self:ReplaceItemIdToItemNameAndIcon(showtext)
  maketipe:setVisible(true)
  maketipe:getChild("text_ItemName"):setText(itemdef.Name)
  local icon = maketipe:getChild("icon_itemBox")
  self:SetIcon(icon, id)
  local itemType = GetItemEditTypeName(itemdef.OriginEditType) or nil
  maketipe:getChild("bkg_itemType"):getChild("text_itemType"):setText(itemType)
  local canmake = string.find(showtext, GetS(378)) ~= nil
  maketipe:getChild("item_scrollPane"):getChild("text_main"):setText(showtext)
  self:setAllIconBtn(maketipe:getChild("item_scrollPane"):getChild("text_main"))
  self.view.widgets.makeTipsBTN:setVisible(canmake)
end

function ToolBoxFrameCtrl:MatStar(type)
  self:unregMatStar()
  local count = self.view.widgets.RP.Group:getChild("RP_list"):getNumItems()
  for i = 1, count do
    local Box = self.view.widgets.RP.Group:getChild("RP_list"):getChildAt(i - 1)
    GetInst("MiniUIEventDispatcher"):removeEventListener(Box:getChild("group"), UIEventType_Click)
    GetInst("MiniUIEventDispatcher"):removeEventListener(Box:getChild("group"), UIEventType_RollOut)
  end
  if type == 1 then
    self.view.widgets.RP.MatBtn:getController("select"):setSelectedIndex(1)
    self.view.widgets.RP.StarBtn:getController("select"):setSelectedIndex(0)
    self.view.widgets.RP.LessBtn:setVisible(true)
    self.view.widgets.RP.AddBtn:setVisible(true)
    self.view.widgets.RP.Group:getChild("RP_list"):setNumItems(1)
  else
    self.view.widgets.RP.MatBtn:getController("select"):setSelectedIndex(0)
    self.view.widgets.RP.StarBtn:getController("select"):setSelectedIndex(1)
    self.view.widgets.RP.LessBtn:setVisible(false)
    self.view.widgets.RP.AddBtn:setVisible(false)
    self.view.widgets.RP.Group:getChild("RP_list"):setNumItems(1)
  end
  if RPCallBack then
    EventFunRepairChildClick(RPCallBack.obj, RPCallBack.index, RPCallBack.allCount)
  end
end

function ToolBoxFrameCtrl:checHaveEnough(rid1, rid2, need, isGroup)
  if rid1 ~= 0 then
    local itemDef = ItemDefCsv:get(rid1)
    local have = 0
    if isGroup then
      have = ToolBoxFrameCtrl:GetToolCount(itemDef.ItemGroup, isGroup)
    else
      have = ToolBoxFrameCtrl:GetToolCount(rid1, isGroup)
    end
    local needCount = need
    if rid1 == rid2 then
      needCount = need * 2
    end
    if have < needCount then
      local text = GetS(61, itemDef.Name)
      ShowGameTips(text, 2)
      return false
    end
  end
  if rid2 ~= 0 then
    local itemDef = ItemDefCsv:get(rid2)
    local have = 0
    if isGroup then
      have = ToolBoxFrameCtrl:GetToolCount(itemDef.ItemGroup, isGroup)
    else
      have = ToolBoxFrameCtrl:GetToolCount(rid2, isGroup)
    end
    if need > have then
      local text = GetS(61, itemDef.Name)
      ShowGameTips(text, 2)
      return false
    end
  end
  return true
end

function ToolBoxFrameCtrl:RpMakeEvent()
  self:unregMatStar()
  local count = self.view.widgets.RP.Group:getChild("RP_list"):getNumItems()
  local need = tonumber(self.view.widgets.RP.Group:getCustomData())
  if not RPCallBack then
    return
  end
  local Id = ClientBackpack:getGridItem(RPCallBack.index)
  local itemDef = ItemDefCsv:get(Id)
  local mattype = self.view.widgets.RP.Group:getChild("RP_mat"):getController("select"):getSelectedIndex() == 1
  local fixDura = 0
  local toolDef = ToolDefCsv:get(Id)
  local RID1 = toolDef.RepairId[0]
  local RAmount1 = toolDef.RepairAmount[0]
  local RID2 = toolDef.RepairId[1]
  local RAmount2 = toolDef.RepairAmount[1]
  local isGroup = toolDef.IsGroup
  local StarAmount = toolDef.RepairExp
  local curAmount = ClientBackpack:getGridDuration(RPCallBack.index)
  local maxAmount = ClientBackpack:getGridMaxDuration(RPCallBack.index)
  if mattype then
    if not self:checHaveEnough(RID1, RID2, need, isGroup) then
      return
    end
    fixDura = (RAmount1 + RAmount2) * need
    CurMainPlayer:NewRepair(RPCallBack.index, fixDura, RID1, RID2, need, -1)
  else
    local have = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
    local needStar = StarAmount
    if have < needStar then
      local itemDef = ItemDefCsv:get(14001)
      local text = GetS(61, itemDef.Name)
      ShowGameTips(text, 2)
      return
    end
    fixDura = maxAmount
    CurMainPlayer:NewRepair(RPCallBack.index, fixDura, 0, 0, 0, needStar)
  end
  if RPCallBack then
    EventFunRepairChildClick(RPCallBack.obj, RPCallBack.index, RPCallBack.allCount)
  end
  
  local function doubleFreshCheck()
    if curAmount + fixDura >= maxAmount then
      self:ClickUD(self.view.widgets.LD, 2)
      return
    end
    if RPCallBack then
      EventFunRepairChildClick(RPCallBack.obj, RPCallBack.index, RPCallBack.allCount)
    end
  end
  
  self.m_timer = GetInst("MiniUIScheduler"):regPrivate(self.root, doubleFreshCheck, 0.1, 1, nil, false)
end

function ToolBoxFrameCtrl:CutItem(ID, Count, Group)
  if ID == 0 or Count <= 0 then
    return
  end
  if not Group then
    ClientBackpack:removeItemInNormalPack(ID, Count)
    return
  end
  local lessCount = Count
  local itemdef = ItemDefCsv:get(ID)
  for i = 1, MAX_SHORTCUT do
    local def = ItemDefCsv:get(ClientBackpack:getGridItem(ClientBackpack:getShortcutStartIndex() + i - 1))
    if def then
      if def.ItemGroup == itemdef.ItemGroup then
        lessCount = lessCount - ClientBackpack:removeItemInNormalPack(ClientBackpack:getGridItem(ClientBackpack:getShortcutStartIndex() + i - 1), lessCount)
      end
      if lessCount <= 0 then
        if RPCallBack then
          EventFunRepairChildClick(RPCallBack.obj, RPCallBack.index, RPCallBack.allCount)
        end
        return
      end
    end
  end
  for i = 1, BACK_PACK_GRID_MAX do
    local def = ItemDefCsv:get(ClientBackpack:getGridItem(BACKPACK_START_INDEX + i - 1))
    if def then
      if def.ItemGroup == itemdef.ItemGroup then
        lessCount = lessCount - ClientBackpack:removeItemInNormalPack(ClientBackpack:getGridItem(BACKPACK_START_INDEX + i - 1), lessCount)
      end
      if lessCount <= 0 then
        if RPCallBack then
          EventFunRepairChildClick(RPCallBack.obj, RPCallBack.index, RPCallBack.allCount)
        end
        return
      end
    end
  end
end

local function deepCopy(orig)
  local copy
  if type(orig) == "table" then
    copy = {}
    for orig_key, orig_value in pairs(orig) do
      copy[orig_key] = deepCopy(orig_value)
    end
  else
    copy = orig
  end
  return copy
end

function ToolBoxFrameCtrl:DoSearch(id)
  if not WorldMgr or not CurMainPlayer then
    return
  end
  local str = self.view.widgets.SearchEdit:getText()
  local useid = false
  if id ~= nil then
    local itemdef = ItemDefCsv:get(id)
    if itemdef == nil then
      return
    end
    str = itemdef.Name
    useid = true
  end
  if str == "" then
    return
  end
  self.view.widgets.T1zd:getController("select"):setSelectedIndex(1)
  self.view.widgets.T2zz:getController("select"):setSelectedIndex(1)
  self.view.widgets.T3yz:getController("select"):setSelectedIndex(1)
  self.view.widgets.T4jx:getController("select"):setSelectedIndex(1)
  self.view.widgets.T5jz:getController("select"):setSelectedIndex(1)
  self.view.widgets.T6qt:getController("select"):setSelectedIndex(1)
  searching = true
  local SHTemp = deepCopy(searchHistory)
  curChildSingle = nil
  str = str:gsub("\n", "")
  str = str:gsub("\r", "")
  str = string.lower(str)
  
  local function Check(resulttable, SearchStr, cid, useid, id)
    for ri = 1, #resulttable do
      if resulttable[ri] == cid then
        return false
      end
    end
    local craftDef = DefMgr:getCraftingDef(cid)
    if craftDef == nil then
      return false
    end
    local itemdef = ItemDefCsv:get(craftDef.ResultID)
    local canadd = self:CheckUnlock(itemdef)
    if not canadd then
      return false
    end
    if useid then
      return id == craftDef.ResultID
    else
    end
    local itemDef = ItemDefCsv:get(craftDef.ResultID)
    local attrString = ""
    local tmp_str = [[

<font color='#FF8920' size='16'>]] .. GetS(80323) .. ":" .. "</font><br/>"
    local num, attrString = self:GetAttr(craftDef.ResultID)
    if attrString ~= "" then
      attrString = tmp_str .. attrString .. "<input type='button'  width='10' height='10' /><br/>"
    end
    if itemDef and itemDef.Name and itemDef.Desc then
      local lowername = string.lower(itemDef.Name)
      local lowerdesc = string.lower(itemDef.Desc)
      if lowername:find(str) or lowerdesc:find(str) then
        return true
      end
    end
    if attrString and attrString:find(str) then
      return true
    end
  end
  
  local muied = GetInst("MiniUIEventDispatcher")
  self:ClearList(self.view.widgets.MainList)
  LuaCraftMgr:resetSavaData()
  local resulttable = {}
  for tg = 1, 6 do
    local CraftinFatherData = CraftHelper:GetCraftingFatherByType(tg - 1)
    local FatherClip = ClipCraftData(CraftinFatherData)
    if FatherClip then
      local H = #FatherClip
      local ChildClip = {}
      for i = 1, H do
        local ID = FatherClip[i]
        local craftDef = DefMgr:getCraftingDef(ID)
        local CraftinChildData = CraftHelper:GetCraftingChildBySubType(tg - 1, ID)
        local tChildClip = ClipCraftData(CraftinChildData)
        if tChildClip then
          for si = 1, #tChildClip do
            if Check(resulttable, str, tChildClip[si], useid, id) then
              table.insert(resulttable, tChildClip[si])
            end
          end
        end
      end
    end
  end
  local child
  if #resulttable <= 30 then
    child = self:GetObjFromUrl(PoolURL.ChildUrlBig2)
  else
    child = self:GetObjFromUrl(PoolURL.ChildUrlBig2)
  end
  if child == nil then
    return
  end
  
  local function sortT(a, b)
    local cd1 = DefMgr:getCraftingDef(a)
    local cd2 = DefMgr:getCraftingDef(b)
    return cd1.DisplayOrder < cd2.DisplayOrder
  end
  
  table.sort(resulttable, sortT)
  self:ClearList(child:getChild("List"))
  for k = 1, #resulttable do
    local childSingle = self:GetObjFromUrl(PoolURL.ChildSingle)
    local craftID = resulttable[k]
    local craftDef = DefMgr:getCraftingDef(craftID)
    local resultID = craftDef.ResultID
    child:getChild("List"):addChildAt(childSingle, k - 1)
    self:SetIcon(childSingle:getChild("icon"), resultID)
    self:SetLock(childSingle, resultID)
    self:SetChildType(childSingle, craftID)
    muied:addEventListener(childSingle, UIEventType_Click, function(obj, context)
      EventFuncChild(obj, context, self, resultID, craftID)
    end)
    if k == 1 and curChildCallBack == nil then
      curChildCallBack = {}
      curChildCallBack.func = EventFuncChild
      curChildCallBack.single = childSingle
      curChildCallBack.result = resultID
      curChildCallBack.craft = craftID
    end
    if k == 1 then
      EventFuncChild(childSingle, nil, self, resultID, craftID)
    end
  end
  self.view.widgets.MainList:addChildAt(child, 0)
  self.view.widgets.BackBtn:setVisible(true)
  searchHistory = deepCopy(SHTemp)
end

function ToolBoxFrameCtrl:UnDoSearch()
  self.view.widgets.BackBtn:setVisible(false)
  curChildSingle = nil
  local muied = GetInst("MiniUIEventDispatcher")
  self:ClearList(self.view.widgets.MainList)
  local SHTemp = deepCopy(searchHistory)
  if not RenderAll then
    self:ClickTag(SHTemp.curTag1, SHTemp.curTag2, SHTemp.curTag3)
    local fatherorig = self.view.widgets.MainList:getChildAt(0):getChildAt(0)
    EventFunc(fatherorig, nil, self, 1, 1, nil, nil)
    local father = self.view.widgets.MainList:getChildAt(SHTemp.F4 - 1):getChild("List"):getChildAt(SHTemp.F5 - 1)
    EventFunc(father, nil, self, SHTemp.F4, SHTemp.F5, SHTemp.F6, SHTemp.F7)
    local child = self.view.widgets.MainList:getChildAt(SHTemp.F4):getChild("List"):getChildAt(SHTemp.Cindex - 1)
    EventFuncChild(child, nil, self, SHTemp.C4, SHTemp.C5)
  else
    self:ClickTag(SHTemp.curTag1, SHTemp.curTag2, SHTemp.curTag3)
    
    local function lastClick()
      local child = self.view.widgets.MainList:getChildAt(0):getChild("List"):getChildAt(SHTemp.Cindex)
      EventFuncChild(child, nil, self, SHTemp.C4, SHTemp.C5)
    end
    
    self.m_timer = GetInst("MiniUIScheduler"):regPrivate(self.root, lastClick, math.floor(SHTemp.Cindex / 36) + 0.2, 1, nil, false)
  end
  searching = false
end

function ToolBoxFrameCtrl:GetAttr(itemid, tipsGridIndex)
  local attrTable = {}
  local attrNum = #attrTable
  local toolDef = DefMgr:getToolDef(itemid)
  if toolDef ~= nil then
    local atkpoint = 0
    if 0 <= toolDef.AttackType and toolDef.AttackType <= 1 then
      atkpoint = toolDef.Attacks[toolDef.AttackType]
    end
    if 0 < atkpoint then
      table.insert(attrTable, {
        attr = GetS(4412) .. "+" .. atkpoint,
        attrType = "tool"
      })
    end
    if 0 < toolDef.Attacks[9] then
      table.insert(attrTable, {
        attr = GetS(34181) .. "+" .. toolDef.Attacks[9],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Attacks[6] then
      table.insert(attrTable, {
        attr = GetS(34238) .. "+" .. toolDef.Attacks[6],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Attacks[4] then
      table.insert(attrTable, {
        attr = GetS(34236) .. "+" .. toolDef.Attacks[4],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Attacks[5] then
      table.insert(attrTable, {
        attr = GetS(34237) .. "+" .. toolDef.Attacks[5],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Attacks[8] then
      table.insert(attrTable, {
        attr = GetS(34282) .. "+" .. toolDef.Attacks[8],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[3] then
      table.insert(attrTable, {
        attr = GetS(80304) .. "+" .. toolDef.Armors[3],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[0] then
      table.insert(attrTable, {
        attr = GetS(34239) .. "+" .. toolDef.Armors[0],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[1] then
      table.insert(attrTable, {
        attr = GetS(34240) .. "+" .. toolDef.Armors[1],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[2] then
      table.insert(attrTable, {
        attr = GetS(34241) .. "+" .. toolDef.Armors[2],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[9] then
      table.insert(attrTable, {
        attr = GetS(80305) .. "+" .. toolDef.Armors[9],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[6] then
      table.insert(attrTable, {
        attr = GetS(33051) .. "+" .. toolDef.Armors[6],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[4] then
      table.insert(attrTable, {
        attr = GetS(33049) .. "+" .. toolDef.Armors[4],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[5] then
      table.insert(attrTable, {
        attr = GetS(33050) .. "+" .. toolDef.Armors[5],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[8] then
      table.insert(attrTable, {
        attr = GetS(33060) .. "+" .. toolDef.Armors[8],
        attrType = "tool"
      })
    end
    if 0 < toolDef.RepelRes then
      table.insert(attrTable, {
        attr = GetS(34283) .. "+" .. toolDef.RepelRes / 100 + "%",
        attrType = "tool"
      })
    end
    if 0 < toolDef.MoveSpeed then
      table.insert(attrTable, {
        attr = GetS(80306) .. "+" .. toolDef.MoveSpeed,
        attrType = "tool"
      })
    end
    if 0 > toolDef.TemperatureDefense then
      table.insert(attrTable, {
        attr = GetS(80328) .. "+" .. math.abs(toolDef.TemperatureDefense),
        attrType = "tool"
      })
    end
    if 0 < toolDef.TemperatureDefense then
      table.insert(attrTable, {
        attr = GetS(80327) .. "+" .. math.abs(toolDef.TemperatureDefense),
        attrType = "tool"
      })
    end
    if 0 < toolDef.SwimSpeed then
      table.insert(attrTable, {
        attr = GetS(80310) .. "+" .. toolDef.SwimSpeed,
        attrType = "tool"
      })
    end
  end
  local foodDef = DefMgr:getFoodDef(itemid)
  if foodDef ~= nil then
    if 0 < foodDef.HealAmount then
      table.insert(attrTable, {
        attr = GetS(80312) .. "+" .. foodDef.HealAmount,
        attrType = "food"
      })
    end
    if 0 < foodDef.HealStamina then
      table.insert(attrTable, {
        attr = GetS(80313) .. "+" .. foodDef.HealStamina,
        attrType = "food"
      })
    end
    if 0 < foodDef.GetShield then
      table.insert(attrTable, {
        attr = GetS(80314) .. "+" .. foodDef.GetShield,
        attrType = "food"
      })
    end
    if 0 < foodDef.GetInsistence then
      table.insert(attrTable, {
        attr = GetS(80315) .. "+" .. foodDef.GetInsistence,
        attrType = "food"
      })
    end
    if 0 < foodDef.GetOxygen then
      table.insert(attrTable, {
        attr = GetS(80316) .. "+" .. foodDef.GetOxygen,
        attrType = "food"
      })
    end
    if 0 < foodDef.AddTemperature then
      table.insert(attrTable, {
        attr = GetS(80326) .. "+" .. foodDef.AddTemperature,
        attrType = "food"
      })
    end
    if 0 > foodDef.AddTemperature then
      table.insert(attrTable, {
        attr = GetS(80326) .. foodDef.AddTemperature,
        attrType = "food"
      })
    end
  end
  attrNum = #attrTable
  local attrString = ""
  for i = 1, attrNum do
    print("show index:", i, " content:", attrTable[i].attr)
    local tmp_str = ""
    if attrTable[i].attrType == "tool" or attrTable[i].attrType == "projectile" then
      tmp_str = "<font color='#0aba1d' size='17'>" .. attrTable[i].attr .. "</font><br/>"
      attrString = attrString .. tmp_str
    elseif attrTable[i].attrType == "food" then
      tmp_str = "<font color='#8DDF43' size='17'>" .. attrTable[i].attr .. "</font><br/>"
      attrString = attrString .. tmp_str
    else
      tmp_str = "<font color='#00B0F0' size='17'>" .. attrTable[i].attr .. "</font><br/>"
      attrString = attrString .. tmp_str
    end
  end
  return attrNum, attrString
end

function ToolBoxFrameCtrl:GetShowText(iid)
  local showText = ""
  local itemDesc = ""
  local text = ""
  local itemUnlockWay = ""
  self.allBtnName = {}
  local itemDef = ItemDefCsv:get(iid)
  if itemDef.Desc ~= nil and itemDef.Desc ~= "" and itemDesc == "" then
    local desc = itemDef.Desc
    local _, count = desc:gsub("%@item%_", "")
    print(count)
    local resultDesc = desc
    if 0 < count then
      for i = 1, count do
        local _, resultCount = resultDesc:gsub("%@item%_", "")
        if 0 < resultCount then
          local itemIdString = resultDesc:match("%@item%_.-%#")
          if itemIdString ~= nil and itemIdString ~= "" and string.len(itemIdString) > 7 then
            local itemId = itemIdString:sub(7, string.len(itemIdString) - 1)
            itemId = tonumber(itemId)
            if itemId == nil then
              return
            end
            local itemDef = ItemDefCsv:get(itemId)
            local num = i
            local repleaseName = itemDef and itemDef.Name or ""
            local str_tmp = string.format("<input type='button'  name='%s' width='30' height='30' />", "DescBtn_" .. itemId .. "_" .. num)
            table.insert(self.allBtnName, "DescBtn_" .. itemId .. "_" .. num)
            repleaseName = " " .. str_tmp .. "%#c0aba1d" .. "  " .. repleaseName .. "%#n"
            local repleaseDesc = string.gsub(resultDesc, itemIdString, repleaseName, 1)
            resultDesc = repleaseDesc
          end
        end
      end
    end
    showText = GenerateUBBStr(resultDesc)
  elseif itemDesc ~= nil and itemDesc ~= "" then
    showText = GenerateUBBStr(itemDesc)
  end
  showText = string.gsub(showText, "\n", "<br/>")
  showText = GenerateUBBStr(showText) .. "<br/><input type='button'  width='10' height='10' /><br/>"
  local getWayShowFlag = true
  if itemDef.CopyID and 0 < itemDef.CopyID then
    getWayShowFlag = false
  end
  if getWayShowFlag and itemDef.GetWay ~= "" then
    local tmp_str = "<font color='#FF8920' size='16'>" .. GetS(80322) .. ":" .. "</font><br/>"
    if itemDef.GetWay ~= nil and itemDef.GetWay ~= "" then
      local desc = itemDef.GetWay
      local _, count = desc:gsub("%@item%_", "")
      print(count)
      local resultDesc = desc
      if 0 < count then
        for i = 1, count do
          local _, resultCount = resultDesc:gsub("%@item%_", "")
          if 0 < resultCount then
            local itemIdString = resultDesc:match("%@item%_.-%#")
            if itemIdString ~= nil and itemIdString ~= "" and string.len(itemIdString) > 7 then
              local itemId = itemIdString:sub(7, string.len(itemIdString) - 1)
              itemId = tonumber(itemId)
              if itemId == nil then
                return
              end
              local itemDef = ItemDefCsv:get(itemId)
              local num = i
              local repleaseName = itemDef and itemDef.Name or ""
              local str_tmp = string.format("<input type='button'  name='%s' width='30' height='30' />", "GetWayBtn_" .. itemId .. "_" .. num)
              table.insert(self.allBtnName, "GetWayBtn_" .. itemId .. "_" .. num)
              repleaseName = " " .. str_tmp .. "%#c0aba1d" .. "  " .. repleaseName .. "%#n"
              local repleaseDesc = string.gsub(resultDesc, itemIdString, repleaseName, 1)
              resultDesc = repleaseDesc
            end
          end
        end
      end
      showText = showText .. tmp_str .. GenerateUBBStr(resultDesc) .. [[

<input type='button'  width='10' height='10' /><br/>]]
    end
  end
  local toolDef = DefMgr:getToolDef(iid)
  if toolDef ~= "" then
    local tmp_str = "<font color='#FF8920' size='16'>" .. GetS(80323) .. ":" .. "</font><br/>"
    local num, attrString = self:GetAttr(iid)
    if attrString ~= "" then
      showText = showText .. tmp_str .. attrString .. "<input type='button'  width='10' height='10' /><br/>"
    end
  end
  local furnaceDef = DefMgr:getFurnaceDefByResult(iid)
  if furnaceDef ~= nil and furnaceDef.Type == 0 then
    local tmp_str = "<font color='#FF8920' size='16'>" .. GetS(80324) .. ":" .. "</font>"
    showText = showText .. tmp_str .. "<br/>"
    local itemid = furnaceDef.MaterialID
    local num = furnaceDef.ResultNum
    itemid = tonumber(itemid)
    if itemid == nil then
      return
    end
    if ItemDefCsv:get(itemid) ~= nil then
      text = "   " .. ItemDefCsv:get(itemid).Name .. "\195\151" .. num
    end
    local str_tmp = string.format("<input type='button'  name='%s' width='30' height='30' />%s<br/><input type='button'  width='10' height='10' /><br/><input type='button'  width='10' height='10' /><br/>", "furnaceBtn_" .. itemid .. "_" .. num, text)
    showText = showText .. str_tmp
    table.insert(self.allBtnName, "furnaceBtn_" .. itemid .. "_" .. num)
  end
  local craftTableCount = DefMgr:getCraftingDefNumCount(iid) or 0
  local indexT = ""
  self.view.widgets.makeTips:getChild("item_scrollPane"):getChild("text_main"):setLinkUnderLineShow(false)
  local craftItemText = {}
  if 540000 <= iid and iid <= 545000 then
    craftTableCount = 0
  end
  for j = 1, craftTableCount do
    local t_craftingInfo = {}
    local craftingDef = DefMgr:findCraftingBySort(iid, j)
    if craftingDef ~= nil then
      t_craftingInfo = self:GetCraftingInfo(craftingDef)
    end
    if 0 < #t_craftingInfo and (not IsInHomeLandMap or not IsInHomeLandMap()) then
      if 1 < craftTableCount then
        indexT = j
      end
      local tmp_str = "<font color='#FF8920' size='16'>" .. GetS(378) .. indexT .. ":" .. "</font>"
      showText = showText .. tmp_str .. "<br/>"
      local len_str = 0
      for i = 1, #t_craftingInfo do
        local itemid = t_craftingInfo[i].id
        local num = t_craftingInfo[i].num
        local text = GetS(644) .. "\195\151" .. num
        itemid = tonumber(itemid)
        if itemid == nil then
          return
        end
        if ItemDefCsv:get(itemid) ~= nil then
          text = "   " .. ItemDefCsv:get(itemid).Name .. "\195\151" .. num
        end
        local str_tmp = string.format("<input type='button'  name='%s' width='30' height='30' />", "craftBtn" .. "_" .. itemid .. "_" .. num .. "_" .. j)
        table.insert(self.allBtnName, "craftBtn" .. "_" .. itemid .. "_" .. num .. "_" .. j)
        table.insert(craftItemText, text)
        if i % 2 == 1 then
          str_tmp = str_tmp .. text .. "<input type='button' width='90' height='30' />"
          if i == #t_craftingInfo then
            str_tmp = str_tmp .. "<input type='button'  width='10' height='10' /><br/><input type='button'  width='10' height='10' /><br/>"
          end
        else
          str_tmp = str_tmp .. "" .. text .. "<input type='button'  width='10' height='10' /><br/>"
          if i == #t_craftingInfo then
            str_tmp = str_tmp .. "<input type='button'  width='10' height='10' /><br/>"
          end
        end
        showText = showText .. str_tmp
      end
    end
  end
  local canRecycle = false
  local isItemLock = false
  local canUnLock = false
  local recycleDef = DefMgr:getRecycleDef(itemDef.InvolvedID)
  if recycleDef ~= nil and 0 < AccountManager:getAccountData():getAccountItemNum(recycleDef.ID) then
    canRecycle = true
  end
  if 0 < itemDef.UnlockFlag then
    if isItemUnlockByItemId(iid) then
      isItemLock = false
      canUnLock = false
    else
      isItemLock = true
      if itemDef.UnlockType == 3 or itemDef.UnlockType == 5 then
        local hasNum = AccountManager:getAccountData():getAccountItemNum(itemDef.InvolvedID)
        local needNum = itemDef.ChipNum
        if hasNum >= needNum or itemDef.UnlockType == 5 then
          canUnLock = true
        else
          canUnLock = false
        end
      elseif itemDef.UnlockType == 4 then
        canUnLock = true
      end
    end
  end
  if isItemLock == true and itemUnlockWay ~= "" and itemUnlockWay ~= nil then
    self.view.widgets.text_itemUnlockWay:setVisible(true)
    local tmp_str = "<font color='#FF8920' size='16'>" .. GetS(667) .. ":" .. "</font>"
    local unlockItemDef = ItemDefCsv:get(itemDef.InvolvedID)
    local itemid = 0
    local num = 0
    if unlockItemDef ~= nil then
      itemid = unlockItemDef.ID
      num = itemDef.ChipNum
    end
    if itemid ~= 0 then
      showText = showText .. tmp_str .. "<br/>"
      local text = ""
      if ItemDefCsv:get(itemid) ~= nil then
        text = "    " .. ItemDefCsv:get(itemid).Name .. "\195\151" .. num
      end
      local str_tmp = string.format("<input type='button'  name='%s' width='30' height='30' />%s<br/><input type='button'  width='10' height='10' /><br/><input type='button'  width='10' height='10' /><br/>", "UnlockWayBtn_" .. itemid .. "_" .. num, text)
      showText = showText .. str_tmp
      table.insert(self.allBtnName, "UnlockWayBtn_" .. itemid .. "_" .. num)
    end
  elseif itemUnlockWay ~= "" and itemUnlockWay ~= nil then
    self.view.widgets.text_itemUnlockWay:setVisible(true)
  end
  if canRecycle == true and recycleDef ~= "" and recycleDef ~= nil and isItemLock == false then
    local tmp_str = "<font color='#48CC13' size='16'>" .. GetS(668) .. ":" .. "</font>"
    showText = showText .. tmp_str .. "<br/>"
    for i = 1, Max_Recycle_Get do
      local getRecycleItemDef = ItemDefCsv:get(recycleDef.GetID[i - 1])
      local price = recycleDef.GetNum[i - 1]
      local total = AccountManager:getAccountData():getAccountItemNum(itemDef.InvolvedID)
      local itemid = 0
      local num = 0
      if getRecycleItemDef ~= nil then
        itemid = getRecycleItemDef.ID
        num = total * recycleDef.GetNum[i - 1]
      end
      if itemid ~= 0 then
        local text = ""
        if ItemDefCsv:get(itemid) ~= nil then
          text = "    " .. getRecycleItemDef.Name .. "\195\151" .. num
          if i == 1 then
            local total = AccountManager:getAccountData():getAccountItemNum(itemDef.InvolvedID)
            text = text .. "   (" .. GetS(728) .. "\195\151" .. total .. ")"
          end
        end
        local str_tmp = string.format("<input type='button'  name='%s' width='30' height='30' />%s<br/><input type='button'  width='10' height='10' /><br/>", "RecycleBtn_" .. itemid .. "_" .. num, text)
        showText = showText .. str_tmp
        table.insert(self.allBtnName, "RecycleBtn_" .. itemid .. "_" .. num)
      end
    end
    showText = showText .. "<input type='button'  width='10' height='10' /><br/>"
  end
  local isPack = false
  if itemDef.Type == ITEM_TYPE_PACK then
    isPack = true
    local packDef = DefMgr:getPackGiftDefByItemID(itemDef.ID)
    if packDef then
      if packDef.iPackType == 0 then
        showText = showText .. GetS(21756) .. ":" .. GetS(21757) .. [[

<br/>]]
        showText = showText .. GetS(21808, packDef:getPackItemListSize())
      elseif packDef.iPackType == 1 then
        local pNum = packDef:getPackItemListSize()
        showText = showText .. GetS(21756) .. ":" .. GetS(21760) .. [[

<br/>]]
        showText = showText .. GetS(21807, pNum, packDef.iMaxOpenNum)
      end
      if packDef.iNeedCostItem == 0 then
      else
        local tmp_str = "<font color='#FF8920' size='16'>" .. GetS(21809) .. ":" .. "</font>"
        local itemid = math.floor(packDef.iCostItemInfo / 1000)
        local needItemDef = ItemDefCsv:get(itemid)
        if needItemDef == nil then
          return
        end
        local num = 0
        if needItemDef ~= nil then
          num = packDef.iCostItemInfo % 1000
        end
        if itemid ~= 0 then
          showText = showText .. tmp_str .. "<br/>"
          local text = ""
          if ItemDefCsv:get(itemid) ~= nil then
            text = "    " .. ItemDefCsv:get(itemid).Name .. "\195\151" .. num
          end
          local str_tmp = string.format("<input type='button'  name='%s' width='30' height='30' />%s<br/>", "NeedItemBtn_" .. itemid .. "_" .. num, text)
          showText = showText .. str_tmp
          table.insert(self.allBtnName, "NeedItemBtn_" .. itemid .. "_" .. num)
        end
        showText = showText .. "<input type='button'  width='10' height='10' /><br/>"
      end
    end
    self.allBtnName = {}
    itemDef.TypeDesc = GetS(21754)
  end
  return showText
end

function ToolBoxFrameCtrl:GetCraftingInfo(craftingDef)
  local t_info = {}
  for i = 1, 9 do
    local stuffSum = craftingDef.GridX * craftingDef.GridY
    if craftingDef.MaterialID[i - 1] ~= 0 and i <= stuffSum then
      local hasItem = false
      for j = 1, #t_info do
        if craftingDef.MaterialID[i - 1] == t_info[j].id then
          t_info[j].num = t_info[j].num + craftingDef.MaterialCount[i - 1]
          hasItem = true
          break
        end
      end
      if not hasItem then
        table.insert(t_info, {
          id = craftingDef.MaterialID[i - 1],
          num = craftingDef.MaterialCount[i - 1]
        })
      end
    end
  end
  return t_info
end

function ToolBoxFrameCtrl:UpdateAllGrid()
  if CraftHelper and CurMainPlayer then
    CraftHelper:WriteBagItemInfoToHistoryFile(CurMainPlayer)
  end
end

function ToolBoxFrameCtrl:CheckUnlock(itemdef)
  if not itemdef then
    return false
  end
  if itemdef.CondUnlcokType == 0 then
    return true
  end
  if itemdef.CondUnlcokType > 0 and WorldMgr:isUnlockItem(itemdef.CondUnlcokType) or itemdef.CondUnlcokType == -1 and CurMainPlayer:isUnlockItem(itemdef.ID) then
    return true
  end
  return false
end

function ToolBoxFrameCtrl:CheckCanAdd(resTable, iscraft)
  local result = {}
  if not WorldMgr or not CurMainPlayer then
    return result
  end
  for index, value in ipairs(resTable) do
    local itemdef = ItemDefCsv:get(value)
    if iscraft then
      itemdef = ItemDefCsv:get(DefMgr:getCraftingDef(value).ResultID)
    end
    local canadd = self:CheckUnlock(itemdef)
    if canadd then
      table.insert(result, value)
    end
  end
  return result
end

function ToolBoxFrameCtrl:GetCustomCraftingCID(TagIndex)
  local result = {}
  if not ModMgr then
    return result
  end
  local CraftingCount = ModMgr:getCraftCount()
  for i = 0, CraftingCount - 1 do
    local Craftdef = ModMgr:tryGetCraftingDefByIndex(i)
    if Craftdef and 0 < Craftdef.CopyID and (Craftdef.Type[0] == TagIndex or Craftdef.Type[0] == 5 and TagIndex == 4) then
      table.insert(result, Craftdef.ID)
    end
  end
  return result
end

function ToolBoxFrameCtrl:GetMaterialNum(craftDef)
  local num = 0
  local matInfo = {}
  for i = 0, 8 do
    if craftDef.MaterialID[i] ~= 0 then
      num = num + 1
      local mid = craftDef.MaterialID[i]
      local mcount = craftDef.MaterialCount[i]
      table.insert(matInfo, {id = mid, count = mcount})
    end
  end
  return num, matInfo
end

function ToolBoxFrameCtrl:MainListItemRenderer(comp, idx, obj)
  local index = idx + 1
  if not self.m_curData then
    return
  end
  local comp = tolua.cast(obj, "miniui.GComponent")
  if comp and self.m_curData[index] then
    local craftID = self.m_curData[index]
    local craftDef = DefMgr:getCraftingDef(craftID)
    local resultID = craftDef.ResultID
    comp:setCustomData(index)
    self:SetIcon(comp:getChild("icon"), resultID)
    self:SetLock(comp, resultID)
    self:SetChildType(comp, craftID)
    GetInst("MiniUIEventDispatcher"):addEventListener(comp, UIEventType_Click, function(obj, context)
      EventFuncChild(obj, context, self, resultID, craftID)
    end)
    if index == 1 and curChildCallBack == nil then
      curChildCallBack = {}
      curChildCallBack.func = EventFuncChild
      curChildCallBack.single = comp
      curChildCallBack.result = resultID
      curChildCallBack.craft = craftID
    end
  end
end

function ToolBoxFrameCtrl:MainListClickItem(context)
  if not self.m_curList then
    return
  end
  local index = self.m_curList:getChildIndex(item)
  if not self.m_curData[index] then
    return
  end
  local craftID = self.m_curData[index]
  local craftDef = DefMgr:getCraftingDef(craftID)
  local resultID = craftDef.ResultID
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  EventFuncChild(item, context, self, resultID, craftID)
end
