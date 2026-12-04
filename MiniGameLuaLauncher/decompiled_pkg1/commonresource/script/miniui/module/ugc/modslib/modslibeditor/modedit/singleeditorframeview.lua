local SingleEditorFrameView = ClassEx("SingleEditorFrameView", ClassList.UIBaseView)

function SingleEditorFrameView:Create(param)
  return ClassList.SingleEditorFrameView.new(param)
end

function SingleEditorFrameView:Init(param)
end

function SingleEditorFrameView:InitView()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(2300)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.savefornewbtn = self.widgets.singleEditorFrameSaveForNewBtn
  self.titlename = self.widgets.singleEditorFrameTitle:getChild("Name")
  self.editorModelView = self.root:getChildByPath("SingleEditorFrameBaseSet.NewEditorModelView")
  if self.editorModelView.setAutoFreeModel then
    self.editorModelView:setAutoFreeModel(false)
  end
  self.base_set = self.root:getChild("SingleEditorFrameBaseSet")
  self.base_set_common = self.base_set:getChild("Common")
  self.base_set_furnace = self.base_set:getChild("Furnace")
  self.base_set_craft = self.base_set:getChild("Craft")
  self.base_set_store = self.base_set:getChild("Store")
  self.base_set_status = self.base_set:getChild("Status")
  self.m_switchoverbtn = self.widgets.singleEditorFrameSwitchOverBtn
  self.m_Resetbtn = self.widgets.singleEditorFrameResetBtn
  self.common_downloadIcon = self.base_set_common:getChildByPath("SelModel.Btn1.DownloadIcon")
  self.common_signTag = self.base_set_common:getChildByPath("SelModel.Btn1.SighTag")
  self.equit_btnSignTag = self.base_set_common:getChildByPath("EditEquip.SighTag")
  local prodNumName = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.ProdNum.Name")
  local uiskin = SkinConfigCtrl.getCurUseSkinId() - 1
  local uiBkg = self.root:getChild("SingleEditorFrameBkg1")
  if uiskin ~= 3 then
    uiBkg:setColor({
      r = 255,
      g = 255,
      b = 255
    })
  end
  self.modpaketid = ""
  self.widgets.singleEditorFrameBaseSetCraftToolText = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.ToolText")
  self.widgets.singleEditorFrameBaseSetCraftResult = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Result")
  self.widgets.singleEditorFrameBaseSetCraftResultNum = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Result.Num")
  self.widgets.singleEditorFrameBaseSetCraftTool = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Tool")
  self.widgets.singleEditorFrameBaseSetCraftToolNum = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Tool.Num")
  self.widgets.singleEditorFrameBaseSetCraftToolIcon = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Tool.Icon")
  self.widgets.singleEditorFrameBaseSetCraftToolAddIcon = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Tool.AddIcon")
  self.widgets.singleEditorFrameBaseSetCraftToolName = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Tool.Name")
  self.widgets.singleEditorFrameBaseSetCraftResultIcon = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Result.Icon")
  self.widgets.singleEditorFrameBaseSetCraftResultAddIcon = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Result.AddIcon")
  self.widgets.singleEditorFrameBaseSetCraftResultNum = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Result.Num")
  self.widgets.singleEditorFrameBaseSetCraftResultName = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Result.Name")
  self.widgets.singleEditorFrameBaseSetCraftType = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Type")
  self.widgets.singleEditorFrameBaseSetCraftTypeName = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Type.Name")
  self.widgets.singleEditorFrameBaseSetCraftTypeBtnName = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Type.Btn.Name")
  self.widgets.singleEditorFrameBaseSetCraftProdNum = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.ProdNum")
  self.widgets.singleEditorFrameBaseSetCraftProdNumValBG = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.ProdNum.ValBG")
  self.widgets.singleEditorFrameBaseSetCraftProdNumValBG:setWidth(50)
  self.widgets.singleEditorFrameBaseSetCraftProdNumName = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.ProdNum.Name")
  self.widgets.singleEditorFrameBaseSetCraftProdNumDesc = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.ProdNum.Desc")
  self.widgets.singleEditorFrameBaseSetCraftProdNumBar = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.ProdNum.Bar")
  self.widgets.singleEditorFrameBaseSetCraftProdNumBar:setMouseWheelEnabled(false)
  self:addEventListener(self.widgets.singleEditorFrameBaseSetCraftProdNumBar, UIEventType_Changed, "NewEditorSliderTemplateBar_OnValueChanged")
  self.widgets.singleEditorFrameBaseSetCraftProdNumVal = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.ProdNum.Val")
  self.widgets.singleEditorFrameBaseSetCraftProdNumRichName = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.ProdNum.RichName")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetCraftProdNumRichName, UIEventType_Click, "NewEditorSliderTemplateRichName_OnClick")
  self.widgets.singleEditorFrameBaseSetCraftResultDesc = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.ResultDesc")
  self.widgets.singleEditorFrameBaseSetFurnaceMaterialDesc = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.MaterialDesc")
  self.widgets.singleEditorFrameBaseSetFurnaceMaterial = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Material")
  self.widgets.singleEditorFrameBaseSetFurnaceMaterialNum = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Material.Num")
  self.widgets.singleEditorFrameBaseSetFurnaceMaterialName = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Material.Name")
  self.widgets.singleEditorFrameBaseSetFurnaceMaterialIcon = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Material.Icon")
  self.widgets.singleEditorFrameBaseSetFurnaceMaterialAddIcon = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Material.AddIcon")
  self.widgets.singleEditorFrameBaseSetFurnaceHeat = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Heat")
  self.widgets.singleEditorFrameBaseSetFurnaceHeatValBG = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Heat.ValBG")
  self.widgets.singleEditorFrameBaseSetFurnaceHeatValBG:setWidth(85)
  self.widgets.singleEditorFrameBaseSetFurnaceHeatName = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Heat.Name")
  self.widgets.singleEditorFrameBaseSetFurnaceHeatDesc = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Heat.Desc")
  self.widgets.singleEditorFrameBaseSetFurnaceHeatVal = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Heat.Val")
  self.widgets.singleEditorFrameBaseSetFurnaceHeatBar = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Heat.Bar")
  self.widgets.singleEditorFrameBaseSetFurnaceHeatBar:setMouseWheelEnabled(false)
  self:addEventListener(self.widgets.singleEditorFrameBaseSetFurnaceHeatBar, UIEventType_Changed, "NewEditorSliderTemplateBar_OnValueChanged")
  self.widgets.singleEditorFrameBaseSetFurnaceHeatRichName = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Heat.RichName")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetFurnaceHeatRichName, UIEventType_Click, "NewEditorSliderTemplateRichName_OnClick")
  self.widgets.singleEditorFrameBaseSetFurnaceBurnTime = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.BurnTime")
  self.widgets.singleEditorFrameBaseSetFurnaceBurnTimeValBG = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.BurnTime.ValBG")
  self.widgets.singleEditorFrameBaseSetFurnaceBurnTimeValBG:setWidth(85)
  self.widgets.singleEditorFrameBaseSetFurnaceBurnTimeName = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.BurnTime.Name")
  self.widgets.singleEditorFrameBaseSetFurnaceBurnTimeDesc = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.BurnTime.Desc")
  self.widgets.singleEditorFrameBaseSetFurnaceBurnTimeVal = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.BurnTime.Val")
  self.widgets.singleEditorFrameBaseSetFurnaceBurnTimeBar = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.BurnTime.Bar")
  self.widgets.singleEditorFrameBaseSetFurnaceBurnTimeBar:setMouseWheelEnabled(false)
  self:addEventListener(self.widgets.singleEditorFrameBaseSetFurnaceBurnTimeBar, UIEventType_Changed, "NewEditorSliderTemplateBar_OnValueChanged")
  self.widgets.singleEditorFrameBaseSetFurnaceBurnTimeRichName = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.BurnTime.RichName")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetFurnaceBurnTimeRichName, UIEventType_Click, "NewEditorSliderTemplateRichName_OnClick")
  self.widgets.singleEditorFrameBaseSetFurnaceProvideHeat = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.ProvideHeat")
  self.widgets.singleEditorFrameBaseSetFurnaceProvideHeatValBG = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.ProvideHeat.ValBG")
  self.widgets.singleEditorFrameBaseSetFurnaceProvideHeatValBG:setWidth(85)
  self.widgets.singleEditorFrameBaseSetFurnaceProvideHeatName = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.ProvideHeat.Name")
  self.widgets.singleEditorFrameBaseSetFurnaceProvideHeatDesc = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.ProvideHeat.Desc")
  self.widgets.singleEditorFrameBaseSetFurnaceProvideHeatVal = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.ProvideHeat.Val")
  self.widgets.singleEditorFrameBaseSetFurnaceProvideHeatBar = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.ProvideHeat.Bar")
  self.widgets.singleEditorFrameBaseSetFurnaceProvideHeatBar:setMouseWheelEnabled(false)
  self:addEventListener(self.widgets.singleEditorFrameBaseSetFurnaceProvideHeatBar, UIEventType_Changed, "NewEditorSliderTemplateBar_OnValueChanged")
  self.widgets.singleEditorFrameBaseSetFurnaceProvideHeatRichName = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.ProvideHeat.RichName")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetFurnaceProvideHeatRichName, UIEventType_Click, "NewEditorSliderTemplateRichName_OnClick")
  self.widgets.singleEditorFrameBaseSetFurnaceResultDesc = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.ResultDesc")
  self.widgets.singleEditorFrameBaseSetFurnaceCanBurn = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.CanBurn")
  self.widgets.singleEditorFrameBaseSetFurnaceCanBurnName = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.CanBurn.Name")
  self.widgets.singleEditorFrameBaseSetFurnaceResult = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Result")
  self.widgets.singleEditorFrameBaseSetFurnaceResultNum = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Result.Num")
  self.widgets.singleEditorFrameBaseSetFurnaceResultNumVal = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Result.Num.Val")
  self.widgets.singleEditorFrameBaseSetFurnaceResultName = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Result.Name")
  self.widgets.singleEditorFrameBaseSetFurnaceResultIcon = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Result.Icon")
  self.widgets.singleEditorFrameBaseSetFurnaceResultAddIcon = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Result.AddIcon")
  local ValEditBtn = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Result.Num.ValEditBtn")
  self:addEventListener(ValEditBtn, UIEventType_Click, "SingleSelBtnTemplateNumValEditBtnClick")
  local ValEdit = self.root:getChildByPath("SingleEditorFrameBaseSet.Furnace.Result.Num.ValEdit")
  self:addEventListener(ValEdit, UIEventType_LostFocus, "SingleSelBtnTemplateNumValEditLostFocus")
  self.widgets.singleEditorFrameBaseSetStatus = self.root:getChildByPath("SingleEditorFrameBaseSet.Status")
  self.widgets.singleEditorFrameBaseSetStatusNameEdit = self.root:getChildByPath("SingleEditorFrameBaseSet.Status.NameEdit")
  self.widgets.singleEditorFrameBaseSetStatusDescTip = self.root:getChildByPath("SingleEditorFrameBaseSet.Status.DescTip")
  self.widgets.singleEditorFrameBaseSetStatusSelModel = self.root:getChildByPath("SingleEditorFrameBaseSet.Status.SelModel")
  self.widgets.singleEditorFrameRightTopTitle = self.root:getChildByPath("SingleEditorFrameRightTopTitle")
  self.widgets.btAvailableListFrameRoot = self.root:getChild("bt_available_list_frame")
  self.widgets.btDeleteConfirmFrameRoot = self.root:getChild("delete_confirm_frame")
  self.widgets.renameFrameRoot = self.root:getChild("rename_frame")
  self.widgets.moreOptFrameRoot = self.root:getChild("moreopt_frame")
  self:InitAvailableListFrame()
  self:InitDeleteConfirmFrame()
  self:InitRenameFrame()
  self:InitMoreOptFrame()
  self.widgets.singleEditorFeaturePlane = self.widgets.singleEditorFeature:getChildAt(0)
  self.widgets.singleEditorFeatureLine = self.widgets.singleEditorFeaturePlane:getChild("Line")
  self.widgets.singleEditorFeatureOption1 = self.widgets.singleEditorFeaturePlane:getChild("Option1")
  self.widgets.singleEditorFeatureOption1Name = self.widgets.singleEditorFeatureOption1:getChild("Name")
  self.widgets.singleEditorFeatureOption1Btn = self.widgets.singleEditorFeatureOption1:getChild("Btn")
  self.widgets.singleEditorFeatureAIBindBtn = self.widgets.singleEditorFeaturePlane:getChild("bind_btn")
  self:addEventListener(self.widgets.singleEditorFeatureAIBindBtn, UIEventType_Click, "SingleEditorFeatureBindBtn_Click")
  self.widgets.singleEditorFeatureAIBindedBtn = self.widgets.singleEditorFeaturePlane:getChild("binded_btn")
  self:addEventListener(self.widgets.singleEditorFeatureAIBindedBtn, UIEventType_Click, "SingleEditorFeatureBindedBtn_Click")
  self.widgets.singleEditorFeatureAIBindedBTMoreOpBtn = self.widgets.singleEditorFeaturePlane:getChildByPath("binded_btn.more_btn")
  self:addEventListener(self.widgets.singleEditorFeatureAIBindedBTMoreOpBtn, UIEventType_Click, "SingleEditorFeatureBindedBTMoreOpBtn_Click")
  self.widgets.singleEditorFeatureAIBindedBtnTitle = self.widgets.singleEditorFeatureAIBindedBtn:getChild("title")
  if self.widgets.singleEditorFeatureOption1Btn then
    self.widgets.singleEditorFeatureOption1BtnName = self.widgets.singleEditorFeatureOption1Btn:getChild("Name")
    self:addEventListener(self.widgets.singleEditorFeatureOption1Btn, UIEventType_Click, "SingleEditorFeatureOptionBtn_Click")
  end
  self.widgets.singleEditorFeatureLine1 = self.widgets.singleEditorFeaturePlane:getChild("Line1")
  self.widgets.singleEditorFeatureLineHelpBtn = self.widgets.singleEditorFeatureLine:getChild("HelpBtn")
  self:addEventListener(self.widgets.singleEditorFeatureLineHelpBtn, UIEventType_Click, "SingleEditorFeatureHelpBtn_OnClick")
  self.widgets.singleEditorFeatureLineTitle = self.widgets.singleEditorFeatureLine:getChild("Title")
  self.widgets.singleEditorFeatureLine1Title = self.widgets.singleEditorFeatureLine1:getChild("Title")
  self.widgets.singleEditorFeatureItemAdd = self.widgets.singleEditorFeaturePlane:getChild("ItemAdd")
  self:addEventListener(self.widgets.singleEditorFeatureItemAdd, UIEventType_Click, "SingleEditorFrameFeatureItemAddBtn_OnClick")
  self.widgets.singleEditorFeatureItemAddDesc = self.widgets.singleEditorFeatureItemAdd:getChild("Desc")
  self.widgets.singleEditorFrameTaskTip = self.root:getChild("SingleEditorFrameTaskTip")
  self.widgets.singleEditorFramePackTip = self.root:getChild("SingleEditorFramePackTip")
  self.widgets.singleEditorFrameSelect = self.root:getChild("SingleEditorFrameSelect")
  self.widgets.singleEditorFrameProbability = self.root:getChild("SingleEditorFrameProbability")
  self.widgets.singleEditorFramePackBkg = self.root:getChild("SingleEditorFramePackBkg")
  local singleEditorNPCStoreItemSetPlane = self.widgets.singleEditorNPCStoreItemSet:getChildAt(0)
  self.widgets.singleEditorNPCStoreItemSetPlane = singleEditorNPCStoreItemSetPlane
  self.widgets.singleEditorNPCStoreItemSetItemAdd = singleEditorNPCStoreItemSetPlane:getChild("ItemAdd")
  self.widgets.singleEditorNPCStoreItemSetItemAddNewBtn = singleEditorNPCStoreItemSetPlane:getChildByPath("ItemAdd.NewBtn")
  self:addEventListener(self.widgets.singleEditorNPCStoreItemSetItemAddNewBtn, UIEventType_Click, "EditorSelBtnTemplate_OnClick")
  self.widgets.singleEditorNPCStoreItemSetTitle = singleEditorNPCStoreItemSetPlane:getChild("Title")
  self.widgets.singleEditorPackagePlane = self.widgets.singleEditorPackage:getChildAt(0)
  self.widgets.singleEditorPackageAdd = self.widgets.singleEditorPackagePlane:getChild("Add")
  self:addEventListener(self.widgets.singleEditorPackageAdd, UIEventType_Click, "NewEditorFeaturePackageAddNewBtn_OnClick")
  self.widgets.singleEditorAttrBoxPlane = self.widgets.singleEditorAttrBox:getChildAt(0)
  self.widgets.singleEditorFrameBaseSet = self.root:getChildByPath("SingleEditorFrameBaseSet")
  self.widgets.singleEditorFrameBaseSetNewEditorModelView = self.widgets.singleEditorFrameBaseSet:getChild("NewEditorModelView")
  self.widgets.singleEditorFrameBaseSetNewSingleEditorIcon = self.widgets.singleEditorFrameBaseSet:getChild("NewSingleEditorIcon")
  self.widgets.singleEditorFrameBaseSetTopName = self.widgets.singleEditorFrameBaseSet:getChild("TopName")
  self.widgets.singleEditorFrameBaseSetLine1 = self.widgets.singleEditorFrameBaseSet:getChild("Line1")
  self.widgets.singleEditorFrameBaseSetLine2 = self.widgets.singleEditorFrameBaseSet:getChild("Line2")
  self.widgets.singleEditorFrameBaseSetModelBorder = self.widgets.singleEditorFrameBaseSet:getChild("ModelBorder")
  self.widgets.singleEditorFrameBaseSetShowModelBtn = self.widgets.singleEditorFrameBaseSet:getChild("ShowModelBtn")
  self.widgets.singleEditorFrameBaseSetShowModelBtnName = self.widgets.singleEditorFrameBaseSet:getChildByPath("ShowModelBtn.Name")
  self.widgets.singleEditorFrameBaseSetShowModelBtnTick = self.widgets.singleEditorFrameBaseSet:getChildByPath("ShowModelBtn.Tick")
  self.widgets.singleEditorFrameBaseSetCommon = self.root:getChildByPath("SingleEditorFrameBaseSet.Common")
  self.widgets.singleEditorFrameBaseSetCommonNameEdit = self.widgets.singleEditorFrameBaseSetCommon:getChild("NameEdit")
  setNeedFilterText(self.widgets.singleEditorFrameBaseSetCommonNameEdit)
  self:addEventListener(self.widgets.singleEditorFrameBaseSetCommonNameEdit, UIEventType_LostFocus, "SingleEditorBaseSetNameEdit_OnFocusLost")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetCommonNameEdit, UIEventType_TabToNext, "SingleEditorBaseSetNameEdit_OnTabPressed")
  self.widgets.singleEditorFrameBaseSetCommonNameDisplay = self.widgets.singleEditorFrameBaseSetCommon:getChild("NameDisplay")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetCommonNameDisplay, UIEventType_Click, "SingleEditorBaseSetTopNameDisplay")
  self.widgets.singleEditorFrameBaseSetCommonNameDisplayShowIcon = self.widgets.singleEditorFrameBaseSetCommon:getChildByPath("NameDisplay.ShowIcon")
  self.widgets.singleEditorFrameBaseSetCommonNameDisplayHideIcon = self.widgets.singleEditorFrameBaseSetCommon:getChildByPath("NameDisplay.HideIcon")
  self.widgets.singleEditorFrameBaseSetCommonDescTip = self.widgets.singleEditorFrameBaseSetCommon:getChild("DescTip")
  self.widgets.singleEditorFrameBaseSetCommonDesc = self.widgets.singleEditorFrameBaseSetCommon:getChild("Desc")
  self.widgets.singleEditorFrameBaseSetCommonDescPlane = self.widgets.singleEditorFrameBaseSetCommonDesc:getChildAt(0)
  self.widgets.singleEditorFrameBaseSetCommonDescEdit = self.widgets.singleEditorFrameBaseSetCommonDescPlane:getChildByPath("DescEdit.DescEdit")
  setNeedFilterText(self.widgets.singleEditorFrameBaseSetCommonDescEdit)
  self:addEventListener(self.widgets.singleEditorFrameBaseSetCommonDescEdit, UIEventType_LostFocus, "SingleEditorBaseSetDescEdit_OnFocusLost")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetCommonDescEdit, UIEventType_GainFocus, "SingleEditorBaseSetDescEdit_OnFocusGained")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetCommonDescEdit, UIEventType_TextChange, "SingleEditorBaseSetDescEdit_OnTextSet")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetCommonDescEdit, UIEventType_TabToNext, "SingleEditorBaseSetDescEdit_OnTabPressed")
  self.widgets.singleEditorFrameBaseSetCommonDescDisplay = self.widgets.singleEditorFrameBaseSetCommon:getChild("DescDisplay")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetCommonDescDisplay, UIEventType_Click, "SingleEditorBaseSetTopNameDisplay")
  self.widgets.singleEditorFrameBaseSetCommonDescDisplayShowIcon = self.widgets.singleEditorFrameBaseSetCommon:getChildByPath("DescDisplay.ShowIcon")
  self.widgets.singleEditorFrameBaseSetCommonDescDisplayHideIcon = self.widgets.singleEditorFrameBaseSetCommon:getChildByPath("DescDisplay.HideIcon")
  self.widgets.singleEditorFrameBaseSetCommonTranslateName = self.widgets.singleEditorFrameBaseSetCommon:getChild("TranslateName")
  self.widgets.singleEditorFrameBaseSetCommonTranslateNameIcon = self.widgets.singleEditorFrameBaseSetCommon:getChildByPath("TranslateName.Icon")
  self.widgets.singleEditorFrameBaseSetCommonTranslateDesc = self.widgets.singleEditorFrameBaseSetCommon:getChild("TranslateDesc")
  self.widgets.singleEditorFrameBaseSetCommonTranslateDescIcon = self.widgets.singleEditorFrameBaseSetCommon:getChildByPath("TranslateDesc.Icon")
  self.widgets.singleEditorFrameBaseSetCommonSelModel = self.widgets.singleEditorFrameBaseSetCommon:getChild("SelModel")
  self.widgets.singleEditorFrameBaseSetCommonSelModelBtn1 = self.widgets.singleEditorFrameBaseSetCommon:getChildByPath("SelModel.Btn1")
  self.widgets.singleEditorFrameBaseSetCommonSelModelBtn1Icon = self.widgets.singleEditorFrameBaseSetCommon:getChildByPath("SelModel.Btn1.Icon")
  self.widgets.singleEditorFrameBaseSetCommonSelModelName = self.widgets.singleEditorFrameBaseSetCommon:getChildByPath("SelModel.Name")
  self.widgets.singleEditorFrameBaseSetCommonModelScale = self.widgets.singleEditorFrameBaseSetCommon:getChildByPath("ModelScale")
  self.widgets.singleEditorFrameBaseSetCommonModelScaleName = self.widgets.singleEditorFrameBaseSetCommon:getChildByPath("ModelScale.Name")
  self.widgets.singleEditorFrameBaseSetCommonModelScaleVal = self.widgets.singleEditorFrameBaseSetCommon:getChildByPath("ModelScale.Val")
  self.widgets.singleEditorFrameBaseSetCommonModelScaleDesc = self.widgets.singleEditorFrameBaseSetCommon:getChildByPath("ModelScale.Desc")
  self.widgets.singleEditorFrameBaseSetCommonModelScaleBar = self.widgets.singleEditorFrameBaseSetCommon:getChildByPath("ModelScale.Bar")
  self.widgets.singleEditorFrameBaseSetCommonModelScaleBar:setMouseWheelEnabled(false)
  self:addEventListener(self.widgets.singleEditorFrameBaseSetCommonModelScaleBar, UIEventType_Changed, "NewEditorSliderTemplateBar_OnValueChanged")
  self.widgets.singleEditorFrameBaseSetCommonEditEquip = self.widgets.singleEditorFrameBaseSetCommon:getChildByPath("EditEquip")
  self.widgets.singleEditorFrameBaseSetCommonSelectEquipSlot = self.widgets.singleEditorFrameBaseSetCommon:getChildByPath("SelectEquipSlot")
  self.widgets.singleEditorFrameBaseSetCommonSelectEquipSlotBtntitle = self.widgets.singleEditorFrameBaseSetCommon:getChildByPath("SelectEquipSlot.Btn.title")
  self.widgets.singleEditorFrameBaseSetNPCPlot = self.root:getChildByPath("SingleEditorFrameBaseSet.NPCPlot")
  self.widgets.singleEditorFrameBaseSetNPCPlotPlane = self.widgets.singleEditorFrameBaseSetNPCPlotList:getChildAt(0)
  self.widgets.singleEditorFrameBaseSetNPCPlotIcon = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Icon")
  self.widgets.singleEditorFrameBaseSetNPCPlotIconBtn1 = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Icon.Btn1")
  self.widgets.singleEditorFrameBaseSetNPCPlotIconBtn1:setCustomData(2)
  self.widgets.singleEditorFrameBaseSetNPCPlotIconBtn1Icon = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Icon.Btn1.Icon")
  self.widgets.singleEditorFrameBaseSetNPCPlotIconBtn1AddIcon = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Icon.Btn1.AddIcon")
  self.widgets.singleEditorFrameBaseSetNPCPlotIconBtn1Btn = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Icon.Btn1.Btn")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotIconBtn1Btn, UIEventType_Click, "SingleSelBtnTemplate_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotIconBtn1Del = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Icon.Btn1.Del")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotIconBtn1Del, UIEventType_Click, "SingleSelBtnTemplateDel_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotIconBtn1Num = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Icon.Btn1.Num")
  self.widgets.singleEditorFrameBaseSetNPCPlotIconBtn1NumLeftBtn = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Icon.Btn1.Num.LeftBtn")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotIconBtn1NumLeftBtn, UIEventType_Click, "SingleSelBtnTemplateNumLeftBtn_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotIconBtn1NumRightBtn = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Icon.Btn1.Num.RightBtn")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotIconBtn1NumRightBtn, UIEventType_Click, "SingleSelBtnTemplateNumRightBtn_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotIconBtn1Name = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Icon.Btn1.Name")
  self.widgets.singleEditorFrameBaseSetNPCPlotTarget = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Target")
  self.widgets.singleEditorFrameBaseSetNPCPlotTargetTitle = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Target.Title")
  self.widgets.singleEditorFrameBaseSetNPCPlotTargetTitle:setText(GetS(11029))
  self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1 = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Target.Btn1")
  self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1:setCustomData(5)
  self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1Icon = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Target.Btn1.Icon")
  self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1AddIcon = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Target.Btn1.AddIcon")
  self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1Btn = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Target.Btn1.Btn")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1Btn, UIEventType_Click, "SingleSelBtnTemplate_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1Del = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Target.Btn1.Del")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1Del, UIEventType_Click, "SingleSelBtnTemplateDel_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1Num = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Target.Btn1.Num")
  self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1NumLeftBtn = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Target.Btn1.Num.LeftBtn")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1NumLeftBtn, UIEventType_Click, "SingleSelBtnTemplateNumLeftBtn_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1NumRightBtn = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Target.Btn1.Num.RightBtn")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1NumRightBtn, UIEventType_Click, "SingleSelBtnTemplateNumRightBtn_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1Name = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Target.Btn1.Name")
  self.widgets.singleEditorFrameBaseSetNPCPlotNameEditEdit = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("NameEdit.Edit")
  setNeedFilterText(self.widgets.singleEditorFrameBaseSetNPCPlotNameEditEdit)
  self.widgets.singleEditorFrameBaseSetNPCPlotCondition = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Condition")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionBtn = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Condition.Btn")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionBtn:setCustomData(3)
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotConditionBtn, UIEventType_Click, "NewSingleOptionBtnTemplate_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionBtntitle = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Condition.Btn.title")
  self.widgets.singleEditorFrameBaseSetNPCPlotTitle = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Title")
  self.widgets.singleEditorFrameBaseSetNPCPlotNameEdit = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("NameEdit")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamTask = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamTask")
  for i = 1, 3 do
    local indexTask = self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamTask:getChild(tostring(i))
    indexTask:setCustomData(5 + i)
    local indexTaskBtn = indexTask:getChildByPath("Btn")
    indexTaskBtn:setCustomData(5 + i)
    self:addEventListener(indexTaskBtn, UIEventType_Click, "NewSingleOptionBtnTemplate_OnClick")
  end
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTime = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamStartTime")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTime:setCustomData(9)
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTimeBar = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamStartTime.Bar")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTimeBar:setMouseWheelEnabled(false)
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTimeBar, UIEventType_Changed, "NewEditorSliderTemplateBar_OnValueChanged")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTimeLeftBtn = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamStartTime.LeftBtn")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTimeLeftBtn, UIEventType_Click, "NewEditorSliderTemplateLeftBtn_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTimeRightBtn = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamStartTime.RightBtn")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTimeRightBtn, UIEventType_Click, "NewEditorSliderTemplateRightBtn_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTimeVal = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamStartTime.Val")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTimeDesc = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamStartTime.Desc")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTimeName = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamStartTime.Name")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTimeRichName = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamStartTime.RichName")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTimeRichName, UIEventType_Click, "NewEditorSliderTemplateRichName_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTime = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamEndTime")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTime:setCustomData(10)
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTimeBar = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamEndTime.Bar")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTimeBar:setMouseWheelEnabled(false)
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTimeBar, UIEventType_Changed, "NewEditorSliderTemplateBar_OnValueChanged")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTimeLeftBtn = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamEndTime.LeftBtn")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTimeLeftBtn, UIEventType_Click, "NewEditorSliderTemplateLeftBtn_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTimeRightBtn = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamEndTime.RightBtn")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTimeRightBtn, UIEventType_Click, "NewEditorSliderTemplateRightBtn_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTimeVal = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamEndTime.Val")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTimeDesc = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamEndTime.Desc")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTimeName = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamEndTime.Name")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTimeRichName = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamEndTime.RichName")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTimeRichName, UIEventType_Click, "NewEditorSliderTemplateRichName_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItem = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamItem")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItem:setCustomData(11)
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemTitle = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamItem.Title")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemTitle:setText(GetS(11037))
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemBtn1 = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamItem.Btn1")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemBtn1:setCustomData(11)
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemBtn1Btn = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamItem.Btn1.Btn")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemBtn1Btn, UIEventType_Click, "SingleSelBtnTemplate_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemBtn1Del = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamItem.Btn1.Del")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemBtn1Del, UIEventType_Click, "SingleSelBtnTemplateDel_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemBtn1Name = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamItem.Btn1.Name")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemBtn1AddIcon = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamItem.Btn1.AddIcon")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemBtn1Num = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamItem.Btn1.Num")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemBtn1NumLeftBtn = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamItem.Btn1.Num.LeftBtn")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemBtn1NumLeftBtn, UIEventType_Click, "SingleSelBtnTemplateNumLeftBtn_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemBtn1NumRightBtn = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamItem.Btn1.Num.RightBtn")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemBtn1NumRightBtn, UIEventType_Click, "SingleSelBtnTemplateNumRightBtn_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemBtn1Icon = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamItem.Btn1.Icon")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantity = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamItemQuantity")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantity:setCustomData(12)
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantityBar = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamItemQuantity.Bar")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantityBar:setMouseWheelEnabled(false)
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantityBar, UIEventType_Changed, "NewEditorSliderTemplateBar_OnValueChanged")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantityLeftBtn = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamItemQuantity.LeftBtn")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantityLeftBtn, UIEventType_Click, "NewEditorSliderTemplateLeftBtn_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantityRightBtn = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamItemQuantity.RightBtn")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantityRightBtn, UIEventType_Click, "NewEditorSliderTemplateRightBtn_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantityVal = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamItemQuantity.Val")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantityDesc = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamItemQuantity.Desc")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantityName = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamItemQuantity.Name")
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantityRichName = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("ConditionParamItemQuantity.RichName")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantityRichName, UIEventType_Click, "NewEditorSliderTemplateRichName_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotTalk = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Talk")
  self.widgets.singleEditorFrameBaseSetNPCPlotTalkTitle = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Talk.Title")
  self.widgets.singleEditorFrameBaseSetNPCPlotTalkTitle:setText(GetS(11028))
  self.widgets.singleEditorFrameBaseSetNPCPlotTalkBtn = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Talk.Btn")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetNPCPlotTalkBtn, UIEventType_Click, "NewSingleOptionBtnTemplate_OnClick")
  self.widgets.singleEditorFrameBaseSetNPCPlotTalkBtn:setCustomData(4)
  self.widgets.singleEditorFrameBaseSetNPCPlotTalkBtntitle = self.widgets.singleEditorFrameBaseSetNPCPlotPlane:getChildByPath("Talk.Btn.title")
  self.widgets.singleEditorInteractionPlane = self.widgets.singleEditorInteraction:getChildAt(0)
  self.widgets.singleEditorInteractionLine = self.widgets.singleEditorInteractionPlane:getChildByPath("Line")
  self.widgets.singleEditorInteractionLineHelpBtn = self.widgets.singleEditorInteractionPlane:getChildByPath("Line.HelpBtn")
  self:addEventListener(self.widgets.singleEditorInteractionLineHelpBtn, UIEventType_Click, "SingleEditorFeatureHelpBtn_OnClick")
  self.widgets.singleEditorInteractionLineTitle = self.widgets.singleEditorInteractionPlane:getChildByPath("Line.Title")
  self.widgets.singleEditorInteractionHelpBtn = self.widgets.singleEditorInteractionPlane:getChildByPath("HelpBtn")
  self:addEventListener(self.widgets.singleEditorInteractionHelpBtn, UIEventType_Click, "SingleEditorInteractionHelpBtn_OnClick")
  self.widgets.singleEditorInteractionDialogue = self.widgets.singleEditorInteractionPlane:getChildByPath("Dialogue")
  self.widgets.singleEditorInteractionDialogueEdit = self.widgets.singleEditorInteractionPlane:getChildByPath("Dialogue.Edit")
  setNeedFilterText(self.widgets.singleEditorInteractionDialogueEdit)
  self:addEventListener(self.widgets.singleEditorInteractionDialogueEdit, UIEventType_LostFocus, "SingleEditorInteractionEditBtn_OnFocusLost")
  self.widgets.singleEditorInteractionItem0 = self.widgets.singleEditorInteractionPlane:getChildByPath("Item0")
  self.widgets.singleEditorInteractionItem0SwitchBtn = self.widgets.singleEditorInteractionPlane:getChildByPath("Item0.SwitchBtn")
  self:addEventListener(self.widgets.singleEditorInteractionItem0SwitchBtn, UIEventType_Click, "OpenStore_SwitchBtn_OnMouseUp")
  self.widgets.singleEditorInteractionItem0EditBtn = self.widgets.singleEditorInteractionPlane:getChildByPath("Item0.EditBtn")
  self:addEventListener(self.widgets.singleEditorInteractionItem0EditBtn, UIEventType_Click, "SingleEditorFrameOpenStoreItemEditBtn_OnClick")
  self.widgets.singleEditorInteractionNPCStoreAddItemBtn = self.widgets.singleEditorInteractionPlane:getChildByPath("NPCStoreAddItemBtn")
  self.widgets.singleEditorInteractionNPCStoreAddItemBtnDesc = self.widgets.singleEditorInteractionPlane:getChildByPath("NPCStoreAddItemBtn.Desc")
  self.widgets.singleEditorInteractionNPCStoreAddItemBtnDesc:setText(GetS(21699))
  self:addEventListener(self.widgets.singleEditorInteractionNPCStoreAddItemBtn, UIEventType_Click, "NPCStoreAddItemBtn_OnClick")
  self.widgets.singleEditorFrameBaseSetStore = self.root:getChildByPath("SingleEditorFrameBaseSet.Store")
  self.widgets.singleEditorFrameBaseSetStorePlane = self.widgets.singleEditorFrameBaseSetStoreList:getChildAt(0)
  self.widgets.singleEditorFrameBaseSetStoreTitleTitle = self.widgets.singleEditorFrameBaseSetStorePlane:getChildByPath("Title.Title")
  self.widgets.singleEditorFrameBaseSetStoreTitleTitle:setText(GetS(21702))
  self.widgets.singleEditorFrameBaseSetStoreNameEditTitle = self.widgets.singleEditorFrameBaseSetStorePlane:getChildByPath("NameEdit.Title")
  self.widgets.singleEditorFrameBaseSetStoreNameEditTitle:setText(GetS(21703))
  self.widgets.singleEditorFrameBaseSetStoreNameEditEdit = self.widgets.singleEditorFrameBaseSetStorePlane:getChildByPath("NameEdit.Edit")
  self.widgets.singleEditorFrameBaseSetStoreNameEditEdit:setPrompt(GetS(21703))
  local textFormat = self.widgets.singleEditorFrameBaseSetStoreNameEditEdit:getTextFormat()
  textFormat:setTextAlign(0, 1)
  self.widgets.singleEditorFrameBaseSetStoreNameEditEdit:applyTextFormat()
  setNeedFilterText(self.widgets.singleEditorFrameBaseSetStoreNameEditEdit)
  self:addEventListener(self.widgets.singleEditorFrameBaseSetStoreNameEditEdit, UIEventType_LostFocus, "SingleEditorFrameBaseSetStoreDescEdit_OnFocusLost")
  self.widgets.singleEditorFrameBaseSetStoreDescEditEdit = self.widgets.singleEditorFrameBaseSetStorePlane:getChildByPath("DescEdit.Edit")
  setNeedFilterText(self.widgets.singleEditorFrameBaseSetStoreDescEditEdit)
  self:addEventListener(self.widgets.singleEditorFrameBaseSetStoreDescEditEdit, UIEventType_LostFocus, "SingleEditorFrameBaseSetStoreDescEdit_OnFocusLost")
  self.widgets.singleEditorFrameBaseSetStoreDescEditEdit:setPrompt(GetS(3959))
  self:addEventListener(self.widgets.singleEditorFrameBaseSetStoreDescEditEdit, UIEventType_GainFocus, "SingleEditorFrameBaseSetStoreDescEdit_OnFocusGained")
  self.widgets.singleEditorFrameBaseSetStoreDescEditDescTip = self.widgets.singleEditorFrameBaseSetStorePlane:getChildByPath("DescEdit.DescTip")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetRotateView, UIEventType_TouchBegin, "NewEditorModelViewRotateView_OnMouseDown")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetRotateView, UIEventType_TouchMove, "NewEditorModelViewView_OnMouseMove")
  self.widgets.singleEditorFrameBaseSetStatusSelModelBtn1 = self.root:getChildByPath("SingleEditorFrameBaseSet.Status.SelModel.Btn1")
  self.widgets.singleEditorFrameBaseSetStatusSelModelBtn1:setCustomData(1)
  self.widgets.singleEditorFrameBaseSetStatusSelModelBtn1Del = self.root:getChildByPath("SingleEditorFrameBaseSet.Status.SelModel.Btn1.Del")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetStatusSelModelBtn1Del, UIEventType_Click, "DelStatusSelModelBtnClick")
  self.widgets.singleEditorFrameBaseSetStatusSelModelBtn2 = self.root:getChildByPath("SingleEditorFrameBaseSet.Status.SelModel.Btn2")
  self.widgets.singleEditorFrameBaseSetStatusSelModelBtn2:setCustomData(2)
  self.widgets.singleEditorFrameBaseSetStatusSelModelBtn2Del = self.root:getChildByPath("SingleEditorFrameBaseSet.Status.SelModel.Btn2.Del")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetStatusSelModelBtn2Del, UIEventType_Click, "DelStatusSelModelBtnClick")
  self.widgets.singleEditorFrameBaseSetStatusSelModelBtn3 = self.root:getChildByPath("SingleEditorFrameBaseSet.Status.SelModel.Btn3")
  self.widgets.singleEditorFrameBaseSetStatusSelModelBtn3:setCustomData(3)
  self.widgets.singleEditorFrameBaseSetStatusSelModelBtn3Del = self.root:getChildByPath("SingleEditorFrameBaseSet.Status.SelModel.Btn3.Del")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetStatusSelModelBtn3Del, UIEventType_Click, "DelStatusSelModelBtnClick")
  self.widgets.singleEditorFrameBaseSetStatusDescEdit = self.root:getChildByPath("SingleEditorFrameBaseSet.Status.DescEdit")
  setNeedFilterText(self.widgets.singleEditorFrameBaseSetStatusDescEdit)
  self:addEventListener(self.widgets.singleEditorFrameBaseSetStatusDescEdit, UIEventType_LostFocus, "SingleEditorBaseSetDescEdit_OnFocusLost")
  self:addEventListener(self.widgets.singleEditorFrameBaseSetStatusDescEdit, UIEventType_GainFocus, "SingleEditorBaseSetDescEdit_OnFocusGained")
  self.widgets.singleEditorFrameBaseSetStatusDescTip = self.root:getChildByPath("SingleEditorFrameBaseSet.Status.DescTip")
  self.widgets.singleEditorFrameBaseSetStatusTranslateNameIcon = self.root:getChildByPath("SingleEditorFrameBaseSet.Status.TranslateName.Icon")
  self.widgets.singleEditorFrameBaseSetStatusTranslateDescIcon = self.root:getChildByPath("SingleEditorFrameBaseSet.Status.TranslateDesc.Icon")
  for i = 1, 6 do
    local ValEditBtn = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Material" .. i .. ".Num.ValEditBtn")
    self:addEventListener(ValEditBtn, UIEventType_Click, "SingleSelBtnTemplateNumValEditBtnClick")
    local ValEdit = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Material" .. i .. ".Num.ValEdit")
    self:addEventListener(ValEdit, UIEventType_LostFocus, "SingleSelBtnTemplateNumValEditLostFocus")
  end
