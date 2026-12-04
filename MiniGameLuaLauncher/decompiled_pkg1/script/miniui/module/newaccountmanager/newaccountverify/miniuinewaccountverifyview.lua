local MiniUINewAccountVerifyView = Class("MiniUINewAccountVerifyView")

function MiniUINewAccountVerifyView:onLoad()
  if not self.rootNode then
    return
  end
  self.c1Controller = self.rootNode:getController("c1")
  self.closeBtn = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_return = self.rootNode:getChildByPath("frame.btn_return")
  self.bt_send_code = self.rootNode:getChildByPath("n11")
  self.bt_sure = self.rootNode:getChildByPath("btn_o")
  self.txt_complain = self.rootNode:getChildByPath("n15")
  self.bt_complain = self.rootNode:getChildByPath("n16")
  self.txt_title = nil
  self.bt_switch = nil
  self.txt_switch = self.rootNode:getChildByPath("n17")
  self.input_code = nil
  self.txt_content_number = nil
  self.title_content = nil
end

function MiniUINewAccountVerifyView:init(param)
  self:updateVerifyView(param)
end

function MiniUINewAccountVerifyView:updateVerifyView(data)
  if not data or not data.type then
    return
  end
  self:updateVerifyLayout(data)
  self:resetView(data)
  self:updateVerifyContent(data)
  self:updateBackBtVisible(data)
  self:setComplainVisible(data.status.complainStatus)
end

function MiniUINewAccountVerifyView:resetView(data)
  if data.type == NewAccountHelper.ACCOUNT_TAG_PHONE then
    self.txt_title = self.rootNode:getChildByPath("title1")
    self.input_code = self.rootNode:getChildByPath("input_1")
    self.bt_switch = self.rootNode:getChildByPath("n18")
    self.txt_content_number = self.rootNode:getChildByPath("text_moblie")
    self.title_content = self.rootNode:getChildByPath("title_moblie")
  elseif data.type == NewAccountHelper.ACCOUNT_TAG_EMAIL then
    self.txt_title = self.rootNode:getChildByPath("title2")
    self.input_code = self.rootNode:getChildByPath("input_2")
    self.bt_switch = self.rootNode:getChildByPath("n22")
    self.txt_content_number = self.rootNode:getChildByPath("text_email")
    self.title_content = self.rootNode:getChildByPath("title_email")
  end
  if self.input_code then
    self.input_code:setText("")
  end
  if data.bSwitch then
    self.bt_switch:setVisible(true)
    self.txt_switch:setVisible(true)
  else
    self.bt_switch:setVisible(false)
    self.txt_switch:setVisible(false)
  end
  self.bt_send_code:setTitle(GetS(3417))
  self:setBtnCoolDownStatus(false)
end

function MiniUINewAccountVerifyView:updateVerifyLayout(data)
  if data.type == NewAccountHelper.ACCOUNT_TAG_PHONE then
    self.c1Controller:setSelectedIndex(0)
  elseif data.type == NewAccountHelper.ACCOUNT_TAG_EMAIL then
    self.c1Controller:setSelectedIndex(1)
  end
end

function MiniUINewAccountVerifyView:updateVerifyContent(data)
  local type1Desc, type2Desc = NewAccountHelper:GetPhoneEmailDesc(data.type)
  if self.txt_title and data.contents.title then
    self.txt_title:setText(string.format(data.contents.title, type1Desc or ""))
  end
  if self.title_content and data.contents.desc then
    local text, _ = string.gsub(data.contents.desc, "%%s", type1Desc or "", 5)
    self.title_content:setText(text)
  end
  if self.input_code and data.contents.codeInputHint then
    self.input_code:setPrompt(string.format(data.contents.codeInputHint, type1Desc or ""))
  end
  if self.bt_switch and data.contents.title then
    self.bt_switch:setTitle(string.format(data.contents.title, type2Desc or ""))
  end
  if self.txt_content_number then
    if data.numberEncrypts[data.type] then
      self.txt_content_number:setText(data.numberEncrypts[data.type])
    elseif data.numbers[data.type] then
      self.txt_content_number:setText(data.numbers[data.type])
    end
  end
end

function MiniUINewAccountVerifyView:getVerifyCode()
  local verifyCode = ""
  if self.input_code then
    verifyCode = self.input_code:getText()
  end
  return verifyCode
end

function MiniUINewAccountVerifyView:setBtnCoolDownStatus(isCool)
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

function MiniUINewAccountVerifyView:setCoolDownTime(time)
  self.bt_send_code:setTitle(GetS(3418) .. "(" .. time .. ")")
end

function MiniUINewAccountVerifyView:updateBackBtVisible(data)
  if data.back then
    self.btn_return:setVisible(true)
  else
    self.btn_return:setVisible(false)
  end
end

function MiniUINewAccountVerifyView:setComplainVisible(bVisible)
  self.txt_complain:setVisible(bVisible or false)
  self.bt_complain:setVisible(bVisible or false)
end
