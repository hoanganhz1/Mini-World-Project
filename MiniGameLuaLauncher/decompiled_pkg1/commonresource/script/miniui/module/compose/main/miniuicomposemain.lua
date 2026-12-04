local MiniUIComposeMain = Class("MiniUIComposeMain", ClassList.MiniUICommonNodeClass)

function MiniUIComposeMain:init(param)
  if not self.rootNode then
    return
  end
  local page = param.defaultType or 1
  self.fromId = param.fromId
  self.view:updateTabShow(param.show)
  GetInst("MiniUIScheduler"):regGloabel(function()
    self.view:showPage(page, self.fromId, param)
    self.view:turnToPage(page)
  end, 0, 0, 0.05, false)
end

function MiniUIComposeMain:onLoad()
  if not self.rootNode then
    return
  end
  self.view = ClassList.MiniUIComposeMainView.new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
end

function MiniUIComposeMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.rootNode, UIEventType_Click, function(obj, context)
    context:preventDefault()
    context:stopPropagation()
  end, true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):HideUI("MiniUIComposeMain")
  end, true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.pageController, UIEventType_Changed, function(obj, context)
    local index = self.view.pageController:getSelectedIndex()
    self.view:showPage(index + 1, self.fromId)
  end, true)
  if isAbroadEvn() then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.openWikiBtn, UIEventType_Click, function(obj, context)
      self:OpenWikiBtnOnclicked()
    end, true)
  end
end

function MiniUIComposeMain:onShow()
  setCanShowTips_PC(false)
  self:setOperateUI(true)
  self.view:onShow()
end

function MiniUIComposeMain:onHide()
  setCanShowTips_PC(true)
  self:setOperateUI(false)
  self.view:onHide()
end

function MiniUIComposeMain:onRemove()
  self.view = nil
  self:setOperateUI(false)
end

function MiniUIComposeMain:getCurrentShowPageIndex()
  if self.view then
    return self.view:getCurrentShowPageIndex()
  end
  return -1
end

function MiniUIComposeMain:getCurrentShowPageNode()
  if self.view then
    return self.view:getCurrentShowPageNode()
  end
  return nil
end

function MiniUIComposeMain:getCurrentShowPageCode()
  if self.view then
    return self.view:getCurrentShowPageCode()
  end
  return nil
end

function MiniUIComposeMain:OpenWikiBtnOnclicked()
  if self.fromId == 797 then
    OpenWiki(WikiConfigEnum.CompleteCraftsmanTb)
  elseif self.fromId == 800 then
    OpenWiki(WikiConfigEnum.IncompleteCraftsmanTb)
  end
end