end

function SingleEditorFrameView:SetAutoNameTips(frame)
  local oldFrame = self.slider_nameTip
  if oldFrame and oldFrame ~= frame then
    oldFrame:setVisible(false)
  end
  self.slider_nameTip = frame
end

function SingleEditorFrameView:ShowAutoNameTips(isshow)
  if not self.slider_nameTip then
    return
  end
  if isshow == nil then
    if self.slider_nameTip:isVisible() then
      self.slider_nameTip:setVisible(false)
    else
      self.slider_nameTip:setVisible(true)
    end
    return
  end
  if isshow then
    self.slider_nameTip:setVisible(true)
  else
    self.slider_nameTip:setVisible(false)
  end
end

function SingleEditorFrameView:setModPaketID(uuid)
  self.modpaketid = uuid
end

function SingleEditorFrameView:TemplateTabBtn_Init(preUIName, infoList, relativeTo, relativePoint, topOffset, bHasIcon)
  if bHasIcon == nil then
    bHasIcon = true
  end
  if preUIName and infoList and "table" == type(infoList) then
    local y = topOffset or 0
    for i = 1, #infoList do
      local btnUI = preUIName .. i
      local btn = self.root:getChildByPath(btnUI)
      if not btn then
        break
      end
      local name = self.root:getChildByPath(btnUI .. ".Name")
      if infoList[i].bHide then
        btn:setVisible(false)
        if infoList[i].cfgName then
          name:setText(infoList[i].cfgName)
        else
          name:setText(GetS(infoList[i].nameID))
        end
      else
        btn:setVisible(true)
        if infoList[i].cfgName then
          name:setText(infoList[i].cfgName)
        else
          name:setText(GetS(infoList[i].nameID))
        end
        if bHasIcon then
          local icon = self.root:getChildByPath(btnUI .. ".Icon")
          if icon and infoList[i].iconW and infoList[i].iconH then
            icon:setSize(infoList[i].iconW, infoList[i].iconH)
          end
        elseif icon then
          icon:setVisible(false)
        end
      end
    end
    self:TemplateTabBtn_UpdateLayout(preUIName, infoList, relativeTo, relativePoint, topOffset)
  end
end

function SingleEditorFrameView:TemplateTabBtn_UpdateLayout(preUIName, infoList, relativeTo, relativePoint, topOffset)
  if preUIName and infoList and "table" == type(infoList) then
    local y = topOffset or 0
    local relativeToUI = relativeTo and self.root:getChildByPath(relativeTo) or nil
    for i = 1, #infoList do
      local btnUI = preUIName .. i
      local btn = self.root:getChildByPath(btnUI)
      if not btn then
        break
      end
      if btn:isVisible() and relativeTo and relativeToUI then
        btn:setPosition(0, y)
        if preUIName == "ShopLeftPanelBtn" then
          y = y + 72
        else
          y = y + 65
        end
      end
    end
  end
end

function SingleEditorFrameView:ViewOnLoadFunction()
  self.widgets.singleEditorFrameBaseSetCraftResultDel:setVisible(false)
  self.widgets.singleEditorFrameBaseSetCraftResultNum:setVisible(false)
  self.widgets.singleEditorFrameBaseSetCraftToolDel:setVisible(false)
  self.widgets.singleEditorFrameBaseSetCraftToolNum:setVisible(false)
  self.widgets.singleEditorFrameBaseSetCraftProdNumBar:setWidth(153)
  self.widgets.singleEditorFrameBaseSetCraftProdNumBar:setX(424)
  self.widgets.singleEditorFrameBaseSetCraftProdNumVal:setX(623)
  self.widgets.singleEditorFrameBaseSetCraftProdNumName:setX(220)
  for i = 1, 2 do
    for j = 1, 3 do
      local index = (i - 1) * 3 + j
      local materialUIName = "SingleEditorFrameBaseSet.Craft.Material" .. tostring(index)
      local materialUI = self.root:getChildByPath(materialUIName)
      local x = 114 + (j - 1) * 158
      local y = 320 + (i - 1) * 118
      materialUI:setPosition(x, y)
    end
  end
  self.widgets.singleEditorFrameBaseSetFurnaceMaterialDel:setVisible(false)
  self.widgets.singleEditorFrameBaseSetFurnaceMaterialNum:setVisible(false)
  local HeatDescPos = self.widgets.singleEditorFrameBaseSetFurnaceHeatDesc:getPosition()
  self.widgets.singleEditorFrameBaseSetFurnaceHeatDesc:setPosition(850, HeatDescPos.y)
  local HeatValPos = self.widgets.singleEditorFrameBaseSetFurnaceHeatVal:getPosition()
  self.widgets.singleEditorFrameBaseSetFurnaceHeatVal:setPosition(778, HeatValPos.y)
  self.widgets.singleEditorFrameBaseSetFurnaceHeatBar:setWidth(153)
  self.widgets.singleEditorFrameBaseSetFurnaceMaterialDesc:setVisible(false)
  local BurnTimeDescPos = self.widgets.singleEditorFrameBaseSetFurnaceBurnTimeDesc:getPosition()
  self.widgets.singleEditorFrameBaseSetFurnaceBurnTimeDesc:setPosition(850, BurnTimeDescPos.y)
  local BurnTimeValPos = self.widgets.singleEditorFrameBaseSetFurnaceBurnTimeVal:getPosition()
  self.widgets.singleEditorFrameBaseSetFurnaceBurnTimeVal:setPosition(778, BurnTimeValPos.y)
  self.widgets.singleEditorFrameBaseSetFurnaceBurnTimeBar:setWidth(153)
  local ProvideHeatDescPos = self.widgets.singleEditorFrameBaseSetFurnaceProvideHeatDesc:getPosition()
  self.widgets.singleEditorFrameBaseSetFurnaceProvideHeatDesc:setPosition(850, ProvideHeatDescPos.y)
  local ProvideHeatValPos = self.widgets.singleEditorFrameBaseSetFurnaceProvideHeatVal:getPosition()
  self.widgets.singleEditorFrameBaseSetFurnaceProvideHeatVal:setPosition(778, ProvideHeatValPos.y)
  self.widgets.singleEditorFrameBaseSetFurnaceProvideHeatBar:setWidth(153)
  self.widgets.singleEditorFrameBaseSetFurnaceResultDesc:setVisible(false)
  self.titlename:setText(GetS(3422))
  self:TemplateTabBtn_Init("SingleEditorFrameTabFrame.SingleEditorTab", self.define.m_SingleEditorFrame_leftframeInfo, "SingleEditorFrameTabFrame", "topleft", 22, false)
end

function SingleEditorFrameView:SetSingleEditorFrameCommon(class)
  self.savefornewbtn:setVisible(false)
  if class == "actor" then
    self.titlename:setText(GetS(3973, GetS(3932)))
    if EnableDeveloper then
      if ModsLib_isMapMod() then
        self.savefornewbtn:setVisible(true)
      else
        self.savefornewbtn:setVisible(false)
      end
    else
      self.savefornewbtn:setVisible(false)
    end
  elseif class == "block" then
    self.titlename:setText(GetS(3973, GetS(3931)))
    if EnableDeveloper then
      if ModsLib_isMapMod() then
        self.savefornewbtn:setVisible(true)
      else
        self.savefornewbtn:setVisible(false)
      end
    else
      self.savefornewbtn:setVisible(false)
    end
  elseif class == "item" then
    self.titlename:setText(GetS(3973, GetS(3933)))
  elseif class == "craft" then
    self.titlename:setText(GetS(3973, GetS(1231)))
  elseif class == "furnace" then
    self.titlename:setText(GetS(3973, GetS(1230)))
  elseif class == "plot" then
    self.titlename:setText(GetS(3973, GetS(11006)))
  elseif class == "store" then
    self.titlename:setText(GetS(21701))
  elseif class == "status" then
    self.titlename:setText(GetS(25406))
  end
end

function SingleEditorFrameView:SetSingleEditorTabFrame(class, bcreate)
  local t = modeditor.config[class]
  for i = 1, self.define.SingleEditorTabMax do
    local tab = self.root:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab" .. i)
    if class == "actor" then
      interactData.Init()
    end
    if i <= #t then
      if EnableDeveloper then
        if not (not (ModsLib_isMapMod() or GetInst("ModsLibPkgManager"):GetIsEditPluginInMapModPkg()) or isEducationalVersion) or NewInterfaceEditPlugin == true then
          if not (not t[i].Only_InGame or ClientCurGame and ClientCurGame:isInGame()) or t[i].Only_InGame and bcreate then
            tab:setVisible(false)
          else
            tab:setVisible(true)
            local nameUI = self.root:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab" .. i .. ".Name")
            if nameUI then
              if class == "item" and i == 3 then
                if CurrentEditDef and CurrentEditDef.Type == ITEM_TYPE_EQUIP then
                  nameUI:setText(GetS(25404))
                else
                  nameUI:setText(GetS(t[i].Name_StringID))
                end
              elseif t[i].Only_InGame then
                if self.define.m_oldmolde == false and t[i].Name_StringID_local ~= nil then
                  nameUI:setText(GetS(t[i].Name_StringID_local))
                else
                  nameUI:setText(GetS(t[i].Name_StringID))
                end
              else
                nameUI:setText(GetS(t[i].Name_StringID))
              end
            end
          end
        elseif class == "actor" and (i == 6 or i == 7) then
          tab:setVisible(false)
        elseif (class == "block" or class == "plot") and (i == 3 or i == 4) then
          tab:setVisible(false)
        elseif (class == "item" or class == "status") and (i == 4 or i == 5) then
          tab:setVisible(false)
        elseif (class == "furnace" or class == "craft") and (i == 3 or i == 2) then
          tab:setVisible(false)
        elseif class == "item" and i == 3 then
          tab:setVisible(true)
          local nameUI = self.root:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab" .. i .. ".Name")
          if nameUI then
            if CurrentEditDef and CurrentEditDef.Type == ITEM_TYPE_EQUIP then
              nameUI:setText(GetS(25404))
            else
              nameUI:setText(GetS(t[i].Name_StringID))
            end
          end
        else
          tab:setVisible(true)
          local nameUI = self.root:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab" .. i .. ".Name")
          if nameUI then
            nameUI:setText(GetS(t[i].Name_StringID))
          end
        end
      elseif class == "actor" and (i == 6 or i == 7) then
        tab:setVisible(false)
      elseif class == "block" and (i == 3 or i == 4) then
        tab:setVisible(false)
      elseif class == "item" and i == 3 then
        local nameUI = self.root:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab" .. i .. ".Name")
        if nameUI then
          if CurrentEditDef and CurrentEditDef.Type == ITEM_TYPE_EQUIP then
            nameUI:setText(GetS(25404))
          else
            nameUI:setText(GetS(t[i].Name_StringID))
          end
        end
      else
        tab:setVisible(true)
        local nameUI = self.root:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab" .. i .. ".Name")
        if nameUI then
          nameUI:setText(GetS(t[i].Name_StringID))
        end
      end
    else
      tab:setVisible(false)
    end
  end
end

