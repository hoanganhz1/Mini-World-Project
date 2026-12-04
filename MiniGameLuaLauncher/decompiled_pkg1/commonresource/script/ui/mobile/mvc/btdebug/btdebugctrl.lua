local BTDebugCtrl = Class("BTDebugCtrl", ClassList.UIBaseCtrl)

function BTDebugCtrl:Create(param)
  return ClassList.BTDebugCtrl.new(param)
end

function BTDebugCtrl:Init(param)
end

function BTDebugCtrl:Start()
end

function BTDebugCtrl:Refresh()
  if self.model:UpdateFrameType() then
    self:ReleaseTreeNode()
    self:LoadTreeNode()
  end
  if not self.view:CheckNodeNeedShow("1") then
    self.view:SetOffsetTree(0, 0)
  end
end

function BTDebugCtrl:OnUpdate()
  if not self.view.root:IsShown() then
    return
  end
  self:UpdateTreeNode()
end

function BTDebugCtrl:Reset()
end

function BTDebugCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
end

function BTDebugCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function BTDebugCtrl:LoadTreeNode(key, parentkey)
  parentkey = parentkey or ""
  key = key or "1"
  local showdata = self.model:GetShowData(key)
  if not showdata or not showdata.nodetype then
    return false
  end
  self.view:CreateTreeNode(parentkey, showdata.nodetype, showdata.active, showdata.tip)
  local childidx = 1
  local childkey = key .. "." .. tostring(childidx)
  while true do
    if not self:LoadTreeNode(childkey, key) then
      break
    end
    childidx = childidx + 1
    childkey = key .. "." .. tostring(childidx)
  end
  return true
end

function BTDebugCtrl:ReleaseTreeNode()
  self.view:DestroyTree()
end

function BTDebugCtrl:UpdateTreeNode(key)
  key = key or "1"
  local showdata = self.model:GetShowData(key)
  if not showdata or not showdata.nodetype then
    return false
  end
  if not self.view:CheckNodeNeedShow(key) then
    return true
  end
  self.view:SetNode(key, showdata.nodetype, showdata.active)
  local childidx = 1
  local childkey = key .. "." .. tostring(childidx)
  while true do
    if not self:UpdateTreeNode(childkey) then
      break
    end
    childidx = childidx + 1
    childkey = key .. "." .. tostring(childidx)
  end
  return true
end
