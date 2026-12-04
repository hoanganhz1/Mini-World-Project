local SelectRaceView = Class("SelectRaceView", ClassList.UIBaseView)

function SelectRaceView:Create(param)
  return ClassList.SelectRaceView.new(param)
end

function SelectRaceView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(3300)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function SelectRaceView:InitView()
end

function SelectRaceView:RenderRaceItem(itemObj, data, index)
  if data then
    itemObj:setText(data.name)
  end
end

function SelectRaceView:RenderTraceItem(itemObj, data, index)
  if data then
    itemObj:setText(data.name)
  end
end