function SingleEditorFrameView:ChangeSingleEditor2Tab(tabIndex)
  CurTabIndex = tabIndex
  print("SingleEditorFrameView:ChangeSingleEditor2Tab", CurTabIndex, CurEditorClass)
  for i = 1, self.define.SingleEditorTabMax do
    local normal = self.root:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab" .. i .. ".Normal")
    local checked = self.root:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab" .. i .. ".Checked")
    local name = self.root:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab" .. i .. ".Name")
    if tabIndex == i then
      normal:setVisible(false)
      checked:setVisible(true)
      name:setColor({
        r = 255,
        g = 153,
        b = 63
      })
    else
      normal:setVisible(true)
      checked:setVisible(false)
      name:setColor({
        r = 158,
        g = 225,
        b = 231
      })
    end
  end
  if CurEditorClass == "item" and CurrentEditDef.Type == ITEM_TYPE_PACK then
    local name = self.root:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab3.Name")
    name:setText(GetS(21755))
  end
  local rightTopicTitle = {
    1104,
    1105,
    4804,
    6247,
    11011
  }
  if 0 < tabIndex and tabIndex <= #rightTopicTitle then
    self.widgets.singleEditorFrameRightTopTitle:setVisible(true)
    self.widgets.singleEditorFrameRightTopTitle:setText(GetS(rightTopicTitle[tabIndex]))
  else
    self.widgets.singleEditorFrameRightTopTitle:setVisible(false)
  end
  self.base_set:setVisible(false)
  self.widgets.singleEditorAttrBox:setVisible(false)
  self.widgets.singleEditorFeature:setVisible(false)
  self.widgets.singleEditorFeatureLineHelpBtn:setVisible(false)
  self.widgets.singleEditorInteraction:setVisible(false)
  self.widgets.singleEditorFrameTaskTip:setVisible(false)
  self.widgets.singleEditorNPCStoreItemSet:setVisible(false)
  self.widgets.singleEditorPackage:setVisible(false)
  self.widgets.singleEditorFramePackTip:setVisible(false)
  self.widgets.singleEditorFrameSortBtn:setVisible(false)
  self.widgets.singleEditorFrameSelect:setVisible(false)
  self.widgets.singleEditorFrameProbability:setVisible(false)
  self.widgets.singleEditorFramePackBkg:setVisible(false)
  self.m_switchoverbtn:setVisible(false)
  if tabIndex ~= 8 or CurEditorClass ~= "actor" then
    self:CloseAIEditorEntrance()
  end
  DeveloperSwitchTab(2, 1)
  if not GetInst("SingleEditorFrameManager"):IsShown() then
    return
  end
  if tabIndex == 1 then
    self.base_set:setVisible(true)
    if CurEditorClass == "store" then
      self.base_set_store:setVisible(true)
    end
  elseif tabIndex == 2 and CurEditorClass == "plot" then
    Log("ChangeSingleEditor2Tab: plot:")
    self.widgets.singleEditorFrameRightTopTitle:setVisible(true)
    self.widgets.singleEditorFrameRightTopTitle:setText(GetS(11071))
    self.widgets.singleEditorFeature:setVisible(true)
    self.widgets.singleEditorFrameTaskTip:setVisible(true)
    self:NpcTask_UpdateTaskList()
  elseif tabIndex == 2 and CurEditorClass == "store" then
    self.widgets.singleEditorNPCStoreItemSet:setVisible(true)
    self.widgets.singleEditorFrameSortBtn:setVisible(true)
    self.widgets.singleEditorFrameRightTopTitle:setVisible(false)
    self:UpdateNpcStoreList()
  elseif tabIndex == 4 and CurEditorClass == "actor" then
    self.widgets.singleEditorFeature:setVisible(true)
    self:UpdateNewSingleEditorActorFeature()
  elseif tabIndex == 3 and CurEditorClass == "item" and GetCurrentEditDef().Type == ITEM_TYPE_PACK then
    self.widgets.singleEditorPackage:setVisible(true)
    self.widgets.singleEditorFramePackTip:setVisible(true)
    self.widgets.singleEditorFrameSelect:setVisible(true)
    self.widgets.singleEditorFrameProbability:setVisible(true)
    self.widgets.singleEditorFramePackBkg:setVisible(true)
    self:UpdateSingleEditorPackageList()
  elseif tabIndex == 3 and CurEditorClass == "item" and CurrentEditDef.Type == ITEM_TYPE_EQUIP then
    self.widgets.singleEditorFeature:setVisible(true)
    self:UpdateSingleEditor_Effect()
  elseif tabIndex == 3 and CurEditorClass == "item" then
    self.widgets.singleEditorFeature:setVisible(true)
    self.widgets.singleEditorFeatureLineHelpBtn:setVisible(true)
    self:UpdateNewSingleEditorActorFeature()
  elseif tabIndex == 6 and CurEditorClass == "actor" or tabIndex == 3 and (CurEditorClass == "block" or CurEditorClass == "plot") or tabIndex == 4 and (CurEditorClass == "item" or CurEditorClass == "status") or tabIndex == 2 and (CurEditorClass == "craft" or CurEditorClass == "furnace") then
    if ModsLib_isMapMod() or GetInst("ModsLibPkgManager"):GetIsEditPluginInMapModPkg() or NewInterfaceEditPlugin then
      if UGCModeMgr and UGCModeMgr:IsUGCMode() then
        SingleEditorFrameSaveBtn_OnClick(true, false, true)
      end
      if self.modpaketid == "" then
      end
      DeveloperSwitchTab(self.define.m_oldmolde == false and 100 or 2, 2, self.modpaketid)
      if GetInst("SingleEditorFrameManager"):IsShown() then
        self:checkGlobalScript(2)
      end
    end
  elseif tabIndex == 7 and CurEditorClass == "actor" or tabIndex == 4 and (CurEditorClass == "block" or CurEditorClass == "plot") or tabIndex == 5 and (CurEditorClass == "item" or CurEditorClass == "status") or tabIndex == 3 and (CurEditorClass == "craft" or CurEditorClass == "furnace") then
    if ModsLib_isMapMod() or GetInst("ModsLibPkgManager"):GetIsEditPluginInMapModPkg() or NewInterfaceEditPlugin then
      if self.modpaketid == "" then
      end
      DeveloperSwitchTab(self.define.m_oldmolde == false and 100 or 2, 3, self.modpaketid)
      if GetInst("SingleEditorFrameManager"):IsShown() then
        self:checkGlobalScript(1)
      end
    end
  elseif tabIndex == 5 then
    self.widgets.singleEditorFrameRightTopTitle:setVisible(false)
    self.widgets.singleEditorInteraction:setVisible(true)
  elseif tabIndex == 2 and CurEditorClass == "status" then
    self.widgets.singleEditorFeature:setVisible(true)
    self:UpdateSingleEditor_Effect()
  elseif tabIndex == 8 and CurEditorClass == "actor" then
  else
    self.widgets.singleEditorAttrBox:setVisible(true)
    self:UpdateSingleEditorAttr()
  end
end

function SingleEditorFrameView:CloseAIEditorEntrance()
  GetInst("MiniUIManager"):CloseUI("AIEditorEntranceAutoGen")
end

function SingleEditorFrameView:UpdateNewSingleEditorActorFeature()
  local height = 0
  local ui_frame
  ui_frame = self.widgets.singleEditorFeatureLine
  ui_frame:setVisible(true)
  ui_frame:setPosition(0, height)
  height = height + ui_frame:getHeight() + 50
  if CurEditorClass == "actor" then
    self.widgets.singleEditorFeatureOption1:setVisible(true)
    self.widgets.singleEditorFeatureLine1:setVisible(true)
    ui_frame = self.widgets.singleEditorFeatureOption1
    ui_frame:setVisible(true)
    ui_frame:setPosition(0, height)
    height = height + ui_frame:getHeight() + 32
    ui_frame = self.widgets.singleEditorFeatureLine1
    ui_frame:setVisible(true)
    ui_frame:setPosition(0, height)
    height = height + ui_frame:getHeight() + 32
  else
    self.widgets.singleEditorFeatureOption1:setVisible(false)
    self.widgets.singleEditorFeatureLine1:setVisible(false)
    self:BTBindedStateSwitch(2)
  end
  local isShowBehavior = false
  if CurEditorClass == "actor" then
    self.widgets.singleEditorFeatureLineTitle:setText(GetS(9400034))
    self.widgets.singleEditorFeatureLine1Title:setText(GetS(9400033))
    self.widgets.singleEditorFeatureItemAddDesc:setText(GetS(6324))
    self.widgets.singleEditorFeatureOption1Name:setText(GetS(9400032))
    local attrTab = modeditor.config[CurEditorClass][CurTabIndex].Attr
    if type(attrTab) == "table" and 0 < #attrTab then
      local optionsTab = attrTab[1]
      local selectOption = optionsTab.CurVal
      local options = optionsTab.Options
      if selectOption == 2 then
        self.widgets.singleEditorFeatureOption1BtnName:setText(GetS(options[2].Name_StringID))
        isShowBehavior = true
      else
        self.widgets.singleEditorFeatureOption1BtnName:setText(GetS(options[1].Name_StringID))
      end
    end
  else
    self.widgets.singleEditorFeatureLineTitle:setText(GetS(8512))
    self.widgets.singleEditorFeatureItemAddDesc:setText(GetS(8505))
  end
  if self.widgets.singleEditorFrameRightTopTitle:isVisible() then
    self.widgets.singleEditorFrameRightTopTitle:setVisible(false)
  end
  if isShowBehavior then
    for i = 1, 99 do
      local uiName = "Item" .. i
      local ui_frame = self.widgets.singleEditorFeaturePlane:getChild(uiName)
      if not ui_frame then
        break
      else
        ui_frame:setVisible(false)
      end
    end
    self.widgets.singleEditorFeatureItemAdd:setVisible(false)
    local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
    if not singleEditorFrameCtrl then
      return
    end
    singleEditorFrameCtrl.model:ObtainBindedBTData()
    local bindedBtData = singleEditorFrameCtrl.model:GetBindedBTData()
    if type(bindedBtData) == "table" and type(bindedBtData.uuid) == "string" then
      ui_frame = self.widgets.singleEditorFeatureAIBindedBtn
      ui_frame:setPosition(33, height)
      height = height + ui_frame:getHeight() + 5
      self:BTBindedStateSwitch(1)
      if GetIWorldConfig():getGameData("game_env") == 1 then
        self.widgets.singleEditorFeatureAIBindedBtnTitle:setText(bindedBtData.Name .. "   " .. bindedBtData.uuid)
      else
        self.widgets.singleEditorFeatureAIBindedBtnTitle:setText(bindedBtData.Name)
      end
    else
      ui_frame = self.widgets.singleEditorFeatureAIBindBtn
      ui_frame:setPosition(33, height)
      height = height + ui_frame:getHeight() + 5
      self:BTBindedStateSwitch(0)
    end
    singleEditorFrameCtrl:GetAvailableBTTree()
  else
    self.widgets.singleEditorFeatureItemAdd:setVisible(true)
    self:BTBindedStateSwitch(2)
    local num = #t_CurSelectedFeature
    for i = 1, num do
      local uiName = "Item" .. i
      local ui_frame = self.widgets.singleEditorFeaturePlane:getChild(uiName)
      if not ui_frame then
        ui_frame = UIPackage:createObject("ugc_singleEditorFrame", "NewEditorFeaturesItemTemplate11111")
        ui_frame:setName(uiName)
        self.widgets.singleEditorFeaturePlane:addChild(ui_frame)
        ui_frame:addRelation(self.widgets.singleEditorFeaturePlane, Top_Top_RelationType)
        local EditBtn = ui_frame:getChild("EditBtn")
        self:addEventListener(EditBtn, UIEventType_Click, "SingleEditorFrameItemEditBtn_OnClick")
      else
      end
      local feature_item_name = t_CurSelectedFeature[i].name
      local feature_item_uidata = GetFeatureTable()[feature_item_name]
      local ui_frame_icon = ui_frame:getChild("Icon")
      local ui_frame_desc = ui_frame:getChild("Desc")
      if CurEditorClass == "actor" then
        ui_frame_icon:setIcon("ui/aiicons/" .. feature_item_uidata.Icon .. ".png")
      else
        ui_frame_icon:setIcon("ui/itemskillicons/" .. feature_item_uidata.Icon .. ".png")
      end
      ui_frame_desc:setText(GenerateUBBStr(GetS(feature_item_uidata.NameStringId) .. " : " .. feature_item_uidata.GetFormatDesc(feature_item_uidata.DescStringId, t_CurSelectedFeature[i])))
      ui_frame:setCustomData(i)
      ui_frame:setPosition(33, height)
      ui_frame:setVisible(true)
      height = height + ui_frame:getHeight() + 9
      ui_frame:setVisible(true)
    end
    for i = num + 1, 99 do
      local uiName = "Item" .. i
      local ui_frame = self.widgets.singleEditorFeaturePlane:getChild(uiName)
      if not ui_frame then
        break
      else
        ui_frame:setVisible(false)
      end
    end
    ui_frame = self.widgets.singleEditorFeatureItemAdd
    ui_frame:setPosition(33, height)
    if CurEditorClass == "item" then
      if GetCurrentEditDef().Type == 8 or GetCurrentEditDef().Type == 12 then
        if num == 10 then
          ui_frame:setVisible(false)
        else
          ui_frame:setVisible(true)
        end
      elseif num == 1 then
        ui_frame:setVisible(false)
      else
        ui_frame:setVisible(true)
      end
    else
      ui_frame:setVisible(true)
    end
    height = height + ui_frame:getHeight() + 5
  end
  if height < 548 then
    height = 548
  end
  self.widgets.singleEditorFeaturePlane:setHeight(height)
end

function SingleEditorFrameView:UpdateSingleEditor_Effect()
  local height = 0
  local title = self.widgets.singleEditorFeatureLine
  title:setVisible(true)
  title:setPosition(0, height)
  height = height + title:getHeight() + 50
  self.widgets.singleEditorFeatureOption1:setVisible(false)
  self.widgets.singleEditorFeatureLine1:setVisible(false)
  self:BTBindedStateSwitch(2)
  self.widgets.singleEditorFeatureLineTitle:setText(GetS(25404))
  self.widgets.singleEditorFeatureItemAddDesc:setText(GetS(25426))
  if self.widgets.singleEditorFrameRightTopTitle:isVisible() then
    self.widgets.singleEditorFrameRightTopTitle:setVisible(false)
  end
  local EquipEffInfo = t_CurSelectedFeature
  local num = EquipEffInfo and #EquipEffInfo or 0
  for i = 1, 99 do
    local uiName = "Item" .. i
    local ui_frame = self.widgets.singleEditorFeaturePlane:getChild(uiName)
    if not ui_frame then
      ui_frame = UIPackage:createObject("ugc_singleEditorFrame", "NewEditorFeaturesItemTemplate11111")
      ui_frame:setName(uiName)
      self.widgets.singleEditorFeaturePlane:addChild(ui_frame)
      ui_frame:addRelation(self.widgets.singleEditorFeaturePlane, Top_Top_RelationType)
      local EditBtn = ui_frame:getChild("EditBtn")
      self:addEventListener(EditBtn, UIEventType_Click, "SingleEditorFrameItemEditBtn_OnClick")
    else
    end
    if i <= num then
      ui_frame:setVisible(true)
      ui_frame:setCustomData(i)
      ui_frame:setPosition(33, height)
      height = height + ui_frame:getHeight() + 9
      local effectDef = GetInst("ModsLibDataManager"):GetStatusEffectConf(EquipEffInfo[i].CopyID)
      local icon = ui_frame:getChild("Icon")
      local desc = ui_frame:getChild("Desc")
      if desc and icon and effectDef then
        icon:setIcon("ui/bufficons/" .. effectDef.IconName .. ".png")
        local descStr = GetInst("ModsLibDataManager"):GetFeatureUiDescStr(effectDef, EquipEffInfo[i].uilist)
        desc:setText(GenerateUBBStr(descStr or effectDef.Desc))
      end
    else
      ui_frame:setVisible(false)
    end
  end
  local addbtn = self.widgets.singleEditorFeatureItemAdd
  addbtn:setPosition(33, height)
  height = height + addbtn:getHeight() + 9
  if num >= MAX_EQUIP_EFFECT_COUNT then
    addbtn:setVisible(false)
  else
    addbtn:setVisible(true)
  end
  if height < 548 then
    height = 548
  end
  self.widgets.singleEditorFeaturePlane:setHeight(height)
end

function SingleEditorFrameView:UpdateSingleEditorPackageList()
  local height = 0
  local ui_frame
  local PackTips = self.widgets.singleEditorFramePackTip
  local num = #PackGiftDef.packItemList
  for i = 1, num do
    local uiName = "Item" .. i
    local ui_frame = self.widgets.singleEditorPackagePlane:getChild(uiName)
    if not ui_frame then
      ui_frame = UIPackage:createObject("ugc_singleEditorFrame", "SingleEditorPackageItem1")
      ui_frame:setName(uiName)
      self.widgets.singleEditorPackagePlane:addChild(ui_frame)
      ui_frame:addRelation(self.widgets.singleEditorPackagePlane, Top_Top_RelationType)
      local EditBtn = ui_frame:getChild("EditBtn")
      self:addEventListener(EditBtn, UIEventType_Click, "SingleEditorFrameItemPackageEditBtn_OnClick")
      local slider = ui_frame:getChild("SetSlider")
      local bar = slider:getChild("Bar")
      bar:setWholeNumbers(true)
      bar:setMin(0)
      bar:setMax(10000)
      bar:setMouseWheelEnabled(false)
      self:addEventListener(bar, UIEventType_Changed, "PackItemSetSliderTempBar_OnValueChanged")
      local leftBtn = slider:getChild("LeftBtn")
      self:addEventListener(leftBtn, UIEventType_Click, "PackItemSetSliderTemplateLeftBtn_OnClick")
      local rightBtn = slider:getChild("RightBtn")
      self:addEventListener(rightBtn, UIEventType_Click, "PackItemSetSliderTemplateRightBtn_OnClick")
      local inputvalue = slider:getChild("Desc")
      self:addEventListener(inputvalue, UIEventType_LostFocus, "PackItemSetSliderTemplateEdit_OnFocusLost")
    end
    local icon = ui_frame:getChild("Icon")
    local slider = ui_frame:getChild("SetSlider")
    local bar = slider:getChild("Bar")
    local itemName = ui_frame:getChild("Desc")
    local frameNum = ui_frame:getChild("Num")
    local BG = ui_frame:getChild("BG")
    local packData = PackGiftDef.packItemList[i]
    local id = math.modf(packData.iItemInfo / 1000)
    local itemNum = packData.iItemInfo % 1000
    local itemDef = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:getAutoUseForeignID(id)
    itemDef = itemDef or ItemDefCsv:get(101)
    if itemDef then
      MiniuiSetItemIcon(itemDef.ID, icon)
      bar:setValue(packData.iRatio)
      itemName:setText(itemDef.Name)
      ui_frame:setCustomData(i)
      slider:setCustomData(i)
      if PackGiftDef.iPackType == 0 then
        slider:setGrayed(true)
        slider:setTouchable(false)
        BG:setVisible(true)
        PackTips:setVisible(false)
      else
        slider:setGrayed(false)
        slider:setTouchable(true)
        BG:setVisible(false)
        PackTips:setVisible(true)
      end
      frameNum:setText(itemNum)
      GetInst("SingleEditorFrameManager"):GetCtrl():PackItemSetSliderTempBar_OnValueChanged(bar)
    end
    ui_frame:setVisible(true)
    ui_frame:setPosition(12, height)
    height = height + ui_frame:getHeight() + 16
  end
  for i = num + 1, 99 do
    local uiName = "Item" .. i
    local ui_frame = self.widgets.singleEditorPackagePlane:getChild(uiName)
    if not ui_frame then
      break
    else
      ui_frame:setVisible(false)
    end
  end
  ui_frame = self.widgets.singleEditorPackageAdd
  ui_frame:setPosition(12, height)
  ui_frame:setVisible(true)
  height = height + ui_frame:getHeight() + 16
  if num == 0 then
    self.widgets.singleEditorFramePackTip:setText(GetS(21769, 0) .. "%")
  elseif 20 <= num then
    ui_frame:setVisible(false)
  end
  height = height <= 480 and 480 or height
  self.widgets.singleEditorPackagePlane:setHeight(height)
end

function SingleEditorFrameView:UpdateSingleEditorBaseSet_Craft(tBase)
  if CurEditorClass ~= "craft" then
    return
  end
  self.widgets.singleEditorFrameBaseSetLine1:setVisible(false)
  self.widgets.singleEditorFrameBaseSetLine2:setVisible(false)
  self.widgets.singleEditorFrameRightTopTitle:setVisible(false)
  self.widgets.singleEditorFrameBaseSetModelBorder:setVisible(true)
  local editorIcon = self.widgets.singleEditorFrameBaseSetNewSingleEditorIcon
  if CurrentEditDef.ResultID > 0 then
    MiniuiSetItemIcon(CurrentEditDef.ResultID, editorIcon)
    editorIcon:setVisible(true)
  end
  self.base_set_common:setVisible(false)
  self.base_set_furnace:setVisible(false)
  self.base_set_status:setVisible(false)
  self.base_set_craft:setVisible(true)
  self.widgets.singleEditorFrameBaseSetCraftTypeBtn:setSize(260, 37)
  self.widgets.singleEditorFrameBaseSetCraftTypeBtn:setX(371)
  local toolText = GetS(1552)
  toolText = string.gsub(toolText, "\\n", "")
  self.widgets.singleEditorFrameBaseSetCraftToolText:setText(toolText)
  tBase.CraftingItemID = CurrentEditDef.CraftingItemID
  UpdateCraftToolButton(tBase.CraftingItemID)
  local t = tBase.Attr[1]
  local icon = self.widgets.singleEditorFrameBaseSetCraftResultIcon
  local addIcon = self.widgets.singleEditorFrameBaseSetCraftResultAddIcon
  if 0 < t.CurVal.id then
    icon:setVisible(true)
    addIcon:setVisible(false)
    MiniuiSetItemIcon(t.CurVal.id, icon)
    local itemDef = ModEditorMgr:getItemDefById(t.CurVal.id)
    itemDef = itemDef or ItemDefCsv:get(t.CurVal.id)
    if itemDef then
      self.widgets.singleEditorFrameBaseSetCraftResultName:setText(itemDef.Name)
      self.widgets.singleEditorFrameBaseSetCraftResultDesc:setText(ParseItemDescString(itemDef.Desc))
    end
  else
    icon:setVisible(false)
    addIcon:setVisible(true)
    self.widgets.singleEditorFrameBaseSetCraftResultName:setText("")
    self.widgets.singleEditorFrameBaseSetCraftResultDesc:setText("")
  end
  self.widgets.singleEditorFrameBaseSetCraftResult:setCustomData(1)
  t = tBase.Attr[2]
  self.widgets.singleEditorFrameBaseSetCraftTypeName:setText(GetS(t.Name_StringID))
  local option = t.GetOption(t.CurVal, t.Options)
  if option then
    self.widgets.singleEditorFrameBaseSetCraftTypeBtnName:setText(GetS(option.Name_StringID))
    if option.Color then
      self.widgets.singleEditorFrameBaseSetCraftTypeBtnName:setColor({
        r = 55,
        g = 54,
        b = 41
      })
    else
      self.widgets.singleEditorFrameBaseSetCraftTypeBtnName:setColor({
        r = 54,
        g = 54,
        b = 41
      })
    end
  else
    self.widgets.singleEditorFrameBaseSetCraftTypeBtnName:setText("")
  end
  self.widgets.singleEditorFrameBaseSetCraftType:setCustomData(2)
  t = tBase.Attr[3]
  self.widgets.singleEditorFrameBaseSetCraftProdNumName:setText(GetS(t.Name_StringID))
  local name = self.widgets.singleEditorFrameBaseSetCraftProdNumName
  local valFont = self.widgets.singleEditorFrameBaseSetCraftProdNumVal
  local desc = self.widgets.singleEditorFrameBaseSetCraftProdNumDesc
  local bar = self.widgets.singleEditorFrameBaseSetCraftProdNumBar
  self:SetBarMinMaxStep_CheckCur(t, bar)
  local curVal = t.CurVal
  name:setText(GetS(t.Name_StringID))
  local limit = {
    TxtMin = t.TxtMin or t.Min or 0,
    TxtMax = t.TxtMax or t.Max or 1
  }
  valFont:setCustomData(limit)
  self:addEventListener(valFont, UIEventType_LostFocus, "SingleEditorAttrsEditBtn_OnFocusLost")
  valFont:setText(curVal)
  if t.GetDesc then
    desc:setText(t.GetDesc(tonumber(curVal)))
  else
    desc:setText("")
  end
  self.widgets.singleEditorFrameBaseSetCraftProdNum:setCustomData(3)
  t = tBase.Attr[4]
  for i = 1, 6 do
    local material = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Material" .. i)
    local icon = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Material" .. i .. ".Icon")
    local addIcon = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Material" .. i .. ".AddIcon")
    local name = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Material" .. i .. ".Name")
    local del = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Material" .. i .. ".Del")
    local num = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Material" .. i .. ".Num")
    local numVal = self.root:getChildByPath("SingleEditorFrameBaseSet.Craft.Material" .. i .. ".Num.Val")
    if t.CurVal[i] and 0 < t.CurVal[i].id then
      icon:setVisible(true)
      addIcon:setVisible(false)
      MiniuiSetItemIcon(t.CurVal[i].id, icon)
      local itemDef = ModEditorMgr:getItemDefById(t.CurVal[i].id)
      itemDef = itemDef or ItemDefCsv:get(t.CurVal[i].id)
      if itemDef then
        name:setText(itemDef.Name)
      end
      del:setVisible(true)
      num:setVisible(true)
      numVal:setText(t.CurVal[i].num)
    else
      icon:setVisible(false)
      addIcon:setVisible(true)
      name:setText("")
      del:setVisible(false)
      num:setVisible(false)
    end
    local data = {
      ID = 4,
      UserData = {i}
    }
    material:setCustomData(data)
  end
  self.widgets.singleEditorFrameBaseSetCraftTool:setCustomData(5)
end

