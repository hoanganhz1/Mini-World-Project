local MisraDiscountMallAutoGen = Class("MisraDiscountMallAutoGen", ClassList.MiniUICommonNodeClass)
local MisraDiscountMallCtrl, MisraDiscountMallModel, MisraDiscountMallView = GetInst("MiniUIManager"):GetMVC("MisraDiscountMallAutoGen")

function MisraDiscountMallAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MisraDiscountMallAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 1
end

function MisraDiscountMallAutoGen:onShow()
  self.ctrl:Refresh()
end

function MisraDiscountMallAutoGen:onHide()
  self.ctrl:Reset()
end

function MisraDiscountMallAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MisraDiscountMallCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_info, UIEventType_Click, function(obj, context)
    if self.Btn_infoClick then
      self:Btn_infoClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_again, UIEventType_Click, function(obj, context)
    if self.Btn_againClick then
      self:Btn_againClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_advert, UIEventType_Click, function(obj, context)
    if self.Btn_advertClick then
      self:Btn_advertClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_left, UIEventType_Click, function(obj, context)
    local index = self.model:getCurGroupIndex()
    index = index - 1
    if index < 1 then
      index = 1
      return
    end
    if self.Btn_changeGroupClick then
      self:Btn_changeGroupClick(obj, context, index)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_allopen, UIEventType_Click, function(obj, context)
    if self.Btn_allopenClick then
      self:Btn_allopenClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_start, UIEventType_Click, function(obj, context)
    if self.Btn_startClick then
      self:Btn_startClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_right, UIEventType_Click, function(obj, context)
    local index = self.model:getCurGroupIndex()
    index = index + 1
    local data = GetInst("DiscountMallDataManager"):getDiscountMallData()
    local length = #data.msl_data.card_group_list
    if index > length then
      index = length
      return
    end
    if self.Btn_changeGroupClick then
      self:Btn_changeGroupClick(obj, context, index)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_share, UIEventType_Click, function(obj, context)
    if self.Btn_shareClick then
      self:Btn_shareClick(obj, context)
    end
  end)
  for i = 1, self.define.skinMax do
    local boxType = self.define.boxType[i]
    self.view.widgets.box_type[i]:setSelectedIndex(boxType)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_box[i], UIEventType_Click, function(obj, context)
      local index = obj:getCustomData()
      if self.Btn_boxClick then
        self:Btn_boxClick(obj, context, index)
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_model[i], UIEventType_Click, function(obj, context)
      local index = obj:getCustomData()
      if self.Btn_modelClick then
        self:Btn_modelClick(obj, context, index)
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_buy[i], UIEventType_Click, function(obj, context)
      local index = obj:getCustomData()
      local isHave = self.view.widgets.have_controler[index]:getSelectedIndex()
      if isHave == 0 then
        if self.Btn_buyClick then
          self:Btn_buyClick(obj, context, index)
        end
      elseif self.Btn_useClick then
        self:Btn_useClick(obj, context, index)
      end
    end)
  end
end

