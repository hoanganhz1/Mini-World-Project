local newItemTipsFrameAutoGen = ClassEx("newItemTipsFrameAutoGen", ClassList.MiniUICommonNodeClass)
local newItemTipsFrameCtrl, newItemTipsFrameModel, newItemTipsFrameView = GetInst("MiniUIManager"):GetMVC("newItemTipsFrameAutoGen")

function SetNewTips(param)
  if GetInst("MiniUIManager"):IsShown("TeamupMainAutoGen") then
    return
  end
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
    GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onCloseByclick()
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/adventure",
    "miniui/miniworld/c_shop"
  })
  GetInst("MiniUIManager"):OpenUI("newItemTipsFrame", "miniui/miniworld/adventure", "newItemTipsFrameAutoGen", param)
end

function newItemTipsFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("newItemTipsFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
    self.ctrl.itemId = tonumber(param.id or 0)
    if self.ctrl.itemId <= 0 then
      self.ctrl:onClose()
      return
    end
    self.ctrl.altKeyDown = false
    self.ctrl.itemId = tonumber(param.id or 0)
    self.ctrl.gridIndex = param.index
    self.ctrl.outside = param.isOutSideCall
    self.ctrl.allBtnName = {}
    self.ctrl.curPX = param.mousePx
    self.ctrl.curPY = param.mousePy
    self.ctrl.ScreenWidth = GetScreenWidth()
    self.ctrl.ScreenHeight = GetScreenHeight()
    if (param.index ~= -1 or param.isOutSideCall == true) and self.ctrl.curPX == 0 and self.ctrl.curPY == 0 then
      self.ctrl.curPX = GetCursorPosX()
      self.ctrl.curPY = GetCursorPosY()
    end
    if 0 > self.ctrl.gridIndex then
      self.ctrl.gridIndex = 0
    end
    if not ClientBackpack then
      self.ctrl.gridIndex = -1
    end
    self.ctrl:InitView()
    if param.index == -1 or param.isOutSideCall == true then
      self.ctrl.view.widgets.text_helpAlt:setVisible(false)
      self.ctrl.view.widgets.btn_close:setVisible(true)
      self.ctrl.view.widgets.btn_close:setPosition(0, 0)
      self.ctrl.view.widgets.btn_close:setSize(self.ctrl.ScreenWidth, self.ctrl.ScreenHeight)
      self.ctrl.view.widgets.btn_close_small:setVisible(true)
      param.result = 308
      self.ctrl:onKeyEvent(param)
      self.ctrl.altKeyDown = true
    end
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

local itemEditTypeTable = {
  [11] = GetS(100016),
  [12] = GetS(100009),
  [13] = GetS(292),
  [14] = GetS(100014),
  [15] = GetS(80317),
  [16] = GetS(111911),
  [17] = GetS(6377),
  [18] = GetS(2141),
  [21] = GetS(3964),
  [22] = GetS(3965),
  [23] = GetS(300254),
  [24] = GetS(80318),
  [31] = GetS(3013),
  [32] = GetS(6377),
  [33] = GetS(80319),
  [34] = GetS(15358),
  [35] = GetS(80320),
  [36] = GetS(295),
  [41] = GetS(6377),
  [42] = GetS(80321),
  [43] = GetS(300339)
}

function GetItemEditTypeName(itemEditType)
  return itemEditTypeTable[itemEditType]
end

function tips_icon_click(obj, context, isOutside, px, py)
  local text_id_obj = obj:getChild("text_id")
  local itemid = tonumber(text_id_obj:getText())
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
    GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
    local param = {
      id = itemid,
      index = -1,
      isOutSideCall = isOutside,
      mousePx = px,
      mousePy = py
    }
    SetNewTips(param)
  end
end

function newItemTipsFrameAutoGen:onShow()
  self.ctrl.view.root:SetFrameStrata(FS_HIGH)
  self.ctrl.view.root:SetFrameLevel(7000)
  self.ctrl:Refresh()
end

function newItemTipsFrameAutoGen:onHide()
  self.ctrl.altKeyDown = false
  self.ctrl.allBtnName = {}
  UnsubscribeGameEvent(nil, GameEventType.PCKeyEvent, self.ctrl.KeyEvent)
  UnsubscribeGameEvent(nil, GameEventType.LostFocus, self.ctrl.LostFocus)
  self.ctrl:Reset()
  GetInst("MiniUIManager"):CloseUI("newItemTipsFrameAutoGen")
end

function newItemTipsFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function newItemTipsFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_right, UIEventType_Click, function(obj, context)
    self:banOrUnban(obj, context, self.itemId)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_left, UIEventType_Click, function(obj, context)
    threadpool:work(function()
      threadpool:wait(0)
      if not GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
        return
      end
      self:UnlockOrRecycle(obj, context, self.itemId)
    end)
  end)
  self.KeyEvent = SubscribeGameEvent(nil, GameEventType.PCKeyEvent, function(context)
    self:onKeyEvent(context:GetParamData())
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.item_scrollPane, UIEventType_TouchMove, function(obj, context)
    if self.view.widgets.png_scrollDown:isVisible() == true then
      self.view.widgets.png_scrollDown:setVisible(false)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    self:onCloseByclick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close_small, UIEventType_Click, function(obj, context)
    self:onCloseByclick()
  end)
  self.LostFocus = SubscribeGameEvent(nil, GameEventType.LostFocus, function(context)
    self:onClose()
  end)