function SingleEditorFrameView:UpdateSingleEditorBaseSet_Furnace(tBase)
  if CurEditorClass ~= "furnace" then
    return
  end
  self.widgets.singleEditorFrameBaseSetLine1:setVisible(false)
  self.widgets.singleEditorFrameBaseSetLine2:setVisible(false)
  self.widgets.singleEditorFrameRightTopTitle:setVisible(false)
  self.widgets.singleEditorFrameBaseSetModelBorder:setVisible(true)
  local editorIcon = self.widgets.singleEditorFrameBaseSetNewSingleEditorIcon
  if CurrentEditDef.MaterialID > 0 then
    MiniuiSetItemIcon(CurrentEditDef.MaterialID, editorIcon)
    editorIcon:setVisible(true)
  end
  self.base_set_common:setVisible(false)
  self.base_set_furnace:setVisible(true)
  self.base_set_status:setVisible(false)
  self.base_set_craft:setVisible(false)
  local t = tBase.Attr[1]
  local icon = self.widgets.singleEditorFrameBaseSetFurnaceMaterialIcon
  local addIcon = self.widgets.singleEditorFrameBaseSetFurnaceMaterialAddIcon
  if 0 < t.CurVal.id then
    icon:setVisible(true)
    addIcon:setVisible(false)
    local itemDef = ModEditorMgr:getItemDefById(t.CurVal.id)
    itemDef = itemDef or ItemDefCsv:get(t.CurVal.id)
    if itemDef then
      MiniuiSetItemIcon(itemDef.ID, icon)
      self.widgets.singleEditorFrameBaseSetFurnaceMaterialName:setText(itemDef.Name)
      self.widgets.singleEditorFrameBaseSetFurnaceMaterialDesc:setText(ParseItemDescString(itemDef.Desc))
    end
  else
    icon:setVisible(false)
    addIcon:setVisible(true)
    self.widgets.singleEditorFrameBaseSetFurnaceMaterialName:setText("")
    self.widgets.singleEditorFrameBaseSetFurnaceMaterialDesc:setText("")
  end
  self.widgets.singleEditorFrameBaseSetFurnaceMaterial:setCustomData(1)
  t = tBase.Attr[2]
  local name = self.widgets.singleEditorFrameBaseSetFurnaceCanBurnName
  local switchBtn = self.widgets.singleEditorFrameBaseSetFurnaceCanBurnBtn
  name:setText(GetS(t.Name_StringID))
  local state = t.CurVal and 1 or 0
  local switchBtnC = switchBtn:getController("c1")
  if (state == 0 or state == 1) and switchBtnC then
    switchBtnC:setSelectedIndex(state)
    local switchBtnName = switchBtn:getChild("Name")
    if switchBtnName then
      switchBtnName:setText(state == 1 and GetS(1558) or GetS(1559))
    end
  end
  self.widgets.singleEditorFrameBaseSetFurnaceCanBurn:setCustomData(2)
  t = tBase.Attr[3]
  if t.CanShow and t.CanShow() then
    self.widgets.singleEditorFrameBaseSetFurnaceHeat:setVisible(true)
  else
    self.widgets.singleEditorFrameBaseSetFurnaceHeat:setVisible(false)
  end
  local name = self.widgets.singleEditorFrameBaseSetFurnaceHeatName
  local valFont = self.widgets.singleEditorFrameBaseSetFurnaceHeatVal
  local desc = self.widgets.singleEditorFrameBaseSetFurnaceHeatDesc
  local bar = self.widgets.singleEditorFrameBaseSetFurnaceHeatBar
  self:SetBarMinMaxStep_CheckCur(t, bar)
  local limit = {
    TxtMin = t.TxtMin or t.Min or 0,
    TxtMax = t.TxtMax or t.Max or 1
  }
  valFont:setCustomData(limit)
  self:addEventListener(valFont, UIEventType_LostFocus, "SingleEditorAttrsEditBtn_OnFocusLost")
  name:setText(GetS(t.Name_StringID))
  local curVal = t.CurVal
  valFont:setText(curVal)
  if t.GetDesc then
    desc:setText(t.GetDesc(tonumber(curVal)))
  else
    desc:setText("")
  end
  self.widgets.singleEditorFrameBaseSetFurnaceHeat:setCustomData(3)
  t = tBase.Attr[5]
  name = self.widgets.singleEditorFrameBaseSetFurnaceBurnTimeName
  valFont = self.widgets.singleEditorFrameBaseSetFurnaceBurnTimeVal
  desc = self.widgets.singleEditorFrameBaseSetFurnaceBurnTimeDesc
  bar = self.widgets.singleEditorFrameBaseSetFurnaceBurnTimeBar
  self:SetBarMinMaxStep_CheckCur(t, bar)
  local limit = {
    TxtMin = t.TxtMin or t.Min or 0,
    TxtMax = t.TxtMax or t.Max or 1
  }
  valFont:setCustomData(limit)
  self:addEventListener(valFont, UIEventType_LostFocus, "SingleEditorAttrsEditBtn_OnFocusLost")
  local curVal = t.CurVal
  name:setText(GetS(t.Name_StringID))
  valFont:setText(curVal)
  if t.GetDesc then
    desc:setText(t.GetDesc(tonumber(curVal)))
  else
    desc:setText("")
  end
  self.widgets.singleEditorFrameBaseSetFurnaceBurnTime:setCustomData(5)
  t = tBase.Attr[6]
  if t.CanShow and t.CanShow() then
    self.widgets.singleEditorFrameBaseSetFurnaceProvideHeat:setVisible(true)
  else
    self.widgets.singleEditorFrameBaseSetFurnaceProvideHeat:setVisible(false)
  end
  name = self.widgets.singleEditorFrameBaseSetFurnaceProvideHeatName
  valFont = self.widgets.singleEditorFrameBaseSetFurnaceProvideHeatVal
  desc = self.widgets.singleEditorFrameBaseSetFurnaceProvideHeatDesc
  bar = self.widgets.singleEditorFrameBaseSetFurnaceProvideHeatBar
  self:SetBarMinMaxStep_CheckCur(t, bar)
  local curVal = t.CurVal
  name:setText(GetS(t.Name_StringID))
  local limit = {
    TxtMin = t.TxtMin or t.Min or 0,
    TxtMax = t.TxtMax or t.Max or 1
  }
  valFont:setCustomData(limit)
  self:addEventListener(valFont, UIEventType_LostFocus, "SingleEditorAttrsEditBtn_OnFocusLost")
  valFont:setText(curVal)
  if t.GetDesc then
    desc:setText(t.GetDesc(tonumber(curVal)))
  else
    desc:setText("")
  end
  self.widgets.singleEditorFrameBaseSetFurnaceProvideHeat:setCustomData(6)
  t = tBase.Attr[4]
  
  local function initResult(id)
    local icon = self.widgets.singleEditorFrameBaseSetFurnaceResultIcon
    local addIcon = self.widgets.singleEditorFrameBaseSetFurnaceResultAddIcon
    local del = self.widgets.singleEditorFrameBaseSetFurnaceResultDel
    if 0 < id then
      icon:setVisible(true)
      addIcon:setVisible(false)
      del:setVisible(true)
      MiniuiSetItemIcon(id, icon)
      local itemDef = ModEditorMgr:getItemDefById(id)
      if not itemDef then
        itemDef = ItemDefCsv:get(id)
        itemDef = itemDef or ItemDefCsv:get(101)
      end
      if itemDef then
        self.widgets.singleEditorFrameBaseSetFurnaceResultName:setText(itemDef.Name)
        local resultNum = t.CurVal[1].num or 1
        if resultNum < t.Min then
          resultNum = t.Min
        end
        self.widgets.singleEditorFrameBaseSetFurnaceResultNum:setVisible(true)
        self.widgets.singleEditorFrameBaseSetFurnaceResultNumVal:setText(resultNum)
      end
    else
      icon:setVisible(false)
      addIcon:setVisible(true)
      del:setVisible(false)
      self.widgets.singleEditorFrameBaseSetFurnaceResultNum:setVisible(false)
      self.widgets.singleEditorFrameBaseSetFurnaceResultName:setText("")
    end
  end
  
  initResult(t.CurVal[1].id)
  local data = {
    ID = 4,
    String = "Low",
    UserData = {1}
  }
  self.widgets.singleEditorFrameBaseSetFurnaceResult:setCustomData(data)
end

function SingleEditorFrameView:UpdateSingleEditorBaseSet_Plot(tBase)
  if CurEditorClass ~= "plot" then
    return
  end
  self.widgets.singleEditorFrameBaseSetLine1:setVisible(true)
  self.widgets.singleEditorFrameBaseSetLine2:setVisible(true)
  self.widgets.singleEditorFrameBaseSetModelBorder:setVisible(false)
  self.widgets.singleEditorFrameBaseSetNPCPlotIconBtn1Del:setVisible(false)
  self.widgets.singleEditorFrameBaseSetNPCPlotIconBtn1Num:setVisible(false)
  self.widgets.singleEditorFrameBaseSetNPCPlotIconBtn1Name:setVisible(false)
  self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1Del:setVisible(false)
  self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1Num:setVisible(false)
  self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1Name:setVisible(false)
  self.widgets.singleEditorFrameBaseSetNPCPlot:setVisible(true)
  local editName = self.widgets.singleEditorFrameBaseSetNPCPlotNameEditEdit
  editName:setText(tBase.Attr[1].CurVal)
  local icon = self.widgets.singleEditorFrameBaseSetNPCPlotIconBtn1Icon
  self.widgets.singleEditorFrameBaseSetNPCPlotIconBtn1AddIcon:setVisible(false)
  local strType = tBase.Attr[2].CurVal.id
  local index = string.find(strType, "_")
  local id = string.sub(strType, index + 1, -1)
  Log("strType = " .. strType .. ", index = " .. index .. ", id = " .. id)
  if id and tonumber(id) > 0 then
    if string.find(strType, "mob") then
      icon:setIcon("ui/roleicons/" .. id .. ".png")
    else
      MiniuiSetItemIcon(id, icon)
    end
  end
  if CurrentEditDef then
    Log("Load CreateTaskIDs:")
    local num = CurrentEditDef:getCreateTaskIDNum()
    local TaskIDs = {}
    if 0 < num then
      for i = 1, num do
        local taskid = CurrentEditDef:getCreateTaskID(i - 1)
        table.insert(TaskIDs, taskid)
      end
    end
    tBase.Attr[13].CurVal = TaskIDs
    local InteractID = CurrentEditDef.InteractID
    tBase.Attr[5].CurVal = {id = InteractID}
    Log("plotID = " .. CurrentEditDef.ID)
    Log("InteractID = " .. InteractID)
    local addIcon = self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1AddIcon
    if 0 < InteractID then
      Log("InteractID:111:")
      local def = ModEditorMgr:getMonsterDefById(InteractID) or MonsterCsv:get(InteractID)
      if def then
        Log("InteractID:222:")
        self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1Del:setVisible(true)
        local icon = self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1Icon
        icon:setVisible(true)
        addIcon:setVisible(false)
        if def.ModelType == 3 then
          local model = string.sub(def.Model, 2, string.len(def.Model))
          if ModsLib_isMapMod() then
            MiniuiAvatarSetIconByID(def, icon)
          else
            MiniuiAvatarSetIconByIDEx(model, icon)
          end
        elseif def.ModelType == MONSTER_CUSTOM_MODEL then
          MiniuiSetModelIcon(icon, def.Model, ACTOR_MODEL)
        elseif def.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
          MiniuiSetModelIcon(icon, def.Model, FULLY_ACTOR_MODEL)
        elseif def.ModelType == MONSTER_IMPORT_MODEL then
          MiniuiSetModelIcon(icon, def.Model, IMPORT_ACTOR_MODEL)
        else
          icon:setIcon("ui/roleicons/" .. def.Icon .. ".png")
        end
      end
    else
      Log("InteractID:333:")
      addIcon:setVisible(true)
      self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1Del:setVisible(false)
      self.widgets.singleEditorFrameBaseSetNPCPlotTargetBtn1Icon:setVisible(false)
    end
  end
  if CurrentEditDef then
    Log("LoadCondition:")
    local condition = tBase.Attr[3]
    local num = CurrentEditDef:getConditionNum()
    if 0 < num then
      local def = CurrentEditDef:getConditionDef(0)
      condition.CurVal = def.Type
      Log("condition.CurVal = " .. condition.CurVal)
      if def.Type == 1 then
        local idNum = def:GetTaskIDsNum()
        for i = 0, idNum - 1 do
          tBase.Attr[6 + i].CurVal = def:GetTaskIDByIndex(i)
          Condition_LoadTaskList(tBase.Attr[6 + i])
        end
      elseif def.Type == 2 then
        tBase.Attr[9].CurVal = def.StartTime
        tBase.Attr[10].CurVal = def.EndTime
      else
        if def.Type == 3 then
          tBase.Attr[11].CurVal = {
            id = def.ItemID,
            num = 1
          }
          tBase.Attr[12].CurVal = def.ItemNum
        else
        end
      end
    end
    Log("num = " .. num)
  end
  local condition = self.widgets.singleEditorFrameBaseSetNPCPlotConditionBtntitle
  local CurVal = tBase.Attr[3].CurVal
  local Options = tBase.Attr[3].Options
  local option = tBase.Attr[3].GetOption(CurVal, Options)
  if option then
    local Name_StringID = option.Name_StringID
    condition:setText(GetS(Name_StringID))
  end
  self:ConditionOptionCallbackUI()
  self.widgets.singleEditorFrameBaseSetNPCPlotTalkBtntitle:setText(GetS(11027))
  if CurrentEditDef then
    Log("111OK:")
    tBase.Attr[4].Dialogues = {}
    local Dialogues = tBase.Attr[4].Dialogues
    local num = CurrentEditDef:getDialogueNum()
    Log("222num = " .. num)
    for i = 1, num do
      local dialoguesDef = CurrentEditDef:getDialogueDef(i - 1)
      if dialoguesDef then
        local AnswersList = {}
        local numAnswers = dialoguesDef:getAnswerNum()
        Log("333numAnswers = " .. numAnswers)
        for j = 1, 4 do
          local answerDef = dialoguesDef:getAnswerDef(j - 1)
          if answerDef then
            Log("444answerDef, OK:")
            table.insert(AnswersList, {
              Text = ConvertDialogueStr(answerDef.Text),
              MultiLangText = answerDef.MultiLangText,
              FuncType = answerDef.FuncType,
              Val = answerDef.Val
            })
            if answerDef.FuncType == 3 and 0 < answerDef.Val then
              Log("AddCreateId:")
              NpcTask_SaveCreateTaskId2Plot(answerDef.Val)
            end
          else
            table.insert(AnswersList, {
              Text = "",
              FuncType = 0,
              Val = 0
            })
          end
        end
        Log("555dialoguesDef, OK:")
        print("MultiLangText = ", dialoguesDef.MultiLangText)
        table.insert(Dialogues, {
          ID = dialoguesDef.ID,
          Text = ConvertDialogueStr(dialoguesDef.Text),
          MultiLangText = dialoguesDef.MultiLangText,
          Action = dialoguesDef.Action,
          Sound = dialoguesDef.Sound,
          Effect = dialoguesDef.Effect,
          Answers = AnswersList
        })
      end
    end
  end
  NpcTask_ReflashTask()
end

function SingleEditorFrameView:UpdateSingleEditorBaseSet_Store()
  self.widgets.singleEditorFrameBaseSetLine1:setVisible(true)
  self.widgets.singleEditorFrameBaseSetLine2:setVisible(true)
  self.widgets.singleEditorFrameBaseSetModelBorder:setVisible(false)
  if self.widgets.singleEditorNPCStoreItemSet:isVisible() then
    self.base_set:setVisible(false)
    self.base_set_store:setVisible(false)
  else
    self.base_set:setVisible(true)
    self.base_set_store:setVisible(true)
  end
end

function SingleEditorFrameView:UpdateSingleEditorBaseSet_Status(tBase)
  local effectCfg = {
    {
      toptext = GetS(25409),
      bottomtext = ""
    },
    {
      toptext = GetS(25410),
      bottomtext = ""
    },
    {
      toptext = GetS(25411),
      bottomtext = ""
    }
  }
  self.widgets.singleEditorFrameBaseSetLine1:setVisible(true)
  self.widgets.singleEditorFrameBaseSetLine2:setVisible(true)
  self.widgets.singleEditorFrameBaseSetModelBorder:setVisible(false)
  self.base_set_craft:setVisible(false)
  self.base_set_common:setVisible(false)
  self.base_set_furnace:setVisible(false)
  self.base_set_store:setVisible(false)
  self.widgets.singleEditorFrameBaseSetNPCPlot:setVisible(false)
  self.widgets.singleEditorAttrBox:setVisible(false)
  self.widgets.singleEditorFeature:setVisible(false)
  self.widgets.singleEditorInteraction:setVisible(false)
  self.widgets.singleEditorNPCStoreItemSet:setVisible(false)
  self.widgets.singleEditorPackage:setVisible(false)
  self.base_set_status:setVisible(true)
  local name = self.widgets.singleEditorFrameBaseSetStatusNameEdit
  local tip = self.widgets.singleEditorFrameBaseSetStatusDescTip
  local DescEdit = self.widgets.singleEditorFrameBaseSetStatusDescEdit
  local modelView = self.editorModelView
  local modelViewOri = modelView:getOrInitModelView()
  name:setText(CurrentEditDef.Name)
  print("UpdateSingleEditorBaseSet_Status: name = ", CurrentEditDef.Name, "desc" .. (CurrentEditDef.Desc or ""))
  SingleEditDesc = CurrentEditDef.Desc
  if SingleEditDesc == "" then
    tip:setText(GenerateUBBStr(GetS(10646)))
    tip:setColor({
      r = 185,
      g = 185,
      b = 185
    })
  else
    tip:setText(GenerateUBBStr(SingleEditDesc))
    tip:setColor({
      r = 255,
      g = 255,
      b = 255
    })
    DescEdit:setText(SingleEditDesc)
  end
  for i = 1, #effectCfg do
    local toptext = self.widgets.singleEditorFrameBaseSetStatusSelModel:getChildByPath("Btn" .. i .. ".Toptext")
    local bottomtext = self.widgets.singleEditorFrameBaseSetStatusSelModel:getChildByPath("Btn" .. i .. ".Bottomtext")
    local icon = self.widgets.singleEditorFrameBaseSetStatusSelModel:getChildByPath("Btn" .. i .. ".Icon")
    local delBtn = self.widgets.singleEditorFrameBaseSetStatusSelModel:getChildByPath("Btn" .. i .. ".Del")
    if tBase and tBase.Attr and tBase.Attr[i] and type(tBase.Attr[i].Getdef) == "function" and tBase.Attr[i]:Getdef() then
      local def = tBase.Attr[i]:Getdef()
      local path = tBase.Attr[i]:GetIconPath()
      if path then
        icon:setIcon(path)
        icon:setSize(74, 74)
      end
      if def then
        bottomtext:setText(def.Name or "")
      else
        bottomtext:setText("")
      end
      toptext:setText(effectCfg[i].toptext)
      if 1 < i then
        delBtn:setVisible(true)
      else
        delBtn:setVisible(false)
      end
    else
      icon:setIcon("ui://common/common2/icon_add_green")
      icon:setSize(48, 48)
      toptext:setText(effectCfg[i].toptext)
      bottomtext:setText(effectCfg[i].bottomtext)
      delBtn:setVisible(false)
    end
  end
  if ArchiveWorldDesc then
    if ShowTranslateBtn("mod_status_name", ArchiveWorldDesc.worldid) then
      ShowTranslateTextState("mod_status_name", ArchiveWorldDesc.worldid)
    end
    if ShowTranslateBtn("mod_status_desc", ArchiveWorldDesc.worldid) then
      ShowTranslateTextState("mod_status_desc", ArchiveWorldDesc.worldid)
    end
  end
  local body = UIActorBodyManager:getAvatarBody(99, false)
  if body then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelViewOri:attachActorBody(body, 0, false)
    else
      body:attachUIModelView(modelViewOri, 0, false)
    end
  end
  modelView:setVisible(true)
end

function SingleEditorFrameView:UpdateSingleEditorBaseSet_Common(tBase)
  self.widgets.singleEditorFrameBaseSetLine1:setVisible(true)
  self.widgets.singleEditorFrameBaseSetLine2:setVisible(true)
  self.widgets.singleEditorFrameBaseSetModelBorder:setVisible(false)
  self.base_set_common:setVisible(true)
  self.base_set_craft:setVisible(false)
  self.base_set_status:setVisible(false)
  self.base_set_furnace:setVisible(false)
  self.base_set_store:setVisible(false)
  self.widgets.singleEditorFrameBaseSetNPCPlot:setVisible(false)
  self.widgets.singleEditorAttrBox:setVisible(false)
  self.widgets.singleEditorFeature:setVisible(false)
  self.widgets.singleEditorInteraction:setVisible(false)
  self.widgets.singleEditorNPCStoreItemSet:setVisible(false)
  self.widgets.singleEditorPackage:setVisible(false)
  local name = self.widgets.singleEditorFrameBaseSetCommonNameEdit
  local tip = self.widgets.singleEditorFrameBaseSetCommonDescTip
  local DescEdit = self.widgets.singleEditorFrameBaseSetCommonDescEdit
  local editorIcon = self.widgets.singleEditorFrameBaseSetNewSingleEditorIcon
  local modelView = self.widgets.singleEditorFrameBaseSetNewEditorModelView
  local modelViewOri = modelView:getOrInitModelView()
  local topName = self.widgets.singleEditorFrameBaseSetTopName
  local nameDisplay = self.widgets.singleEditorFrameBaseSetCommonNameDisplay
  local descDisplay = self.widgets.singleEditorFrameBaseSetCommonDescDisplay
  if Current_Edit_Mode == 4 and (CurEditorClass == "block" or CurEditorClass == "actor" or CurEditorClass == "item") and ArchiveWorldDesc then
    if ShowTranslateBtn("mod_base_name", ArchiveWorldDesc.worldid) then
      ShowTranslateTextState("mod_base_name", ArchiveWorldDesc.worldid)
    end
    if ShowTranslateBtn("mod_base_desc", ArchiveWorldDesc.worldid) then
      ShowTranslateTextState("mod_base_desc", ArchiveWorldDesc.worldid)
    end
  end
  if CurEditorClass == "block" then
    Log("CurrentEditDef.ID = " .. CurrentEditDef.ID)
    if tonumber(CurrentEditDef.Texture2) then
      if CurrentEditDef.Type == "fullycustomblock" then
        MiniuiSetModelIcon(editorIcon, CurrentEditDef.Texture2, FULLY_BLOCK_MODEL)
      elseif CurrentEditDef.Type == "importmodel" then
        MiniuiSetModelIcon(editorIcon, CurrentEditDef.Texture2, IMPORT_BLOCK_MODEL)
      else
        MiniuiSetModelIcon(editorIcon, CurrentEditDef.Texture2)
      end
    else
      MiniuiSetItemIcon(CurrentEditDef.ID, editorIcon)
    end
    editorIcon:setVisible(true)
  elseif CurEditorClass == "actor" and CurrentEditDef.Model ~= "" then
    local clear = false
    clear = not IsLobbyShown()
    local body
    local editType = math.floor(CurrentEditDef.ModelType / 10000)
    if CurrentEditDef.ModelType ~= 3 then
      if CurrentEditDef.ModelType == MONSTER_CUSTOM_MODEL then
        body = UIActorBodyManager:getCustomActorBody(CurrentEditDef.Model, ACTOR_MODEL, clear)
      elseif CurrentEditDef.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
        body = UIActorBodyManager:getCustomActorBody(CurrentEditDef.Model, FULLY_ACTOR_MODEL, clear)
      elseif CurrentEditDef.ModelType == MONSTER_IMPORT_MODEL then
        body = UIActorBodyManager:getCustomActorBody(CurrentEditDef.Model, IMPORT_ACTOR_MODEL, clear)
      elseif editType == MONSTER_HORSE_MODEL then
        local horseID = CurrentEditDef.ModelType - math.floor(CurrentEditDef.ModelType / 10000) * 10000
        body = UIActorBodyManager:getHorseBody(horseID)
      else
        body = UIActorBodyManager:getMonsterBody(CurrentEditDef.ID, clear)
      end
    else
      local model = string.sub(CurrentEditDef.Model, 2, string.len(CurrentEditDef.Model))
      if CurrentEditDef.gamemod then
        local avatarJson = CurrentEditDef.gamemod:getModAvatarInfo(CurrentEditDef.ID)
        avatarJson = JSON:decode(avatarJson)
        body = AvatarGetBodyByIndex(tonumber(model), nil, avatarJson)
      else
        body = AvatarGetBodyByIndex(tonumber(model))
      end
    end
    if body then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        modelViewOri:attachActorBody(body)
      else
        body:attachUIModelView(modelViewOri)
      end
    end
    if body and type(body.showAllSkins) == "function" and type(body.showSkin) == "function" and (CurrentEditDef.ID == 3233 or CurrentEditDef.ID == 3234) then
      body:showAllSkins(false)
      body:showSkin("body", true)
      body:showSkin("shoe_base1", true)
      body:showSkin("leg_base1", false)
      body:showSkin("head_base_1", true)
      body:showSkin("breast_base_1", true)
      if CurrentEditDef.ID == 3233 then
        body:showSkin("face7", true)
      elseif CurrentEditDef.ID == 3234 then
        body:showSkin("face1", true)
      end
    end
    modelView:setVisible(true)
  elseif CurEditorClass == "item" and CurrentEditDef.Icon ~= "" then
    print("UpdateSingleEditorBaseSet icon, id", CurrentEditDef.Icon, CurrentEditDef.ID)
    MiniuiSetItemIcon(CurrentEditDef.ID, editorIcon)
    editorIcon:setVisible(true)
  end
  name:setText(CurrentEditDef.Name)
  print("UpdateSingleEditorBaseSet: name = ", CurrentEditDef.Name)
  SingleEditDesc = ParseItemDescString(CurrentEditDef.Desc)
  if CurEditorClass == "block" then
    local itemDef = ModEditorMgr:getBlockItemDefById(CurrentEditDef.ID)
    if itemDef == nil then
      itemDef = ModEditorMgr:getItemDefById(CurrentEditDef.ID)
    end
    if itemDef == nil then
      itemDef = ItemDefCsv:get(CurrentEditDef.ID)
    end
    name:setText(itemDef.Name)
    SingleEditDesc = ParseItemDescString(itemDef.Desc)
  end
  if CurEditorClass == "actor" then
    topName:setVisible(true)
    nameDisplay:setVisible(true)
    descDisplay:setVisible(true)
    if CurrentEditDef.NameDisPlay then
      self.widgets.singleEditorFrameBaseSetCommonNameDisplayShowIcon:setVisible(true)
      self.widgets.singleEditorFrameBaseSetCommonNameDisplayHideIcon:setVisible(false)
    else
      self.widgets.singleEditorFrameBaseSetCommonNameDisplayShowIcon:setVisible(false)
      self.widgets.singleEditorFrameBaseSetCommonNameDisplayHideIcon:setVisible(true)
    end
    if CurrentEditDef.DescDisplay then
      self.widgets.singleEditorFrameBaseSetCommonDescDisplayShowIcon:setVisible(true)
      self.widgets.singleEditorFrameBaseSetCommonDescDisplayHideIcon:setVisible(false)
    else
      self.widgets.singleEditorFrameBaseSetCommonDescDisplayShowIcon:setVisible(false)
      self.widgets.singleEditorFrameBaseSetCommonDescDisplayHideIcon:setVisible(true)
    end
    self:SetTopName(CurrentEditDef.NameDisPlay, CurrentEditDef.DescDisplay)
  end
  print("kekeke SingleEditDesc", SingleEditDesc)
  if SingleEditDesc == "" then
    tip:setText(GenerateUBBStr(GetS(10646)))
    tip:setColor({
      r = 185,
      g = 185,
      b = 185
    })
  else
    tip:setText(GenerateUBBStr(SingleEditDesc))
    tip:setColor({
      r = 255,
      g = 255,
      b = 255
    })
    DescEdit:setText(SingleEditDesc)
  end
  tBase.ResetEditorName = CurrentEditDef.Name
  tBase.ResetEditorDesc = CurrentEditDef.Desc
  tBase.ResetEditorDialogue = CurrentEditDef.Dialogue
  local t = tBase.Attr[1]
  name = self.widgets.singleEditorFrameBaseSetCommonSelModelName
  name:setText(GetS(t.Name_StringID))
  print("kekeke singleeditorbaseset t", t)
  for i = 1, 3 do
    local btn = self.widgets.singleEditorFrameBaseSetCommonSelModel:getChild("Btn" .. i)
    if i <= #t.Boxes then
      btn:setVisible(true)
      local del = btn:getChild("Del")
      local icon = btn:getChild("Icon")
      local addIcon = btn:getChild("AddIcon")
      if t.CurVal[i] ~= "0" and t.CurVal[i] ~= "" then
        icon:setVisible(true)
        addIcon:setVisible(false)
        if CurEditorClass == "actor" then
          if CurrentEditDef.ModelType == MONSTER_CUSTOM_MODEL then
            MiniuiSetModelIcon(icon, CurrentEditDef.Model, ACTOR_MODEL)
          elseif CurrentEditDef.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
            MiniuiSetModelIcon(icon, CurrentEditDef.Model, FULLY_ACTOR_MODEL)
          elseif CurrentEditDef.ModelType == MONSTER_IMPORT_MODEL then
            MiniuiSetModelIcon(icon, CurrentEditDef.Model, IMPORT_ACTOR_MODEL)
          else
            local modVal = math.floor(t.CurVal[1] / 10000)
            local modelVal = t.CurVal[1] - math.floor(t.CurVal[1] / 10000) * 10000
            if modVal == 2 then
              local skinDef = RoleSkinCsv:get(modelVal)
              if skinDef then
                icon:setIcon("ui/roleicons/" .. skinDef.Head .. ".png")
              end
            elseif modVal == MONSTER_HORSE_MODEL then
              local storeHorseDef = DefMgr:getStoreHorseByID(modelVal)
              if storeHorseDef then
                icon:setIcon("ui/rideicons/" .. storeHorseDef.HeadID .. ".png")
              end
            elseif CurrentEditDef.ModelType == 3 then
              local model = string.sub(CurrentEditDef.Model, 2, string.len(CurrentEditDef.Model))
              if CurrentEditDef.gamemod then
                local avatarJson = CurrentEditDef.gamemod:getModAvatarInfo(CurrentEditDef.ID)
                avatarJson = JSON:decode(avatarJson)
                HeadCtrl:SetAvatarHeadIcon(icon, avatarJson, CurrentEditDef.ID)
              elseif ModsLib_isMapMod() then
                MiniuiAvatarSetIconByID(CurrentEditDef, icon)
              else
                MiniuiAvatarSetIconByIDEx(model, icon)
              end
            elseif gFunc_isFileExist("ui/roleicons/" .. modelVal .. ".png") then
              icon:setIcon("ui/roleicons/" .. modelVal .. ".png")
            else
              icon:setIcon("ui/roleicons/" .. t.CurVal[1] .. ".png")
            end
          end
        elseif CurEditorClass == "item" then
          MiniuiSetItemIcon(CurrentEditDef.ID, icon)
        elseif CurEditorClass == "block" then
          MiniuiSetItemIcon(CurrentEditDef.ID, icon)
        end
      else
        icon:setVisible(false)
        addIcon:setVisible(true)
      end
      if t.Boxes[i].NotShowDel then
        del:setVisible(false)
      end
    else
      btn:setVisible(false)
    end
  end
  self.widgets.singleEditorFrameBaseSetCommonModelScale:setVisible(false)
  if CurEditorClass == "actor" then
    t = tBase.Attr[2]
    local name = self.widgets.singleEditorFrameBaseSetCommonModelScaleName
    local valFont = self.widgets.singleEditorFrameBaseSetCommonModelScaleVal
    local desc = self.widgets.singleEditorFrameBaseSetCommonModelScaleDesc
    local bar = self.widgets.singleEditorFrameBaseSetCommonModelScaleBar
    local curVal = t.CurVal
    self:SetBarMinMax(bar, t.Min, t.Max, t.CurVal, t.Step, "donotRefreshBro")
    name:setText(GetS(t.Name_StringID))
    valFont:setText(curVal)
    if t.GetDesc then
      desc:setText(t.GetDesc(tonumber(curVal)))
    else
      desc:setText("")
    end
    self.widgets.singleEditorFrameBaseSetCommonModelScale:setVisible(true)
    self:UpdateEditorModelScale()
  end
  if CurEditorClass == "item" then
    self:UpdatePhysxModelScale()
  end
