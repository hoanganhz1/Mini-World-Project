local BlockRefsAutoGen = Class("BlockRefsAutoGen", ClassList.MiniUICommonNodeClass)
local BlockRefsCtrl, BlockRefsModel, BlockRefsView = GetInst("MiniUIManager"):GetMVC("BlockRefsAutoGen")

function BlockRefsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("BlockRefsAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
  GetInst("BlockRefsMgr").ctrl = self.ctrl
  self:SetInitTitle()
end

function BlockRefsAutoGen:SetInitTitle()
  local view = self.ctrl.view
  local model = self.ctrl.model
  local title = view.widgets.title
  local page = view.widgets.page
  title:setAutoSize(2)
  title:setText(model.title)
  local pageTxt = model.pageIdx .. "/" .. model.pageMax
  page:setText(pageTxt)
end

function BlockRefsAutoGen:onShow()
  self.ctrl:Refresh()
end

function BlockRefsAutoGen:onHide()
  self.ctrl:Reset()
end

function BlockRefsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
  GetInst("BlockRefsMgr").ctrl = nil
end

function BlockRefsCtrl:RegisterUIEvents()
end

function BlockRefsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btnClose = self.root:getChild("btnClose")
  self.widgets.title = self.root:getChild("title")
  self.widgets.page = self.root:getChild("page")
  self.widgets.btnLeft = self.root:getChild("btnLeft")
  self.widgets.btnRight = self.root:getChild("btnRight")
end
