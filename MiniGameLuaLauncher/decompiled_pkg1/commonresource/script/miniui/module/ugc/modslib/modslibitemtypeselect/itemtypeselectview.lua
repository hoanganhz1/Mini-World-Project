local ItemTypeSelectView = ClassEx("ItemTypeSelectView", ClassList.UIBaseView)

function ItemTypeSelectView:Create(param)
  return ClassList.ItemTypeSelectView.new(param)
end

function ItemTypeSelectView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(3000)
  end
end

function ItemTypeSelectView:GetHandleNodes()
  self.title = self.root:getChildByPath("title.BkgName")
  self.title:setText(GetS(4590))
  self.closeBtn = self.root:getChildByPath("title.CloseBtn")
  self.okBtn = self.root:getChild("OkBtn")
  self.box = self.root:getChild("Box")
end

function ItemTypeSelectView:UpdateItem(idx, obj)
  local node = self.define.TypeBtnConfig[idx]
  if node then
    obj:setIcon(node.Icon)
  end
end
