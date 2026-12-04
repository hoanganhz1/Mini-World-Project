local main_cameraView = Class("main_cameraView", ClassList.UIBaseView)

function main_cameraView:Create(param)
  return ClassList.main_cameraView.new(param)
end

function main_cameraView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_HIGH)
    self.root:SetFrameLevel(1000)
    self.root:setClickPass(true)
  end
end

function main_cameraView:InitView()
  local rotate_title = self.root:getChild("rotate_title")
  local rotate_camera = self.root:getChild("rotate_camera")
  local width = rotate_title:getWidth()
  rotate_camera:setX(rotate_title:getX() - width / 2 - 43)
end

return main_cameraView
