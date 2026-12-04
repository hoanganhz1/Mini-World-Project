local AltarAwardsFrameAutoGen = Class("AltarAwardsFrameAutoGen", ClassList.MiniUICommonNodeClass)
local AltarAwardsFrameCtrl, AltarAwardsFrameModel, AltarAwardsFrameView = GetInst("MiniUIManager"):GetMVC("AltarAwardsFrameAutoGen")
local OBLATION_ID_ERROR = 2031
local OBLATION_COUNT_ERROR = 2032
local IsOpen = false

function AltarAwardsFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("AltarAwardsFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
  self.ctrl:AddGameEvent()
  IsOpen = true
end

function AltarAwardsFrameAutoGen:onShow()
  self.ctrl:Refresh()
  if CurMainPlayer and CurMainPlayer:isSightMode() then
    CurMainPlayer:setSightMode(false)
  end
  IsOpen = true
end

function AltarAwardsFrameAutoGen:onHide()
  self.ctrl:Reset()
  if CurMainPlayer and not CurMainPlayer:isSightMode() then
    CurMainPlayer:setSightMode(true)
  end
  IsOpen = false
end

function AltarAwardsFrameAutoGen:onRemove()
  self.ctrl:Remove()
  if CurMainPlayer and not CurMainPlayer:isSightMode() then
    CurMainPlayer:setSightMode(true)
  end
  IsOpen = false
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function AltarAwardsFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Creat, UIEventType_Click, function(obj, context)
    self:SaveBtnClicked()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Close, UIEventType_Click, function(obj, context)
    self:CloseBtnClicked()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Icon, UIEventType_Click, function(obj, context)
    self:PutinGridMobile(MOUSE_PICKITEM_INDEX)
  end)
end

function AltarAwardsFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.Creat = self.root:getChild("btn_Button")
  self.widgets.Close = self.root:getChild("btn_Close")
  self.widgets.Title = self.root:getChild("lbl_Title")
  self.widgets.Name = self.root:getChild("lbl_Name")
  self.widgets.Ln = self.root:getChild("lbl_Ln")
  self.widgets.Rn = self.root:getChild("lbl_Rn")
  self.widgets.Icon = self.root:getChildByPath("gp_Item.icon")
  self.widgets.Tips = self.root:getChild("lbl_Tips")
end

function AltarAwardsFrameCtrl:freshList(data)
  if not IsOpen then
    return
  end
  self:SetIconObjIcon(self.view.widgets.Icon, data.obId)
  local Lstr = data.curCount .. ""
  local Rstr = data.obCount .. ""
  local bEnable = data.curCount >= data.obCount
  if not bEnable then
    Lstr = "#cEF2D2D" .. data.curCount .. "#n"
  end
  self.view.widgets.Ln:setText(GenerateUBBStr(Lstr))
  self.view.widgets.Rn:setText(GenerateUBBStr(Rstr))
  self.view.widgets.Creat:getChild("n4"):setGrayed(not bEnable)
  self.view.widgets.Icon:setGrayed(not bEnable)
  self.view.widgets.Tips:setText(GetS(2162))
  local def = ItemDefCsv:get(data.obId)
  if def and self.view.widgets.Name then
    self.view.widgets.Name:setText(def.Name)
  end
end

function AltarAwardsFrameCtrl:SetIconObjIcon(icon, id)
  if icon then
    icon:setVisible(true)
  end
  local tex = MiniuiGetModelIconParams(id)
  if tex then
    icon:setTexture(tex)
  else
    tex = MiniuiGetItemIconTexture(id)
    if tex then
      icon:setTexture(tex)
    end
  end
end

local function transInt(floatNum)
  local floor = math.floor(floatNum)
  if 0.5 < floatNum - floor then
    return floor + 1
  else
    return floor
  end
end

function AltarAwardsFrameCtrl:Refresh()
  self.model:InitData()
  local obId = 0
  local obCount = 0
  if OpenContainer and OpenContainer.getOblationID then
    obId = OpenContainer:getOblationID()
    obCount = OpenContainer:getOblationCount()
  elseif OpenContainer and OpenContainer.getAttrib then
    obId = transInt(OpenContainer:getAttrib(0))
    obCount = transInt(OpenContainer:getAttrib(1))
  end
  self.model:SetOblationInfo(obId, obCount)
  self.model:SetByKey("curCount", 0)
  self:freshList(self.model:GetData())
  self:AutoFillNeedItem()
end

function AltarAwardsFrameCtrl:AutoFillNeedItem()
  if not ClientBackpack then
    return
  end
  local obId, obCount = self.model:GetOblationInfo()
  local fillGridIdx = -1
  local maxItemNum = 0
  
  local function SearchEnoughGridIdxFromPack(maxGridCount, fromSrcIndex)
    local index = -1
    local maxCount = 0
    for i = 1, maxGridCount do
      local gridIdx = fromSrcIndex + i - 1
      local itemId = ClientBackpack:getGridItem(gridIdx)
      local gridItemNum = ClientBackpack:getGridNum(gridIdx)
      if itemId == obId and 0 < itemId and 0 < gridItemNum and gridItemNum > maxItemNum then
        index = gridIdx
        maxCount = gridItemNum
      end
      if maxCount >= obCount then
        break
      end
    end
    return index, maxCount
  end
  
  fillGridIdx, maxItemNum = SearchEnoughGridIdxFromPack(ClientBackpack:getShortcutGridCount(), ClientBackpack:getShortcutStartIndex())
  if obCount > maxItemNum then
    local fillGridIdx2, maxItemNum2 = SearchEnoughGridIdxFromPack(ClientBackpack:getGridCount(BACKPACK_START_INDEX), BACKPACK_START_INDEX)
    if maxItemNum < maxItemNum2 then
      fillGridIdx = fillGridIdx2
    end
  end
  if 0 <= fillGridIdx then
    self:PutinGridMobile(fillGridIdx)
  end
