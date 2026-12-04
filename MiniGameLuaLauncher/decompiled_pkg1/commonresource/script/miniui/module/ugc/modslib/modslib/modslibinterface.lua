UseNewModsLib = true

function IsNewModsLib()
  return UseNewModsLib
end

MakeModPacket = {
  Success = 0,
  Warning = 1,
  Fail = 2
}

function inspectSelectMod(pluginInfos)
  local tmp = copy_table(pluginInfos)
  local relyInfos = GetInst("ModsLibPkgRedPoint"):FindReliantList(tmp)
  if relyInfos and 0 < #relyInfos then
    local DissPacket = {}
    for i = 1, #relyInfos do
      local stype = relyInfos[i].sType + 1
      local id = relyInfos[i].id
      for j = 1, #pluginInfos do
        if pluginInfos[j].id == relyInfos[i].orginID then
          local def
          if stype == 2 then
            def = BlockDefCsv:get(id, false)
          elseif stype == 3 then
            def = MonsterCsv:get(id, false)
          elseif stype == 4 then
            def = ItemDefCsv:get(id, false)
          elseif stype == 8 then
            def = ModMgr:tryGetStatusDefEx(id) or DefMgr:getStatusDef(id)
          end
          if def and 0 < def.CopyID then
            if def.gamemod and def.gamemod:isExportMod() then
              table.insert(DissPacket, relyInfos[i])
              break
            end
            if def.ModDescInfo then
              local gamemod = ModMgr:getMapModByUUID(def.ModDescInfo.uuid)
              if gamemod and gamemod:isExportMod() then
                table.insert(DissPacket, relyInfos[i])
              end
            end
          end
          break
        end
      end
    end
    if 0 < #DissPacket then
      return MakeModPacket.Fail, DissPacket
    else
      return MakeModPacket.Warning, relyInfos
    end
  end
  return MakeModPacket.Success, {}
end

function ModsLib_OnLeave()
  if GetInst("MiniUIManager"):IsShown("ModsLibAutoGen") then
    GetInst("MiniUIManager"):CloseUI("ModsLibAutoGen")
    ModEditorMgr:onleaveEditCurrentMod()
  end
end

function ModsLib_Open(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/commonTexture"
  })
  SceneEditorUIInterface:OpenUI("ModsLib", "miniui/miniworld/ugc_modsLib", "ModsLibAutoGen", param)
end

function ModsLib_Close()
  if GetInst("MiniUIManager"):IsShown("ModsLibAutoGen") then
    GetInst("MiniUIManager"):CloseUI("ModsLibAutoGen")
  end
end

function ModsLib_CloseClick()
  if GetInst("MiniUIManager"):IsShown("ModsLibAutoGen") then
    GetInst("MiniUIManager"):GetCtrl("ModsLib"):CloseBtnClicked()
    return true
  end
  return false
end

function ModsLib_IsShown()
  return GetInst("MiniUIManager"):IsShown("ModsLibAutoGen")
end

function ModsLib_StartClick()
  if GetInst("MiniUIManager"):IsShown("ModsLibAutoGen") then
    GetInst("MiniUIManager"):GetCtrl("ModsLib"):ModsLibStartGameBtnClicked()
  end
end

function ModsLib_isMapMod()
  if GetInst("MiniUIManager"):IsShown("ModsLibAutoGen") then
    local param = GetInst("MiniUIManager"):GetCtrl("ModsLib").model:GetIncomingParam()
    if param then
      return param.isMapMod
    end
  end
  return false
end

function ModsLibItemTypeSelect_Open(param)
  SceneEditorUIInterface:OpenUI("ItemTypeSelect", "miniui/miniworld/ugc_modsLib", "ItemTypeSelectAutoGen", param)
end
