local ItemProcessingFrameAutoGen = ClassEx("ItemProcessingFrameAutoGen", ClassList.MiniUICommonNodeClass)
local ItemProcessingFrameCtrl, ItemProcessingFrameModel, ItemProcessingFrameView = GetInst("MiniUIManager"):GetMVC("ItemProcessingFrameAutoGen")

function ItemProcessingFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ItemProcessingFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl.AllItem = nil
    self.ctrl.CanMakeItem = nil
    self.ctrl.ItemMakeData = nil
    self.ctrl.ClickItemIdx = -1
    self.ctrl.ItemList = {}
    self.ctrl.allBtnName = {}
    self.ctrl.lackName = nil
    self.ctrl.makeNum = 1
    self.ctrl.MainListObj = {}
    self.ctrl.backPackChange = nil
    self.ctrl:CheckItemCanMake()
    self.ctrl:RegisterUIEvents()
    self.ctrl:InitView()
    self.ctrl:InitRoll()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function ItemProcessingFrameAutoGen:onShow()
  self.ctrl.view.root:SetFrameStrata(FS_MEDIUM)
  self.ctrl.view.root:SetFrameLevel(501)
  self:setOperateUI(true)
end

function ItemProcessingFrameAutoGen:onHide()
  if self.schId then
    GetInst("MiniUIScheduler"):unreg(self.schId)
    self.schId = nil
  end
  GetInst("MiniUIManager"):CloseUI("ItemProcessingFrameAutoGen")
  RoleAttrFrameCloseBtn_OnClick()
  if self.ctrl.backPackChange ~= nil then
    UnsubscribeGameEvent(nil, GameEventType.BackPackChange, self.ctrl.backPackChange)
  end
  self.ctrl.backPackChange = nil
  self:setOperateUI(false)
end

function ItemProcessingFrameAutoGen:onRemove()
  if self.schId then
    GetInst("MiniUIScheduler"):unreg(self.schId)
    self.schId = nil
  end
  self:setOperateUI(false)
  if self.ctrl.backPackChange ~= nil then
    UnsubscribeGameEvent(nil, GameEventType.BackPackChange, self.ctrl.backPackChange)
  end
  self.ctrl.backPackChange = nil
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ItemProcessingFrameCtrl:RegisterUIEvents()
  if isAbroadEvn() then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_wiki, UIEventType_Click, function(obj, context)
      OpenWiki(WikiConfigEnum.ComposePopup)
    end)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainMainlist_01, UIEventType_ClickItem, function(obj, context)
    self:mainListClickItem(obj, context)
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mainMainlist_01, "GList.itemRenderer", function(comp, idx, obj)
    table.insert(self.MainListObj, obj)
    self:RenderMainlist(idx, obj)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainNum_controllerBtn_less, UIEventType_Click, function(obj, context)
    self:onMakeNumClick(obj, context, 0)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainNum_controllerBtn_max, UIEventType_Click, function(obj, context)
    self:onMakeNumClick(obj, context, 2)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainNum_controllerBtn_more, UIEventType_Click, function(obj, context)
    self:onMakeNumClick(obj, context, 1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainBtn_comp, UIEventType_Click, function(obj, context)
    self:onMakeBtnClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.schId then
      GetInst("MiniUIScheduler"):unreg(self.schId)
      self.schId = nil
    end
    GetInst("MiniUIManager"):CloseUI("ItemProcessingFrameAutoGen")
    RoleAttrFrameCloseBtn_OnClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.inputtext, UIEventType_LostFocus, function(obj, context)
    self:onInputTextExit(obj, context)
  end, true)
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.view.root, "GE_BACKPACK_CHANGE", function(obj, eventName)
    self:CheckItemCanMake()
    if self.MainListObj then
      for i = 1, #self.MainListObj do
        self:RenderMainlist(i - 1, self.MainListObj[i])
      end
    end
  end)
  self.backPackChange = SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    self:CheckItemCanMake()
    if self.MainListObj then
      for i = 1, #self.MainListObj do
        self:RenderMainlist(i - 1, self.MainListObj[i])
      end
    end
    if self.CanMakeItem[self.ClickItemIdx + 1] and self.CanMakeItem[self.ClickItemIdx + 1].resultID then
      local itemid = self.CanMakeItem[self.ClickItemIdx + 1].resultID
      for i = 1, #self.CanMakeItem do
        if itemid == self.CanMakeItem[i].resultID then
          self:refreshClickItemDown(itemid, i - 1)
          self:refreshClickItemUp(itemid, i - 1)
          self.ClickItemIdx = i - 1
          local img_cover = self.ItemList[i]:getChild("img_cover")
          img_cover:setVisible(true)
          break
        end
      end
    end
  end)
end

function ItemProcessingFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_wiki = self.root:getChild("btn_wiki")
  self.widgets.btn_wiki:setVisible(false)
  self.widgets.mainMainlist_01 = self.root:getChildByPath("main.mainlist_01")
  self.widgets.mainNum_controllerBtn_less = self.root:getChildByPath("main.num_controller.btn_less")
  self.widgets.mainNum_controllerBtn_max = self.root:getChildByPath("main.num_controller.btn_max")
  self.widgets.mainNum_controllerBtn_more = self.root:getChildByPath("main.num_controller.btn_more")
  self.widgets.mainBtn_comp = self.root:getChildByPath("main.btn_comp")
  self.widgets.btn_close = self.root:getChildByPath("title.btn_close")
  self.widgets.mainTitle = self.root:getChildByPath("title.title")
  self.widgets.text_up = self.root:getChild("text_up")
  self.widgets.text_right = self.root:getChildByPath("main.text_right")
  self.widgets.result_name = self.root:getChildByPath("main.result_name")
  self.widgets.btn_title = self.root:getChildByPath("main.btn_comp.title")
  self.widgets.inputtext = self.root:getChildByPath("main.num_controller.inputtext")
  self.widgets.materialGrids = {
    self.root:getChildByPath("main.list_item0"),
    self.root:getChildByPath("main.list_item1"),
    self.root:getChildByPath("main.list_item2"),
    self.root:getChildByPath("main.list_item3"),
    self.root:getChildByPath("main.list_item4"),
    self.root:getChildByPath("main.list_item5")
  }
  self.widgets.item_down = self.root:getChildByPath("main.item_down")
  self.widgets.result_name = self.root:getChildByPath("main.result_name")
  self.widgets.result_desc = self.root:getChildByPath("main.result_desc.title")
end
