local UgcBluePrintSaveView = Class("UgcBluePrintSaveView", ClassList.UIBaseView)

function UgcBluePrintSaveView:Create(param)
  return ClassList.UgcBluePrintSaveView.new(param)
end

function UgcBluePrintSaveView:Init(param)
end

function UgcBluePrintSaveView:InitView()
  if self.root then
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(14)
  end
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function UgcBluePrintSaveView:SetBluePrintSize(x, y, z)
  x = x or 1
  y = y or 1
  z = z or 1
  self.widgets.bluePrintSize:setText(string.format("%dx%dx%d", x, y, z))
end

function UgcBluePrintSaveView:InitActorBody(blueprint)
  local icon2D = self.widgets.loaderIcon2D
  if icon2D and blueprint then
    blueprint:DeleteActorBody()
    GetInst("UgcBluePrintDataManager"):SetGloaderActorBody(icon2D, blueprint)
  end
end

function UgcBluePrintSaveView:ClearActorBody(blueprint)
  local icon = self.widgets.loaderIcon3D
  if icon then
    if not icon.getOrInitModelView then
      return
    end
    local view = icon:getOrInitModelView()
    if view.actorBody then
      view:detachActorBody(view.actorBody)
      view.actorBody = nil
    end
  end
end
