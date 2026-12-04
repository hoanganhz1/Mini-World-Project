local MiniUINewAccountPWSucView = Class("MiniUINewAccountPWSucView")

function MiniUINewAccountPWSucView:onLoad()
  if not self.rootNode then
    return
  end
  self.closeBtn = self.rootNode:getChildByPath("frame.closeButton")
  self.c1Controller = self.rootNode:getController("c1")
  self.bt_set_question = self.rootNode:getChildByPath("n16")
  self.txt_uin = nil
  self.txt_key = nil
  self.txt_value = nil
  self.bt_save_album = nil
end

function MiniUINewAccountPWSucView:init(param)
  self:updateView(param)
end

function MiniUINewAccountPWSucView:updateView(data)
  if not data or not data.type then
    return
  end
  self:updateViewLayout(data)
  self:updateViewContent(data)
end

function MiniUINewAccountPWSucView:updateViewLayout(data)
  if data.type == NewAccountHelper.PASSWORD_TAG_NUMBER then
    self.c1Controller:setSelectedIndex(0)
  elseif data.type == NewAccountHelper.PASSWORD_TAG_QUESTION then
    self.c1Controller:setSelectedIndex(1)
  end
end

function MiniUINewAccountPWSucView:generateColorTxt(value)
  return "[color=#76b04a]" .. (value or "") .. "[/color]"
end

function MiniUINewAccountPWSucView:updateViewContent(data)
  local infos = data.infos or {}
  if data.type == NewAccountHelper.PASSWORD_TAG_NUMBER then
    self.txt_uin = self.rootNode:getChildByPath("n32")
    self.txt_key = nil
    self.txt_value = self.rootNode:getChildByPath("n33")
    self.txt_uin:setText(GetS(35556) .. self:generateColorTxt(tostring(infos.uin or 0)))
    self.txt_value:setText(GetS(1112054) .. self:generateColorTxt(infos.password or ""))
    self.bt_save_album = self.rootNode:getChildByPath("btn_o1")
    self.bt_set_question:setVisible(true)
  elseif data.type == NewAccountHelper.PASSWORD_TAG_QUESTION then
    self.txt_uin = self.rootNode:getChildByPath("n37")
    self.txt_key = self.rootNode:getChildByPath("n38")
    self.txt_value = self.rootNode:getChildByPath("n41")
    self.txt_uin:setText(GetS(35556) .. self:generateColorTxt(tostring(infos.uin or 0)))
    self.txt_key:setText(GetS(1112055) .. self:generateColorTxt(GetS(infos.key or 0)))
    self.txt_value:setText(GetS(1112056) .. self:generateColorTxt(infos.value or ""))
    self.bt_save_album = self.rootNode:getChildByPath("btn_o2")
    self.bt_set_question:setVisible(false)
  end
  if self.bt_save_album then
    if GetClientInfo():isPC() then
      self.bt_save_album:setTitle(GetS(120130))
    else
      self.bt_save_album:setTitle(GetS(1000102))
    end
  end
  self:setSaveBtEnable(true)
end

function MiniUINewAccountPWSucView:setSaveBtEnable(bEnable)
  if not self.bt_save_album then
    return
  end
  if not bEnable then
    self.bt_save_album:setTouchable(false)
    self.bt_save_album:getChild("n0"):setGrayed(true)
  else
    self.bt_save_album:setTouchable(true)
    self.bt_save_album:getChild("n0"):setGrayed(false)
  end
end
