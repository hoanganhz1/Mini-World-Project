local SpecialEffectFrameView = ClassEx("SpecialEffectFrameView", ClassList.UIBaseView)

function SpecialEffectFrameView:Create(param)
  return ClassList.SpecialEffectFrameView.new(param)
end

function SpecialEffectFrameView:Init()
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(3000)
  self.curLibrary = nil
  self.curClassIndex = 1
  self.curItemIndex = 0
end

function SpecialEffectFrameView:UpdateTitle(LibraryType)
  if LibraryType == 13 then
    self.widgets.titleTxt:setText(GetS(101000))
  else
    self.widgets.titleTxt:setText(GetS(15386))
  end
end

function SpecialEffectFrameView:UpdateLibraryData(library)
  self.curLibrary = {}
  self.curLibrary = library
  self.curClassIndex = 1
  self.curItemIndex = 0
end

function SpecialEffectFrameView:TabListItemRenderer(comp, idx, obj)
  local index = idx + 1
  if not self.curLibrary.Class[index] then
    return
  end
  local btn = tolua.cast(obj, "miniui.GButton")
  if btn then
    local tabBtnStrID = self.curLibrary.Class[index].TabBtnStrID
    if tabBtnStrID and 0 < tabBtnStrID then
      local name = btn:getChild("text")
      name:setText(GetS(tabBtnStrID))
    end
  end
end

function SpecialEffectFrameView:UpdateTabBtnState(curSelect)
  if self.curLibrary then
    self:PlayEffect(0)
    self.curClassIndex = curSelect
    local count = #self.curLibrary.Class
    self.widgets.tabList:setNumItems(count)
    self.widgets.tabList:setSelectedIndex(curSelect - 1)
    self.widgets.effectList:setSelectedIndex(0)
    self:UpdateEffectView()
  end
end

function SpecialEffectFrameView:EffectListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local curClass = self.curLibrary.Class[self.curClassIndex]
  if not (curClass and curClass.defList) or not curClass.defList[index] then
    return
  end
  local btn = tolua.cast(obj, "miniui.GButton")
  if btn then
    local def = curClass.defList[index]
    local title = btn:getChild("title")
    title:setText(index)
    local icon = btn:getChild("icon")
    if def.SetIconFunc then
      def:SetIconFunc(icon)
    end
  end
end

function SpecialEffectFrameView:UpdateEffectView()
  local curClass = self.curLibrary.Class[self.curClassIndex]
  if curClass and curClass.defList then
    local num = #curClass.defList
    self.widgets.effectList:setNumItems(num)
  end
end

function SpecialEffectFrameView:UpdateShowView(curSelect)
  if 0 < curSelect and self.curLibrary.Class[self.curClassIndex] and self.curLibrary.Class[self.curClassIndex].defList then
    local def = self.curLibrary.Class[self.curClassIndex].defList[curSelect]
    if def then
      UpdateTipsFrame(def.Name, 0)
      if def.isUIlibrary == true then
        self.widgets.showView:setIcon(def.iconPath)
        self.widgets.showView:setVisible(true)
        self:ShowOrHideLoopIcon(-1)
      else
        self.widgets.showView:setVisible(false)
        self:PlayEffect(curSelect)
        self:ShowOrHideLoopIcon(def.PlayMode)
      end
    end
  end
  self.curItemIndex = curSelect
end

function SpecialEffectFrameView:PlayEffect(curSelect)
  local modelView = self.widgets.effectView:getOrInitModelView()
  if not modelView then
    return
  end
  local curItemIndex = self.curItemIndex
  local EffectName = self:getEffectNameByIndex(curItemIndex)
  if EffectName then
    local fullPath = GetValidEffectPath(EffectName)
    if gFunc_isFileExist(fullPath) then
      modelView:deleteBackgroundEffect(fullPath)
    end
  end
  if 0 < curSelect then
    EffectName = self:getEffectNameByIndex(curSelect)
    if EffectName then
      local fullPath = GetValidEffectPath(EffectName)
      if gFunc_isFileExist(fullPath) then
        modelView:addBackgroundEffect(fullPath, 0, 20, 50)
      else
        ShowGameTips(GetS(15387), 3)
      end
    end
  end
end

function SpecialEffectFrameView:ShowOrHideLoopIcon(PlayMode)
  self.widgets.loopNode:setVisible(false)
  if PlayMode and 0 < PlayMode then
    if PlayMode == 1 then
      self.widgets.loopNode:setVisible(true)
    elseif PlayMode == 2 then
    elseif PlayMode == 3 then
    end
  end
end

function SpecialEffectFrameView:getEffectNameByIndex(nIndex)
  local curClassIndex = self.curClassIndex
  if nIndex and 0 < nIndex and self.curLibrary and self.curLibrary.Class[curClassIndex] and self.curLibrary.Class[curClassIndex].defList[nIndex] then
    local defStruct = self.curLibrary.Class[curClassIndex].defList[nIndex]
    if defStruct then
      local path = defStruct.EffectName
      return path
    end
  end
  return nil
end
