local CreateServer_RenameView = Class("CreateServer_RenameView", ClassList.UIBaseView)

function CreateServer_RenameView:Create(param)
  return ClassList.CreateServer_RenameView.new(param)
end

function CreateServer_RenameView:Init(param)
  self.super:Init(param)
end

function CreateServer_RenameView:InitView()
  self.op_contorl = self.root:getController(self.define.op_control)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function CreateServer_RenameView:SetTitle(optype)
  self.op_contorl:setSelectedIndex(optype)
end
