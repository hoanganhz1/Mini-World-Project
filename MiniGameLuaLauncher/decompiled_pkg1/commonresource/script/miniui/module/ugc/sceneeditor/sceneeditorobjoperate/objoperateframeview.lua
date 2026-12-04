local ObjOperateFrameView = Class("ObjOperateFrameView", ClassList.UIBaseView)

function ObjOperateFrameView:Create(param)
  return ClassList.ObjOperateFrameView.new(param)
end

function ObjOperateFrameView:Init(param)
  self.super:Init(param)
end

function ObjOperateFrameView:InitView()
  self:ResetFrameLevel()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.widgets.xyz = self.root:getChild("xyz")
  self.widgets.midPoint = self.root:getChild("midPoint")
  self.widgets.leftPoiot = self.root:getChild("leftPoiot")
  self.opFrame = self.root:getChild("opFrame")
  self.cStatus = self.opFrame:getController("cStatus")
  self.cStatus:setSelectedIndex(0)
end

function ObjOperateFrameView:SetEditBtnVisible(visible)
  if type(visible) ~= "boolean" then
    return
  end
end

function ObjOperateFrameView:SetEditBtnSelected(isSelected)
  if type(isSelected) ~= "boolean" then
    return
  end
  self.widgets.editOperateBtn:setSelected(isSelected)
end

function ObjOperateFrameView:ResetFrameLevel()
  self.root:SetFrameStrata(FS_BACKGROUND)
  self.root:SetFrameLevel(3)
end

function ObjOperateFrameView:SetHighFrameLevel()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(7)
end

function ObjOperateFrameView:ResetPos()
  if self.widgets.midPoint and not tolua.isnull(self.widgets.midPoint) then
    local posX = 623
    local flg, index
    if GetInst("ParamUIHelper") then
      flg = GetInst("ParamUIHelper"):GetObjectComponentListVisible()
    end
    if GetInst("ResourceSidebarUIHelper") then
      index = GetInst("ResourceSidebarUIHelper"):GetObjListStatus()
    end
    if index == 1 and not flg then
      posX = self.widgets.midPoint:getX()
    else
      posX = self.widgets.leftPoiot:getX()
    end
    self.widgets.xyz:setX(posX)
    self.opFrame:setX(posX)
  end
end

function ObjOperateFrameView:RefreshBtnStatus(params)
  local choiceType = params.type
  local choiceId = params.id
  if GetInst("SceneTreeInterface"):IsInSceneTreeMode() then
    local proj = GetInst("SceneProjectMgr"):GetCurProject()
    local isSceneProj = false
    if GetInst("SceneTreeInterface"):IsSceneProject(proj) then
      isSceneProj = true
    end
    local hasTopNode = false
    if proj then
      local arraySelectNode = ClientGameMgr:getCurGame():GetSelectSceneNode()
      local size = arraySelectNode:size()
      for index = 0, size - 1 do
        local value = arraySelectNode[index]
        local id = value.objid or 0
        local node = proj:GetNodeByInstanceId(id)
        if node and proj:IsTopNode(node) then
          hasTopNode = true
          break
        end
      end
    end
    if choiceType == "emptyNode" or choiceType == "comboNode" then
      if isSceneProj then
        if not hasTopNode then
          self.cStatus:setSelectedIndex(5)
        else
          self.cStatus:setSelectedIndex(7)
        end
      else
        self.cStatus:setSelectedIndex(9)
      end
    elseif choiceType == "multiNode" then
      if isSceneProj then
        if not hasTopNode then
          self.cStatus:setSelectedIndex(6)
        else
          self.cStatus:setSelectedIndex(8)
        end
      else
        self.cStatus:setSelectedIndex(10)
      end
    else
      self.cStatus:setSelectedIndex(0)
      self.widgets.editOperateBtn:setSelected(false)
    end
  elseif choiceType == "emptyNode" then
    self.cStatus:setSelectedIndex(1)
  elseif choiceType == "comboNode" then
    self.cStatus:setSelectedIndex(2)
  elseif choiceType == "multitype" then
    self.cStatus:setSelectedIndex(3)
    self.widgets.editOperateBtn:setSelected(false)
  elseif choiceType == "multiNode" then
    self.cStatus:setSelectedIndex(4)
  else
    self.cStatus:setSelectedIndex(0)
    self.widgets.editOperateBtn:setSelected(false)
  end
  if not GetInst("SceneTreeInterface"):GetComponentUIVisible() then
    self.widgets.editOperateBtn:setSelected(false)
  else
    self.widgets.editOperateBtn:setSelected(true)
  end
end