function MisraDiscountMallView:GetHandleNodes()
  self.widgets = {}
  self.widgets.bg = self.root:getChild("loader_bg")
  self.widgets.title = self.root:getChild("title_text")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.box_doudong = self.root:getChildByPath("loader_box.n136")
  self.widgets.misla_stand = self.root:getChildByPath("loader_box.n138")
  self.widgets.misla_jump = self.root:getChildByPath("loader_box.n137")
  self.widgets.misla_text = self.root:getChildByPath("loader_box.text")
  self.widgets.btn_info = self.root:getChild("btn_prompt")
  self.widgets.btn_again = self.root:getChild("btn_again")
  self.widgets.btn_advert = self.root:getChild("btn_advert")
  self.widgets.btn_left = self.root:getChild("btn_left")
  self.widgets.btn_right = self.root:getChild("btn_right")
  self.widgets.btn_start = self.root:getChild("btn_start")
  self.widgets.btn_allopen = self.root:getChild("btn_allopen")
  self.widgets.text_timer = self.root:getChild("title_time")
  self.widgets.btn_share = self.root:getChild("btn_share")
  self.widgets.bug_tips = self.root:getChild("buy_tips")
  self.widgets.main_controller = self.root:getController("isMain")
  self.widgets.costcount = self.root:getController("costcount")
  self.widgets.finger_controller = self.root:getController("finger")
  self.widgets.again_cost = self.widgets.btn_again:getChild("text_cost")
  self.widgets.again_title = self.widgets.btn_again:getChild("title_again")
  self.widgets.again_isAdvert = self.widgets.btn_again:getController("isadvert")
  self.widgets.again_isFree = self.widgets.btn_again:getController("isfree")
  self.widgets.advert_title = self.widgets.btn_advert:getChild("title_again")
  self.widgets.advert_isAdevert = self.widgets.btn_advert:getController("isadvert")
  self.widgets.advert_isFree = self.widgets.btn_advert:getController("isfree")
  self.widgets.start_effect = self.root:getChild("ani_chuanlian")
  self.widgets.all_screen = self.root:getChild("allscreen")
  self.widgets.modelViewUIs = {}
  self.widgets.modelItem = {}
  self.widgets.btn_model = {}
  self.widgets.model_quality = {}
  self.widgets.price_color = {}
  self.widgets.btn_box = {}
  self.widgets.box_anim = {}
  self.widgets.model_anim = {}
  self.widgets.btn_buy = {}
  self.widgets.btn_buy_text = {}
  self.widgets.btn_use = {}
  self.widgets.modelName = {}
  self.widgets.skin_price = {}
  self.widgets.skin_originprice = {}
  self.widgets.skin_discount = {}
  self.widgets.skin_cost = {}
  self.widgets.skin_open_ctroller = {}
  self.widgets.box_type = {}
  self.widgets.box_color = {}
  self.widgets.have_controler = {}
  self.widgets.model_have = {}
  for i = 1, self.define.skinMax do
    local item = self.root:getChild("modelItem" .. i)
    local modelItem = item:getChild("model")
    self.widgets.modelItem[i] = modelItem
    self.widgets.btn_model[i] = modelItem:getChild("btn_model")
    self.widgets.model_anim[i] = modelItem:getTransition("moxing_chuxian")
    self.widgets.btn_model[i]:setCustomData(i)
    self.widgets.btn_box[i] = item:getChild("box")
    self.widgets.box_anim[i] = item:getChild("anim")
    self.widgets.btn_box[i]:setCustomData(i)
    self.widgets.model_quality[i] = modelItem:getController("quality")
    self.widgets.price_color[i] = modelItem:getController("color")
    self.widgets.modelViewUIs[i] = modelItem:getChild("loader_Model")
    self.widgets.modelName[i] = modelItem:getChild("title_name")
    self.widgets.skin_discount[i] = modelItem:getChild("title_tag")
    self.widgets.btn_buy[i] = modelItem:getChild("btn_buy")
    self.widgets.btn_buy[i]:setCustomData(i)
    self.widgets.btn_buy_text[i] = modelItem:getChildByPath("btn_buy.title_use")
    self.widgets.skin_price[i] = modelItem:getChildByPath("btn_buy.title_new")
    self.widgets.skin_originprice[i] = modelItem:getChildByPath("btn_buy.title_old")
    self.widgets.skin_cost[i] = modelItem:getChildByPath("btn_buy.coin")
    self.widgets.skin_open_ctroller[i] = item:getController("type")
    self.widgets.box_type[i] = self.widgets.btn_box[i]:getController("direction")
    self.widgets.box_color[i] = self.widgets.btn_box[i]:getController("color")
    self.widgets.have_controler[i] = self.widgets.btn_buy[i]:getController("ishave")
    self.widgets.model_have[i] = modelItem:getController("ishave")
  end
end
