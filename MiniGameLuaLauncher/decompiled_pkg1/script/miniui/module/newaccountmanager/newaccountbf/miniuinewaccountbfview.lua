local MiniUINewAccountBFView = Class("MiniUINewAccountBFView")

function MiniUINewAccountBFView:onLoad()
  if not self.rootNode then
    return
  end
  self.c1Controller = self.rootNode:getController("c1")
  self.closeBtn = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_return = self.rootNode:getChildByPath("frame.btn_return")
  self.bt_send_code = self.rootNode:getChildByPath("n11")
  self.bt_next = self.rootNode:getChildByPath("btn_o")
  self.txt_complain = self.rootNode:getChildByPath("n15")
  self.bt_complain = self.rootNode:getChildByPath("n16")
  self.bt_switch = nil
  self.input_number = nil
  self.input_code = nil
  self.txt_title = nil
end

function MiniUINewAccountBFView:init(param)
  self:updateFindView(param)
end

function MiniUINewAccountBFView:updateFindView(data)
  if not (data and data.type) or not data.feature then
    return
  end
  self:updateFindLayout(data)
  self:resetView(data)
  self:updateFeaureText(data)
  self:updateSwitchVisible(data)
  self:setComplainVisible(data.status.complainStatus)
end

function MiniUINewAccountBFView:resetView(data)
  if data.type == NewAccountHelper.ACCOUNT_TAG_PHONE then
    self.txt_title = self.rootNode:getChildByPath("title1")
    self.input_code = self.rootNode:getChildByPath("input_3")
    self.bt_switch = self.rootNode:getChildByPath("n18")
    self.input_number = self.rootNode:getChildByPath("input_1")
  elseif data.type == NewAccountHelper.ACCOUNT_TAG_EMAIL then
    self.txt_title = self.rootNode:getChildByPath("title2")
    self.input_code = self.rootNode:getChildByPath("input_4")
    self.bt_switch = self.rootNode:getChildByPath("n22")
    self.input_number = self.rootNode:getChildByPath("input_2")
  end
  if self.input_code then
    self.input_code:setText("")
  end
  if self.input_number then
    self.input_number:setText("")
  end
  self.bt_send_code:setTitle(GetS(3417))
  self:setBtnCoolDownStatus(false)
end

function MiniUINewAccountBFView:updateFeaureText(data)
  local type1Desc, type2Desc = NewAccountHelper:GetPhoneEmailDesc(data.type)
  if self.txt_title and data.contents.title then
    self.txt_title:setText(string.format(data.contents.title, type1Desc or ""))
  end
  if self.input_number and data.contents.numberInputHint then
    self.input_number:setPrompt(string.format(data.contents.numberInputHint, type1Desc or ""))
  end
  if self.input_code and data.contents.codeInputHint then
    self.input_code:setPrompt(string.format(data.contents.codeInputHint, type1Desc or ""))
  end
  if self.bt_switch and data.contents.title then
    self.bt_switch:setTitle(string.format(data.contents.title, type2Desc or ""))
  end
end

function MiniUINewAccountBFView:updateSwitchVisible(data)
  local function setVisible(name, bVisible)
    local child = self.rootNode:getChildByPath(name)
    
    if child then
      child:setVisible(bVisible)
    end
  end
  
  if data.feature == NewAccountHelper.FEATURE_FIND then
    setVisible("n15", true)
    setVisible("n16", true)
  else
    setVisible("n15", false)
    setVisible("n16", false)
  end
  if data.feature ~= NewAccountHelper.FEATURE_FIND then
    setVisible("n17", false)
    if self.bt_switch then
      self.bt_switch:setVisible(false)
    end
  else
    setVisible("n17", true)
    if self.bt_switch then
      self.bt_switch:setVisible(true)
    end
  end
end

function MiniUINewAccountBFView:updateFindLayout(data)
  if data.type == NewAccountHelper.ACCOUNT_TAG_PHONE then
    self.c1Controller:setSelectedIndex(0)
  elseif data.type == NewAccountHelper.ACCOUNT_TAG_EMAIL then
    self.c1Controller:setSelectedIndex(1)
  end
end

function MiniUINewAccountBFView:getBFVerifyCode()
  local verifyCode = ""
  if self.input_code then
    verifyCode = self.input_code:getText()
  end
  return verifyCode
end

function MiniUINewAccountBFView:getBFVerifyNumber()
  local verifyNumber = ""
  if self.input_number then
    verifyNumber = self.input_number:getText()
  end
  return verifyNumber
end

function MiniUINewAccountBFView:setBtnCoolDownStatus(isCool)
  if isCool then
    self.bt_send_code:setTouchable(false)
    self.bt_send_code:getChild("n0"):setGrayed(true)
    self.bt_send_code:getChild("title"):setColor({
      r = 180,
      g = 180,
      b = 180
    })
  else
    self.bt_send_code:setTouchable(true)
    self.bt_send_code:getChild("n0"):setGrayed(false)
    self.bt_send_code:getChild("title"):setColor({
      r = 246,
      g = 148,
      b = 32
    })
    self.bt_send_code:setTitle(GetS(3417))
  end
end

function MiniUINewAccountBFView:setCoolDownTime(time)
  self.bt_send_code:setTitle(GetS(3418) .. "(" .. time .. ")")
end

function MiniUINewAccountBFView:setComplainVisible(bVisible)
  self.txt_complain:setVisible(bVisible or false)
  self.bt_complain:setVisible(bVisible or false)
end
