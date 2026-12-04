function ShowPaletteFrame(data)
  if WorldMgr and WorldMgr:getSpecialType() == HOME_GARDEN_WORLD then
    return
  end
  if GetInst("MiniUIManager"):IsShown("PaletteFrameAutoGen") then
    GetInst("MiniUIManager"):CloseUI("PaletteFrameAutoGen")
  else
    SceneEditorUIInterface:OpenUI("PaletteFrameMain", "miniui/miniworld/PaletteFrame", "PaletteFrameAutoGen", data)
  end
end

function SaveCurrentColor()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("PaletteFrame")
  if ctrl then
    ctrl:DoSaveCurrentColor()
  end
end

function ShowColorTip(color)
  UpdateTipsFrame(GetS(6056) .. ":" .. GetColorTipsString(color), 0, nil, nil, nil, color)
end

function SetCurSelectedColor(color)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("PaletteFrame")
  if ctrl then
    ctrl:SetCurSelectedColor(color)
  end
end
