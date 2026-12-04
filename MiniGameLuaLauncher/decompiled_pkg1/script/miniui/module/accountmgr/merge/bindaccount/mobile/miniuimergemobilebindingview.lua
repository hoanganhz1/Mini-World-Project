local MiniUIMergeMobileBindingView = Class("MiniUIMergeMobileBindingView")

function MiniUIMergeMobileBindingView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.btn_close = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_return = self.rootNode:getChildByPath("frame.btn_return")
  self.btn_area = self.rootNode:getChildByPath("n26")
  self.loader_area_step1 = self.btn_area:getChildByPath("loader_area")
  self.loader_area_step1:setVisible(false)
  self.popup_area = self.rootNode:getChildByPath("popup_area")
  self.list = self.popup_area:getChildByPath("list")
  self.popup_area = tolua.cast(self.popup_area, "miniui.PopupMenu")
  self.controller_c1 = self.rootNode:getController("c1")
  self.controller_c1:setSelectedIndex(0)
  self.enable_display_area = false
  self.text_area_code = self.rootNode:getChildByPath("n26.n8")
  self.input_mobile = self.rootNode:getChildByPath("input_1")
  self.btn_next = self.rootNode:getChildByPath("btn_next")
  self.text_area_code_2 = self.rootNode:getChildByPath("n35")
  self.text_area_code_2:setVisible(false)
  self.text_mobile = self.rootNode:getChildByPath("n23")
  self.loader_area_step2 = self.rootNode:getChildByPath("loader_area_2")
  self.loader_area_step2:setVisible(false)
  self.input_code = self.rootNode:getChildByPath("input_2")
  self.btn_get_code = self.rootNode:getChildByPath("n21")
  self.btn_get_code:setTitle(GetS(3430))
  self.btn_agree = self.rootNode:getChildByPath("btn_bind")
  self.enable_save_input = false
  self.controller_bind = self.rootNode:getController("bind")
  self.controller_bind:setSelectedIndex(0)
  self:registerEventCallbacks()
end

function MiniUIMergeMobileBindingView:init(param)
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
    local item = self.list:addItemFromPool("ui://accountmgr/base/drop_login_area")
    item:setName("area_" .. tostring(i))
    item.areaIdx = i
    GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
      self.list:setSelectedIndex(item.areaIdx)
      self:selectArea(item.areaIdx)
      self:displayAreaList()
    end)
    local flag = item:getChild("icon")
    flag:setURL(v.FlagUrl)
    local desc = item:getChild("title")
    desc:setText(v.AreaName .. " +" .. tostring(v.AreaCode))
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
  self.is_bind_view = self.owner.model:IsGotoBind()
  if not self.is_bind_view then
    self.controller_bind:setSelectedIndex(2)
    self:displayByStep(2)
  else
    self.controller_bind:setSelectedIndex(0)
  end
end

function MiniUIMergeMobileBindingView:setBtnCoolDown(isCool)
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
      r = 246,
      g = 148,
      b = 32
    })
    self.btn_get_code:setTitle(GetS(3430))
  end
end

function MiniUIMergeMobileBindingView:setCoolDownTime(time)
  self.btn_get_code:setTitle(GetS(3418) .. "(" .. time .. ")")
end

function MiniUIMergeMobileBindingView:displayAreaList()
  self.controller_c1:setSelectedIndex(self.enable_display_area and 1 or 0)
  if self.enable_display_area then
    self.enable_display_area = false
  else
    self.enable_display_area = true
  end
end

function MiniUIMergeMobileBindingView:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_close, UIEventType_Click, function(obj, context)
    self.owner:onClosePanel()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_return, UIEventType_Click, function(obj, context)
    self.owner:onPrevStep()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_next, UIEventType_Click, function(obj, context)
    self.owner:onNextStep()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.input_mobile, UIEventType_GainFocus, function(obj, context)
    self.enable_save_input = true
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.input_mobile, UIEventType_LostFocus, function(obj, context)
    if self.enable_save_input then
      self.owner:inputMobileNumber(self.input_mobile:getText())
    end
    self.enable_save_input = false
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.input_code, UIEventType_GainFocus, function(obj, context)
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
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_agree, UIEventType_Click, function(obj, context)
    self.owner:onConfirm()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_area, UIEventType_Click, function(obj, context)
    self:displayAreaList(self.enable_display_area)
  end)
end

function MiniUIMergeMobileBindingView:selectArea(idx)
  local info_arr = self.owner:getAreaInfoArr()
  local info = info_arr[idx]
  if info then
    self.text_area_code:setText(info.CountryCode .. "(+" .. info.AreaCode .. ")")
    self.loader_area_step1:setURL(info.FlagUrl)
    self.loader_area_step2:setURL(info.FlagUrl)
    self.owner:inputArea(info.AreaCode)
  else
    print("\230\156\170\229\174\154\228\185\137\229\155\189\229\174\182\230\136\150\229\156\176\229\140\186")
    self.text_area_code:setText(GetTextByID(14517, "\233\128\137\230\139\169"))
  end
end

function MiniUIMergeMobileBindingView:displayByStep(step)
  self.controller_bind:setSelectedIndex(step)
  if step == 1 or step == 2 then
    local mobile = self.owner.model:getMobileNumber()
    local code = self.owner.model:getAreaCode()
    local display_info = mobile
    if code and code ~= "" then
      display_info = "(+" .. code .. ")  " .. mobile
    end
    self.text_mobile:setText(display_info)
  end
end
