local WorkSpaceCreateEnsureCtrl = Class("WorkSpaceCreateEnsureCtrl", ClassList.UIBaseCtrl)

function WorkSpaceCreateEnsureCtrl:Create(param)
  return ClassList.WorkSpaceCreateEnsureCtrl.new(param)
end

function WorkSpaceCreateEnsureCtrl:Init(param)
  self.define.close_callback = nil
  self.define.ensure_callback = nil
end

function WorkSpaceCreateEnsureCtrl:Start()
end

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function WorkSpaceCreateEnsureCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  self.define.close_callback = param.close_callback
  self.define.ensure_callback = param.ensure_callback
  self.view:Refresh()
end

function WorkSpaceCreateEnsureCtrl:Reset()
end

function WorkSpaceCreateEnsureCtrl:EnsureBtnOnClick()
  if self.define.ensure_callback and type(self.define.ensure_callback) == "function" then
    self.define.ensure_callback()
  end
end

function WorkSpaceCreateEnsureCtrl:CancelBtnOnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  if self.define.close_callback and type(self.define.close_callback) == "function" then
    self.define.close_callback()
  end
end

function WorkSpaceCreateEnsureCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  if self.define.close_callback and type(self.define.close_callback) == "function" then
    self.define.close_callback()
  end
end
