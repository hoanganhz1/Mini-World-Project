local AIEditorMainView = Class("AIEditorMainView", ClassList.UIBaseView)

function AIEditorMainView:Create(param)
  return ClassList.AIEditorMainView.new(param)
end

function AIEditorMainView:Init(param)
  self.super:Init(param)
end

function AIEditorMainView:InitView()
  self.widgets.globalIcon = self.root:getChild("globalIcon")
  self.widgets.batchMoveBtn = self.root:getChild("batchMoveBtn")
  self.widgets.closeBtn = self.root:getChild("closeBtn")
  self.widgets.debugBtn = self.root:getChild("debugBtn")
  self.widgets.runBtn = self.root:getChild("runBtn")
  self.widgets.rightList = self.root:getChild("rightList")
  self.widgets.searchMain = self.root:getChild("searchMain")
  self.widgets.inspector = self.root:getChild("inspector")
  self.widgets.selectorMainAnchor = self.root:getChildByPath("selectorMainAnchor")
  self.widgets.searchMainAnchor = self.root:getChildByPath("searchMainAnchor")
  self.widgets.treeList = self.root:getChild("treeList")
  self.widgets.deleteRange = self.root:getChildByPath("delete")
  self.widgets.deleteRangeBg = self.root:getChildByPath("delete.bg")
  self.widgets.deleteRangeFlg1 = self.root:getChildByPath("delete.normal")
  self.widgets.deleteRangeFlg2 = self.root:getChildByPath("delete.select")
  self.widgets.backBtn = self.root:getChildByPath("backBtn")
  self.widgets.forwardBtn = self.root:getChildByPath("forwardBtn")
  self.widgets.ReadModeBtn = self.root:getChild("readModeBtn")
  self.widgets.questionBtn = self.root:getChild("questionBtn")
  self.widgets.blockMask = self.root:getChild("blockMask")
  self.root:SetFrameStrata(FrameLevelDef.HIGH.Strata)
  self.root:SetFrameLevel(FrameLevelDef.HIGH.AIEditorNode)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
end

function AIEditorMainView:CtrlDeleteRange(visible, isInRange)
  self.widgets.deleteRange:setVisible(visible)
  if visible then
    self.widgets.deleteRangeFlg1:setVisible(not isInRange)
    self.widgets.deleteRangeFlg2:setVisible(isInRange)
    local uiUrl = "ui://ugc_visualcode/deleteRange"
    if isInRange then
      uiUrl = "ui://ugc_visualcode/deleteRangRed"
    end
    self.widgets.deleteRangeBg:setIcon(uiUrl)
  end
end

function AIEditorMainView:UpdateDebugBtnState()
  local AIEditorInterface = GetInst("AIEditorInterface")
  if not AIEditorInterface then
    return
  end
  local debugModeState = AIEditorInterface:GetDebugModeState()
  self.widgets.debugBtn:setSelected(debugModeState)
end

function AIEditorMainView:UpdateCmdBtn(backNum, forwardNum)
  self.widgets.backBtn:setTouchable(backNum ~= 0)
  self.widgets.forwardBtn:setTouchable(forwardNum ~= 0)
  self.widgets.backBtn:setIcon("ui://ugc_visualcode/btn_back_" .. (backNum == 0 and "2" or "1"))
  self.widgets.forwardBtn:setIcon("ui://ugc_visualcode/btn_forward_" .. (forwardNum == 0 and "2" or "1"))
end

function AIEditorMainView:GetQuestionBtnAndParent()
  return self.root, self.widgets.questionBtn
end

function AIEditorMainView:OpenTeachingList()
  if not GetInst("MiniUIManager"):IsShown("TeachingMessageAutoGen") then
    self:ShowTeachingMessage(false)
  else
    local teachingCtrl = GetInst("MiniUIManager"):GetCtrl("TeachingMessage")
    if teachingCtrl then
      if teachingCtrl:GetOnShowMessageType() ~= TeachingDef.message_type.page then
        teachingCtrl:CloseTeachingUI()
        self:ShowTeachingMessage(true)
      else
        teachingCtrl:HideMessageFrame()
      end
    end
  end
end

function AIEditorMainView:ShowTeachingMessage(isShowTips)
  local frameParam = {}
  frameParam.strata = FrameLevelDef.HIGH.Strata
  frameParam.level = FrameLevelDef.HIGH.ugcConfirmTip
  frameParam.disableOperateUI = true
  frameParam.from = "visualCode"
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ugc_teaching"
  })
  GetInst("MiniUIManager"):OpenUI("teachingmessage", "miniui/miniworld/ugc_teaching", "TeachingMessageAutoGen", frameParam)
  local teachingCtrl = GetInst("MiniUIManager"):GetCtrl("TeachingMessage")
  if teachingCtrl and self.widgets.questionBtn then
    local pos = self.widgets.questionBtn:getPosition()
    local worldPos = self.root:localToGlobal(pos)
    local size = self.widgets.questionBtn:getSize()
    teachingCtrl:SetMessageFramePos(worldPos.x - 5, worldPos.y + 3)
    teachingCtrl:ShowMessagePage(isShowTips)
  end
end

function AIEditorMainView:SetReadModeSelect(b)
  if b == nil or type(b) ~= "boolean" then
    return
  end
  if self.widgets.ReadModeBtn then
    self.widgets.ReadModeBtn:setSelected(b)
  end
end

function AIEditorMainView:SetBatchMoveModeSelect(b)
  if b == nil or type(b) ~= "boolean" then
    return
  end
  if self.widgets.batchMoveBtn then
    self.widgets.batchMoveBtn:setSelected(b)
  end
end
