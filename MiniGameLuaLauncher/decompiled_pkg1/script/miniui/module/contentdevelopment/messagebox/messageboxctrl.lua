local MessageBoxCtrl = Class("MessageBoxCtrl", ClassList.UIBaseCtrl)

function MessageBoxCtrl:Create(param)
  return ClassList.MessageBoxCtrl.new(param)
end

function MessageBoxCtrl:Init(param)
  self.super:Init(param)
end

function MessageBoxCtrl:Start()
  self.super:Start()
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:SetFrameLevel(7000)
  self.view.root:center(true)
end

function MessageBoxCtrl:registerScheduler(repeatCount)
  repeatCount = math.ceil(repeatCount or -1)
  self:unRegisterScheduler()
  self.schedHandler = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, function()
    self:UpdataPackageTimer()
  end, 1, -1, 1, false)
end

function MessageBoxCtrl:unRegisterScheduler()
  if not self.schedHandler then
    return
  end
  GetInst("MiniUIScheduler"):unreg(self.schedHandler)
  self.schedHandler = nil
end

function MessageBoxCtrl:UpdataPackageTimer()
  if self.param.timeDown and self.param.timeDown > 0 then
    self.param.run_urTimeDown = self.param.run_urTimeDown or self.param.timeDown
    self.param.run_urTimeDown = self.param.run_urTimeDown - 1
    if 0 <= self.param.run_urTimeDown then
      self:RefreshShowContent()
    end
    if 0 >= self.param.run_urTimeDown then
      self:unRegisterScheduler()
      local param = self.param or {}
      local btnCfgs = param.btnCfgs or {}
      local matched = false
      for index, cfg in ipairs(btnCfgs) do
        if cfg.timeout then
          self:BtnClickCall(index, true)
          matched = true
          break
        end
      end
      if not matched then
        self:CloseSelf()
      end
    end
  end
end

function MessageBoxCtrl:Refresh()
  self.super:Refresh()
  self.param = self.model:GetIncomingParam() or {}
  self.param.run_urTimeDown = self.param.timeDown
  local param = self.param
  local closeShowCtrl = self.view.root:getController("closeShow")
  local btnsTypeCtrl = self.view.root:getController("btnsType")
  local titleShowCtrl = self.view.root:getController("titleShow")
  local closeTipCtrl = self.view.root:getController("closeTip")
  btnsTypeCtrl:setSelectedIndex(param.type == 0 and 0 or 1)
  titleShowCtrl:setSelectedIndex(not param.ingorTitle and 0 or 1)
  closeShowCtrl:setSelectedIndex(param.showClose and 0 or 1)
  if self.param.timeDown and self.param.timeDown > 0 and self.param.timeDownCloseTip then
    closeTipCtrl:setSelectedIndex(0)
  else
    closeTipCtrl:setSelectedIndex(1)
  end
  self:RefreshShowContent()
  self:unRegisterScheduler()
  if self.param.timeDown and self.param.timeDown > 0 then
    self:registerScheduler(self.param.timeDown)
  end
end

function MessageBoxCtrl:RefreshShowContent()
  local param = self.param or {}
  local title = self.view.root:getChild("title")
  local content = self.view.root:getChild("content")
  local closeTips = self.view.root:getChild("closeTips")
  title:setText(param.title or GetS(35213))
  content:setText(self:FormatTimeDownStr(param.content or ""))
  closeTips:setText(self:FormatTimeDownStr(GetS(3588) or ""))
  local btnCfgs = param.btnCfgs or {}
  if param.type == 0 then
    local cfg = btnCfgs[1] or {}
    local name = cfg.name or GetS(3485)
    if cfg.timeout then
      name = self:FormatTimeDownStr(name .. "(@1s)")
    end
    self.view.widgets.button_cancel:setTitle(name)
    cfg = btnCfgs[2] or {}
    name = cfg.name or GetS(180)
    if cfg.timeout then
      name = self:FormatTimeDownStr(name .. "(@1s)")
    end
    self.view.widgets.button_sure:setTitle(name)
  else
    local cfg = btnCfgs[1] or {}
    local name = cfg.name or GetS(180)
    if cfg.timeout then
      name = self:FormatTimeDownStr(name .. "(@1s)")
    end
    self.view.widgets.button_sure:setTitle(name)
  end
end

function MessageBoxCtrl:FormatTimeDownStr(str)
  if str and self.param.timeDown and self.param.timeDown > 0 then
    return HandleString(str, tostring(self.param.run_urTimeDown))
  end
  return str
end

function MessageBoxCtrl:BtnClickCall(idx, forceCloseSelf)
  local param = self.param or {}
  local btnCfgs = param.btnCfgs or {}
  local btnCfg = btnCfgs[idx] or {}
  local callBack = btnCfg.callBack or function()
  end
  if not param.notAnyClickClose or forceCloseSelf then
    self:CloseSelf()
    callBack(param.userData)
  elseif callBack(param.userData) then
    self:CloseSelf()
  end
end

function MessageBoxCtrl:CloseSelf()
  GetInst("MiniUIManager"):HideUI("MessageBoxAutoGen")
end

function MessageBoxCtrl:Button_closeClick()
  self:CloseSelf()
end

function MessageBoxCtrl:Button_cancelClick()
  local param = self.param or {}
  if param.type == 0 then
    self:BtnClickCall(1)
  end
end

function MessageBoxCtrl:Button_sureClick()
  local param = self.param or {}
  local idx = 1
  if param.type == 0 then
    idx = 2
  end
  self:BtnClickCall(idx)
end

function MessageBoxCtrl:Reset()
  self.super:Reset()
  self:unRegisterScheduler()
end

function MessageBoxCtrl:FGUIHandleEvent(eventName)
end
