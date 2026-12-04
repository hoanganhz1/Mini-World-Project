local PhysxMaterialEditFrameCtrl = Class("PhysxMaterialEditFrameCtrl", ClassList.UIBaseCtrl)

function PhysxMaterialEditFrameCtrl:Create(param)
  return ClassList.PhysxMaterialEditFrameCtrl.new(param)
end

function PhysxMaterialEditFrameCtrl:Init(param)
end

function PhysxMaterialEditFrameCtrl:Start()
  self.view:InitView()
end

function PhysxMaterialEditFrameCtrl:Refresh()
  self.view:InitView()
  self.view:SetTemplateName(GetS(PhysxMatConfig.Attr[1].CurVal))
  self.view:SetMaterialName(PhysxMatConfig.Attr[2].CurVal)
  for index = 1, 3 do
    self.view:UpdateOneOption(index, PhysxMatConfig.Attr[2 + index])
  end
end

function PhysxMaterialEditFrameCtrl:UpdatePhysxMatAttr(state)
  self.view:SetTemplateName(GetS(PhysxMatConfig.Attr[1].CurVal))
  if state == 1 then
    PhysxMatConfig.Attr[2].CurVal = GetS(11522)
  end
  self.view:SetMaterialName(PhysxMatConfig.Attr[2].CurVal)
end

function PhysxMaterialEditFrameCtrl:Reset()
end

function PhysxMaterialEditFrameCtrl:FGUIHandleEvent(eventName)
end

function PhysxMaterialEditFrameCtrl:CloseClick()
  GetInst("MiniUIManager"):CloseUI("PhysxMaterialEditFrameAutoGen")
end

function PhysxMaterialEditFrameCtrl:DeleteClick()
  MessageBox(5, GetS(11544), function(btn)
    if btn == "left" then
      local optionindex = 49
      local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[optionindex]
      local delid = CurrentEditMatDef.MaterialID
      local physxActorCount = ModEditorMgr:getPhysicsActorCount()
      if 0 < physxActorCount then
        for i = 0, physxActorCount - 1 do
          local def = ModEditorMgr:getPhysicsActorDef(i)
          if def and def.ActorID ~= CurrentEditDef.ID and def.MaterialID == delid then
            ShowGameTips(GetS(6599))
            return
          end
        end
      end
      local t_physxMatsTemplate = {}
      local t_physxMatCustom = {}
      local num = DefMgr:getPhysicsMaterialDefNum()
      for i = 1, num do
        local def = DefMgr:getPhysicsMaterialDefByIndex(i - 1)
        if def then
          if ModEditorMgr:getPhysicsMaterialDefById(def.MaterialID) then
            def = ModEditorMgr:getPhysicsMaterialDefById(def.MaterialID)
          end
          if def.Selectable and def.Selectable == 1 then
            table.insert(t_physxMatsTemplate, {
              Def = def,
              Name = GetS(def.NameStringID),
              ID = def.MaterialID
            })
          end
        end
      end
      local iNum = ModEditorMgr:getCustomPhysicsMaterialCount()
      for i = 0, iNum - 1 do
        local def = ModEditorMgr:getPhysicsMaterialDef(i)
        if def and 0 < def.CopyID then
          table.insert(t_physxMatCustom, {
            Def = def,
            Name = def.Name,
            ID = def.MaterialID
          })
        end
      end
      local newid = 0
      local success = ModEditorMgr:delModSlotFileById(PHYSICS_MATERIAL_MOD, CurrentEditMatDef.MaterialID)
      if success then
        if t.CurVal == delid then
          if 1 < #t_physxMatCustom then
            for i = 1, #t_physxMatCustom do
              if delid == t_physxMatCustom[i].ID then
                if 1 < i then
                  newid = t_physxMatCustom[i - 1].ID
                  break
                end
                newid = t_physxMatCustom[i + 1].ID
                break
              end
            end
          else
            local index = #t_physxMatsTemplate
            newid = t_physxMatsTemplate[index].ID
          end
          t.CurVal = newid
        end
        ShowGameTips(GetS(3992))
        UpdateSingleEditorAttr()
      else
        ShowGameTips(GetS(773))
        return
      end
      GetInst("MiniUIManager"):CloseUI("PhysxMaterialEditFrameAutoGen")
      GetInst("MiniUIManager"):CloseUI("OptionFrameAutoGen")
      ShowPhysxMatOptionFrame()
    else
    end
  end)
end

