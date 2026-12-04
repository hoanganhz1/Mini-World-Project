local MiniUIChannelBindView = Class("MiniUIChannelBindView")

function MiniUIChannelBindView:onLoad()
  print("MiniUIChannelBindView onLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.closeBtn = self.rootNode:getChildByPath("frame.closeButton")
  self.closeBtn:setVisible(false)
  self.btn_bind = self.rootNode:getChild("btn_o")
  self.uin_list = self.rootNode:getChild("n13")
end

function MiniUIChannelBindView:init()
end

function MiniUIChannelBindView:refreshUinList(num, selIndex)
  if self.uin_list then
    self.uin_list:setNumItems(num)
    self.uin_list:setSelectedIndex(selIndex or 0)
  end
end

function MiniUIChannelBindView:refreshUinItem(comp, idx, obj, data)
  if not obj or not data then
    return
  end
  obj = tolua.cast(obj, "miniui.GComponent")
  obj:setName(tostring(idx))
  obj:setGrayed(true)
  obj:setTouchable(false)
  local uinText = obj:getChild("n10")
  local nickNameText = obj:getChild("n11")
  local buttonCt = obj:getController("c1")
  local bindStatusText = obj:getChild("n15")
  if uinText and data.Uin then
    uinText:setText(tostring(data.Uin))
  end
  if nickNameText and data.NickName and data.NickName ~= "" then
    nickNameText:setText("(" .. tostring(data.NickName) .. ")")
  end
  if buttonCt then
    if data.bindCur or data.bindOther then
      buttonCt:setSelectedIndex(1)
      if data.bindCur then
        bindStatusText:setText(GetS(3416))
      else
        bindStatusText:setText(GetS(120160))
      end
    else
      obj:setGrayed(false)
      obj:setTouchable(true)
      buttonCt:setSelectedIndex(0)
    end
  end
end
