local ToolsBarCtrl = Class("ToolsBarCtrl", ClassList.UIBaseCtrl)
local AutoFireIsOpen = true

function ToolsBarCtrl:Create(param)
  return ClassList.ToolsBarCtrl.new(param)
end

function ToolsBarCtrl:Init(param)
  self.super:Init(param)
end

function ToolsBarCtrl:Start()
  self:InitUI()
end

function ToolsBarCtrl:Refresh()
end

function ToolsBarCtrl:OnRemove()
  GetInst("UgcMsgHandler"):ClearToolsBar()
  self.view:OnRemove()
  local dispatcher = GetInst("MiniUIEventDispatcher")
  if dispatcher then
    dispatcher:clearCallback(self.showhandlekey)
    self.showhandlekey = nil
  end
end

function ToolsBarCtrl:InitUI()
  self.view:InitView()
  self.msgHandler = GetInst("UgcMsgHandler"):GetToolsBar()
  self._callFuncTab = self:EventTab()
  self.msgHandler:regByEventTab(self._callFuncTab)
  self.showhandlekey = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btnAuto, UIEventType_Click, function(obj, context)
    self:OnAutoaimingClicked()
  end)
  if GetClientInfo():isPC() then
    local pos = self.view.btnAuto:getPosition()
    self.view.btnAuto:setPosition(pos.x, 563)
  end
end

function ToolsBarCtrl:OnAutoaimingClicked()
  if self.view.btnAuto then
    AutoFireIsOpen = not AutoFireIsOpen
    self.view.btnAuto:setSelected(AutoFireIsOpen)
    UGCRuntime:GetInst():SetStatusBits(GS_AUTOFIRE, AutoFireIsOpen)
  end
end

function ToolsBarCtrl:ShowAutoaiming()
  if WorldMgr then
    local preGameMode = WorldMgr:getGameMode()
    if (preGameMode == 4 or preGameMode == 5) and self.view.btnAuto then
      self:RefreshAutoaiming()
    end
  end
end

function ToolsBarCtrl:RefreshAutoaiming()
  local gameRule = WorldMgr:getGameMakerManager()
  if gameRule then
    local pre = gameRule:getPlayerPermit(ENABLE_AUTOAIMING, -1)
    if pre == true then
      local itemID = CurMainPlayer:getCurToolID()
      if itemID then
        local gundef = DefMgr:getGunDef(itemID)
        if gundef and gundef.AutoAim == 1 then
          self.view.btnAuto:setSelected(AutoFireIsOpen)
          self.view.btnAuto:setVisible(true)
          UGCRuntime:GetInst():SetStatusBits(GS_AUTOFIRE, AutoFireIsOpen)
          return
        end
      end
    end
  end
  self.view.btnAuto:setVisible(false)
end

function ToolsBarCtrl:HideAutoaiming()
  if self.view.btnAuto then
    self.view.btnAuto:setVisible(false)
  end
end

function ToolsBarCtrl:EventTab()
  local switch = {
    [SceneEditorUIDef.common.hide_autoaiming] = function(eventName)
      self:HideAutoaiming()
    end,
    [SceneEditorUIDef.common.show_autoaiming] = function(eventName)
      self:ShowAutoaiming()
    end
  }
  return switch
end
