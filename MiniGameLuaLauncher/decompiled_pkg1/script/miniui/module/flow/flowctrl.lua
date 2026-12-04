local flowCtrl = Class("flowCtrl", ClassList.UIBaseCtrl)

function flowCtrl:Create(param)
  return ClassList.flowCtrl.new(param)
end

function flowCtrl:Init(param)
  self.super:Init(param)
end

function flowCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function flowCtrl:Refresh()
  self.super:Refresh()
end

function flowCtrl:Reset()
  self.super:Reset()
end

function flowCtrl:FGUIHandleEvent(eventName)
end

function flowCtrl:Frame2CloseButtonClick()
  GetInst("MiniUIManager"):CloseUI("flowAutoGen")
end

function flowCtrl:CanTouch()
  if not self.bRemindClick then
    local comp = self.view.root:getChild("img_mask")
    if comp then
      if self.schedulerKey then
        GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
      end
      self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(comp, function()
        self.bRemindClick = false
      end, 1, -1, nil, false)
    end
  end
  if self.bRemindClick then
    return
  end
  self.bRemindClick = true
  return true
end

function flowCtrl:Btn_flow_unicomClick()
  if not self:CanTouch() then
    return
  end
  local cfg = ns_shop_config2.unlimited_data
  if cfg and check_apiid_ver_conditions(cfg) and cfg.url then
    open_http_link(cfg.url)
  end
end

function flowCtrl:Btn_flow_mobileClick()
  if not self:CanTouch() then
    return
  end
  local cfg = ns_shop_config2.unlimited_data_10086
  if cfg and check_apiid_ver_conditions(cfg) and cfg.url then
    open_http_link(cfg.url)
  end
end

return flowCtrl