end

function SingleEditorFrameView:SetBaseByReloadActor(data)
  local name = self.widgets.singleEditorFrameBaseSetCommonNameEdit
  local tip = self.widgets.singleEditorFrameBaseSetCommonDescTip
  local DescEdit = self.widgets.singleEditorFrameBaseSetCommonDescEdit
  name:setText(data.ResetEditorName)
  SingleEditDesc = data.ResetEditorDesc
  if SingleEditDesc == "" then
    tip:setText(GetS(10646))
    tip:setColor({
      r = 185,
      g = 185,
      b = 185
    })
  else
    tip:setText(GenerateUBBStr(SingleEditDesc))
    tip:setColor({
      r = 255,
      g = 255,
      b = 255
    })
    DescEdit:setText(SingleEditDesc)
  end
  local modelView = self.widgets.singleEditorFrameBaseSetNewEditorModelView
  local modelViewOri = modelView:getOrInitModelView()
  local icon = self.widgets.singleEditorFrameBaseSetCommonSelModelBtn1Icon
  local clear = not IsLobbyShown()
  local body
  if data.ModelRelevantName ~= "" then
    ModelRelevantID = data.ModelRelevantID
    ModelRelevantName = data.ModelRelevantName
    if data.ModelRelevantID == 0 then
      body = UIActorBodyManager:getCustomActorBody(data.ModelRelevantName, ACTOR_MODEL, clear)
      MiniuiSetModelIcon(icon, data.ModelRelevantName, ACTOR_MODEL)
    elseif data.ModelRelevantID == -1 then
      body = UIActorBodyManager:getCustomActorBody(data.ModelRelevantName, FULLY_ACTOR_MODEL, clear)
      MiniuiSetModelIcon(icon, data.ModelRelevantName, FULLY_ACTOR_MODEL)
    elseif data.ModelRelevantID == -2 then
      body = UIActorBodyManager:getCustomActorBody(data.ModelRelevantName, IMPORT_ACTOR_MODEL, clear)
      MiniuiSetModelIcon(icon, data.ModelRelevantName, IMPORT_ACTOR_MODEL)
    end
  end
  if body then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelViewOri:attachActorBody(body)
    else
      body:attachUIModelView(modelViewOri)
    end
    modelView:setVisible(true)
  end
end

function SingleEditorFrameView:UpdateSingleEditorBaseSet()
  local modelView = self.widgets.singleEditorFrameBaseSetNewEditorModelView
  local editorIcon = self.widgets.singleEditorFrameBaseSetNewSingleEditorIcon
  local topName = self.widgets.singleEditorFrameBaseSetTopName
  local nameDisplay = self.widgets.singleEditorFrameBaseSetCommonNameDisplay
  local descDisplay = self.widgets.singleEditorFrameBaseSetCommonDescDisplay
  local npcPlot = self.widgets.singleEditorFrameBaseSetNPCPlot
  local nameTranslateBtn = self.widgets.singleEditorFrameBaseSetCommonTranslateName
  local descTranslateBtn = self.widgets.singleEditorFrameBaseSetCommonTranslateDesc
  modelView:setVisible(false)
  editorIcon:setVisible(false)
  topName:setVisible(false)
  nameDisplay:setVisible(false)
  descDisplay:setVisible(false)
  npcPlot:setVisible(false)
  self.base_set_store:setVisible(false)
  self.base_set_status:setVisible(false)
  nameTranslateBtn:setVisible(false)
  descTranslateBtn:setVisible(false)
  local tBase = modeditor.config[CurEditorClass][1]
  if CurEditorClass == "craft" then
    self:UpdateSingleEditorBaseSet_Craft(tBase)
  elseif CurEditorClass == "furnace" then
    self:UpdateSingleEditorBaseSet_Furnace(tBase)
  elseif CurEditorClass == "plot" then
    self:UpdateSingleEditorBaseSet_Plot(tBase)
  elseif CurEditorClass == "store" then
    self:UpdateSingleEditorBaseSet_Store()
  elseif CurEditorClass == "status" then
    self:UpdateSingleEditorBaseSet_Status(tBase)
  else
    self:UpdateSingleEditorBaseSet_Common(tBase)
  end
  UpdateCustomEquipBaseSet()
end

isEditCustomEquip = false

function UpdateCustomEquipBaseSet()
  isEditCustomEquip = false
  if CurEditorClass == "item" then
    local Type = CurrentEditDef.Type or 0
    local CopyID = CurrentEditDef.CopyID or 0
    local itemId = CurrentEditDef.ID or 0
    isEditCustomEquip = GetInst("ModsLibEditorItemPartMgr"):IsCustomEquip(CurrentEditDef.CopyID)
    if CurEditorIsCopied and Type == ITEM_TYPE_EQUIP then
      isEditCustomEquip = true
    end
  end
  local sefMgr = GetInst("SingleEditorFrameManager")
  local equipEditBtn = sefMgr:getWidgets("singleEditorFrameBaseSetCommonEditEquip")
  local equipSelectSlotBtn = sefMgr:getWidgets("singleEditorFrameBaseSetCommonSelectEquipSlot")
  if isEditCustomEquip then
    GetInst("ModsLibEditorItemPartMgr"):OnInit(CurrentEditDef)
    equipEditBtn:setVisible(true)
    equipSelectSlotBtn:setVisible(true)
  else
    equipEditBtn:setVisible(false)
    equipSelectSlotBtn:setVisible(false)
  end
  GetInst("ModsLibEditorItemPartMgr"):InitShowModelBtnState(isEditCustomEquip)
end

function SingleEditorFrameView:UpdateSingleAttribute_PhysxSlider(uiname, index, dataval)
  local fuluiname = uiname .. index
  local uiFrame = self.widgets.singleEditorAttrBoxPlane:getChild(fuluiname)
  if uiFrame then
  else
    uiFrame = UIPackage:createObject("ugc_singleEditorFrame", "NewEditorSliderTemplate211111")
    uiFrame:setName(fuluiname)
    self.widgets.singleEditorAttrBoxPlane:addChild(uiFrame)
    local bar = uiFrame:getChild("Bar")
    bar:setMouseWheelEnabled(false)
    self:addEventListener(bar, UIEventType_Changed, "NewEditorSliderTemplateBar_OnValueChanged")
    local LeftBtn = uiFrame:getChild("LeftBtn")
    self:addEventListener(LeftBtn, UIEventType_Click, "NewEditorSliderTemplateLeftBtn_OnClick")
    local RightBtn = uiFrame:getChild("RightBtn")
    self:addEventListener(RightBtn, UIEventType_Click, "NewEditorSliderTemplateRightBtn_OnClick")
    local Name = uiFrame:getChild("Name")
    local nameTextFormat = Name:getTextFormat()
    if nameTextFormat.setUnderline then
      nameTextFormat:setUnderline(true)
    end
    Name:applyTextFormat()
    self:addEventListener(Name, UIEventType_RollOver, "ButtonWithTips_OnRollOver")
    self:addEventListener(Name, UIEventType_RollOut, "ButtonWithTips_OnRollOut")
  end
  if uiFrame then
    local name = uiFrame:getChild("Name")
    local valFont = uiFrame:getChild("Val")
    local desc = uiFrame:getChild("Desc")
    local bar = uiFrame:getChild("Bar")
    self:SetBarMinMaxStep_CheckCur(dataval, bar)
    local curVal = dataval.CurVal
    name:setText(GenerateUBBStr(GetS(dataval.Name_StringID)))
    name:setColor({
      r = 61,
      g = 69,
      b = 70
    })
    valFont:setText(curVal)
    local limit = {
      TxtMin = dataval.TxtMin or dataval.Min or 0,
      TxtMax = dataval.TxtMax or dataval.Max or 1
    }
    valFont:setCustomData(limit)
    self:addEventListener(valFont, UIEventType_LostFocus, "SingleEditorAttrsEditBtn_OnFocusLost")
    if (dataval.TxtMin and dataval.TxtMin >= 0 or not dataval.TxtMin and dataval.Min >= 0) and dataval.Step and math.floor(dataval.Step) == dataval.Step then
      valFont:setKeyboardType(4)
    else
      valFont:setKeyboardType(2)
    end
    if dataval.GetDesc then
      desc:setText(dataval.GetDesc(tonumber(curVal)))
    else
      desc:setText("")
    end
  end
  return uiFrame
end

function SetSwitchBtnState(switchName, state)
  local point = getglobal(switchName .. "Point")
  local uiName = switchName .. "Name"
  if point then
    if state == 1 then
      point:SetPoint("right", switchName, "right", 0, 0)
      if HasUIFrame(uiName) then
        if string.find(switchName, "CanBurn") then
          getglobal(uiName):SetText(GetS(1558))
        else
          getglobal(uiName):SetText(GetS(21742))
        end
      end
    else
      point:SetPoint("left", switchName, "left", 0, 0)
      if HasUIFrame(uiName) then
        if string.find(switchName, "CanBurn") then
          getglobal(uiName):SetText(GetS(1559))
        else
          getglobal(uiName):SetText(GetS(21743))
        end
      end
    end
    getglobal(uiName):SetPoint("center", switchName .. "Point", "center", 0, 0)
  end
end

function SingleEditorFrameView:UpdateSingleAttribute_PhysxSwitch(uiname, index, dataval)
  local fuluiname = uiname .. index
  local uiFrame = self.widgets.singleEditorAttrBoxPlane:getChild(fuluiname)
  if uiFrame then
  else
    uiFrame = UIPackage:createObject("ugc_singleEditorFrame", "NewEditorSwitchTemplate211111")
    uiFrame:setName(fuluiname)
    self.widgets.singleEditorAttrBoxPlane:addChild(uiFrame)
    local switchBtn = uiFrame:getChild("Btn")
    self:addEventListener(switchBtn, UIEventType_Click, "EditorSwitchOnClick")
    local Name = uiFrame:getChild("Name")
    local nameTextFormat = Name:getTextFormat()
    if nameTextFormat.setUnderline then
      nameTextFormat:setUnderline(true)
    end
    Name:applyTextFormat()
    self:addEventListener(Name, UIEventType_RollOver, "ButtonWithTips_OnRollOver")
    self:addEventListener(Name, UIEventType_RollOut, "ButtonWithTips_OnRollOut")
  end
  if uiFrame then
    local name = uiFrame:getChild("Name")
    local switchBtn = uiFrame:getChild("Btn")
    name:setText(GenerateUBBStr(GetS(dataval.Name_StringID)))
    local state = dataval.CurVal and 1 or 0
    if dataval.ENName == "UseGravity" then
      state = dataval.CurVal == 1 and 1 or 0
    end
    if dataval.Name_StringID == 11504 then
      if dataval.CurVal == 2 then
        state = 0
      end
      if dataval.CurVal == 3 then
        state = 1
      end
    end
    local switchBtnC = switchBtn:getController("c1")
    if (state == 0 or state == 1) and switchBtnC then
      switchBtnC:setSelectedIndex(state)
      local switchBtnName = switchBtn:getChild("Name")
      if switchBtnName then
        switchBtnName:setText(state == 1 and GetS(21742) or GetS(21743))
      end
    end
  end
  return uiFrame
end

function SingleEditorFrameView:UpdateSingleAttribute_PhysxOption(uiname, index, dataval)
  local fuluiname = uiname .. index
  local uiFrame = self.widgets.singleEditorAttrBoxPlane:getChild(fuluiname)
  if uiFrame then
  else
    uiFrame = UIPackage:createObject("ugc_singleEditorFrame", "NewEditorOptionTemplate11111")
    uiFrame:setName(fuluiname)
    self.widgets.singleEditorAttrBoxPlane:addChild(uiFrame)
    local Btn = uiFrame:getChild("Btn")
    self:addEventListener(Btn, UIEventType_Click, "NewEditorOptionTemplateBtn_OnClick")
    local EditBtn = uiFrame:getChild("EditBtn")
    EditBtn:setVisible(true)
    self:addEventListener(EditBtn, UIEventType_Click, "PhysxMaterialOptionEditBtn_OnClick")
    local Name = uiFrame:getChild("Name")
    local nameTextFormat = Name:getTextFormat()
    if nameTextFormat.setUnderline then
      nameTextFormat:setUnderline(true)
    end
    Name:applyTextFormat()
    self:addEventListener(Name, UIEventType_RollOver, "ButtonWithTips_OnRollOver")
    self:addEventListener(Name, UIEventType_RollOut, "ButtonWithTips_OnRollOut")
  end
  if uiFrame then
    local name = uiFrame:getChild("Name")
    name:setText(GenerateUBBStr(GetS(dataval.Name_StringID)))
    name:setColor({
      r = 61,
      g = 69,
      b = 70
    })
    local btn = uiFrame:getChild("Btn")
    local btnName = btn:getChild("Name")
    local MatDef = DefMgr:getPhysicsMaterialDef(dataval.CurVal)
    if MatDef then
      if MatDef.CopyID > 0 then
        btnName:setText(MatDef.Name)
      else
        btnName:setText(GetS(MatDef.NameStringID))
      end
    end
  end
  return uiFrame
end

function SingleEditorFrameView:UpdateSingleAttribute_PackSlider(uiname, index, dataval)
  local fuluiname = uiname .. index
  local uiFrame = self.widgets.singleEditorAttrBoxPlane:getChild(fuluiname)
  if uiFrame then
  else
    uiFrame = UIPackage:createObject("ugc_singleEditorFrame", "NewEditorSliderTemplate211111")
    uiFrame:setName(fuluiname)
    self.widgets.singleEditorAttrBoxPlane:addChild(uiFrame)
    local bar = uiFrame:getChild("Bar")
    bar:setMouseWheelEnabled(false)
    self:addEventListener(bar, UIEventType_Changed, "NewEditorSliderTemplateBar_OnValueChanged")
    local LeftBtn = uiFrame:getChild("LeftBtn")
    self:addEventListener(LeftBtn, UIEventType_Click, "NewEditorSliderTemplateLeftBtn_OnClick")
    local RightBtn = uiFrame:getChild("RightBtn")
    self:addEventListener(RightBtn, UIEventType_Click, "NewEditorSliderTemplateRightBtn_OnClick")
    local Name = uiFrame:getChild("Name")
    local nameTextFormat = Name:getTextFormat()
    if nameTextFormat.setUnderline then
      nameTextFormat:setUnderline(true)
    end
    Name:applyTextFormat()
    self:addEventListener(Name, UIEventType_RollOver, "ButtonWithTips_OnRollOver")
    self:addEventListener(Name, UIEventType_RollOut, "ButtonWithTips_OnRollOut")
  end
  if uiFrame then
    local name = uiFrame:getChild("Name")
    local valFont = uiFrame:getChild("Val")
    local desc = uiFrame:getChild("Desc")
    local bar = uiFrame:getChild("Bar")
    self:SetBarMinMaxStep_CheckCur(dataval, bar)
    local curVal = dataval.CurVal
    name:setText(GenerateUBBStr(GetS(dataval.Name_StringID)))
    name:setColor({
      r = 61,
      g = 69,
      b = 70
    })
    valFont:setText(curVal)
    local limit = {
      TxtMin = dataval.TxtMin or dataval.Min or 0,
      TxtMax = dataval.TxtMax or dataval.Max or 1
    }
    valFont:setCustomData(limit)
    self:addEventListener(valFont, UIEventType_LostFocus, "SingleEditorAttrsEditBtn_OnFocusLost")
    if (dataval.TxtMin and dataval.TxtMin >= 0 or not dataval.TxtMin and dataval.Min >= 0) and dataval.Step and math.floor(dataval.Step) == dataval.Step then
      valFont:setKeyboardType(4)
    else
      valFont:setKeyboardType(2)
    end
    if dataval.GetDesc then
      desc:setText(GenerateUBBStr(dataval.GetDesc(tonumber(curVal))))
    else
      desc:setText("")
    end
  end
  return uiFrame
end

function SingleEditorFrameView:UpdateSingleAttribute_PackSwitch(uiname, index, dataval)
  local fuluiname = uiname .. index
  local uiFrame = self.widgets.singleEditorAttrBoxPlane:getChild(fuluiname)
  if uiFrame then
  else
    uiFrame = UIPackage:createObject("ugc_singleEditorFrame", "NewEditorSwitchTemplate211111")
    uiFrame:setName(fuluiname)
    self.widgets.singleEditorAttrBoxPlane:addChild(uiFrame)
    local switchBtn = uiFrame:getChild("Btn")
    self:addEventListener(switchBtn, UIEventType_Click, "EditorSwitchOnClick")
    local Name = uiFrame:getChild("Name")
    local nameTextFormat = Name:getTextFormat()
    if nameTextFormat.setUnderline then
      nameTextFormat:setUnderline(true)
    end
    Name:applyTextFormat()
    self:addEventListener(Name, UIEventType_RollOver, "ButtonWithTips_OnRollOver")
    self:addEventListener(Name, UIEventType_RollOut, "ButtonWithTips_OnRollOut")
  end
  if uiFrame then
    local name = uiFrame:getChild("Name")
    local switchBtn = uiFrame:getChild("Btn")
    name:setText(GenerateUBBStr(GetS(dataval.Name_StringID)))
    name:setColor({
      r = 55,
      g = 54,
      b = 41
    })
    local state = dataval.CurVal and 1 or 0
    local switchBtnC = switchBtn:getController("c1")
    if (state == 0 or state == 1) and switchBtnC then
      switchBtnC:setSelectedIndex(state)
      local switchBtnName = switchBtn:getChild("Name")
      if switchBtnName then
        switchBtnName:setText(state == 1 and GetS(21742) or GetS(21743))
      end
    end
  end
  return uiFrame
end

function SingleEditorFrameView:UpdateSingleAttribute_Slider(uiname, index, dataval)
  local fuluiname = uiname .. index
  local uiFrame = self.widgets.singleEditorAttrBoxPlane:getChild(fuluiname)
  if uiFrame then
  else
    uiFrame = UIPackage:createObject("ugc_singleEditorFrame", "NewEditorSliderTemplate211111")
    uiFrame:setName(fuluiname)
    self.widgets.singleEditorAttrBoxPlane:addChild(uiFrame)
    local bar = uiFrame:getChild("Bar")
    bar:setMouseWheelEnabled(false)
    self:addEventListener(bar, UIEventType_Changed, "NewEditorSliderTemplateBar_OnValueChanged")
    local LeftBtn = uiFrame:getChild("LeftBtn")
    self:addEventListener(LeftBtn, UIEventType_Click, "NewEditorSliderTemplateLeftBtn_OnClick")
    local RightBtn = uiFrame:getChild("RightBtn")
    self:addEventListener(RightBtn, UIEventType_Click, "NewEditorSliderTemplateRightBtn_OnClick")
  end
  if uiFrame then
    local name = uiFrame:getChild("Name")
    local richName = uiFrame:getChild("RichName")
    local valFont = uiFrame:getChild("Val")
    local desc = uiFrame:getChild("Desc")
    local bar = uiFrame:getChild("Bar")
    self:SetBarMinMaxStep_CheckCur(dataval, bar)
    local curVal = dataval.CurVal
    if dataval.MoustOverTip then
      local text = GenerateUBBStr("#L" .. GetS(dataval.Name_StringID))
      richName:setVisible(true)
      name:setVisible(false)
      richName:setText(text)
      richName:setColor({
        r = 61,
        g = 69,
        b = 70
      })
    else
      richName:setVisible(false)
      name:setVisible(true)
      name:setText(GetS(dataval.Name_StringID))
    end
    local limit = {
      TxtMin = dataval.TxtMin or dataval.Min or 0,
      TxtMax = dataval.TxtMax or dataval.Max or 1
    }
    valFont:setCustomData(limit)
    if (dataval.TxtMin and dataval.TxtMin >= 0 or not dataval.TxtMin and dataval.Min >= 0) and dataval.Step and math.floor(dataval.Step) == dataval.Step then
      valFont:setKeyboardType(4)
    else
      valFont:setKeyboardType(2)
    end
    self:addEventListener(valFont, UIEventType_LostFocus, "SingleEditorAttrsEditBtn_OnFocusLost")
    if dataval.ValShowType == "Percent" then
      valFont:setText(curVal .. "%")
    elseif dataval.ValShowType == "1W_Percent" then
      local tempVal = math.ceil(curVal / 100)
      valFont:setText(tostring(tempVal))
    else
      valFont:setText(curVal)
    end
    if dataval.GetDesc then
      desc:setText(dataval.GetDesc(tonumber(curVal)))
    else
      desc:setText("")
    end
  end
  return uiFrame
end

function SingleEditorFrameView:UpdateSingleAttribute_Line(uiname, index, dataval)
  local fuluiname = uiname .. index
  local uiFrame = self.widgets.singleEditorAttrBoxPlane:getChild(fuluiname)
  if uiFrame then
  else
    uiFrame = UIPackage:createObject("ugc_singleEditorFrame", "NewEditorLineTemplate11111")
    uiFrame:setName(fuluiname)
    self.widgets.singleEditorAttrBoxPlane:addChild(uiFrame)
    local HelpBtn = uiFrame:getChild("HelpBtn")
    self:addEventListener(HelpBtn, UIEventType_Click, "SingleEditorFeatureHelpBtn_OnClick")
  end
  if uiFrame then
    local Title = uiFrame:getChild("Title")
    if dataval.Title_StringID then
      if self.widgets.singleEditorFrameRightTopTitle:isVisible() then
        self.widgets.singleEditorFrameRightTopTitle:setVisible(false)
      end
      Title:setVisible(true)
      Title:setText(GetS(dataval.Title_StringID))
      local HelpBtn = uiFrame:getChild("HelpBtn")
      if dataval.Title_StringID == 6583 then
        HelpBtn:setVisible(true)
      else
        HelpBtn:setVisible(false)
      end
    else
      Title:setVisible(false)
    end
  end
  return uiFrame
end

function SingleEditorFrameView:UpdateSingleAttribute_Switch(uiname, index, dataval)
  local fuluiname = uiname .. index
  local uiFrame = self.widgets.singleEditorAttrBoxPlane:getChild(fuluiname)
  if uiFrame then
  else
    uiFrame = UIPackage:createObject("ugc_singleEditorFrame", "NewEditorSwitchTemplate211111")
    uiFrame:setName(fuluiname)
    self.widgets.singleEditorAttrBoxPlane:addChild(uiFrame)
    local switchBtn = uiFrame:getChild("Btn")
    self:addEventListener(switchBtn, UIEventType_Click, "EditorSwitchOnClick")
  end
  if uiFrame then
    local name = uiFrame:getChild("Name")
    local switchBtn = uiFrame:getChild("Btn")
    name:setText(GetS(dataval.Name_StringID))
    name:setColor({
      r = 61,
      g = 69,
      b = 70
    })
    local state = dataval.CurVal and 1 or 0
    local switchBtnC = switchBtn:getController("c1")
    if (state == 0 or state == 1) and switchBtnC then
      switchBtnC:setSelectedIndex(state)
      local switchBtnName = switchBtn:getChild("Name")
      if switchBtnName then
        switchBtnName:setText(state == 1 and GetS(21742) or GetS(21743))
      end
    end
  end
  return uiFrame
end

function SingleEditorFrameView:UpdateSingleAttribute_Selection(uiname, index, dataval)
  local fuluiname = uiname .. index
  local uiFrame = self.widgets.singleEditorAttrBoxPlane:getChild(fuluiname)
  if uiFrame then
  else
    uiFrame = UIPackage:createObject("ugc_singleEditorFrame", "NewEditorSelectionTemplate11111")
    uiFrame:setName(fuluiname)
    self.widgets.singleEditorAttrBoxPlane:addChild(uiFrame)
    for j = 1, 3 do
      local btn = uiFrame:getChild("Btn" .. j)
      btn:setCustomData(j)
      local btnBtn = btn:getChild("Btn")
      self:addEventListener(btnBtn, UIEventType_Click, "NewEditorSelBtnTemplate_OnClick")
      local del = btn:getChild("Del")
      self:addEventListener(del, UIEventType_Click, "NewEditorSelBtnTemplateDel_OnClick")
    end
  end
  if uiFrame then
    local name = uiFrame:getChild("Name")
    name:setText(GetS(dataval.Name_StringID))
    local t_curVal = dataval.CurVal
    print("kekeke Selection", dataval.Name_StringID, t_curVal, dataval.Boxes)
    if dataval.Def == "PackDef" and dataval.ENName == "iCostItem" then
      t_curVal = dataval.GetInitVal()
    end
    for j = 1, 3 do
      local btn = uiFrame:getChild("Btn" .. j)
      if j <= #dataval.Boxes then
        btn:setVisible(true)
        local del = btn:getChild("Del")
        local icon = btn:getChild("Icon")
        local addIcon = btn:getChild("AddIcon")
        local enableUI11 = btn:getChild("Forbidden")
        enableUI11:setVisible(false)
        if t_curVal[j] and (type(t_curVal[j]) == "number" and 0 < t_curVal[j] or type(t_curVal[j]) == "string" and t_curVal[j] ~= "") then
          del:setVisible(true)
          icon:setVisible(true)
          addIcon:setVisible(false)
          local dropId = -1
          if dataval.Def == "ToolDef" and dataval.ENName == "ConsumeID" or dataval.Def == "GunDef" and dataval.ENName == "BulletID" then
            local def = ModEditorMgr:getProjectileDefById(t_curVal[j])
            if def == nil then
              def = ProjectileDefCsv:get(t_curVal[j], true)
            end
            dropId = def.ID
            MiniuiSetItemIcon(def.ID, icon)
          elseif dataval.ENName == "BuffId" then
            if SingleEditorFrame_Switch_New then
              local path = GetInst("ModsLibDataManager"):GetStatusIconPath(t_curVal[j])
              dropId = t_curVal[j]
              if path ~= "" then
                icon:setIcon(path)
              else
                del:setVisible(false)
                icon:setVisible(false)
                addIcon:setVisible(true)
              end
            else
              local buffDef = DefMgr:getBuffDef(t_curVal[j])
              if buffDef then
                icon:setIcon("ui/bufficons/" .. buffDef.IconName .. ".png")
              end
            end
          else
            dropId = t_curVal[j]
            MiniuiSetItemIcon(t_curVal[j], icon)
          end
          if GetInst("ModsLibPkgManager"):CheckIsEditPluginInPkg() and dropId ~= -1 then
            local isEnable = true
            local ctrl = GetInst("MiniUIManager"):GetCtrl("ModsLibPkg")
            if ctrl then
              isEnable = ctrl:isEnable(dropId)
            else
              isEnable = false
              local gamemod = ModEditorMgr:getCurrentEditMod()
              if gamemod then
                isEnable = gamemod:getIsDefDiscard(2, dropId, 1) or gamemod:getIsDefDiscard(4, dropId, 1)
              end
            end
            if isEnable then
              enableUI11:setVisible(false)
            else
              enableUI11:setVisible(true)
            end
          end
        else
          del:setVisible(false)
          icon:setVisible(false)
          addIcon:setVisible(true)
        end
        if dataval.Boxes[j].NotShowDel then
          del:setVisible(false)
        end
      else
        btn:setVisible(false)
      end
    end
  end
  return uiFrame
