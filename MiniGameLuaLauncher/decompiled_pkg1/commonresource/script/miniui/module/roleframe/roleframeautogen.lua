local RoleFrameAutoGen = Class("RoleFrameAutoGen", ClassList.MiniUICommonNodeClass)
local RoleFrameCtrl, RoleFrameModel, RoleFrameView = GetInst("MiniUIManager"):GetMVC("RoleFrameAutoGen")

function RoleFrameAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("RoleFrameAutoGen", {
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
end

function RoleFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function RoleFrameAutoGen:onHide()
  if self.ctrl.schId then
    GetInst("MiniUIScheduler"):unreg(self.ctrl.schId)
    self.ctrl.schId = nil
  end
  self.ctrl:Reset()
end

function RoleFrameAutoGen:onRemove()
  if self.ctrl.schId then
    GetInst("MiniUIScheduler"):unreg(self.ctrl.schId)
    self.ctrl.schId = nil
  end
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function RoleFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.title_topBtn_close, UIEventType_Click, function(obj, context)
    if self.Title_topBtn_closeClick then
      self:Title_topBtn_closeClick(obj, context)
    end
  end, true)
  if GetClientInfo():isPC() then
    for i = 1, self.define.EquipMaxNum - 1 do
      GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets["node_equipRoleFrameEquipGrid" .. i], UIEventType_Click, function(obj, context)
        if self.Node_equipRoleFrameEquipGridClick then
          self:Node_equipRoleFrameEquipGridClick(obj, context, i, false)
        end
      end)
      GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets["node_equipRoleFrameEquipGrid" .. i], UIEventType_RightClick, function(obj, context)
        if self.Node_equipRoleFrameEquipGridClick then
          self:Node_equipRoleFrameEquipGridClick(obj, context, i, true)
        end
      end)
      local grid_index = EQUIP_START_INDEX + i - 1
      self.view.widgets["node_equipRoleFrameEquipGrid" .. i]:setCustomData(grid_index)
      self:BindGridEvent(self.view.widgets["node_equipRoleFrameEquipGrid" .. i])
    end
  else
    for i = 1, self.define.EquipMaxNum do
      GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets["node_equipRoleFrameEquipGrid" .. i], UIEventType_Click, function(obj, context)
        if self.Node_equipRoleFrameEquipGridClick_Mobile then
          self:Node_equipRoleFrameEquipGridClick_Mobile(obj, context, i)
        end
      end)
    end
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_avatorBtn, UIEventType_Click, function(obj, context)
    if self.Btn_avatorBtnClick then
      self:Btn_avatorBtnClick(obj, context)
    end
  end, true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_geniusBtn, UIEventType_Click, function(obj, context)
    if self.Btn_geniusBtnClick then
      self:Btn_geniusBtnClick(obj, context)
    end
  end, true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_armor, UIEventType_Click, function(obj, context)
    if self.Btn_armorClick then
      self:Btn_armorClick(obj, context)
    end
  end, true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_armorTips, UIEventType_Click, function(obj, context)
    if self.Btn_armorTipsClick then
      self:Btn_armorTipsClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.node_backpackBtn_CategoryBtn, UIEventType_Click, function(obj, context)
    if self.Node_backpackBtn_CategoryBtnClick then
      self:Node_backpackBtn_CategoryBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.node_backpackBtn_SortBtn, UIEventType_Click, function(obj, context)
    if self.Node_backpackBtn_SortBtnClick then
      self:Node_backpackBtn_SortBtnClick(obj, context)
    end
  end, true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.node_backpackList_backpack, UIEventType_ClickItem, function(obj, context)
    if GetClientInfo():isPC() then
      if self.Node_backpackList_backpackClickItem then
        self:Node_backpackList_backpackClickItem(obj, context, false)
      end
    elseif self.Node_backpackList_backpackClickItem_Mobile then
      self:Node_backpackList_backpackClickItem_Mobile(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.node_backpackList_backpack, UIEventType_RightClickItem, function(obj, context)
    if GetClientInfo():isPC() and self.Node_backpackList_backpackClickItem then
      self:Node_backpackList_backpackClickItem(obj, context, true)
    end
  end)
  GetInst("MiniUIComponents"):clearCallback(self.view.widgets.node_backpackList_backpack, "GList.itemRenderer")
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.node_backpackList_backpack, "GList.itemRenderer", function(comp, idx, obj)
    if self.Node_backpackList_backpackItemRenderer then
      self:Node_backpackList_backpackItemRenderer(comp, idx, obj)
    end
  end)
  if GetClientInfo():isPC() then
    for i = 1, self.define.ShortcutMaxNum do
      GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets["node_shortcutRoleFrameShortcutGrid" .. i], UIEventType_Click, function(obj, context)
        if self.Node_shortcutRoleFrameShortcutGridClick then
          self:Node_shortcutRoleFrameShortcutGridClick(obj, context, i, false)
        end
      end)
      GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets["node_shortcutRoleFrameShortcutGrid" .. i], UIEventType_RightClick, function(obj, context)
        if self.Node_shortcutRoleFrameShortcutGridClick then
          self:Node_shortcutRoleFrameShortcutGridClick(obj, context, i, true)
        end
      end)
      local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
      self.view.widgets["node_shortcutRoleFrameShortcutGrid" .. i]:setCustomData(grid_index)
      self:BindGridEvent(self.view.widgets["node_shortcutRoleFrameShortcutGrid" .. i])
    end
  else
    for i = 1, self.define.ShortcutMaxNum do
      local grid = self.view.widgets["node_shortcutRoleFrameShortcutGrid" .. i]
      GetInst("MiniUIEventDispatcher"):addEventListener(grid, UIEventType_Click, function(obj, context)
        if self.Node_shortcutRoleFrameShortcutGridClick_Mobile then
          self:Node_shortcutRoleFrameShortcutGridClick_Mobile(obj, context, i)
        end
      end)
      if grid.touchBeginKey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(grid, grid.touchBeginKey)
      end
      grid.touchBeginKey = GetInst("MiniUIEventDispatcher"):addEventListener(grid, UIEventType_TouchBegin, function(obj, context)
        if self.mouseDownscheduler then
          GetInst("MiniUIScheduler"):unreg(self.mouseDownscheduler)
          self.mouseDownscheduler = nil
        end
        self.mouseDownscheduler = GetInst("MiniUIScheduler"):regPrivate(self.view.widgets.node_shortcut, function()
          self:LongPressShortcutGrid(grid, i)
        end, 0.6, 0, nil, false)
      end)
      if grid.touchEndKey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(grid, grid.touchEndKey)
      end
      grid.touchEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(grid, UIEventType_TouchEnd, function(obj, context)
        if self.mouseDownscheduler then
          GetInst("MiniUIScheduler"):unreg(self.mouseDownscheduler)
          self.mouseDownscheduler = nil
        end
      end)
    end
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.node_categoryFrame_ghelp, UIEventType_Click, function(obj, context)
    if self.Node_categoryFrame_ghelp_Click then
      self:Node_categoryFrame_ghelp_Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.node_categoryFrameList_type, UIEventType_ClickItem, function(obj, context)
    if self.Node_categoryFrameList_typeClickItem then
      self:Node_categoryFrameList_typeClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):clearCallback(self.view.widgets.node_categoryFrameList_type, "GList.itemRenderer")
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.node_categoryFrameList_type, "GList.itemRenderer", function(comp, idx, obj)
    if self.Node_categoryFrameList_typeItemRenderer then
      self:Node_categoryFrameList_typeItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_paintGrid, UIEventType_Click, function(obj, context)
    if self.Btn_paintGridClick then
      self:Btn_paintGridClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_createBackPackBtn, UIEventType_Click, function(obj, context)
    if self.Btn_createBackPackBtnClick then
      self:Btn_createBackPackBtnClick(obj, context)
    end
  end)
  for i = 1, self.define.BaseAttrGroupMaxNum do
    for j = 1, self.define.BaseAttrGroupItemMaxNum do
      GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets["node_baseAttrNode_Group" .. i .. "Btn_item" .. j], UIEventType_Click, function(obj, context)
        if self.Node_baseAttrNode_GroupBtn_itemClick then
          self:Node_baseAttrNode_GroupBtn_itemClick(obj, context, i, j)
        end
      end)
    end
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_note, UIEventType_Click, function(obj, context)
    if self.view.widgets.starNoteFrame:isVisible() == true then
      self.view.widgets.starNoteFrame:setVisible(false)
    else
      self.view.widgets.starNoteFrame:setVisible(true)
      self:showStarNoteFrame(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_remove_punish, UIEventType_Click, function(obj, context)
    self:RemoveStarPunish(obj, context)
  end)
  self.LostFocus = SubscribeGameEvent(nil, GameEventType.LostFocus, function(context)
    if GetInst("MiniUIManager"):IsShown("RoleFrameAutoGen") and self.view.widgets.starNoteFrame:isVisible() == true then
      self.view.widgets.starNoteFrame:setVisible(false)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_bg, UIEventType_Click, function(obj, context)
    if GetInst("MiniUIManager"):IsShown("RoleFrameAutoGen") and self.view.widgets.starNoteFrame:isVisible() == true then
      self.view.widgets.starNoteFrame:setVisible(false)
    end
  end)
