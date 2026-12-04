local VisualCodeMainViewView = Class("VisualCodeMainViewView", ClassList.UIBaseView)

function VisualCodeMainViewView:Create(param)
  return ClassList.VisualCodeMainViewView.new(param)
end

function VisualCodeMainViewView:Init(param)
  self.super:Init(param)
end

function VisualCodeMainViewView:InitView()
  self.widgets.blockCode = self.root:getChild("blockCode")
  self.widgets.stageLayer = self.root:getChildByPath("stageLayer")
  self.widgets.leftBg = self.root:getChildByPath("leftBg")
  self.widgets.closeBtn = self.root:getChildByPath("closeBtn")
  self.widgets.showBtn = self.root:getChildByPath("showBtn")
  self.widgets.questionBtn = self.root:getChildByPath("questionBtn")
  self.widgets.debugBtn = self.root:getChildByPath("debugBtn")
  self.widgets.playBtn = self.root:getChildByPath("playBtn")
  self.widgets.backBtn = self.root:getChildByPath("backBtn")
  self.widgets.forwardBtn = self.root:getChildByPath("forwardBtn")
  self.widgets.selectorMainAnchor = self.root:getChildByPath("selectorMainAnchor")
  self.widgets.searchMainAnchor = self.root:getChildByPath("searchMainAnchor")
  self.widgets.deleteRange = self.root:getChildByPath("deleteRange")
  self.widgets.deleteRangeBg = self.root:getChildByPath("deleteRange.bg")
  self.widgets.deleteRangeFlg1 = self.root:getChildByPath("deleteRange.normal")
  self.widgets.deleteRangeFlg2 = self.root:getChildByPath("deleteRange.select")
  self.widgets.eventList = self.root:getChild("eventList")
  self.widgets.tempList = self.root:getChild("tempList")
  self.widgets.tempPreview = self.root:getChild("previewTmp")
  self.widgets.saveTips = self.root:getChild("saveTips")
  self.widgets.saveTempPreview = self.root:getChild("savePreviewTmp")
  self.widgets.actorName = self.root:getChild("actorName")
  self.widgets.actorNameText = self.root:getChildByPath("actorName.name")
  self.widgets.ArrangeMode = self.root:getChild("ArrangeModeBtn")
  self.widgets.ReadModeBtn = self.root:getChild("readModeBtn")
  self.widgets.BlockNumber = self.root:getChild("BlockNumber")
  self.widgets.blockMask = self.root:getChild("blockMask")
  self.widgets.saveTipBtn = self.root:getChild("btn_save_jump")
  local text_tip = self.widgets.saveTipBtn:getChild("text_tip")
  local bg = self.widgets.saveTipBtn:getChild("bg")
  text_tip:setText(string.format("%s [color=#2981ED]%s[/color]", GetS(305093), GetS(305094)))
  local bg_size = bg:getSize()
  self.widgets.saveTipBtn:setSize(bg_size.width, bg_size.height)
  if ClientCurGame:isInGame() then
    self.root:SetFrameStrata(FrameLevelDef.BACKGROUND.Strata)
    self.root:SetFrameLevel(FrameLevelDef.BACKGROUND.UgcVisualCode)
  end
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame)
  local icon = self.widgets.showBtn:getChild("actorIcon")
  GetInst("VisualCodeUIHelper"):RefreshItemIcon(icon)
end

function VisualCodeMainViewView:GetQuestionBtnAndParent()
  return self.root, self.widgets.questionBtn
end

function VisualCodeMainViewView:OpenTeachingList()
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

function VisualCodeMainViewView:ShowTeachingMessage(isShowTips)
  local frameParam = {}
  frameParam.strata = FS_MEDIUM
  frameParam.level = 13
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

function VisualCodeMainViewView:UpdateCmdBtn(backNum, forwardNum)
  self.widgets.backBtn:setTouchable(backNum ~= 0)
  self.widgets.forwardBtn:setTouchable(forwardNum ~= 0)
  self.widgets.backBtn:setIcon("ui://ugc_visualcode/btn_back_" .. (backNum == 0 and "2" or "1"))
  self.widgets.forwardBtn:setIcon("ui://ugc_visualcode/btn_forward_" .. (forwardNum == 0 and "2" or "1"))
end

function VisualCodeMainViewView:CtrlDeleteRange(visible, isInRange)
  if GetInst("VisualCodeInterface"):IsDebugMode() then
    visible = false
  end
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

function VisualCodeMainViewView:SetActioName(name)
  if self.widgets.actorNameText then
    self.widgets.actorNameText:setText(name or "")
  end
end

function VisualCodeMainViewView:SetArrangeModeSelect(b)
  if not b or type(b) ~= "boolean" then
    return
  end
  if self.widgets.ArrangeMode then
    self.widgets.ArrangeMode:setSelected(b)
  end
end

function VisualCodeMainViewView:SetReadModeSelect(b)
  if not b or type(b) ~= "boolean" then
    return
  end
  if self.widgets.ReadModeBtn then
    self.widgets.ReadModeBtn:setSelected(b)
  end
end