end

function SingleEditorFrameView:UpdateSingleAttribute_Option(uiname, index, dataval)
  local fuluiname = uiname .. index
  local uiFrame = self.widgets.singleEditorAttrBoxPlane:getChild(fuluiname)
  if uiFrame then
  else
    uiFrame = UIPackage:createObject("ugc_singleEditorFrame", "NewEditorOptionTemplate11111")
    uiFrame:setName(fuluiname)
    self.widgets.singleEditorAttrBoxPlane:addChild(uiFrame)
    local Btn = uiFrame:getChild("Btn")
    self:addEventListener(Btn, UIEventType_Click, "NewEditorOptionTemplateBtn_OnClick")
  end
  if uiFrame then
    local name = uiFrame:getChild("Name")
    name:setText(GetS(dataval.Name_StringID))
    local option = dataval.GetOption(dataval.CurVal, dataval.Options)
    if not option and dataval.DefaultVal then
      option = dataval.GetOption(dataval.DefaultVal, dataval.Options)
    end
    if not option then
      print("kekeke option", dataval, option, dataval.CurVal, dataval.Options)
    end
    if option then
      local btn = uiFrame:getChild("Btn")
      local btnName = btn:getChild("Name")
      local desc = uiFrame:getChild("Desc")
      local btnNormalBkg = btn:getChild("Normal")
      local btnPushBkg = btn:getChild("PushedBG")
      local is_gray = false
      if dataval.GetIsDisEnableBtn and dataval.GetIsDisEnableBtn(CurrentEditDef) then
        is_gray = true
        btn:setGrayed(true)
        btn:setTouchable(false)
      else
        btn:setGrayed(false)
        btn:setTouchable(true)
      end
      if dataval.Type == "OptionReadOnly" then
        is_gray = true
      end
      btnNormalBkg:setGrayed(is_gray)
      btnPushBkg:setGrayed(is_gray)
      btnName:setColor({
        r = 55,
        g = 54,
        b = 50
      })
      if is_gray then
        btnName:setColor({
          r = 55,
          g = 54,
          b = 50
        })
      elseif option.Color then
        btnName:setColor({
          r = 55,
          g = 54,
          b = 41
        })
      else
        btnName:setColor({
          r = 55,
          g = 54,
          b = 41
        })
      end
      btnName:setText(GetS(option.Name_StringID))
      if option.Desc_StringID then
        desc:setText(GetS(option.Desc_StringID))
        desc:setColor({
          r = 171,
          g = 84,
          b = 13
        })
      else
        desc:setText("")
        desc:setColor({
          r = 171,
          g = 84,
          b = 13
        })
      end
    end
  end
  return uiFrame
end

function SingleEditorFrameView:UpdateSingleAttribute_MultiOption(uiname, index, dataval)
  local fuluiname = uiname .. index
  local uiFrame = self.widgets.singleEditorAttrBoxPlane:getChild(fuluiname)
  if uiFrame then
  else
    uiFrame = UIPackage:createObject("ugc_singleEditorFrame", "NewEditorOptionTemplate11111")
    uiFrame:setName(fuluiname)
    self.widgets.singleEditorAttrBoxPlane:addChild(uiFrame)
    local Btn = uiFrame:getChild("Btn")
    self:addEventListener(Btn, UIEventType_Click, "NewEditorOptionTemplateBtn_OnClick")
  end
  if uiFrame then
    local name = uiFrame:getChild("Name")
    name:setText(GetS(dataval.Name_StringID))
    local btn = uiFrame:getChild("Btn")
    local btnName = btn:getChild("Name")
    btnName:setText(GetS(3529))
  end
  return uiFrame
end

function SingleEditorFrameView:UpdateSingleAttribute_RadioOption(uiname, index, dataval)
  local fuluiname = uiname .. index
  local uiFrame = self.widgets.singleEditorAttrBoxPlane:getChild(fuluiname)
  if uiFrame then
  else
    uiFrame = UIPackage:createObject("ugc_singleEditorFrame", "NewEditorRadioTemplate")
    uiFrame:setName(fuluiname)
    self.widgets.singleEditorAttrBoxPlane:addChild(uiFrame)
    for i = 1, 3 do
      local btn = uiFrame:getChild("Btn" .. i)
      btn:setCustomData(i)
      self:addEventListener(btn, UIEventType_Click, "ModsLibRadioBtnTemplate_OnClick")
    end
  end
  if uiFrame then
    local name = uiFrame:getChild("Name")
    name:setText(GetS(dataval.Name_StringID))
    local list, btn, btntick, btnname = dataval.Options
    for i = 1, dataval.MaxBtnNum do
      btn = uiFrame:getChild("Btn" .. i)
      if not btn then
        break
      end
      if i > #list then
        btn:setVisible(false)
      else
        btn:setVisible(true)
        btnname = btn:getChild("Name")
        btnname:setText(GetS(list[i].Name_StringID))
        btntick = btn:getChild("Tick")
        if dataval.CurVal == list[i].Val then
          btntick:setVisible(true)
        else
          btntick:setVisible(false)
        end
      end
    end
  end
  return uiFrame
end

function SingleEditorFrameView:UpdateSingleEditorAttr()
  Log("kekeke SingleEditorFrameView:UpdateSingleEditorAttr")
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr
  local t_Index = {
    sliderIndex = 0,
    lineIndex = 0,
    switchIndex = 0,
    selectionIndex = 0,
    optionIndex = 0,
    multioptionIndex = 0,
    physxsliderIndex = 0,
    physxoptionIndex = 0,
    physxswitchIndex = 0,
    packsliderIndex = 0,
    packswitchIndex = 0,
    radiooptionIndex = 0
  }
  local height = 0
  local pointY = 0
  for i = 1, #t do
    if not t[i].CanShow or t[i].CanShow(CurrentEditDef) then
      local uiFrame
      if t[i].Type == "PhysxSlider" then
        uiFrame = self:UpdateSingleAttribute_PhysxSlider("PhysxSingleEditorSlider", t_Index.physxsliderIndex + 1, t[i])
        if uiFrame then
          t_Index.physxsliderIndex = t_Index.physxsliderIndex + 1
          height = height + 80
        end
      elseif t[i].Type == "PhysxSwitch" then
        uiFrame = self:UpdateSingleAttribute_PhysxSwitch("PhysxSingleEditorSwitch", t_Index.physxswitchIndex + 1, t[i])
        if uiFrame then
          t_Index.physxswitchIndex = t_Index.physxswitchIndex + 1
          height = height + 80
        end
      elseif t[i].Type == "PhysxOption" then
        uiFrame = self:UpdateSingleAttribute_PhysxOption("PhysxSingleEditorOption", t_Index.physxoptionIndex + 1, t[i])
        if uiFrame then
          t_Index.physxoptionIndex = t_Index.physxoptionIndex + 1
          height = height + 85
        end
      elseif t[i].Type == "PackSlider" then
        uiFrame = self:UpdateSingleAttribute_PackSlider("PackSingleEditorSlider", t_Index.packsliderIndex + 1, t[i])
        if uiFrame then
          t_Index.packsliderIndex = t_Index.packsliderIndex + 1
          height = height + 80
        end
      elseif t[i].Type == "PackSwitch" then
        uiFrame = self:UpdateSingleAttribute_PackSwitch("PackSingleEditorSwitch", t_Index.packswitchIndex + 1, t[i])
        if uiFrame then
          t_Index.packswitchIndex = t_Index.packswitchIndex + 1
          height = height + 80
        end
      elseif t[i].Type == "Slider" then
        uiFrame = self:UpdateSingleAttribute_Slider("SingleEditorSlider", t_Index.sliderIndex + 1, t[i])
        if uiFrame then
          t_Index.sliderIndex = t_Index.sliderIndex + 1
          height = height + 80
        end
      elseif t[i].Type == "Line" then
        uiFrame = self:UpdateSingleAttribute_Line("SingleEditorLine", t_Index.lineIndex + 1, t[i])
        if uiFrame then
          t_Index.lineIndex = t_Index.lineIndex + 1
          height = height + 57
        end
      elseif t[i].Type == "Switch" then
        uiFrame = self:UpdateSingleAttribute_Switch("SingleEditorSwitch", t_Index.switchIndex + 1, t[i])
        if uiFrame then
          t_Index.switchIndex = t_Index.switchIndex + 1
          height = height + 80
        end
      elseif t[i].Type == "Selection" then
        uiFrame = self:UpdateSingleAttribute_Selection("SingleEditorSelection", t_Index.selectionIndex + 1, t[i])
        if uiFrame then
          t_Index.selectionIndex = t_Index.selectionIndex + 1
          height = height + 130
        end
      elseif t[i].Type == "Option" or t[i].Type == "OptionReadOnly" then
        uiFrame = self:UpdateSingleAttribute_Option("SingleEditorOption", t_Index.optionIndex + 1, t[i])
        if uiFrame then
          t_Index.optionIndex = t_Index.optionIndex + 1
          height = height + 85
        end
      elseif t[i].Type == "MultiOption" then
        uiFrame = self:UpdateSingleAttribute_MultiOption("SingleEditorMultiOption", t_Index.multioptionIndex + 1, t[i])
        if uiFrame then
          t_Index.multioptionIndex = t_Index.multioptionIndex + 1
          height = height + 85
        end
      elseif t[i].Type == "RadioOption" then
        uiFrame = self:UpdateSingleAttribute_RadioOption("SingleEditorRadioOption", t_Index.radiooptionIndex + 1, t[i])
        if uiFrame then
          t_Index.radiooptionIndex = t_Index.radiooptionIndex + 1
          height = height + 85
        end
      end
      if uiFrame then
        uiFrame:setCustomData(i)
        uiFrame:addRelation(self.widgets.singleEditorAttrBoxPlane, Top_Top_RelationType)
        local w = uiFrame:getWidth()
        local wp = self.widgets.singleEditorAttrBoxPlane:getWidth()
        local x = (wp - w) / 2
        uiFrame:setPosition(x, pointY)
        pointY = height
      end
    end
  end
  if height < 548 then
    height = 548
  end
  self.widgets.singleEditorAttrBoxPlane:setHeight(height)
  self:SetAttributeFrameState(t_Index)
end

function SingleEditorFrameView:SetAttributeFrameState(t_Index)
  for k, v in pairs(t_Index) do
    local uiFrameName = ""
    if k == "sliderIndex" then
      uiFrameName = "SingleEditorSlider"
    elseif k == "lineIndex" then
      uiFrameName = "SingleEditorLine"
    elseif k == "switchIndex" then
      uiFrameName = "SingleEditorSwitch"
    elseif k == "selectionIndex" then
      uiFrameName = "SingleEditorSelection"
    elseif k == "optionIndex" then
      uiFrameName = "SingleEditorOption"
    elseif k == "multioptionIndex" then
      uiFrameName = "SingleEditorMultiOption"
    elseif k == "physxsliderIndex" then
      uiFrameName = "PhysxSingleEditorSlider"
    elseif k == "physxoptionIndex" then
      uiFrameName = "PhysxSingleEditorOption"
    elseif k == "physxswitchIndex" then
      uiFrameName = "PhysxSingleEditorSwitch"
    elseif k == "packsliderIndex" then
      uiFrameName = "PackSingleEditorSlider"
    elseif k == "packswitchIndex" then
      uiFrameName = "PackSingleEditorSwitch"
    elseif k == "radiooptionIndex" then
      uiFrameName = "SingleEditorRadioOption"
    end
    for i = 1, 999 do
      local uiFrame = self.widgets.singleEditorAttrBoxPlane:getChild(uiFrameName .. i)
      if not uiFrame then
        break
      end
      if i <= v then
        uiFrame:setVisible(true)
      else
        uiFrame:setVisible(false)
      end
    end
  end
end

function SingleEditorFrameView:NpcTask_UpdateTaskList()
  print("SingleEditorFrameView:NpcTask_UpdateTaskList:")
  self.widgets.singleEditorFeatureItemAdd:setVisible(false)
  self.widgets.singleEditorFeatureOption1:setVisible(false)
  self.widgets.singleEditorFeatureLine1:setVisible(false)
  self:BTBindedStateSwitch(2)
  local NpcTask = GetInst("NpcTalkManager"):GetNpcTask()
  local num = #NpcTask
  local height = self.widgets.singleEditorFeatureLine:getHeight() + 50
  local TaskIDs = modeditor.config.plot[1].Attr[13].CurVal
  self.widgets.singleEditorFeatureLineTitle:setVisible(true)
  self.widgets.singleEditorFeatureLineTitle:setWidth(400)
  self.widgets.singleEditorFeatureLineTitle:setText(GetS(11071))
  if self.widgets.singleEditorFrameRightTopTitle:isVisible() then
    self.widgets.singleEditorFrameRightTopTitle:setVisible(false)
  end
  for i = 1, num do
    local uiName = "Item" .. i
    local ui_frame = self.widgets.singleEditorFeaturePlane:getChild(uiName)
    if not ui_frame then
      ui_frame = UIPackage:createObject("ugc_singleEditorFrame", "NewEditorFeaturesItemTemplate11111")
      ui_frame:setName(uiName)
      self.widgets.singleEditorFeaturePlane:addChild(ui_frame)
      ui_frame:addRelation(self.widgets.singleEditorFeaturePlane, Top_Top_RelationType)
      local EditBtn = ui_frame:getChild("EditBtn")
      self:addEventListener(EditBtn, UIEventType_Click, "SingleEditorFrameItemEditBtn_OnClick")
    else
    end
    print("i = " .. i .. ", Name = " .. NpcTask[i].Name)
    local hasFinded = false
    for j = 1, #TaskIDs do
      if NpcTask[i].ID == TaskIDs[j] and NpcTask[i].CopyID and NpcTask[i].CopyID > 0 then
        hasFinded = true
        break
      end
    end
    if hasFinded then
      local ui_frame_icon = ui_frame:getChild("Icon")
      local ui_frame_desc = ui_frame:getChild("Desc")
      if NpcTask[i].TaskContents and NpcTask[i].TaskContents[1] then
        local Type = NpcTask[i].TaskContents[1].Type
        if Type == 0 then
          ui_frame_icon:setIcon("ui://c_miniwork/modlib0/npchat_icon_chat")
        elseif Type == 1 then
          ui_frame_icon:setIcon("ui://c_miniwork/modlib0/npchat_icon_attack")
        else
          ui_frame_icon:setIcon("ui://c_miniwork/modlib0/npchat_icon_collect")
        end
      end
      self:NpcTask_SetSingleDesc(ui_frame_desc, NpcTask[i])
      ui_frame:setCustomData(i)
      ui_frame:setPosition(33, height)
      ui_frame:setVisible(true)
      height = height + ui_frame:getHeight() + 5
      ui_frame:setVisible(true)
    else
      ui_frame:setVisible(false)
    end
  end
  for i = num + 1, 99 do
    local uiName = "Item" .. i
    local ui_frame = self.widgets.singleEditorFeaturePlane:getChild(uiName)
    if not ui_frame then
      break
    else
      ui_frame:setVisible(false)
    end
  end
  if height < 548 then
    height = 548
  end
  self.widgets.singleEditorFeaturePlane:setHeight(height)
end

function SingleEditorFrameView:NpcTask_SetSingleDesc(objDesc, tTask)
  print("SingleEditorFrameView:NpcTask_SetSingleDesc:")
  local descStr = tTask.Name .. ": "
  print("actorName:")
  local actorName = ""
  if tTask.InteractID and tTask.InteractID > 0 then
    print("tTask.InteractID = " .. tTask.InteractID)
    local def = ModEditorMgr:getMonsterDefById(tTask.InteractID) or MonsterCsv:get(tTask.InteractID)
    if def then
      actorName = def.Name
    end
  end
  print("content:")
  local content = ""
  local contentType = 0
  if tTask.TaskContents then
    for i = 1, #tTask.TaskContents do
      print("i = " .. i)
      local num = tTask.TaskContents[i].Num
      local id = tTask.TaskContents[i].ID
      local def
      contentType = tTask.TaskContents[i].Type
      if id and 0 < id then
        print("id = " .. id)
        if tTask.TaskContents[i].Type == 1 then
          def = ModEditorMgr:getMonsterDefById(id) or MonsterCsv:get(id)
        elseif tTask.TaskContents[i].Type == 2 then
          def = ModEditorMgr:getItemDefById(id) or ItemDefCsv:get(id)
        end
        if def then
          content = content .. def.Name .. "x" .. num .. "\239\188\140"
          print("content = " .. content)
        end
      end
    end
    if 0 < string.len(content) then
      content = string.sub(content, 1, -4)
      print("content = " .. content)
    end
  end
  print("End: contentType = " .. contentType)
  if tTask.IsDeliver then
    if contentType == 0 then
      descStr = descStr .. GetS(11209, actorName)
    elseif contentType == 1 then
      descStr = descStr .. GetS(11215) .. content .. GetS(11213, actorName)
    elseif contentType == 2 then
      descStr = descStr .. GetS(11216) .. content .. GetS(11214, actorName)
    end
  elseif contentType == 1 then
    descStr = descStr .. GetS(11215) .. content .. GetS(11100)
  elseif contentType == 2 then
    descStr = descStr .. GetS(11216) .. content .. GetS(11100)
  end
  descStr = DefMgr:filterString(descStr)
  objDesc:setText(GenerateUBBStr(descStr))
end

function SingleEditorFrameView:UpdateNpcStoreList()
  local num = #NpcStore.shopItemMap
  local height = (num + 1) * 125 + 75
  local addBtn = self.widgets.singleEditorNPCStoreItemSetItemAdd
  local ui_frame
  for i = 1, num do
    local uiName = "Item" .. i
    local ui_frame = self.widgets.singleEditorNPCStoreItemSetPlane:getChild(uiName)
    if not ui_frame then
      ui_frame = UIPackage:createObject("ugc_singleEditorFrame", "SingleEditorNPCStoreItemSetItem1")
      ui_frame:setName(uiName)
      self.widgets.singleEditorNPCStoreItemSetPlane:addChild(ui_frame)
      ui_frame:addRelation(self.widgets.singleEditorNPCStoreItemSetPlane, Top_Top_RelationType)
      local EditBtn = ui_frame:getChild("EditBtn")
      self:addEventListener(EditBtn, UIEventType_Click, "SingleEditorFrameItemEditBtn_OnClick")
      local swapBtn = ui_frame:getChild("SwapMoveBtn")
      self:addEventListener(swapBtn, UIEventType_Click, "SingleEditorFrameItemEditSwapMoveBtn_OnClick")
      local switchBtn = ui_frame:getChild("MoveSwitchBtn")
      self:addEventListener(switchBtn, UIEventType_Click, "SingleEditorFrameItemEditMoveSwitchBtn_OnClick")
    else
    end
    local icon = ui_frame:getChild("Icon")
    local desc = ui_frame:getChild("Desc")
    local starIcon = ui_frame:getChild("StarIcon")
    local starDesc = ui_frame:getChild("StarDesc")
    local itemIcon1 = ui_frame:getChild("ItemIcon1")
    local itemDesc1 = ui_frame:getChild("ItemDesc1")
    local itemIcon2 = ui_frame:getChild("ItemIcon2")
    local itemDesc2 = ui_frame:getChild("ItemDesc2")
    local buyDesc = ui_frame:getChild("BuyDesc")
    local bkg = ui_frame:getChild("TransparentBkg")
    local swapBtn = ui_frame:getChild("SwapMoveBtn")
    local editBtn = ui_frame:getChild("EditBtn")
    local switchBtn = ui_frame:getChild("MoveSwitchBtn")
    local t = NpcStore.shopItemMap[i]
    local iItemID1 = math.modf(t.iCostItemInfo1 / 1000)
    local iItemID2 = math.modf(t.iCostItemInfo2 / 1000)
    local itemDef = ItemDefCsv:getAutoUseForeignID(t.iItemID) or ModEditorMgr:getItemDefById(t.iItemID) or ModEditorMgr:getBlockItemDefById(t.iItemID) or ItemDefCsv:get(101)
    local itemDef1 = ItemDefCsv:getAutoUseForeignID(iItemID1) or ModEditorMgr:getItemDefById(iItemID1) or ModEditorMgr:getBlockItemDefById(iItemID1) or ItemDefCsv:get(101)
    local itemDef2 = ItemDefCsv:getAutoUseForeignID(iItemID2) or ModEditorMgr:getItemDefById(iItemID2) or ModEditorMgr:getBlockItemDefById(iItemID2) or ItemDefCsv:get(101)
    MiniuiSetItemIcon(itemDef.ID, icon)
    if t.iRefreshDuration == 0 then
      if t.iMaxCanBuyCount > 300 then
        desc:setText(GetS(21706) .. itemDef.Name .. "*" .. t.iOnceBuyNum .. "       " .. GetS(21707) .. GetS(680))
      else
        desc:setText(GetS(21706) .. itemDef.Name .. "*" .. t.iOnceBuyNum .. "       " .. GetS(21707) .. t.iMaxCanBuyCount)
      end
    elseif t.iMaxCanBuyCount > 300 then
      desc:setText(GetS(21706) .. itemDef.Name .. "*" .. t.iOnceBuyNum .. "       " .. GetS(21707) .. GetS(680) .. "       " .. GetS(21708) .. t.iRefreshDuration .. "s")
    else
      desc:setText(GetS(21706) .. itemDef.Name .. "*" .. t.iOnceBuyNum .. "       " .. GetS(21707) .. t.iMaxCanBuyCount .. "       " .. GetS(21708) .. t.iRefreshDuration .. "s")
    end
    starDesc:setText(GetS(73) .. "*" .. t.iStarNum)
    if itemDef1 and t.iCostItemInfo1 > 0 then
      MiniuiSetItemIcon(itemDef1.ID, itemIcon1)
      itemDesc1:setText(itemDef1.Name .. "*" .. t.iCostItemInfo1 % 1000)
      itemIcon1:setVisible(true)
      itemDesc1:setVisible(true)
    else
      itemIcon1:setVisible(false)
      itemDesc1:setVisible(false)
    end
    if itemDef2 and t.iCostItemInfo2 > 0 then
      MiniuiSetItemIcon(itemDef2.ID, itemIcon2)
      itemDesc2:setText(itemDef2.Name .. "*" .. t.iCostItemInfo2 % 1000)
      itemIcon2:setVisible(true)
      itemDesc2:setVisible(true)
    else
      itemIcon2:setVisible(false)
      itemDesc2:setVisible(false)
    end
    if itemDef2 or itemDef1 or t.iStarNum ~= 0 then
      buyDesc:setText(GetS(21709))
    else
      buyDesc:setText(GetS(21709) .. GetS(4553))
    end
    local starIconPos = starIcon:getPosition()
    if t.iStarNum == 0 and itemDef1 and itemDef2 then
      itemIcon1:setX(starIconPos.x)
      itemIcon2:setX(starIconPos.x + 156)
    elseif t.iStarNum == 0 and not itemDef1 and itemDef2 then
      itemIcon1:setX(starIconPos.x)
      itemIcon2:setX(starIconPos.x)
    elseif t.iStarNum ~= 0 and not itemDef1 and itemDef2 then
      itemIcon1:setX(starIconPos.x + 156)
      itemIcon2:setX(starIconPos.x + 156)
    elseif t.iStarNum == 0 and itemDef1 and not itemDef2 then
      itemIcon1:setX(starIconPos.x)
    else
      itemIcon1:setX(starIconPos.x + 156)
      itemIcon2:setX(starIconPos.x + 156 + 156)
    end
    if t.iStarNum == 0 then
      starIcon:setVisible(false)
      starDesc:setVisible(false)
    else
      starIcon:setVisible(true)
      starDesc:setVisible(true)
    end
    bkg:setVisible(false)
    swapBtn:setVisible(false)
    editBtn:setVisible(true)
    switchBtn:setVisible(false)
    ui_frame:setVisible(true)
    ui_frame:setPosition(33, 125 * (i - 1) + 75)
    ui_frame:setCustomData(i)
  end
  for i = num + 1, 99 do
    local uiName = "Item" .. i
    local ui_frame = self.widgets.singleEditorNPCStoreItemSetPlane:getChild(uiName)
    if not ui_frame then
      break
    else
      ui_frame:setVisible(false)
    end
  end
  addBtn:setVisible(true)
  if num == 0 then
    addBtn:setPosition(33, 75)
  elseif 30 <= num then
    addBtn:setVisible(false)
  else
    addBtn:setPosition(33, num * 125 + 75)
  end
  if height < 568 then
    height = 568
  end
  self.widgets.singleEditorNPCStoreItemSetPlane:setHeight(height)
end

function SingleEditorFrameView:UpdateSingleEditorPackageItem(index)
  GetInst("PackageEditorFeatureEditFrameMgr"):OpenUI()
  local icon = GetInst("PackageEditorFeatureEditFrameMgr"):getWidgets("packageEditorFeatureEditFrameLeftPanelIcon")
  local name = GetInst("PackageEditorFeatureEditFrameMgr"):getWidgets("packageEditorFeatureEditFrameLeftPanelFeatureTitle")
  local desc = GetInst("PackageEditorFeatureEditFrameMgr"):getWidgets("packageEditorFeatureEditFrameLeftPanelFeatureDesc")
  local bar = GetInst("PackageEditorFeatureEditFrameMgr"):getWidgets("packageEditorFeatureEditParamFrameSlider1Bar")
  local val = GetInst("PackageEditorFeatureEditFrameMgr"):getWidgets("packageEditorFeatureEditParamFrameSlider1Val")
  local frame = GetInst("PackageEditorFeatureEditFrameMgr"):getWidgets("packageEditorFeatureEditParamFrameSlider1")
  local itemId = math.modf(PackGiftDef.packItemList[index].iItemInfo / 1000)
  local num = PackGiftDef.packItemList[index].iItemInfo % 1000
  local itemDef = ModEditorMgr:getItemDefById(itemId) or ModEditorMgr:getBlockItemDefById(itemId) or ItemDefCsv:getAutoUseForeignID(itemId)
  itemDef = itemDef or ItemDefCsv:get(101)
  if itemDef then
    MiniuiSetItemIcon(itemDef.ID, icon)
    name:setText(itemDef.Name)
    desc:setText(ParseItemDescString(GenerateUBBStr(itemDef.Desc)))
    bar:setValue(num)
    val:setText(num)
    frame:setCustomData(index)
    if itemDef and itemDef.StackMax < 64 then
      frame:setGrayed(true)
      frame:setTouchable(false)
    else
      frame:setGrayed(false)
      frame:setTouchable(true)
    end
  end
