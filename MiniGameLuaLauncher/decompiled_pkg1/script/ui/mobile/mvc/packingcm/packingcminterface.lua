function PackingCMAccelKeyHandle(key)
  GetInst("UIManager"):GetCtrl("PackingCM"):AccelKeyHandle(key)
end

function PackingConfirmStartPosTips(mode)
  if mode == PACKING_CM_MODE_BLOCK then
    ShowGameHUD(GetS(16003))
  elseif mode == PACKING_CM_MODE_CM then
    ShowGameHUD(GetS(16004))
  end
end

function OpenPackingCMAJustFrame(mode, idx)
  if idx < 0 then
    ShowGameTips(GetS(16012))
    return
  elseif idx == 0 then
    if GetInst("UIManager"):GetCtrl("PackingCM") then
      GetInst("UIManager"):GetCtrl("PackingCM"):Renew()
    end
    return
  end
  local param = {packingMode = mode}
  GetInst("UIManager"):Open("PackingCMAjust", param)
end

function OpenPackingCMCreateFrame()
  GetInst("UIManager"):Open("PackingCMCreate")
end

function CreatePackingCMResultHandle(result)
  if GetInst("UIManager"):GetCtrl("PackingCMCreate") then
    GetInst("UIManager"):GetCtrl("PackingCMCreate"):CreatePackingCMResultHandle(result)
  end
end
