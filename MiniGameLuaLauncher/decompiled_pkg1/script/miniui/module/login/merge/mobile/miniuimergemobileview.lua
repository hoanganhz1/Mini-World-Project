local MiniUIMergeMobileView = Class("MiniUIMergeMobileView")

function MiniUIMergeMobileView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.btn_close = self.rootNode:getChildByPath("n27.n5")
  self.btn_return = self.rootNode:getChildByPath("n27.n6")
  self.input_mobile = self.rootNode:getChild("input_mobile")
  self.input_code = self.rootNode:getChild("input_code")
  self.btn_get_code = self.rootNode:getChild("btn_conde")
  self.btn_get_code:setTitle(GetS(3430))
  self.btn_agree = self.rootNode:getChild("btn_confirm")
  self.text_title = self.rootNode:getChild("text_title")
  self.btn_area = self.rootNode:getChild("btn_area")
  self.img_select_area = self.btn_area:getChild("n5")
  self.img_select_area:setVisible(false)
  self.popup_area = self.rootNode:getChild("popup_area")
  self.list = self.popup_area:getChild("list")
  self.popup_area = tolua.cast(self.popup_area, "miniui.PopupMenu")
  self.controller_c1 = self.rootNode:getController("c1")
  self.enable_save_input = false
  self.enable_display_area = false
  self.text_area_code = self.rootNode:getChildByPath("btn_area.n8")
  self:registerEventCallbacks()
  self.controller_c1:setSelectedIndex(self.enable_display_area and 1 or 0)
  if NeedResizeFontByLanguage() then
    self.input_mobile:setFontSize(16)
  else
    self.input_mobile:setFontSize(20)
  end
end

function MiniUIMergeMobileView:init(param)
  if self.btn_close then
    if param and param.closeCan == false then
      self.btn_close:setVisible(false)
    else
      self.btn_close:setVisible(true)
    end
  end
  self.btn_get_code:setTitle(GetS(3430))
  local cur_area_idx = -1
  local default_idx = -1
  for i, v in ipairs(self.owner:getAreaInfoArr()) do
    local item = self.list:addItemFromPool("ui://login/drop_login_area")
    item:setName("area_" .. tostring(i))
    item.areaIdx = i
    GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
      self.list:setSelectedIndex(item.areaIdx)
      self:selectArea(item.areaIdx)
      self:displayAreaList()
    end)
    local flag = item:getChild("icon")
    flag:setVisible(false)
    flag:setURL(v.FlagUrl)
    local desc = item:getChild("title")
    local name = v.AreaName .. " +" .. tostring(v.AreaCode)
    DebugMergePrint("[MiniUIMergeMobileView]name=", name)
    desc:setText(name)
    if v.Area == self.owner.model:getArea() then
      cur_area_idx = i
    end
    if v.Area == "AR" then
      default_idx = i
    end
  end
  local select_idx = 1
  if 0 < cur_area_idx then
    select_idx = cur_area_idx
  elseif 0 < default_idx then
    select_idx = default_idx
  end
  self:selectArea(select_idx)
  self.enable_display_area = true
end

function MiniUIMergeMobileView:setBtnCoolDown(isCool)
  if isCool then
    self.btn_get_code:setTouchable(false)
    self.btn_get_code:getChild("n0"):setGrayed(true)
    self.btn_get_code:getChild("title"):setColor({
      r = 180,
      g = 180,
      b = 180
    })
  else
    self.btn_get_code:setTouchable(true)
    self.btn_get_code:getChild("n0"):setGrayed(false)
    self.btn_get_code:getChild("title"):setColor({
      r = 59,
      g = 122,
      b = 154
    })
    self.btn_get_code:setTitle(GetS(3430))
  end
end

function MiniUIMergeMobileView:setCoolDownTime(time)
  self.btn_get_code:setTitle(GetS(3418) .. "(" .. time .. ")")
end

function MiniUIMergeMobileView:displayAreaList()
  self.controller_c1:setSelectedIndex(self.enable_display_area and 1 or 0)
  if self.enable_display_area then
    self.enable_display_area = false
  else
    self.enable_display_area = true
  end
end

function MiniUIMergeMobileView:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_close, UIEventType_Click, function(obj, context)
    self.owner:onClickButtonClose()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_return, UIEventType_Click, function(obj, context)
    self.owner:onBtnReturnClick()
    self.owner:reportMobileStandData("Back", "click")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.input_mobile, UIEventType_GainFocus, function(obj, context)
    self.enable_save_input = true
    self.owner:reportMobileStandData("PhoneNumInput", "click")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.input_mobile, UIEventType_LostFocus, function(obj, context)
    if self.enable_save_input then
      self.owner:inputMobileNumber(self.input_mobile:getText())
    end
    self.enable_save_input = false
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.input_code, UIEventType_GainFocus, function(obj, context)
    self.owner:reportMobileStandData("VeriCodeInput", "click")
    self.enable_save_input = true
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.input_code, UIEventType_LostFocus, function(obj, context)
    if self.enable_save_input then
      self.owner:inputVerCode(self.input_code:getText())
    end
    self.enable_save_input = false
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_get_code, UIEventType_Click, function(obj, context)
    self.owner:onClickGetCode()
    self.owner:reportMobileStandData("VeriCodeSend", "click")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_agree, UIEventType_Click, function(obj, context)
    self.owner:onClickAgree()
    self.owner:reportMobileStandData("Login", "click")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_area, UIEventType_Click, function(obj, context)
    self:displayAreaList(self.enable_display_area)
  end)
end

function MiniUIMergeMobileView:selectArea(idx)
  local info_arr = self.owner:getAreaInfoArr()
  local info = info_arr[idx]
  if info then
    self.text_area_code:setText(info.CountryCode .. "(+" .. info.AreaCode .. ")")
    self.img_select_area:setURL(info.FlagUrl)
    self.owner:inputArea(info.AreaCode)
  else
    print("\230\156\170\229\174\154\228\185\137\229\155\189\229\174\182\230\136\150\229\156\176\229\140\186")
    self.text_area_code:setText(GetTextByID(14517, "\233\128\137\230\139\169"))
  end
end
