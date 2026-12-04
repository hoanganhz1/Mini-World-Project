local NewCreateClassAutoGen = Class("NewCreateClassAutoGen", ClassList.MiniUICommonNodeClass)
local NewCreateClassCtrl, NewCreateClassModel, NewCreateClassView = GetInst("MiniUIManager"):GetMVC("NewCreateClassAutoGen")

function NewCreateClassAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("NewCreateClassAutoGen", {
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
end

function NewCreateClassAutoGen:onShow()
  self.ctrl:Refresh()
end

function NewCreateClassAutoGen:onHide()
  self.ctrl:Reset()
end

function NewCreateClassAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function NewCreateClassCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.close, UIEventType_Click, function(obj, context)
    if self.CloseClick then
      self:CloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sure, UIEventType_Click, function(obj, context)
    if self.SureClick then
      self:SureClick(obj, context)
    end
  end)
end

function NewCreateClassView:GetHandleNodes()
  self.widgets = {}
  self.widgets.close = self.root:getChildByPath("n1.m2_close")
  self.widgets.title = self.root:getChildByPath("n1.m2_Title")
  self.widgets.sure = self.root:getChildByPath("n1.m2_sure")
  self.widgets.n1NameInput = self.root:getChildByPath("n1.m2_name.m1_input")
  self.widgets.name = self.root:getChildByPath("n1.m2_name")
end
