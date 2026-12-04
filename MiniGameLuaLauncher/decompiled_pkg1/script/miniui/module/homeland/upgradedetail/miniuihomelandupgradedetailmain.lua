local MiniUIHomelandUpgradeDetailMain = Class("MiniUIHomelandUpgradeDetailMain", ClassList.MiniUICommonNodeClass)

function MiniUIHomelandUpgradeDetailMain:init(param)
  if not self.rootNode then
    return
  end
  self.view:init(param)
  self.model:init(param)
end

function MiniUIHomelandUpgradeDetailMain:onLoad()
  if not self.rootNode then
    return
  end
  self.view = ClassList.MiniUIHomelandUpgradeDetailView.new()
  self.model = ClassList.MiniUIHomelandUpgradeDetailModel.new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
end

function MiniUIHomelandUpgradeDetailMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("MiniUIHomelandUpgradeDetailMain")
  end)
  for i = 1, #GetInst("HomeLandConfig").define.HomeLevelUpgradeWay do
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.upgradeList[i].item, UIEventType_Click, function(obj, context)
      self:UpgradeClick()
    end)
  end
end

function MiniUIHomelandUpgradeDetailMain:onShow()
  self:setOperateUI(true)
  self:Refresh()
end

function MiniUIHomelandUpgradeDetailMain:Refresh()
  self.view:UpdateExp(homeLevel, homeExp)
  self.view:UpdateShow(self.model:GetIncomingParam())
end

function MiniUIHomelandUpgradeDetailMain:onHide()
  self:setOperateUI(false)
  self.view:onHide()
end

function MiniUIHomelandUpgradeDetailMain:UnRegistEvent()
end

function MiniUIHomelandUpgradeDetailMain:RegistEvent()
  self.view:RegistEvent()
end

function MiniUIHomelandUpgradeDetailMain:onRemove()
  self:UnRegistEvent()
  self:setOperateUI(false)
  self.view = nil
  self.model = nil
end

function MiniUIHomelandUpgradeDetailMain:UpgradeClick()
end
