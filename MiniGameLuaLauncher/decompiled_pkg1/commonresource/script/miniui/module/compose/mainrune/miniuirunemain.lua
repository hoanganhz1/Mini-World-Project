local MiniUIRuneMain = Class("MiniUIRuneMain", ClassList.MiniUICommonNodeClass)

function MiniUIRuneMain:init(param)
  if not self.rootNode then
    return
  end
  self.fromId = param.fromId
  self.view:init(param)
end

function MiniUIRuneMain:onShow()
  setCanShowTips_PC(false)
  self:setOperateUI(true)
  self.view:onShow()
end

function MiniUIRuneMain:onRemove()
  if self.view.schId then
    GetInst("MiniUIScheduler"):unreg(self.view.schId)
    self.view.schId = nil
  end
  setCanShowTips_PC(true)
  self.view:onRemove()
  self:setOperateUI(false)
end

function MiniUIRuneMain:onHide()
  if self.view.schId then
    GetInst("MiniUIScheduler"):unreg(self.view.schId)
    self.view.schId = nil
  end
  setCanShowTips_PC(true)
  GetInst("MiniUIManager"):CloseUI("MiniUIRuneMain")
  self:setOperateUI(false)
end

function MiniUIRuneMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:SetFrameLevel(10)
  self.view = ClassList.MiniUIRuneMainView.new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
end

function MiniUIRuneMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("MiniUIRuneMain")
    GetMusicManager():PlaySound2D("Resources/sounds/ui/button/button_click.ogg", 1)
  end)
  if isAbroadEvn() then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.openWikiBtn, UIEventType_Click, function(obj, context)
      self:OpenWikiBtnOnclicked()
    end)
  end
end

function MiniUIRuneMain:OpenWikiBtnOnclicked()
  OpenWiki(WikiConfigEnum.RuneTabel)
end
