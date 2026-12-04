local help_panelCtrl = Class("help_panelCtrl", ClassList.UIBaseCtrl)

function help_panelCtrl:Create(param)
  return ClassList.help_panelCtrl.new(param)
end

function help_panelCtrl:Init(param)
  self.super:Init(param)
end

function help_panelCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function help_panelCtrl:Refresh()
  self.super:Refresh()
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:SetFrameLevel(2000)
  self.view.widgets.n20:setNumItems(1)
end

function help_panelCtrl:Reset()
  self.super:Reset()
end

function help_panelCtrl:FGUIHandleEvent(eventName)
end

function help_panelCtrl:CloseBtnClick()
  GetInst("MiniUIManager"):CloseUI("help_panelAutoGen")
end

function help_panelCtrl:N20ItemRenderer(comp, idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  local str = GetS(1000220)
  str = string.gsub(str, "\\n", "\n")
  local text = obj:getChild("n0")
  text:setText(str)
end
