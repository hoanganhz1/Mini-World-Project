local MessageBoxFrame2View = Class("MessageBoxFrame2View", ClassList.UIBaseView)

function MessageBoxFrame2View:Create(param)
  return ClassList.MessageBoxFrame2View.new(param)
end

function MessageBoxFrame2View:Init(param)
  self.super:Init(param)
  self.root:SetFrameLevel(8000)
  self.root:SetFrameStrata(FS_HIGH)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
end

function MessageBoxFrame2View:Refresh(param)
  self.widgets.rbl_title:setText(param.titleName)
  self.widgets.rbl_content:setText(param.centerText)
  local typeData = param.typeData
  if typeData.cBtnText then
    self.controller_btnsType:setSelectedIndex(1)
    self.widgets.btn_center:setTitle(typeData.cBtnText)
  else
    self.controller_btnsType:setSelectedIndex(0)
    if typeData.rIconFile then
      self.widgets.loader_icon:setVisible(true)
      self.widgets.loader_icon:setURL(typeData.rIconFile)
    else
      self.widgets.loader_icon:setVisible(false)
    end
    self.widgets.btn_left:setTitle(typeData.lBtnText)
    self.widgets.btn_right:setTitle(typeData.rBtnText)
  end
  self.widgets.btn_close:setVisible(not typeData.closeHide)
end