function PhysxMaterialEditFrameCtrl:ConfirmClick()
  local text = self.view.widgets.materialName:getText()
  if text == "" then
    ShowGameTips(GetS(3642))
    return
  end
  if CheckFilterString(text) then
    return
  end
  PhysxMatConfig.Attr[2].CurVal = DefMgr:filterString(text or "", false)
  local isCopy
  if not self:DelBtnIsShown() or CurrentEditMatDef.CopyID <= 0 and CurrentEditMatDef.IsTemplate == 1 then
    isCopy = true
  else
    isCopy = false
  end
  local dataStr, id
  dataStr, id = PhysxMatSave(CurrentEditMatDef.MaterialID, isCopy)
  if dataStr == nil then
    return
  end
  local success = ModEditorMgr:requestCreatePhysicsMaterial(dataStr, id)
  if success then
    ShowGameTips(GetS(3940))
  else
    ShowGameTips(GetS(3941))
    return
  end
  local optionindex = 49
  if GetInst("SingleEditorFrameManager"):IsShown() then
    optionindex = GetInst("SingleEditorFrameManager"):GetCtrl().CurEditorUI:getParent():getCustomData()
  else
  end
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[optionindex]
  if CurrentEditMatDef.MaterialID == t.CurVal then
    t.CurVal = id
    UpdateSingleEditorAttr()
  end
  GetInst("MiniUIManager"):CloseUI("OptionFrameAutoGen")
  ShowPhysxMatOptionFrame()
  GetInst("MiniUIManager"):CloseUI("PhysxMaterialEditFrameAutoGen")
end

function PhysxMaterialEditFrameCtrl:TemplateClick()
  ShowPhysxTemplateFrame()
end

function PhysxMaterialEditFrameCtrl:InputTextFinish(obj, context)
  context:stopPropagation()
  local text = self.view.widgets.materialName:getText()
  MiniLog(">>>> text", text)
end

function PhysxMaterialEditFrameCtrl:NewEditorSliderTemplateLeftBtn_OnClick(obj, context)
  local index = tonumber(obj:getCustomData() + 2)
  if not index then
    return
  end
  local grip = obj:getParent():getChild("Bar"):getChild("grip")
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  local showValue = grip:getCustomData()
  if not showValue then
    showValue = tonumber(t.CurVal)
    grip:setCustomData(showValue)
  end
  showValue = showValue - 0.1
  local Bar = obj:getParent():getChild("Bar")
  local min = Bar:getMin()
  local max = Bar:getMax()
  if 1.0E-6 < min - showValue or 1.0E-6 < showValue - max then
    return
  end
  Bar:setValue(showValue)
  self:NewEditorSliderTemplateBar_OnValueChanged(Bar)
end

function PhysxMaterialEditFrameCtrl:NewEditorSliderTemplateBar_OnValueChanged(obj, context)
  local index = tonumber(obj:getCustomData() + 2)
  if not index and 3 <= index and index <= 5 then
    return
  end
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  local min = obj:getMin()
  local max = obj:getMax()
  local value = obj:getValue()
  local grip = obj:getChild("grip")
  local showValue = grip:getCustomData()
  if not showValue then
    showValue = tonumber(t.CurVal)
    grip:setCustomData(showValue)
  end
  if math.abs(value - showValue) - 0.1 >= -1.0E-6 then
    local nStep = math.floor(math.abs(value - showValue) / 0.1 + 0.5)
    if nStep <= 0 then
      return
    end
    if value < showValue then
      nStep = -1 * nStep
    end
    local newShowVal = showValue + nStep * 0.1
    if 1.0E-6 < min - newShowVal or 1.0E-6 < newShowVal - max then
      return
    end
    if -1.0E-6 < newShowVal and newShowVal < 1.0E-6 then
      newShowVal = 0
    end
    grip:setCustomData(newShowVal)
    self.view:SetOptionValue(index - 2, newShowVal)
    PhysxMatConfig.Attr[index].CurVal = newShowVal
  end
end

function PhysxMaterialEditFrameCtrl:NewEditorSliderTemplateRightBtn_OnClick(obj, context)
  local index = tonumber(obj:getCustomData() + 2)
  if not index then
    return
  end
  local grip = obj:getParent():getChild("Bar"):getChild("grip")
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  local showValue = grip:getCustomData()
  if not showValue then
    showValue = tonumber(t.CurVal)
    grip:setCustomData(showValue)
  end
  showValue = showValue + 0.1
  local Bar = obj:getParent():getChild("Bar")
  local min = Bar:getMin()
  local max = Bar:getMax()
  if 1.0E-6 < min - showValue or 1.0E-6 < showValue - max then
    return
  end
  Bar:setValue(showValue)
  self:NewEditorSliderTemplateBar_OnValueChanged(Bar)
end

function PhysxMaterialEditFrameCtrl:ButtonWithTips_OnRollOver(obj, context)
  local tips = {
    [1] = GetS(11526),
    [2] = GetS(11528),
    [3] = GetS(11530),
    [4] = GetS(11519)
  }
  local index = obj:getCustomData()
  if index and type(index) == "number" and tips[index] then
    if index == 4 then
      GetInst("transferUIHelper"):AddTipsText(obj:getParent(), obj, tips[index], 96)
    else
      GetInst("transferUIHelper"):AddTipsText(obj:getParent(), obj, tips[index], 68)
    end
  end
end

function PhysxMaterialEditFrameCtrl:ButtonWithTips_OnRollOut(obj, context)
  GetInst("transferUIHelper"):DeleteTipsText(obj:getParent())
end

function PhysxMaterialEditFrameCtrl:ShowDelBtn(show)
  self.view.widgets.btnDel:setVisible(show or false)
end

function PhysxMaterialEditFrameCtrl:DelBtnIsShown()
  return self.view.widgets.btnDel:isVisible()
end