end

function AltarAwardsFrameCtrl:PutinGridMobile(fromGridIndex)
  local itemid = ClientBackpack:getGridItem(fromGridIndex)
  local itemCount = ClientBackpack:getGridNum(fromGridIndex) or 0
  local curCount = self.model:GetByKey("curCount") or 0
  local obId, obCount = self.model:GetOblationInfo()
  if itemid == 0 then
    local index = self.model:GetByKey("index")
    local itemid = ClientBackpack:getGridItem(index)
    local itemCount = ClientBackpack:getGridNum(index)
    if itemid ~= 0 and itemCount ~= 0 then
      BackPackAddItem(index, itemCount, 1)
    end
    self.model:SetByKey("curCount", 0)
    return
  end
  if itemid == 0 or itemCount <= 0 or itemid ~= obId then
    ShowGameTipsStrID(OBLATION_ID_ERROR)
    self:MoveToPack()
    return
  end
  if curCount >= obCount then
    return
  end
  local permitNum = obCount - curCount
  if itemCount < permitNum then
    permitNum = itemCount
  end
  local index = self.model:GetByKey("index")
  if CurMainPlayer then
    if CurWorld and CurWorld:isGodMode() then
      ClientBackpack:setItemWithoutLimit(obId, index, permitNum + curCount, "", "")
    else
      CurMainPlayer:moveItem(fromGridIndex, index, permitNum)
    end
  end
  self:MoveToPack()
end

function AltarAwardsFrameCtrl:MoveToPack()
  for i = 0, 9 do
    local indexPack = SHORTCUT_START_INDEX + i
    local itemid = ClientBackpack:getGridItem(indexPack)
    if itemid == 0 then
      local movenum = ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX)
      CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, indexPack, movenum)
      return
    end
  end
end

function AltarAwardsFrameCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    arg1 = GameEventType.BackPackChange
    self:HandleEvent()
  end)
end

function AltarAwardsFrameCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if eventName == "GE_BACKPACK_CHANGE" then
    local grid_index = eventData.body.backpack.grid_index
    if grid_index >= ALTAR_STRAT_INDEX and grid_index < ALTAR_STRAT_INDEX + 1000 then
      self:checkReturnItemToBackPack(grid_index)
      self:freshList(self.model:GetData())
    end
  end
end

function AltarAwardsFrameCtrl:checkReturnItemToBackPack(grid_index)
  local index = grid_index
  if grid_index then
    self.model:SetByKey("index", grid_index)
  else
    index = self.model:GetByKey("index")
  end
  local itemid = ClientBackpack:getGridItem(index)
  local itemCount = ClientBackpack:getGridNum(index) or 0
  if itemid == 0 then
    self.model:SetByKey("curCount", 0)
    return
  end
  local obId, obCount = self.model:GetOblationInfo()
  if itemid ~= obId then
    ShowGameTipsStrID(OBLATION_ID_ERROR)
    BackPackAddItem(index, itemCount, 1)
    self.model:SetByKey("curCount", 0)
  elseif itemCount > obCount then
    BackPackAddItem(index, itemCount - obCount, 1)
    self.model:SetByKey("curCount", obCount)
  else
    self.model:SetByKey("curCount", itemCount)
  end
end

function AltarAwardsFrameCtrl:SaveBtnClicked()
  if not self:IsSuitCondition() then
    ShowGameTipsStrID(OBLATION_COUNT_ERROR)
    return
  end
  local index = self.model:GetByKey("index")
  local itemid = ClientBackpack:getGridItem(index)
  local itemCount = ClientBackpack:getGridNum(index)
  if 0 < itemCount and CurMainPlayer then
    CurMainPlayer:setItemWithoutLimit(itemid, index, 0, "")
    ClientBackpack:removeItem(index, itemCount)
  end
  if OpenContainer and OpenContainer.doLuckyDraw then
    OpenContainer:doLuckyDraw()
  end
  self:CloseBtnClicked()
end

function AltarAwardsFrameCtrl:IsSuitCondition()
  return self.model:GetByKey("obId") ~= 0 and self.model:GetByKey("obCount") == self.model:GetByKey("curCount")
end

function AltarAwardsFrameCtrl:CloseBtnClicked()
  local index = self.model:GetByKey("index")
  local itemid = ClientBackpack:getGridItem(index)
  local itemCount = ClientBackpack:getGridNum(index)
  if itemid ~= 0 and itemCount ~= 0 then
    BackPackAddItem(index, itemCount, 1)
  end
  self.model:SetByKey("curCount", 0)
  GetInst("MiniUIManager"):CloseUI("AltarAwardsFrameAutoGen")
  if CurMainPlayer then
    CurMainPlayer:closeContainer()
  end
end
