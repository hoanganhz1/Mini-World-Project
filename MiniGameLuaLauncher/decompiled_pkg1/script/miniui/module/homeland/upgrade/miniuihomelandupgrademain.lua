local MiniUIHomelandUpgradeMain = Class("MiniUIHomelandUpgradeMain", ClassList.MiniUICommonNodeClass)

function MiniUIHomelandUpgradeMain:init(param)
  if not self.rootNode then
    return
  end
  self.view:init(param)
  self.model:init(param)
end

function MiniUIHomelandUpgradeMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:SetFrameLevel(1500)
  self.view = ClassList.MiniUIHomelandUpgradeView.new()
  self.model = ClassList.MiniUIHomelandUpgradeModel.new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
end

function MiniUIHomelandUpgradeMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("MiniUIHomelandUpgradeMain")
  end)
end

function MiniUIHomelandUpgradeMain:onShow()
  self:setOperateUI(true)
  self:Refresh()
end

function MiniUIHomelandUpgradeMain:Refresh()
  local homeLevel = GetInst("HomeLandDataManager"):GetMasterHomeLevel()
  local homeExp = GetInst("HomeLandDataManager"):GetMasterHomeExp()
  self.view:UpdateExp(homeLevel, homeExp)
  self.view:UpdateUpgradeWay(GetInst("HomeLandConfig").define.HomeLevelUpgradeWay)
  self.view:UpdateLevelIcon(homeLevel)
end

function MiniUIHomelandUpgradeMain:onHide()
  self:setOperateUI(false)
  self.view:onHide()
end

function MiniUIHomelandUpgradeMain:UnRegistEvent()
end

function MiniUIHomelandUpgradeMain:RegistEvent()
  self.view:RegistEvent()
end

function MiniUIHomelandUpgradeMain:onRemove()
  self:UnRegistEvent()
  self:setOperateUI(false)
  self.view = nil
  self.model = nil
end

function MiniUIHomelandUpgradeMain:UpgradeClick(num)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_ingame",
    "miniui/miniworld/homechest",
    "miniui/miniworld/homerank"
  })
  GetInst("MiniUIManager"):OpenUI("main_upgrade_details", "miniui/miniworld/homerank", "MiniUIHomelandUpgradeDetailMain", num)
end
