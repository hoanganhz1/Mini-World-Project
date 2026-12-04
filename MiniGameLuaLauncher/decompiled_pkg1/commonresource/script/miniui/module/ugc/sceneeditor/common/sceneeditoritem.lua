local SceneEditorItem = ClassEx("SceneEditorItem", ClassList.SeceneEditorUINode)

function SceneEditorItem:Init(param)
  if not self.fuiNode then
    return
  end
  self.fuiNode:setMovePass(true)
  self:InitEventListener()
end

function SceneEditorItem:OnExit()
  self:UnRegisterEnterUpdate()
  self:UnRegisterTouchBeginUpdate()
  self.hasInitEvent = false
end

function SceneEditorItem:Refresh(grid_index)
end

function SceneEditorItem:InitEventListener()
  if self.hasInitEvent then
    return
  end
  self.hasInitEvent = true
  if GetClientInfo():isPC() then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.fuiNode, UIEventType_TouchBegin, cc.handler(self, self.OnTouchBegin_PC))
    GetInst("MiniUIEventDispatcher"):addEventListener(self.fuiNode, UIEventType_TouchMove, cc.handler(self, self.OnTouchMove_PC))
    GetInst("MiniUIEventDispatcher"):addEventListener(self.fuiNode, UIEventType_TouchEnd, cc.handler(self, self.OnTouchEnd_PC))
    GetInst("MiniUIEventDispatcher"):addEventListener(self.fuiNode, UIEventType_RollOver, cc.handler(self, function(_self, obj, context)
      _self.MouseEnter = true
      _self:OnMouseEnter_PC(context)
    end))
    GetInst("MiniUIEventDispatcher"):addEventListener(self.fuiNode, UIEventType_RollOut, cc.handler(self, function(_self, obj, context)
      _self.MouseEnter = false
      _self:OnMouseLeave_PC(context)
    end))
  else
    GetInst("MiniUIEventDispatcher"):addEventListener(self.fuiNode, UIEventType_TouchBegin, cc.handler(self, self.OnTouchBegin_Mobile))
    GetInst("MiniUIEventDispatcher"):addEventListener(self.fuiNode, UIEventType_TouchMove, cc.handler(self, self.OnTouchMove_Mobile))
    GetInst("MiniUIEventDispatcher"):addEventListener(self.fuiNode, UIEventType_TouchEnd, cc.handler(self, self.OnTouchEnd_Mobile))
    GetInst("MiniUIEventDispatcher"):addEventListener(self.fuiNode, UIEventType_Click, cc.handler(self, self.OnClick_Mobile))
  end
end

function SceneEditorItem:UnRegisterEnterUpdate()
  if self.enterUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.enterUpdateHandle)
  end
  self.enterUpdateHandle = nil
end

function SceneEditorItem:RegisterEnterUpdate()
  if not self.fuiNode then
    return
  end
  self:UnRegisterEnterUpdate()
  local dtime = 0
  self.enterUpdateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    if not self.fuiNode then
      self:UnRegisterEnterUpdate()
      return
    end
    dtime = dtime + 0.1
    if self.enterUpdateHandle then
      self:OnEnterUdpate_PC(dtime)
    end
  end, 0.1, -1, 0.1, false)
end

function SceneEditorItem:UnRegisterTouchBeginUpdate()
  if self.touchBeiginUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.touchBeiginUpdateHandle)
  end
  self.touchBeiginUpdateHandle = nil
end

function SceneEditorItem:RegisterTouchBeginUpdate()
  if not self.fuiNode then
    return
  end
  self:UnRegisterTouchBeginUpdate()
  local dtime = 0
  self.touchBeiginUpdateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    if not self.fuiNode then
      self:UnRegisterTouchBeginUpdate()
      return
    end
    dtime = dtime + 0.1
    if GetClientInfo():isPC() then
      self:OnTouchUpdate_PC(dtime)
    else
      self:OnTouchUpdate_Mobile(dtime)
    end
  end, 0.1, -1, 0.1, false)
end

function SceneEditorItem:OnTouchBegin_PC(obj, context)
end

function SceneEditorItem:OnTouchMove_PC(obj, context)
end

function SceneEditorItem:OnTouchEnd_PC(obj, context)
end

function SceneEditorItem:OnMouseEnter_PC(obj, context)
end

function SceneEditorItem:OnMouseLeave_PC(obj, context)
end

function SceneEditorItem:OnEnterUdpate_PC(dtime)
end

function SceneEditorItem:OnTouchUpdate_PC(dtime)
end

function SceneEditorItem:OnTouchBegin_Mobile(obj, context)
end

function SceneEditorItem:OnTouchMove_Mobile(obj, context)
end

function SceneEditorItem:OnTouchEnd_Mobile(obj, context)
end

function SceneEditorItem:OnClick_Mobile(obj, context)
end

function SceneEditorItem:OnTouchUpdate_Mobile(dtime)
end

function SceneEditorItem:GetClientID()
  local cData = self.fuiNode:getCustomData()
  if type(cData) == "table" then
    return cData.clientId
  end
  return 1
end

function SceneEditorItem:GetMouseButton(context)
  if not context then
    return nil
  end
  return context:getInput():getButton()
end

function SceneEditorItem:IsDoubleClick(context)
  if not context then
    return false
  end
  return context:getInput():isDoubleClick()
end

function SceneEditorItem:GetKeyDown(key)
  return GetInst("SceneEditorUIDataCenter"):GetKeyCodeDown(key)
end

function SceneEditorItem:SetMTipsInfo(grid_index, itemId)
  local param = {
    id = itemId,
    index = grid_index,
    isOutSideCall = false,
    mousePx = 0,
    mousePy = 0
  }
  SetNewTips(param)
end

function SceneEditorItem:HideMTipsInfo()
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
    GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
  end
end

function SceneEditorItem:IsMTipsInfoShown()
  return GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen")
end

function SceneEditorItem:MoveMTips(offsetY)
  local node_pos = self.fuiNode:localToGlobal({x = 0, y = 0})
  local x = node_pos.x
  local y = node_pos.y
  local OldUiTipsHackItem = getglobal("OldUITipsHackItem")
  if OldUiTipsHackItem then
    OldUiTipsHackItem:SetPoint("topleft", "$parent", "topleft", x, y + offsetY)
  end
end

function SceneEditorItem:SetupOldUIAttribute(oldUI)
  if self.fuiNode == nil then
    return
  end
  local node_pos = self.fuiNode:localToGlobal({x = 0, y = 0})
  local x = node_pos.x
  local y = node_pos.y
  local width = self.fuiNode:getWidth()
  local height = self.fuiNode:getHeight()
  oldUI:SetPoint("topleft", "$parent", "topleft", x, y)
  oldUI:SetWidth(width)
  oldUI:SetHeight(height)
end
