local RenameView = ClassEx("RenameView", ClassList.UIBaseView)

function RenameView:Create(param)
  return ClassList.RenameView.new(param)
end

function RenameView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_HIGH)
    self.root:SetFrameLevel(2605)
  end
end

function RenameView:GetHandleNodes()
  self.nameEditBox = self.root:getChild("NameEdit")
  setNeedFilterText(self.nameEditBox)
  self.closeBtn = self.root:getChild("CloseBtn")
  self.okBtn = self.root:getChild("ConfirmBtn")
  self.cancleBtn = self.root:getChild("CancleBtn")
  self.okBtnRight = self.root:getChild("ConfirmBtnRight")
  self.title = self.root:getChild("title")
  self.controller = self.root:getController("status")
end

function RenameView:changeFocus()
  self.nameEditBox:setFocus(true)
end

function RenameView:SetName(name)
  self.nameEditBox:setText(name)
end

function RenameView:GetName()
  return self.nameEditBox:getText()
end

function RenameView:SetTitle(text)
  self.title:setText(text or "")
end

function RenameView:SetControllerIndex(index)
  self.controller:setSelectedIndex(index or 0)
end

function RenameView:SetPlaceHolder(placeHolderStr)
  local input = self.nameEditBox:getFuiInput()
  if input then
    input:setPlaceHolder(placeHolderStr or "")
  end
end