end

function SingleEditorFrameView:NewEditorSliderTemplateBar_UI(slider)
  local index = tonumber(slider:getParent():getCustomData())
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  if not t then
    return
  end
  local grip = slider:getChild("grip")
  local showValue = grip:getCustomData()
  if not showValue then
    showValue = tonumber(t.CurVal)
    grip:setCustomData(showValue)
  end
  local value = showValue
  local ratio = (value - slider:getMin()) / (slider:getMax() - slider:getMin())
  if 1 < ratio then
    ratio = 1
  end
  if ratio < 0 then
    ratio = 0
  end
  if t then
    if t.ValShowType then
      if t.ValShowType == "One_Decimal" then
        value = string.format("%.1f", value)
      elseif t.ValShowType == "Percent" then
        value = string.format("%d", math.ceil(value))
      end
    end
    t.CurVal = value
    local valFont = slider:getParent():getChild("Val")
    local desc = slider:getParent():getChild("Desc")
    if t.ValShowType == "Percent" then
      valFont:setText(value .. "%")
    elseif t.ValShowType == "1W_Percent" then
      local tempVal = math.ceil(tonumber(value) / 100)
      valFont:setText(tostring(tempVal))
    else
      valFont:setText(value)
    end
    if t.GetDesc then
      desc:setText(t.GetDesc(tonumber(value)))
    end
    UpdateEditorIntroduct()
    if self.widgets.singleEditorFrameBaseSetCommonModelScaleBar == slider then
      self:UpdateEditorModelScale()
    end
  end
end

function SingleEditorFrameView:NewEditorSliderTemplateBar_InputUI(slider)
  local index = tonumber(slider:getParent():getCustomData())
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  if t then
    local grip = slider:getChild("grip")
    local value = slider:getValue()
    grip:setCustomData(value)
    t.CurVal = value
    local desc = slider:getParent():getChild("Desc")
    if t.GetDesc then
      desc:setText(t.GetDesc(tonumber(value)))
    end
  end
end

function SingleEditorFrameView:SingleSelBtnTemplateDel_UI(DelBtn)
  local data = DelBtn:getParent():getCustomData()
  local index
  local btnIdx = 0
  if type(data) == "table" then
    index = data.ID
    btnIdx = data.UserData[1]
  elseif type(data) == "number" then
    index = data
  elseif type(data) == "string" then
    index = tonumber(data)
  else
    return
  end
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  local icon = DelBtn:getParent():getChild("Icon")
  local addIcon = DelBtn:getParent():getChild("AddIcon")
  local name = DelBtn:getParent():getChild("Name")
  local numUI = DelBtn:getParent():getChild("Num")
  icon:setVisible(false)
  addIcon:setVisible(true)
  DelBtn:setVisible(false)
  numUI:setVisible(false)
  name:setText("")
  if 0 < btnIdx then
    t.CurVal[btnIdx] = {id = 0, num = 0}
  else
    t.CurVal = {id = 0, num = 0}
  end
  if self.widgets.singleEditorFrameBaseSetCraftToolDel == DelBtn then
    t.CurVal = {
      id = DefMgr:getCraftEmptyHandID(),
      num = 0
    }
    self:UpdateCraftToolButton(t.CurVal.id)
  elseif self.widgets.singleEditorFrameBaseSetFurnaceResultDel == DelBtn then
    self.widgets.singleEditorFrameBaseSetFurnaceResultDesc:setText("")
  end
end

function SingleEditorFrameView:SingleSelBtnTemplateNumLeftBtn_UI(LeftBtn)
  local data = LeftBtn:getParent():getParent():getCustomData()
  local index
  local btnIdx = 0
  if type(data) == "table" then
    index = data.ID
    btnIdx = data.UserData[1]
  elseif type(data) == "number" then
    index = data
  elseif type(data) == "string" then
    index = tonumber(data)
  else
    return
  end
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  if 0 < btnIdx then
    if t.CurVal[btnIdx].num <= t.Min then
      return
    end
    local valUI = LeftBtn:getParent():getChild("Val")
    local val = t.CurVal[btnIdx].num - t.Step
    valUI:setText(val)
    t.CurVal[btnIdx].num = val
  else
    if t.CurVal.num <= t.Min then
      return
    end
    local valUI = LeftBtn:getParent():getChild("Val")
    local val = t.CurVal.num - t.Step
    valUI:setText(val)
    t.CurVal.num = val
  end
end

function SingleEditorFrameView:SingleSelBtnTemplateNumRightBtn_UI(RightBtn)
  local data = RightBtn:getParent():getParent():getCustomData()
  local index
  local btnIdx = 0
  if type(data) == "table" then
    index = data.ID
    btnIdx = data.UserData[1]
  elseif type(data) == "number" then
    index = data
  elseif type(data) == "string" then
    index = tonumber(data)
  else
    return
  end
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  if 0 < btnIdx then
    if t.CurVal[btnIdx].num >= t.Max then
      return
    end
    local valUI = RightBtn:getParent():getChild("Val")
    local val = t.CurVal[btnIdx].num + t.Step
    valUI:setText(val)
    t.CurVal[btnIdx].num = val
  else
    if t.CurVal.num >= t.Max then
      return
    end
    local valUI = RightBtn:getParent():getChild("Val")
    local val = t.CurVal.num + t.Step
    valUI:setText(val)
    t.CurVal.num = val
  end
end

function SingleEditorFrameView:SingleSelBtnTemplateNumValEditorValChange(valEdit)
  local data = valEdit:getParent():getParent():getCustomData()
  local index
  local btnIdx = 0
  if type(data) == "table" then
    index = data.ID
    btnIdx = data.UserData[1]
  elseif type(data) == "number" then
    index = data
  elseif type(data) == "string" then
    index = tonumber(data)
  else
    return
  end
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  local val = tonumber(valEdit:getText())
  val = val or t.Min
  local nStep = math.floor(val / t.Step)
  val = nStep * t.Step
  if val < t.Min then
    val = t.Min
  elseif val > t.Max then
    val = t.Max
  end
  local valUI = valEdit:getParent():getChild("Val")
  valUI:setText(val)
  if 0 < btnIdx then
    t.CurVal[btnIdx].num = val
  else
    t.CurVal.num = val
  end
end

function SingleEditorFrameView:SingleEditorFrameSortBtn_UI()
  local num = #NpcStore.shopItemMap
  for i = 1, num do
    local uiName = "Item" .. i
    local ui_frame = self.widgets.singleEditorNPCStoreItemSetPlane:getChild(uiName)
    if not ui_frame then
      break
    end
    local editBtn = ui_frame:getChild("EditBtn")
    local switchBtn = ui_frame:getChild("MoveSwitchBtn")
    local bkg = ui_frame:getChild("TransparentBkg")
    local swapBtn = ui_frame:getChild("SwapMoveBtn")
    if editBtn:isVisible() then
      editBtn:setVisible(false)
      switchBtn:setVisible(true)
    else
      editBtn:setVisible(true)
      switchBtn:setVisible(false)
    end
    bkg:setVisible(false)
    swapBtn:setVisible(false)
  end
end

function SingleEditorFrameView:NewEditorModelViewView_UI(arg1, arg3, initAngle)
  local angle = (arg1 - arg3) * 1
  if 360 < angle then
    angle = angle - 360
  end
  if angle < -360 then
    angle = angle + 360
  end
  angle = angle + initAngle
  local modelView = self.widgets.singleEditorFrameBaseSetNewEditorModelView
  local modelViewOri = modelView:getOrInitModelView()
  modelViewOri:setRotateAngle(angle)
end

function SingleEditorFrameView:UpdateSingleEditorInteraction(is_developer)
  local height = 0
  local ui_frame = self.widgets.singleEditorInteractionLine
  ui_frame:setVisible(true)
  ui_frame:setY(height)
  height = height + ui_frame:getHeight() + 0
  if CurEditorClass == "actor" then
    self.widgets.singleEditorInteractionLineTitle:setText(GetS(11011))
    self.widgets.singleEditorFeatureItemAddDesc:setText(GetS(6324))
    if self.widgets.singleEditorFrameRightTopTitle:isVisible() then
      self.widgets.singleEditorFrameRightTopTitle:setVisible(false)
    end
  end
  ui_frame = self.widgets.singleEditorInteractionDialogue
  local ui_input = self.widgets.singleEditorInteractionDialogueEdit
  local dialogue = ConvertDialogueStr(interactData.Dialogue)
  ui_input:setText(dialogue)
  ui_frame:setY(height)
  ui_frame:setVisible(true)
  height = height + ui_frame:getHeight() + 40
  ui_frame:setVisible(true)
  local open_frame = self.widgets.singleEditorInteractionItem0
  if is_developer then
    open_frame:setVisible(true)
    open_frame:setY(height)
    local can_opendev = CurrentEditDef.DevShopDisPlay
    self:OpenStore_SwitchBtn_SetState("singleEditorInteractionItem0SwitchBtn", can_opendev)
    height = height + open_frame:getHeight() + 10
  else
    open_frame:setVisible(false)
  end
  local num = 50
  local interactNum = interactData.GetAllNum()
  local interact = interactData.GetTaskAndPlot()
  for i = 1, num do
    local uiName = "Item" .. i
    local ui_frame = self.widgets.singleEditorInteractionPlane:getChild(uiName)
    if not ui_frame then
      ui_frame = UIPackage:createObject("ugc_singleEditorFrame", "NewEditorFeaturesItemTemplate11111")
      ui_frame:setName(uiName)
      self.widgets.singleEditorInteractionPlane:addChild(ui_frame)
      ui_frame:addRelation(self.widgets.singleEditorInteractionPlane, Top_Top_RelationType)
      local EditBtn = ui_frame:getChild("EditBtn")
      self:addEventListener(EditBtn, UIEventType_Click, "SingleEditorFrameItemEditBtn_OnClick")
    else
    end
    if i <= interactNum then
      local ui_frame_icon = ui_frame:getChild("Icon")
      local ui_frame_desc = ui_frame:getChild("Desc")
      local interacttype = interact[i].InteractType
      if interacttype == 1 then
        ui_frame_icon:setIcon("ui://c_ingame/operate0/npchat_icon_juqing")
        local interactName = ConvertDialogueStr(interact[i].Name)
        interactName = DefMgr:filterString(interactName)
        ui_frame_desc:setText(GenerateUBBStr(GetS(11006) .. "\239\188\154" .. interactName))
      elseif interacttype == 2 then
        ui_frame_icon:setIcon("ui://c_ingame/operate0/npchat_icon_jrw")
        local interactName = ConvertDialogueStr(interact[i].Name)
        interactName = DefMgr:filterString(interactName)
        ui_frame_desc:setText(GenerateUBBStr(GetS(11009) .. "\239\188\154" .. interactName))
      end
      ui_frame:setCustomData(i)
      ui_frame:setPosition(33, height)
      ui_frame:setVisible(true)
      height = height + 125
      ui_frame:setVisible(true)
    else
      ui_frame:setVisible(false)
    end
  end
  if height < 525 then
    height = 525
  end
  self.widgets.singleEditorInteractionPlane:setHeight(height)
end

function SingleEditorFrameView:OpenStore_SwitchBtn_SetState(switchName, doOpen)
  CurrentEditDef.DevShopDisPlay = doOpen
  local switchBtn = self.widgets[switchName]
  if not switchBtn then
    return
  end
  local switchBtnC = switchBtn:getController("c1")
  if not switchBtnC then
    return
  end
  local state = doOpen and 1 or 0
  if (state == 0 or state == 1) and switchBtnC then
    switchBtnC:setSelectedIndex(state)
    local switchBtnName = switchBtn:getChild("Name")
    if switchBtnName then
      switchBtnName:setText(state == 1 and GetS(21742) or GetS(21743))
    end
  end
end

function SingleEditorFrameView:InitNpcStoreDate(is_developer)
  local interactNum = interactData.GetAllNum()
  local disc_ext = is_developer and 125 or 0
  local num = 0
  if CurrentEditDef.ID < 1000 then
    local sum = ModEditorMgr:getCustomNpcShopCount()
    for i = 0, sum - 1 do
      local def = ModEditorMgr:getNpcShopDef(i)
      if def and DefMgr:getNpcShopNpcInnerId(def.sInnerKey, def.iShopID / 100, def.iShopID / 100) == CurrentEditDef.ID then
        num = num + 1
        local uiName = "Item" .. num + interactNum
        local ui_frame = self.widgets.singleEditorInteractionPlane:getChild(uiName)
        if not ui_frame then
          ui_frame = UIPackage:createObject("ugc_singleEditorFrame", "NewEditorFeaturesItemTemplate11111")
          ui_frame:setName(uiName)
          self.widgets.singleEditorInteractionPlane:addChild(ui_frame)
          ui_frame:addRelation(self.widgets.singleEditorInteractionPlane, Top_Top_RelationType)
          local EditBtn = ui_frame:getChild("EditBtn")
          self:addEventListener(EditBtn, UIEventType_Click, "SingleEditorFrameItemEditBtn_OnClick")
        else
        end
        local ui_frame_icon = ui_frame:getChild("Icon")
        local ui_frame_desc = ui_frame:getChild("Desc")
        print("NpcShopDef.iShopID:", def.iShopID)
        local data = {
          ID = num + interactNum + 100,
          UserData = {
            def.iShopID
          }
        }
        ui_frame:setCustomData(data)
        ui_frame:setVisible(true)
        ui_frame_icon:setIcon("ui://c_ingame/operate0/npcshop_icon")
        ui_frame_desc:setText(GenerateUBBStr(GetS(21698, def.sShopName)))
        ui_frame:setPosition(33, (interactNum + num) * 125 + disc_ext)
      end
    end
  else
    local keys = ModEditorMgr:getNpcShopKeys(CurrentEditDef.ID)
    local keylist = split(keys, "|")
    if 0 < string.len(keys) then
      for k, v in ipairs(keylist) do
        num = num + 1
      end
    else
      num = 0
    end
    for i = 1, num do
      if next(keylist) ~= nil then
        local NpcShopDef = ModEditorMgr:getNpcShopDefById(keylist[i])
        local uiName = "Item" .. i + interactNum
        local ui_frame = self.widgets.singleEditorInteractionPlane:getChild(uiName)
        if not ui_frame then
          ui_frame = UIPackage:createObject("ugc_singleEditorFrame", "NewEditorFeaturesItemTemplate11111")
          ui_frame:setName(uiName)
          self.widgets.singleEditorInteractionPlane:addChild(ui_frame)
          ui_frame:addRelation(self.widgets.singleEditorInteractionPlane, Top_Top_RelationType)
          local EditBtn = ui_frame:getChild("EditBtn")
          self:addEventListener(EditBtn, UIEventType_Click, "SingleEditorFrameItemEditBtn_OnClick")
        else
        end
        local ui_frame_icon = ui_frame:getChild("Icon")
        local ui_frame_desc = ui_frame:getChild("Desc")
        local data = {
          ID = i + interactNum + 100,
          UserData = {
            keylist[i]
          }
        }
        ui_frame:setCustomData(data)
        ui_frame:setVisible(true)
        ui_frame_icon:setIcon("ui://c_ingame/operate0/npcshop_icon")
        ui_frame_desc:setText(GenerateUBBStr(GetS(21698, NpcShopDef.sShopName)))
        ui_frame:setPosition(33, (interactNum + i) * 125 + disc_ext)
      end
    end
  end
  local height = (interactNum + num + 2) * 125 + disc_ext
  local addBtn = self.widgets.singleEditorInteractionNPCStoreAddItemBtn
  addBtn:setVisible(true)
  if interactNum + num == 0 then
    addBtn:setY(121 + disc_ext)
  elseif 10 <= interactNum + num then
    addBtn:setVisible(false)
  else
    addBtn:setY((interactNum + num + 1) * 125 + disc_ext)
  end
  if height < 548 + disc_ext then
    height = 548 + disc_ext
  end
  self.widgets.singleEditorInteractionPlane:setHeight(height)
end

function SingleEditorFrameView:SingleEditorFeatureHelpBtn_UI()
  local titleStr = GetS(8612)
  local contentStr = GetS(8626)
  if CurTabIndex == 2 then
    titleStr = GetS(11502)
    contentStr = GetS(11503)
  end
  if titleStr and contentStr then
    local param = {}
    param.titleStr = GenerateUBBStr(titleStr)
    param.contentStr = GenerateUBBStr(contentStr)
    GetInst("MiniUIManager"):OpenUI("ExplainFrame", "miniui/miniworld/ugc_explain", "ExplainFrameAutoGen", param)
  end
end

function SingleEditorFrameView:NPCStoreAddItemBtn_OnClick_UI()
  local param = {}
  param.btnTitle = GetS(3958) .. GetS(3956, GetS(3745))
  
  function param.callback()
    NpcStoreTable.itemList = {}
    NpcStore.iShopID = 0
    local theView = GetInst("SingleEditorFrameManager"):GetCtrl().view
    local modelView = theView.widgets.singleEditorFrameBaseSetNewEditorModelView
    local modelViewOri = modelView:getOrInitModelView()
    local body = modelViewOri:getActorBody()
    body = tolua.cast(body, "ActorBody")
    if body then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        modelViewOri:detachActorBody(body)
      else
        body:detachUIModelView(modelViewOri)
      end
    end
    SetSingleEditorFrame("store", GetCurrentEditDef())
    ResetNpcStoreTable()
    GetInst("SingleEditorFrameManager"):GetCtrl():ChangeSingleEditor2Tab_Ctrl(1)
    theView.widgets.singleEditorFrameBaseSetStoreDescEditDescTip:setText(GetS(3959))
    theView.widgets.singleEditorFrameBaseSetStoreDescEditDescTip:setColor({
      r = 185,
      g = 185,
      b = 185
    })
    theView.widgets.singleEditorInteraction:setVisible(false)
  end
  
  GetInst("MiniUIManager"):OpenUI("CreateNewNPCStoreFrame", "miniui/miniworld/ugc_createNewNPCStore", "CreateNewNPCStoreFrameAutoGen", param)
end

function SingleEditorFrameView:GetEditorModelView()
  return self.editorModelView
end

function SingleEditorFrameView:resetView()
  self.m_switchoverbtn:setVisible(false)
  local BkgOff = self.m_switchoverbtn:getChild("BkgOff")
  local Point = self.m_switchoverbtn:getChild("Point")
  local Bkg = self.m_switchoverbtn:getChild("Bkg")
  local Desc = self.m_switchoverbtn:getChild("Desc")
  Point:setPosition(0, -3)
  BkgOff:setVisible(true)
  Bkg:setVisible(false)
  self.m_Resetbtn:setVisible(true)
  self.savefornewbtn:setVisible(true)
  Desc:setText(GetS(16608))
  self:UpdateLeftTabFrameName()
end

function SingleEditorFrameView:SwitchModleFrame()
  if self.m_switchoverbtn:isVisible() == false then
    return true
  end
  local BkgOff = self.m_switchoverbtn:getChild("BkgOff")
  local Point = self.m_switchoverbtn:getChild("Point")
  local Bkg = self.m_switchoverbtn:getChild("Bkg")
  local Desc = self.m_switchoverbtn:getChild("Desc")
  local newmodle = false
  if Bkg:isVisible() == false then
    Point:setPosition(50, -3)
    BkgOff:setVisible(false)
    Bkg:setVisible(true)
    newmodle = true
    self.m_Resetbtn:setVisible(false)
    self.savefornewbtn:setVisible(false)
    Desc:setText(GetS(16609))
  else
    Point:setPosition(0, -3)
    BkgOff:setVisible(true)
    Bkg:setVisible(false)
    self.m_Resetbtn:setVisible(true)
    self.savefornewbtn:setVisible(true)
    newmodle = false
    Desc:setText(GetS(16608))
  end
  return newmodle
end

function SingleEditorFrameView:UpdateLeftTabFrameName()
  local t = modeditor.config[CurEditorClass]
  for i = 1, #t do
    local name = GetS(t[i].Name_StringID)
    if t[i].Only_InGame then
      if self.define.m_oldmolde == false and t[i].Name_StringID_local ~= nil then
        name = GetS(t[i].Name_StringID_local)
      end
      if t[i].Name_StringID == 13001 and UGCModeMgr and UGCModeMgr:IsUGCMode() then
        name = GetS(300251)
        self.define.newToolBtnId = i
      end
    end
    local tab = self.root:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab" .. i)
    local tabName = tab:getChild("Name")
    tabName:setText(name)
  end
  if CurEditorClass == "item" and CurrentEditDef.Type == ITEM_TYPE_PACK and 3 <= #t then
    local tab = self.root:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab3")
    local tabName = tab:getChild("Name")
    tabName:setText(GetS(21755))
  end
end

function SingleEditorFrameView:UpdateDevelopFrame()
  self:UpdateLeftTabFrameName()
  DeveloperSwitchTab(100, 1)
  if not GetInst("SingleEditorFrameManager"):IsShown() then
    return
  end
  if CurTabIndex == 6 and CurEditorClass == "actor" or CurTabIndex == 3 and (CurEditorClass == "block" or CurEditorClass == "plot") or CurTabIndex == 4 and (CurEditorClass == "item" or CurEditorClass == "status") or CurTabIndex == 2 and (CurEditorClass == "craft" or CurEditorClass == "furnace") then
    if ModsLib_isMapMod() then
      if UGCModeMgr and UGCModeMgr:IsUGCMode() then
        SingleEditorFrameSaveBtn_OnClick(true, false, true)
      end
      DeveloperSwitchTab(self.define.m_oldmolde == false and 100 or 2, 2, self.modpaketid)
    end
  elseif (CurTabIndex == 7 and CurEditorClass == "actor" or CurTabIndex == 4 and (CurEditorClass == "block" or CurEditorClass == "plot") or CurTabIndex == 5 and (CurEditorClass == "item" or CurEditorClass == "status") or CurTabIndex == 3 and (CurEditorClass == "craft" or CurEditorClass == "furnace")) and ModsLib_isMapMod() then
    DeveloperSwitchTab(self.define.m_oldmolde == false and 100 or 2, 3, self.modpaketid)
  end
end

function SingleEditorFrameView:checkGlobalScript(tabIndex)
  if self.define.m_oldmolde == true or self.modpaketid ~= "" then
    return
  end
  local mapid = PluginDeveloperGetMapID()
  local typeRequire = {}
  if CurEditorClass == "actor" then
    typeRequire.actorid = CurrentEditDef.ID
  elseif CurEditorClass == "block" then
    typeRequire.blockid = CurrentEditDef.ID
  else
    return
  end
  local handleType = {
    name = CurEditorClass,
    require = typeRequire,
    scripttype = tabIndex
  }
  local bexist = ScriptSupportCtrl:checkScriptExist(mapid, handleType)
  if bexist then
    self.m_switchoverbtn:setVisible(true)
    local bshowmessage = false
    if self.define.m_checkGlobalTrigger and tabIndex == 2 then
      self.define.m_checkGlobalTrigger = false
      bshowmessage = true
    end
    if self.define.m_checkGlobalScript and tabIndex == 1 then
      self.define.m_checkGlobalScript = false
      bshowmessage = true
    end
    if bshowmessage then
      threadpool:work(function()
        local desctable = {}
        table.insert(desctable, {
          name = "MessageBoxFrameExDesc",
          desc = tabIndex == 2 and GetS(16611) or GetS(16613)
        })
        table.insert(desctable, {
          name = "MessageBoxFrameExDesc2",
          desc = tabIndex == 2 and GetS(16612) or GetS(16614)
        })
        local result = MessageBoxDescs(6, desctable)
        if result == "ok" then
        else
          if result == "cancel" then
            self:SwitchModleFrame()
            self.define.m_oldmolde = true
            self:UpdateDevelopFrame()
          else
          end
        end
      end)
    end
  else
    self.m_switchoverbtn:setVisible(false)
  end
end

function SingleEditorFrameView:RefreshTag(redCheck, signCheck, itemSighTable)
  local tabs = modeditor.config[CurEditorClass]
  local tab1 = self.root:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab1")
  local tab1Sigh = tab1:getChild("SighTag")
  if tabs and redCheck ~= nil then
    local redtag = self.root:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab" .. #tabs - 1 .. ".RedTag")
    GetInst("ModsLibPkgManager"):ShowPkgPluginTag(redCheck, redtag)
  end
  if signCheck ~= nil then
    GetInst("ModsLibPkgManager"):ShowPkgPluginTag(signCheck, tab1Sigh)
  end
  if CurEditorClass == "item" then
    local equitBtnSignCheck = false
    signCheck = false
    if itemSighTable then
      for index, value in ipairs(itemSighTable) do
        if 2 <= index and value then
          equitBtnSignCheck = true
          break
        elseif index == 1 and value then
          signCheck = true
        end
      end
    end
    GetInst("ModsLibPkgManager"):ShowPkgPluginTag(equitBtnSignCheck, self.equit_btnSignTag)
  end
  GetInst("ModsLibPkgManager"):ShowPkgPluginTag(signCheck, self.common_downloadIcon)
  GetInst("ModsLibPkgManager"):ShowPkgPluginTag(signCheck, self.common_signTag)
end

function SingleEditorFrameView:UpdateSighPoint(comSignCheck, btnSignCheck)
  if comSignCheck ~= nil then
    GetInst("ModsLibPkgManager"):ShowPkgPluginTag(comSignCheck, self.common_downloadIcon)
    GetInst("ModsLibPkgManager"):ShowPkgPluginTag(comSignCheck, self.common_signTag)
  end
  if btnSignCheck ~= nil then
    GetInst("ModsLibPkgManager"):ShowPkgPluginTag(btnSignCheck, self.equit_btnSignTag)
  end
  local tab1 = self.root:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab1")
  local tab1Sigh = tab1:getChild("SighTag")
  if self.common_signTag:isVisible() or self.equit_btnSignTag and self.equit_btnSignTag:isVisible() then
    tab1Sigh:setVisible(true)
  else
    tab1Sigh:setVisible(false)
  end
end

function SingleEditorFrameView:UpdateCraftToolButton(pId)
  local icon_tool = self.widgets.singleEditorFrameBaseSetCraftToolIcon
  local addIcon_tool = self.widgets.singleEditorFrameBaseSetCraftToolAddIcon
  local del = self.widgets.singleEditorFrameBaseSetCraftToolDel
  local num = self.widgets.singleEditorFrameBaseSetCraftToolNum
  local name = self.widgets.singleEditorFrameBaseSetCraftToolName
  num:setVisible(false)
  local itemDef = ItemDefCsv:get(pId)
  if pId == DefMgr:getCraftEmptyHandID() or pId == 0 or itemDef == nil then
    icon_tool:setVisible(false)
    del:setVisible(false)
    addIcon_tool:setVisible(true)
    name:setText("")
  else
    icon_tool:setVisible(true)
    del:setVisible(true)
    addIcon_tool:setVisible(false)
    MiniuiSetItemIcon(pId, icon_tool)
    name:setText(itemDef.Name)
  end
