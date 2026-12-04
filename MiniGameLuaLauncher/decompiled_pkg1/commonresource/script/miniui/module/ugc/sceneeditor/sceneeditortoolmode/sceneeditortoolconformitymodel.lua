local SceneEditorToolConformityModel = Class("SceneEditorToolConformityModel", ClassList.UIBaseModel)

function SceneEditorToolConformityModel:Create(param)
  return ClassList.SceneEditorToolConformityModel.new(param)
end

function SceneEditorToolConformityModel:Init(param)
  self.super:Init(param)
  self.colorConfig = {}
  self.colorConfig[1] = {
    r = 0,
    g = 132,
    b = 250
  }
  self.colorConfig[2] = {
    r = 236,
    g = 98,
    b = 55
  }
  self.colorConfig[3] = {
    r = 181,
    g = 106,
    b = 255
  }
  self.colorConfig[4] = {
    r = 95,
    g = 210,
    b = 54
  }
  self.operateModeSelectedIndex = 0
  self.lineBubbleSelectedIndex = 0
  self.ciclrBubbleSelectedIndex = 0
  self.extendBubbleSelectedIndex = 0
  self.chooseType = false
  self.delBtnClickScheduleKey = nil
  self.placeBtnClickScheduleKey = nil
  self.placeId = nil
  self.firstClassify = nil
  self.secondClassify = nil
end

function SceneEditorToolConformityModel:GetColorByConfig(index)
  if type(self.colorConfig) ~= "table" or #self.colorConfig ~= 4 then
    return
  end
  return self.colorConfig[index]
end

function SceneEditorToolConformityModel:SetOperateModeSelectedIndex(index)
  if type(index) ~= "number" and (index < 0 or 3 < index) then
    return
  end
  self.operateModeSelectedIndex = index
end

function SceneEditorToolConformityModel:GetOperateModeSelectedIndex()
  return self.operateModeSelectedIndex
end

function SceneEditorToolConformityModel:SetLineSelectedIndex(index)
  if type(index) ~= "number" and (index ~= 0 or index ~= 1) then
    return
  end
  self.lineBubbleSelectedIndex = index
end

function SceneEditorToolConformityModel:GetLineSelectedIndex()
  return self.lineBubbleSelectedIndex
end

function SceneEditorToolConformityModel:SetCircleSelectedIndex(index)
  if type(index) ~= "number" and (index < 0 or 8 < index) then
    return
  end
  self.ciclrBubbleSelectedIndex = index
end

function SceneEditorToolConformityModel:GetCircleSelectedIndex()
  return self.ciclrBubbleSelectedIndex
end

function SceneEditorToolConformityModel:SetExtendSelectedIndex(index)
  if type(index) ~= "number" and (index ~= 0 or index ~= 1) then
    return
  end
  self.extendBubbleSelectedIndex = index
end

function SceneEditorToolConformityModel:GetExtendSelectedIndex()
  return self.extendBubbleSelectedIndex
end

function SceneEditorToolConformityModel:SetChooseType(choosetype)
  if type(choosetype) ~= "number" or choosetype < 0 or 3 < choosetype then
    return
  end
  self.chooseType = choosetype
end

function SceneEditorToolConformityModel:GetChooseType()
  return self.chooseType
end

function SceneEditorToolConformityModel:GetDefaultItemId()
  return 667
end

function SceneEditorToolConformityModel:GetDelBtnClickScheduleKey()
  return self.delBtnClickScheduleKey
end

function SceneEditorToolConformityModel:SetDelBtnClickScheduleKey(key)
  if key == nil then
    return
  end
  self.delBtnClickScheduleKey = key
end

function SceneEditorToolConformityModel:GetPlaceBtnClickScheduleKey()
  return self.placeBtnClickScheduleKey
end

function SceneEditorToolConformityModel:SetPlaceBtnClickScheduleKey(key)
  if key == nil then
    return
  end
  self.placeBtnClickScheduleKey = key
end

function SceneEditorToolConformityModel:SavePlaceId()
  if not CurMainPlayer or type(CurMainPlayer.getCurToolID) ~= "function" then
    return
  end
  self.placeId = CurMainPlayer:getCurToolID()
  local resourceSidebar = GetInst("MiniUIManager"):GetCtrl("ResourceSidebar")
  if not resourceSidebar or type(resourceSidebar.GetClassifyValue) ~= "function" then
    return
  end
  local classifyValue = resourceSidebar:GetClassifyValue()
  if type(classifyValue) ~= "table" then
    return
  end
  self.firstClassify = classifyValue.firstClassify
  self.secondClassify = classifyValue.secondClassify
end

function SceneEditorToolConformityModel:GetPlaceId()
  return self.placeId
end

function SceneEditorToolConformityModel:GetFirstClassify()
  return self.firstClassify
end

function SceneEditorToolConformityModel:GetSecondClassify()
  return self.secondClassify
end

function SceneEditorToolConformityModel:ResetPlaceId()
  self.placeId = nil
  self.firstClassify = nil
  self.secondClassify = nil
end

function SceneEditorToolConformityModel:IsSelectPackFcmItem()
  if not DefMgr or type(DefMgr.getItemDef) ~= "function" then
    return false
  end
  if not CurMainPlayer or type(CurMainPlayer.getCurToolID) ~= "function" then
    return false
  end
  local itemdef = DefMgr:getItemDef(CurMainPlayer:getCurToolID())
  if itemdef and itemdef.UseTarget == ITEM_USE_PACKING_FCM_ITEM then
    return true
  end
  return false
end

function SceneEditorToolConformityModel:SetBrushEditParam(id, isSolid, handleIndex, trapezoidId, extendId)
  if type(id) == "number" and 0 < id and id < 8 then
    GetInst("UGCToolInterface"):SetEditParam("shapeType", nil, id)
  end
  if type(isSolid) == "boolean" then
    GetInst("UGCToolInterface"):SetEditParam("extraParam", "isSolid", isSolid)
  end
  if type(handleIndex) == "number" and 0 < handleIndex and handleIndex < 4 then
    GetInst("UGCToolInterface"):SetEditParam("handleType", nil, handleIndex)
  end
  if type(trapezoidId) == "number" and (1 <= trapezoidId or trapezoidId <= 3) then
    GetInst("UGCToolInterface"):SetEditParam("extraParam", "pointplaneDir", trapezoidId)
  end
  if type(extendId) == "number" and (extendId ~= 1 or extendId ~= 2) then
    GetInst("UGCToolInterface"):SetEditParam("extraParam", "pointplaneMode", extendId)
  end
  GetInst("UGCToolInterface"):TryRefreshEditParam()
end
