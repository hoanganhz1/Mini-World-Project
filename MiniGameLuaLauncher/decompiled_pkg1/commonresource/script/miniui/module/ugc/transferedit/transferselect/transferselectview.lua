local TransferSelectView = Class("TransferSelectView", ClassList.UIBaseView)

function TransferSelectView:Create(param)
  return ClassList.TransferSelectView.new(param)
end

function TransferSelectView:Init(param)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(21)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function TransferSelectView:SetTitle(name)
  self.widgets.title:setText(name)
end

function TransferSelectView:SetAllBtn(text)
  local title = self.widgets.btnAll:getChild("title")
  title:setText(GetS(3798))
end

function TransferSelectView:SetNumItems(num)
  if num and type(num) == "number" then
    self.widgets.list:setNumItems(num)
  end
end