end

function SingleEditorFrameView:ConditionOptionCallbackUI()
  print("ConditionOptionCallbackUI:")
  Interact_SetModEditorType()
  local tBase = modeditor.config.plot[1]
  print("LayoutFrames:")
  local frames = {
    {
      ui = self.widgets.singleEditorFrameBaseSetNPCPlotTitle,
      bshow = true
    },
    {
      ui = self.widgets.singleEditorFrameBaseSetNPCPlotNameEdit,
      bshow = true
    },
    {
      ui = self.widgets.singleEditorFrameBaseSetNPCPlotIcon,
      bshow = true
    },
    {
      ui = self.widgets.singleEditorFrameBaseSetNPCPlotCondition,
      bshow = true
    },
    {
      ui = self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamTask,
      bshow = true
    },
    {
      ui = self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTime,
      bshow = true
    },
    {
      ui = self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTime,
      bshow = true
    },
    {
      ui = self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItem,
      bshow = true
    },
    {
      ui = self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantity,
      bshow = true
    },
    {
      ui = self.widgets.singleEditorFrameBaseSetNPCPlotTalk,
      bshow = true
    },
    {
      ui = self.widgets.singleEditorFrameBaseSetNPCPlotTarget,
      bshow = true
    },
    HandleShowState = function(self, indexList)
      for i = 5, 9 do
        self[i].bshow = false
        for j = 1, #indexList do
          if i == indexList[j] then
            self[i].bshow = true
          end
        end
      end
    end
  }
  local planeUI = self.widgets.singleEditorFrameBaseSetNPCPlotPlane
  local Attr = tBase.Attr
  local Type = Attr[3].CurVal
  if Type == 1 then
    print("ConditionTask:")
    frames:HandleShowState({5})
    for i = 6, 8 do
      local index = i - 5
      local CurVal = Attr[i].CurVal
      local Options = Attr[i].Options
      local indexTask = self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamTask:getChild(tostring(index))
      local indexTaskBtnName = indexTask:getChildByPath("Btn.title")
      if Options then
        local option = Attr[i].GetOption(CurVal, Options)
        if option then
          indexTaskBtnName:setText(option.Name_String)
        else
          indexTaskBtnName:setText(GetS(11045))
        end
      else
        indexTaskBtnName:setText(GetS(11045))
      end
    end
  elseif Type == 2 then
    print("Time:")
    frames:HandleShowState({6, 7})
  elseif Type == 3 then
    print("Item:")
    frames:HandleShowState({8, 9})
  else
    frames:HandleShowState({0})
  end
  local startBar = self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTimeBar
  local endBar = self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTimeBar
  local startTimeParam = Attr[9]
  local endTimeParam = Attr[10]
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTimeName:setWidth(245)
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTimeName:setX(5)
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTimeName:setText(GetS(startTimeParam.Name_StringID))
  startBar:setWidth(308)
  startBar:setX(385)
  local startTimeDesc = self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTimeDesc
  local startTimeVal = self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTimeVal
  local startRightBtn = self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamStartTimeRightBtn
  startTimeVal:setX(startRightBtn:getX() + 100)
  startTimeDesc:setX(startTimeVal:getX() + 50)
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTimeName:setWidth(245)
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTimeName:setX(5)
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTimeName:setText(GetS(endTimeParam.Name_StringID))
  endBar:setWidth(308)
  endBar:setX(385)
  local endTimeDesc = self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTimeDesc
  local endTimeVal = self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTimeVal
  local endRightBtn = self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamEndTimeRightBtn
  endTimeVal:setX(endRightBtn:getX() + 100)
  endTimeDesc:setX(endTimeVal:getX() + 50)
  if Type == 2 then
    self:SetBarMinMax(startBar, startTimeParam.Min, startTimeParam.Max, Attr[9].CurVal)
    self:SetBarMinMax(endBar, endTimeParam.Min, endTimeParam.Max, Attr[10].CurVal)
  else
    self:SetBarMinMax(startBar, startTimeParam.Min, startTimeParam.Max)
    self:SetBarMinMax(endBar, endTimeParam.Min, endTimeParam.Max)
  end
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemBtn1Del:setVisible(false)
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemBtn1Name:setVisible(false)
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemBtn1Num:setVisible(false)
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemBtn1AddIcon:setVisible(false)
  local itemParam = Attr[12]
  local itemBar = self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantityBar
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantityName:setWidth(245)
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantityName:setX(5)
  self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantityName:setText(GetS(itemParam.Name_StringID))
  itemBar:setWidth(308)
  itemBar:setX(385)
  local QuantityVal = self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemQuantityVal
  local itemBarVal
  if Type == 3 then
    itemBarVal = Attr[12].CurVal
  end
  self:SetBarMinMax(itemBar, itemParam.Min, itemParam.Max, itemBarVal)
  local limit = {
    TxtMin = itemParam.TxtMin or itemParam.Min or 0,
    TxtMax = itemParam.TxtMax or itemParam.Max or 1
  }
  QuantityVal:setCustomData(limit)
  self:addEventListener(QuantityVal, UIEventType_LostFocus, "SingleEditorAttrsEditBtn_OnFocusLost")
  if Type == 3 then
    local itemIcon = self.widgets.singleEditorFrameBaseSetNPCPlotConditionParamItemBtn1Icon
    MiniuiSetItemIcon(Attr[11].CurVal.id, itemIcon)
  end
  local y = frames[1].ui:getHeight()
  for i = 1, #frames do
    if 1 < i then
      local f = frames[i].ui
      if frames[i].bshow then
        f:setVisible(true)
        local fpos = f:getPosition()
        f:setPosition(fpos.x, y)
        y = y + f:getHeight()
      else
        f:setVisible(false)
      end
    end
  end
  if y < 577 then
    y = 577
  end
  planeUI:setHeight(y)
end

function SingleEditorFrameView:SetBarMinMax(bar, Min, Max, CurVal, Step, donotRefreshBro)
  local isNumber = false
  bar:setWholeNumbers(isNumber)
  if bar.setUseNewCalpre then
    bar:setUseNewCalpre(true)
  end
  if Min and Max then
    bar:setMin(Min)
    bar:setMax(Max)
    if Step and 0 < Max - Min then
      isNumber = 1 <= Step
    elseif 1 < Max - Min then
      isNumber = true
    end
    bar:setWholeNumbers(isNumber)
  end
  if CurVal then
    bar:setValue(CurVal)
    local grip = bar:getChild("grip")
    if grip then
      grip:setCustomData(tonumber(CurVal))
    end
    if not donotRefreshBro then
      self:NewEditorSliderTemplateBar_UI(bar)
    end
  end
end

function SingleEditorFrameView:SetBarMinMaxStep_CheckCur(t, bar)
  local isNumber = false
  bar:setWholeNumbers(isNumber)
  if bar.setUseNewCalpre then
    bar:setUseNewCalpre(true)
  end
  if t.Step then
    t.CurVal = math.floor(t.CurVal / t.Step) * t.Step
  end
  if t.Min and t.Max then
    local minVal = t.Min
    local maxVal = t.Max
    bar:setMin(minVal)
    bar:setMax(maxVal)
    local stepVal = t.Step
    if stepVal then
      isNumber = 1 <= stepVal
    end
    if not t.TxtMin or t.ValShowType == "1W_Percent" then
      if t.CurVal < t.Min then
        t.CurVal = t.Min
      end
    elseif t.CurVal < t.TxtMin then
      t.CurVal = t.TxtMin
    end
    if not t.TxtMax or t.ValShowType == "1W_Percent" then
      if t.CurVal > t.Max then
        t.CurVal = t.Max
      end
    elseif t.CurVal > t.TxtMax then
      t.CurVal = t.TxtMax
    end
    bar:setWholeNumbers(isNumber)
  end
  local curVal = t.CurVal
  bar:setValue(curVal)
  bar:getChild("grip"):setCustomData(tonumber(curVal))
end

function SingleEditorFrameView:SetTopName(nameDisplay, descDisplay)
  local topName = self.widgets.singleEditorFrameBaseSetTopName
  if CurEditorClass == "actor" then
    local topNameText = ""
    if self.widgets.singleEditorFrameBaseSetCommonNameDisplayShowIcon:isVisible() or nameDisplay then
      topNameText = self.widgets.singleEditorFrameBaseSetCommonNameEdit:getText()
      l_NameDisplay = true
    else
      l_NameDisplay = false
    end
    if self.widgets.singleEditorFrameBaseSetCommonDescDisplayShowIcon:isVisible() or descDisplay then
      l_DescDisplay = true
      if SingleEditDesc ~= "" then
        topNameText = topNameText .. " #c30C22C&lt;" .. SingleEditDesc .. "&gt;"
      end
    else
      l_DescDisplay = false
    end
    topName:setText(GenerateUBBStr(topNameText))
  end
end

function SingleEditorFrameView:UpdateEditorModelScale()
  local modelView = self.widgets.singleEditorFrameBaseSetNewEditorModelView
  local modelViewOri = modelView:getOrInitModelView()
  local scale = modeditor.config[CurEditorClass][1].Attr[2].CurVal * 0.8
  local body = modelViewOri:getActorBody()
  body = tolua.cast(body, "ActorBody")
  if body then
    body:setScale(scale)
  end
end

function SingleEditorFrameView:UpdatePhysxModelScale()
  local tBase = modeditor.config[CurEditorClass][1]
  local itemDef = ItemDefCsv:get(CurrentEditDef.ID)
  if modeditor.MeetPremise("CanPhysx") then
    local t = tBase.Attr[2]
    local name = self.widgets.singleEditorFrameBaseSetCommonModelScaleName
    local valFont = self.widgets.singleEditorFrameBaseSetCommonModelScaleVal
    local desc = self.widgets.singleEditorFrameBaseSetCommonModelScaleDesc
    local bar = self.widgets.singleEditorFrameBaseSetCommonModelScaleBar
    self:SetBarMinMax(bar, t.Min, t.Max, t.CurVal, t.Step)
    local curVal = t.CurVal
    name:setText(GetS(t.Name_StringID))
    valFont:setText(curVal)
    if t.GetDesc then
      desc:setText(t.GetDesc(tonumber(curVal)))
    else
      desc:setText("")
    end
    self.widgets.singleEditorFrameBaseSetCommonModelScale:setVisible(true)
  else
    self.widgets.singleEditorFrameBaseSetCommonModelScale:setVisible(false)
  end
end

function SingleEditorFrameView:addEventListener(obj, eventType, ctrlFuncName)
  self.tEventListenerMap = self.tEventListenerMap or {}
  self.tEventListenerMap[obj] = self.tEventListenerMap[obj] or {}
  self.tEventListenerMap[obj][eventType] = self.tEventListenerMap[obj][eventType] or {}
  local evtKey = GetInst("MiniUIEventDispatcher"):addEventListener(obj, eventType, function(obj, context)
    local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
    if singleEditorFrameCtrl and singleEditorFrameCtrl[ctrlFuncName] then
      local func = singleEditorFrameCtrl[ctrlFuncName]
      func(singleEditorFrameCtrl, obj, context)
    end
  end)
  table.insert(self.tEventListenerMap[obj][eventType], evtKey)
end

function SingleEditorFrameView:clearEventListener()
  if not self.tEventListenerMap then
    return
  end
  for obj, objEvtMap in pairs(self.tEventListenerMap) do
    for eventType, evtKeys in pairs(objEvtMap) do
      for index, evtKey in ipairs(evtKeys) do
        GetInst("MiniUIEventDispatcher"):removeEventListener(obj, evtKey)
      end
    end
  end
  self.tEventListenerMap = {}
end

function SingleEditorFrameView:InitAvailableListFrame()
  if not self.widgets.btAvailableListFrameRoot then
    return
  end
  self.widgets.btAvailableListFrame = self.widgets.btAvailableListFrameRoot:getChild("frame")
  if not self.widgets.btAvailableListFrame then
    return
  end
  self.widgets.createNewBTBtn = self.widgets.btAvailableListFrame:getChild("bind_btn")
  self:addEventListener(self.widgets.createNewBTBtn, UIEventType_Click, "AvailableListFrameCreateNewBTBtn_Click")
  self.widgets.availableBTList = self.widgets.btAvailableListFrame:getChild("bt_list")
  self.widgets.topBar = self.widgets.btAvailableListFrame:getChild("top")
  if self.widgets.topBar then
    self.widgets.availableListCloseBtn = self.widgets.topBar:getChild("close_btn")
    self:addEventListener(self.widgets.availableListCloseBtn, UIEventType_Click, "AvailableListFrameClose_Click")
  end
  GetInst("MiniUIComponents"):setCallback(self.widgets.availableBTList, "GList.itemRenderer", function(comp, idx, obj)
    if self.AvailableListItemRenderer then
      local clickIdx = idx + 1
      self:AvailableListItemRenderer(comp, clickIdx, obj)
    end
  end)
  self:addEventListener(self.widgets.availableBTList, UIEventType_ClickItem, "AvailableListItem_Click")
  self.widgets.availableBTList:setVirtual()
  self.widgets.availableBTList:setNumItems(0)
end

function SingleEditorFrameView:AvailableListItemRenderer(comp, idx, obj)
  if tolua.type(obj) ~= "miniui.GButton" then
    return
  end
  local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
  if not singleEditorFrameCtrl then
    return
  end
  local btList = singleEditorFrameCtrl.model:GetAvailableBTList()
  if type(btList) ~= "table" then
    return
  end
  if idx < 1 or idx > #btList then
    return
  end
  local btTree = btList[idx]
  if type(btTree.Name) ~= "string" then
    return
  end
  local titleCom = obj:getChild("title")
  if titleCom then
    if GetIWorldConfig():getGameData("game_env") == 1 then
      titleCom:setText(btTree.Name .. " " .. btTree.uuid)
    else
      titleCom:setText(btTree.Name)
    end
  end
  local moreBtn = obj:getChild("more_btn")
  if tolua.type(moreBtn) ~= "miniui.GButton" then
    return
  end
  if string.find(btTree:GetProjectDir(), "customai_offical") then
    moreBtn:setVisible(false)
    return
  else
    moreBtn:setVisible(true)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(moreBtn, UIEventType_Click, function(obj, context)
    if singleEditorFrameCtrl.AvailableListMoreOpt_Click then
      singleEditorFrameCtrl:AvailableListMoreOpt_Click(obj, context, idx)
    end
  end)
end

function SingleEditorFrameView:InitDeleteConfirmFrame()
  if not self.widgets.btDeleteConfirmFrameRoot then
    return
  end
  self.widgets.btDeleteConfirmFrame = self.widgets.btDeleteConfirmFrameRoot:getChild("frame")
  if not self.widgets.btDeleteConfirmFrame then
    return
  end
  self.widgets.confirmCloseBtn = self.widgets.btDeleteConfirmFrame:getChild("close_btn")
  self:addEventListener(self.widgets.confirmCloseBtn, UIEventType_Click, "ConfirmCloseBtn_Click")
  self.widgets.confirmTipContent = self.widgets.btDeleteConfirmFrame:getChild("tip_content")
  self.widgets.confirmOKBtn = self.widgets.btDeleteConfirmFrame:getChild("ok_btn")
  self:addEventListener(self.widgets.confirmOKBtn, UIEventType_Click, "ConfirmOKBtn_Click")
  self.widgets.confirmCancelBtn = self.widgets.btDeleteConfirmFrame:getChild("cancel_btn")
  self:addEventListener(self.widgets.confirmCancelBtn, UIEventType_Click, "ConfirmCancelBtn_Click")
end

function SingleEditorFrameView:InitRenameFrame()
  if not self.widgets.renameFrameRoot then
    return
  end
  self.widgets.renameFrame = self.widgets.renameFrameRoot:getChild("frame")
  if not self.widgets.renameFrame then
    return
  end
  self.widgets.renameCloseBtn = self.widgets.renameFrame:getChild("close_btn")
  self:addEventListener(self.widgets.renameCloseBtn, UIEventType_Click, "RenameCloseBtn_Click")
  self.widgets.renameOkBtn = self.widgets.renameFrame:getChild("ok_btn")
  self:addEventListener(self.widgets.renameOkBtn, UIEventType_Click, "RenameOkBtn_Click")
  self.widgets.renameEdit = self.widgets.renameFrame:getChild("bt_name")
  self:addEventListener(self.widgets.renameEdit, UIEventType_LostFocus, "RenameEditLostFocus")
  self:addEventListener(self.widgets.renameEdit, UIEventType_TextChange, "RenameEditTextChange")
  self.widgets.renameDuplicateTip = self.widgets.renameFrame:getChild("duplicate_tip")
  setNeedFilterText(self.widgets.renameEdit)
end

function SingleEditorFrameView:InitMoreOptFrame()
  if not self.widgets.moreOptFrameRoot then
    return
  end
  self:addEventListener(self.widgets.moreOptFrameRoot, UIEventType_Click, "HideMoreOptFrame_Click")
  self.widgets.moreOptList = self.widgets.moreOptFrameRoot:getChild("list")
  GetInst("MiniUIComponents"):setCallback(self.widgets.moreOptList, "GList.itemRenderer", function(comp, idx, obj)
    if self.MoreOptListRenderer then
      local clickIdx = idx + 1
      self:MoreOptListRenderer(comp, clickIdx, obj)
    end
  end)
  self:addEventListener(self.widgets.moreOptList, UIEventType_ClickItem, "MoreOptListItem_Click")
  self.widgets.moreOptList:setVirtual()
  self.widgets.moreOptList:setNumItems(0)
end

function SingleEditorFrameView:MoreOptListRenderer(comp, idx, obj)
  if tolua.type(obj) ~= "miniui.GButton" then
    return
  end
  local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
  if not singleEditorFrameCtrl then
    return
  end
  local moreOptCfg
  local OptType = singleEditorFrameCtrl.model:GetMoreOptType()
  if OptType == 1 then
    local ix = self.widgets.moreOptList:getCustomData()
    moreOptCfg = singleEditorFrameCtrl.model:GetAvailableListMoreOptCfg(ix)
  elseif OptType == 2 then
    moreOptCfg = singleEditorFrameCtrl.model:GetBindedMoreOptCfg()
  end
  if type(moreOptCfg) ~= "table" then
    return
  end
  local moreOpt = moreOptCfg[idx]
  if idx < 1 or idx > #moreOptCfg then
    return
  end
  if type(moreOpt.name) ~= "string" then
    return
  end
  local title = obj:getChild("title")
  if title then
    title:setText(moreOpt.name)
  end
end

function SingleEditorFrameView:ModifyConfirmTipContent(str, isRed)
  if type(str) ~= "string" then
    return
  end
  if not self.widgets.confirmTipContent then
    return
  end
  self.widgets.confirmTipContent:setText(str)
  if isRed then
    self.widgets.confirmTipContent:setColor({
      r = 255,
      g = 0,
      b = 0
    })
  else
    self.widgets.confirmTipContent:setColor({
      r = 55,
      g = 54,
      b = 47
    })
  end
end

function SingleEditorFrameView:BTBindedStateSwitch(selectedIndex)
  if type(selectedIndex) ~= "number" or selectedIndex < 0 or 2 < selectedIndex then
    return
  end
  if not self.widgets.singleEditorFeaturePlane then
    return
  end
  local bindStateControl = self.widgets.singleEditorFeaturePlane:getController("bindSwitch")
  if not bindStateControl then
    return
  end
  bindStateControl:setSelectedIndex(selectedIndex)
end

function SingleEditorFrameView:AvailableListVisible(visible)
  if type(visible) ~= "boolean" then
    return
  end
  if not self.root then
    return
  end
  local availableControl = self.root:getController("showAvailableListFrame")
  if not availableControl then
    return
  end
  local selectedIndex = 0
  if visible then
    selectedIndex = 1
  end
  availableControl:setSelectedIndex(selectedIndex)
end

function SingleEditorFrameView:SetBindedTitle(title)
  if type(title) ~= "string" then
    return
  end
  if not self.widgets.bindedBTName then
    return
  end
  self.widgets.bindedBTName:setText(title)
end

function SingleEditorFrameView:GetGlistSelectedIndex(context, glist)
  if not context then
    return -1
  end
  if type(context.getData) ~= "function" then
    return -1
  end
  local clickItem = tolua.cast(context:getData(), "miniui.GComponent")
  if not clickItem then
    return -1
  end
  if tolua.type(glist) ~= "miniui.GList" then
    return
  end
  local viewIndex = glist:getChildIndex(clickItem)
  if viewIndex < 0 or viewIndex >= glist:getNumItems() then
    return -1
  end
  local clickIndex = glist:childIndexToItemIndex(viewIndex)
  return clickIndex + 1
end

function SingleEditorFrameView:ShowRenameEmptyTip()
  if not self.widgets.renameDuplicateTip then
    return
  end
  self:RenameTipVisible(true)
  self.widgets.renameDuplicateTip:setText(GetS(9400015))
end

function SingleEditorFrameView:ShowRenameDuplicateTip()
  if not self.widgets.renameDuplicateTip then
    return
  end
  self:RenameTipVisible(true)
  self.widgets.renameDuplicateTip:setText(GetS(9400014))
end

function SingleEditorFrameView:RenameTipVisible(visible)
  if type(visible) ~= "boolean" then
    return
  end
  if not self.widgets.renameDuplicateTip then
    return
  end
  self.widgets.renameDuplicateTip:setVisible(visible)
end

function SingleEditorFrameView:MoreOptFrameVisible(visible)
  if type(visible) ~= "boolean" then
    return
  end
  if not self.root then
    return
  end
  local moreOptControl = self.root:getController("showMoreOptFrame")
  if not moreOptControl then
    return
  end
  local selectedIndex = 0
  if visible then
    selectedIndex = 1
  end
  moreOptControl:setSelectedIndex(selectedIndex)
end

function SingleEditorFrameView:RefreshMoreOptList(alignObj)
  local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
  if not singleEditorFrameCtrl then
    return
  end
  local moreOptCfg
  local OptType = singleEditorFrameCtrl.model:GetMoreOptType()
  if OptType == singleEditorFrameCtrl.define.MORE_OPTTYPE.AVAILABLELIST then
    local ix = self.widgets.moreOptList:getCustomData()
    moreOptCfg = singleEditorFrameCtrl.model:GetAvailableListMoreOptCfg(ix)
    if not moreOptCfg or not next(moreOptCfg) then
      self:MoreOptFrameVisible(false)
      return
    end
  elseif OptType == singleEditorFrameCtrl.define.MORE_OPTTYPE.BINDED then
    moreOptCfg = singleEditorFrameCtrl.model:GetBindedMoreOptCfg()
  end
  if type(moreOptCfg) ~= "table" then
    return
  end
  self.widgets.moreOptList:setNumItems(#moreOptCfg)
  if not (alignObj and self.widgets.moreOptFrameRoot) or not self.widgets.moreOptList then
    return
  end
  local listHeight = self.widgets.moreOptList:getHeight()
  local listWidth = self.widgets.moreOptList:getWidth()
  local globalPos = alignObj:localToGlobal({x = 0, y = 0})
  local nodePos = self.widgets.moreOptFrameRoot:globalToLocal(globalPos)
  nodePos.y = nodePos.y + alignObj:getHeight()
  local xLimit = self.widgets.moreOptFrameRoot:getWidth()
  local yLimit = self.widgets.moreOptFrameRoot:getHeight()
  local nodeMaxY = nodePos.y + listHeight
  local nodeMaxX = nodePos.x + listWidth
  if yLimit < nodeMaxY then
    nodePos.y = nodePos.y - listHeight
  end
  if xLimit < nodeMaxX then
    nodePos.x = xLimit - listWidth - 10
  end
  self.widgets.moreOptList:setPosition(nodePos.x, nodePos.y)
end

function SingleEditorFrameView:DeleteConfirmFrameVisible(visible, deleteItemIndex)
  local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
  if not singleEditorFrameCtrl then
    return
  end
  if type(visible) ~= "boolean" then
    return
  end
  if not self.root then
    return
  end
  local deleteConfirmControl = self.root:getController("showDeleteConfirmFrame")
  if not deleteConfirmControl then
    return
  end
  local selectedIndex = 0
  if visible then
    selectedIndex = 1
  end
  deleteConfirmControl:setSelectedIndex(selectedIndex)
  if visible == false then
    return
  end
  if type(deleteItemIndex) ~= "number" then
    return
  end
  if not self.widgets.btDeleteConfirmFrame then
    return
  end
  local btDataList = singleEditorFrameCtrl.model:GetAvailableBTList()
  if type(btDataList) ~= "table" or #btDataList == 0 then
    return
  end
  if deleteItemIndex < 1 or deleteItemIndex > #btDataList then
    return
  end
  local btTree = btDataList[deleteItemIndex]
  if type(btTree.uuid) ~= "string" then
    return
  end
  local AILibDBManager = GetInst("AILibDBManager")
  if not AILibDBManager or type(AILibDBManager.CanDeleteProjectDirect) ~= "function" then
    return
  end
  local actorID = singleEditorFrameCtrl.model:GetGameActorID()
  if not actorID then
    return
  end
  local ret = AILibDBManager:CanDeleteProjectDirect(btTree.uuid, actorID)
  if ret then
    if btTree.Class == AIDefine.ProjectClass.Official then
      self:ModifyConfirmTipContent(GetS(9400040), false)
    else
      self:ModifyConfirmTipContent(GetS(9400016), false)
    end
  else
    self:ModifyConfirmTipContent(GetS(9400009), true)
  end
  self.widgets.btDeleteConfirmFrame:setCustomData(deleteItemIndex)
end

function SingleEditorFrameView:RenameFrameVisible(visible, renameItemIndex)
  local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
  if not singleEditorFrameCtrl then
    return
  end
  if type(visible) ~= "boolean" then
    return
  end
  if not self.root then
    return
  end
  local renameControl = self.root:getController("showRenameFrame")
  if not renameControl then
    return
  end
  local selectedIndex = 0
  if visible then
    selectedIndex = 1
  end
  renameControl:setSelectedIndex(selectedIndex)
  if visible == false then
    return
  end
  local originalName = ""
  local OptType = singleEditorFrameCtrl.model:GetMoreOptType()
  if OptType == singleEditorFrameCtrl.define.MORE_OPTTYPE.AVAILABLELIST then
    local btList = singleEditorFrameCtrl.model:GetAvailableBTList()
    if type(btList) ~= "table" then
      return
    end
    if renameItemIndex < 1 or renameItemIndex > #btList then
      return
    end
    local btTree = btList[renameItemIndex]
    originalName = btTree.Name
  elseif OptType == singleEditorFrameCtrl.define.MORE_OPTTYPE.BINDED then
    local bindedBtData = singleEditorFrameCtrl.model:GetBindedBTData()
    if type(bindedBtData) ~= "table" then
      return
    end
    if type(bindedBtData.Name) ~= "string" then
      return
    end
    originalName = bindedBtData.Name
  end
  self.widgets.renameEdit:setText(originalName)
  if type(renameItemIndex) == "number" and self.widgets.renameFrame then
    self.widgets.renameFrame:setCustomData(renameItemIndex)
  end
end
