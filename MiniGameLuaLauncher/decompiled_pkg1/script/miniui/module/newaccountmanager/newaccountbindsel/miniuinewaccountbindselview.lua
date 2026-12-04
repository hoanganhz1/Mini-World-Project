local MiniUINewAccountBindSelView = Class("MiniUINewAccountBindSelView")

function MiniUINewAccountBindSelView:onLoad()
  if not self.rootNode then
    return
  end
  self.closeBtn = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_return = self.rootNode:getChildByPath("frame.btn_return")
  self.bt_phone = self.rootNode:getChildByPath("n34")
  self.bt_email = self.rootNode:getChildByPath("n44")
  self.bt_qq = self.rootNode:getChildByPath("n54")
  self.bt_wechat = self.rootNode:getChildByPath("n74")
  self.bt_safe = self.rootNode:getChildByPath("n56")
  self.txt_phone = self.rootNode:getChildByPath("n32")
  self.txt_email = self.rootNode:getChildByPath("n42")
  self.txt_qq = self.rootNode:getChildByPath("n52")
  self.txt_wechat = self.rootNode:getChildByPath("n72")
  self.item_phone = self.bt_phone:getGroup()
  self.item_email = self.bt_email:getGroup()
  self.item_qq = self.bt_qq:getGroup()
  self.item_wechat = self.bt_wechat:getGroup()
  self.item_safe = self.bt_safe:getGroup()
end

function MiniUINewAccountBindSelView:init(param)
  self:updateView(param)
end

function MiniUINewAccountBindSelView:updateView(param)
  if not param then
    return
  end
  self:updateBindItemsView(param)
  self:updateSafeVerifyView(param.safeVerify or {})
end

function MiniUINewAccountBindSelView:updateBindItemsView(param)
  if not param.switchs or not next(param.switchs) then
    return
  end
  local bItemPhoneVisible = param.switchs[NewAccountHelper.ACCOUNT_TAG_PHONE]
  local bItemEmailVisible = param.switchs[NewAccountHelper.ACCOUNT_TAG_EMAIL]
  local bItemQQVisible = param.switchs[NewAccountHelper.ACCOUNT_TAG_QQ]
  local bItemWeChatVisible = param.switchs[NewAccountHelper.ACCOUNT_TAG_WECHAT]
  
  local function setItemVisible(item, bt, desc, bVisible, tag)
    item:setVisible(bVisible)
    if item:isVisible() then
      local cBindSwitch = false
      if tag == NewAccountHelper.ACCOUNT_TAG_PHONE or tag == NewAccountHelper.ACCOUNT_TAG_EMAIL then
        cBindSwitch = param.cBindSwitch
      end
      local bindType = self:updateBindItem(bt, desc, {
        cBindSwitch = cBindSwitch,
        numberEncrypt = param.numberEncrypts[tag],
        subFeature = param.subFeature[tag]
      })
      if self.item_phone == item then
        NewAccountHelper:ReportNewAccountStandData("ACCOUNT_BINDING", "PhoneBind", "view", {standby1 = bindType})
      elseif self.item_email == item then
        NewAccountHelper:ReportNewAccountStandData("ACCOUNT_BINDING", "EmailBind", "view", {standby1 = bindType})
      elseif self.item_qq == item then
        NewAccountHelper:ReportNewAccountStandData("ACCOUNT_BINDING", "QQBind", "view", {standby1 = bindType})
      elseif self.item_wechat == item then
        NewAccountHelper:ReportNewAccountStandData("ACCOUNT_BINDING", "WeChatBind", "view", {standby1 = bindType})
      end
    end
  end
  
  setItemVisible(self.item_phone, self.bt_phone, self.txt_phone, bItemPhoneVisible, NewAccountHelper.ACCOUNT_TAG_PHONE)
  setItemVisible(self.item_email, self.bt_email, self.txt_email, bItemEmailVisible, NewAccountHelper.ACCOUNT_TAG_EMAIL)
  setItemVisible(self.item_qq, self.bt_qq, self.txt_qq, bItemQQVisible, NewAccountHelper.ACCOUNT_TAG_QQ)
  setItemVisible(self.item_wechat, self.bt_wechat, self.txt_wechat, bItemWeChatVisible, NewAccountHelper.ACCOUNT_TAG_WECHAT)
end

function MiniUINewAccountBindSelView:updateBindItem(bt, desc, param)
  local bindType = 1
  if not bt or not desc then
    return bindType
  end
  local bNotHasBind = param.subFeature == NewAccountHelper.FEATURE_SUB_BIND
  if desc then
    if bNotHasBind then
      desc:setText(GetS(3434))
    elseif param.numberEncrypt and type(param.numberEncrypt) == "string" and string.len(param.numberEncrypt) > 0 then
      desc:setText(param.numberEncrypt)
    else
      desc:setText(GetS(3416))
    end
  end
  if bt then
    if bNotHasBind then
      bt:setTitle(GetS(3415))
    elseif param.cBindSwitch and not bNotHasBind then
      bt:setTitle(GetS(120123))
      bindType = 3
    else
      bt:setTitle(GetS(100209))
      bindType = 2
    end
  end
  return bindType
end

function MiniUINewAccountBindSelView:updateSafeVerifyView(param)
  self.item_safe:setVisible(param.switch or false)
  self.bt_safe:setChangeStateOnClick(false)
  if self.item_safe:isVisible() then
    self:updateSafeVerifyState(param.state)
  end
end

function MiniUINewAccountBindSelView:updateSafeVerifyState(state)
  state = state or false
  self.bt_safe:setSelected(not state)
end
