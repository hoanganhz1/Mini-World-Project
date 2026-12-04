local DisplayBoardColorPanelCtrl = Class("DisplayBoardColorPanelCtrl", ClassList.UIBaseCtrl)

function DisplayBoardColorPanelCtrl:Create(param)
  return ClassList.DisplayBoardColorPanelCtrl.new(param)
end

function DisplayBoardColorPanelCtrl:Init(param)
end

function DisplayBoardColorPanelCtrl:Start()
  self.view:Start()
  self.view:followNode(self.model:GetIncomingParam() and self.model:GetIncomingParam().node)
end

function DisplayBoardColorPanelCtrl:Refresh()
  self.view:refreshColorList(self.model.data.colorList)
  self.view:refreshOldColorVal(self.model:getOldColorVal())
  self.view:refreshNewColorVal(self.model:getNewColorVal())
  self.view:refreshCurColorHexVal(self.model:getOldColorVal())
  self.view:refreshSliders(self.model:getCurHsl())
end

function DisplayBoardColorPanelCtrl:Reset()
end

function DisplayBoardColorPanelCtrl:FGUIHandleEvent(eventName)
end

function DisplayBoardColorPanelCtrl:ColorListClickItem(obj, context)
end

function DisplayBoardColorPanelCtrl:ColorListItemRenderer(comp, idx, obj)
end

function DisplayBoardColorPanelCtrl:AddColorClick(obj, context)
  local oldTab = self.model:getCurColor()
  local result = self.model:addColorTolist(oldTab)
  if not result then
    return
  end
  self.view:refreshColorList(self.model.data.colorList)
end

function DisplayBoardColorPanelCtrl:OldCorlorClick(obj, context)
  local oldTab = self.model:getOldColorVal()
  self:chooseColor(oldTab, true)
end

function DisplayBoardColorPanelCtrl:NewCorlorClick(obj, context)
  local oldTab = self.model:getNewColorVal()
  self:chooseColor(oldTab, true)
end

function DisplayBoardColorPanelCtrl:OnColorGainFocus(obj, context)
end

function DisplayBoardColorPanelCtrl:OnColorLostFocus(obj, context)
  local text = obj:getText()
  if text then
    local coltab = self.model:Hex2Color(text)
    if coltab then
      self:chooseColor(coltab)
    else
      self.view:refreshCurColorHexVal(self.model:getCurColor())
    end
  end
end

function DisplayBoardColorPanelCtrl:close()
  GetInst("MiniUIManager"):CloseUI("DisplayBoardColorPanelAutoGen")
end

function DisplayBoardColorPanelCtrl:callBack()
  local curColorTab = self.model:getCurColor()
  if self.model:GetIncomingParam().callBack then
    self.model:GetIncomingParam().callBack(curColorTab)
  end
end

function DisplayBoardColorPanelCtrl:chooseColor(colorTab, noSetNewColor)
  self.model:setCurColor(colorTab)
  self.model:setCurHsl(self.model:RGB2HSL(colorTab))
  if not noSetNewColor then
    self.model:setNewColorVal(colorTab)
    self.view:refreshNewColorVal(colorTab)
  end
  self.view:refreshCurColorHexVal(colorTab)
  self.view:refreshSliders(self.model:getCurHsl())
  self:callBack()
end

function DisplayBoardColorPanelCtrl:changeHsbVal(ty, val)
  local curHsl = self.model:getCurHsl()
  curHsl[ty] = val
  local newColorTab = self.model:HSL2RGB(curHsl)
  self.model:setCurColor(newColorTab)
  self.model:setCurHsl(curHsl)
  self.model:setNewColorVal(newColorTab)
  self.view:refreshNewColorVal(newColorTab)
  self.view:refreshCurColorHexVal(newColorTab)
  self:callBack()
end