end

function RoleFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.title_top_title = self.root:getChildByPath("title_top.title")
  self.widgets.title_topBtn_close = self.root:getChildByPath("title_top.btn_close")
  self.widgets.node_equip = self.root:getChild("node_equip")
  for i = 1, self.define.EquipMaxNum do
    self.widgets["node_equipRoleFrameEquipGrid" .. i] = self.root:getChildByPath("node_equip.RoleFrameEquipGrid" .. i)
  end
  self.widgets.node_shortcut = self.root:getChild("node_shortcut")
  for i = 1, self.define.ShortcutMaxNum do
    self.widgets["node_shortcutRoleFrameShortcutGrid" .. i] = self.root:getChildByPath("node_shortcut.RoleFrameShortcutGrid" .. i)
  end
  self.widgets.btn_paintGrid = self.root:getChild("btn_paintGrid")
  self.widgets.btn_paintGrid_icon = self.widgets.btn_paintGrid:getChild("icon")
  self.widgets.btn_paintGrid_redPoint = self.widgets.btn_paintGrid:getChild("img_RedTag")
  self.widgets.btn_paintGrid_check = self.widgets.btn_paintGrid:getChild("img_Check")
  self.widgets.btn_createBackPackBtn = self.root:getChild("btn_createBackPackBtn")
  self.widgets.ld_equipActorView = self.root:getChild("ld_equipActorView")
  self.widgets.ld_bkgEffect = self.root:getChild("ld_bkgEffect")
  self.widgets.ld_touchView = self.root:getChild("ld_touchView")
  self.widgets.icon_vipIcon1 = self.root:getChild("icon_vipIcon1")
  self.widgets.icon_vipIcon2 = self.root:getChild("icon_vipIcon2")
  self.widgets.lbl_name = self.root:getChild("lbl_name")
  self.widgets.node_star = self.root:getChild("node_star")
  self.widgets.node_star_img_starBkg = self.widgets.node_star:getChild("img_starBkg")
  self.widgets.node_star_prog_starNumPro = self.widgets.node_star:getChild("prog_starNumPro")
  self.widgets.node_star_lbl_starNum = self.widgets.node_star:getChild("lbl_starNum")
  self.widgets.btn_avatorBtn = self.root:getChild("btn_avatorBtn")
  self.widgets.btn_geniusBtn = self.root:getChild("btn_geniusBtn")
  self.widgets.btn_armor = self.root:getChild("btn_armor")
  self.widgets.btn_armorTips = self.root:getChild("btn_armorTips")
  self.widgets.node_backpackBtn_CategoryBtn = self.root:getChildByPath("node_backpack.btn_CategoryBtn")
  self.widgets.node_backpackBtn_CategoryBtnTitle = self.widgets.node_backpackBtn_CategoryBtn:getChild("title")
  self.widgets.node_backpackBtn_CategoryBtnArrow = self.widgets.node_backpackBtn_CategoryBtn:getChild("img_Arrow")
  self.widgets.node_backpackBtn_SortBtn = self.root:getChildByPath("node_backpack.btn_SortBtn")
  self.widgets.node_backpackList_backpack = self.root:getChildByPath("node_backpack.list_backpack")
  self.widgets.node_categoryFrame = self.root:getChild("node_categoryFrame")
  self.widgets.node_categoryFrame_ghelp = self.widgets.node_categoryFrame:getChild("ghelp")
  self.widgets.node_categoryFrameList_type = self.widgets.node_categoryFrame:getChild("list_type")
  self.widgets.node_baseAttr = self.root:getChild("node_baseAttr")
  self.widgets.node_baseAttr_imgBkg = self.root:getChildByPath("node_baseAttr.img_bkg")
  for i = 1, self.define.BaseAttrGroupMaxNum do
    self.widgets["node_baseAttr_node_Group" .. i] = self.widgets.node_baseAttr:getChild("node_Group" .. i)
    self.widgets["node_baseAttr_node_Group" .. i .. "_ghelper"] = self.widgets["node_baseAttr_node_Group" .. i]:getChild("g_helper")
    self.widgets["node_baseAttr_node_Group" .. i .. "_title"] = self.widgets["node_baseAttr_node_Group" .. i]:getChild("title")
    for j = 1, self.define.BaseAttrGroupItemMaxNum do
      self.widgets["node_baseAttrNode_Group" .. i .. "Btn_item" .. j] = self.widgets["node_baseAttr_node_Group" .. i]:getChild("btn_item" .. j)
    end
  end
  self.widgets.node_DetailFrame = self.widgets.node_baseAttr:getChild("node_DetailFrame")
  self.widgets.node_DetailFrame_title = self.widgets.node_DetailFrame:getChild("title")
  for i = 1, self.define.BaseAttrDetailItemMaxNum do
    self.widgets["node_baseAttrNode_DetailFrameBtn_Item" .. i] = self.widgets.node_DetailFrame:getChild("btn_Item" .. i)
  end
  self.widgets.frame_StarPunishClock = self.root:getChild("StarPunishClockFrame")
  self.widgets.frame_StarPunishClock:setVisible(false)
  self.widgets.text_starTime = self.widgets.frame_StarPunishClock:getChild("text_time")
  self.widgets.btn_note = self.widgets.frame_StarPunishClock:getChild("btn_note")
  self.widgets.starNoteFrame = self.widgets.frame_StarPunishClock:getChild("noteFrame")
  self.widgets.richtext_note = self.widgets.starNoteFrame:getChild("richtext_note")
  self.widgets.btn_remove_punish = self.widgets.starNoteFrame:getChild("btn_remove_punish")
  self.widgets.text_remove = self.widgets.btn_remove_punish:getChild("text_remove")
  self.widgets.btn_bg = self.widgets.starNoteFrame:getChild("btn_bg")
end

return RoleFrameAutoGen
