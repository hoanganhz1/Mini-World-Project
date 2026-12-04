local OriginalChooseView = ClassEx("OriginalChooseView", ClassList.UIBaseView)

function OriginalChooseView:Create(param)
  return ClassList.OriginalChooseView.new(param)
end

function OriginalChooseView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(3000)
  end
end

function OriginalChooseView:GetHandleNodes()
  self.mainFrame = self.root:getChild("mainFrame")
  self.title = self.root:getChildByPath("mainFrame.frameHead.lbl_title")
  self.tableList = self.root:getChildByPath("mainFrame.list_tab")
  self.originList = self.root:getChildByPath("mainFrame.list_origin")
  self.classList = self.root:getChildByPath("mainFrame.list_class")
  self.frameList = self.root:getChildByPath("mainFrame.list_frame.List")
  self.frameName = self.root:getChildByPath("mainFrame.list_frame.Name")
  self.frameBackBtn = self.root:getChildByPath("mainFrame.list_frame.BackBtn")
  self.okBtn = self.root:getChildByPath("mainFrame.OkBtn")
  self.closeBtn = self.root:getChildByPath("mainFrame.frameHead.btn_close")
  self.deleteBtn = self.root:getChildByPath("mainFrame.frameHead.btn_delete")
  self.confirmDelBtn = self.root:getChildByPath("mainFrame.ConfirmDelBtn")
  self.originList:setVirtual()
  self.classList:setVirtual()
  self.frameList:setVirtual()
end

function OriginalChooseView:UpdateTitle(ChooseOriginalType)
  local title = self.title
  if ChooseOriginalType == "itemmodel" then
    title:setText(GetS(3759))
  elseif ChooseOriginalType == "blockmodel" then
    title:setText(GetS(4549))
  elseif ChooseOriginalType == "actormodel" then
    title:setText(GetS(3658))
  elseif ChooseOriginalType == "dropitem" then
    title:setText(GetS(3659))
  elseif ChooseOriginalType == "craftresult" then
    title:setText(GetS(3659))
  elseif ChooseOriginalType == "craftmaterial" then
    title:setText(GetS(3659))
  elseif ChooseOriginalType == "furnaceresult" then
    title:setText(GetS(3659))
  elseif ChooseOriginalType == "furnacematerial" then
    title:setText(GetS(3659))
  elseif ChooseOriginalType == "projectilemodel" then
    title:setText(GetS(3680))
  elseif ChooseOriginalType == "projectile" then
    title:setText(GetS(4542))
  elseif ChooseOriginalType == "bullet" then
    title:setText(GetS(4545))
  elseif ChooseOriginalType == "craft_tool" then
    title:setText(GetS(1553))
  elseif ChooseOriginalType == "atkbuff" then
    title:setText(GetS(1142))
  elseif ChooseOriginalType == "featureai" then
    title:setText(GetS(6300))
  elseif ChooseOriginalType == "featureitemskill" then
    title:setText(GetS(8506))
  elseif ChooseOriginalType == "ai_actor" then
    title:setText(GetS(6317))
  elseif ChooseOriginalType == "ai_block" then
    title:setText(GetS(6316))
  elseif ChooseOriginalType == "ai_food" then
    if MyModsEditorType == "actor" then
      title:setText(GetS(6318))
    elseif MyModsEditorType == "item" then
      title:setText(GetS(8625))
    end
  elseif ChooseOriginalType == "ai_buff" then
    title:setText(GetS(1142))
  elseif ChooseOriginalType == "ai_projectile" then
    title:setText(GetS(8613))
  elseif ChooseOriginalType == "ai_container" then
    title:setText(GetS(4684))
  elseif ChooseOriginalType == "ai_craft" then
    title:setText(GetS(4691))
  elseif ChooseOriginalType == "ai_targetblock" then
    title:setText(GetS(4686))
  elseif ChooseOriginalType == "ai_useitem" then
    title:setText(GetS(4630))
  elseif ChooseOriginalType == "ai_dropitem" then
    title:setText(GetS(3659))
  elseif ChooseOriginalType == "PlotIcon" then
    title:setText(GetS(11041))
  elseif ChooseOriginalType == "PlotItemID" then
    title:setText(GetS(8625))
  elseif ChooseOriginalType == "PlotInteractID" then
    title:setText(GetS(4676))
  elseif ChooseOriginalType == "TaskContents_Monster" then
    title:setText(GetS(6317))
  elseif ChooseOriginalType == "TaskContents_Item" then
    title:setText(GetS(3659))
  elseif ChooseOriginalType == "transferticket" then
    title:setText(GetS(3659))
  elseif ChooseOriginalType == "transferban" then
    title:setText(GetS(3659))
  elseif ChooseOriginalType == "StoreItem" then
    title:setText(GetS(3659))
  elseif ChooseOriginalType == "StoreAddItem" then
    title:setText(GetS(3659))
  elseif ChooseOriginalType == "PackAddItem" then
    title:setText(GetS(3659))
  elseif MyModsEditorType == "block" then
    title:setText(GetS(3960, GetS(3931)))
  elseif MyModsEditorType == "actor" then
    title:setText(GetS(3960, GetS(3932)))
  elseif MyModsEditorType == "item" then
    title:setText(GetS(3960, GetS(3933)))
  elseif MyModsEditorType == "craft" then
    title:setText(GetS(3960, GetS(1231)))
  elseif MyModsEditorType == "furnace" then
    title:setText(GetS(3960, GetS(1230)))
  elseif MyModsEditorType == "plot" then
    title:setText(GetS(3960, GetS(11006)))
  end
end
