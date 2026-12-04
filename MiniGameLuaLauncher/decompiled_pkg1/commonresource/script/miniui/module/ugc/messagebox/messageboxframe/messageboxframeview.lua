local MessageBoxFrameView = ClassEx("MessageBoxFrameView", ClassList.UIBaseView)

function MessageBoxFrameView:Create(param)
  return ClassList.MessageBoxFrameView.new(param)
end

function MessageBoxFrameView:Init(param)
end

function MessageBoxFrameView:InitView()
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(7000)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.widgets.messageBoxFrameDesc = self.root:getChild("MessageBoxFrameDesc")
  self:addEventListener(self.widgets.messageBoxFrameDesc, UIEventType_Click, "MessageBoxFrameDesc_OnClick")
  self.widgets.messageBoxFrameDesc1 = self.root:getChild("MessageBoxFrameDesc1")
  self.widgets.messageBoxFrameLeftBtn = self.root:getChild("MessageBoxFrameLeftBtn")
  self.widgets.messageBoxFrameLeftBtnUvA = self.root:getChildByPath("MessageBoxFrameLeftBtn.UvA")
  self.widgets.messageBoxFrameRightBtn = self.root:getChild("MessageBoxFrameRightBtn")
  self.widgets.messageBoxFrameRightBtnUvA = self.root:getChildByPath("MessageBoxFrameRightBtn.UvA")
  self.widgets.messageBoxFrameLeftBtnLoader = self.root:getChildByPath("MessageBoxFrameRightBtn.n2")
  self.widgets.messageBoxFrameCenterBtn = self.root:getChild("MessageBoxFrameCenterBtn")
  self.widgets.messageBoxFrameChenDi = self.root:getChild("MessageBoxFrameChenDi")
  self:addEventListener(self.root, UIEventType_Click, "MessageBoxFrame_OnClick")
end

function MessageBoxFrameView:addEventListener(obj, eventType, ctrlFuncName)
  GetInst("MiniUIEventDispatcher"):addEventListener(obj, eventType, function(obj, context)
    local ctrl = GetInst("MessageBoxFrameMgr"):GetCtrl()
    if ctrl and ctrl[ctrlFuncName] then
      local func = ctrl[ctrlFuncName]
      func(ctrl, obj, context)
    end
  end)
end

function MessageBoxFrameView:SetBtnTxt(obj, bVisible, text, bShowIcon, iconPath)
  if obj then
    bVisible = bVisible or false
    text = text or ""
    obj:setVisible(bVisible)
    obj:setText(text)
    local ctr_sel = obj:getController("c1")
    local n2 = obj:getChild("n2")
    if ctr_sel then
      if bShowIcon then
        ctr_sel:setSelectedIndex(0)
        n2:setURL(iconPath)
        local title2 = obj:getChild("title2")
        title2:setText(text)
      else
        ctr_sel:setSelectedIndex(1)
      end
    end
  end
  self:ChangeBtnTxtObj(obj, bShowIcon)
  return bVisible
end

function MessageBoxFrameView:ChangeBtnTxtObj(obj, bShowIcon)
  if obj then
    if self.widgets.messageBoxFrameLeftBtn == obj then
      self.widgets.messageBoxFrameLeftBtnName = obj:getChild("title")
      if bShowIcon then
        self.widgets.messageBoxFrameLeftBtnName = obj:getChild("title2")
      end
    elseif self.widgets.messageBoxFrameCenterBtn == obj then
      self.widgets.messageBoxFrameCenterBtnName = obj:getChild("title")
    elseif self.widgets.messageBoxFrameRightBtn == obj then
      self.widgets.messageBoxFrameRightBtnName = obj:getChild("title")
    end
  end
end