end

function newItemTipsFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_right = self.root:getChild("btn_right")
  self.widgets.btn_left = self.root:getChild("btn_left")
  self.widgets.item_scrollPane = self.root:getChild("item_scrollPane")
  self.widgets.main_text = self.widgets.item_scrollPane:getChild("text_main")
  self.widgets.text_ItemName = self.root:getChild("text_ItemName")
  self.widgets.text_itemType = self.root:getChildByPath("bkg_itemType.text_itemType")
  self.widgets.text_itemUnlockWay = self.root:getChild("text_itemUnlockWay")
  self.widgets.text_helpAlt = self.root:getChild("text_helpAlt")
  self.widgets.icon_itemBox = self.root:getChild("icon_itemBox")
  self.widgets.bkg_down = self.root:getChild("bkg_down")
  self.widgets.bkg_tips = self.root:getChild("bkg_tips")
  self.widgets.png_scrollDown = self.root:getChild("png_scrollDown")
  self.widgets.bkg_itemType = self.root:getChild("bkg_itemType")
  self.widgets.bkg_itemIcon = self.root:getChild("bkg_itemIcon")
  self.widgets.icon_custom = self.root:getChild("icon_custom_loader")
  self.widgets.icon_custom_bkg = self.root:getChild("icon_custom_bkg")
  self.widgets.btn_closeFrame = self.root:getChild("btn_closeFrame")
  self.widgets.btn_close = self.widgets.btn_closeFrame:getChild("btn_close")
  self.widgets.btn_close_small = self.root:getChild("btn_close_small")
  self.widgets.VehicleTipsFrame = self.root:getChild("VehicleTipsFrame")
  self.widgets.VehicleTipsFrame_itemIcon = self.widgets.VehicleTipsFrame:getChild("ItemIcon")
  self.widgets.VehicleTipsFrame_Icon = self.widgets.VehicleTipsFrame_itemIcon:getChild("icon_itemBox")
  self.widgets.VehicleTipsFrame_itemName = self.widgets.VehicleTipsFrame:getChild("text_ItemName")
  self.widgets.VehicleTipsFrame_textHp = self.widgets.VehicleTipsFrame:getChild("text_1")
  self.widgets.VehicleTipsFrame_textPower = self.widgets.VehicleTipsFrame:getChild("text_2")
  self.widgets.VehicleTipsFrame_textKg = self.widgets.VehicleTipsFrame:getChild("text_3")
  self.widgets.VehicleTipsFrame_textHp_num = self.widgets.VehicleTipsFrame:getChild("text_1_num")
  self.widgets.VehicleTipsFrame_textPower_num = self.widgets.VehicleTipsFrame:getChild("text_2_num")
  self.widgets.VehicleTipsFrame_textKg_num = self.widgets.VehicleTipsFrame:getChild("text_3_num")
end
