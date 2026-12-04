local ModsLibVarSelectView = ClassEx("ModsLibVarSelectView", ClassList.UIBaseView)

function ModsLibVarSelectView:Create(param)
  return ClassList.ModsLibVarSelectView.new(param)
end

function ModsLibVarSelectView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(2300)
  end
end

function ModsLibVarSelectView:GetHandleNodes()
  self.closeBtn = self.root:getChildByPath("Title.CloseBtn")
  self.tableList = self.root:getChild("Tabs")
  self.varList = tolua.cast(self.root:getChild("List"), "miniui.GTree")
  self.okBtn = self.root:getChild("OkBtn")
end

function ModsLibVarSelectView:UpdateTableItem(idx, obj)
  local tabsName = {
    [0] = 15000,
    [1] = 15001
  }
  local btn = tolua.cast(obj, "miniui.GButton")
  btn:setTitle(GetS(tabsName[idx]))
end
